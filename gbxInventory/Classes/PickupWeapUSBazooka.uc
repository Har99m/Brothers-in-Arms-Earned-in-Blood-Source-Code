//=============================================================================
// PickupWeapUSBazooka
//=============================================================================
class PickupWeapUSBazooka extends gbxWeaponPickup
	placeable;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_us.us_bazooka", class'StaticMesh')));
	SetDrawType( DT_StaticMesh );
}

defaultproperties
{
    InventoryType=class'WeapUSBazooka'

	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
    MessageClass=class'PickupMessagePlus'
    PickupMessage="You got the US Bazooka."
//    PickupSound=Sound'PickupSounds.AssaultRiflePickup'
    PickupForce="PickupUSBazooka"  // jdf
    PickupName="US Bazooka"

	MaxDesireability=+0.4

//    StaticMesh=StaticMesh's_npc_weapon_us.us_bazooka'
//    DrawType=DT_StaticMesh
    DrawScale=1.0
    bAcceptsProjectors=false

	AmmoAmount(0)=5
	ClipAmount(0)=1
}
