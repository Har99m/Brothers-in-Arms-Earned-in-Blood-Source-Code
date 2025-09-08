//*********************************************************
// ImpactHandlerDefault.uc
//
// Author: Stephen Palmer
// 10/15/2003
//
// MaterialImpact subclass responsible for spawning visual/sound
// effects when weapons strike undefined surfaces.
//
//*********************************************************
class ImpactHandlerDefault extends MaterialImpact
	transient
	native;

#exec OBJ LOAD FILE=..\texture\t_effect.utx



// GBX:PAD: I'm putting this here, even though this data is initialized in default properties, just because this handler
// is only created once per game session, but since the data is transient, it gets wiped when changing from Entry to the next map.
function Initialize()
{
	Super.Initialize();
	
	if (ImpactDecals[0] == None)
	{
		ImpactDecals[0]=Texture't_effect.decal.d_default_01';
		ImpactDecals[1]=Texture't_effect.decal.d_default_02';
		ImpactDecals[2]=Texture't_effect.decal.d_default_03';
		ImpactDecals[3]=Texture't_effect.decal.d_default_04';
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
//	HandleMeleeImpact
//*********************************************************
function HandleMeleeImpact( Actor Spawner, Material HitMaterial, Vector ImpactLoc, Rotator ImpactRot)
{
	if ( !bDisableEmitters )
	{
		Spawner.Spawn(class'ImpactEmitterDefault',,, ImpactLoc, ImpactRot);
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
	GrenadeBounceSoundFile = "IMPACTS.GRENADE_DIRT"

	ImpactDecals(0)=Texture't_effect.decal.d_default_01'
	ImpactDecals(1)=Texture't_effect.decal.d_default_02'
	ImpactDecals(2)=Texture't_effect.decal.d_default_03'
	ImpactDecals(3)=Texture't_effect.decal.d_default_04'
}
