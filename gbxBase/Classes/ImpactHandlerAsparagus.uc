//=============================================================================
// ImpactHandlerAsparagus.uc
//
// Author: Stephen Palmer
// 2/03/2005
//
// MaterialImpact subclass responsible for spawning visual/sound
// effects when weapons strike wooden surfaces.
//
//=============================================================================
class ImpactHandlerAsparagus extends MaterialImpact
	transient
	native;

#exec OBJ LOAD FILE=..\texture\t_effect.utx

//---------------------------------------------------------
//	HandleExplosionImpact
//---------------------------------------------------------
function HandleExplosionImpact(Actor Spawner, EWeaponCategory WeaponCategory, Vector ImpactLoc, Rotator ImpactRot)
{
	Spawner.Spawn(class'GrenadeExplosionAsparagus',,, ImpactLoc, ImpactRot);
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
}
