class PickupAmmoDEK98_ extends Ammo;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_military_us.Equipment.us_para_ammobag", class'StaticMesh')));
}

defaultproperties
{
    InventoryType=class'AmmoDEK98_'

    MessageClass=class'PickupMessagePlus'
    PickupMessage="German K98 Ammo"
//    PickupSound=Sound'PickupSounds.AssaultAmmoPickup'
    PickupForce="PickupAmmoDEK98_"  // jdf

    AmmoAmount=100
    MaxDesireability=0.240000

	// GBX:najnaj
//	StaticMesh=StaticMesh's_military_us.Equipment.us_para_ammobag'
    DrawType=DT_STATICMESH
    bAcceptsProjectors=false
}
