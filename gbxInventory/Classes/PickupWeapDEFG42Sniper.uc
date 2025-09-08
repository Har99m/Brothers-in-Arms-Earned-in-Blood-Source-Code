//=============================================================================
// PickupWeapDEFG42Sniper
//=============================================================================
class PickupWeapDEFG42Sniper extends gbxWeaponPickup
	placeable;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_de.de_fg42_sniper", class'StaticMesh')));
	SetDrawType( DT_StaticMesh );
}

defaultproperties
{
    InventoryType=class'WeapDEFG42Sniper'

	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
    MessageClass=class'PickupMessagePlus'
    PickupMessage="You got the German FG42 automatic rifle with scope."
//    PickupSound=Sound'PickupSounds.AssaultRiflePickup'
    PickupForce="PickupDEFG42_"  // jdf
    PickupName="German FG42 automatic rifle with scope"

	MaxDesireability=+0.4

//    StaticMesh=StaticMesh's_npc_weapon_de.de_fg42_sniper'
//    DrawType=DT_StaticMesh
    DrawScale=1.0
    bAcceptsProjectors=false

	DropCueName="GEAR.DROPMACHINEGUN"

	AmmoAmount(0)=200
	ClipAmount(0)=20
}
