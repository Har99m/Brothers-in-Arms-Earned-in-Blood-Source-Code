class TankGrenade extends gbxExplosive;


defaultproperties
{
	bCollideActors=false
	bCollideWorld=false
	bCollideWhenPlacing=false

	Physics=PHYS_None

	DrawType=None

	bHidden=false
	
	MyDamageType=class'DamageGammonBomb'	

	ExplosionDecal=None
	Damage=500.000000
	DamageRadius=375.000000
	HeavyTraumaRadius=500.0
	MomentumTransfer=50000

	flFuseTime=10.0

	ShakeRadius=2000.000000
	ViewRollTime=0.200000
	RollMag=20.000000
	RollRate=100.000000
	OffsetMagVertical=20.000000
	OffsetRateVertical=800.000000
	OffsetMagHorizontal=20.000000
	OffsetRateHorizontal=800.000000
	OffsetIterations=10.000000	
}