//=============================================================================
// PickupWeapUSM3A1_
//=============================================================================
class PickupWeapUSM3A1_ extends gbxWeaponPickup
	placeable;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_us.us_m3a1", class'StaticMesh')));
	SetDrawType( DT_StaticMesh );
}

defaultproperties
{
    InventoryType=class'WeapUSM3A1_'

	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
    MessageClass=class'PickupMessagePlus'
    PickupMessage="You got the US M3A1 Sub-Machine Gun."
//    PickupSound=Sound'PickupSounds.AssaultRiflePickup'
    PickupForce="PickupUSM3A1_"  // jdf
    PickupName="US M3A1 Sub-Machine Gun"

	MaxDesireability=+0.4

//    StaticMesh=StaticMesh's_npc_weapon_us.us_m3a1'
//    DrawType=DT_StaticMesh
    DrawScale=1.0
    bAcceptsProjectors=false

	DropCueName="GEAR.DROPMACHINEGUN"

	AmmoAmount(0)=140
	ClipAmount(0)=20
}
