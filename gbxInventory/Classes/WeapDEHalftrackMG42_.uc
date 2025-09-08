//=============================================================================
// German MG42 machine gun mounted on the Halftrack vehicle
//=============================================================================

class WeapDEHalftrackMG42_ extends TurretWeapon;

//---------------------------------------------------------
//	Configurable Properties
//---------------------------------------------------------
var ()	Name	MountEvent;
var ()	Name	DismountEvent;

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
var Vector			GunnerOffset;				// Used to position the gunner mesh.
var bool			bIsMounting;
var bool			bIsDismounting;
var bool			bWeaponFiring;
var float			MountStartStamp;
var float			MaxRotSpeed;
var float			LastTimeSecs;
var float			HorizCosTheta, VertCosTheta;
var gbxPawn			Gunner;						// The pawns manning this weapon.

var Range	PauseTime_Low;
var Range	PauseTime_High;

var Rotator	MyLastRot;

var const int HorizFieldUU;
var const int VertFieldUU;

// The names of the animations to use nine-point blending with
// when using this weapon.
var Name	PawnForwardDownAnim, PawnForwardLevelAnim, PawnForwardUpAnim,
			PawnLeftDownAnim, PawnLeftLevelAnim, PawnLeftUpAnim,
			PawnRightDownAnim, PawnRightLevelAnim, PawnRightUpAnim;

enum VerticalFacing		{VF_Up, VF_Center, VF_Down};
enum HorizontalFacing	{HF_Left, HF_Center, HF_Right};


simulated function LoadWeaponMesh()
{
	Mesh = Mesh( DynamicLoadObject( "k_view_weapons.mg42_crosshair", class'Mesh' ) );
	LinkMesh( Mesh );
	log(self$".LoadWeaponMesh() - "$Mesh);
	Super.LoadWeaponMesh();
}

//---------------------------------------------------------
//	PostNetBeginPlay
//---------------------------------------------------------
simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();

	GiveAmmo(0);

	if ( ThirdPersonActor == None )
	{
		ThirdPersonActor = Spawn(AttachmentClass,Owner);
		InventoryAttachment(ThirdPersonActor).InitFor(self);
	}

	if ( FireLoopSoundName != "" )
		FireLoopSound = Sound( DynamicLoadObject( FireLoopSoundName, class'Sound' ) );
	if ( FireOneBulletSoundName != "" )
		FireOneBulletSound = Sound( DynamicLoadObject( FireOneBulletSoundName, class'Sound' ) );
	if ( StereoFireLoopSoundName != "" )
		StereoFireLoopSound = Sound( DynamicLoadObject( StereoFireLoopSoundName, class'Sound' ) );
	if ( StereoFireOneBulletSoundName != "" )
		StereoFireOneBulletSound = Sound( DynamicLoadObject( StereoFireOneBulletSoundName, class'Sound' ) );

	PlayAnim( 'Idle', 1.0 );
}

//---------------------------------------------------------
//	IsMachineGun
//---------------------------------------------------------
function bool IsMachineGun()
{
	return true;
}

//---------------------------------------------------------
//	GetBestBurstLength
//---------------------------------------------------------
function GetBestBurstLength( ESuppressionLevel SuppressionLevel, out float MinLen, out float MaxLen )
{
	FireMode[0].GetBestBurstLength( SuppressionLevel, MinLen, MaxLen );
}

//---------------------------------------------------------
//	GetBestPauseTime
//---------------------------------------------------------
function GetBestPauseTime( ESuppressionLevel SuppressionLevel, out float MinLen, out float MaxLen )
{
	if ( SuppressionLevel == SL_UNSUPPRESSED )
	{
		MinLen = PauseTime_Low.Min;
		MaxLen = PauseTime_Low.Max;
	}
	else
	{
		MinLen = PauseTime_High.Min;
		MaxLen = PauseTime_High.Max;
	}
}

//---------------------------------------------------------
//	Tick
//---------------------------------------------------------
function Tick( float DeltaTime )
{
	//log( self$ " WeapDEMG42_::Tick()", 'MP' );

	if ( FireMode[0] != None )
	{
		// Ensure that a gunner-less MG is not firing ad infinitum.
		if ( bWeaponFiring && ( Gunner == None || Gunner.IsDead() ) )
		{
			StopFiringWeapon();
		}
		else if ( FireMode[0].bIsFiring && !bWeaponFiring && !bIsDismounting )
		{
			StartFiringWeapon();
		}
		else if ( !FireMode[0].bIsFiring && bWeaponFiring )
		{
			StopFiringWeapon();
		}
	}

	Super.Tick( DeltaTime );
}

