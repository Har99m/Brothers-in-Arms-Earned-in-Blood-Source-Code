class DebugManager extends Actor
	notplaceable;


var PlayerController MyPlayerController;
var vector vLocation;
var bool bGodModeAll;
var bool bGodUSA;
var bool bGodAllies;

var bool bRotateScreenshots;
var int RotateCount;
var int RotateYawIncrement;
var int RotateScreenshotsTickDelay;
var float RotateScreenshotsDeltaTime;
var float RotateScreenshotsUpdateTime;
var float RotateScreenshotsOriginalSlomo;


// this is called by PlayerController.uc to initialize MyPlayerController...
function Trigger( actor Other, pawn EventInstigator )
{
	local PlayerController PC;

	// find the player controller that created this debug manager...
	ForEach DynamicActors(class'Engine.PlayerController', PC)
	{
		if (PC.MyDebugManager == self)
		{
			MyPlayerController = PC;
			break;
		}
	}
}

function Tick(float deltaTime)
{
	local rotator Rot;

	if (bRotateScreenshots)
	{
		if (RotateScreenshotsTickDelay > 0)
		{
			RotateScreenshotsTickDelay--;
			return;
		}

		if (RotateScreenshotsDeltaTime > 0)
		{
			if (RotateScreenshotsUpdateTime > Level.TimeSeconds)
				return;  // not time to take a screenshot yet?

			RotateScreenshotsUpdateTime = Level.TimeSeconds + RotateScreenshotsDeltaTime;
			Log("Level.TimeSeconds = " $ Level.TimeSeconds $ "  RotateScreenShotsUpdateTime = " $ RotateScreenshotsUpdateTime);
		}

		MyPlayerController.ConsoleCommand( "shot" );

		RotateCount--;

		if (RotateCount > 0)
		{
			Rot = MyPlayerController.Rotation;
			Rot.Yaw = (Rot.Yaw + RotateYawIncrement) & 65535;
			MyPlayerController.SetRotation(Rot);
		}
		else
		{
			MyPlayerController.Pawn.bHidden = false;
			MyPlayerController.Pawn.bInterpolating = false;

			bRotateScreenshots = false;

			if (RotateScreenshotsDeltaTime > 0.0)
			{
				Level.Game.SetGameSpeed(RotateScreenshotsOriginalSlomo);
			}
			else
			{
				MyPlayerController.Level.Pauser = None;  // unpause the game
			}

			// show the weapon, show the HUD, and return to first person view...
			MyPlayerController.Handedness = 1;
			MyPlayerController.SetHand(MyPlayerController.Handedness);
			MyPlayerController.ConsoleCommand( "hidehud 0" );
			MyPlayerController.ConsoleCommand( "viewself" );
		}
	}
}

exec function Demigod()
{
	// Player still takes damage, but won't totally die.
	MyPlayerController.bDemigod = !MyPlayerController.bDemigod;
}


exec function GodAll()
{
	// Toggles all pawns in or out of god mode.

	local Controller C;

	if( bGodModeAll )
	{
		bGodModeAll = false;
		MyPlayerController.ClientMessage("GodAll mode off");
	}
	else
	{

		bGodModeAll = true;
		MyPlayerController.ClientMessage("GodAll mode on");
	}


	foreach DynamicActors( class'Controller', C )
	{
		C.bGodMode = bGodModeAll;
	}
}

exec function GodUSA()
{
	// Toggles all pawns in or out of god mode.

	local Controller C;

	if( bGodUSA )
	{
		bGodUSA = false;
		MyPlayerController.ClientMessage("GodUSA mode off");
	}
	else
	{

		bGodUSA = true;
		MyPlayerController.ClientMessage("GodUSA mode on");
	}


	foreach DynamicActors( class'Controller', C )
	{
		if( C.Pawn.PawnTeam == TEAM_US )
		{
			C.bGodMode = bGodUSA;
		}
	}
}

