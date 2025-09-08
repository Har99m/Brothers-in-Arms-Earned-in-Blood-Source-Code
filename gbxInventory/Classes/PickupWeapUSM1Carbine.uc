//=============================================================================
// PickupWeapUSM1Carbine
//=============================================================================
class PickupWeapUSM1Carbine extends gbxWeaponPickup
	placeable;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_us.us_m1_carbine", class'StaticMesh')));
	SetDrawType( DT_StaticMesh );
}

defaultproperties
{
    InventoryType=class'WeapUSM1Carbine'

	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
    MessageClass=class'PickupMessagePlus'
    PickupMessage="You got the US M1 Carbine Rifle."
//    PickupSound=Sound'PickupSounds.AssaultRiflePickup'
    PickupForce="PickupUSM1Carbine"  // jdf
    PickupName="US M1 Carbine Rifle"

	MaxDesireability=+0.4

//    StaticMesh=StaticMesh's_npc_weapon_us.us_m1_carbine'
//    DrawType=DT_StaticMesh
    DrawScale=1.0
    bAcceptsProjectors=false

	AmmoAmount(0)=75
	ClipAmount(0)=15
}
