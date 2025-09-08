//=============================================================================
// Base class for explosions that do damage.
//=============================================================================
class gbxExplosive extends Projectile;

var float		ShakeRadius;			// radius within which to shake player views
var float		ViewRollTime;			// how long to roll the instigator's view
var float		RollMag;				// how far to roll view
var float		RollRate;				// how fast to roll view
var float		OffsetMagVertical;		// max view offset vertically
var float		OffsetRateVertical;		// how fast to offset view vertically
var float		OffsetMagHorizontal;	// max view offset horizontally
var float		OffsetRateHorizontal;	// how fast to offset view horizontally
var float		OffsetIterations;		// how many iterations to offset view
var() float		FuseTimeMin;			// how many seconds before blowing up (min)
var() float		FuseTimeMax;			// how many seconds before blowing up (max)
var float		HeavyTraumaRadius;		// Play 'Heavy Trauma' effect on player if he's within this radius of the grenade
var float		AirBurstThreshold;		// Distance from ground where explosion is considered to be exploding in air

var float		RealFuseTime;
var float		ElapsedFuseTime;
var String		ExplosionMessageName;
var bool		bBlowingUp;
var bool		bDestroyWhenDone;

var float Count, SmokeRate;

var gbxContextUseTrigger TheTrigger;

// PSV: 7/2/2004 Moved flFuseTime out here so we can draw the time remaining
var float		flFuseTime;				
var int			iReplicatedFuseTime;	// integer version of the fusetime sent to each client
var bool		bActivated;				// true when the explosive timer has started
var bool		bShouldExplode;			// server sets this to true so clients can playback effects
var bool		bHideAfterExplosion;	// if true, the explosive will not be deleted when it explodes

var	EWeaponCategory			WeaponCategory;

replication
{
	reliable if( bNetDirty && (Role==ROLE_Authority) )
        RealFuseTime, ElapsedFuseTime, iReplicatedFuseTime, bShouldExplode, bActivated;
        
    reliable if( bNetInitial && (Role==ROLE_Authority) )
		FuseTimeMax;
}

simulated event Destroyed()
{
	SetBase( None );
	Super.Destroyed();
}

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
}

simulated function BeginPlay()
{
	if ( (Level.DetailMode != DM_Low) && !Level.bDropDetail )
		SmokeRate = 0.03;
	else
		SmokeRate = 0.15;
}

simulated function Tick(float DeltaTime)
{
	if ( bHidden ) 
		return;

	if ( bActivated )
	{
		if (Role == ROLE_Authority)
		{
			//Log( self$ " gbxExplosive::Tick() flFuseTime: " $flFuseTime, 'PSV');

			// Decrement fuse time
			if ( flFuseTime > 0.0 )
			{
				flFuseTime -= DeltaTime;
				iReplicatedFuseTime = Ceil(flFuseTime);
			}
			else
			{
				flFuseTime = 0.0;
				iReplicatedFuseTime = 0;
				bShouldExplode = true;
				Explosion( Location );
			}
		}
	}

	if( bBlowingUp )
	{
		if ( bHideAfterExplosion )
		{
			bHidden = true;
		}
		else
		{
			Destroy();
		}
	}
}

function ServerExplosion(vector HitLocation)
{
	bShouldExplode = true;
	Explosion( HitLocation );
}

