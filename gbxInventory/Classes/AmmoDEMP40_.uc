class AmmoDEMP40_ extends gbxAmmo;


defaultproperties
{
    ItemName="German MP40 Bullets"

	WeaponKick=(x=125,y=0,z=350)
	WeaponKickZoomed=(x=75,y=0,z=200)

	KickRecoverRate = 6.0;

    PickupClass=class'PickupAmmoDEMP40_'

   MaxAmmo=224
   InitialAmount=128

   AmmoShellClass=class'ShellUSThompson'
   BulletTracerClass=class'EmitterBulletTracerGeneric'
}
