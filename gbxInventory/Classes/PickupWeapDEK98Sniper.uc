//=============================================================================
// PickupWeapDEK98Sniper
//=============================================================================
class PickupWeapDEK98Sniper extends gbxWeaponPickup
	placeable;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_de.de_k98_sniper", class'StaticMesh')));
	SetDrawType( DT_StaticMesh );
}

defaultproperties
{
    InventoryType=class'WeapDEK98Sniper'

	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
    MessageClass=class'PickupMessagePlus'
    PickupMessage="You got the German K98 Sniper Rifle."
//    PickupSound=Sound'PickupSounds.AssaultRiflePickup'
    PickupForce="PickupDEK98Sniper"  // jdf
    PickupName="German K98 Sniper Rifle"

	MaxDesireability=+0.4

//    StaticMesh=StaticMesh's_npc_weapon_de.de_k98_sniper'
//    DrawType=DT_StaticMesh
    DrawScale=1.0
    bAcceptsProjectors=false

	AmmoAmount(0)=65
	ClipAmount(0)=5
}