exec function GodAllies()
{
	// Toggles all friendly pawns in or out of god mode.

	local Controller C;

	if( bGodAllies )
	{
		bGodAllies = false;
		MyPlayerController.ClientMessage("GodAllies mode off");
	}
	else
	{

		bGodAllies = true;
		MyPlayerController.ClientMessage("GodAllies mode on");
	}


	foreach DynamicActors( class'Controller', C )
	{
		//if( C.Pawn.PawnTeam == TEAM_US )	
		if( !C.IsA('PlayerController') && Level.Game.IsPawnOnSameTeamAsPlayer(C.Pawn) )
		{
			C.bGodMode = bGodAllies;
		}
	}
}

exec function PrintNearbyStuff(name NotHidden)
{
	// useful when the little 'dragonheads' start showing up and you don't know what they are
	// just stand on top of them an enter "printnearbystuff" to find out what they are
	// (use "printnearbystuff true" to only print things that have bHidden=false)

	local Actor a;

	ForEach DynamicActors(class'Engine.Actor', a)
	{
		if (VSize(a.Location - MyPlayerController.Pawn.Location) < 100.0f)
		{
			if ((NotHidden == '1') || (NotHidden == 'true'))
			{
				if (a.bHidden == false)
					Log("PrintNearbyStuff: found " $ a.name);
			}
			else
				Log("PrintNearbyStuff: found " $ a.name);
		}
	}
}

exec function WhatIsThat()
{
	// Tells you what actor you're pointing at. The actor must have bBlockZeroExtentTraces.

	local Actor HitActor;
	local vector HitLocation, HitNormal, TraceStart, TraceEnd;
	local string Msg;
	local vector Extent;

	TraceStart = MyPlayerController.Pawn.Location + MyPlayerController.Pawn.EyePosition();
	// USE THE CONTROLLER'S ROTATION, NOT THE PAWN'S ROTATION, THE PAWN'S ROTATION.PITCH IS ALWAYS 0 WHEN NOT IN GHOST MODE!!!
	TraceEnd = TraceStart + ( vect( 1,0,0 ) >> MyPlayerController.Rotation ) * 1000000;

	HitActor = Trace( HitLocation, HitNormal, TraceEnd, TraceStart, true );

	if ((HitActor == None) || (HitActor.IsA('LevelInfo')))
	{
		// try again with an extent...
		Extent.X = 1.0;
		Extent.Y = 1.0;
		Extent.Z = 1.0;
		HitActor = Trace( HitLocation, HitNormal, TraceEnd, TraceStart, true, Extent );
	}

	if ((HitActor != None) && (!HitActor.IsA('LevelInfo')))
	{
		if (HitActor.DrawType == DT_Sprite)
			 Msg = "WhatIsThat found actor '" $ HitActor.name $ "'  Asset Name = " $ HitActor.Texture.name;
		else if (HitActor.DrawType == DT_Mesh)
			 Msg = "WhatIsThat found actor '" $ HitActor.name $ "'  Asset Name = " $ HitActor.Mesh.name;
		else if (HitActor.DrawType == DT_StaticMesh)
			 Msg = "WhatIsThat found actor '" $ HitActor.name $ "'  Asset Name = " $ HitActor.StaticMesh.name;
		else
			Msg = "WhatIsThat found actor '" $ HitActor.name $ "'";
	}
	else
		Msg = "WhatIsThat didn't hit anything!";

	Log( Msg );
	MyPlayerController.ClientMessage( Msg );
}

exec function ViewThatPawn()
{
	local Actor HitActor;
	local Vector HitLocation, HitNormal, TraceStart, TraceEnd;

	TraceStart = (MyPlayerController.Pawn.Location + MyPlayerController.Pawn.EyePosition());
	TraceEnd = (MyPlayerController.Pawn.Location + MyPlayerController.Pawn.EyePosition()) + (vect(15000, 0, 0) >> MyPlayerController.GetViewRotation());

	HitActor = Trace( HitLocation, HitNormal, TraceEnd, TraceStart, true );

	if ( HitActor.IsA( 'gbxPawn' ) )
	{
		MyPlayerController.ClientMessage( HitActor.GetHumanReadableName(), 'Event');
		MyPlayerController.SetViewTarget( HitActor );
		MyPlayerController.bBehindView = true;
		MyPlayerController.FixFOV();

		return;
	}
}

