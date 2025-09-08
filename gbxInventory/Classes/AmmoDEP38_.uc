class AmmoDEP38_ extends gbxAmmo;


defaultproperties
{
    ItemName="German P38 Bullets"

	WeaponKick=(x=50,y=0,z=100)
	WeaponKickZoomed=(x=100,y=0,z=400)

	KickRecoverRate = 6.0;

    PickupClass=class'PickupAmmoDEP38_'
    MaxAmmo=96
    InitialAmount=24

	AmmoShellClass=class'ShellDEP38_'
}
