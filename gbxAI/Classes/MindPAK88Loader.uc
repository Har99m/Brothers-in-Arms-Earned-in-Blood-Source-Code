//=============================================================================
// Main AI controller for the Pak 88 Loader.
//
// Author: Nick Chinnici 
// Gearbox Software.
//=============================================================================
class MindPAK88Loader extends Mind;

var	Name	BracingAnim;
var Pawn	MyAttacker;
var Actor TargetActor;
var float	BarrelLength;
var ActorLite	AmmoBox1, AmmoBox2;
var bool	bBracing, bHasShell,bFleeGrenade;
var array<ActorLite> AmmoBoxes;
var vector	PrevLoc;
var int StuckCount;
var float ReloadTimer;
//---------------------------------------------------------
// Possess
//---------------------------------------------------------
function Possess(Pawn aPawn)
{
	local Actor tmpNode;
	local int i;
	Super.Possess( aPawn );

	WGPawn.m_bUsingCrouchedCover = false;
	WGPawn.m_bCornerFiring = false;
	WGPawn.m_bCornerHunkered = false;
	WGPawn.m_bCornerPeeking = false;
	WGPawn.m_bStandingOverCorner = false;
	WGPawn.m_bStandPeeking = false;	
	WGPawn.bIsManning88 = true;
	WGPawn.bUsesHoldRifleAnim = false;
	if (WeapDEPAK88_(WGPawn.Turret).LoaderNoShotProtectionDist > 0.0 )
		WGPawn.Controller.bDemigod = true;  //this is cheap, but makes it harder to pick off the loader and ruin the 88
	i = 0;
	ForEach RadiusActors(class'Actor', tmpNode, 1000.0)
	{
	//ForEach AllActors(class'Actor',tmpNode)
		if(tmpNode.tag == 'AmmoBox')
		{
			AmmoBoxes[i] = tmpNode;
			++i;	
		}
	}
	WGPawn.PawnAnimInfoClass=class'PawnAnimInfoFinal88Loader';
	BracingAnim = WeapDEPAK88_( WGPawn.Turret ).GetBracingAnim( WGPawn );
	FiringControllerPAK88_( FiringController ).StartLoadingTurret();	
}

//---------------------------------------------------------
//	StartJob
//---------------------------------------------------------
function StartJob( optional EJobType NewJob )
{
	local float ThinkStart;

	Super.StartJob( NewJob );

	TimerInterval = Level.AIMaxThinkInterval;
	ThinkStart = 1 + Level.AIGetNextThinkStart();
	SetTimer( ThinkStart, true );

	//lets make him pick up a shell to start with
	WGPawn.FlushAnimQueueChannel( 0,,true );
	WGPawn.AddAnimToQueue( 'de_88_loader_ammo_pickup', 9999, true, false, true, 1.0, 0.15, class'FlakVReloadCallback' );

	GotoState( 'ManningPak88' );
}

function TransitionToCombatReady() {}
function NotifyCombatReady() {}

//---------------------------------------------------------
//	DecideFacingPolicy 
//---------------------------------------------------------
function DecideFacingPolicy()
{
	RemoveAllTargetsFromQueue();
	RequestFacingPolicy( FACE_Destination );
}

//---------------------------------------------------------
//	RequestFacingPolicy
//---------------------------------------------------------
function bool RequestFacingPolicy( EFacingPolicy policy )
{
	logSelective( "RequestFacingPolicy: policy=="$policy );
	if ( policy == FACE_Destination )
	{
		SetFacingPolicy( policy );
		return true;
	}
	else
	{
		return false;
	}
}

//---------------------------------------------------------
//	IsGunnerManningGun
//---------------------------------------------------------
function bool  IsGunnerManningGun()
{
	//NAC: if there is not a gunner, but the crew has been drafted for the weapon, make sure that this guy leaves the weapon!
	//first check to make sure that the gun has drafted the gunner
	if (WeapDEPAK88_(WGPawn.Turret).bCrewHasBeenDrafted)
	{
		if(WeapDEPAK88_(WGPawn.Turret).Gunner == None) 
		{ //we need to get off the gun!
			return false;
		}
		else
		{
			return true;
		}
	}

	return true;  //return true by default because we might have been drafted before our gunner
}