//---------------------------------------------------------
//	CalculateLerpedRotator
//---------------------------------------------------------
function Rotator CalculateLerpedRotator( Rotator Rot1, Rotator Rot2, float LerpSpeed, out int YawDiff )
{
	local bool bDidSubtract;
	local bool bIsNegative;
	local Rotator TempRot;

	YawDiff = Rot1.Yaw - Rot2.Yaw;
	bIsNegative = (YawDiff < 0);

	YawDiff = abs(YawDiff);

	if ( YawDiff > 32768)
	{
		YawDiff = 65536 - YawDiff;
		bDidSubtract = true;
	}

	if ( LastTimeSecs == 0 )
		LastTimeSecs = Level.TimeSeconds;

	if ( ( bDidSubtract && bIsNegative ) || ( !bDidSubtract && !bIsNegative ) )
	{
		// Rot1 is to the RIGHT of Rot2; YawDiff is the angle (in Unreal Units).
		TempRot.Yaw = (Rot1.Yaw - LerpSpeed*(Level.TimeSeconds - LastTimeSecs )*YawDiff) & 65535;
	}
	else
	{
		// Rot1 is to the LEFT of Rot2; YawDiff is the angle (in Unreal Units).
		TempRot.Yaw = (Rot1.Yaw + LerpSpeed*(Level.TimeSeconds - LastTimeSecs )*YawDiff) & 65535;
	}

	TempRot.Pitch = Rot2.Pitch;
	TempRot.Roll = Rot2.Roll;

	LastTimeSecs = Level.TimeSeconds;
	return TempRot;
}

