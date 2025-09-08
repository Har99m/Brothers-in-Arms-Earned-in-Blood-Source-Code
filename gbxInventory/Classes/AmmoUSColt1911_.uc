class AmmoUSColt1911_ extends gbxAmmo;


defaultproperties
{
    ItemName="US .45 Bullets"

	WeaponKick=(x=100,y=0,z=200)
	WeaponKickZoomed=(x=150,y=0,z=600)

	KickRecoverRate = 6.0;

    PickupClass=class'PickupAmmoUSColt1911_'
    MaxAmmo=84
    InitialAmount=21

	AmmoShellClass=class'ShellUSColt1911_'
}