simulated function Explosion(vector HitLocation)
{
	local Controller C;
	local vector OffsetMag, OffsetRate;
	local IImpactManager ImpactMgr;
	local Material FloorMat;
	local Vector HitLoc, HitNormal;
	local ExplosionPhysical MyExplosionPhysical;
	local gbxMessage ExplosionMsg;

	local float AirBurstDistance, BurstDist;

	//Log( self$ " gbxExplosive::Explosion()" , 'PSV');

	if ( Level.NetMode != NM_DedicatedServer )
	{
		Trace( HitLoc, HitNormal, HitLocation - Vect(0, 0, 4096), HitLocation, false,, FloorMat );

		AirBurstDistance = VSize(HitLocation - HitLoc);

		// Clear the floor material so the impact manager will understand the explosion as an air burst
		if( AirBurstDistance > AirBurstThreshold )
			FloorMat = None;

		ImpactMgr = class'ImpactManager'.static.GetInstance( Level.Outer, self );
		if (ImpactMgr != None)
			ImpactMgr.HandleExplosionImpact(self, FloorMat,	WeaponCategory, HitLocation, rotator( HitNormal ));

		// shake the players a bit...
		OffsetMag = OffsetMagHorizontal * vect(1,1,0) + OffsetMagVertical * vect(0,0,1);
		OffsetRate = OffsetRateHorizontal * vect(1,1,0) + OffsetRateVertical * vect(0,0,1);
		for ( C=Level.ControllerList; C!=None; C=C.NextController )
		{
			if ( PlayerController(C) != None )
			{
				BurstDist = VSize(Location - PlayerController(C).ViewTarget.Location);

				if( BurstDist < ShakeRadius && BurstDist > HeavyTraumaRadius )
					C.ShakeView(ViewRollTime,RollMag,OffsetMag,RollRate,OffsetRate,OffsetIterations);
			}
		}

		// Create the physical effect. 
		// TODO The physical effect should do most of the above: shake the player, send a message, etc. 
		// All the non-visual, non-unique-to-this-class stuff.
		MyExplosionPhysical = Spawn( class'ExplosionPhysicalGrenade' );

		// Suppress any units in the vicinity.
		ExplosionMsg = new( Level.Outer ) class<gbxMessage>( DynamicLoadObject( ExplosionMessageName, class'Class' ));
		ExplosionMsg.Sender = self;
		ExplosionMsg.bUseSenderLocation = true;
		ExplosionMsg.bHasLocation = true;
		ExplosionMsg.BroadcastRadius = FMax(1800.0f, DamageRadius * 2.0f);
		ExplosionMsg.Instigator = Instigator;  // store the Pawn that instigated this explosion as the instigator of the gbxMessage

		PostGBXMessage( ExplosionMsg );
	}
	
	if( FloorMat != None )
	{
		DoDamage( HitLocation );
	}
	else
	{
		DoDamage( HitLocation, AirBurstDistance );
	}

	bBlowingUp = true;
	TriggerEvent(Event, self, None);
	if (bDestroyWhenDone)
	{
		Destroy();
	}
}

function DoDamage( vector Location, optional float AirBurstDistance )
{
	if( AirBurstDistance > 0 )
	{
		BlowUp( Location ); // Applies a radius damage
	}
	else
	{
		/// TBD: For now, just call BlowUp.  This could change to be more of a cone type of damage
		BlowUp( Location );
	}
}

// Trace to the ground and return that location
function Vector GetGroundLocation()
{
	local Vector HitLocation, HitNormal;

	if( VSize(Velocity) > 0 )
	{
		Trace( HitLocation, HitNormal, Location + Vect(0,0,-5000),, false );

		if( HitLocation != Vect(0,0,0) )
			return HitLocation;
		else
			return Location;
	}

	return Location;
}

/* HurtRadius()
 Hurt locally authoritative actors within the radius.  Overrides Actor implementation
*/