//---------------------------------------------------------
//	FaceRotation
//---------------------------------------------------------
// Make the turret weapon rotate to face a particular direction.
function FaceRotation( Rotator Rot ) {

	// OK, now the aim is to end up with two alpha values for
	// animation channels 1 and 2.  These channels, along with
	// base channel 0, will be blended to produce a smooth transitioning
	// of the gunner's pose as the user moves the mouse.
	//
	// Channel 0 plays the 'level-forward' gunning animation at all times.
	// Channel 1 plays an 'edge animation' (i.e. 'level-left', 'level-right',
	// 'up-forward', or 'down-forward').  Channel 2 plays a 'diagonal animation'
	// (i.e. 'up-left', 'up-right', 'down-left', or 'down-right').
	//
	// The blending occurs progressively; that is, the edge animation is
	// blended over the base animation first, and then the diagonal animation
	// is blended over that result in turn.
	//
	local Vector Aim, AimXY, AimXZ, D, V;
	local Float DotH, DotV, DotCamera, Alpha1, Alpha2, m;
	local HorizontalFacing HorizFace;
	local VerticalFacing VertFace;
	local NinePointDir DirDiag, DirEdge;
	local Rotator LerpedRot;
	local int YawDiff;
	local vector LocalX, LocalY, LocalZ;		// The local axes of the mount.

	// Sanity check.
	if (Gunner == None)
	{
		log("Error: MG42 Gunner is null!");
		return;
	}

	if ( bIsDismounting )
	{
		return;
	}

	Gunner.SetRotation( Owner.Rotation );

	GetAxes(Owner.Rotation, LocalX, LocalY, LocalZ);

	// Smoothly interpolate the rotation.
	//
	// If the camera is facing to the rear of the weapon, interpolate nice and slowly when the camera crosses the Prime Meridian.
	//
	// Lerp iff: the gunner is AI-controlled, the difference in movement since the last tick is large, or the camera is facing to the rear.
	if ( !Gunner.IsHumanControlled() )
	{
		DotCamera = Vector(Rot) dot Vector(Owner.Rotation);
		if ( DotCamera < 0 )
			MaxRotSpeed = 1;
		else
			MaxRotSpeed = Default.MaxRotSpeed;

		LerpedRot = CalculateLerpedRotator( MyLastRot, Rot, MaxRotSpeed, YawDiff );
		Rot = LerpedRot;
	}

	RestrictYawAndPitch( Rot );

	// Adjust the gun's actual rotation.
	SetRotation(Rot);
	MyLastRot = Rot;

	// Next, we'll calculate DotH and DotV again, only using the gun's actual
	// current orientation (due to the motion-delay placed on the gun, the
	// actual orientation may differ from the requested orientation.
	Aim = Vector(Rotation);
	AimXZ = Aim - ((Aim dot LocalY) * LocalY);
	AimXY = Aim - ((Aim dot LocalZ) * LocalZ);
	AimXZ = Normal(AimXZ);
	AimXY = Normal(AimXY);

	DotH = AimXY dot LocalY;
	DotV = AimXZ dot LocalZ;

	// The extants of movement are -45deg to 45deg in the horizontal direction,
	// and -15deg to 15deg in the vertical direction,
	// so the min/max dot products will be +/-0.7071 and +/-0.2588.
	// Remap the dot-prods into the space -1.0 to 1.0.
	DotH /= HorizCosTheta;
	DotV /= VertCosTheta;

	DotH = FClamp( DotH, -1.0, 1.0 );
	DotV = FClamp( DotV, -1.0, 1.0 );

	// Determine what quadrant the aim vector is in.
	if (DotV < 0)
		VertFace = VF_Down;
	else
		VertFace = VF_Up;

	//if (DotH < 0)
	if (DotH > 0)
		HorizFace = HF_Right;
	 else
		HorizFace = HF_Left;


	// Absolute-value the dot prods so that we can simplify calculations below.
	DotH = abs(DotH);
	DotV = abs(DotV);

	//_DotH = DotH;
	//_DotV = DotV;

	// From the quadrant information, determine which two
	// diagonal and edge animations to use.
	if (VertFace == VF_Down) {
		if (HorizFace == HF_Left) {
			DirDiag = NPD_LowLeft;
			if (DotH >= DotV)
				DirEdge = NPD_MidLeft;
			else
				DirEdge = NPD_LowCenter;
		} else {
			DirDiag = NPD_LowRight;
			if (DotH >= DotV)
				DirEdge = NPD_MidRight;
			else
				DirEdge = NPD_LowCenter;
		}
	} else {	// VF_Up
		if (HorizFace == HF_Left) {
			DirDiag = NPD_UpLeft;
			if (DotH >= DotV)
				DirEdge = NPD_MidLeft;
			else
				DirEdge = NPD_UpCenter;
		} else {
			DirDiag = NPD_UpRight;
			if (DotH >= DotV)
				DirEdge = NPD_MidRight;
			else
				DirEdge = NPD_UpCenter;
		}
	}

	// Step 4: Figure the alpha blending values to use for the
	// two channels.  Point D is the point in 2D space that we found
	// above.  Point V is a point of intersection between the line thru
	// D and the nearest corner with the x- or the y-axis.
	//
	// Alpha1 is found by finding the distance from the origin to V.
	// Alpha2 is the distance between V and D.
	//
	// By absolute-valuing the dot prods above, we reduce the problem
	// to quadrant 1 (at this point, we have the two animations we need.
	// Except for knowing whether our edge-animation is horizontal or vertical,
	// quadrant information is no longer relevant.
	//
	D.X = DotH;	// 0.0 to 1.0, no negative values.
	D.Y = DotV;	// 0.0 to 1.0, no negative values.
	D.Z = 0;

	if (D.X == 1.0)	{	// Avoid divide-by-zero errors in the slope formula.
		Alpha1 = 1.0;
		Alpha2 = D.Y;
	} else {
		// m is the slope of the line through D and the corner (1,1).
		m = (1.0 - D.Y) / (1.0 - D.X);

		if (DirEdge == NPD_MidRight || DirEdge == NPD_MidLeft) {

			// The edge-animation is horizontal, so find x when
			// the line intercepts the x-axis (when y=0).
			Alpha1 = D.X - (D.Y / m);	// -b/m in intercept-slope formula.
			V.x = Alpha1;
			V.y = 0;
			V.z = 0;

		} else {	// Vertical edge (NPD_UpCenter or NPD_LowCenter).
			// The edge-animation is vertical, so find y when
			// the line intercepts the y-axis (when x=0).
			Alpha1 = D.Y - (m * D.X);	// 'b' in intercept-slope formula.
			V.x = 0;
			V.y = Alpha1;
			V.z = 0;
		}

		// Alpha2 is the proportion of the length of vector D - V
		// to that of vector (1,1) - V.  The equation used below
		// is the optimized form of the one in comments.
		Alpha2 = VSize(D - V) / (1.41421 - 0.41421 * Alpha1);	// 0.41421 == sqrt(2)
		//Alpha2 = VSize(D - V) / VSize(Vect(1,1,0) - V);		// Keep this for reference.
	}

	// Play the gunning animations, supplying the edge-animation,
	// the diagonal-animation, and their blending factors.
	Gunner.DoNinePointBlending( DirEdge, Alpha1, DirDiag, Alpha2 );
	if (gbxPawn(Owner) != None)
		gbxPawn(Owner).DoNinePointBlending( DirEdge, Alpha1, DirDiag, Alpha2 );
}