//---------------------------------------------------------
// Timer
//---------------------------------------------------------
function Timer()
{
	if (!IsGunnerManningGun())
			GotoState('Dismounting');  ///get off of there if there is no gunner!
}

//---------------------------------------------------------
//	DetermineClosestAmmoBox
//---------------------------------------------------------
function int DetermineClosestAmmoBox()
{
	local int i, ClosestBox;
	local float ClosestDistance, TempDistance;

	ClosestDistance = 20000.0;
	ClosestBox = 0;
	for (i = 0; i<AmmoBoxes.Length; i++)
	{
		TempDistance =  VSizeIgnoreZ(WGPawn.Location - Actor(AmmoBoxes[i]).Location);
		if (ClosestDistance > TempDistance)
		{
			ClosestDistance = TempDistance;
			ClosestBox = i;
		}
	}
	return ClosestBox;
}
//=========================================================
//	State ManningPak88
//=========================================================
state ManningPak88
{	
	//---------------------------------------------------------
	//	BeginState (ManningPak88)
	//---------------------------------------------------------
	function BeginState()
	{
		bBracing = false;
		if (!IsGunnerManningGun())
			GotoState('Dismounting');  ///get off of there if there is no gunner!
	}

	//---------------------------------------------------------
	// NotifyBeginFiring (ManningPak88)
	//---------------------------------------------------------
	function NotifyBeginFiring() 
	{
		GotoState( 'BracingSelf' );
	}

	//---------------------------------------------------------
	// Reload (ManningPak88)
	//---------------------------------------------------------
	function ReloadTurret()
	{
		GotoState( 'Reloading' );
	}	

	//---------------------------------------------------------
	//	SeeImpact (ManningPak88)
	//---------------------------------------------------------
	function SeeImpact( Pawn instigator, float impactSeverity, float distance )
	{
		//Super.SeeImpact( instigator, impactSeverity, distance );
		//WGPawn.Turret.ForceCrewDismount( instigator );
	}

	//---------------------------------------------------------
	//	NotifyNearbyTrace (ManningPak88)
	//---------------------------------------------------------
	function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
	{
		//Super.NotifyNearbyTrace( Other, TouchLocation, TouchNormal, End, Start, Extent, TraceFlags );
		//WGPawn.Turret.ForceCrewDismount( Pawn( Other ) );
	}

	//---------------------------------------------------------
	//	NotifyTakeHit (ManningPak88)
	//---------------------------------------------------------
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{
		local float ShotProtectionDist;
		MyAttacker = gbxPawn( instigatedBy );
		ShotProtectionDist = WeapDEPAK88_(WGPawn.Turret).LoaderNoShotProtectionDist;
		if (ShotProtectionDist > 0.0)
		{
			if (VSizeSquared(WGPawn.Location-MyAttacker.Location)<(ShotProtectionDist*ShotProtectionDist))
			{
				WGPawn.Controller.bDemigod = false;
			}
			else
			{
				WGPawn.Controller.bDemigod = true;
			}
		}
	}

	//---------------------------------------------------------
	//	FleeGrenadeAction (ManningPak88)
	//---------------------------------------------------------
	function FleeGrenadeAction()
	{
		bFleeGrenade = true;
		WGPawn.Turret.ForceCrewDismount();

	}
	//---------------------------------------------------------
	// BreakOutJustMe (ManningPak88)
	//---------------------------------------------------------
	function BreakOutJustMe( optional Pawn InstigatedBy )
	{		
		MyAttacker = InstigatedBy;
		GotoState( 'Dismounting' );
	}	

	//---------------------------------------------------------
	// NotifyIdleFinished (ManningPak88)
	//---------------------------------------------------------
	function NotifyIdleFinished() 
	{
		WGPawn.PlayWaiting();
	}


	//---------------------------------------------------------
	// Timer (ManningPak88)
	//---------------------------------------------------------
	//function Timer()
	//{
	//	if (!IsGunnerManningGun())
	//		GotoState('Dismounting');  ///get off of there if there is no gunner!
	//}
}

