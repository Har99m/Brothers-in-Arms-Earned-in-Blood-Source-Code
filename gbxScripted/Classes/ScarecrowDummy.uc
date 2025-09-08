class ScarecrowDummy extends Infantry
	placeable;

//#exec OBJ LOAD FILE=..\animation\K_prop.ukx


var name			IdleAnim;
var array<name>		FlinchAnims;
var name			DeathAnim;


function PreBeginPlay()
{
	super.PreBeginPlay();

	Mesh = Mesh( DynamicLoadObject( "k_prop.scarecrow", class'Mesh' ) );
}

function BeginPlay()
{
	m_fDispositionAnimPlaying = true;  // don't play the movement animations

	AddAnimToQueue(IdleAnim, QUEUE_IDLE_PRIORITY, true, true, false, 1.0, 0.15);  // looping animation
}

function PlayFlinch()
{
	local int index;

	index = Rand(FlinchAnims.Length);

	AddAnimToQueue(FlinchAnims[index], QUEUE_FLINCH_PRIORITY, false, false, false, 1.0, 0.15);
}

function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, Vector Momentum, class<DamageType> DamageType, optional name HitBoxName)
{
	local vector HitNormal;
	local rotator DeathRot;
	local vector v1, v2;

	if (Health <= 0)
		return;

	v1 = HitLocation;
	v2 = Location;
	v2.Z = HitLocation.Z;

	HitNormal = Normal(v1 - v2);

	spawn(class'ImpactEmitterHay',,, Hitlocation+HitNormal, Rotator(HitNormal));

	if ((Controller != None) && (!Controller.bGodMode))
	{
		if (DamageType == class'DamageUSGunButtMelee')  // can only be killed by melee damage
			Health=0;
	}

	if (Health > 0)
	{
		PlayFlinch();
	}
	else
	{
		Mind(Controller).SetFacingPolicy(FACE_NoChange);

		TriggerEvent(TriggerOnDeath, Controller, self);

//		HitNormal = Normal(Momentum);
		DeathRot = Rotator(HitNormal);
		DeathRot.Pitch = 0;
//		DeathRot.Yaw = (DeathRot.Yaw + 32768) & 65535;
		DeathRot.Yaw = (DeathRot.Yaw + 16384) & 65535;
		DeathRot.Roll = 0;

		SetRotation(DeathRot);
		SetCollision(false, false, false);

		FlushAnimQueueChannel( 0, false, true );  // remove the looping idle animation from queue
		AddAnimToQueue(DeathAnim, QUEUE_DEATH_PRIORITY, true, false, false, 1.0, 0.15);

		if (MyUnit != None)
			MyUnit.RemoveMember( self );

		if (Controller != None)
		{
			Controller.Destroy();
			Controller = None;
		}
	}
}

defaultproperties
{
	Mesh=None
	ControllerClass=class'gbxAI.DumbMind'

	Health=100
	bPawnBlinks=false
	bPawnLooksAtTargets=false

	PawnAnimInfoClass=None

	myInspectorClass=class'gbxCharacters.gbxInspectorInfantryGermany'

	IdleAnim="idle"
	FlinchAnims(0)="flinch_a"
	FlinchAnims(1)="flinch_b"
	FlinchAnims(2)="flinch_c"
	DeathAnim="hit"
	PawnTeam=TEAM_None
}
