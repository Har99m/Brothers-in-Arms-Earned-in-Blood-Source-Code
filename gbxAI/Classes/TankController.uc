class TankController extends gbxAIController
	abstract
	native;

var()	Tank		MyTank;

// navigation stuff...
var		float		TickTime;
var()	bool		bIsNavigating;
var()	ActorLite	aDestination;		// goal destination while navigating
var()	bool    	bIsNavPointSet;		// have we determined the navitation destination and/or navigation path yet?
var()	ActorLite	NavPathNode;		// current PathNode actor in the navigation path
var()	ActorLite	MyGoalNavPoint;		// where the tank is heading towards when navigating (so other tanks will know about it)
var()	bool		bCheckForPawnsInTheWay;
var		float		fCheckPawnsInTheWayTime;  // the next time we should check to see if we are about to run over Pawns
var()	bool		bIsRotating;
var()	bool		bRotateToFaceEnemy;	// set to true when the tank should constantly rotate to keep front towards enemy
var()	Actor		EnemyRotateToFace;
var()	bool		bIsPlayerMounting;
var()	float		RotateToFaceDistance;	// target must be closer than this distance to keep rotating front towards enemy
var()	float		fLastRotateToFaceTraceTime;
var()	float		fRotateToFaceHaltTime;	// keep setting the Throttle to zero until this time has passed
var()	float		fRotateToFaceCheckTime;	// time when we should check if we need to stop and rotate to face enemy

var()	bool		bNoEnemies;			// set to true if you don't want the tank shooting at enemies
var()	bool		bNoTargetPlayer;	// set to true to target anything but the player
var()	bool		bPauseMovement;			// set to true if the tank has an enemy and it should pause to fire at enemy
var()	float		fPauseMovementCheckTime;	// the next time when we should check if we should pause
var()	bool		bDontPause;				// if set, don't stop moving while on the way to a destination (i.e. to face an enemy)

// stuff from Mind...
var()	float		TimerInterval;
var()	float		CombatRadius_Deadlock;

// automatic corner point generation stuff...
var()	bool		bNeedsToDropCornerPoints;
var()	float		CornerPointDropTime;

// state stuff...
var()	float	SightRadiusWithCommander;
var()	float	SightRadiusWithoutCommander;
var()	float	HearingThresholdWithCommander;  // this gets squared in UnController::CanHear()
var()	float	HearingThresholdWithoutCommander;  // this gets squared in UnController::CanHear()
var()	float	AlertnessWithCommander;  // applies to hearing (range -1.0 to 1.0)
var()	float	AlertnessWithoutCommander;  // applies to hearing (range -1.0 to 1.0)

var()	float	BestDestClampedMaxDistance;  	// clamped maximum distance for scoring NavPoints when assaulting unit
var()	float	BestDestScoreDistanceScalar;  	// how much to scale Distance score
var()	float	BestDestScoreVantageScalar;		// how much to scale Vantage on Assaulted Unit score
var()	float	BestDestScoreSuppressionScalar;	// how much to scale Suppression of Assaulted Unit score (if no vantage, can we at least suppress them?)
var()	float	BestDestScoreNearbyScalar;		// how much to scale Distance from tank's current location score

var()	bool	bIsInScriptedMode;
var()	bool	bKeepRotatingTowardsTarget;

// allow level designers to override the tank gun controller values for these...
var() bool		bTargetForgetTimeOverride;
var() float		TargetForgetTime;


native function ActorLite TankFindPathToward(ActorLite anActor, optional bool bWeightDetours);
native latent function TankMoveToward(ActorLite NewTarget, optional float DestinationOffset );
native latent function TankFinishRotation();
native function ActorLite GetNearestTankFriendlyNavpoint( ActorLite FormC );
native function ActorLite GetBestTankDestination(vector Location, float IdealDistance, optional float MaxDistance);


function PostNetBeginPlay()
{
	local float ThinkStart;

	Super.PostNetBeginPlay();

	Level.MessageManager.AddListener( Self );

	TimerInterval = Level.AIMaxThinkInterval;
	ThinkStart = 1 + Level.AIGetNextThinkStart();

	log( Name $ ".PostNetBeginPlay() - Thinking will be delayed " $ ThinkStart $ " sec.", 'Tank' );

	SetTimer( ThinkStart, true );
}

