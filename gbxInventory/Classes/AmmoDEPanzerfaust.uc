class AmmoDEPanzerfaust extends gbxAmmo;


defaultproperties
{
    ItemName="German Panzerfaust Ammo"

	//WeaponKick=(x=200,y=25,z=800)
	WeaponKick=(x=125,y=0,z=350)
	WeaponKickZoomed=(x=150,y=10,z=600)

	KickRecoverRate = 5.0;

    PickupClass=class'PickupAmmoDEPanzerfaust'
    MaxAmmo=1
    InitialAmount=1

	AmmoShellClass=None
	BulletTracerClass=None
}