//=========================================================
//	State BracingSelf
//=========================================================
state BracingSelf extends ManningPak88	
{
	//---------------------------------------------------------
	//	BeginState (BracingSelf)
	//---------------------------------------------------------
	function BeginState()
	{
		bBracing = true;
	}
	
	function EndState() {}

	function NotifyBeginFiring() {}

	//---------------------------------------------------------
	//	NotifyStopFiring (BracingSelf)
	//---------------------------------------------------------
	function NotifyStopFiring() 
	{
		GotoState( 'TransitionBackToNormal' );
	}

Begin:
	WGPawn.AddAnimToQueue( BracingAnim, WGPawn.QUEUE_COWER_IDLE_PRIORITY, false, true,,, 0.2 );

	Sleep( 0.5 );
	Goto( 'Begin' );
}



//=========================================================
//	State TransitionBackToNormal
//=========================================================
state TransitionBackToNormal extends ManningPak88
{
	function BeginState() 
	{
		if (!IsGunnerManningGun())
			GotoState('Dismounting');  ///get off of there if there is no gunner!
	}
	function EndState() {}

Begin:
	WGPawn.ForceCrouch();
	WGPawn.AddAnimToQueue( WGPawn.PawnAnimInfoClass.Static.PawnIdleAnim( WGPawn ), WGPawn.QUEUE_COWER_IDLE_PRIORITY+1, false, true,,, 0.5 );
	
	Sleep( 1.0 );
	
	GotoState( 'ManningPak88' );
}