//---------------------------------------------------------
//	CompleteMount
//---------------------------------------------------------
function CompleteMount( gbxPawn gbxP )
{
	local int Mode;
	local vector X, Y, Z;
	local vector PawnLoc;
	local int index;

	// Do some initial cleanup.
	CleanUpProperties();

	SetInstaKill( false );	// Just in case it was left with insta-kill on.

	Gunner = gbxP;

	Instigator = Gunner;
	if ( Ammo[0] != None )
		Ammo[0].Instigator = Gunner;
	if ( FireMode[0] != None )
		FireMode[0].Instigator = Instigator;
	if ( ThirdPersonActor != None )
		ThirdPersonActor.Instigator = Instigator;

	Gunner.SetNinePointAnimations(
		PawnForwardDownAnim, PawnForwardLevelAnim, PawnForwardUpAnim,
		PawnLeftDownAnim, PawnLeftLevelAnim, PawnLeftUpAnim,
		PawnRightDownAnim, PawnRightLevelAnim, PawnRightUpAnim);

	Gunner.Velocity = vect(0,0,0);
	Gunner.bRotateToDesired = false;
	Gunner.DesiredRotation = Owner.Rotation;

	GetAxes(Rotation, X, Y, Z);

	PawnLoc = Location + GunnerOffset.X*X + GunnerOffset.Y*Y + GunnerOffset.Z*Z;

	Gunner.SetLocation( PawnLoc );
	Gunner.SetRotation( Owner.Rotation );

	Gunner.bHardAttach = true;
	Gunner.SetBase(Owner);

	//Gunner.ResetLookAtImmediate(true, true, true);
	//Gunner.StopLookAt( true, true, true );

	SetRotation( Owner.Rotation );
	MyLastRot = Owner.Rotation;

	bIsMounting = false;

	for( Mode = 0; Mode < NUM_FIRE_MODES; Mode++ )
	{
		if (FireMode[Mode] != None)
//			FireMode[Mode].InitEffects();
			FireMode[Mode].GetMuzzleFlash();
	}

	if (Gunner.Weapon != None)  // hide the current weapon (if there is one)...
	{
		Gunner.Weapon.ClientState = WS_Hidden;
		if (Gunner.Weapon.ThirdPersonActor != None)
			Gunner.Weapon.ThirdPersonActor.bHidden = true;  // hide the weapon quickly
	}

	Gunner.PendingWeapon = None;
	Gunner.Weapon = None;  // hack so SetWeapon() will call ChangedWeapon() - jlb

	Gunner.SetWeapon( self );

	// gbxWeapon AnimEnd transitions ClientState from WS_BringUp to WS_ReadyToFire, since this weapon has no deploy animation, we set WS_ReadyToFire ourselves.
	ClientState = WS_ReadyToFire;

	if ( Gunner.MyUnit != None )
	{
		Gunner.MyUnit.MemberGainedMachineGun( Gunner );
	}

	// Send out a mount event to anyone who may be interested.
	TriggerEvent( MountEvent, self, Gunner );

	Gunner.FlushAnimQueueChannel( 0,, true );

	for (index=1; index <= 16; index++)
		Gunner.FlushAnimQueueChannel( index, false, true );

	Gunner.StopAnimating(true);

	Gunner.PlayWaiting();
}

//---------------------------------------------------------
//	CenterWeapon
//---------------------------------------------------------
function MountFailed( gbxPawn gbxP )
{
	Super.MountFailed( gbxP );
}

//---------------------------------------------------------
//	CenterWeapon
//---------------------------------------------------------
function CenterWeapon()
{
	SetRotation( Owner.Rotation );
}

//---------------------------------------------------------
//	PreparePawnToDismount
//---------------------------------------------------------
function PreparePawnToDismount( gbxPawn gbxP )
{
	// Check that the pawn passed in is the gunner.
	if (gbxP != Gunner)
		return;

	StopFiringWeapon();

	gbxP.StopNinePointBlending();
	gbxP.SetRotation( Owner.Rotation );
	gbxP.Controller.SetRotation( Owner.Rotation );

	if (gbxP.bUseRootMotion)
		gbxP.SetPhysics(PHYS_RootMotion);
	else
		gbxP.SetPhysics(PHYS_Walking);

	bIsDismounting = true;
}

