//=====================================================================================
// gbxLandmine: a placeable actor that explodes when touched, triggered, or fired upon
//=====================================================================================

class gbxLandmine extends Trigger
	placeable;

#exec OBJ LOAD FILE=..\staticmesh\s_military_us.usx



var() float		DelaySeconds;
//var() bool		bIsBouncingBetty;
var() float		Damage;
var() float		DamageRadius;
var() float		MomentumTransfer; // Momentum magnitude imparted by impacting projectile.
var() float		ShakeRadius;			// radius within which to shake player views
var() float		ViewRollTime;			// how long to roll the instigator's view
var() float		RollMag;				// how far to roll view
var() float		RollRate;				// how fast to roll view
var() float		OffsetMagVertical;		// max view offset vertically
var() float		OffsetRateVertical;		// how fast to offset view vertically
var() float		OffsetMagHorizontal;	// max view offset horizontally
var() float		OffsetRateHorizontal;	// how fast to offset view horizontally
var() float		OffsetIterations;		// how many iterations to offset view

var class<DamageType>	MyDamageType;

var() class<Emitter> MineEffect;

var Trigger MyTrigger;  // Trigger created internally to handle damage taken from weapons

// Create internal shoot trigger
function BeginPlay()
{
	MyTrigger = spawn(class 'Trigger', self,, Location, );
	MyTrigger.SetBase(self);
	MyTrigger.bInitiallyActive = self.bInitiallyActive;
	MyTrigger.Event = self.Tag;
	MyTrigger.TriggerType = TT_Shoot;
	MyTrigger.bHidden = false;
	MyTrigger.OnlyAffectPawns(false);
	MyTrigger.bProjTarget = true;
	MyTrigger.SetDrawType(DT_None);
}

function PostBeginPlay()
{
	if ( MyTrigger != NONE )
		MyTrigger.PostBeginPlay();
}

function Explode()
{
	local Controller C;
	local vector OffsetMag, OffsetRate;

	// spawn the explosion effects...
	spawn(MineEffect, self,, Location, );

	// shake the player's a bit...
	OffsetMag = OffsetMagHorizontal * vect(1,1,0) + OffsetMagVertical * vect(0,0,1);
	OffsetRate = OffsetRateHorizontal * vect(1,1,0) + OffsetRateVertical * vect(0,0,1);
	for ( C=Level.ControllerList; C!=None; C=C.NextController )
		if ( (PlayerController(C) != None) && (VSize(Location - PlayerController(C).ViewTarget.Location) < ShakeRadius) )
			C.ShakeView(ViewRollTime,RollMag,OffsetMag,RollRate,OffsetRate,OffsetIterations);

	// do the radius damage...
	HurtRadius(Damage, DamageRadius, MyDamageType, MomentumTransfer, Location );

	if ( Role == ROLE_Authority )
		MakeNoise(1.0);  // make some noise
}

function Timer()
{
//	if (bIsBouncingBetty)
//	{
//		// do Bouncing Betty stuff here!!!
//	}
//	else
//	{
		Explode();
//	}
	MyTrigger.Destroy();
	Destroy();
}

function Trigger( actor Other, pawn EventInstigator )
{
	TriggerEvent(Event,Other,EventInstigator);

	// Landmines are destroyed so remove collision
	SetCollision(False);

	Explode();
	//MyTrigger.Destroy();
	//Destroy();
	bHidden = true;
	MyTrigger.bHidden = true;
}

function Touch( actor Other )
{
	// Broadcast the Trigger message to all matching actors.
	TriggerEvent(Event, Other, Other.Instigator);

	if( (Message != "") && (Other.Instigator != None) )
		// Send a string message to the toucher.
		Other.Instigator.ClientMessage( Message );

	// Landmines are destroyed so remove collision
	SetCollision(False);

	if (DelaySeconds > 0.0)
	{
		SetTimer(DelaySeconds, false);
		return;
	}

//	if (bIsBouncingBetty)
//	{
//		// do Bouncing Betty stuff here!!!
//	}
//	else
//	{
		Explode();
//	}

	// Make sure to destroy internal fire trigger
	MyTrigger.Destroy();
	Destroy();
}

defaultproperties
{
	DrawType=DT_StaticMesh
	// GBX:najnaj
	// StaticMesh=StaticMesh's_military_us.Weapon.mine'

	bMovable=false
	bCollideActors=true
	bCollideWorld=true
	bUseCylinderCollision=true
	bHiddenEd=false
	bHidden=false
	bStatic=false
	bNoDelete=false
	CollisionHeight=20
	CollisionRadius=100
	PrePivot=(X=0,Y=0,Z=20)
	DelaySeconds=0.0
//	bIsBouncingBetty=false
	Damage=500.000000
	DamageRadius=512.000000
	MomentumTransfer=50000

	MyDamageType=class'gbxDamageExploded'
	MineEffect=class'ExplosionLandmine'

    ShakeRadius=3000.000000
    ViewRollTime=0.250000
    RollMag=20.000000
    RollRate=100.000000
    OffsetMagVertical=20.000000
    OffsetRateVertical=1000.000000
    OffsetMagHorizontal=20.000000
    OffsetRateHorizontal=1000.000000
    OffsetIterations=10.000000
}
