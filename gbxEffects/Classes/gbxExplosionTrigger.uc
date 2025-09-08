//=============================================================================
// Configurable explosion trigger; drop one of these in your levels, set the
// effect type, the view shake parameters, and other things, and you're good to go.
//
// Author: Jeff Broome, Neil Johnson, Gearbox Software.
//=============================================================================
class gbxExplosionTrigger extends Trigger
	placeable;



//---------------------------------------------------------
// Variables
//---------------------------------------------------------
var() class<DamageType>	MyDamageType;
var() class<Emitter> ExplosionClass;
var   transient Actor	theExplosion;
var() float		Damage;
var() float		DamageRadius;
var() float		MomentumTransfer;		// Momentum magnitude imparted by impacting projectile.
var() float		ShakeRadius;			// radius within which to shake player views
var() float		ViewRollTime;			// how long to roll the instigator's view
var() float		RollMag;				// how far to roll view
var() float		RollRate;				// how fast to roll view
var() float		OffsetMagVertical;		// max view offset vertically
var() float		OffsetRateVertical;		// how fast to offset view vertically
var() float		OffsetMagHorizontal;	// max view offset horizontally
var() float		OffsetRateHorizontal;	// how fast to offset view horizontally
var() float		OffsetIterations;		// how many iterations to offset view
var() bool		bRetriggerable;			// This explosion trigger can be retriggered with the same emitter
var() name		szEmitterToUse;			// Set up an emitter we can use instead of creating our own.


//---------------------------------------------------------
// Explode
//---------------------------------------------------------
function Explode()
{
	local Controller C;
	local vector OffsetMag, OffsetRate;

	// shake the player's a bit...
	OffsetMag = OffsetMagHorizontal * vect(1,1,0) + OffsetMagVertical * vect(0,0,1);
	OffsetRate = OffsetRateHorizontal * vect(1,1,0) + OffsetRateVertical * vect(0,0,1);
	for ( C=Level.ControllerList; C!=None; C=C.NextController )
		if ( (PlayerController(C) != None) && (VSize(Location - PlayerController(C).ViewTarget.Location) < ShakeRadius) )
			C.ShakeView(ViewRollTime,RollMag,OffsetMag,RollRate,OffsetRate,OffsetIterations);

	// do the radius damage...
	HurtRadius(Damage, DamageRadius, MyDamageType, MomentumTransfer, Location );
}

//---------------------------------------------------------
// StartEffect
//---------------------------------------------------------
function StartEffect()
{
	local float Delay;
	local Actor Explosion;
	local Emitter anEmitter;
	local bool	fFound;

	log(self$".StartEffect() - "$Tag$" - "$ExplosionClass$" - "$theExplosion$" - "$Delay, 'EmitterCreate');
	// spawn the explosion effects...
	if (szEmitterToUse != '')
	{
		foreach DynamicActors( class'Emitter', anEmitter, szEmitterToUse )
		{
			break;
		}
		if (anEmitter != None)
		{
			Explosion = anEmitter;
			theExplosion = Explosion;
			theExplosion.SetLocation( Location );
			theExplosion.Trigger( None, None );
			fFound = true;
		}
	}
	if (!fFound && (ExplosionClass != None))
	{
//		if (bRetriggerable && !(ExplosionClass.Default.AutoDestroy))
		if (!(ExplosionClass.Default.AutoDestroy))
		{
			if (theExplosion == None)
			{
				Explosion = spawn(ExplosionClass, self,, Location, );
				theExplosion = Explosion;
			}
			else
			{
				Explosion = theExplosion;
				Explosion.Trigger( None, None );
			}
		}
		else
		{
			Explosion = spawn(ExplosionClass, self,, Location, );
		}
	}

	//log("NAJ**** "$theExplosion.Name$" ; "$theExplosion.Class.Name, 'naj');

	// This may be a delayed explosion, though.
	if ( Explosion.IsA( 'DelayedExplosion' ) )
	{
		//log("NAJ**** "$theExplosion.Name$" is a delayed explosion.", 'naj');
		Delay = DelayedExplosion( Explosion ).GetInitialDelay();
	}

	if ( Delay == 0.0 )
		Explode();
	else
		SetTimer( Delay, false );
}

//---------------------------------------------------------
// Timer
//---------------------------------------------------------
function Timer()
{
	Explode();
}

//---------------------------------------------------------
// Trigger
//---------------------------------------------------------
function Trigger( actor Other, pawn EventInstigator )
{
	StartEffect();
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Damage=500.000000
	DamageRadius=512.000000
	MomentumTransfer=50000

	Texture=Texture'Engine.S_ExplosionTrigger'
	MyDamageType=class'DamageExplosionTrigger'
	ExplosionClass=class'gbxLandmineEffect'

    ShakeRadius=3000.000000
    ViewRollTime=0.250000
    RollMag=20.000000
    RollRate=100.000000
    OffsetMagVertical=20.000000
    OffsetRateVertical=1000.000000
    OffsetMagHorizontal=20.000000
    OffsetRateHorizontal=1000.000000
    OffsetIterations=10.000000

	RemoteRole=ROLE_AutonomousProxy
}