//---------------------------------------------------------
//	CompleteDismount
//---------------------------------------------------------
function CompleteDismount( gbxPawn gbxP )
{
	if ( gbxP == Gunner )
	{
		Instigator = None;
		Ammo[0].Instigator = None;
		FireMode[0].Instigator = None;

		if ( Gunner.MyUnit != None )
		{
			Gunner.MyUnit.MemberLostMachineGun( Gunner );
		}

		SetInstaKill( false );	// Just in case it was left with insta-kill on.
		CleanUpProperties();

		// Send out a dismount event to anyone who may be interested.
		TriggerEvent( DismountEvent, self, gbxP );
	}

	gbxP.Weapon = None;  // hack so SetWeapon() will call ChangedWeapon() - jlb

	if ( gbxP.LastWeapon != None )
		gbxP.SetWeapon( gbxP.LastWeapon );
	else
		gbxP.Controller.SwitchToBestWeapon();

	CenterWeapon();
}

//---------------------------------------------------------
//	CleanUpProperties
//---------------------------------------------------------
function CleanUpProperties()
{
	Gunner = None;
	bIsMounting = false;
	bIsDismounting = false;
}

//---------------------------------------------------------
//	InformCrewToGetUp
//---------------------------------------------------------
function InformCrewToGetUp( gbxPawn Caller)
{
	if ( Gunner != None && Gunner != Caller )
		Gunner.BreakOutOfJob();
}

//---------------------------------------------------------
//	GunnerDied
//---------------------------------------------------------
function GunnerDied( gbxPawn gbxP )
{
	if ( gbxP == Gunner )
	{
		bIsMounting = false;
		bIsDismounting = false;

		SetRelativeRotation(Rot(0,0,0));

		Gunner.bCollideWorld = true;

		if ( Gunner.MyUnit != None )
		{
			Gunner.MyUnit.MemberLostMachineGun( Gunner );
		}

		SetInstaKill( false );	// Just in case it was left with insta-kill on.

		Gunner.bIsManningTurret = false;

		Gunner = None;
	}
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

	if ( bWeaponFiring || bIsDismounting )
		return;

	// RSC: Don't fire if we are issuing a command
	if( !Instigator.Controller.AllowFire() )
		return;

	if( !BAimingAtFriendly ) { // RSC: dont play a sound if aiming at a friendly
		if( Instigator.IsLocallyControlled() )
		{
			if ( StereoFireLoopSound != None && (Instigator.Controller == Level.GetLocalPlayerController()) )
			{
				FireLoopSoundHandle = PlaySound( StereoFireLoopSound, SLOT_None, TransientSoundVolume,,,,false);
			}
			else
			{
				FireLoopSoundHandle = PlaySound( FireLoopSound, SLOT_WeaponFire1, TransientSoundVolume,,,,true);
			}
		}
		else
		{
			FireLoopSoundHandle = PlaySound( FireLoopSound, SLOT_WeaponFire1, TransientSoundVolume,,,,true);
		}
	}

	if ( FireMode[0].IsA( 'FireDEHalftrackMG42_' ) )
		FireDEHalftrackMG42_( FireMode[0] ).StartFiringWeapon();

	Super.StartFiringWeapon();

	bWeaponFiring = true;
}

//---------------------------------------------------------
//	StopFiringWeapon
//---------------------------------------------------------
function StopFiringWeapon()
{
	if ( FireMode[0].IsA( 'FireDEHalftrackMG42_' ) )
		FireDEHalftrackMG42_( FireMode[0] ).StopFiringWeapon();

	if ( !bWeaponFiring )
		return;

	if (FireLoopSoundHandle != 0)
	{
		//StopSound( FireLoopSoundHandle );
		//FireLoopSoundHandle = 0;

		if (Instigator.IsLocallyControlled())
		{
			if ( StereoFireOneBulletSound != None && (Instigator.Controller == Level.GetLocalPlayerController()) )
			{
				PlaySound( StereoFireOneBulletSound, SLOT_NONE, TransientSoundVolume,,,,false);
			}
			else
			{
				PlaySound( FireOneBulletSound, SLOT_NONE, TransientSoundVolume,,,,true);
			}
		}
		else
		{
			PlaySound( FireOneBulletSound, SLOT_NONE, TransientSoundVolume,,,,true);
		}

		//PlaySound( FireOneBulletSound, SLOT_NONE, TransientSoundVolume,,,,false);

		StopSound( FireLoopSoundHandle );
		FireLoopSoundHandle = 0;
	}

	Super.StopFiringWeapon();

	bWeaponFiring = false;
}

function ConsumeAmmo(int Mode, float load) {}

