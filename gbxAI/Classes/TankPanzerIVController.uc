class TankPanzerIVController extends TankControllerGerman
	notplaceable;


var()	TankPanzerIV					MyTankPanzerIV;
var()	TankPanzerIVMainGunController	MyMainGunController;
var()	TankPanzerIVBowGunController	MyBowGunController;

// enemy targeting stuff...
var()	Actor	MainGunTarget;
var()	Actor	BowGunTarget;


function Possess(Pawn aPawn)
{
	Log( name $ ".(TankPanzerIVController).Possess( " $ aPawn.name $ " )", 'Tank' );

	Super.Possess(aPawn);

	if ((aPawn == None) || (TankPanzerIV(aPawn) == None))
	{
		Log(name $ ".Possess() - WARNING! TankPanzerIVController's Pawn is NOT a TankPanzerIV!!!");
	}
	else
	{
		MyTankPanzerIV = TankPanzerIV(aPawn);

		MyMainGunController = spawn(class'TankPanzerIVMainGunController', self);
		if (MyMainGunController == None)
			Log( name $ ".(TankPanzerIVController).Possess() - ERROR Spawning TankPanzerIVMainGunController!!!", 'Tank' );
		else
			MyMainGunController.Possess(MyTankPanzerIV, self);

		MyBowGunController = spawn(class'TankPanzerIVBowGunController', self);
		if (MyBowGunController == None)
			Log( name $ ".(TankPanzerIVController).Possess() - ERROR Spawning TankPanzerIVBowGunController!!!", 'Tank' );
		else
			MyBowGunController.Possess(MyTankPanzerIV, self);

		if (bTargetForgetTimeOverride)
		{
			MyMainGunController.TargetForgetTimeLong = TargetForgetTime;
			MyMainGunController.TargetForgetTimeShort = TargetForgetTime;

			MyBowGunController.TargetForgetTimeLong = TargetForgetTime;
			MyBowGunController.TargetForgetTimeShort = TargetForgetTime;
		}
	}
}

function Destroyed()
{
	Log( name $ ".(TankPanzerIVController).Destroyed()", 'Tank' );

	if (MyMainGunController != None)
		MyMainGunController.Destroy();
	if (MyBowGunController != None)
		MyBowGunController.Destroy();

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
		else if ( (MyBowGunController != None) && MyBowGunController.ShouldTankPause() )
		{
			bPauseMovement = true;  // stop moving and attack enemy from here
		}
	}
}

function PawnDied(Pawn P)
{
	Log( name $ ".(TankPanzerIVController).PawnDied()", 'Tank' );

	Super.PawnDied(P);
}

function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
{
//	Log( name $ "(" $ Pawn.name $ ").NotifyTakeHit( " $ InstigatedBy.name $ " )", 'Tank' );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	if (MyMainGunController != None)
		MyMainGunController.NotifyTakeHit(InstigatedBy, HitLocation, Damage, damageType, Momentum);

	if (MyBowGunController != None)
		MyBowGunController.NotifyTakeHit(InstigatedBy, HitLocation, Damage, damageType, Momentum);

	Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );
}

function SeePawn( Pawn Seen )
{
//	Log( name $ "(" $ Pawn.name $ ").SeePawn( " $ Seen.name $ " )", 'Tank' );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	if (MyMainGunController != None)
		MyMainGunController.SeePawn(Seen);

	if (MyBowGunController != None)
		MyBowGunController.SeePawn(Seen);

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

	if (MyBowGunController != None)
		MyBowGunController.SeePawnKilled(Seen, Killer);

	Super.SeePawnKilled(Seen, Killer);
}

function SeePawnHit( Pawn Seen )
{
//	Log( name $ "(" $ Pawn.name $ ").SeePawnHit( " $ Seen.name $ " )", 'Tank' );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	if (MyMainGunController != None)
		MyMainGunController.SeePawnHit(Seen);

	if (MyBowGunController != None)
		MyBowGunController.SeePawnHit(Seen);

	Super.SeePawnHit(Seen);
}

