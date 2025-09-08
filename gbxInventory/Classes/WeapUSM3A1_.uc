//=============================================================================
// WeapUSM1_
//=============================================================================
class WeapUSM3A1_ extends WargameWeapon
    config(user);

simulated function LoadWeaponMesh()
{
	Mesh = Mesh( DynamicLoadObject( "k_view_weapons.view_m3a1", class'Mesh' ) );
	m_NormalViewMesh = Mesh( DynamicLoadObject( "k_view_weapons.view_m3a1", class'Mesh' ) );
	m_ZoomViewMesh = Mesh( DynamicLoadObject( "k_view_weapons.view_m3a1_crosshair", class'Mesh' ) );
	LinkMesh( Mesh );
	Super.LoadWeaponMesh();
}

function byte BestMode()
{
	return 0;
}

defaultproperties
{
    ItemName="US M3A1 Sub-Machine Gun"

    FireModeClass(0)=FireUSM3A1_
    FireModeClass(1)=FireSecondaryItem
    FireModeClass(2)=FireMelee
    InventoryGroup=2
//	Mesh=Mesh'k_view_weapons.view_m3a1'
//	m_NormalViewMesh=Mesh'k_view_weapons.view_m3a1'
//	m_ZoomViewMesh=Mesh'k_view_weapons.view_m3a1_crosshair'
	m_nCharacterBodyIdx=4
    BobDamping=0.5
    PickupClass=class'PickupWeapUSM3A1_'
    EffectOffset=(X=120.0,Y=20.0,Z=-18.0)
	DisplayFOV=+50.0
    AttachmentClass=class'AttachmentUSM3A1_'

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
//	m_aFrontBulletIcon=material't_interface_mb.HUD.ammo_45cal'
//	m_aBackBulletIcon=material'WG_HUD.HUD.ammo_bullet_bck'
	m_nBulletIconTextureX=232
	m_nBulletIconTextureY=229
	m_nClipIconTextureX=206
	m_nClipIconTextureY=229

	m_eWeaponType=WeaponPrimary
	MyMeleeDamageType=class'DamageUSGunButtMelee'

	DefaultAmmoCount(0)=210

	ZoomInAnim=aim_up
	ZoomOutAnim=aim_down
	SelectAnim=deploy
	PutDownAnim=holster
	PutDownAnimQuick=holster_short
	IdleAnim(0)=idle_01
	IdleAnim(1)=idle_02
	IdleAnim(2)=idle_03

	WeaponBoneName=rifle_hold

	ZoomFovMod=17.0000

	m_flPauseTimeExposed=0.7

	AmmoClipSize=30

	m_flEncumberance=1.0
	m_fCanSprint=true
	m_bIsAutomatic=true

	Desirability=1.5

	BreatheProfileClass=class'gbxMediumBreatheProfile'
	
	Icon=material't_interface_mb.HUD.training_art'
	nIconX=29
	nIconY=47
	nIconW=36
	nIconH=81

	WeaponName = WN_USM3A1
	AmmoName = AM_US45Cal

	SelectAnimReadyDelay = 0.5
	PutDownAnimReadyDelay = 1.25
	PutDownAnimQuickReadyDelay = 1.20
}