function Possess(Pawn aPawn)
{
	local int index;
	local vector Offset;
	local rotator CP_Rot;
	local vector RotX, RotY, RotZ;

	Super.Possess(aPawn);

	MyTank = Tank( aPawn );

	if (MyTank == None)
	{
		Log(name $ ".Possess() - WARNING! TankController's Pawn is NOT a Tank!!!");
	}

	// Lock position to the pawn's position
	SetLocation( aPawn.Location );
	SetBase( aPawn );

	// the tank is its own driver (needed because some code checks if there's no driver)
	MyTank.Driver = MyTank;

	// Tanks need 360 degrees of peripheral vision since gun "controllers" aren't
	// derived from the Controller class (and thus if the turret is rotated to face
	// the rear of the tank, the tank won't be able to "see" something at its rear)
	MyTank.PeripheralVision = -1.0;

	// always use the "With Commander" settings since some tanks are spawned without commanders due to memory contraints
	MyTank.SightRadius = SightRadiusWithCommander;
	MyTank.HearingThreshold = HearingThresholdWithCommander;
	MyTank.Alertness = AlertnessWithCommander;

	TickTime = 0.0f;
	bIsNavigating = false;
	bIsRotating = false;
	bIsPlayerMounting = false;
	bCheckForPawnsInTheWay = true;
	MyGoalNavPoint = None;
	fLastRotateToFaceTraceTime = 0.0f;
	fRotateToFaceHaltTime = 0.0f;
	fPauseMovementCheckTime = Level.TimeSeconds;
	bDontPause = false;

	GetAxes(MyTank.Rotation,RotX,RotY,RotZ);

	for (index = 0; index < 8; index++)
	{
		Offset = MyTank.CornerPointOffset[index].X * RotX + MyTank.CornerPointOffset[index].Y * RotY + MyTank.CornerPointOffset[index].Z * RotZ;

		CP_Rot = MyTank.Rotation;
		CP_Rot.Yaw = (CP_Rot.Yaw + MyTank.CornerPointYawRotation[index]) & 65535;

		MyTank.MyCornerPoints[index] = Spawn(class'TankCornerPoint',,, MyTank.Location + Offset, CP_Rot);

		if (MyTank.CornerPointIsLeftCorner[index] != 0)
			MyTank.MyCornerPoints[index].IsLeftCorner = true;
		else
			MyTank.MyCornerPoints[index].IsLeftCorner = false;

		MyTank.MyCornerPoints[index].bHardAttach = true;
		MyTank.MyCornerPoints[index].SetBase(MyTank);

		MyTank.MyCornerPoints[index].bVehicleBlocked = false;
	}

	bNeedsToDropCornerPoints = true;
}

function UnPossess()
{
	local int index;

	MyTank.Driver = None;  // no one is driving this tank now

	MyGoalNavPoint = None;

	// remove any corner points...
	for (index = 0; index < 8; index++)
	{
		if (MyTank.MyCornerPoints[index] != None)
		{
			MyTank.MyCornerPoints[index].Destroy();
		}
	}

	Super.UnPossess();
}

function Timer()
{
	local int index;

	if (TimerRate != TimerInterval)
		SetTimer( TimerInterval, true );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	// update SightRadius, HearingThreshold and Alertness based on health of commander...
	if ((MyTank != None) && (MyTank.CommanderPawn != None) &&
		(MyTank.CommanderPawn.Health > 0) && (!MyTank.CommanderPawn.bHatchClosing))
	{
		MyTank.SightRadius = SightRadiusWithCommander;
		MyTank.HearingThreshold = HearingThresholdWithCommander;
		MyTank.Alertness = AlertnessWithCommander;
	}
	else if (MyTank.bSpawnCommander)  // if tank has a commander, but he's dead, or closed up inside the hatch, visibility is reduced
	{
		MyTank.SightRadius = SightRadiusWithoutCommander;
		MyTank.HearingThreshold = HearingThresholdWithoutCommander;
		MyTank.Alertness = AlertnessWithoutCommander;
	}

	if (bNeedsToDropCornerPoints)
	{
		if (bIsNavigating || bIsRotating)
		{
			CornerPointDropTime = Level.TimeSeconds + 2.0;
		}
		else if (CornerPointDropTime < Level.TimeSeconds)
		{
			bNeedsToDropCornerPoints = false;

			// enable any previously dropped corner points...
			for (index = 0; index < 8; index++)
			{
				if (MyTank.MyCornerPoints[index] != None)
				{
					SetCornerPointsCoverBits();

					MyTank.MyCornerPoints[index].bVehicleBlocked = false;
				}
			}

			AddCornerPointsToNavPointCaches();
		}
	}
}

