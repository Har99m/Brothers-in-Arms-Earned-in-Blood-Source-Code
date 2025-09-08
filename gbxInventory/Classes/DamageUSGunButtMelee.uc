// ====================================================================
//  Class:  DamageUSBarMelee
//
// (c) 2001, Epic Games, Inc - All Rights Reserved
// ====================================================================

class DamageUSGunButtMelee extends gbxDamageType;


defaultproperties
{
    DeathString="%k ripped %o full of holes with the %w."
	bArmorStops=true
	GibModifier=+0.4
	LowDetailEffect=None
	LowDetailEmitter=None
	LowDetailHeadshotEmitter=None
	LowDetailLittleEmitter=None
	bInstantHit=true
	bFastInstantHit=true
	DamageWeaponName="US BAR"
	PawnDamageEffect=None
	PawnDamageEmitter=None
	PawnDamageHeadshotEmitter=None
	PawnDamageLittleEmitter=None
	DamageDesc=2
	DamageThreshold=15
	DamageKick=(x=512,y=0,z=512)
	BloodDecal=None
	bKUseOwnDeathVel=true
	KDeathVel=50
}
