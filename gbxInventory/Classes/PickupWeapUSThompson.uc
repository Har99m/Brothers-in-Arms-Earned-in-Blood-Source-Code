//=============================================================================
// PickupWeapUSThompson
//=============================================================================
class PickupWeapUSThompson extends gbxWeaponPickup
	placeable;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_us.us_thompson", class'StaticMesh')));
	SetDrawType( DT_StaticMesh );
}

defaultproperties
{
    InventoryType=class'WeapUSThompson'

	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
    MessageClass=class'PickupMessagePlus'
    PickupMessage="You got the US M1A1 Sub-Machine Gun."
//    PickupSound=Sound'PickupSounds.AssaultRiflePickup'
    PickupForce="PickupUSThompson"  // jdf
    PickupName="US M1A1 Sub-Machine Gun"

	MaxDesireability=+0.4

//    StaticMesh=StaticMesh's_npc_weapon_us.us_thompson'
//    DrawType=DT_StaticMesh
    DrawScale=1.0
    bAcceptsProjectors=false

	DropCueName="GEAR.DROPMACHINEGUN"

	AmmoAmount(0)=140
	ClipAmount(0)=20
}
