class AmmoUSBar extends gbxAmmo;


defaultproperties
{
    ItemName="US BAR Bullets"

	WeaponKick=(x=125,y=0,z=400)
	WeaponKickZoomed=(x=100,y=0,z=300)

	KickRecoverRate = 4;

    PickupClass=class'PickupAmmoUSBar'
    MaxAmmo=240
    InitialAmount=120

	AmmoShellClass=class'ShellUSBar'
	BulletTracerClass=class'EmitterBulletTracerUS'
}
