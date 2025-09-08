//*********************************************************
// * gbxJerryCan *
// Karma jerry can object.
//*********************************************************
class gbxJerryCan extends KActor
	placeable;

//#exec OBJ LOAD FILE=..\staticmesh\s_npc_item_us.usx

//---------------------------------------------------------
// Properties
//---------------------------------------------------------

//---------------------------------------------------------
// Variables
//---------------------------------------------------------
var float		AirBurstThreshold;		// Distance from ground where explosion is considered to be exploding in air

//*********************************************************
//	TakeDamage
//*********************************************************
function TakeDamage(int Damage, Pawn instigatedBy, Vector hitlocation,
						Vector momentum, class<DamageType> damageType, optional name HitBoxName)
{
	Log("TakeDamage: "$self);

	if( bKTakeShot )
	{
		Explode( instigatedBy );
	}
}

//*********************************************************
//	Explode
//*********************************************************
function Explode( Pawn EventInstigator )
{
	local IImpactManager ImpactMgr;
	local Material FloorMat;
	local Vector HitLoc, HitNormal;
	local float AirBurstDistance;

	TriggerEvent( Event, self, EventInstigator );

	// spawn the explosion effects...
	Trace( HitLoc, HitNormal, Location - Vect(0, 0, 4096), Location, false,, FloorMat );
	AirBurstDistance = VSize(Location - HitLoc);

	// Clear the floor material so the impact manager will understand the explosion as an air burst
    if( AirBurstDistance > AirBurstThreshold )
        FloorMat = None;

    ImpactMgr = class'ImpactManager'.static.GetInstance( Level.Outer, self );
    if (ImpactMgr != None)
        ImpactMgr.HandleExplosionImpact(self, FloorMat, WC_Grenade, Location, rotator( HitNormal ));

	SetCollision(False);
	Destroy();
}

//*********************************************************
//	Trigger
//*********************************************************
//
// Default behaviour when triggered is to explode
function Trigger( actor Other, Pawn EventInstigator )
{
	Explode( EventInstigator);
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	bKTakeShot=true;
	DrawType=DT_StaticMesh
	// GBX:najnaj
	// StaticMesh=StaticMesh's_npc_item_us.OLD_HUB_Demo_Object.jerry_can'

	Begin Object Class=KarmaParams Name=KarmaParams1
        KMass=0.250000
		KStartEnabled=False
        KActorGravScale=0.800000
        bHighDetailOnly=False
        KFriction=0.250000
        KRestitution=0.020000
		bKStayUpright=false
		KLinearDamping=0.2
		KAngularDamping=0.1
        Name="KarmaParams1"
    End Object
    KParams=KarmaParams'KarmaParams1'

    Physics=PHYS_Karma
	bEdShouldSnap=True
	bGameRelevant=True
	bStatic=False
	bShadowCast=False
	bCollideActors=True
	bCollideWorld=True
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
	bNoDelete=False
	RemoteRole=ROLE_None
	bTriggerOnce=true
	bTriggered=false
	AirBurstThreshold=150
}

