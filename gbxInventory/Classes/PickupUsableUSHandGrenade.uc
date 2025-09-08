class PickupUsableUSHandGrenade extends gbxWeaponPickup
	placeable;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_military_us.Equipment.us_para_ammobag", class'StaticMesh')));
}

defaultproperties
{
	InventoryType=class'UsableUSHandGrenade'
	PickupMessage="You picked up a Hand Grenade."
//	PickupSound=Sound'WeaponPickup'
	// GBX:najnaj
//	StaticMesh=StaticMesh's_military_us.equipment.us_para_ammobag'
    DrawType=DT_STATICMESH
	CollisionRadius=34.000000
	CollisionHeight=8.000000

	m_eWeaponType=WeaponSecondary
    bAcceptsProjectors=false
}
