//=============================================================================
// PickupWeapUSColt1911_
//=============================================================================
class PickupWeapUSColt1911_ extends gbxWeaponPickup
	placeable;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_us.us_colt", class'StaticMesh')));
	SetDrawType( DT_StaticMesh );
}

defaultproperties
{
    InventoryType=class'WeapUSColt1911_'

	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
    MessageClass=class'PickupMessagePlus'
    PickupMessage="You got the US .45 Pistol."
//    PickupSound=Sound'PickupSounds.AssaultRiflePickup'
    PickupForce="PickupUSColt1911_"  // jdf
    PickupName="US .45 Pistol"

	MaxDesireability=+0.4

//    StaticMesh=StaticMesh's_npc_weapon_us.us_colt'
//    DrawType=DT_StaticMesh
    DrawScale=1.0
    bAcceptsProjectors=false

	DropCueName="GEAR.DROPPISTOL"

	AmmoAmount(0)=84
	ClipAmount(0)=7
}
