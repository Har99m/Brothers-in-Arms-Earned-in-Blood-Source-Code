class AmmoUSM1_ extends gbxAmmo;


defaultproperties
{
    ItemName="US M1 Bullets"

	//WeaponKick=(x=200,y=25,z=800)
	WeaponKick=(x=125,y=0,z=300)
	WeaponKickZoomed=(x=150,y=10,z=1000)

	KickRecoverRate = 1.6;

    PickupClass=class'PickupAmmoUSM1_'
    MaxAmmo=88
    InitialAmount=48

	AmmoShellClass=class'ShellUSM1_'
	BulletTracerClass=class'EmitterBulletTracerGeneric'
}
