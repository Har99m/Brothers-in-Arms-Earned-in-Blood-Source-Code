class AmmoDEK98_ extends gbxAmmo;


defaultproperties
{
    ItemName="German K98 Bullets"

    PickupClass=class'PickupAmmoDEK98_'
    MaxAmmo=65
    InitialAmount=35

	WeaponKick=(x=125,y=0,z=400)
	WeaponKickZoomed=(x=150,y=10,z=1200)

	KickRecoverRate = 1.4;

	AmmoShellClass=class'ShellDEK98_'
	BulletTracerClass=class'EmitterBulletTracerGeneric'
}