exec function ViewPawn( Name PawnToView )
{
	local Pawn aPawn;
	ForEach DynamicActors( class'Pawn', aPawn )
	{
		if ( aPawn.Name == PawnToView )
		{
			MyPlayerController.ClientMessage( aPawn.GetHumanReadableName(), 'Event');
			MyPlayerController.SetViewTarget( aPawn );
			MyPlayerController.bBehindView = true;
			MyPlayerController.FixFOV();
		}
	}
}

exec function SquadLeader()
{
	local Unit U;
	local name UnitName;
	local int i;

	UnitName = 'SquadUSADefault';

	ForEach DynamicActors(class'Unit', U, UnitName)
		break;

	if ( U == None )
	{
		U = spawn(class'Unit');  // spawn a squad if none exists
		U.Tag = UnitName;
	}

	for ( i=0; i < U.NumMembers; i++ )
	{
		if (U.Members[i] == gbxPawn(MyPlayerController.Pawn))
			break;
	}

	if (i == U.NumMembers)  // player not already in Squad?
	{
		MyPlayerController.ClientMessage("Adding player to Unit " $ UnitName);
		U.AddMember(Infantry(gbxPawn(MyPlayerController.Pawn)));
	}

	U.SetLeader(gbxPawn(MyPlayerController.Pawn));
	MyPlayerController.ClientMessage("You are now the Squad Leader of " $ UnitName);
}

exec function ShowDesiredPosition(name show)
{
	local Pawn aPawn;

	ForEach DynamicActors(class'Pawn', aPawn)
	{
		if ((show == '1') || (show == 'true'))
			aPawn.bShowDesiredPosition  = true;  // display
		else if ((show == '0') || (show == 'false'))
			aPawn.bShowDesiredPosition  = false;  // hide
		else
			aPawn.bShowDesiredPosition = !aPawn.bShowDesiredPosition;  // toggle
	}
}

exec function Tracers(int x)
{
	local gbxWeaponAttachment Attach;

	ForEach DynamicActors(class'gbxWeaponAttachment', Attach)
	{
		if (x == 0)
		{
			Attach.TracersOff();
		}
		else
		{
			Attach.TracersOn();
		}
	}
}

// Temp debugging function.
exec function ToggleHorizonTracers()
{
	local HorizonTracers HTracer;

	ForEach AllActors(class'HorizonTracers', HTracer)
	{
		HTracer.ToggleStopTracers();
	}
}

exec function WhichPathNode(name PathNodeLite)
{
	local NavigationPoint NavPoint;
	local string Msg;

	ForEach AllActors(class'NavigationPoint', NavPoint)
	{
		if (NavPoint.NavPointLite.name == PathNodeLite)
		{
			Msg = "WhichPathNode: " $ PathNodeLite $ " is owned by " $ NavPoint.name;
			Log( Msg );
			MyPlayerController.ClientMessage( Msg );
		}
	}
}

exec function SlowRefireRate()
{
	// Find all Thompsons, BARs, and MP40s and slow down their rate of fire to that of a K98.
	local FireDEMP40_ MP40Fire;
	local FireUSThompson ThompFire;
	local FireUSBAR BARFire;
	local FireUSM1_ M1Fire;

	ForEach DynamicActors(class'FireDEMP40_', MP40Fire )
	{
		MP40Fire.FireRateSP = 0.75;
		MP40Fire.FireRateMP = 0.75;
		MP40Fire.AIFireRateSP = 0.75;
		MP40Fire.AIFireRateMP = 0.75;
	}
	ForEach DynamicActors(class'FireUSThompson', ThompFire )
	{
		ThompFire.FireRateSP = 0.75;
		ThompFire.FireRateMP = 0.75;
		ThompFire.AIFireRateSP = 0.75;
		ThompFire.AIFireRateMP = 0.75;
	}
	ForEach DynamicActors(class'FireUSBAR', BARFire )
	{
		BARFire.FireRateSP = 0.75;
		BARFire.FireRateMP = 0.75;
		BARFire.AIFireRateSP = 0.75;
		BARFire.AIFireRateMP = 0.75;
	}
	ForEach DynamicActors(class'FireUSM1_', M1Fire )
	{
		M1Fire.FireRateSP = 0.75;
		M1Fire.FireRateMP = 0.75;
		M1Fire.AIFireRateSP = 0.75;
		M1Fire.AIFireRateMP = 0.75;
	}
}

