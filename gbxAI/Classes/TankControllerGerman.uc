class TankControllerGerman extends TankController
	abstract;

var()	float	ThinkIntervalMin;
var()	float	ThinkIntervalMax;
var()	float	ThinkInterval;

// misc. state variables
var()	bool	bEnemiesRecentlyVisible;
var()	gbxPawn HuntingEnemy;
var()	vector	HuntingEnemyLastKnownLocation;
var()	vector	HuntingEnemyFirstHiddenLocation;
var()	bool	bIsHardTarget;
var()	ActorLite BestNavPoint;

var()	bool	bIsLookingForEnemy;
var()	float	LookingForEnemyStartTime;
var()	float	LookingForEnemyTimeout;
var()	float	LookingForEnemyRotateYawMax;	// how many degrees do we rotate the turret back and forth when 'Hunting'?
var()	float	GrenadePlantedRotateYawMax;		// how many degrees do we rotate the turret back and forth when grenade planted?
var()	bool	bHasStartedRotating;
var()	bool	bIsRotationComplete;
var()	int		CenteredYawRotation;	// Yaw of rotation when at centered position
var()	int		RotationYawDelta;
var()	bool	bIsRotatingToTheLeft;
var		rotator	TempRot;
var()	vector	TargetAimLocation;		// for rotating turret/body left and right
var()	bool	bIsPausing;
var()	float	PauseTime;
var()	bool	bIsResettingTurret;
var()	bool	bTickDisabled;
var()	bool	bWasCommanderAlive;
var()	int		PreviousTankHealth;
var()	float	PanickedStopTime;		// time when switching from Panicked state to Befuddled
var()	float	PanickedSteering;
var()	float	OriginalMaxThrust;
var()	float	PanickedDurationMin;
var()	float	PanickedDurationDelta;
var()	float	BefuddledEndTime;
var()	float	BefuddledDuration;


function Timer()
{
	// this is needed because we want the 'state' Timer to call this function (which can be overridden by derrived classes)
	Super.Timer();
}

function MoveToDestination(ActorLite NewDestination)
{
	// German tanks that are nearly dead (1 unit of health) can't move...
	if ((MyTank.Health <= 1) && (!MyTank.bGermanTanksDontStopAtOneHealth))
		return;

	Super.MoveToDestination(NewDestination);
}

function bool RotateTowardTarget(Actor Target, optional bool bOverrideNavCheck)
{
	// German tanks that are nearly dead (1 unit of health) can't move...
	if ((MyTank.Health <= 1) && (!MyTank.bGermanTanksDontStopAtOneHealth))
		return false;

	return Super.RotateTowardTarget(Target);
}

function bool RotateTowardLocation(vector RotLocation, optional bool bOverrideNavCheck)
{
	// German tanks that are nearly dead (1 unit of health) can't move...
	if ((MyTank.Health <= 1) && (!MyTank.bGermanTanksDontStopAtOneHealth))
		return false;

	return Super.RotateTowardLocation(RotLocation);
}

function bool EnemiesAreRecentlyVisible()
{
	// override this function in the derived classes
	Log(name $ ".EnemiesAreRecentlyVisible() - YOU FORGOT TO OVERRIDE THIS FUNCTION!!!");
	return false;
}

function bool NoEnemiesVisibleForAWhile()
{
	// override this function in the derived classes
	Log(name $ ".NoEnemiesVisibleForAWhile() - YOU FORGOT TO OVERRIDE THIS FUNCTION!!!");
	return true;
}

function gbxPawn GetHuntingEnemy(out vector LastKnownLocation, out vector FirstHiddenLocation)
{
	// override this function in the derived classes
	Log(name $ ".GetHuntingEnemy() - YOU FORGOT TO OVERRIDE THIS FUNCTION!!!");
	return None;
}

function DecideState()
{
	// Intentionally blank in global.
}

function ResetTurret(float DeltaTime)
{
	// override this function in the derived classes
	Log(name $ ".ResetTurret() - YOU FORGOT TO OVERRIDE THIS FUNCTION!!!");
}

function HandleTrackingTarget(float DeltaTime)
{
	// override this function in the derived classes
	Log(name $ ".HandleTrackingTarget() - YOU FORGOT TO OVERRIDE THIS FUNCTION!!!");
}

function GrenadeHasBeenPlanted(Pawn GrenadePlanter)
{
	Log(name $ ".GrenadeHasBeenPlanted() - Grenade was planted by " $ GrenadePlanter.name, 'Tank');

	bTickDisabled = true;  // disable Tick() function until Sleep() in GrenadePlanted state is done

	GotoState('GrenadePlanted');
}