//=========================================================
//	State Reloading
//=========================================================
state Reloading 
{
	function BeginState() 
	{ 
		local vector LoadingPos;
		WGPawn.ForceUnCrouch();
		PrevLoc = WGPawn.Location;
		StuckCount = 0;
		ReloadTimer = Level.TimeSeconds;

		if (!IsGunnerManningGun())
			GotoState('Dismounting');  ///get off of there if there is no gunner!
			
			WGPawn.FlushAnimQueueChannel( 0,,true );
			LoadingPos = WeapDEPAK88_( WGPawn.Turret ).LoaderRef.Location;
			LoadingPos.Z = WGPawn.Location.Z;  //set the Z location down to the pawns level so he can get to it
			Mind(WGPawn.Controller).FocalPoint = Destination;
			//log("****MOVING TO :"$LoadingPos $" ****WGPawn.bRotateToDesired: " $WGPawn.bRotateToDesired $" ***WGPawn.bDontInterruptMe: " $Mind(WGPawn.Controller).bDontInterruptMe ,'NAC');
			WGPawn.SetFacingTarget( WeapDEPAK88_( WGPawn.Turret ).LoaderRef, true, true );
			NavigationController.ManeuverToVector(LoadingPos);

	}
	function EndState() {}

	//---------------------------------------------------------
	// NotifyReloadFinished (Reloading)
	//---------------------------------------------------------
	function NotifyReloadFinished()
	{

		if ( bBracing )
			GotoState( 'BracingSelf' );
		else
			GotoState( 'ManningPak88' );
		
	}

	//---------------------------------------------------------
	// BreakOutOfReloading (Reloading)
	//---------------------------------------------------------
	function BreakOutOfReloading()
	{
		//NAC:a call to this function means the loader is stuck!  Try to get him unstuck by sending him back to his shell pile
		WGPawn.FlushAnimQueueChannel( 0,,true );
		//Turn to face the gun to reload
		Mind(WGPawn.Controller).FocalPoint = WeapDEPAK88_( WGPawn.Turret ).GetMuzzleLocationWorld();//TargetActor.Location;
		Mind(WGPawn.Controller).FacingActor = WGPawn.Turret;
		SetFacingPolicy( FACE_Actor );
		
		bHasShell = false;
		WeapDEPAK88_( WGPawn.Turret ).bGunIsLoaded = true;
		GotoState('GetShell');

	}

	//---------------------------------------------------------
	//	NotifyTakeHit (Reloading)
	//---------------------------------------------------------
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{
		local float ShotProtectionDist;
		MyAttacker = gbxPawn( instigatedBy );
		ShotProtectionDist = WeapDEPAK88_(WGPawn.Turret).LoaderNoShotProtectionDist;
		if (ShotProtectionDist > 0.0)
		{
			if (VSizeSquared(WGPawn.Location-MyAttacker.Location)<(ShotProtectionDist*ShotProtectionDist))
			{
				WGPawn.Controller.bDemigod = false;
			}
			else
			{
				WGPawn.Controller.bDemigod = true;
			}
		}
	}

	//---------------------------------------------------------
	// BreakOutJustMe (Reloading)
	//---------------------------------------------------------
	function BreakOutJustMe( optional Pawn InstigatedBy )
	{		
		MyAttacker = InstigatedBy;
		GotoState( 'Dismounting' );
	}	

Begin:

	if (!IsGunnerManningGun())
			GotoState('Dismounting');  ///get off of there if there is no gunner!
	if (NavigationController.bIsNavigating  )
	{ 
		if (PrevLoc == WGPawn.Location )
		{
			if (StuckCount > 3)
			{
				//he must be stuck on geometry.  
				BreakOutOfReloading();
			}
			else 
				StuckCount++;
		}
		else
			PrevLoc = WGPawn.Location;
		Sleep(1.0);
		GoTo('Begin');
	}
	//else we have arrived at our destination...load the gun
	else
	{
		WGPawn.FlushAnimQueueChannel( 0,,true );
		// we need to turn and face the gun
		Mind(WGPawn.Controller).FocalPoint = WeapDEPAK88_( WGPawn.Turret ).GetMuzzleLocationWorld();//TargetActor.Location;
		Mind(WGPawn.Controller).FacingActor = WGPawn.Turret;
		SetFacingPolicy( FACE_Actor );

		WGPawn.AddAnimToQueue( 'de_88_loader_reloads_standing', 9999, true, false, true, 1.0, 0.15, class'FlakVReloadCallback' );
		Sleep(2.0);
		bHasShell = false;
		WeapDEPAK88_( WGPawn.Turret ).bGunIsLoaded = true;
		GotoState('GetShell');
	}
}

//=========================================================
//	State GetShell
//=========================================================

state GetShell
{

	function BeginState()
	{
		if (!IsGunnerManningGun())
			GotoState('Dismounting');  ///get off of there if there is no gunner!
		//move to the ammobox
		NavigationController.ManeuverToActor(AmmoBoxes[DetermineClosestAmmoBox()],false);

		//if we couldnt get to the first box, try the second...
		if (!NavigationController.bIsNavigating)
		{
			NavigationController.ManeuverToActor(AmmoBox2,false);	
			//log("******Navi Adest:" $ NavigationController.adestination,'NAC');
		}
	}
	
	//---------------------------------------------------------
	// BreakOutJustMe (GetShell)
	//---------------------------------------------------------
	function BreakOutJustMe( optional Pawn InstigatedBy )
	{		
		MyAttacker = InstigatedBy;
		GotoState( 'Dismounting' );
	}	

	//---------------------------------------------------------
	//	NotifyTakeHit (GetShell)
	//---------------------------------------------------------
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{
		local float ShotProtectionDist;
		MyAttacker = gbxPawn( instigatedBy );
		ShotProtectionDist = WeapDEPAK88_(WGPawn.Turret).LoaderNoShotProtectionDist;
		if (ShotProtectionDist > 0.0)
		{
			if (VSizeSquared(WGPawn.Location-MyAttacker.Location)<(ShotProtectionDist*ShotProtectionDist))
			{
				WGPawn.Controller.bDemigod = false;
			}
			else
			{
				WGPawn.Controller.bDemigod = true;
			}
		}
	}

Begin:

	if(NavigationController.bIsNavigating)
	{
		if (!IsGunnerManningGun())
			GotoState('Dismounting');  ///get off of there if there is no gunner!
		Sleep(1.0);
		GoTo('Begin');
	}
	else 
	{
		WGPawn.FlushAnimQueueChannel( 0,,true );
		WGPawn.AddAnimToQueue( 'de_88_loader_ammo_pickup', 9999, true, false, true, 1.0, 0.15, class'FlakVReloadCallback' );
		Sleep(2.0);
		bHasShell = true;
		GotoState('TransitionBackToNormal');
	}

}