exec function FastRefireRate()
{
	// Find all Thompsons, BARs, and MP40s and slow down their rate of fire to that of a K98.
	local FireDEMP40_ MP40Fire;
	local FireUSThompson ThompFire;
	local FireUSBAR BARFire;
	local FireUSM1_ M1Fire;

	ForEach DynamicActors(class'FireDEMP40_', MP40Fire )
	{
		MP40Fire.FireRateSP = 0.08;
		MP40Fire.FireRateMP = 0.08;
		MP40Fire.AIFireRateSP = 0.08;
		MP40Fire.AIFireRateMP = 0.08;
	}
	ForEach DynamicActors(class'FireUSThompson', ThompFire )
	{
		ThompFire.FireRateSP = 0.08;
		ThompFire.FireRateMP = 0.08;
		ThompFire.AIFireRateSP = 0.08;
		ThompFire.AIFireRateMP = 0.08;
	}
	ForEach DynamicActors(class'FireUSBAR', BARFire )
	{
		BARFire.FireRateSP = 0.12;
		BARFire.FireRateMP = 0.12;
		BARFire.AIFireRateSP = 0.12;
		BARFire.AIFireRateMP = 0.12;
	}
	ForEach DynamicActors(class'FireUSM1_', M1Fire )
	{
		M1Fire.FireRateSP = 0.25;
		M1Fire.FireRateMP = 0.25;
		M1Fire.AIFireRateSP = 0.25;
		M1Fire.AIFireRateMP = 0.25;
	}
}

exec function NoShellCasings()
{
	local gbxWeaponAttachment Attach;

	ForEach DynamicActors(class'gbxWeaponAttachment', Attach)
	{
		Attach.bNoShellCasings = true;
	}
}

exec function ShellCasings()
{
	local gbxWeaponAttachment Attach;

	ForEach DynamicActors(class'gbxWeaponAttachment', Attach)
	{
		Attach.bNoShellCasings = false;
	}
}

exec function DummyClaim()
{
	local ThreatDummy Dummy;
	local ActorLite NavPoint;

	ForEach DynamicActors( class'ThreatDummy', Dummy )
		break;

	for (NavPoint=Level.NavigationPointList; NavPoint!=None; NavPoint=NavPoint.nextNavigationPoint)
	{
		if (NavPoint.bIsNavigationPoint)
		{
			if (NavigationPoint(NavPoint).Tag == 'ThreatDummyPoint')
				break;
		}
		else if (NavPoint.bIsNavigationPointLite)
		{
			if (NavigationPointLite(NavPoint).Tag == 'ThreatDummyPoint')
				break;
		}
	}

	if (NavPoint != None)
	{
		if (NavPoint.bIsNavigationPoint)
			NavigationPoint(NavPoint).Claimant = Dummy;
		else if (NavPoint.bIsNavigationPointLite)
			NavigationPointLite(NavPoint).Claimant = Dummy;

		Dummy.MyClaimedNavPoint = NavPoint;
	}
}

exec function PrintBadNavPoints()
{
	local NavigationPoint NavPoint;
	local NavigationPointLite NPL;
	local ActorLite AL;

	ForEach AllActors(class'NavigationPoint', NavPoint)
	{
		if (NavPoint.NavPointLite != None)
		{
			NPL = NavPoint.NavPointLite;

			if (NPL.bPathsChanged)
			{
				Log("NavPoint " $ NavPoint.name $ " has NavPointLite " $ NPL.name $ " with bPathsChanged = true");
			}
		}
	}

	for (AL=Level.NavigationPointList; AL!=None; AL=AL.nextNavigationPoint)
	{
		if (AL.bIsNavigationPoint)
		{
			if (NavigationPoint(AL).bPathsChanged)
				Log("NavPoint " $ AL.name $ " had bPathsChanged = true");
		}
		if (AL.bIsNavigationPointLite)
		{
			if (NavigationPointLite(AL).bPathsChanged)
				Log("NavPoint " $ AL.name $ " had bPathsChanged = true");
		}
	}
}