function HandleGrenadePlanted(float DeltaTime)
{
	// override this function in the derived classes
	Log(name $ ".HandleGrenadePlanted() - YOU FORGOT TO OVERRIDE THIS FUNCTION!!!");
}

function bool CheckIfCommanderDied()
{
	if ((MyTank != None) && (MyTank.CommanderPawn != None))
	{
		if (bWasCommanderAlive)
		{
			if (MyTank.CommanderPawn.Health <= 0)
			{
				bWasCommanderAlive = false;
				return true;
			}

			bWasCommanderAlive = true;
		}
	}

	return false;
}

function bool CheckIfHealthDropped()
{
	if (MyTank != None)
	{
		// check if Health changed by 2 or more...
		if ((PreviousTankHealth > 0) && ((PreviousTankHealth - MyTank.Health) >= 2))
		{
			PreviousTankHealth = MyTank.Health;
			return true;
		}

		PreviousTankHealth = MyTank.Health;
	}

	return false;
}

function NotifyFormationCenterChange()
{
	// only allow formation center change orders in Idle, Combat, Hunting or Scripted state...
	if ((GetStateName() == 'Idle') ||
		(GetStateName() == 'Combat') ||
		(GetStateName() == 'Hunting') ||
		(GetStateName() == 'Scripted'))
	{
		Super.NotifyFormationCenterChange();

		if (GetStateName() == 'Hunting')
		{
			GotoState('Idle');
		}
	}
}


auto state Idle  // we are idle, tank commander exposes himself here...
{
	function SeeEnemy()
	{
		Global.SeeEnemy();
		GotoState('Combat');
		return;
	}

	function DecideState() 
	{
		local bool bCommanderDied, bHealthDropped;

		// you need to do both of these BEFORE checking the status so that if both happen at once, you don't
		// do one of them, then come back and later do the other one of them...
		bCommanderDied = CheckIfCommanderDied();
		bHealthDropped = CheckIfHealthDropped();

		if (bCommanderDied || bHealthDropped)
		{
			GotoState('Panicked');  // tank panics when commander killed or health drops rapidly
		}
	}

	function Timer()
	{
		Global.Timer();

		if (bIsInScriptedMode)
		{
			GotoState('Scripted');
			return;
		}

		if ((BefuddledEndTime > 0.0) && (BefuddledEndTime < Level.TimeSeconds))
		{
			bCheckForPawnsInTheWay = true;  // check for Pawns in the way
			MyTank.bCrushFriendlyPawns = false;  // ...and don't run over friendlies
			BefuddledEndTime = 0.0f;
		}

		DecideState();
	}

Begin:
	Log(name $ ".state Idle - Begin: at Level.TimeSeconds = " $ Level.TimeSeconds, 'Tank');
}


state Combat  // we are in combat shooting at an enemy...
{
	function DecideState() 
	{
		local bool bCommanderDied, bHealthDropped;

		// you need to do both of these BEFORE checking the status so that if both happen at once, you don't
		// do one of them, then come back and later do the other one of them...
		bCommanderDied = CheckIfCommanderDied();
		bHealthDropped = CheckIfHealthDropped();

		if (bCommanderDied || bHealthDropped)
		{
			GotoState('Panicked');  // tank panics when commander killed or health drops rapidly
		}

		// have we not seen any enemies for a while?...
		bEnemiesRecentlyVisible = EnemiesAreRecentlyVisible();

		if (bEnemiesRecentlyVisible)
		{
			// let tank commander know that there are still enemies around...
			SeeEnemy();
		}
		else
		{
			// if any enemies are being ignored, get the one we should hunt...
			HuntingEnemy = GetHuntingEnemy(HuntingEnemyLastKnownLocation, HuntingEnemyFirstHiddenLocation);

			Log(name $ ".state Combat - No recently visible enemies, HuntingEnemy = " $ HuntingEnemy, 'Tank');

			if ( HuntingEnemy != None )
			{
				GotoState( 'Hunting' );
				return;
			}
			else
			{
				GotoState( 'Idle' );
				return;
			}
		}
	}

	function Timer()
	{
		Global.Timer();

		if (bIsInScriptedMode)
		{
			GotoState('Scripted');
			return;
		}

		if ((BefuddledEndTime > 0.0) && (BefuddledEndTime < Level.TimeSeconds))
		{
			bCheckForPawnsInTheWay = true;  // check for Pawns in the way
			MyTank.bCrushFriendlyPawns = false;  // ...and don't run over friendlies
			BefuddledEndTime = 0.0f;
		}

		DecideState();
	}

Begin:
	Log(name $ ".state Combat - Begin: at Level.TimeSeconds = " $ Level.TimeSeconds, 'Tank');
}


