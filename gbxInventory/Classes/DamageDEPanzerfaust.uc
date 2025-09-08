// ====================================================================
//  Class:  DamageDEPanzerfaust
//
// (c) 2001, Epic Games, Inc - All Rights Reserved
// ====================================================================

class DamageDEPanzerfaust extends gbxDamageExploded;


defaultproperties
{
    DeathString="%k ripped %o full of holes with the %w."
	bArmorStops=false
	GibModifier=+0.4
	LowDetailEffect=None
	LowDetailEmitter=class'gbxBloodEffect'
	LowDetailHeadshotEmitter=class'gbxBloodEffectHeadshot'
	LowDetailLittleEmitter=class'gbxBloodEffectLittle'
	bInstantHit=true
	bFastInstantHit=true
	DamageWeaponName="German Panzerfaust"
	PawnDamageEffect=None
	PawnDamageEmitter=class'gbxBloodEffect'
	PawnDamageHeadshotEmitter=class'gbxBloodEffectHeadshot'
	PawnDamageLittleEmitter=class'gbxBloodEffectLittle'
	DamageDesc=2
	DamageThreshold=15
	DamageKick=(x=512,y=0,z=512)
	BloodDecal=class'BloodScorch'
	
	m_bDamagesArmor=true
	m_bExplosiveDamage=true
}
