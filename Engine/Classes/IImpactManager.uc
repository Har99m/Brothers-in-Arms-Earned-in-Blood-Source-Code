//*********************************************************
// IImpactManager.uc
//
// Author: Neil Johnson
// 5/20/2003
//
// Declares the interface for gbxEffects.ImpactManager.
// Basically this class is no more than a stub that allows
// the Engine package to use ImpactManager (since Engine is
// declared above gbxEffects in the hierarchy, it could not
// use it otherwise.
//
//*********************************************************
class IImpactManager extends Object
	native
	abstract
	transient;



static function IImpactManager GetInstance( optional Object InOuter, optional Actor Spawner );

function HandleExplosionImpact(
		Actor						Spawner,
		Material					HitMaterial,
		EWeaponCategory				WeaponCategory,
		Vector						ImpactLoc,
		Rotator						ImpactRot);

function HandleMeleeImpact( 
		Actor						Spawner, 
		Material					HitMaterial, 
		bool						HitWater, 
		Vector						ImpactLoc, 
		Rotator						ImpactRot);

event HandleBulletImpact(
        Actor                       HitActor,
		Actor						Spawner,
		Material					HitMaterial,
		Bool						HitWater,
		EWeaponCategory				WeaponCategory,
		Vector						ImpactLoc,
		Rotator						ImpactRot);

function Initialize( Actor Spawner );
function HandleFootStep( Material FloorMat, Actor Sponsor );
function HandleFootTurn( Material FloorMat, Actor Sponsor );
function HandleGrenadeBounce( Material FloorMat, Actor Sponsor, bool bInWater );
