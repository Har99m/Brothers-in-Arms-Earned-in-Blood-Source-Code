//=============================================================================
// MountController.uc
//
//	This class is responsible for maneuvering pawns to a mount point (with
//	precision movement) and then playing the appropriate mount animation
//	for the action requested.
//
//=============================================================================
class MountController extends Actor
	notplaceable
	native;

var WargamePawn					WGPawn;
var EMountAction				CurrentAction;
var ECornerDir					LeanDirection;
var NavigationController		NavCtrl;
var ActorLite					MountPoint;
var class<MountCallbackClass>	CallbackClass;
var	class<ItemPawnAnimInfo>		PawnAnimInfoClass;
var Rotator						ReferenceRotator;
var Vector						LocalX, LocalY, LocalZ;
var Rotator						RotOffset;
var float						XOffset, YOffset;
var bool						bWaitForCallback, bWaitForTimer;
var bool						bStartOutCrouched;
var bool						bPostTasksCalled;
var bool						bLerpRotation;		// Debug
var config bool					NoShow;
var bool						bRotationComplete;  // indicates when Pawn is fully rotated to ReferenceRotator


//---------------------------------------------------------
//	SetNavigationController
//---------------------------------------------------------
function SetNavigationController( NavigationController NewNavCtrl )
{
	NavCtrl = NewNavCtrl;
}

//---------------------------------------------------------
//	Possess
//---------------------------------------------------------
function Possess( WargamePawn NewWGPawn )
{
	WGPawn = NewWGPawn;
}

//---------------------------------------------------------
//	Reset
//---------------------------------------------------------
function ResetController()
{
	ResetVars();	
	CurrentAction = Mount_None;
	CallbackClass = None;
	MountPoint = None;
	GotoState( '' );
}

//---------------------------------------------------------
//	PrepareForDestroy
//---------------------------------------------------------
function PrepareForDestroy()
{
	WGPawn = None;
	CurrentAction = Mount_None;
	ResetVars();
	GotoState( 'WaitingForDestruction' );
}

//---------------------------------------------------------
//	Destroyed
//---------------------------------------------------------
function Destroyed()
{
	WGPawn = None;  // prevent references to/in destroyed objects
	NavCtrl = None;	// Mind is responsible for deleting it.
	MountPoint = None;

	Disable( 'Tick' );
	Disable( 'Timer' );

	Super.Destroyed();
}

//---------------------------------------------------------
//	ResetVars
//---------------------------------------------------------
function ResetVars()
{
	bWaitForCallback = false;
	bWaitForTimer = false;
	bPostTasksCalled = false;
	MountPoint = None;
	CallbackClass = None;

	////////// new
	bPostTasksCalled = false;
	bLerpRotation = false;
	NoShow = false;
	bRotationComplete = false;
	//////////
}

//---------------------------------------------------------
//	DoMountAction
//---------------------------------------------------------
event DoMountAction( EMountAction Action, ActorLite NewMountPoint, bool bUseManeuver, bool bDoLerpRotation, class<MountCallbackClass> NewCallbackClass, Rotator NewReferenceRot )
{
	local bool bQuitEarly;

	ResetVars();
	ReferenceRotator = NewReferenceRot;
	bLerpRotation = bDoLerpRotation;
	bRotationComplete = false;  // not done rotating yet

	// Check that the action is unnecessary.
	switch ( Action )
	{
		case Mount_MountCoverStanding:
			if ( WGPawn.m_bStandingBackToWall )
			{
				bQuitEarly = true;
			}
			break;
		case Mount_MountCoverLow:
			if ( WGPawn.bIsCrouched )
			{
				bQuitEarly = true;
			}
			break;
		case Mount_ChangeToRelaxed:
			if ( WGPawn.eWeaponAimedState != WAS_CombatRelaxed )
			{
				bQuitEarly = true;
			}
			break;
		case Mount_ChangeToCombatReady:
			if ( WGPawn.eWeaponAimedState != WAS_Relaxed )
			{
				bQuitEarly = true;
			}
			break;
	}

	if ( bQuitEarly )
	{
		NewCallbackClass.static.MountFinished( WGPawn, true, Action );
		return;
	}

	// Set up vars for a new mount action.
	CurrentAction = Action;
	CallbackClass = NewCallbackClass;
	MountPoint = NewMountPoint;

	if ( bUseManeuver && MountPoint != None )
	{
		if ( MountPoint != WGPawn.MyClaimedNavPoint )
		{
			if ( !Mind( WGPawn.Controller ).ClaimNavPoint( MountPoint ) )
			{
				CallbackClass.static.MountFinished( WGPawn, false, Action );	// failed
				return;
			}
		}

		NavCtrl.ManeuverToActor( MountPoint, false, true );
		GotoState( 'WaitingForManeuver' );
	}
	else
		GotoState( 'RotateToFace' );
}