simulated function HurtRadius( float DamageAmount, float DamageRadius, class<DamageType> DamageType, float Momentum, vector HitLocation )
{
	local actor Victims;
	local float damageScale, dist;
	local vector dir;
	local vector mVector;
	local vector lVector;
	local Vector HitLoc, HitNormal;
	local name HitBoxName;
	local float Coll_Height, Coll_Radius;

	if( bHurtEntry )
		return;

	bHurtEntry = true;
	foreach VisibleCollidingActors( class 'Actor', Victims, DamageRadius, HitLocation + vect(0,0,32) )
	{
		// don't let blast damage affect fluid - VisibleCollisingActors doesn't really work for them - jag
		if( (Victims != self) && (Victims.Role == ROLE_Authority) )
		{
			if (gbxVehicle(Victims) != None)
			{
				Coll_Height = gbxVehicle(Victims).VehicleCollisionHeight;
				Coll_Radius = gbxVehicle(Victims).VehicleCollisionRadius;
			}
			else
			{
				Coll_Height = Victims.CollisionHeight;
				Coll_Radius = Victims.CollisionRadius;
			}

			// Move the hit location to the eyes to help toss the victim around more
			if( Victims.IsA('Pawn') )
			{
				lVector = Victims.Location + Pawn(Victims).EyePosition();
				dir = lVector - HitLocation;
				dist = FMax(1,VSize(dir));

				if( dist < HeavyTraumaRadius && Level.Game.IsA('WargameSinglePlayer') && Victims.IsA('gbxPlayerPawn') && gbxPlayerController(Pawn(Victims).Controller) != None )
				{
					gbxPlayerController(Pawn(Victims).Controller).DoHeavyTrauma();
				}
			}
			else
			{
				lVector = Victims.Location - 0.5 * (Coll_Height + Coll_Radius) * dir;
				dir = Victims.Location - HitLocation;
			}

			dist = FMax(1,VSize(dir));
			
			if( dist > DamageRadius )
				continue;

			damageScale = 1 - FMax(0,(dist - Coll_Radius)/DamageRadius);

			// For the momentum vector, sink the explosion location into the floor some to make the victim fly more
			mVector = damageScale * Momentum  * Normal( lVector - (HitLocation - (vect(0,0,1) * 128.0)) );

			Trace( HitLoc, HitNormal, Victims.Location, HitLocation, true,,,true,, HitBoxName );

			Victims.TakeDamage
			(
				damageScale * DamageAmount,
				Instigator,
				lVector,
				mVector,
				DamageType,
				HitBoxName
			);
		}
	}
	bHurtEntry = false;
}

function StartExplosionTimer()
{
	if (FuseTimeMax > 0.0f)
	{
		bActivated = true;
		
		if (FuseTimeMin < FuseTimeMax)
		{
			flFuseTime = FuseTimeMin + ((FuseTimeMax - FuseTimeMin) * frand());
		}
		else
		{
			flFuseTime = FuseTimeMax;
		}
	}
	else
	{
		Explosion( Location );
	}
}

function Trigger(actor Other, pawn EventInstigator)
{
	super.Trigger(Other,EventInstigator);

	StartExplosionTimer();
}

defaultproperties
{
	ExplosionDecal=class'BlastMark'
	MyDamageType=class'DamageExplosive'
	Damage=500.000000
	//DamageRadius=768.000000
	DamageRadius=375.000000	// GBX:naj - modified 4/5/04
	Physics=PHYS_None
//	AmbientGlow=64
	AmbientGlow=0	// GBX:PAD: These things are a bit bright, so tone them down a bit.  You don't need to draw attention to them.
	bFixedRotationDir=True
	DesiredRotation=(Pitch=12000,Yaw=5666,Roll=2334)
	DrawType=DT_STATICMESH

	ExplosionMessageName="gbxAI.PerceptionGrenadeExplosion"
    
	ShakeRadius=2000.000000
	ViewRollTime=0.200000
	RollMag=20.000000
	RollRate=100.000000
	OffsetMagVertical=20.000000
	OffsetRateVertical=800.000000
	OffsetMagHorizontal=20.000000
	OffsetRateHorizontal=800.000000
	OffsetIterations=10.000000

	AirBurstThreshold=150
	bBlowingUp=false

	FuseTimeMin=5.0
	FuseTimeMax=6.0

	HeavyTraumaRadius=384.0
	flFuseTime=0.0
	iReplicatedFuseTime=0
	bShouldExplode=false
	bActivated=false
	bHideAfterExplosion=false

	WeaponCategory=WC_Grenade
}
