//=============================================================================
// US Sherman Tank turret-mounted machine gun.
//=============================================================================
class WeapUSSherman50cal extends WeapUSUsableMachineGun
	config(User);


simulated function LoadWeaponMesh()
{
	Mesh = Mesh( DynamicLoadObject( "k_view_weapons.view_50cal_crosshair", class'Mesh' ) );
	LinkMesh( Mesh );
	Super.LoadWeaponMesh();
}

//---------------------------------------------------------
//	Tick
//---------------------------------------------------------
function Tick( float DeltaTime )
{
	local gbxMuzzleFlash MuzFlash;

	Super.Tick( DeltaTime );

	if (MyGunner == None)
	{
		if ((FireMode[0] != None) && FireMode[0].bIsFiring)
			StopFiringWeapon();

		return;
	}

	// Hide the muzzle flash if in first-person mode because we only want 
	// to render it during PostRender().
	MuzFlash = gbxMuzzleFlash( FireUSSherman50cal( FireMode[0] ).GetMuzzleFlash() );

	if ( m_fZoomed )
		MuzFlash.bHidden = true;
	else
		MuzFlash.bHidden = false;

	if ( FireMode[0] != None )
	{
		if ( FireMode[0].bIsFiring && !bWeaponFiring )
		{
			StartFiringWeapon();
		}
		else if ( !FireMode[0].bIsFiring && bWeaponFiring )
		{
			StopFiringWeapon();
		}
	}
}

function vector GetPlayerMountPoint(gbxPawn gbxP)
{
	local vector MountPoint;
	local vector RotX, RotY, RotZ;

	GetAxes(MyTankPawn.Rotation, RotX, RotY, RotZ);

	if (bIsRearTrigger)
	{
		gbxP.SetTurretAnims( 'Sherman_player_mount_gun', 'Sherman_player_dismount_gun' );
		MountPoint = MyTankPawn.Location + (MountAnimStartOffset.X * RotX + MountAnimStartOffset.Y * RotY + MountAnimStartOffset.Z * RotZ);
	}
	else
	{
		gbxP.SetTurretAnims( 'Sherman_player_remount_gun', 'Sherman_player_dismount_gun' );
		MountPoint = MyTankPawn.Location + (GunnerOffsetStanding.X * RotX + GunnerOffsetStanding.Y * RotY + GunnerOffsetStanding.Z * RotZ);
	}

	return MountPoint;
}

//---------------------------------------------------------
//	GetAimRot
//---------------------------------------------------------
function Rotator GetAimRot()
{
	return FireUSSherman50cal(FireMode[0]).AimRot;
}

//---------------------------------------------------------
//	StartFiringWeapon
//---------------------------------------------------------
function StartFiringWeapon()
{
	if (bAimingAtFriendly && Instigator.IsA('gbxPawn'))
	{
		bFiringAtFriendly = true;
	}
	
	if ( bWeaponFiring )
		return;

	if (bIsMounting || bIsDismounting)
		return;

	// RSC: dont fire if we are issuing a command
	if( !Instigator.Controller.AllowFire() )
		return;

	if ( m_fZoomed )
	{
		FireLoopSoundHandle = PlaySound( StereoFireLoopSound, SLOT_None, TransientSoundVolume,,,,false);
	}
	else
	{
		FireLoopSoundHandle = PlaySound( FireLoopSound, SLOT_WeaponFire1, TransientSoundVolume,,,,true);
	}

	if ( FireMode[0].IsA( 'FireUSSherman50cal' ) )
		FireUSSherman50cal( FireMode[0] ).StartFiringWeapon();

	if ( m_fZoomed )
		LoopAnim( 'Fire', 1.0, 0.0 );

	Super.StartFiringWeapon();

	bWeaponFiring = true;
}

//---------------------------------------------------------
//	StopFiringWeapon
//---------------------------------------------------------
function StopFiringWeapon()
{
	if ( FireMode[0].IsA( 'FireUSSherman50cal' ) )
		FireUSSherman50cal( FireMode[0] ).StopFiringWeapon();

	if ( !bWeaponFiring )
		return;

	if (FireLoopSoundHandle != 0)
	{
		StopSound( FireLoopSoundHandle );
		FireLoopSoundHandle = 0;
	}

	if ( m_fZoomed )
	{
		PlaySound( StereoFireOneBulletSound, SLOT_NONE, TransientSoundVolume,,,,false);
	}
	else
	{
		PlaySound( FireOneBulletSound, SLOT_WeaponFire1, TransientSoundVolume,,,,true);
	}

	if ( m_fZoomed )
		PlayAnim( 'Idle', 1.0 );

	Super.StopFiringWeapon();

	bWeaponFiring = false;
}