//---------------------------------------------------------
//	StopMountAction
//---------------------------------------------------------
function StopMountAction() {}	// Implemented in state WaitingForManeuver.

//---------------------------------------------------------
//	ManeuverFinished
//---------------------------------------------------------
function ManeuverFinished( bool bSuccess ) {}	// Implemented in state WaitingForManeuver.

//---------------------------------------------------------
//	AnimationFinished
//---------------------------------------------------------
function AnimationFinished() {}		// Implemented in state PlayAnimation.

//=========================================================
//	State WaitingForManeuver
//=========================================================
state WaitingForManeuver
{
	//---------------------------------------------------------
	//	ManeuverFinished
	//---------------------------------------------------------
	function ManeuverFinished( bool bSuccess )
	{
		NavCtrl.StopManeuvering();

		if ( bSuccess )
			GotoState( 'RotateToFace' );
		else
		{
			//log("NAJ**** MountController::ManeuverFinished(): failure.", 'naj');
			CallbackClass.static.MountFinished( WGPawn, false, CurrentAction );	// failed
			WGPawn.StopTransitioning();
			GotoState( '' );
		}
	}

	//---------------------------------------------------------
	//	StopMountAction
	//---------------------------------------------------------
	function StopMountAction()
	{
		//log("NAJ**** MountController::StopMountAction() called.", 'naj');
		ResetVars();
		GotoState( '' );
	}
}

//=========================================================
//	State RotateToFace
//=========================================================
state RotateToFace
{
	//---------------------------------------------------------
	//	GetFocalPoint
	//---------------------------------------------------------
	function Vector GetFocalPoint()
	{
		switch ( CurrentAction )
		{
			case Mount_MountMG42Gunner:
			case Mount_Mount30CalGunner:
				if ( WGPawn.Turret != None )
					return WGPawn.Location + 1000.0 * Vector( WGPawn.Turret.Rotation );
				else
					return WGPawn.Location + 1000.0 * Vector( WGPawn.Rotation );

			case Mount_NavigationWallClimb:
			case Mount_NavigationClimbThroughWindow:
				return NavCtrl.FocalPointDuringAnim;

			default:
				return WGPawn.Location + 1000.0 * Vector( ReferenceRotator );
		}
	}

	//---------------------------------------------------------
	//	IsFacingProperly
	//---------------------------------------------------------
	function bool IsFacingProperly()
	{
		local Rotator RotTo;
		local int YawDiff;
		local bool bResult;

		RotTo = Rotator( Mind( WGPawn.Controller ).FacingVector - WGPawn.Location );

		RotTo.Yaw = RotTo.Yaw & 65535;

		YawDiff = abs(RotTo.Yaw - (WGPawn.Rotation.Yaw & 65535) );

		if (YawDiff >= 32767)
		{
			YawDiff = (65535 - YawDiff);
		}

		bResult = (YawDiff < 100);

		return bResult;
	}

	//---------------------------------------------------------
	//	Timer
	//---------------------------------------------------------
	function Timer()
	{
		bWaitForTimer = false;
		SetTimer( 0.0, false );
	}

//--------
Begin:
	if ( WGPawn.Controller.IsA( 'Mind' ) )
	{
		if ( !Mind( WGPawn.Controller ).SetFacingPolicy( FACE_Vector ) )
		{
			Log(name $ ".(" $ WGPawn.name $ ").MountController.state RotateToFace - FAILED TO SET FACING POLICY!!!");
			Goto( 'OnwardToNextState' );
		}

		Mind( WGPawn.Controller ).FacingVector = GetFocalPoint();
		Mind( WGPawn.Controller ).ImplementFacingPolicy();
	}

	WGPawn.m_fDispositionAnimPlaying = true;

	if ( bLerpRotation )
	{
		bWaitForTimer = true;
		SetTimer( 5.0, false );

		while ( !IsFacingProperly() && bWaitForTimer )
		{
			Sleep( 0.1 );
		}		
		// TEST
		//GotoState( 'PlayAnimation' );
	}
	
OnwardToNextState:
	if ( !IsFacingProperly() )
	{
		Log(name $ ".(" $ WGPawn.name $ ").MountController.state RotateToFace - FAILED TO ROTATE, popping rotation YAW to ..." $ ReferenceRotator.Yaw);

		WGPawn.SetRotation( ReferenceRotator );
		WGPawn.Controller.SetRotation( ReferenceRotator );
	}
	bRotationComplete = true;  // now pawn is facing properly

	GotoState( 'PlayAnimation' );
}

