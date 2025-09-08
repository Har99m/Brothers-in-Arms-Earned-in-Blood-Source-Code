class PickupUsableBandage extends gbxWeaponPickup
	placeable;


defaultproperties
{
	InventoryType=class'UsableBandage'
	PickupMessage="You picked up a Bandage."
//	PickupSound=Sound'WeaponPickup'
//	StaticMesh=StaticMesh's_temp_us_weapons.Equipment.Firstaid'
//	Mesh=Mesh'GeistGL3'
	CollisionRadius=34.000000
	CollisionHeight=8.000000

	m_eWeaponType=WeaponSecondary
    bAcceptsProjectors=false
}
