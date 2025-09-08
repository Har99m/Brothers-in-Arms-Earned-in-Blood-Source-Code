class AmmoDESTG44_ extends gbxAmmo;


defaultproperties
{
    ItemName="US BAR Bullets"

	WeaponKick=(x=125,y=0,z=400)
	WeaponKickZoomed=(x=100,y=0,z=300)

	KickRecoverRate = 6;

    PickupClass=class'PickupAmmoDESTG44_'
    MaxAmmo=210
    InitialAmount=120

	AmmoShellClass=class'ShellDESTG44_'
	BulletTracerClass=class'EmitterBulletTracerUS'
}
