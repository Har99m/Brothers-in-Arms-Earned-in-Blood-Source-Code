class AmmoUSBazooka extends gbxAmmo;


defaultproperties
{
    ItemName="US Bazooka Ammo"

	//WeaponKick=(x=200,y=25,z=800)
	WeaponKick=(x=125,y=0,z=350)
	WeaponKickZoomed=(x=150,y=10,z=600)

	KickRecoverRate = 5.0;

    PickupClass=class'PickupAmmoUSBazooka'
    MaxAmmo=10
    InitialAmount=5

	AmmoShellClass=None
	BulletTracerClass=class'EmitterBulletTracerGeneric'
}