state Hunting  // we are hunting an enemy...
{
	function Tick(float deltaTime)
	{
		Super.Tick(deltaTime);

		if ( bIsNavigating )
		{
			ResetTurret(deltaTime);
		}

		if ( bIsRotationComplete )
		{
			HandleTrackingTarget(deltaTime);  // rotate main gun or body to track a "target"
		}
	}

	function SetContactedTarget()
	{
		// a target has been seen
		Log(name $ ".state Hunting - SetContactedTarget()", 'Tank');

		if (bIsNavigating)		// stop moving (if still moving)
			StopNavigating();

		Global.SeeEnemy();
		GotoState('Combat');
		return;
	}

	function HandleLookingForEnemy()
	{
		// rotate the tank's body to face the direction the enemy disappeared in and
		// rotate the turret back and forth as though "looking for the enemy"...

		if ( !bIsRotating && !bHasStartedRotating)
		{
			bHasStartedRotating = true;
			bIsRotationComplete = false;
			RotateTowardLocation(HuntingEnemyFirstHiddenLocation);
		}

		if ( !bIsRotating && !bIsRotationComplete )
		{
			bIsRotationComplete = true;

			CenteredYawRotation = MyTank.Rotation.Yaw;

			if (FRand() < 0.5)
			{
				bIsRotatingToTheLeft = true;  // rotate left, then right
				RotationYawDelta = (CenteredYawRotation - (LookingForEnemyRotateYawMax * 65536.0 / 360.0)) & 65535;
			}
			else
			{
				bIsRotatingToTheLeft = false;  // rotate right, then left
				RotationYawDelta = (CenteredYawRotation + (LookingForEnemyRotateYawMax * 65536.0 / 360.0)) & 65535;
			}

			TempRot = MyTank.Rotation;
			TempRot.Yaw = RotationYawDelta;

			TargetAimLocation = MyTank.Location + Vector(TempRot) * 1000.0f;

			bIsPausing = false;  // not pausing yet
		}
	}

	function DecideState() 
	{
		local bool bCommanderDied, bHealthDropped;

		// you need to do both of these BEFORE checking the status so that if both happen at once, you don't
		// do one of them, then come back and later do the other one of them...
		bCommanderDied = CheckIfCommanderDied();
		bHealthDropped = CheckIfHealthDropped();

		if (bCommanderDied || bHealthDropped)
		{
			GotoState('Panicked');  // tank panics when commander killed or health drops rapidly
			return;
		}

		if ( bIsNavigating )
			return;

		if ( !bIsLookingForEnemy )
		{
			bIsLookingForEnemy = true;  // we are now looking for enemy

			LookingForEnemyStartTime = Level.TimeSeconds;
		}

		if ((LookingForEnemyStartTime + LookingForEnemyTimeout) < Level.TimeSeconds)
		{
			Log(name $ ".state Hunting - Looking for enemy timed out, going to Idle", 'Tank');

			GotoState( 'Idle' );  // timed out looking for enemy
			return;
		}
		else
		{
			HandleLookingForEnemy();
		}
	}

	function Timer()
	{
		Global.Timer();

		if (bIsInScriptedMode)
		{
			GotoState('Scripted');
			return;
		}
		if ((BefuddledEndTime > 0.0) && (BefuddledEndTime < Level.TimeSeconds))
		{
			bCheckForPawnsInTheWay = true;  // check for Pawns in the way
			MyTank.bCrushFriendlyPawns = false;  // ...and don't run over friendlies
			BefuddledEndTime = 0.0f;
		}

		// let tank commander know that there are still enemies around...
		SeeEnemy();

		DecideState();
	}

Begin:
	Log(name $ ".state Hunting - Begin: at Level.TimeSeconds = " $ Level.TimeSeconds, 'Tank');

	// find a tank friendly NavigationPoint near the HuntingEnemy's last known location...
	BestNavPoint = GetBestTankDestination(HuntingEnemyLastKnownLocation, 0.0f);

	if (BestNavPoint != None)
	{
		Log(name $ ".state Hunting - BestNavPoint = " $ BestNavPoint, 'Tank');

		bPauseMovement = false;
		bDontPause = false;

		MoveToDestination(BestNavPoint);

		bIsLookingForEnemy = false;  // not looking yet until reached destination
		bHasStartedRotating = false;  // haven't started rotating back and forth yet
		bIsRotationComplete = false;

		bIsResettingTurret = true;  // reset the turret while navigating
	}
	else
	{
		Log(name $ ".state Hunting - BestNavPoint = None, going to Idle", 'Tank');

		// can't get closer to the enemy, just go back to Idle state...
		GotoState( 'Idle' );
	}
}