function AddCornerPointsToNavPointCaches()
{
	local UnitController UC;
	local int index, my_index;
	local vector FC_Loc;  // formation center location
	local float distance;
	local bool bVisible;

	// loop through all UnitController actors and add this tanks TankCornerPoints to the cache...
	ForEach DynamicActors(class'UnitController', UC)
	{
		if ((UC.MyUnit != None) && (UC.MyUnit.FormationCenter != None))
		{
			for (my_index = 0; my_index < 8; my_index++)
			{
				FC_Loc = GetLocation(UC.MyUnit.FormationCenter);

				if (MyTank.MyCornerPoints[my_index] != None)
				{
					distance = VSize(FC_Loc - MyTank.MyCornerPoints[my_index].Location);

					if (distance < UC.MyUnit.FormationRadius)
					{
						index = UC.FormationNavPointCache.Length;
						UC.FormationNavPointCache.Length = index + 1;

						bVisible = FastTrace(FC_Loc, MyTank.MyCornerPoints[my_index].Location);

						UC.FormationNavPointCache[index].NavPoint = MyTank.MyCornerPoints[my_index];
						UC.FormationNavPointCache[index].DistanceLinear = distance;
						UC.FormationNavPointCache[index].bCanSeeFormationCenter = bVisible;
					}
				}
			}
		}
	}
}

function SetCornerPointsCoverBits()
{
	local int index;
	local int Yaw;
	local int bits;

	for (index = 0; index < 8; index++)
	{
		if (MyTank.MyCornerPoints[index] != None)
		{
			// add the tank's current Yaw to the CornerPointYawRotation and add 180 degrees
			// (since CornerPoints point away from the wall that provides cover)...

			Yaw = MyTank.Rotation.Yaw & 65535;
			Yaw = (Yaw + MyTank.CornerPointYawRotation[index] + 32768) & 65535;

			if ((Yaw > 61440) || (Yaw <= 4096))
				bits = 128 + 1 + 2;  // sector 7, 0, and 1
			else if ((Yaw > 4096) && (Yaw <= 12288))
				bits = 1 + 2 + 4;  // sector 0, 1, and 2
			else if ((Yaw > 12288) && (Yaw <= 20480))
				bits = 2 + 4 + 8;  // sector 1, 2, and 3
			else if ((Yaw > 20480) && (Yaw <= 28672))
				bits = 4 + 8 + 16;  // sector 2, 3, and 4
			else if ((Yaw > 28672) && (Yaw <= 36864))
				bits = 8 + 16 + 32;  // sector 3, 4, and 5
			else if ((Yaw > 36864) && (Yaw <= 45056))
				bits = 16 + 32 + 64;  // sector 4, 5, and 6
			else if ((Yaw > 45056) && (Yaw <= 53248))
				bits = 32 + 64 + 128;  // sector 5, 6, and 7
			else
				bits = 64 + 128 + 1;  // sector 6, 7, and 0

			if (MyTank.CornerPointIsStandingCorner[index] != 0)
				MyTank.MyCornerPoints[index].SetCoverBits(0, bits, bits);
			else
				MyTank.MyCornerPoints[index].SetCoverBits(0, bits, 0);
		}
	}
}

function PawnDied(Pawn P)
{
	local PerceptionPawnDied percep;

	Log( name $ "(" $ Pawn.name $ ").PawnDied( " $ P.name $ " )", 'Tank' );

	// stop any tank movement...
	MyTank.Steering = 0.0f;
	MyTank.Throttle = 0.0f;
	MyTank.Rise = 0.0f;

	percep = new( None ) class'PerceptionPawnDied';
	percep.PawnDied = P;
	P.PostGBXMessage( percep );

/* TODO: QUESTION??? SHOULD AI SOLDIERS USE DEAD TANK CORNERPOINTS?  IF NOT, UNCOMMENT OUT THE FOLLOWING CODE...
	MyTank.RemoveCornerPointsFromNavPointCaches();

	// remove any corner points...
	for (i = 0; i < 8; i++)
	{
		if (MyTank.MyCornerPoints[i] != None)
		{
			MyTank.MyCornerPoints[i].Destroy();
		}
	}
*/

	// Pawn should leave unit.
	if (MyTank.MyUnit != None)
	{
		MyTank.MyUnit.RemoveMember( MyTank );
		MyTank.MyUnit = None;
	}

	Super.PawnDied( P );
}

