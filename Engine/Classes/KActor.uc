//*********************************************************
// KarmaActor.uc
//
// Author: Epic
//
// Just a handy class to derive off to make physics objects.
//
//*********************************************************
class KActor extends Actor
	native
	placeable;


cpptext
{
	virtual void Spawned();
}

//---------------------------------------------------------
// Properties
//---------------------------------------------------------
var (Karma)		bool		bKTakeShot;
var (Karma)		bool		bTriggerOnce;
var (Sound)		String		ImpactCueName;
var (Karma)		float		ImpactVelocityThreshold;
var (Sound)		float		ImpactSoundInterval;

var Cue		ImpactCue;
var float	NextImpactTime;
var bool	bTriggered;

//*********************************************************
//	PostBeginPlay
//*********************************************************
function PostBeginPlay()
{
	Super.PostBeginPlay();
}

//*********************************************************
//	TakeDamage
//*********************************************************
// Default behaviour when shot is to apply an impulse and kick the KActor.
//
function TakeDamage(int Damage, Pawn instigatedBy, Vector hitlocation,
						Vector momentum, class<DamageType> damageType, optional name HitBoxName)
{
	local vector ApplyImpulse;

	//Log("TakeDamage: "$self);

	if (Event != '')
	{
		if (!bTriggerOnce || !bTriggered)
		{
			bTriggered = true;

			TriggerEvent(Event, self, None);
		}
	}

	if(bKTakeShot && damageType.default.KDamageImpulse > 0)
	{
		if(VSize(momentum) < 0.001)
		{
			// DEBUG
			//Log("Zero momentum to KActor.TakeDamage");
			// END DEBUG
			return;
		}

		ApplyImpulse = Normal(momentum) * damageType.default.KDamageImpulse;
		KAddImpulse(ApplyImpulse, hitlocation);
	}
}

//*********************************************************
//	Trigger
//*********************************************************
//
// Default behaviour when triggered is to wake up the physics.
function Trigger( actor Other, Pawn EventInstigator )
{
	KWake();
}

//*********************************************************
//	KImpact
//*********************************************************
event KImpact(actor other, vector pos, vector impactVel, vector impactNorm)
{
	if( VSize(impactVel) > ImpactVelocityThreshold )
	{
		if( ImpactCue == None && ImpactCueName != "" )
		{
			ImpactCue = LoadSound( ImpactCueName );
		}

		if( ImpactCue != None && Level.TimeSeconds + ImpactSoundInterval > NextImpactTime )
		{
			NextImpactTime = Level.TimeSeconds + ImpactSoundInterval;
			PlaySoundCue( ImpactCue, SLOT_None,,,,,);
		}
	}
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	bKTakeShot=true;
	DrawType=DT_StaticMesh
	//StaticMesh=StaticMesh'MiscPhysicsMeshes.Barrels.Barrel1'
    Physics=PHYS_Karma
	bEdShouldSnap=True
	bStatic=False
	bShadowCast=False
	bCollideActors=True
	bCollideWorld=False
    bProjTarget=True
	bBlockActors=True
	bBlockNonZeroExtentTraces=True
	bBlockZeroExtentTraces=True
	bBlockPlayers=True
	bWorldGeometry=False
	bBlockKarma=True
	bAcceptsProjectors=True
    CollisionHeight=+000001.000000
	CollisionRadius=+000001.000000
	bNoDelete=true
	RemoteRole=ROLE_None
	bTriggerOnce=true
	bTriggered=false
	ImpactSoundInterval=0.5
	ImpactVelocityThreshold=100.0
}