//---------------------------------------------------------
//	FlashMuzzleFlash
//---------------------------------------------------------
// For 3rd person only.  See PostRender() in this class for 1st person muzzle flashes.
simulated function FlashMuzzleFlash()
{
	local gbxMuzzleFlash MuzFlash;

	if ( Gunner == None || bIsDismounting )
		return;

	if ( FireMode[0].IsA( 'FireDEHalftrackMG42_' ) )
	{
		MuzFlash = gbxMuzzleFlash( FireDEHalftrackMG42_( FireMode[0] ).GetMuzzleFlash() );

		MuzFlash.SetLocation( GetMuzzleLocationWorld() );
		MuzFlash.SetRotation( Rotation );
		MuzFlash.Flash();
	}
}

//---------------------------------------------------------
//	Fire
//---------------------------------------------------------
simulated function Fire(float F)
{
	// RSC: Don't fire if we are issuing a command. BB: Or if it is being dismounted
	if( !Instigator.Controller.AllowFire() || bIsDismounting )
		return;

	StartFiringWeapon();
	Super.Fire(F);
}

//---------------------------------------------------------
//	PlayFiringAnim
//---------------------------------------------------------
simulated function PlayFiringAnim()
{
	// Deprecate.
}

//---------------------------------------------------------
//	StopFire
//---------------------------------------------------------
simulated event StopFire(int Mode)
{
	if (FireLoopSoundHandle != 0)
	{
		//StopSound( FireLoopSoundHandle );
		//FireLoopSoundHandle = 0;

		if (Instigator.IsLocallyControlled())
		{
			if ( StereoFireOneBulletSound != None && (Instigator.Controller == Level.GetLocalPlayerController()) )
			{
				PlaySound( StereoFireOneBulletSound, SLOT_NONE, TransientSoundVolume,,,,false);
			}
			else
			{
				PlaySound( FireOneBulletSound, SLOT_NONE, TransientSoundVolume,,,,true);
			}
		}
		else
		{
			PlaySound( FireOneBulletSound, SLOT_NONE, TransientSoundVolume,,,,true);
		}

		//PlaySound( FireOneBulletSound, SLOT_NONE, TransientSoundVolume,,,,false);
		StopSound( FireLoopSoundHandle );
		FireLoopSoundHandle = 0;
	}

	bWeaponFiring = false;
	StopFiringWeapon();
	Super.StopFire( Mode );
}

//---------------------------------------------------------
//	RestrictYawAndPitch
//---------------------------------------------------------
function RestrictYawAndPitch( out Rotator ControllerRot )
{
	local int Diff;
	local bool bIsNegative, bDidSubtract;
	local int OwnerYaw, OwnerPitch;

	ControllerRot.Yaw = ControllerRot.Yaw & 65535;
	ControllerRot.Pitch = ControllerRot.Pitch & 65535;
	OwnerYaw = Owner.Rotation.Yaw & 65535;
	OwnerPitch = Owner.Rotation.Pitch & 65535;

	Diff = ControllerRot.Yaw - OwnerYaw;

	bIsNegative = (Diff < 0);

	Diff = abs(Diff);

	if ( Diff > 32768)
	{
		Diff = 65536 - Diff;
		bDidSubtract = true;
	}
	else
	{
		bDidSubtract = false;
	}

	if ( Diff > HorizFieldUU )
	{
		if ( ( bDidSubtract && bIsNegative ) || ( !bDidSubtract && !bIsNegative ) )
		{
			// ControllerRot is to the RIGHT of Owner.
			ControllerRot.Yaw = (OwnerYaw + HorizFieldUU) & 65535;
		}
		else
		{
			// ControllerRot is to the LEFT of Owner.
			ControllerRot.Yaw = (OwnerYaw - HorizFieldUU) & 65535;
		}
	}

	// Pitch.
	Diff = ControllerRot.Pitch - OwnerPitch;
	bIsNegative = ( Diff < 0 );
	Diff = abs( Diff );

	if ( Diff > 32768 )
	{
		Diff = 65536 - Diff;
		bDidSubtract = true;
	}
	else
	{
		bDidSubtract = false;
	}

	if ( Diff > VertFieldUU )
	{
		if ( ( bDidSubtract && bIsNegative ) || ( !bDidSubtract && !bIsNegative ) )
			ControllerRot.Pitch = OwnerPitch + VertFieldUU;
		else
			ControllerRot.Pitch = OwnerPitch - VertFieldUU;
	}
}

