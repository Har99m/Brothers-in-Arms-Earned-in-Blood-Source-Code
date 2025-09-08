class TankM10Controller extends TankControllerUS
	notplaceable;


var()	TankM10_					MyTankM10_;
var()	TankM10MainGunController	MyMainGunController;

// enemy targeting stuff...
var()	Actor	MainGunTarget;


function Possess(Pawn aPawn)
{
	Log( name $ ".(TankM10Controller).Possess( " $ aPawn.name $ " )", 'Tank' );

	Super.Possess(aPawn);

	if ((aPawn == None) || (TankM10_(aPawn) == None))
	{
		Log(name $ ".Possess() - WARNING! TankM10Controller's Pawn is NOT a TankM10!!!");
	}
	else
	{
		MyTankM10_ = TankM10_(aPawn);

		MyMainGunController = spawn(class'TankM10MainGunController', self);
		if (MyMainGunController == None)
			Log( name $ ".(TankM10Controller).Possess() - ERROR Spawning TankM10MainGunController!!!", 'Tank' );
		else
			MyMainGunController.Possess(MyTankM10_, self);
	}
}

function Destroyed()
{
	Log( name $ ".(TankM10Controller).Destroyed()", 'Tank' );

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
	Super.PawnDied(P);
}

function Tick(float DeltaTime)
{
	Super.Tick(DeltaTime);

	if (MyTankM10_.WeapUSM10_50calMachineGun != None)
	{
		bIsPlayerMounting = MyTankM10_.WeapUSM10_50calMachineGun.bIsMounting;
	}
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
	local float MainGunExp;

	MainGunExp = MyMainGunController.GetTargetExposureToMe(aThreat);

	return MainGunExp;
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
}
