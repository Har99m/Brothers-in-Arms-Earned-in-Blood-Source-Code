class AmmoDEFG42Sniper extends gbxAmmo;


defaultproperties
{
    ItemName="US BAR Bullets"

	WeaponKick=(x=125,y=0,z=500)
	WeaponKickZoomed=(x=100,y=0,z=500)

	KickRecoverRate = 6;

    PickupClass=class'PickupAmmoDEFG42_'
    MaxAmmo=210
    InitialAmount=120

	AmmoShellClass=class'ShellDEFG42_'
	BulletTracerClass=class'EmitterBulletTracerUS'
}
