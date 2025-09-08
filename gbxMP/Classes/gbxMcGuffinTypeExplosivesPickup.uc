// GEARBOX 2004-10-22 JWS created
//
// usage: the explosives for MP missions
class gbxMcGuffinTypeExplosivesPickup extends gbxMcGuffinPickup;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_mp_misc.mcguffins.explosives", class'StaticMesh')));
	SetDrawType( DT_StaticMesh );
}

defaultproperties
{
	InventoryType=class'gbxMcGuffinTypeExplosives'
	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
//	StaticMesh=StaticMesh's_mp_misc.mcguffins.explosives'
	PickupMessage="You got the Explosives."
	DrawScale3D = (X=1.0,Y=1.0,Z=1.0)
}