state GrenadePlanted  // a grenade has been thrown in the tank...
{
	function Tick(float deltaTime)
	{
		Super.Tick(deltaTime);

		if (bTickDisabled)
			return;

		HandleGrenadePlanted(deltaTime);  // rotate main gun or body to track a "target"
	}

	function Timer()
	{
		Global.Timer();

		if (bIsInScriptedMode)
		{
			GotoState('Scripted');
			return;
		}

		if ((BefuddledEndTime > 0.0) && (BefuddledEndTime < Level.TimeSeconds))
		{
			bCheckForPawnsInTheWay = true;  // check for Pawns in the way
			MyTank.bCrushFriendlyPawns = false;  // ...and don't run over friendlies
			BefuddledEndTime = 0.0f;
		}

		// tell tank commander to go inside tank...
		SeeEnemy();
	}

Begin:
	Log(name $ ".state GrenadePlanted - Begin: at Level.TimeSeconds = " $ Level.TimeSeconds, 'Tank');

	bRotateToFaceEnemy = false;

	StopRotating();		// stop rotating
	StopNavigating();	// stop navigating

	Sleep(7.0);  // wait for planting grenade animation to finish

	CenteredYawRotation = GetMainGunWorldRotation().Yaw;

	if (FRand() < 0.5)
	{
		bIsRotatingToTheLeft = true;  // rotate left, then right
		RotationYawDelta = (CenteredYawRotation - (GrenadePlantedRotateYawMax * 65536.0 / 360.0)) & 65535;
	}
	else
	{
		bIsRotatingToTheLeft = false;  // rotate right, then left
		RotationYawDelta = (CenteredYawRotation + (GrenadePlantedRotateYawMax * 65536.0 / 360.0)) & 65535;
	}

	TempRot = MyTank.Rotation;
	TempRot.Yaw = RotationYawDelta;

	TargetAimLocation = MyTank.Location + Vector(TempRot) * 1000.0f;

	bTickDisabled = false;
}


state Panicked  // tank is in panicked mode...
{
	function Timer()
	{
		Global.Timer();

		if (bIsInScriptedMode)
		{
			GotoState('Scripted');
			return;
		}

		// tell tank commander to go inside tank...
		SeeEnemy();

		if (PanickedStopTime < Level.TimeSeconds)
		{
			StopRotating();		// stop turning and moving
			StopNavigating();

			MyTank.MaxThrust = OriginalMaxThrust;

			BefuddledEndTime = Level.TimeSeconds + BefuddledDuration;
			bCheckForPawnsInTheWay = false;  // don't check for Pawns in the way
			MyTank.bCrushFriendlyPawns = true;

			GotoState('Idle');
			return;
		}
	}

Begin:
	Log(name $ ".state Panicked - Begin: at Level.TimeSeconds = " $ Level.TimeSeconds, 'Tank');

	bRotateToFaceEnemy = false;

	StopRotating();		// stop rotating
	StopNavigating();	// stop navigating

	PanickedStopTime = Level.TimeSeconds + PanickedDurationMin + (FRand() * PanickedDurationDelta);

	OriginalMaxThrust = MyTank.MaxThrust;

	MyTank.MaxThrust = OriginalMaxThrust * 0.5;

	PanickedSteering = 0.2 + (FRand() * 0.1);

	if (FRand() < 0.5)
		MyTank.Steering = PanickedSteering;
	else
		MyTank.Steering = -PanickedSteering;

	MyTank.Throttle = -1.0f;
}


defaultproperties
{
	ThinkIntervalMin=0.05
	ThinkIntervalMax=0.2

	LookingForEnemyTimeout=20.0			// how long to wait after hunting for enemy before going back to Idle state
	LookingForEnemyRotateYawMax=0.0		// this should be overridden in each German tank class
	GrenadePlantedRotateYawMax=0.0			// this should be overridden in each German tank class

	bWasCommanderAlive=true

	PreviousTankHealth=0  // not set yet
	PanickedDurationMin=4.0
	PanickedDurationDelta=1.0
	BefuddledEndTime=0.0
	BefuddledDuration=3.0  // how long to stay Befuddled after being in the Panicked state (in seconds)
}