function bool PreTasks() { return true; }
function PlayMountAnimation() {}
function PostTasks() {}

//=========================================================
//	State PlayAnimation
//=========================================================
state PlayAnimation
{
	//---------------------------------------------------------
	//	Timer
	//---------------------------------------------------------
	function Timer()
	{
		bWaitForTimer = false;
		SetTimer( 0.0, false );
	}

	//---------------------------------------------------------
	//	PreTasks
	//---------------------------------------------------------
	function bool PreTasks()
	{
		// If this is a corner, determine which direction it "faces."
		if ( MountPoint != None && MountPoint.IsA( 'CornerPoint' ) )
		{
			if ( CornerPoint( MountPoint ).IsLeftCorner )
				LeanDirection = CDIR_Right;
			else
				LeanDirection = CDIR_Left;			
		}

		bStartOutCrouched = WGPawn.bIsCrouched;

		// Save the pawn's local coordinate axes for later, if necessary.
		GetAxes( WGPawn.Rotation, LocalX, LocalY, LocalZ );

		switch( CurrentAction )
		{
			case Mount_MountCornerCrouched:
				if ( !WGPawn.bIsCrouched )
				{
					WGPawn.StartGoingToCrouch( true );
					//bStandToCrouchMount = true;					
				}
				break;

			case Mount_MountCornerStanding:
				if ( WGPawn.bIsCrouched )
				{
					WGPawn.StartGoingToStand( true );
				}
				break;

			case Mount_DismountCorner:
				WGPawn.bNoTurnBody = true;
				WGPawn.SetLocation( WGPawn.WhereWillIBeWhenDismounting( bStartOutCrouched, WGPawn.bIsCrouched ) );
			case Mount_DismountCornerNoRootMotion:
				if ( WGPawn.bIsCrouched )
				{
					if ( !WGPawn.bWantsToCrouch )
					{
						WGPawn.StartGoingToStand( true );
						//bCrouchToStandMount = true;						
					}
				}
				else
				{
					if ( WGPawn.bWantsToCrouch )
					{
						WGPawn.StartGoingToCrouch( true );
						//bStandToCrouchMount = true;
					}
				}
				break;

			case Mount_MountCoverLow:
				WGPawn.StartGoingToCrouch( true );
				break;

			case Mount_MountCoverCrouched:
				WGPawn.StartGoingToCrouch( true );
				break;

			case Mount_MountCoverStanding:
				WGPawn.StartGoingToStand();
				break;

			case Mount_MountMG42Gunner:
			case Mount_Mount30CalGunner:
				if ( WGPawn.Turret != None )
					WGPawn.Turret.TryToPlaceGunner( WGPawn );
				WGPawn.SetWeapon( None );
				WGPawn.StartGoingToCrouch( true );
				break;

			case Mount_DismountMG42GunnerTurn:
			case Mount_DismountMG42Gunner:
			case Mount_DismountHalftrackMG42Gunner:
				WGPawn.PrepareTurretDismount();
				WGPawn.StartGoingToStand( true );
				break;

			case Mount_DismountPak36Gunner:
			case Mount_DismountPak36Loader:
			case Mount_DismountMortarGunner:
			case Mount_DismountMortarLoader:
				WGPawn.bNoTurnBody = true;
				WGPawn.StartGoingToStand( true );
			case Mount_DismountFlakVGunner:
			case Mount_DismountFlakVLoader:		
			case Mount_DismountPak88Gunner:
			//case Mount_DismountPak88Loader:
			case Mount_DismountPak88FuseSetter:
				WGPawn.bNoTurnBody = true;
				WGPawn.PrepareTurretDismount();
				break;

			
			case Mount_NavigationWallClimb:
			case Mount_NavigationClimbThroughWindow:
				WGPawn.bDoTorsoTwist = false;
				WGPawn.bNoTurnBody = true;
				WGPawn.bPawnLooksAtTargets = false;
				break;

			case Mount_ChangeToRelaxed:
				WGPawn.FlushAnimQueueChannel( 0 );
				WGPawn.SetWeaponAimedState( WAS_Relaxed );
				break;

			case Mount_ChangeToCombatReady:
				WGPawn.FlushAnimQueueChannel( 0 );
				WGPawn.SetWeaponAimedState( WAS_CombatRelaxed );
				break;

		}

		return true;
	}

	//---------------------------------------------------------
	//	PlayMountAnimation
	//---------------------------------------------------------
	function PlayMountAnimation()
	{
		local Name Animation;
		local bool bSuppressRootMotion;
		local float Rate, TweenTime;
		local byte bTeleportRootType;
		local Pawn tmpPawn;
		Rate = 1.0;
		TweenTime = 0.1;
		bSuppressRootMotion = true;
		bTeleportRootType = 0;

		//log("NAJ**** MountController::PlayMountAnimation() called.", 'naj');

		WGPawn.StartTransitioning();

		switch( CurrentAction )
		{
			case Mount_MountCornerCrouched:

				if ( LeanDirection == CDIR_Left )
					Animation = PawnAnimInfoClass.Static.PawnCoverMountAnim( WGPawn, 0, bStartOutCrouched, true );
				else
					Animation = PawnAnimInfoClass.Static.PawnCoverMountAnim( WGPawn, 1, bStartOutCrouched, true );				
				break;

			case Mount_MountCornerStanding:

				if ( LeanDirection == CDIR_Left )
					Animation = PawnAnimInfoClass.Static.PawnCoverMountAnim( WGPawn, 0, bStartOutCrouched, false );
				else
					Animation = PawnAnimInfoClass.Static.PawnCoverMountAnim( WGPawn, 1, bStartOutCrouched, false );				
				break;

			case Mount_MountCoverLow:
				Animation = PawnAnimInfoClass.Static.PawnStandToCrouchAnim( WGPawn );
				break;

			case Mount_MountCoverCrouched:
				if ( WGPawn.bIsCrouched )
					break;
				Animation = PawnAnimInfoClass.Static.PawnStandToCrouchAnim( WGPawn, true );
				break;

			case Mount_MountCoverStanding:
				break;

			case Mount_MountMG42Gunner:
			case Mount_Mount30CalGunner:
				WGPawn.LoadMountAnimations( CurrentAction );
				Animation = PawnAnimInfoClass.Static.MG42GunnerAnim( true );
				break;

			case Mount_DismountCorner:
				bSuppressRootMotion = false;
				TweenTime = 0.0;
			case Mount_DismountCornerNoRootMotion:
				if ( LeanDirection == CDIR_Left )
					Animation = PawnAnimInfoClass.Static.PawnCoverDismountAnim( 0, bStartOutCrouched, WGPawn.bWantsToCrouch );
				else
					Animation = PawnAnimInfoClass.Static.PawnCoverDismountAnim( 1, bStartOutCrouched, WGPawn.bWantsToCrouch );
				break;

			case Mount_DismountMG42GunnerTurn:
				WGPawn.GoBackToOldWeapon();
				Animation = PawnAnimInfoClass.Static.MG42GunnerAnim( false, true );
				bTeleportRootType = 1;
				break;

			case Mount_DismountMG42Gunner:
				WGPawn.GoBackToOldWeapon();
				Animation = PawnAnimInfoClass.Static.MG42GunnerAnim( false );
				break;

			case Mount_DismountHalftrackMG42Gunner:
				WGPawn.GoBackToOldWeapon();
				Animation = 'de_halftrack_dismount_mg42';  // from a_hold_misc.Halftrack
				break;

			case Mount_DismountHalftrackPassenger:
				Animation = 'de_halftrack_dismount';  // from a_hold_misc.Halftrack
				bSuppressRootMotion = false;
				bTeleportRootType = WGPawn.TR_AnimEnd;
				break;

			case Mount_DismountFlakVGunner:
				WGPawn.GoBackToOldWeapon();
				Animation = PawnAnimInfoClass.Static.FlakVGunnerDismountAnim( XOffset, YOffset, RotOffset );
				bSuppressRootMotion = false;
				//bTeleportRootType = WGPawn.TR_AnimEnd;
				break;

			case Mount_DismountFlakVLoader:
				WGPawn.GoBackToOldWeapon();
				if ( WGPawn.Job == Job_FlakV_LeftLoader )
					Animation = PawnAnimInfoClass.Static.FlakVLoaderDismountAnim( true, XOffset, YOffset, RotOffset );
				else
					Animation = PawnAnimInfoClass.Static.FlakVLoaderDismountAnim( false, XOffset, YOffset, RotOffset );
				bSuppressRootMotion = false;
				//bTeleportRootType = WGPawn.TR_AnimEnd;
				break;

			case Mount_DismountPak88Loader:
				WGPawn.GoBackToOldWeapon();
				//Animation = PawnAnimInfoClass.Static.Pak88LoaderDismountAnim( XOffset, YOffset, RotOffset );
				bSuppressRootMotion = false;
				bTeleportRootType = 1;  // TR_AnimStart
				break;

			case Mount_DismountPak88FuseSetter:
				WGPawn.GoBackToOldWeapon();
				Animation = PawnAnimInfoClass.Static.Pak88FuseSetterDismountAnim( XOffset, YOffset, RotOffset );
				bSuppressRootMotion = false;
				bTeleportRootType = 1;  // TR_AnimStart
				break;

			case Mount_DismountPak88Gunner:
				WGPawn.GoBackToOldWeapon();
				Animation = PawnAnimInfoClass.Static.Pak88GunnerDismountAnim( XOffset, YOffset, RotOffset );
				bSuppressRootMotion = false;
				bTeleportRootType = 1;  // TR_AnimStar
				break;

			case Mount_DismountPak88Spotter:
				//WGPawn.GoBackToOldWeapon();
				Animation = 'de_88_spotter_standing_dismount';
				bSuppressRootMotion = false;
				bTeleportRootType = 1;  // TR_AnimStart
				break;

			case Mount_DismountPak36Gunner:
				WGPawn.GoBackToOldWeapon();
				Animation = PawnAnimInfoClass.Static.Pak36GunnerDismountAnim( XOffset, YOffset );
				bSuppressRootMotion = false;
				break;

			case Mount_DismountPak36Loader:
				WGPawn.GoBackToOldWeapon();
				Animation = PawnAnimInfoClass.Static.Pak36LoaderDismountAnim( XOffset, YOffset );
				bSuppressRootMotion = false;
				break;

			case Mount_DismountMortarGunner:
				WGPawn.GoBackToOldWeapon();
				Animation = PawnAnimInfoClass.Static.MortarGunnerDismountAnim( XOffset, YOffset );
				bSuppressRootMotion = false;
				break;

			case Mount_DismountMortarLoader:
				WGPawn.GoBackToOldWeapon();
				if ( WGPawn.Job == Job_Mortar_LeftLoader )
					Animation = PawnAnimInfoClass.Static.MortarLoaderDismountAnim( true, XOffset, YOffset, RotOffset );
				else
					Animation = PawnAnimInfoClass.Static.MortarLoaderDismountAnim( false, XOffset, YOffset, RotOffset );
				bSuppressRootMotion = false;
				break;

			case Mount_NavigationWallClimb:
				Animation = 'standing_climb_over_128_wall';
				bSuppressRootMotion = false;
				bTeleportRootType = 1;  // TR_AnimStart
				break;

			case Mount_NavigationClimbThroughWindow:
//				Animation = 'standing_climb_through_window';
				Animation = 'standing_hop_over_wall_96';
				bSuppressRootMotion = false;
				bTeleportRootType = 1;  // TR_AnimStart
				break;

			case Mount_ChangeToRelaxed:
				Animation = PawnAnimInfoClass.Static.RelaxedTransitionAnim();
				bSuppressRootMotion = false;
				TweenTime = 0.25;
				break;

			case Mount_ChangeToCombatReady:
				Animation = PawnAnimInfoClass.Static.CombatReadyTransitionAnim();
				bSuppressRootMotion = false;
				break;

		}

		if ( Animation != '' )
		{
			WGPawn.AddAnimToQueue( Animation, 9999, true, false, bSuppressRootMotion, Rate, TweenTime, class'MountControllerAnimCallback', 0,,,,,, bTeleportRootType );

			// since wall climbing clears out all animation channels, AND requires teleport to root, we MUST queue up some animation
			// to play when the wall climbing animation ends otherwise the teleport to root value won't be passed into the native PlayAnim() code
			if ((CurrentAction == Mount_NavigationWallClimb) || (CurrentAction == Mount_NavigationClimbThroughWindow))
				WGPawn.AddAnimToQueue( WGPawn.PawnAnimInfoClass.Static.PawnIdleAnim( WGPawn ), 90, false, true, false, 1.0, 0.15, class'PawnAnimRandomIdleCallback' );

			//NAC: refer to above comment. In addition to that we must specify a generic pawn's idle animation, not the current pawn's because it will place the 88 gunner/loader's idle (i.e. he'll be sitting and it just looks bad!)
			if ((CurrentAction == Mount_DismountPak88Loader) ||(CurrentAction == Mount_DismountPak88Gunner ) || (CurrentAction == Mount_DismountPak88FuseSetter))
			{
				WGPawn.AddAnimToQueue( WGPawn.PawnAnimInfoClass.Static.PawnIdleAnim( tmpPawn ), 90, false, true, false, 1.0, 0.15, class'PawnAnimRandomIdleCallback' );
			}

			bWaitForTimer = true;
			SetTimer( 5.0, false );
		}
		else
		{
			// No animation to play, so skip to the punch line.
			AnimationFinished();
		}
	}

	//---------------------------------------------------------
	//	AnimationFinished
	//---------------------------------------------------------
	function AnimationFinished()
	{
		PostTasks();
		bWaitForCallback = false;
	}

	//---------------------------------------------------------
	//	PostTasks
	//---------------------------------------------------------
	function PostTasks()
	{
		local Rotator NewRot;

		WGPawn.m_fDispositionAnimPlaying = false;
		WGPawn.StopTransitioning();

		switch( CurrentAction )
		{
			case Mount_MountCornerCrouched:
				WGPawn.CompleteCornerMount( LeanDirection );
				break;
			case Mount_MountCornerStanding:
				WGPawn.CompleteCornerMount( LeanDirection );
				break;
			case Mount_MountCoverCrouched:
				WGPawn.SetUsingCrouchedCover( true );
				break;
			case Mount_MountCoverStanding:
				WGPawn.SetBackToWall( true );
				break;
			case Mount_DismountCorner:				
			case Mount_DismountCornerNoRootMotion:
				WGPawn.CompleteCornerDismount();
				WGPawn.bNoTurnBody = false;
				// Make sure the pawn is no longer trying to face into the wall.
				Mind( WGPawn.Controller ).SetFacingPolicy( FACE_Vector );
				Mind( WGPawn.Controller ).FacingVector = WGPawn.Location + 1000.0f * Vector( WGPawn.Rotation );
				break;
			case Mount_MountMG42Gunner:
			case Mount_Mount30CalGunner:
				WGPawn.CompleteTurretMount( false );
				break;

			case Mount_DismountMG42GunnerTurn:
			case Mount_DismountMG42Gunner:
			case Mount_DismountHalftrackMG42Gunner:
				WGPawn.CompleteTurretDismount();
				break;

			case Mount_DismountFlakVGunner:
			case Mount_DismountFlakVLoader:
				WGPawn.DetachFromBone( WGPawn );
				WGPawn.bNoTurnBody = false;
				WGPawn.SetLocation( WGPawn.Location + XOffset*LocalX + YOffset*LocalY );
				NewRot = WGPawn.Rotation + RotOffset;
				WGPawn.SetRotation( NewRot );
				WGPawn.Controller.SetRotation( NewRot );				
				WGPawn.CompleteTurretDismount();
				break;

			case Mount_DismountPak88Gunner:
			//case Mount_DismountPak88Loader:
			case Mount_DismountPak88FuseSetter:
				WGPawn.DetachFromBone( WGPawn );
				WGPawn.bNoTurnBody = false;
				WGPawn.CompleteTurretDismount();
				break;

			case Mount_DismountPak36Gunner:
			case Mount_DismountPak36Loader:
				WGPawn.bNoTurnBody = false;
				WGPawn.SetLocation( WGPawn.Location + XOffset*LocalX + YOffset*LocalY );
				WGPawn.CompleteTurretDismount();
				break;

			case Mount_DismountMortarGunner:
			case Mount_DismountMortarLoader:
				WGPawn.bNoTurnBody = false;
				WGPawn.SetLocation( WGPawn.Location + XOffset*LocalX + YOffset*LocalY );
				WGPawn.CompleteTurretDismount();
				break;

			case Mount_NavigationWallClimb:
			case Mount_NavigationClimbThroughWindow:
				WGPawn.bDoTorsoTwist = true;
				WGPawn.bNoTurnBody = false;
				WGPawn.bPawnLooksAtTargets = true;
				break;

			case Mount_ChangeToRelaxed:
				WGPawn.PlayWaiting();
				WGPawn.PlayMoving();
				break;

			case Mount_ChangeToCombatReady:
				WGPawn.PlayWaiting();
				WGPawn.PlayMoving();
				break;

		default:
			break;
		}

		bWaitForCallback = false;	// Just in case the animation never played.
		bPostTasksCalled = true;
	}

//--------
Begin:
	if ( PreTasks() )
	{
		bWaitForCallback = true;
		PlayMountAnimation();

		while( bWaitForCallback && bWaitForTimer )
			Sleep( 0.2 );

		if ( !bPostTasksCalled )
		{
			//log("NAJ**** MountController: timer expired.", 'naj');
			PostTasks();
		}
	}

	CallbackClass.static.MountFinished( WGPawn, true, CurrentAction );	// success

	//WGPawn.StopTransitioning();

	GotoState( '' );
}

//---------------------------------------------------------
//	DisplayDebug
//---------------------------------------------------------
simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	Canvas.DrawColor.R = 255;
	Canvas.DrawColor.G = 255;
	Canvas.DrawColor.B = 0;
	Canvas.DrawText("MOUNTCONTROLLER: "$Self.name, false);

	if ( !NoShow )
	{
		YPos += YL;
		Canvas.SetPos(4,YPos);
		Canvas.DrawText("STATE: "$GetStateName(), false, 0.9, 0.9);		
	}
}

//=========================================================
//	State WaitingForDestruction
//=========================================================
state WaitingForDestruction
{
	function DoMountAction( EMountAction Action, ActorLite NewMountPoint, bool bUseManeuver, bool bDoLerpRotation, class<MountCallbackClass> NewCallbackClass, Rotator NewReferenceRot ) {}
}

defaultproperties
{
	PawnAnimInfoClass=class'PawnAnimInfoFinalTwoHand'
	bHidden=true
	NoShow=true

	RemoteRole=ROLE_None
}