//---------------------------------------------------------
//	FlashMuzzleFlash
//---------------------------------------------------------
// For 3rd person only.  See PostRender() in this class for 1st person muzzle flashes.
simulated function FlashMuzzleFlash()
{
	local gbxMuzzleFlash MuzFlash;

	if ( MyGunner == None )
		return;

	if (bIsMounting || bIsDismounting)
		return;

	if ( FireMode[0].IsA( 'FireUSSherman50cal' ) )
	{
		MuzFlash = gbxMuzzleFlash( FireUSSherman50cal( FireMode[0] ).GetMuzzleFlash() );

		if ( m_fZoomed )
		{
			MuzFlash.bHidden = true;		// PostRender() will unhide it and render it.
			MuzFlash.Flash();
		}
		else
		{
			MuzFlash.SetLocation( GetMuzzleLocationWorld() );
			MuzFlash.SetRotation( Rotation );
			MuzFlash.Flash();
		}
	}
}

//---------------------------------------------------------
//	GetAttachment
//---------------------------------------------------------
function AttachmentUSSherman50cal GetAttachment()
{
	return AttachmentUSSherman50cal( ThirdPersonActor );
}

//---------------------------------------------------------
//	PostRender
//---------------------------------------------------------
function PostRender( Canvas TheCanvas )
{
	local gbxMuzzleFlash MuzFlash;

	if ( m_fZoomed )
	{		
		MuzFlash = gbxMuzzleFlash( FireUSSherman50cal( FireMode[0] ).GetMuzzleFlash() );
		if ( MuzFlash != None )
		{
			MuzFlash.bHidden = false;
			MuzFlash.SetLocation( GetMuzzleLocationWorld() );			
			MuzFlash.SetRotation( Rotation );			
			TheCanvas.DrawActor( MuzFlash, 50 );			
		}
		TheCanvas.DrawActor(self, DisplayFOV);		

		CalcOffsetWeaponCollision();
	}	
}

function bool AlwaysAutoReload()
{
	return true;
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	DrawType=DT_Mesh
	ItemName="US Sherman 50cal"

	GunBoneName="50cal"

	MyMountAction=Mount_MountTankSherman50cal
	MyDismountAction=Mount_DismountTankSherman50cal

	FireModeClass(0)=FireUSSherman50cal
	FireModeClass(1)=FireUSSherman50cal
	AttachmentClass=class'AttachmentUSSherman50cal'

	DefaultAmmoCount(0)=400

	// Nine-point blending animations.
	PawnForwardDownAnim="Sherman_forward_down"
	PawnForwardLevelAnim="Sherman_forward_level"
	PawnForwardUpAnim="Sherman_forward_up"
	PawnLeftDownAnim="Sherman_left_down"
	PawnLeftLevelAnim="Sherman_left_level"
	PawnLeftUpAnim="Sherman_left_up"
	PawnRightDownAnim="Sherman_right_down"
	PawnRightLevelAnim="Sherman_right_level"
	PawnRightUpAnim="Sherman_right_up"

	FireLoopSoundName="W_30CAL.Loop"
	FireOneBulletSoundName="W_30CAL.End"
	StereoFireLoopSoundName="W_30CAL.LOOP_ST"
	StereoFireOneBulletSoundName="W_30CAL.END_ST"

	MaxRotSpeed=600.0

	GunnerOffset=(X=-190,Y=33,Z=94)
	GunnerOffsetStanding=(X=-187,Y=34,Z=140)

	MountAnimStartOffset=(X=-277.0,Y=162.0,Z=-40.0)

	CameraRearZoomTime=3.0
	CameraTurretZoomTime=1.0
	CameraTurretZoomHeadTime=1.1
	CameraRearStartOffset=(X=-200.0,Y=0.0,Z=300.0)
	CameraTurretStartOffset=(X=-40.0,Y=0.0,Z=0.0)
	CameraEndOffset=(X=-500,Y=0.0,Z=200.0)

	CameraOffsetZoomed=(X=-38.5,Y=0.1,Z=0.92)

	HorizCosTheta=0.7547096  // 41 degrees (instead of 40 degrees)
	VertCosTheta=0.1305262  // 7.5 degrees (instead of 8.0 degrees)

	HorizFieldUU=7281
	VertFieldUU=1457
	ThirdPersonHorizFieldUU=12000
	ThirdPersonVertFieldUpUU=3000
	ThirdPersonVertFieldDownUU=5461
	CameraPitchUU=2000

	ClientState=WS_Hidden

	AmmoClipSize=400

	MuzzleOffset=(X=50,Y=0,Z=3)
	MuzzleOffset3rdPerson=(X=15,Y=5,Z=0)
}
