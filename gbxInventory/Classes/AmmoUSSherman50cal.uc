//=============================================================================
// US Sherman tank 50 cal. machine gun ammunition class.
//=============================================================================
class AmmoUSSherman50cal extends gbxAmmo;


//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
    ItemName="US Sherman tank 50 cal ammunition"

    PickupClass=None
    MaxAmmo=400
    InitialAmount=400

	bUnlimited=true
	BulletTracerClass=class'EmitterBulletTracerUS'
	AmmoShellClass=class'ShellUSM1_'

	WeaponKick=(x=0,y=0,z=0)
	WeaponKickMin=(x=-100,y=0,z=-50)
	WeaponKickMax=(x=100,y=0,z=400)
	WeaponKickZoomed=(x=0,y=0,z=0)
	WeaponKickZoomedMin=(x=-100,y=0,z=-50)
	WeaponKickZoomedMax=(x=100,y=0,z=400)
	KickRecoverRate=3.0;
	KickRecoverRateZoomed=3.0;
	bRandomizeWeaponKick=true
}
