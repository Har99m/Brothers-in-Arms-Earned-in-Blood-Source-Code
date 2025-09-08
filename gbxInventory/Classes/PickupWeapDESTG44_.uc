//=============================================================================
// PickupWeapDESTG44_
//=============================================================================
class PickupWeapDESTG44_ extends gbxWeaponPickup
	placeable;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_de.de_stg44", class'StaticMesh')));
	SetDrawType( DT_StaticMesh );
}

defaultproperties
{
    InventoryType=class'WeapDESTG44_'

	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
    MessageClass=class'PickupMessagePlus'
    PickupMessage="You got the German STG44 Machine Gun."
//    PickupSound=Sound'PickupSounds.AssaultRiflePickup'
    PickupForce="PickupDESTG44_"  // jdf
    PickupName="STG 44"

	MaxDesireability=+0.4

//    StaticMesh=StaticMesh's_npc_weapon_de.de_stg44'
//    DrawType=DT_StaticMesh
    DrawScale=1.0
    bAcceptsProjectors=false

	DropCueName="GEAR.DROPMACHINEGUN"

	AmmoAmount(0)=210
	ClipAmount(0)=30
}