function HearNoise( float Loudness, Actor NoiseMaker )
{
//	Log( name $ "(" $ Pawn.name $ ").HearNoise( " $ Loudness $ ", " $ NoiseMaker.name $ " )", 'Tank' );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	if (MyMainGunController != None)
		MyMainGunController.HearNoise(Loudness, NoiseMaker);

	if (MyBowGunController != None)
		MyBowGunController.HearNoise(Loudness, NoiseMaker);

	Super.HearNoise(Loudness, NoiseMaker);
}

function SeePlayer( Pawn Seen )
{
//	Log( name $ "(" $ Pawn.name $ ").SeePlayer( " $ Seen.name $ " )", 'Tank' );

	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	if (MyMainGunController != None)
		MyMainGunController.SeePlayer(Seen);

	if (MyBowGunController != None)
		MyBowGunController.SeePlayer(Seen);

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

	if (MyBowGunController != None)
		MyBowGunController.SeeExplosion(Instigator);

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
		if (MyBowGunController != None)
			MyBowGunController.AddTarget( targetUnit.Members[i] );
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
		if (MyBowGunController != None)
			MyBowGunController.AddTarget( targetUnit.Members[i] );
	}
}

function ConsiderPossibleEnemy( Pawn possibleEnemy )
{
	if (bIsInScriptedMode)
		return;  // don't do anything if under scripted control

	if (MyMainGunController != None)
		MyMainGunController.ConsiderPossibleEnemy(possibleEnemy, false);

	if (MyBowGunController != None)
		MyBowGunController.ConsiderPossibleEnemy(possibleEnemy, false);
}

event float GetTargetExposureToMe( Pawn aThreat )
{
	local float MainGunExp, BowGunExp;

	MainGunExp = MyMainGunController.GetTargetExposureToMe(aThreat);
	BowGunExp = MyBowGunController.GetTargetExposureToMe(aThreat);

	if (MainGunExp > BowGunExp)
		return MainGunExp;

	return BowGunExp;
}

function bool EnemiesAreRecentlyVisible()
{
	if (bIsInScriptedMode)
		return false;  // don't do anything if under scripted control

	if (MyMainGunController.EnemiesAreRecentlyVisible())
		return true;

	if (MyBowGunController.EnemiesAreRecentlyVisible())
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

	if (MyBowGunController != None)
	{
		if (!MyBowGunController.NoEnemiesVisibleForAWhile())
			return false;
	}

	return true;
}

function gbxPawn GetHuntingEnemy(out vector LastKnownLocation, out vector FirstHiddenLocation)
{
	local gbxPawn HuntingEnemy;

	if (bIsInScriptedMode)
		return None;  // don't do anything if under scripted control

	if (MyMainGunController != None)
	{
		HuntingEnemy = MyMainGunController.GetHuntingEnemy(LastKnownLocation, FirstHiddenLocation);

		if (HuntingEnemy != None)
			return HuntingEnemy;
	}

	if (MyBowGunController != None)
	{
		HuntingEnemy = MyBowGunController.GetHuntingEnemy(LastKnownLocation, FirstHiddenLocation);

		if (HuntingEnemy != None)
			return HuntingEnemy;
	}

	return None;
}

function ResetTurret(float DeltaTime)
{
	if (bIsResettingTurret)
	{
		bIsResettingTurret = MyMainGunController.ResetTurret(DeltaTime);
	}
}

function Rotator GetMainGunWorldRotation()
{
	local rotator GunRotation;

	GunRotation.Pitch = MyTankPanzerIV.Rotation.Pitch + MyTankPanzerIV.MainGunPitch;
	GunRotation.Yaw = MyTankPanzerIV.Rotation.Yaw - MyTankPanzerIV.TurretYaw;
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

	if (MyBowGunController != None)
	{
		if (MyBowGunController.ndxEnemyInQueue >= 0)
			return true;
	}

	return false;
}


defaultproperties
{
	LookingForEnemyRotateYawMax=45.0  // in degrees
	GrenadePlantedRotateYawMax=20.0  // in degrees
}
