//*********************************************************
// ImpactHandlerWater.uc
//
// Author: Neil Johnson
// 5/14/2003
//
// MaterialImpact subclass responsible for spawning visual/sound
// effects when weapons strike water surfaces.
//
//*********************************************************
class ImpactHandlerWater extends MaterialImpact
	transient
	native;

#exec OBJ LOAD FILE=..\texture\t_effect.utx

var float WaterEffectSquaredDistBullet;
var float WaterEffectSquaredDistExplosion;
var range WaterEffectParticleCountBullet;
var range WaterEffectParticleCountExplosion;

function Initialize()
{
	Super.Initialize();
}

//*********************************************************
//	HandleBulletImpact
//*********************************************************
event HandleBulletImpact(Actor HitActor, Actor Spawner, EWeaponCategory WeaponCategory, Vector ImpactLoc, Rotator ImpactRot, bool bLowDetail)
{
	Super.HandleBulletImpact( HitActor, Spawner, WeaponCategory, ImpactLoc, ImpactRot, bLowDetail );

	CreateHudWaterEffect( Spawner.Level.GetLocalPlayerController(), ImpactLoc, WaterEffectSquaredDistBullet, WaterEffectParticleCountBullet, false, true );
		
	if ( !bDisableEmitters )
	{
		Spawner.Spawn(class'WaterBulletSplash',,, ImpactLoc, ImpactRot);
	}	
}

//*********************************************************
//	PlayBulletImpactSound
//*********************************************************
function PlayBulletImpactSound(EWeaponCategory WeaponCategory, Vector ImpactLoc )
{
	Super.PlayBulletImpactSound( WeaponCategory, ImpactLoc );
}

//*********************************************************
//	HandleExplosionImpact
//*********************************************************
function HandleExplosionImpact(Actor Spawner, EWeaponCategory WeaponCategory, Vector ImpactLoc, Rotator ImpactRot)
{
	local Vector HitLoc, HitNormal;
		
	CreateHudWaterEffect( Spawner.Level.GetLocalPlayerController(), ImpactLoc, WaterEffectSquaredDistExplosion, WaterEffectParticleCountExplosion, true, false );

	// if this is a grenade fix the impact location for the trace
	if( WeaponCategory == WC_Grenade )
	{
		ImpactLoc = ImpactLoc - vect(0,0,1)*16;
	}

	//Create water ring at the top of the water volume
	if( !Spawner.PhysicsVolume.TraceThisActor( HitLoc, HitNormal,ImpactLoc, ImpactLoc+500*vect(0,0,1.0) ) )
	{
		switch( WeaponCategory )
		{
			case WC_Grenade:
				Spawner.Spawn(class'WaterExplosion',,, HitLoc, ImpactRot);
				break;

			case WC_LightExplosive:
				break;

			case WC_HeavyExplosive:
				break;

			case WC_Mortar:
				Spawner.Spawn(class'WaterExplosion',,, HitLoc, ImpactRot);
				break;

			case WC_Bazooka:
				Spawner.Spawn(class'WaterExplosion',,, HitLoc, ImpactRot);
				break;

			case WC_TankShell:
				Spawner.Spawn(class'WaterExplosion',,, HitLoc, ImpactRot);
				break;
		}
		return;
	}
}

//*********************************************************
//	HandleMeleeImpact
//*********************************************************
function HandleMeleeImpact( Actor Spawner, Material HitMaterial, Vector ImpactLoc, Rotator ImpactRot)
{
	CreateHudWaterEffect( Spawner.Level.GetLocalPlayerController(), ImpactLoc, WaterEffectSquaredDistBullet, WaterEffectParticleCountBullet, false, true );

	if ( !bDisableEmitters )
	{
		Spawner.Spawn(class'WaterSplashSmall',,, ImpactLoc, ImpactRot);
	}

}


//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	GrenadeBounceSoundFile = "IMPACTS.GRENADE_WATER"
	ImpactSoundFile = "IMPACTS.BULLET_WATER"
	MeleeImpactSoundFile = "IMPACTS.SPLASH_SMALL"
	WaterEffectSquaredDistBullet = 262144.0
	WaterEffectSquaredDistExplosion = 1048576.0
	WaterEffectParticleCountBullet = (Min=15,Max=25)
	WaterEffectParticleCountExplosion = (Min=25,Max=250)
}
