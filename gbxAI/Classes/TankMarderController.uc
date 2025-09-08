class TankMarderController extends TankControllerGerman
	notplaceable;


var()	TankMarder					MyTankMarder;
var()	TankMarderMainGunController	MyMainGunController;

// enemy targeting stuff...
var()	Actor	MainGunTarget;


function Possess(Pawn aPawn)
{
	Log( name $ ".(TankMarderController).Possess( " $ aPawn.name $ " )", 'Tank' );

	Super.Possess(aPawn);

	if ((aPawn == None) || (TankMarder(aPawn) == None))
	{
		Log(name $ ".Possess() - WARNING! TankMarderController's Pawn is NOT a TankMarder!!!");
	}
	else
	{
		MyTankMarder = TankMarder(aPawn);

		MyMainGunController = spawn(class'TankMarderMainGunController', self);
		if (MyMainGunController == None)
			Log( name $ ".(TankMarderController).Possess() - ERROR Spawning TankMarderMainGunController!!!", 'Tank' );
		else
			MyMainGunController.Possess(MyTankMarder, self);

		if (bTargetForgetTimeOverride)
		{
			MyMainGunController.TargetForgetTimeLong = TargetForgetTime;
			MyMainGunController.TargetForgetTimeShort = TargetForgetTime;
		}
	}
}

function Destroyed()
{
	Log( name $ ".(TankMarderController).Destroyed()", 'Tank' );

	if (MyMainGunController != None)
		MyMainGunController.Destroy();

	super.Destroyed();
}

function Timer()
{
	Super.Timer();

	if (fPauseMovementCheckTime < Level.TimeSeconds)
	{
		fPauseMovementCheckTime = Level.TimeSeconds + 2.0f;

		bPauseMovement = false;  // stop moving and attack enemy from here

		if ( (MyMainGunController != None) && MyMainGunController.ShouldTankPause() )
		{
			bPauseMovement = true;  // stop moving and attack enemy from here
		}
	}
}

function PawnDied(Pawn P)
{
	Log( name $ ".(TankMarderController).PawnDied()", 'Tank' );

	Super.PawnDied(P);
}

function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
{
//	Log( name $ "(" $ Pawn.name $ ").NotifyTakeHit( " $ InstigatedBy.name $ " )", 'Tank' );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	if (MyMainGunController != None)
		MyMainGunController.NotifyTakeHit(InstigatedBy, HitLocation, Damage, damageType, Momentum);

	Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );
}

function SeePawn( Pawn Seen )
{
//	Log( name $ "(" $ Pawn.name $ ").SeePawn( " $ Seen.name $ " )", 'Tank' );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	if (MyMainGunController != None)
		MyMainGunController.SeePawn(Seen);

	Super.SeePawn(Seen);
}

function SeePawnKilled( Pawn Seen, Pawn Killer )
{
//	Log( name $ "(" $ Pawn.name $ ").SeePawnKilled( " $ Seen.name $ " )", 'Tank' );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	// Seeing your friends get killed.
	if (MyMainGunController != None)
		MyMainGunController.SeePawnKilled(Seen, Killer);

	Super.SeePawnKilled(Seen, Killer);
}

function SeePawnHit( Pawn Seen )
{
//	Log( name $ "(" $ Pawn.name $ ").SeePawnHit( " $ Seen.name $ " )", 'Tank' );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	if (MyMainGunController != None)
		MyMainGunController.SeePawnHit(Seen);

	Super.SeePawnHit(Seen);
}

function HearNoise( float Loudness, Actor NoiseMaker )
{
//	Log( name $ "(" $ Pawn.name $ ").HearNoise( " $ Loudness $ ", " $ NoiseMaker.name $ " )", 'Tank' );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	if (MyMainGunController != None)
		MyMainGunController.HearNoise(Loudness, NoiseMaker);

	Super.HearNoise(Loudness, NoiseMaker);
}

function SeePlayer( Pawn Seen )
{
//	Log( name $ "(" $ Pawn.name $ ").SeePlayer( " $ Seen.name $ " )", 'Tank' );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	if (MyMainGunController != None)
		MyMainGunController.SeePlayer(Seen);

	Super.SeePlayer(Seen);
}

function SeeExplosion( Pawn Instigator )
{
//	Log( name $ "(" $ Pawn.name $ ").SeeExplosion( " $ Instigator.name $ " )", 'Tank' );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	// Seeing shit get blown up.
	if (MyMainGunController != None)
		MyMainGunController.SeeExplosion(Instigator);

	Super.SeeExplosion(Instigator);
}

function NotifyTargetOrder(Unit targetUnit)
{
	local int i;

	// notify this member about all Targets in the targetUnit...
	for (i = 0; i < targetUnit.NumMembers; i++)
	{
		if (MyMainGunController != None)
			MyMainGunController.AddTarget( targetUnit.Members[i] );
	}
}

