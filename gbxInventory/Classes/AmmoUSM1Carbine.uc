class AmmoUSM1Carbine extends gbxAmmo;


defaultproperties
{
    ItemName="US Carbine Bullets"

	//WeaponKick=(x=200,y=25,z=800)
	WeaponKick=(x=125,y=0,z=250)
	WeaponKickZoomed=(x=150,y=10,z=600)

	KickRecoverRate = 2.5

    PickupClass=class'PickupAmmoUSM1Carbine'
    MaxAmmo=75
    InitialAmount=45

	AmmoShellClass=class'ShellUSM1_'
	BulletTracerClass=class'EmitterBulletTracerGeneric'
}
