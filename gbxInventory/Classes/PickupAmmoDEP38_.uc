class PickupAmmoDEP38_ extends Ammo;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_military_us.Equipment.us_para_ammobag", class'StaticMesh')));
}

defaultproperties
{
    InventoryType=class'AmmoDEP38_'

    MessageClass=class'PickupMessagePlus'
    PickupMessage="US .45 Ammo"
//    PickupSound=Sound'PickupSounds.AssaultAmmoPickup'
    PickupForce="PickupAmmoDEP38_"  // jdf

    AmmoAmount=96
    MaxDesireability=0.240000

	// GBX:najnaj
//	StaticMesh=StaticMesh's_military_us.equipment.us_para_ammobag'
    DrawType=DT_STATICMESH
    bAcceptsProjectors=false
}
