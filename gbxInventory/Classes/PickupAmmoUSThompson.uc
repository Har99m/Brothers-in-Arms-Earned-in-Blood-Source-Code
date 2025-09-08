class PickupAmmoUSThompson extends Ammo;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_military_us.Equipment.us_para_ammobag", class'StaticMesh')));
}

defaultproperties
{
    InventoryType=class'AmmoUSThompson'

    MessageClass=class'PickupMessagePlus'
    PickupMessage="US M1A1 Sub-Machine Gun Ammo"
//    PickupSound=Sound'PickupSounds.AssaultAmmoPickup'
    PickupForce="PickupAmmoUSThompson"  // jdf

    AmmoAmount=100
    MaxDesireability=0.240000

	// GBX:najnaj
//	StaticMesh=StaticMesh's_military_us.equipment.us_para_ammobag'
    DrawType=DT_STATICMESH
    bAcceptsProjectors=false
}