//---------------------------------------------------------
//	RestrictPitchOnly
//---------------------------------------------------------
function RestrictPitchOnly( out Rotator ControllerRot )
{
	local int Diff;
	local bool bIsNegative, bDidSubtract;
	local int OwnerYaw, OwnerPitch;

	ControllerRot.Yaw = ControllerRot.Yaw & 65535;
	ControllerRot.Pitch = ControllerRot.Pitch & 65535;
	OwnerYaw = Owner.Rotation.Yaw & 65535;
	OwnerPitch = Owner.Rotation.Pitch & 65535;

	// Pitch.
	Diff = ControllerRot.Pitch - OwnerPitch;
	bIsNegative = ( Diff < 0 );
	Diff = abs( Diff );

	if ( Diff > 32768 )
	{
		Diff = 65536 - Diff;
		bDidSubtract = true;
	}

	if ( Diff > VertFieldUU )
	{
		if ( ( bDidSubtract && bIsNegative ) || ( !bDidSubtract && !bIsNegative ) )
			ControllerRot.Pitch = OwnerPitch + VertFieldUU;
		else
			ControllerRot.Pitch = OwnerPitch - VertFieldUU;
	}
}

//---------------------------------------------------------
//	ClientStartFire
//---------------------------------------------------------
// Needed to override this because Owner is different for this weapon than most other weapons.
simulated event ClientStartFire(int Mode)
{
	if (!Gunner.Controller.CanFire() || bIsDismounting )
        return;

    if (Role < ROLE_Authority)
    {
        if (StartFire(Mode))
        {
            ServerStartFire(Mode);
        }
    }
    else
    {
        StartFire(Mode);
    }
}

//---------------------------------------------------------
//	GetFireRotation
//---------------------------------------------------------
function Rotator GetFireRotation()
{
	return Rotation;
}

//---------------------------------------------------------
//	GetViewOrigin
//---------------------------------------------------------
function Vector GetViewOrigin()
{
	if ( Gunner != None )
		return Gunner.Location;
}

//---------------------------------------------------------
//	AdjustAimNew
//---------------------------------------------------------
// Used only with player pawns; AI pawns use the AdjustAimNew() in FiringController.
function Rotator AdjustAimSpecial( Ammunition Ammo, Vector ProjStart, Rotator AimRotator, int WeaponAimError )
{
	local float FinalErrorMax;

	FinalErrorMax = WeaponAimError;

	// Yaw.
	if ( Rand(2) == 0 )
		AimRotator.Yaw += FRand() * FinalErrorMax;
	else
		AimRotator.Yaw -= FRand() * FinalErrorMax;

	// Pitch
	if ( Rand(2) == 0 )
		AimRotator.Pitch += FRand() * FinalErrorMax;
	else
		AimRotator.Pitch -= FRand() * FinalErrorMax;

	return AimRotator;
}

//---------------------------------------------------------
//	NeverAllowShotProtectionFor
//---------------------------------------------------------
function bool NeverAllowShotProtectionFor( class<DamageType> DamageType )
{
	return (
		DamageType == class'DamageGammonBomb' ||
		DamageType == class'DamageTankCannon' ||
		DamageType == class'DamageDEPanzerfaust' ||
		DamageType == class'DamageUSBazooka' ||
		DamageType == class'DamageGrenade'
		);
}

//---------------------------------------------------------
//	RejectDamageRequest
//---------------------------------------------------------
function bool RejectDamageRequest( Pawn Shooter, Pawn Victim, class<DamageType> DamageType )
{
	local Vector MyFacingVect, ToShooterVect;
	local float DistToShooter;

	if ( !bUseShotProtection || Level.bWeaponsAreBFG )
		return false;

	// No rejection for heavy explosives.
	if ( NeverAllowShotProtectionFor( DamageType ) )
		return false;

	MyFacingVect = Vector( Owner.Rotation );
	ToShooterVect = Shooter.Location - Location;

	MyFacingVect.Z = 0;
	ToShooterVect.Z = 0;

	DistToShooter = VSizeIgnoreZ( ToShooterVect );

	MyFacingVect = Normal( MyFacingVect );
	ToShooterVect = Normal( ToShooterVect );

	if ( MyFacingVect dot ToShooterVect < ShotProtectionCosTheta )	// 45 degrees
		return false;

	if ( DistToShooter  > NoShotProtectionDist )
		return true;
	else
		return false;
}

//---------------------------------------------------------
//	CanSpawnShellCasing
//---------------------------------------------------------
function bool CanSpawnShellCasing()
{
	return false;
}

//---------------------------------------------------------
//	ShouldPlayShellSound
//---------------------------------------------------------
function bool ShouldPlayFirstPersonShellSound()
{
	return false;
}

//---------------------------------------------------------
//	IsOnCrew
//---------------------------------------------------------
function bool IsOnCrew( gbxPawn gbxP )
{
	if ( Gunner == gbxP )
		return true;

	return false;
}