exec function PrintPaths()
{
	local NavigationPoint NavPoint;
	local ActorLite AL;
	local int i;
	local ReachSpec RS;

	ForEach AllActors(class'NavigationPoint', NavPoint)
	{
		if (NavPoint.NavPointLite != None)
			Log("NavPoint = " $ NavPoint.name $ " has NavPointLite = " $ NavPoint.NavPointLite.name);
		else
			Log("NavPoint = " $ NavPoint.name);
	}

	Log(" ");

	for (AL=Level.NavigationPointList; AL!=None; AL=AL.nextNavigationPoint)
	{
		Log("NavPoint = " $ AL.name);

		if (AL.bIsNavigationPoint)
		{
			for (i = 0; i < NavigationPoint(AL).PathList.Length; i++)
			{
				RS = NavigationPoint(AL).PathList[i];
				Log("   ReachSpec  Start = " $ RS.Start.name $ "  End = " $ RS.End.name);
			}
		}
		else if (AL.bIsNavigationPointLite)
		{
			for (i = 0; i < NavigationPointLite(AL).PathList.Length; i++)
			{
				RS = NavigationPointLite(AL).PathList[i];
				Log("   ReachSpec  Start = " $ RS.Start.name $ "  End = " $ RS.End.name);
			}
		}
	}
}

exec function PrintClaimedPathNodes()
{
	local ActorLite AL;

	for (AL=Level.NavigationPointList; AL!=None; AL=AL.nextNavigationPoint)
	{
		if (AL.bIsNavigationPoint)
		{
			if (NavigationPoint(AL).Claimant != None)
				Log("NavPoint " $ AL.name $ " claimed by " $ NavigationPoint(AL).Claimant.name);
		}
		if (AL.bIsNavigationPointLite)
		{
			if (NavigationPointLite(AL).Claimant != None)
				Log("NavPoint " $ AL.name $ " claimed by " $ NavigationPointLite(AL).Claimant.name);
		}
	}
}

exec function PrintBlockedPathNodes()
{
	local ActorLite AL;

	for (AL=Level.NavigationPointList; AL!=None; AL=AL.nextNavigationPoint)
	{
		if (AL.bIsNavigationPoint)
		{
			if (NavigationPoint(AL).bCodeBlocked)
				Log("NavPoint " $ AL.name $ " is CodeBlocked");
			if (NavigationPoint(AL).bVehicleBlocked)
				Log("NavPoint " $ AL.name $ " is VehicleBlocked");
			if (NavigationPoint(AL).bLevelDesignBlocked)
				Log("NavPoint " $ AL.name $ " is LevelDesignBlocked");
		}
		if (AL.bIsNavigationPointLite)
		{
			if (NavigationPointLite(AL).bCodeBlocked)
				Log("NavPoint " $ AL.name $ " is CodeBlocked");
			if (NavigationPointLite(AL).bVehicleBlocked)
				Log("NavPoint " $ AL.name $ " is VehicleBlocked");
			if (NavigationPointLite(AL).bLevelDesignBlocked)
				Log("NavPoint " $ AL.name $ " is LevelDesignBlocked");
		}
	}
}

exec function SetDifficulty( EDifficulty DiffLevel )
{
	Level.DifficultyManager.SetDifficulty( DiffLevel );
}

exec function LogSelect( Name PawnToWatch )
{
	local gbxAIController gbxAIC;
	local Unit aUnit;
	local UnitController aUnitCtrl;
	
	ForEach AllActors( class'gbxAIController', gbxAIC )
	{
		gbxAIC.SetPawnToWatch( PawnToWatch );
	}

	ForEach AllActors( class'Unit', aUnit )
	{
		aUnit.SetPawnToWatch( PawnToWatch );
	}

	ForEach AllActors( class'UnitController', aUnitCtrl )
	{
		aUnitCtrl.SetPawnToWatch( PawnToWatch );
	}
}

exec function LogMarker( String Message )
{
	log("NAJ**************************************************************************", 'naj' );
	log("NAJ**** LOGMARKER: "$Message, 'naj' );
	log("NAJ**************************************************************************", 'naj' );
}

