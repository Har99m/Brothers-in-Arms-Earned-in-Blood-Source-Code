class AmmoUSM3A1_ extends gbxAmmo;


defaultproperties
{
    ItemName="US M3A1 Sub-Machine Gun Bullets"

	WeaponKick=(x=125,y=0,z=350)
	WeaponKickZoomed=(x=75,y=0,z=200)

	KickRecoverRate = 6.0;

	PickupClass=class'PickupAmmoUSM3A1_'

	MaxAmmo=210
	InitialAmount=120

	AmmoShellClass=class'ShellUSM3A1_'
	BulletTracerClass=class'EmitterBulletTracerGeneric'
}
