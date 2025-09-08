//*********************************************************
// ImpactHandlerGrass.uc
//
// Author: Neil Johnson
// 5/14/2003
//
// MaterialImpact subclass responsible for spawning visual/sound
// effects when weapons strike grassy surfaces.
//
//*********************************************************
class ImpactHandlerGrass extends MaterialImpact
	transient
	native;

#exec OBJ LOAD FILE=..\texture\t_effect.utx

var float DirtEffectSquaredDistBullet;
var float DirtEffectSquaredDistExplosion;
var range DirtEffectParticleCountBullet;
var range DirtEffectParticleCountExplosion;

// GBX:PAD: I'm putting this here, even though this data is initialized in default properties, just because this handler
// is only created once per game session, but since the data is transient, it gets wiped when changing from Entry to the next map.
function Initialize()
{
	Super.Initialize();

	if (ImpactDecals[0] == None)
	{
		ImpactDecals[0]=Texture't_effect.decal.d_grass_02';
		ImpactDecals[1]=Texture't_effect.decal.d_grass_02';
		ImpactDecals[2]=Texture't_effect.decal.d_grass_03';
		ImpactDecals[3]=Texture't_effect.decal.d_grass_04';
	}
}

//*********************************************************
//	HandleBulletImpact
//*********************************************************
event HandleBulletImpact(Actor HitActor, Actor Spawner, EWeaponCategory WeaponCategory, Vector ImpactLoc, Rotator ImpactRot, bool bLowDetail)
{
	Super.HandleBulletImpact( HitActor, Spawner, WeaponCategory, ImpactLoc, ImpactRot, bLowDetail );

	CreateHudDirtEffect( Spawner.Level.GetLocalPlayerController(), ImpactLoc, DirtEffectSquaredDistBullet, DirtEffectParticleCountBullet, false, true );

	if ( !bDisableEmitters )
	{
		Spawner.Spawn(class'ImpactEmitterGrass',,, ImpactLoc, ImpactRot);
	}
}

//*********************************************************
//	HandleExplosionImpact
//*********************************************************
function HandleExplosionImpact(Actor Spawner, EWeaponCategory WeaponCategory, Vector ImpactLoc, Rotator ImpactRot)
{
	CreateHudDirtEffect( Spawner.Level.GetLocalPlayerController(), ImpactLoc, DirtEffectSquaredDistExplosion, DirtEffectParticleCountExplosion, true, false );

	switch( WeaponCategory )
	{
		case WC_Grenade :

			Spawner.Spawn(class'GrenadeExplosionGrass',,, ImpactLoc, ImpactRot);
			break;

		case WC_LightExplosive :
			break;

		case WC_HeavyExplosive :
			break;

		case WC_Mortar:

			Spawner.Spawn(class'MortarExplosionDefault',,, ImpactLoc, ImpactRot);
			break;

		case WC_Bazooka:

			Spawner.Spawn(class'BazookaExplosionGrass',,, ImpactLoc, ImpactRot);
			break;

		case WC_TankShell:

			Spawner.Spawn(class'TankShellExplosionGrass',,, ImpactLoc, ImpactRot);
			break;
	}
}

//*********************************************************
//	HandleMeleeImpact
//*********************************************************
function HandleMeleeImpact( Actor Spawner, Material HitMaterial, Vector ImpactLoc, Rotator ImpactRot)
{
	CreateHudDirtEffect( Spawner.Level.GetLocalPlayerController(), ImpactLoc, DirtEffectSquaredDistBullet, DirtEffectParticleCountBullet, false, true );

	if ( !bDisableEmitters )
	{
		Spawner.Spawn(class'ImpactEmitterGrass',,, ImpactLoc, ImpactRot);
	}
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FootStepSoundFile = "PLAYER.FOOTSTEPS_DIRT"
	FootTurnSoundFile = "PLAYER.FOOTSTEPS_SHUFFLE_DIRT"

	ImpactSoundFile = "IMPACTS.BULLET_DIRT"
	MeleeImpactSoundFile = "IMPACTS.BULLET_DIRT"
	GrenadeBounceSoundFile = "IMPACTS.GRENADE_GRASS"

	ImpactDecals(0)=Texture't_effect.decal.d_grass_02'
	ImpactDecals(1)=Texture't_effect.decal.d_grass_02'
	ImpactDecals(2)=Texture't_effect.decal.d_grass_03'
	ImpactDecals(3)=Texture't_effect.decal.d_grass_04'

	DirtEffectSquaredDistBullet = 262144.0
	DirtEffectSquaredDistExplosion = 1048576.0
	DirtEffectParticleCountBullet = (Min=15,Max=25)
	DirtEffectParticleCountExplosion = (Min=25,Max=250)
}