function Destroyed()
{
	Log( name $ ".(TankController).Destroyed()", 'Tank' );

	// Pawn should leave unit.
	if (MyTank.MyUnit != None)
	{
		MyTank.MyUnit.RemoveMember( MyTank );
		MyTank.MyUnit = None;
	}

	Level.MessageManager.RemoveListener( Self );

	super.Destroyed();
}

//---------------------------------------------------------
//	ReceiveGBXMessage
//---------------------------------------------------------
// True == Message has been stored away for later use; caller should not delete it after calling this function.
// False == Message has *not* been stored away; caller may delete msg if necessary after calling this function.
function bool ReceiveGBXMessage( gbxMessage msg )
{
	if ( Pawn == None )
	{
		return false;
	}

//	Log( name $ "(" $ Pawn.name $ ").ReceiveGBXMessage( " $ msg.name $ " )", 'Tank' );

	if( msg.IsA( 'Perception' ))
	{
		Perception( msg ).AffectTank( Self );
	}

	return false;
}

function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
{
	local PerceptionPawnHit percep;

	Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	percep = new( None ) class'PerceptionPawnHit';
	percep.PawnHit = Pawn;
	Pawn.PostGBXMessage( percep );
}

function SeePawn( Pawn Seen )
{
	// override this in the derived classes
//	Log( name $ "(" $ Pawn.name $ ").SeePawn( " $ Seen.name $ " )", 'Tank' );
}

function SeePawnKilled( Pawn Seen, Pawn Killer )
{
	// override this in the derived classes
//	Log( name $ "(" $ Pawn.name $ ").SeePawnKilled( " $ Seen.name $ " )", 'Tank' );

	// Seeing your friends get killed.
}

function SeePawnHit( Pawn Seen )
{
	// override this in the derived classes
//	Log( name $ "(" $ Pawn.name $ ").SeePawnHit( " $ Seen.name $ " )", 'Tank' );
}

function HearNoise( float Loudness, Actor NoiseMaker )
{
	// override this in the derived classes
//	Log( name $ "(" $ Pawn.name $ ").HearNoise( " $ Loudness $ ", " $ NoiseMaker.name $ " )", 'Tank' );
}

function SeePlayer( Pawn Seen )
{
	// override this in the derived classes
//	Log( name $ "(" $ Pawn.name $ ").SeePlayer( " $ Seen.name $ " )", 'Tank' );
}

function SeeExplosion( Pawn Instigator )
{
	// override this in the derived classes
//	Log( name $ "(" $ Pawn.name $ ").SeeExplosion( " $ Seen.name $ " )", 'Tank' );

	// Seeing shit get blown up.
}


function ConsiderPossibleEnemy( Pawn possibleEnemy )
{
	// override this in the derived classes
//	Log( name $ "(" $ Pawn.name $ ").ConsiderPossibleEnemy( " $ possibleEnemy.name $ " )", 'Tank' );
}

function SetContactedTarget()
{
	// override this in the derived classes
//	Log( name $ ".SetContactedTarget() - an enemy was seen", 'Tank' );
}

event float GetTargetExposureToMe( Pawn aThreat )
{
	// override this in the derived classes
	return 0.0f;
}

function SeeEnemy()
{
	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	// we have a valid enemy
	if ((MyTank != None) && (MyTank.CommanderPawn != None))
		MyTank.CommanderPawn.SeeEnemy();
}