//---------------------------------------------------------
//	GetAttachment
//---------------------------------------------------------
function AttachmentDEHalftrackMG42_ GetAttachment()
{
	return AttachmentDEHalftrackMG42_( ThirdPersonActor );
}

//---------------------------------------------------------
//	GetBaseVector
//---------------------------------------------------------
function Vector GetBaseVector()
{
	return Vector( Owner.Rotation );
}

//---------------------------------------------------------
//	NotifyCrewMemberDied
//---------------------------------------------------------
function NotifyCrewMemberDied( gbxPawn gbxP )
{
	if ( gbxP == Gunner )
	{
		StopFiringWeapon();
		GunnerDied( gbxP );
	}
}

//---------------------------------------------------------
//	NotifyForceDismount
//---------------------------------------------------------
function NotifyForceDismount( optional bool bDoNothingIfHumanControlled )
{
	if ( Gunner != None )
	{
		if ( Gunner.Controller.IsA( 'gbxAIController' ) )
		{
			gbxAIController( Gunner.Controller ).BreakOutJustMe();
		}
	}
}

function bool AlwaysAutoReload()
{
	return true;
}

event bool TargetIsInMyConeOfFire( gbxPawn aTarget, optional bool bUseNarrowHysteresis )
{
	return PointIsInMyConeOfFire( aTarget.Location, bUseNarrowHysteresis );
}

function bool PointIsInMyConeOfFire( Vector TargetLoc, optional bool bUseNarrowHysteresis )
{
	local Vector ToTarget, BaseVectorAdjusted;

	// Quick dot-product check first to see if the enemy is behind this weapon.
	ToTarget = TargetLoc - self.Location;
	ToTarget.Z = 0;
	ToTarget = Normal( ToTarget );
	BaseVectorAdjusted = GetBaseVector();
	BaseVectorAdjusted.Z = 0;
	BaseVectorAdjusted = Normal( BaseVectorAdjusted );

	if ( bUseNarrowHysteresis )
		return ( BaseVectorAdjusted dot ToTarget >= ( HorizCosTheta + 0.03f ) );
	else
		return ( BaseVectorAdjusted dot ToTarget >= ( HorizCosTheta - 0.1f ) );
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	DrawType=DT_None
	bHidden=true
	DisplayFOV=+35.0
	bAcceptsProjectors=false
	DrawScale=1.0
	ItemName="German MG42 Machinegun"
	bHardAttach=false

	MyMountAction=Mount_MountMG42HalftrackGunner
	MyDismountAction=Mount_DismountMG42HafltrackGunner
	PlayersJob=Job_MG42_Gunner

	FireModeClass(0)=FireDEHalftrackMG42_
	FireModeClass(1)=FireDEHalftrackMG42_
	AttachmentClass=class'AttachmentDEHalftrackMG42_'

	DefaultAmmoCount(0)=400

	// Nine-point blending animations.
	PawnForwardDownAnim=de_halftrack_mg42_forward_down
	PawnForwardLevelAnim=de_halftrack_mg42_forward_level
	PawnForwardUpAnim=de_halftrack_mg42_forward_up
	PawnLeftDownAnim=de_halftrack_mg42_left_down
	PawnLeftLevelAnim=de_halftrack_mg42_left_level
	PawnLeftUpAnim=de_halftrack_mg42_left_up
	PawnRightDownAnim=de_halftrack_mg42_right_down
	PawnRightLevelAnim=de_halftrack_mg42_right_level
	PawnRightUpAnim=de_halftrack_mg42_right_up

	HorizCosTheta=0.7071
	VertCosTheta=0.2588

	FireLoopSoundName="W_MG42A.FIRELOOP"
	FireOneBulletSoundName="W_MG42A.FIRELOOPEND"

	StereoFireLoopSoundName="W_MG42A.FIRELOOP_ST"
	StereoFireOneBulletSoundName="W_MG42A.FIRELOOPEND_ST"

	MaxRotSpeed=11.0

	GunnerOffset=(X=-60,Y=0,Z=-50)

	bUseShotProtection=true
	NoShotProtectionDist=1000.0

	PauseTime_Low=(Min=0.15,Max=1.0)
	PauseTime_High=(Min=3.0,Max=5.0)

	HorizFieldUU=8192
	VertFieldUU=2731

	ClientState=WS_Hidden

	AmmoClipSize=400

	BreatheProfileClass=class'gbxSupportedBreatheProfile'

	WeaponName = WN_DEMG42
	AmmoName = AM_Nothing

	bOpaqueForSituationalAwarenessView=true
}
