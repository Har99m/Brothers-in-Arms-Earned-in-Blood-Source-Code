class PickupAmmoDEMP40_ extends Ammo;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_military_us.Equipment.us_para_ammobag", class'StaticMesh')));
}

defaultproperties
{
    InventoryType=class'AmmoDEMP40_'

    MessageClass=class'PickupMessagePlus'
    PickupMessage="German MP40 Ammo"
//    PickupSound=Sound'PickupSounds.AssaultAmmoPickup'
    PickupForce="PickupAmmoDEMP40_"  // jdf

    AmmoAmount=100
    MaxDesireability=0.240000

	// GBX:najnaj
//	StaticMesh=StaticMesh's_military_us.equipment.us_para_ammobag'
    DrawType=DT_STATICMESH
    bAcceptsProjectors=false
}
