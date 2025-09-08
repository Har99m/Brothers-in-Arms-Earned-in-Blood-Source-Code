//*********************************************************
// ImpactHandlerStone.uc
//
// Author: Neil Johnson
// 9/8/2003
//
// MaterialImpact subclass responsible for spawning visual/sound
// effects when weapons strike stone surfaces.
//
//*********************************************************
class ImpactHandlerStone extends MaterialImpact
	transient
	native;

#exec OBJ LOAD FILE=..\texture\t_effect.utx



var Sound RicochetSound;
var String RicochetSoundFile;

//*********************************************************
//	Initialize
//*********************************************************
function Initialize()
{
	Super.Initialize();

	if (ImpactDecals[0] == None)
	{
		ImpactDecals[0]=Texture't_effect.decal.d_stone_01';
		ImpactDecals[1]=Texture't_effect.decal.d_stone_02';
		ImpactDecals[2]=Texture't_effect.decal.d_stone_03';
		ImpactDecals[3]=Texture't_effect.decal.d_stone_04';
	}
}

//*********************************************************
//	HandleBulletImpact
//*********************************************************
event HandleBulletImpact(Actor HitActor, Actor Spawner, EWeaponCategory WeaponCategory, Vector ImpactLoc, Rotator ImpactRot, bool bLowDetail)
{
	Super.HandleBulletImpact( HitActor, Spawner, WeaponCategory, ImpactLoc, ImpactRot, bLowDetail );

	if ( !bDisableEmitters )
	{
//		Spawner.Spawn(class'ImpactEmitterStone',,, ImpactLoc, ImpactRot);
		Spawner.Spawn(class'ImpactEmitterDefault',,, ImpactLoc, ImpactRot);
	}
}

//*********************************************************
//	HandleExplosionImpact
//*********************************************************
function HandleExplosionImpact(Actor Spawner, EWeaponCategory WeaponCategory, Vector ImpactLoc, Rotator ImpactRot)
{
	switch( WeaponCategory )
	{
		case WC_Grenade :

			Spawner.Spawn(class'GrenadeExplosionStone',,, ImpactLoc, ImpactRot);
			break;

		case WC_LightExplosive :
			break;

		case WC_HeavyExplosive :
			break;

		case WC_Mortar:

			Spawner.Spawn(class'MortarExplosionDefault',,, ImpactLoc, ImpactRot);
			break;

		case WC_Bazooka:

			Spawner.Spawn(class'BazookaExplosionStone',,, ImpactLoc, ImpactRot);
			break;

		case WC_TankShell:

			Spawner.Spawn(class'TankShellExplosionStone',,, ImpactLoc, ImpactRot);
			break;
	}
}

//*********************************************************
//	HandleMeleeImpact
//*********************************************************
function HandleMeleeImpact( Actor Spawner, Material HitMaterial, Vector ImpactLoc, Rotator ImpactRot)
{
	if ( !bDisableEmitters )
	{
//		Spawner.Spawn(class'ImpactEmitterStone',,, ImpactLoc, ImpactRot);
		Spawner.Spawn(class'ImpactEmitterDefault',,, ImpactLoc, ImpactRot);
	}
}

//*********************************************************
//	PlayBulletImpactSound
//*********************************************************
function PlayBulletImpactSound(EWeaponCategory WeaponCategory, Vector ImpactLoc )
{
	Super.PlayBulletImpactSound( WeaponCategory, ImpactLoc );
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FootStepSoundFile = "PLAYER.FOOTSTEPS_STONE"
	FootTurnSoundFile = "PLAYER.FOOTSTEPS_SHUFFLE_STONE"
	
	ImpactSoundFile = "IMPACTS.BULLET_STONE"
	MeleeImpactSoundFile = "IMPACTS.BULLET_STONE"
	GrenadeBounceSoundFile = "IMPACTS.GRENADE_STONE"

	ImpactDecals(0)=Texture't_effect.decal.d_stone_01'
	ImpactDecals(1)=Texture't_effect.decal.d_stone_02'
	ImpactDecals(2)=Texture't_effect.decal.d_stone_03'
	ImpactDecals(3)=Texture't_effect.decal.d_stone_04'
}