exec function SpawnThreatDummyMPUS()
{
	SpawnThreatDummyMP(class'ThreatDummyMPUSSpawner');
}

exec function SpawnThreatDummyMPGerman()
{
	SpawnThreatDummyMP(class'ThreatDummyMPGermanSpawner');
}

function SpawnThreatDummyMP(class<CharacterSpawnerMP> spawnerClass)
{
	local CharacterSpawner spawner;
	local MultiplayerUnit mpunit;
	local vector SpawnLoc;
	local Name unitTag;

	unitTag = spawnerClass.default.UnitToJoin;

	if ( MyPlayerController.Pawn != None )
	{
		SpawnLoc = MyPlayerController.Pawn.Location;
	}
	else
	{
		SpawnLoc = Location;
	}
	
	Log("DebugManager::SpawnThreatDummyMP(" $ spawnerClass $ ") looking for a MultiplayerUnit with Tag = " $ unitTag, 'JWS');

	foreach DynamicActors(class'MultiplayerUnit', mpunit, unitTag)
	{
		Log("DebugManager::SpawnThreatDummyMP() found a MultiplayerUnit " $ mpunit $ " with Tag = " $ mpunit.Tag, 'JWS');
		break;
	}

	if (mpunit == None) // first time through, create the unit
	{
		Log("DebugManager::SpawnThreatDummyMP() did not find a MultiplayerUnit with Tag = " $ unitTag $ ", spawning one", 'JWS');
		mpunit = Spawn(class'MultiplayerUnit',,unitTag,SpawnLoc + 72 * Vector(Rotation) + vect(0,0,1) * 515 );
		mpunit.Team = spawnerClass.default.Team;
	}

	Log("DebugManager::SpawnThreatDummyMP() spawning threat dummy", 'JWS');
	spawner = Spawn( spawnerClass,,,SpawnLoc + 72 * Vector(Rotation) + vect(0,0,1) * 15 );
	spawner.Destroy();
}

exec function KillAllThreatDummyMP()
{
	local ThreatDummyMP dummy;

	foreach DynamicActors(class'ThreatDummyMP', dummy)
	{
		Log("DebugManager::KillAllThreatDummyMP() deleting dummy " $ dummy, 'JWS');
		
		dummy.Destroy();
	}
}

exec function DifficultyUpdate()
{
	if (Level.NetMode != NM_Client)
	{
		DifficultyManager(Level.DifficultyManager).DifficultyChanged();	
	}
}

exec function EnableGermanGrenades( bool bEnable )
{
	local gbxAIController gbxAIC;

	foreach DynamicActors( class'gbxAIController', gbxAIC )
	{
		if ( gbxAIC.Pawn != None && gbxAIC.Pawn.PawnTeam == TEAM_German )
		{
			gbxAIC.EnableGrenades( bEnable );
		}
	}
}

exec function SetMortarTarget( Name ActorToTarget )
{
	local Actor TargetActor;
	local WeapDEMortar TheMortar;

	foreach DynamicActors( class'Actor', TargetActor, ActorToTarget )
		break;

	if ( TargetActor == None )
		return;

	foreach DynamicActors( class'WeapDEMortar', TheMortar )
		break;

	if ( TheMortar == None )
		return;

	TheMortar.SetFireParameters( TargetActor, MortarFire_Bracketing, 5, 5.0, 1500.0 );
}

