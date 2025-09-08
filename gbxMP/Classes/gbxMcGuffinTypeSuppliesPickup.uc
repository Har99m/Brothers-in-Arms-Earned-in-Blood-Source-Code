// GEARBOX 2004-10-22 JWS created
//
// usage: the supplies for MP missions
class gbxMcGuffinTypeSuppliesPickup extends gbxMcGuffinPickup;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("S_military_us.equipment.us_map_bag", class'StaticMesh')));
	SetDrawType( DT_StaticMesh );
}

defaultproperties
{
	InventoryType=class'gbxMcGuffinTypeSupplies'
	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
//	StaticMesh=StaticMesh'S_military_us.equipment.us_map_bag'
	PickupMessage="You got The Supplies."
	DrawScale3D = (X=1.0,Y=1.0,Z=1.0)
}