function NotifyAssaultOrder(Unit targetUnit)
{
	local int i;

	// notify this member about all Targets in the targetUnit...
	for (i = 0; i < targetUnit.NumMembers; i++)
	{
		if (MyMainGunController != None)
			MyMainGunController.AddTarget( targetUnit.Members[i] );
	}
}

function ConsiderPossibleEnemy( Pawn possibleEnemy )
{
	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	if (MyMainGunController != None)
		MyMainGunController.ConsiderPossibleEnemy(possibleEnemy, false);
}

event float GetTargetExposureToMe( Pawn aThreat )
{
	return MyMainGunController.GetTargetExposureToMe(aThreat);
}

function bool EnemiesAreRecentlyVisible()
{
	if (bIsInScriptedMode)
		return false;  // don't do anything if under scripted control

	if (MyMainGunController.EnemiesAreRecentlyVisible())
		return true;

	return false;
}

function bool NoEnemiesVisibleForAWhile()
{
	if (bIsInScriptedMode)
		return true;  // don't do anything if under scripted control

	if (MyMainGunController != None)
	{
		if (!MyMainGunController.NoEnemiesVisibleForAWhile())
			return false;
	}

	return true;
}

function gbxPawn GetHuntingEnemy(out vector LastKnownLocation, out vector FirstHiddenLocation)
{
	local gbxPawn HuntingEnemy;

	if (MyMainGunController != None)
	{
		HuntingEnemy = MyMainGunController.GetHuntingEnemy(LastKnownLocation, FirstHiddenLocation);

		if (HuntingEnemy != None)
			return HuntingEnemy;
	}

	return None;
}

function ResetTurret(float DeltaTime)
{
	// nothing to do
}

function Rotator GetMainGunWorldRotation()
{
	local rotator GunRotation;

	GunRotation.Pitch = MyTankMarder.Rotation.Pitch + MyTankMarder.MainGunPitch;
	GunRotation.Yaw = MyTankMarder.Rotation.Yaw;
	GunRotation.Roll = 0;

	return GunRotation;
}

function HandleTrackingTarget(float DeltaTime)
{
	if ( bIsPausing )
	{
		if (PauseTime > Level.Timeseconds)
			return;

		bIsPausing = false;
	}

	MyMainGunController.TrackMainGunTarget(DeltaTime, TargetAimLocation);

	if (MyMainGunController.bIsYawOnTarget)
	{
		if (bIsRotatingToTheLeft)
		{
			bIsRotatingToTheLeft = false;

			RotationYawDelta = (CenteredYawRotation + (LookingForEnemyRotateYawMax * 65536.0 / 360.0)) & 65535;

			TempRot = MyTank.Rotation;
			TempRot.Yaw = RotationYawDelta;

			TargetAimLocation = MyTank.Location + Vector(TempRot) * 1000.0f;
		}
		else
		{
			bIsRotatingToTheLeft = true;

			RotationYawDelta = (CenteredYawRotation - (LookingForEnemyRotateYawMax * 65536.0 / 360.0)) & 65535;

			TempRot = MyTank.Rotation;
			TempRot.Yaw = RotationYawDelta;

			TargetAimLocation = MyTank.Location + Vector(TempRot) * 1000.0f;
		}

		bIsPausing = true;
		PauseTime = Level.TimeSeconds + 0.5 + FRand() * 0.3;
	}
}

function HandleGrenadePlanted(float DeltaTime)
{
	MyMainGunController.TrackMainGunTarget(DeltaTime, TargetAimLocation);

	if (MyMainGunController.bIsYawOnTarget)
	{
		if (bIsRotatingToTheLeft)
		{
			bIsRotatingToTheLeft = false;

			RotationYawDelta = (CenteredYawRotation + (GrenadePlantedRotateYawMax * 65536.0 / 360.0)) & 65535;

			TempRot = MyTank.Rotation;
			TempRot.Yaw = RotationYawDelta;

			TargetAimLocation = MyTank.Location + Vector(TempRot) * 1000.0f;
		}
		else
		{
			bIsRotatingToTheLeft = true;

			RotationYawDelta = (CenteredYawRotation - (GrenadePlantedRotateYawMax * 65536.0 / 360.0)) & 65535;

			TempRot = MyTank.Rotation;
			TempRot.Yaw = RotationYawDelta;

			TargetAimLocation = MyTank.Location + Vector(TempRot) * 1000.0f;
		}
	}
}

function bool TankHasEnemy()
{
	if (MyMainGunController != None)
	{
		if (MyMainGunController.ndxEnemyInQueue >= 0)
			return true;
	}

	return false;
}


defaultproperties
{
	LookingForEnemyRotateYawMax=15.0  // in degrees
	GrenadePlantedRotateYawMax=10.0  // in degrees
}
