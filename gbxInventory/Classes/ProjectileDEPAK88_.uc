//=============================================================================
// Base class for all grenades
//=============================================================================
class ProjectileDEPAK88_ extends ProjectileRocket;

var Weapon	LaunchingWeapon;

const HEAVY_TRAUMA_SOUND_DELAY=0.5f;

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_military_de.Weapon.tank_round", class'StaticMesh')));  
}

simulated function ProcessTouch( actor Other, vector HitLocation )
{
	if (!bActive)
		return;

	if ( Other!=instigator && Other != LaunchingWeapon )
	{
		Explosion(HitLocation);
		bActive = false;
	}
}


simulated function HurtRadius( float DamageAmount, float DamageRadius, class<DamageType> DamageType, float Momentum, vector HitLocation )
{
	local actor Victims;
	local float damageScale, dist;
	local vector dir;
	local Vector HitLoc, HitNormal;
	local name HitBoxName;
	local Actor HitActor;
	local float Coll_Height, Coll_Radius;

	if( bHurtEntry )
		return;

	bHurtEntry = true;

	// For Bazookas use 'RadiusActors()' instead of 'VisibleCollidingActors()' to slightly damage
	// Pawns that are behind nearby cover...
	foreach RadiusActors( class 'Actor', Victims, DamageRadius, HitLocation )
	{
		// don't let blast damage affect fluid - CollisingActors doesn't really work for them - jag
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

			dir = Victims.Location - HitLocation;
			dist = FMax(1,VSize(dir));
			dir = dir/dist;
			damageScale = 1 - FMax(0,(dist - Coll_Radius)/DamageRadius);

			HitActor = Trace( HitLoc, HitNormal, Victims.Location, HitLocation, true,,,true,, HitBoxName );

			if (HitActor == Victims)  // victim was exposed, gets full brunt of blast...
			{
				Victims.TakeDamage
				(
					damageScale * DamageAmount,
					Instigator,
					Victims.Location - 0.5 * (Coll_Height + Coll_Radius) * dir,
					(damageScale * Momentum * dir),
					DamageType,
					HitBoxName
				);
			}
			else  // victim was only partially exposed (or completely hidden), gets 1/2 of blast...
			{
				damageScale = damageScale * 0.5f;
				Victims.TakeDamage
				(
					damageScale * DamageAmount,
					Instigator,
					Victims.Location - 0.5 * (Coll_Height + Coll_Radius) * dir,
					(damageScale * Momentum * dir),
					DamageType,
					HitBoxName
				);
			}

			if( dist < HeavyTraumaRadius && Level.Game.IsA('WargameSinglePlayer') && Victims.IsA('gbxPlayerPawn') && gbxPlayerController(Pawn(Victims).Controller) != None )
			{
					if (damageScale < 0.5)
					{
						gbxPawn(Victims).DoMeleeTrauma();
						gbxPawn(Victims).bPlayHeavyTraumaSound = true;
						gbxPawn(Victims).flHeavyTraumaSoundTime = Level.TimeSeconds + HEAVY_TRAUMA_SOUND_DELAY;
					}
					else 
					{
						WeapDEPAK88_(self.LaunchingWeapon).SetPlayerHitTimer(Level.TimeSeconds);  //NAC set a delay on the next time the 88 can fire when it hits the player to allow him to get back on his feet!
						gbxPlayerController(Pawn(Victims).Controller).DoHeavyTrauma();
					}
			}
		}
	}
	bHurtEntry = false;
}


defaultproperties
{
	ExplosionDecal=class'BlastMark'
	ExplosionDecalVehicle=class'BlastMarkSmallVehicle'
	MyDamageType=class'DamageUSBazooka'
    DamageRadius=750.000000
	Damage=500.000000
//	StaticMesh=StaticMesh's_military_de.Weapon.tank_round'
	DrawScale=2.00000
	DrawType=DT_STATICMESH
	bUseTrail=false

	speed=20000.0
}
