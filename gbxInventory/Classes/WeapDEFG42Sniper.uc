//=============================================================================
// WeapDEFG42Sniper
//=============================================================================
class WeapDEFG42Sniper extends WargameWeapon
    config(user);

simulated function LoadWeaponMesh()
{
	Mesh = Mesh( DynamicLoadObject( "k_view_weapons.view_fg42_sniper", class'Mesh' ) );
	m_NormalViewMesh = Mesh( DynamicLoadObject( "k_view_weapons.view_fg42_sniper", class'Mesh' ) );
	m_ZoomViewMesh = Mesh( DynamicLoadObject( "k_view_weapons.view_fg42_sniper_crosshair", class'Mesh' ) );
	LinkMesh( Mesh );
	Super.LoadWeaponMesh();
}

function byte BestMode()
{
	return 0;
}

defaultproperties
{
    ItemName="German FG42 automatic rifle with scope"

    FireModeClass(0)=FireDEFG42Sniper
    FireModeClass(1)=FireSecondaryItem
    FireModeClass(2)=FireMelee
    InventoryGroup=2
//	Mesh=Mesh'k_view_weapons.view_fg42_sniper'
//	m_NormalViewMesh=Mesh'k_view_weapons.view_fg42_sniper'
//	m_ZoomViewMesh=Mesh'k_view_weapons.view_fg42_sniper_crosshair'
	m_nCharacterBodyIdx=5
    BobDamping=0.5
    PickupClass=class'PickupWeapDEFG42Sniper'
    EffectOffset=(X=150.0,Y=10.0,Z=-10.0)
	DisplayFOV=+50.0
    AttachmentClass=class'AttachmentDEFG42Sniper'

    DrawScale=1.0
	PlayerViewOffset=(X=20.000,Y=0.000000,Z=-0.50000)
    SelectSound=None

	AIRating=+0.4
    CurrentRating=0.4

	// This icon no longer exists.
	//Icon=material'WG_HUD.HUD.wpn_garand'

//	m_aClipIcon=material'WG_HUD.HUD.clip_garand'
//	m_flBulletHeight=18
//	m_flClipHeight=128
//	m_flClipWidth=128
//	m_fClipFront=true
//	m_aFrontBulletIcon=material't_interface_mb.HUD.ammo_30cal'
//	m_aBackBulletIcon=material'WG_HUD.HUD.ammo_bullet_bck'
	m_nBulletIconTextureX=232
	m_nBulletIconTextureY=229
	m_nClipIconTextureX=232
	m_nClipIconTextureY=203

	m_eWeaponType=WeaponPrimary
	MyMeleeDamageType=class'DamageUSGunButtMelee'

	DefaultAmmoCount(0)=200

	ZoomInAnim=aim_up
	ZoomOutAnim=aim_down
	SelectAnim=deploy
	PutDownAnim=holster
	PutDownAnimQuick=holster_short
	IdleAnim(0)=idle_01
	IdleAnim(1)=idle_02
	IdleAnim(2)=idle_03

	WeaponBoneName=rifle_hold

	ZoomFovMod=45.0000

	AmmoClipSize=20

	m_flEncumberance=1.0
	m_fCanSprint=true
        m_bIsAutomatic=true

	Desirability=2.0

	BreatheProfileClass=class'gbxMediumBreatheProfile'

	DEPawnPackGoreClass(0)=class'gbxInventory.ConscriptMP40GoreSetup'
	DEPawnPackGoreClass(1)=class'gbxInventory.InfantryMP40GoreSetup'
	DEPawnPackGoreClass(2)=class'gbxInventory.ParaSturmGoreSetup'
	DEPawnPackGoreClass(3)=class'gbxInventory.PanzerSturmGoreSetup'

	Icon=material't_interface_mb.HUD.training_art'
	nIconX=0
	nIconY=0
	nIconW=29
	nIconH=107

	WeaponName = WN_DEFG42SNIPER
	AmmoName = AM_Nothing

	SelectAnimReadyDelay = 0.5
	PutDownAnimReadyDelay = 1.25
}