//=========================================================
//	State Scripted
//=========================================================
state Scripted
{
	//---------------------------------------------------------
	//	BeginState (Scripted)
	//---------------------------------------------------------
	function BeginState()
	{
		bBracing = true;
	}
	
	function EndState() {}

	function NotifyBeginFiring() {
		WGPawn.FlushAnimQueueChannel( 0,,true );
		WGPawn.AddAnimToQueue( 'de_88_loader_reloads', WGPawn.QUEUE_COWER_IDLE_PRIORITY, true, false,,, 0.2 );
	}

	//---------------------------------------------------------
	//	NotifyStopFiring (Scripted)
	//---------------------------------------------------------
	function NotifyStopFiring() 
	{
		GotoState( 'TransitionBackToNormal' );
	}

Begin:
	WGPawn.AddAnimToQueue( WGPawn.PawnAnimInfoClass.Static.PawnIdleAnim( WGPawn ), WGPawn.QUEUE_COWER_IDLE_PRIORITY, false, true,,, 1.0 );
	Sleep( 0.1 );
	Goto( 'Begin' );
}



//=========================================================
//	State Frenzied 
//=========================================================
state Frenzied
{
	//---------------------------------------------------------
	//	BeginState (Frenzied)
	//---------------------------------------------------------
	function BeginState()
	{
		Gotostate( 'Dismounting' ); //NAC:  If this guy ever gets in a frenzied state, immediately dismount!
	}
	
}


//=========================================================
//	State FleeGrenade
//=========================================================
state FleeGrenade
{
	//---------------------------------------------------------
	//	BeginState (FleeGrenade)
	//---------------------------------------------------------
	function BeginState()
	{
		Gotostate( 'Dismounting' ); //NAC:  If this guy ever gets in a FleeGrenade state, immediately dismount!
	}
	
}


//=========================================================
//	State Dismounting
//=========================================================
state Dismounting extends ManningPak88
{
	//---------------------------------------------------------
	//	BeginState (Dismounting)
	//---------------------------------------------------------
	function BeginState()
	{
		local StaticMesh shell;
		Super.BeginState();
		WGPawn.Controller.bDemigod = false;
			shell = StaticMesh(DynamicLoadObject("s_military_de.Weapon.88mm_shell", class 'StaticMesh'));
			WGPawn.DetachScriptedAttachment(shell,'88_Shell');

		WGPawn.Turret.StopSound( WeapDEPAK88_(WGPawn.Turret).TurretRotatingSoundHandle );
		MountController.DoMountAction( Mount_DismountPak88Loader, None, false, false, class'FlakvierlingCallback', WGPawn.Rotation );
	}

	//---------------------------------------------------------
	//	PostMindChangeTasks
	//---------------------------------------------------------
	function PostMindChangeTasks( Mind NewMind ) 
	{
		Super.PostMindChangeTasks( NewMind );

		NewMind.StartJob();
		

		MyAttacker = None;
	}
}

simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FiringControllerClass=class'FiringControllerPAK88_'
	BarrelLength = 10000.0
	bHasShell = true;
}