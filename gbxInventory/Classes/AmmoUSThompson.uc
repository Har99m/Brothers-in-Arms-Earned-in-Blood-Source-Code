class AmmoUSThompson extends gbxAmmo;


defaultproperties
{
    ItemName="US M1A1 Sub-Machine Gun Bullets"

	WeaponKick=(x=125,y=0,z=350)
	WeaponKickZoomed=(x=75,y=0,z=200)

	KickRecoverRate = 6.0;

	PickupClass=class'PickupAmmoUSThompson'

	MaxAmmo=140
	InitialAmount=80

	AmmoShellClass=class'ShellUSThompson'
	BulletTracerClass=class'EmitterBulletTracerGeneric'
}