function ActorLite DecideDesiredDestination()
{
	local bool bIsFORMCTankFriendly;
	local bool bNavTeamCanUse;
	local ActorLite TankFriendlyFORMC;

	Log(name $ ".DecideDesiredDestination() - original FORMC = " $ MyTank.MyUnit.FormationCenter, 'Tank');

	bIsFORMCTankFriendly = false;
	bNavTeamCanUse = true;

	if (MyTank.MyUnit.FormationCenter.bIsNavigationPoint)
	{
		bIsFORMCTankFriendly = NavigationPoint(MyTank.MyUnit.FormationCenter).bTanksCanUse;
		if (NavigationPoint(MyTank.MyUnit.FormationCenter).TeamNavPoint != NAV_TeamAny)
		{
			if ((MyTank.PawnTeam == TEAM_US) &&
				(NavigationPoint(MyTank.MyUnit.FormationCenter).TeamNavPoint != NAV_TeamUS))
				bNavTeamCanUse = false;
			else if ((MyTank.PawnTeam == TEAM_German) &&
					(NavigationPoint(MyTank.MyUnit.FormationCenter).TeamNavPoint != NAV_TeamGerman))
				bNavTeamCanUse = false;
		}
	}
	else if (MyTank.MyUnit.FormationCenter.bIsNavigationPointLite)
	{
		bIsFORMCTankFriendly = NavigationPointLite(MyTank.MyUnit.FormationCenter).bTanksCanUse;
		if (NavigationPointLite(MyTank.MyUnit.FormationCenter).TeamNavPoint != NAVL_TeamAnyLite)
		{
			if ((MyTank.PawnTeam == TEAM_US) &&
				(NavigationPointLite(MyTank.MyUnit.FormationCenter).TeamNavPoint != NAVL_TeamUSLite))
				bNavTeamCanUse = false;
			else if ((MyTank.PawnTeam == TEAM_German) &&
					(NavigationPointLite(MyTank.MyUnit.FormationCenter).TeamNavPoint != NAVL_TeamGermanLite))
				bNavTeamCanUse = false;
		}
	}

	if (!bIsFORMCTankFriendly || !bNavTeamCanUse)
		TankFriendlyFORMC = GetNearestTankFriendlyNavpoint(MyTank.MyUnit.FormationCenter);
	else
		TankFriendlyFORMC = MyTank.MyUnit.FormationCenter;

	Log(name $ ".DecideDesiredDestination() - tank friendly FORMC = " $ TankFriendlyFORMC, 'Tank');

	return TankFriendlyFORMC;
}

function MoveToDestination(ActorLite NewDestination)
{
	local int index;

	if (NewDestination == None)
		return;

	aDestination = NewDestination;
	MyGoalNavPoint = aDestination;  // let other tanks know where this tank is headed

	bRotateToFaceEnemy = false;		// don't keep facing an enemy (since tank was ordered to move somewhere else)

	fCheckPawnsInTheWayTime = 0.0f;  // start checking if Pawns are in the way of the tank

	bIsNavPointSet = false;
	bIsNavigating = true;  // start moving towards desired destination

	// disable any previously dropped corner points...
	for (index = 0; index < 8; index++)
	{
		if (MyTank.MyCornerPoints[index] != None)
		{
			MyTank.MyCornerPoints[index].bVehicleBlocked = true;
			MyTank.MyCornerPoints[index].SetCoverBits(0, 0, 0);  // clear the cover bits
		}
	}

	MyTank.RemoveCornerPointsFromNavPointCaches();

	NotifyInfantryClaimingCornerPoints();

	bNeedsToDropCornerPoints = true;
}

function StopRotating()
{
	Log(name $ ".StopRotating() - called at Level.TimeSeconds = " $ Level.TimeSeconds, 'Tank');

	bIsRotating = false;	// stop rotating
	MyTank.Steering = 0.0f;
}

function StopNavigating()
{
	Log(name $ ".StopNavigating() - called at Level.TimeSeconds = " $ Level.TimeSeconds, 'Tank');

	bIsNavigating = false;

	MyTank.Steering = 0.0f;  // stop turning and moving
	MyTank.Throttle = 0.0f;

	MyTank.ClaimUnClaimNavPoints();  // claim any nearby navigation points
}

function NotifyFormationCenterChange()
{
	local ActorLite MyDest;

	MyDest = DecideDesiredDestination();

	Log(name $ ".NotifyFormationCenterChange() - MyDest = " $ MyDest, 'Tank');

	fRotateToFaceCheckTime = -1.0;  // don't keep rotating to face enemies when given a move order

	if (MyDest != None)
		MoveToDestination(MyDest);
}

function NotifyInfantryClaimingCornerPoints()
{
	local int index;
	local Pawn Claimant;

	for (index = 0; index < 8; index++)
	{
		if (MyTank.MyCornerPoints[index] != None)
		{
			Claimant = MyTank.MyCornerPoints[index].Claimant;

			if ((gbxPawn(Claimant) != None) && (Mind(Claimant.Controller) != None))
			{
				// formation center didn't really change, but this is an easy way to
				// cause them to pick a new destination from the (now modified) nav cache...
				Log(name $ ".NotifyInfantryClaimingCornerPoint() - telling " $ Mind(Claimant.Controller) $ " to move!...", 'Tank');
				Mind(Claimant.Controller).NotifyFormationCenterChange();
			}
		}
	}
}

function NotifyTargetOrder(Unit targetUnit)
{
	Log(name $ ".NotifyTargetOrder() - YOU FORGOT TO OVERRIDE THIS FUNCTION!!!");
}