exec function RotateScreenshots(int NumShots, optional float Distance)
{
	local Actor HitActor;
	local Vector HitLocation, HitNormal, TraceStart, TraceEnd;

	TraceStart = (MyPlayerController.Pawn.Location + MyPlayerController.Pawn.EyePosition());
	TraceEnd = (MyPlayerController.Pawn.Location + MyPlayerController.Pawn.EyePosition()) + (vect(15000, 0, 0) >> MyPlayerController.GetViewRotation());

	HitActor = Trace( HitLocation, HitNormal, TraceEnd, TraceStart, true );

	if ( HitActor.IsA( 'Pawn' ) )
	{
		if (NumShots < 1)
			NumShots = 10;

		if (Distance < 1.0)
			Distance = 9.0;

		// hide the HUD and the weapon...
		MyPlayerController.ConsoleCommand( "hidehud 1" );
		MyPlayerController.Handedness = 2;
		MyPlayerController.SetHand(MyPlayerController.Handedness);

		MyPlayerController.SetViewTarget( HitActor );
		MyPlayerController.bBehindView = true;
		MyPlayerController.FixFOV();

		// prevent player from rotating camera while screenshots are being taken...
		MyPlayerController.Pawn.bInterpolating = true;

		MyPlayerController.Pawn.bHidden = true;  // hide the pawn so it won't be seen as the camera rotates

		MyPlayerController.CameraDist = Distance;

		RotateCount = NumShots;  // number of shots remaining
		RotateYawIncrement = 65536 / NumShots;

		RotateScreenshotsTickDelay = 3;  // wait 3 ticks for 3rd person camera to become active
		bRotateScreenshots = true;

		RotateScreenshotsDeltaTime = 0.0f;  // not using slomo, so set this to 0.0 so Tick() will know

		MyPlayerController.Level.Pauser = MyPlayerController.Pawn.PlayerReplicationInfo;
	}
}

exec function RotateScreenshotsSloMoRate(float FrameUpdateTime)
{
	if (FrameUpdateTime > 0.0f)
		RotateScreenshotsDeltaTime = FrameUpdateTime;
	else
		RotateScreenshotsDeltaTime = 0.05;
}

exec function RotateScreenshotsSloMo(int NumShots, optional float Distance)
{
	local Actor HitActor;
	local Vector HitLocation, HitNormal, TraceStart, TraceEnd;

	TraceStart = (MyPlayerController.Pawn.Location + MyPlayerController.Pawn.EyePosition());
	TraceEnd = (MyPlayerController.Pawn.Location + MyPlayerController.Pawn.EyePosition()) + (vect(15000, 0, 0) >> MyPlayerController.GetViewRotation());

	HitActor = Trace( HitLocation, HitNormal, TraceEnd, TraceStart, true );

	if ( HitActor.IsA( 'Pawn' ) )
	{
		if (NumShots < 1)
			NumShots = 10;

		if (Distance < 1.0)
			Distance = 9.0;

		// hide the HUD and the weapon...
		MyPlayerController.ConsoleCommand( "hidehud 1" );
		MyPlayerController.Handedness = 2;
		MyPlayerController.SetHand(MyPlayerController.Handedness);

		MyPlayerController.SetViewTarget( HitActor );
		MyPlayerController.bBehindView = true;
		MyPlayerController.FixFOV();

		// prevent player from rotating camera while screenshots are being taken...
		MyPlayerController.Pawn.bInterpolating = true;

		MyPlayerController.Pawn.bHidden = true;  // hide the pawn so it won't be seen as the camera rotates

		MyPlayerController.CameraDist = Distance;

		RotateCount = NumShots;  // number of shots remaining
		RotateYawIncrement = 65536 / NumShots;

		RotateScreenshotsTickDelay = 3;  // wait 3 ticks for 3rd person camera to become active
		bRotateScreenshots = true;

		Log("RotateScreenshotsDeltaTime = " $ RotateScreenshotsDeltaTime);

		RotateScreenshotsUpdateTime = Level.TimeSeconds + RotateScreenshotsDeltaTime;

		Log("Level.TimeSeconds = " $ Level.TimeSeconds $ "  RotateScreenShotsUpdateTime = " $ RotateScreenshotsUpdateTime);

		RotateScreenshotsOriginalSlomo = Level.Game.GameSpeed;  // save this so we can restore it later

		Level.TimeDilation = RotateScreenshotsDeltaTime;  // go into slomo
		Level.Game.SetTimer(Level.TimeDilation, true);
	}
}

// end
defaultproperties
{
	bHidden=true

	// bAlwaysTick is set to true so that the 'RotateScreenshots' command will work properly
	// (i.e. "freezing the action and allowing multiple screenshots to be taken)
	bAlwaysTick=true

	RotateScreenshotsDeltaTime = 0.05;
}
