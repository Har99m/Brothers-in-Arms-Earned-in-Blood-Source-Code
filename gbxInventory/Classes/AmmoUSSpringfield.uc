class AmmoUSSpringfield extends gbxAmmo;


defaultproperties
{
    ItemName="US Carbine Bullets"

	//WeaponKick=(x=200,y=25,z=800)
	WeaponKick=(x=125,y=0,z=350)
	WeaponKickZoomed=(x=150,y=10,z=600)

	KickRecoverRate = 1.8;

    PickupClass=class'PickupAmmoUSSpringfield'
    MaxAmmo=55
    InitialAmount=30

	AmmoShellClass=class'ShellUSM1_'
	BulletTracerClass=class'EmitterBulletTracerGeneric'
}
