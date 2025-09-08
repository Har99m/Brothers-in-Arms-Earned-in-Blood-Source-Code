class GBXRagDollUS extends KActor
	placeable;

#exec OBJ LOAD FILE=..\animation\K_character_us.ukx


//var	() array<sound>		PainSounds;

var () float			TimeBetweenPainSounds;
var () float			PainVolume;
var () float			PainRadius;
var () float			HitSoundThreshold;

var transient float		LastSound;
var gbxRagdollJoint		m_aJoint;

var bool just_spawned;
var bool need_to_wakeup;
var () float m_flGoToSleepTime;
var	float LastKAddImpulseTime;

function PostNetBeginPlay()
{
   	KSetImpactThreshold(HitSoundThreshold);
	SetTimer( m_flGoToSleepTime, false );
}


event KImpact(actor other, vector pos, vector impactVel, vector impactNorm)
{
//	local int numSounds;
//	numSounds = PainSounds.Length;

//	if(numSounds > 0 && Level.TimeSeconds > LastSound + TimeBetweenPainSounds)
//	{
//		PlaySound(PainSounds[Rand(numSounds)], SLOT_Pain, PainVolume,,PainRadius);
//		LastSound = Level.TimeSeconds;
//	}
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
						Vector momentum, class<DamageType> damageType, optional name HitBoxName)
{
	local vector shotDir; // hitLocRel, deathAngVel, shotStrength
    local Vector PushLinVel, PushAngVel;
	local KarmaParamsSkel skelParams;

	if (need_to_wakeup)
	{
		KMakeRagdollAvailable();

		log(self$".ReinitializeKarmaRagDoll");

		if( KIsRagdollAvailable() )
		{
			skelParams = KarmaParamsSkel(KParams);
			skelParams.KStartEnabled=True;
			KParams = skelParams;

//			if (damageType.Name == 'gbxDamageExploded')
			if (damageType.Default.m_bExplosiveDamage)
			{
				shotDir = Normal(Momentum);
				PushLinVel = (200 * shotDir) +  vect(0, 0, 800);
				PushAngVel = Normal(shotDir Cross vect(0, 0, 1)) * -18000;
			}
			else if (damageType.Name == 'DamageRunOver')
			{
				shotDir = Normal(Momentum);
				PushLinVel = (200 * shotDir);
				PushAngVel = Normal(shotDir Cross vect(0, 0, 1)) * -18000;
			}
			else
			{
				PushLinVel = 250*Normal(Momentum);
			}

			skelParams.KStartAngVel = PushAngVel;
			skelParams.KStartLinVel = PushLinVel;

			// Set physics mode to ragdoll. This doesn't actaully start it straight away, it's deferred to the first tick.
			SetPhysics(PHYS_KarmaRagdoll);

//			SetCollision(true, true, true);

			if (m_aJoint != None)
			{
				m_aJoint.SetPhysics( PHYS_Karma );
				// m_aJoint.KReinitializeConstraint();
			}
		}
		need_to_wakeup = false;
	}
	else
	{
//		if (damageType.Name == 'gbxDamageExploded')
			if (damageType.Default.m_bExplosiveDamage)
		{
			if (LastKAddImpulseTime + 3.0f < Level.TimeSeconds)
			{
				LastKAddImpulseTime = Level.TimeSeconds;
				shotDir = Normal(Momentum);
				PushLinVel = (200 * shotDir) +  vect(0, 0, 800);
				PushAngVel = Normal(shotDir Cross vect(0, 0, 1)) * -18000;
				KSetSkelVel( PushLinVel, PushAngVel );
				KAddImpulse(PushLinVel, Location);
			}
		}
		else if (damageType.Name == 'DamageRunOver')
		{
			if (LastKAddImpulseTime + 3.0f < Level.TimeSeconds)
			{
				LastKAddImpulseTime = Level.TimeSeconds;
				shotDir = Normal(Momentum);
				PushLinVel = (200 * shotDir);
				PushAngVel = Normal(shotDir Cross vect(0, 0, 1)) * -18000;
				KSetSkelVel( PushLinVel, PushAngVel );
				KAddImpulse(PushLinVel, Location);
			}
		}
		else
		{
			if (LastKAddImpulseTime + 3.0f < Level.TimeSeconds)
			{
				LastKAddImpulseTime = Level.TimeSeconds;
				PushLinVel = 8000*Normal(Momentum);
				KAddImpulse(PushLinVel, HitLocation);
			}
		}
	}

	SetTimer( m_flGoToSleepTime, false );
}

function Timer()
{
	KFreezeRagdoll();
	SetPhysics( PHYS_None );
	SetCollision( true, true, true );
	need_to_wakeup = true;
}

defaultproperties
{
    DrawType=DT_Mesh
	Mesh=Mesh'K_character_us.us_para_body'  //SJP: Temp fix until body groups work

    Physics=PHYS_KarmaRagDoll

	bCollideActors=True
    bProjTarget=True
	bBlockActors=False
	bBlockNonZeroExtentTraces=True
	bBlockZeroExtentTraces=True
	bBlockPlayers=False
	bWorldGeometry=False

	CollisionHeight=84.0
	CollisionRadius=28.0

	TimeBetweenPainSounds=0.5
	PainVolume=255
	PainRadius=2000
	HitSoundThreshold=500

	bHidden=false
	bBlockKarma=true
	bCollideWorld=true
	bNoDelete=true

    Begin Object Class=KarmaParamsSkel Name=SquibbleRagDollUS
		KSkeleton="temp_ragdoll"
		KRestitution=0.2
		KBuoyancy=1
	    KStartEnabled=False
		KImpactThreshold=500
		KVelDropBelowThreshold=0.06
		KConvulseSpacing=(Min=0.5,Max=2.2)
        Name="SquibbleRagDollUS"
        bDestroyOnSimError=False
		KLinearDamping=0.1
		KAngularDamping=8.0
		bKDoubleTickRate=True
		KMass=1.0
		KActorGravScale=1.25
		KFriction=0.6
    End Object
    KParams=KarmaParams'SquibbleRagDollUS'

	need_to_wakeup=false
	m_flGoToSleepTime=12.000000
}
