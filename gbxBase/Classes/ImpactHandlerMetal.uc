//*********************************************************
// ImpactHandlerMetal.uc
//
// Author: Neil Johnson
// 5/14/2003
//
// MaterialImpact subclass responsible for spawning visual/sound
// effects when weapons strike metal surfaces.
//
//*********************************************************
class ImpactHandlerMetal extends MaterialImpact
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

	// Play the ricochet sound cue
	if( RicochetSoundFile != "" )
		RicochetSound = Sound( DynamicLoadObject( RicochetSoundFile, class'Sound' ) );

	if (ImpactDecals[0] == None)
	{
		ImpactDecals[0]=Texture't_effect.decal.d_metal_01';
		ImpactDecals[1]=Texture't_effect.decal.d_metal_02';
		ImpactDecals[2]=Texture't_effect.decal.d_metal_03';
		ImpactDecals[3]=Texture't_effect.decal.d_metal_04';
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
		Spawner.Spawn(class'ImpactEmitterMetal',,, ImpactLoc, ImpactRot);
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

			Spawner.Spawn(class'GrenadeExplosionDefault',,, ImpactLoc, ImpactRot);
			break;

		case WC_LightExplosive :
			break;

		case WC_HeavyExplosive :
			break;

		case WC_Mortar:

			Spawner.Spawn(class'MortarExplosionDefault',,, ImpactLoc, ImpactRot);
			break;

		case WC_Bazooka:

			Spawner.Spawn(class'BazookaExplosionDefault',,, ImpactLoc, ImpactRot);
			break;

		case WC_TankShell:

			Spawner.Spawn(class'TankShellExplosionDefault',,, ImpactLoc, ImpactRot);
			break;
	}
}

//*********************************************************
//	PlayBulletImpactSound
//*********************************************************
function PlayBulletImpactSound(EWeaponCategory WeaponCategory, Vector ImpactLoc )
{
	Super.PlayBulletImpactSound( WeaponCategory, ImpactLoc );

	if( RicochetSound != None && Proxy != None )
		Proxy.PlaySound( RicochetSound, SLOT_None );
}

//*********************************************************
//	HandleMeleeImpact
//*********************************************************
function HandleMeleeImpact( Actor Spawner, Material HitMaterial, Vector ImpactLoc, Rotator ImpactRot)
{
	if ( !bDisableEmitters )
	{
		Spawner.Spawn(class'ImpactEmitterMetal',,, ImpactLoc, ImpactRot);
	}
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FootStepSoundFile = "PLAYER.FOOTSTEPS_STONE"
	FootTurnSoundFile = "PLAYER.FOOTSTEPS_SHUFFLE_STONE"
	
	ImpactSoundFile = "IMPACTS.BULLET_METAL"
	MeleeImpactSoundFile = "IMPACTS.BULLET_METAL"
	RicochetSoundFile = "IMPACTS.RICOCHET"
	GrenadeBounceSoundFile = "IMPACTS.GRENADE_METAL"

	ImpactDecals(0)=Texture't_effect.decal.d_metal_01'
	ImpactDecals(1)=Texture't_effect.decal.d_metal_02'
	ImpactDecals(2)=Texture't_effect.decal.d_metal_03'
	ImpactDecals(3)=Texture't_effect.decal.d_metal_04'
}
