//*********************************************************
// ImpactHandlerAirExplosions.uc
//
// Author: Stephen Palmer
// 10/15/2003
//
// MaterialImpact subclass responsible for spawning visual/sound
// effects when explosions happen in mid-air
//
//*********************************************************
class ImpactHandlerAirExplosions extends MaterialImpact
	transient
	native;


//---------------------------------------------------------
//	HandleExplosionImpact
//---------------------------------------------------------
function HandleExplosionImpact(Actor Spawner, EWeaponCategory WeaponCategory, Vector ImpactLoc, Rotator ImpactRot)
{
	switch( WeaponCategory )
	{
		case WC_Grenade :

			Spawner.Spawn(class'GrenadeExplosionAir',,, ImpactLoc, ImpactRot);
			break;

		case WC_LightExplosive :
			break;

		case WC_HeavyExplosive :
			break;

		case WC_Mortar:

			Spawner.Spawn(class'MortarExplosionDefault',,, ImpactLoc, ImpactRot);
			break;

		case WC_Bazooka:

			Spawner.Spawn(class'BazookaExplosionAir',,, ImpactLoc, ImpactRot);
			break;

		case WC_TankShell:

			Spawner.Spawn(class'TankShellExplosionAir',,, ImpactLoc, ImpactRot);
			break;
	}
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
}
