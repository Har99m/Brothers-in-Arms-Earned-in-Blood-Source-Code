class TankShermanController extends TankControllerUS
	notplaceable;


var()	TankSherman						MyTankSherman;
var()	TankShermanMainGunController	MyMainGunController;
var()	TankShermanBowGunController		MyBowGunController;

// enemy targeting stuff...
var()	Actor	MainGunTarget;
var()	Actor	CoaxGunTarget;
var()	Actor	BowGunTarget;


function Possess(Pawn aPawn)
{
	Log( name $ ".(TankShermanController).Possess( " $ aPawn.name $ " )", 'Tank' );

	Super.Possess(aPawn);

	if ((aPawn == None) || (TankSherman(aPawn) == None))
	{
		Log(name $ ".Possess() - WARNING! TankShermanController's Pawn is NOT a TankSherman!!!");
	}
	else
	{
		MyTankSherman = TankSherman(aPawn);

		MyMainGunController = spawn(class'TankShermanMainGunController', self);
		if (MyMainGunController == None)
			Log( name $ ".(TankShermanController).Possess() - ERROR Spawning TankShermanMainGunController!!!", 'Tank' );
		else
			MyMainGunController.Possess(MyTankSherman, self);

		MyBowGunController = spawn(class'TankShermanBowGunController', self);
		if (MyBowGunController == None)
			Log( name $ ".(TankShermanController).Possess() - ERROR Spawning TankShermanBowGunController!!!", 'Tank' );
		else
			MyBowGunController.Possess(MyTankSherman, self);
	}
}

function Destroyed()
{
	Log( name $ ".(TankShermanController).Destroyed()", 'Tank' );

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
	Super.PawnDied(P);
}

function Tick(float DeltaTime)
{
	Super.Tick(DeltaTime);

	if (MyTankSherman.WeapUSSherman50calMachineGun != None)
	{
		bIsPlayerMounting = MyTankSherman.WeapUSSherman50calMachineGun.bIsMounting;
	}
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
}
