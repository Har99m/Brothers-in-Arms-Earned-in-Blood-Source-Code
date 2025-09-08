//*********************************************************
// ImpactHandlerFlesh.uc
//
// MaterialImpact subclass responsible for spawning visual/sound
// effects when weapons strike flesh (like dead cows/horses).
//
//*********************************************************
class ImpactHandlerFlesh extends MaterialImpact
	transient
	native;



//*********************************************************
//	HandleBulletImpact
//*********************************************************
event HandleBulletImpact(Actor HitActor, Actor Spawner, EWeaponCategory WeaponCategory, Vector ImpactLoc, Rotator ImpactRot, bool bLowDetail)
{
	Super.HandleBulletImpact( HitActor, Spawner, WeaponCategory, ImpactLoc, ImpactRot, bLowDetail );

	if ( !bDisableEmitters )
	{
		Spawner.Spawn(class'ImpactEmitterFlesh',,, ImpactLoc, ImpactRot);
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
		Spawner.Spawn(class'ImpactEmitterFlesh',,, ImpactLoc, ImpactRot);
	}
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FootStepSoundFile = "PLAYER.FOOTSTEPS_DIRT"
	FootTurnSoundFile = "PLAYER.FOOTSTEPS_SHUFFLE_DIRT"

	ImpactSoundFile = "IMPACTS.BULLET_BODY"
	MeleeImpactSoundFile = "IMPACTS.BULLET_DIRT"
	GrenadeBounceSoundFile = "IMPACTS.GRENADE_BODY"
}