function NotifyAssaultOrder(Unit targetUnit)
{
	Log(name $ ".NotifyAssaultOrder() - YOU FORGOT TO OVERRIDE THIS FUNCTION!!!");
}

function bool RotateTowardTarget(Actor Target, optional bool bOverrideNavCheck)
{
	local int index;

	// request that the tank rotate it's body towards a target...
//	Log(name $ "(" $ Pawn.name $ ").RotateTowardTarget(" $ Target.name $ ")", 'Tank');

	if (bIsNavigating && !bOverrideNavCheck)  // is the tank currently navigating towards a destination?
		return false;  // request denied

	if (Target == None)
		return false;  // just return if no target specified

	Focus = Target;

	if (!bIsRotating)
	{
		bIsRotating = true;

		// disable any previously dropped corner points...
		for (index = 0; index < 8; index++)
		{
			if (MyTank.MyCornerPoints[index] != None)
			{
				MyTank.MyCornerPoints[index].bVehicleBlocked = true;
				MyTank.MyCornerPoints[index].SetCoverBits(0, 0, 0);  // clear the cover bits
			}
		}

		MyTank.RemoveCornerPointsFromNavPointCaches();

		NotifyInfantryClaimingCornerPoints();

		bNeedsToDropCornerPoints = true;
	}

	return true;
}

function bool RotateTowardLocation(vector RotLocation, optional bool bOverrideNavCheck)
{
	local int index;

	// request that the tank rotate it's body towards a target...
//	Log(name $ "(" $ Pawn.name $ ").RotateTowardFocalPoint(" $ RotLocation $ ")", 'Tank');

	if (bIsNavigating && !bOverrideNavCheck)  // is the tank currently navigating towards a destination?
		return false;  // request denied

	Focus = None;
	FocalPoint = RotLocation;

	if (!bIsRotating)
	{
		bIsRotating = true;

		// disable any previously dropped corner points...
		for (index = 0; index < 8; index++)
		{
			if (MyTank.MyCornerPoints[index] != None)
			{
				MyTank.MyCornerPoints[index].bVehicleBlocked = true;
				MyTank.MyCornerPoints[index].SetCoverBits(0, 0, 0);  // clear the cover bits
			}
		}

		MyTank.RemoveCornerPointsFromNavPointCaches();

		NotifyInfantryClaimingCornerPoints();

		bNeedsToDropCornerPoints = true;
	}

	return true;
}

function Rotator GetMainGunWorldRotation()
{
	Log(name $ ".GetMainGunWorldRotation() - YOU FORGOT TO OVERRIDE THIS FUNCTION!!!");
	return rot(0,0,0);
}

function bool TankHasEnemy()
{
	Log(name $ ".TankHasEnemy() - YOU FORGOT TO OVERRIDE THIS FUNCTION!!!");
	return false;
}


auto state Idle
{
Begin:
	// do nothing
}


state Scripted
{
Begin:
	Log(name $ ".state Scripted - Entering Scripted state", 'Tank');

	while (bIsInScriptedMode)
	{
		Sleep(0.1);

		if (bKeepRotatingTowardsTarget)
			bIsRotating = true;  // keep setting this to true to keep tracking target
	}

	Log(name $ ".state Scripted - Leaving Scripted state", 'Tank');

	GotoState('Idle');
}


state Dead
{
	// needed to override 'Dead' state in Engine\Classes\Controller.uc file...
Begin:
	Destroy();
}


defaultproperties
{
	bHidden=true
	bIsPlayer=true

	SightRadiusWithCommander=+09000.000000
	SightRadiusWithoutCommander=+04000.000000
	HearingThresholdWithCommander=+2100.0  // this gets squared in UnController::CanHear()
	HearingThresholdWithoutCommander=+1000.0  // this gets squared in UnController::CanHear()
	AlertnessWithCommander=0.0  // applies to hearing (range -1.0 to 1.0)
	AlertnessWithoutCommander=0.0  // applies to hearing (range -1.0 to 1.0)

	TimerInterval=0.5
	CombatRadius_Deadlock=2000.0

	RotateToFaceDistance=4000.0
	bNoEnemies=false

	BestDestClampedMaxDistance=5000.0
	BestDestScoreDistanceScalar=5.0
	BestDestScoreVantageScalar=25.0
	BestDestScoreSuppressionScalar=5.0
	BestDestScoreNearbyScalar=10.0

	bIsInScriptedMode=false
	bKeepRotatingTowardsTarget=false
}

