//=============================================================================
// Subcontroller responsible for infantry firing behavior.  Includes aiming and
// firing at targets, melee attacks, and firing-from-cover logic.
//
// Author: Neil Johnson, Gearbox Software.
//=============================================================================
class FiringControllerInfantry extends FiringControllerBase
	native;

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
var WargamePawn				WGPawn;						// Pawn, cast to WargamePawn.
var Actor					Threat;						// Actor (usually a Pawn) that is attacking this Pawn.
var byte					bMeleeTraceBlocked;
var bool					bMountSuccessful;			// Whether the Mount Controller was successful at mounting a cover point.
var bool					bIsFrenzied;				// Flags whether the pawn should fire shots like there's no tomorrow.
var bool					bHasShotAroundCorner;
var bool					bHasShotOverCorner;
var bool					bPermittedToOpBurst;
var bool					bDontStayUp;
var bool					bLockFacingPolicy;
var bool					bLerpLocation;
var bool					bSuspendForWallClimb;		// GBX:naj - last-minute hack to prevent the bWaitForTimer from being left set to true when a wall-climb occurs.
var Name					PendingGesture;
var Name					SkipToStateName;
var int						GrenadeIndex;				// Index of a grenade to lob.
var int						FinalErrorDebug;			// DEBUG
var float					DestinationRadius;			// Distance threshold when maneuvering to a destination.
var float					NewTargetTimeStamp;			// Time stamp when our target was updated
var float					FrustrationLevel;			// 0-1 measure of 'frustration' at target.  Used only in the GrenadeFiringController for now
var float					FrustrationBegin;			// Number of seconds we must shoot at the current target before frustration level rises
var float					FrustrationRate;			// Rate at which frustration level rises (pct/second)
var float					NextCheckVantageShotTime;
var float					NextCheckLeaveFFCTime;
var float					LerpMultiplier;
var float					ApproveShotCutoffDot;
var ECornerDir				PeekDirection;
var MountController			MountCtrl;			// Mount Controller for precision maneuvering and mount actions.
var Vector					MeleeEyesOffset;
var Vector					MeleeTraceExtent;
var Vector					PawnMeleeLocation;
var const float				CheckVantageShotInterval;
var const float				CheckLeaveFFCInterval;	// How often to check if we should leave firing-from-cover.
var const float				MeleeStrikeDist;			// The distance at which a melee attack can occur.
var const float				MeleeRootMotionDist;
var const float				MeleeChargeSpeed;
var const float				MeleeTooCloseToHuman;
var const float				MeleeFriendlyFireDot;
var const float				MeleeFacingDot;
var GrenadeFiringController	GrenadeFireCtrl;		// Contains all logic related to grenade lobbing.
var class<GrenadeFiringController> GrenadeFCClass;
var Flag					RecentTroubleShootingOverCorner;


//---------------------------------------------------------
//	SetPawnToWatch
//---------------------------------------------------------
function SetPawnToWatch( Name APawnToWatch )
{
	Super.SetPawnToWatch( APawnToWatch );
	
	if ( GrenadeFireCtrl != None )
	{
		if ( APawnToWatch != '' )
		{
			GrenadeFireCtrl.bLogSelect = true;
			GrenadeFireCtrl.Default.bLogSelect = true;
			GrenadeFireCtrl.PawnToWatch = APawnToWatch;
			GrenadeFireCtrl.Default.PawnToWatch = APawnToWatch;
		}
		else
		{
			GrenadeFireCtrl.bLogSelect = false;
			GrenadeFireCtrl.Default.bLogSelect = false;
		}
	}
}

//---------------------------------------------------------
//	PostBeginPlay
//---------------------------------------------------------
function PostBeginPlay()
{
	Super.PostBeginPlay();
}

//---------------------------------------------------------
//	PostBeginPlay
//---------------------------------------------------------
function Initialize()
{
	if ( GrenadeFireCtrl == None )
	{
		GrenadeFireCtrl = Spawn( GrenadeFCClass, self );	
		GrenadeFireCtrl.SetFiringController( Self );
	}
}

//---------------------------------------------------------
//	PrepareForDestroy
//---------------------------------------------------------
function PrepareForDestroy()
{
	if ( MountCtrl != None )
	{
		MountCtrl.PrepareForDestroy();
	}

	WGPawn = None;
	GotoState( 'WaitingForDestruction' );
}

//---------------------------------------------------------
//	Destroyed
//---------------------------------------------------------
function Destroyed()
{
	MyMind = None;
	WGPawn = None;
	Threat = None;
	Target = None;
	MountCtrl = None;	// Mind is responsible for deleting it.
	Disable( 'Tick' );
	Disable( 'Timer' );

	Super.Destroyed();
}

//---------------------------------------------------------
//	SetMountController
//---------------------------------------------------------
function SetMountController( MountController NewMountCtrl )
{
	MountCtrl = NewMountCtrl;
}

//---------------------------------------------------------
//	SetGrenadeFC
//---------------------------------------------------------
function SetGrenadeFiringController( GrenadeFiringController NewGFC )
{
	if ( NewGFC != None )
	{
		GrenadeFireCtrl = NewGFC;
		GrenadeFireCtrl.SetFiringController( Self );
	}
}

//---------------------------------------------------------
//	GetGrenadeFC
//---------------------------------------------------------
function GrenadeFiringController GetGrenadeFC()
{
	return GrenadeFireCtrl;
}

//---------------------------------------------------------
//	Possess
//---------------------------------------------------------
function Possess(Pawn aPawn)
{
	Super.Possess( aPawn );
	WGPawn = WargamePawn( aPawn );
	
	if (aPawn.IsA('gbxPawn') && GrenadeFireCtrl != None )
	{
		GrenadeFireCtrl.Possess( gbxPawn(aPawn) );		
	}
}

//---------------------------------------------------------
//	EnsureWeaponIsCurrent
//---------------------------------------------------------
function EnsureWeaponIsCurrent()
{
	local class<gbxAIController> NewMindClass;

	if ( MyMind == None )
		return;

	if ( Pawn != None && Pawn.Weapon != None && TheWeapon != Pawn.Weapon )
	{
		TheWeapon = gbxWeapon( Pawn.Weapon );
		if ( TheWeapon.RequiresSpecialMind( NewMindClass ) )
		{
			if ( NewMindClass.Name != MyMind.Class.Name )
				MyMind.ChangeMind( NewMindClass );			
		}
		else if ( MyMind.Class.Name != 'Mind' )
		{
			MyMind.ChangeMind( class'Mind' );
		}
	}
}

//---------------------------------------------------------
//	TranslateFailureCode
//---------------------------------------------------------
function String TranslateFailureCode( ETargetFailure FailureCode )
{
	switch ( FailureCode )
	{
		case FAIL_None :
			return "FAIL_None";
		case FAIL_FriendlyInWay :
			return "FAIL_FriendlyInWay";
		case FAIL_MuzzleBlocked :
			return "FAIL_MuzzleBlocked";
		case FAIL_TargetDead :
			return "FAIL_TargetDead";
		case FAIL_OutOfAmmo :
			return "FAIL_OutOfAmmo";
		case FAIL_NoVantage :
			return "FAIL_NoVantage";

		default:
			return "<unknown code>";
	}
}

//---------------------------------------------------------
//	NotifyTargetFailureMind
//---------------------------------------------------------
function NotifyTargetFailureMind( ETargetFailure FailureCode, optional gbxPawn Blocker )
{
	LogSelective( "NotifyTargetFailureMind(): "$TranslateFailureCode( FailureCode )$" ; bGoingToAssault: "$bGoingToAssault );
	if ( bGoingToAssault )
	{
		// Can't hit his target, so obviously he won't be throwing a grenade.
		MyMind.ReportThrowingGrenade( false );
	}
	else
	{
		MyMind.NotifyTargetFailure( Target, FailureCode, Blocker );
	}
}

//---------------------------------------------------------
//	IsOKToChangePawnPosture
//---------------------------------------------------------
// This function is used in special circumstances (namely when
// throwing grenades) when the Mind should not interfere with 
// the FiringController's control of the Pawn's posture.
function bool IsOKToChangePawnPosture()
{
	// Overridden in other states.
	return true;
}

//---------------------------------------------------------
//	ApproveShot
//---------------------------------------------------------
function bool ApproveShot( Rotator AimRotator )
{
	local Vector Vect1, Vect2, VectView;
	local bool bResult;

	// Sanity check.
	if ( TheWeapon == None || WGPawn == None || Target == None )
	{
		return false;
	}	

	if ((Level.NetMode == NM_StandAlone) && (WGPawn.PawnTeam == TEAM_US))
	{
		// is this game configured to hold fire and is it not time to fire yet?
		if (Level.Game.bHoldFire && ((Level.TimeSeconds - Level.Game.fHoldFireTime) > 30.0))
		{
			return false;
		}
	}

	// Don't approve the shot unless the shooter is pointing at least marginally close to the target.
	if ( !bIsFrenzied && !bGoingToAssault )
	{
		Vect1 = Vector( AimRotator );
		Vect1.Z = 0;
		Vect2 = TargetLastKnownLoc - WGPawn.Location;
		Vect2.Z = 0;

		if ( Normal( Vect1 ) dot Normal( Vect2 ) < ApproveShotCutoffDot )
		{
			LogSelective( "ApproveShot: dot-product check failed." );
			return false;
		}
	}

	// If friendly was in the way, tell the system somehow
	// so it can say "Watch out!" and lift fire.
	if ( FriendlyInTheWay( BlockingFriendly ) )
	{
		ReactToAllyBlocking( BlockingFriendly );
		bResult = false;		
	}
	else if ( !MuzzleHasClearShot() )
	{
		TargetFailureCode = FAIL_MuzzleBlocked;
		NotifyTargetFailureMind( TargetFailureCode );
		bResult = false;		
	}
	else
	{
		// Do CSS() here as opposed to in AdjustAimNew() so that it doesn't get called too often for
		// automatic weapons like the Thompson and MP40.
		if (Level.bUrbanCover && WGPawn.m_bCornerFiring && !WGPawn.bIsCrouched)
		{
			VectView = WGPawn.WhereWillIBeWhenCornerFiring( NavigationPoint(WGPawn.MyClaimedNavPoint).Rotation, true );
			bResult = MyMind.CanSeeOrSuppressFromPoint( Target, VectView, SeeLoc, IsHeadShot, SuppressLoc, FailLoc, GetCurrentPosture() );
		}
		else
		{
			bResult = MyMind.CanSeeOrSuppress( Target, SeeLoc, IsHeadShot, SuppressLoc, FailLoc, GetCurrentPosture() );
		}

		if ( !bResult && MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{			
			MyMind.AITracker.AddFiringFactor( Firing_CantSeeOrSuppress );
		}
	}

	if ( bResult )
	{
		LastSuccessfulShotTime = Level.TimeSeconds;
	}
	else
	{
		bBurstInterrupted = true;
	}

	return bResult;
}

//---------------------------------------------------------
//	IsFiringFromCover
//---------------------------------------------------------
function bool IsFiringFromCover() 
{ 
	return false; 
}

//---------------------------------------------------------
//	VantageNoLongerValid
//---------------------------------------------------------
// Called by outsiders (Mind, namely)
function bool VantageNoLongerValid()
{
	return false;
}

// Override me.
function CheckPendingState() {}
// Override me.
function CheckShouldLeaveFFC() {}

//---------------------------------------------------------
//	HasTargetOrder
//---------------------------------------------------------
function bool HasTargetOrder()
{
	return MyMind != None && MyMind.HasTargetOrder();
}

//---------------------------------------------------------
//	GetWeaponReloadRate
//---------------------------------------------------------
function float GetWeaponReloadRate()
{
	if ( bGoingToAssault || bPermittedToOpBurst || bIsFrenzied )
	{
		return 1.5;
	}
	else
	{
		return 1.0;
	}
}

//---------------------------------------------------------
//	CheckForOpBurst
//---------------------------------------------------------
function bool CheckForOpBurst() 
{
	local float Dist;
	local Unit TargetUnit;
	local gbxPawn OneTeammate;
	local int ndx;

	// Sanity checks.
	if ( MyMind == None || WGPawn == None || Target == None )
	{
		bPermittedToOpBurst = false;
		return false;
	}

	// If the pawn has been issued a Target command, op-burst for the next several seconds.
	if ( MyMind.HasFreeOpBurst() )
	{
		LogSelective( "CheckForOpBurst: I was given a Target order, so I can op-burst for a while." );
		bPermittedToOpBurst = true;
		return true;
	}

	// If the pawn has been issued an Assault command, definitely do an op-burst.  Ditto if he's frenzied.
	if ( bGoingToAssault || bIsFrenzied )
	{
		bPermittedToOpBurst = true;
		return true;
	}

	// If the pawn's unit is suppressed, no op-bursts are allowed.
	// (Except in multiplayer, where op-bursts are really important for preventing frontal assaults.
	if ( ( !Level.UseMPStyleFatigue() ) && MyMind.GetSuppressionLevel() == SL_SUPPRESSED )
	{
		bPermittedToOpBurst = false;
		return false;
	}

	// SP USA pawns: This pawn may be firing at a unit which is an Assault target of another friendly unit--op-burst to help 'em out!
	if ( !Level.UseMPStyleFatigue() && Level.Game.IsPawnOnSameTeamAsPlayer(WGPawn) )
	{
		TargetUnit = Target.MyUnit;
		if ( TargetUnit != None )
		{
			ndx = WGPawn.GetNextTeammate( 0, OneTeammate );
			while( ndx != -1 )
			{			
				if ( OneTeammate.MyUnit != None && 
					OneTeammate.MyUnit != WGPawn.MyUnit &&
					OneTeammate.MyUnit.bAssaultingTargetUnit && 
					WGPawn.MyUnit.AssignedTargetUnit == TargetUnit )
				{
					bPermittedToOpBurst = true;
					return true;
				}

				ndx = WGPawn.GetNextTeammate( ndx, OneTeammate );
			}
		}
	}

	// This pawn's skill level may not permit him to do op-bursts.  Or, this pawn may not have a unit,
	// in which case, he can't do op-bursts either.
	if ( WGPawn.MyUnit == None || !Level.DifficultyManager.CanDoOpBursts( WGPawn.MyUnit.BaseSkillLevel ) )
	{
		bPermittedToOpBurst = false;
		return false;
	}

	Dist = VSize( TargetLastKnownLoc - WGPawn.Location );

	if ( Dist > MyMind.CombatRadius_NoOpBurst )
	{
		bPermittedToOpBurst = false;
	}
	else
	if ( TargetIsOutInOpen( Target ) )
	{
		bPermittedToOpBurst = true;
	}
	else
	{
		bPermittedToOpBurst = false;
	}

	LogSelective( "CheckForOpBurst(): "$bPermittedToOpBurst );
	return bPermittedToOpBurst;
}

//---------------------------------------------------------
//	NotifyDoingOpBurst
//---------------------------------------------------------
function NotifyDoingOpBurst()
{
	bPermittedToOpBurst = true;
}

//---------------------------------------------------------
//	SetTarget
//---------------------------------------------------------
function SetTarget( Pawn NewTarget )
{
	if ( NewTarget == Target )
		return;

	Target = gbxPawn( NewTarget );
	Threat = Target;
	UpdateTargetKnownLocation();

	FrustrationLevel = 0.0;
	NewTargetTimeStamp = Level.TimeSeconds;

	CheckForOpBurst();

	if ( IsInState( '' ) || IsInState( 'FiringControllerInfantry' ) )
		GotoState( 'Exposed' );
}

//---------------------------------------------------------
//	StartFiringFromCover
//---------------------------------------------------------
function StartFiringFromCover( Pawn NewTarget )
{
	Target = gbxPawn( NewTarget );
	Threat = Target;

	if ( !IsInState( 'FFCBase' ) )	// Assumes that IsInState() reports true if in the state OR ONE OF ITS SUBSTATES.
	{
		GotoState( 'FiringFromCover' );
	}
}

//---------------------------------------------------------
//	StartManningTurret
//---------------------------------------------------------
function StartManningTurret()
{
	//GotoState( 'ManningTurret' );
	LogSelective( "ERROR: StartManningTurret called in FiringControllerInfantry." );
}

//---------------------------------------------------------
//	RequestStopFiringFromCover
//---------------------------------------------------------
function RequestStopFiringFromCover( optional bool bForGesture )  
{
	LogSelective( "RequestStopFiringFromCover(). " );
}

//---------------------------------------------------------
//	RequestPlayGesture
//---------------------------------------------------------
function RequestPlayGesture( Name Gesture )
{
	// Overridden in FFCBase.
}

//---------------------------------------------------------
//	SetFrenzied
//---------------------------------------------------------
function SetFrenzied( bool bFrenzied )
{
	bIsFrenzied = bFrenzied;
	if ( bIsFrenzied )
		FFBufferDist = 0.0;
	else
		FFBufferDist = Default.FFBufferDist;
}

//---------------------------------------------------------
//	MountFinished
//---------------------------------------------------------
function MountFinished( bool bSuccess, EMountAction MountAction )
{
	bWaitForCallback = false;
	bMountSuccessful = bSuccess;
}

//---------------------------------------------------------
//	FriendlyInTheWay
//---------------------------------------------------------
function bool FriendlyInTheWay( optional out gbxPawn BlockingFriendly )
{
	if ( WGPawn.bIgnoreFriendlyFire )
		return false;
	else if ( MyMind.IsFrenzied() )
		return false;
	else
		return Super.FriendlyInTheWay( BlockingFriendly );
}

//---------------------------------------------------------
//	TargetNotViable
//---------------------------------------------------------
function bool TargetNotViable( int Posture, out ETargetFailure FailCode, optional out gbxPawn BlockingFriendly )
{
	if ( TheWeapon != None && !TheWeapon.HasAmmo() )
	{
		LogSelective( "Target not viable (out of ammo)." );
		FailCode = FAIL_OutOfAmmo;
		return true;
	}
	else if ( Target == None || Target.IsDead() )
	{
		LogSelective( "Target "$Target$" not viable (target is None or dead)." );
		FailCode = FAIL_TargetDead;
		return true;
	}
	else if ( FriendlyInTheWay( BlockingFriendly ) )
	{
		LogSelective( "Target "$Target.Name$" not viable (friendly in the way)." );
		FailCode = FAIL_FriendlyInWay;
		return true;
	}
	else if ( !MyMind.CanSeeOrSuppress( Target, SeeLoc, IsHeadShot, SuppressLoc, FailLoc, Posture ) )
	{
		LogSelective( "Target "$Target.Name$" not viable (can't see or suppress from posture "$Posture$")." );
		FailCode = FAIL_NoVantage;
		
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			if ( VSize( FailLoc - WGPawn.Location ) < MyMind.MaxImpactDistance )
				MyMind.AITracker.AddFiringFactor( Firing_ShotBlocked );
			else
				MyMind.AITracker.AddFiringFactor( Firing_CantSeeOrSuppress );
		}
		return true;
	}	
	else
	{
		FailCode = FAIL_None;
		return false;
	}
}

//-----------------------------------------------------
//	TargetNotViableFromLocation
//-----------------------------------------------------
function bool TargetNotViableFromLocation( Vector FromLocation, int Posture, out ETargetFailure FailCode, optional out gbxPawn BlockingFriendly )
{
	//log( self$ " FiringCInfantry::TargetNotViableFromLocation() FromLocation="$FromLocation$" Target "$Target.Name, 'MP' );
	
	if ( TheWeapon != None && !TheWeapon.HasAmmo() )
	{			
		LogSelective( "Target "$Target.Name$" not viable [from location] (out of ammo)." );
		FailCode = FAIL_OutOfAmmo;
		return true;
	}
	else if ( Target == None || Target.IsDead() )
	{
		LogSelective( "Target "$Target.Name$" not viable [from location] (target is None or dead)." );
		FailCode = FAIL_TargetDead;
		return true;
	}
	else if ( FriendlyInTheWayFromLocation( FromLocation, BlockingFriendly ) )
	{
		LogSelective( "Target "$Target.Name$" not viable [from location] (friendly in the way)." );
		FailCode = FAIL_FriendlyInWay;
		return true;
	}
	else if ( !MyMind.CanSeeOrSuppressFromPoint( Target, FromLocation, SeeLoc, IsHeadShot, SuppressLoc, FailLoc, Posture ) )
	{
		LogSelective( "Target "$Target.Name$" not viable [from location] (can't see or suppress)." );
		FailCode = FAIL_NoVantage;
	
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			if ( VSize( FailLoc - WGPawn.Location ) >= MyMind.MaxImpactDistance )
				MyMind.AITracker.AddFiringFactor( Firing_ShotBlocked );
			else
				MyMind.AITracker.AddFiringFactor( Firing_CantSeeOrSuppress );
		}
		
		//log( self$ " FiringCInfantry::TargetNotViableFromLocation() FailCode = FAIL_NoVantage", 'MP' );

		return true;
	}		
	else
	{
		//log( self$ " FiringCInfantry::TargetNotViableFromLocation() Target "$Target.Name$" is viable.", 'MP' );
		FailCode = FAIL_None;
		return false;
	}
}

//---------------------------------------------------------
//	VantagePointStolen
//---------------------------------------------------------
event VantagePointStolen(ActorLite NavPoint)
{
}

//-----------------------------------------------------
//	GrenadesOKAtThisRange - called internally
//-----------------------------------------------------
function bool GrenadesOKAtThisRange( float DistToTarget )
{
	return MyMind.GrenadesOKAtThisRange( DistToTarget );
}

//-----------------------------------------------------
//	GrenadesAllowedAgainstTarget - called by GrenadeFiringController
//-----------------------------------------------------
function bool GrenadesAllowedAgainstTarget( gbxPawn aTarget )
{
	local bool bResult;

	// US grenade-throwers only: Only throw grenades at targeted units' members.
	if ( Level.Game.IsPawnOnSameTeamAsPlayer(WGPawn) )
	{
		bResult = WGPawn.MyUnit != None && WGPawn.MyUnit.AssignedTargetUnit != None && WGPawn.MyUnit.AssignedTargetUnit == aTarget.MyUnit;
		LogSelective( "GrenadesAllowedAgainstTarget(): "$bResult$" ; MyUnit: "$WGPawn.MyUnit$" ; AssignedTargetUnit: "$WGPawn.MyUnit.AssignedTargetUnit$" ; aTarget: "$aTarget.Name$" ; aTarget.MyUnit: "$aTarget.MyUnit);
		
		return bResult;
	}
	else
	{
		return true;
	}
}

//-----------------------------------------------------
//	CanThrowGrenade - called internally
//-----------------------------------------------------
function bool CanThrowGrenade( float DistToTarget )
{
	local bool bGrenadeRangeOK, bWantsToThrow;

	// Don't throw grenades while actually rushing the enemy.
	if ( GrenadeFireCtrl == None || MyMind.IsAssaulting() )
	{
		return false;
	}

	bGrenadeRangeOK = GrenadesOKAtThisRange( DistToTarget );
	bWantsToThrow = GrenadeFireCtrl.WantsToThrowGrenade( GrenadeIndex );
	
	LogSelective( "CanThrowGrenade() [global]: GrenadesOKAtThisRange("$DistToTarget$") : "$bGrenadeRangeOK$" ; WantsToThrow: "$bWantsToThrow );
	return bGrenadeRangeOK && bWantsToThrow;
}

//---------------------------------------------------------
//	NotifyTakeHit
//---------------------------------------------------------
function SpeakThrowingGrenade()
{
	local Pawn PlayerPawn;
	PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
	Level.TheAISpeechManager.PlaySpeech( 
		WGPawn, 
		PlayerPawn,
		'ThrowingGrenade',
		'ThrowingGrenade',
		,
		0.0, 
		WGPawn.MyUnit, 
		1.0, 
		1.0 
	);
}

//---------------------------------------------------------
//	NotifyTakeHit
//---------------------------------------------------------
function NotifyTakeHit( Pawn InstigatedBy, Vector HitLocation )
{
	// Don't do anything special in this state.
}

//---------------------------------------------------------
//	NotifyTargeting
//---------------------------------------------------------
function NotifyTargeting()
{
	Super.NotifyTargeting();
	
	if ( GrenadeFireCtrl != None )
	{
		GrenadeFireCtrl.NotifyTargeting();
	}
}

//-----------------------------------------------------
//	CanFireWeapon
//-----------------------------------------------------
function bool CanFireWeapon()
{
	return WGPawn.CanFireWeapon();
}

//---------------------------------------------------------
//	DetermineBurstCount
//---------------------------------------------------------
function int DetermineBurstCount()
{
	// TBD: Add logic for Opportunistic Burst that returns the maximum possible 
	// burst size for this weapon.
	local int Min, Max;

	if ( TheWeapon == None )
		return 0;

	// When being assaulted, don't shoot much at all.
	if( MyMind.IsTerrified() )
	{
		TheWeapon.GetBestBurstCount( SL_SUPPRESSED, Min, Max );
	}
	else
	{
		if ( bPermittedToOpBurst )
			TheWeapon.GetOpBurstCount( Min, Max );
		else
		if ( bIsFrenzied )
			TheWeapon.GetBestBurstCount( SL_UNSUPPRESSED, Min, Max );
		else
			TheWeapon.GetBestBurstCount( MyMind.GetSuppressionLevel(), Min, Max );
	}

	return Rand( Max - Min + 1 ) + Min;
}

//---------------------------------------------------------
//	GetCurrentPosture
//---------------------------------------------------------
function int GetCurrentPosture()
{
	if ( WGPawn.bIsProne )
		return 0;
	else if ( WGPawn.bIsCrouched )
		return 1;
	else
		return 2;
}

//---------------------------------------------------------
//	GrenadeTossCallBack
//---------------------------------------------------------
function GrenadeTossCallBack()
{
	if ( GrenadeFireCtrl != None )
	{
		GrenadeFireCtrl.GrenadeTossCallBack();
	}
}

//---------------------------------------------------------
//	GrenadeTossFromGroundCallBack
//---------------------------------------------------------
function GrenadeTossFromGroundCallBack()
{
	if ( GrenadeFireCtrl != None )
	{
		GrenadeFireCtrl.GrenadeTossFromGroundCallBack();
	}
}

//---------------------------------------------------------
//	RefreshTarget
//---------------------------------------------------------
function RefreshTarget( Pawn tPawn, float tPriority )
{
	if ( GrenadeFireCtrl != None )
	{
		GrenadeFireCtrl.RefreshTarget( gbxPawn(tPawn), tPriority );
	}
}

//---------------------------------------------------------
//	NotifySuppressed
//---------------------------------------------------------
function NotifySuppressed() 
{
	// Overridden versions in state code should do additional actions.
	//CurSuppression = SL_SUPPRESSED;
}

//---------------------------------------------------------
//	NotifyRally
//---------------------------------------------------------
function NotifyRally()
{
	// Overridden versions in state code should do additional actions.
	//CurSuppression = SL_UNSUPPRESSED;
}

//---------------------------------------------------------
//	Think
//---------------------------------------------------------
function Think()
{
	// Update the frustration level, if it's time
	if( Target != None && Level.TimeSeconds - NewTargetTimeStamp > FrustrationBegin )
	{
		FrustrationLevel = FMin( 1.0, FrustrationLevel + FrustrationRate * MyMind.TimerInterval );
	}

	if ( GrenadeFireCtrl != None )
	{
		GrenadeFireCtrl.Think();
	}
}

function bool IsNearCoverPoint() { return false; }
function bool IsAtVantagePoint() { return false; }

//---------------------------------------------------------
//	SendOpBurstMessage
//---------------------------------------------------------
function SendOpBurstMessage()
{
	MyMind.NotifyUnitOfOpBurst();
}

//---------------------------------------------------------
//	StartMelee
//---------------------------------------------------------
function StartMelee()
{
	GotoState( 'Melee' );
}

//---------------------------------------------------------
//	StopMelee
//---------------------------------------------------------
function StopMelee() 
{
	GotoState( 'Exposed' );
}

function bool OKToControlFacingPolicy() { return true; }

//=========================================================
//	State Exposed
//=========================================================
// The pawn is in this state whenever he is not firing from cover.  The logic is simple:
// face your enemy, aim at him, and fire a burst.  Do not pause at all between bursts unless you're
// firing automatic weapons.
//
state Exposed
{
	//---------------------------------------------------------
	//	BeginState (Exposed)
	//---------------------------------------------------------
	function BeginState()
	{
		LogSelective( "BeginState." );

		if ( TheWeapon != None && TheWeapon.FireMode[0] != None )
		{
			if ( bGoingToAssault || bIsFrenzied )
			{
				TheWeapon.StartBerserk();
			}
			else
			{
				TheWeapon.StartOpBurst();
			}
		}

		WGPawn.BreakOutOfHunker();
		WGPawn.StopFiringWeapon();
		WGPawn.SetUsingCrouchedCover( false );	// Unset in case firing-from-cover logic left on.
	}

	//---------------------------------------------------------
	//	EndState (Exposed)
	//---------------------------------------------------------
	function EndState()
	{
		LogSelective( "EndState." );
		if ( !bGoingToAssault && TheWeapon != None && TheWeapon.FireMode[0] != None )
			TheWeapon.StopBerserk();

		bLockFacingPolicy = false;
	}

	//---------------------------------------------------------
	//	Timer (Exposed)
	//---------------------------------------------------------
	function Timer()
	{
		TurnOffTimer();
	}

	//---------------------------------------------------------
	//	NotifySuppressed (Exposed)
	//---------------------------------------------------------
	function NotifySuppressed()
	{
		Global.NotifySuppressed();
		TurnOffTimer();
		WGPawn.StopFiringWeapon();
	}

	//---------------------------------------------------------
	//	NotifyRally (Exposed)
	//---------------------------------------------------------
	function NotifyRally()
	{
		Global.NotifyRally();
		TurnOffTimer();
	}	

	//---------------------------------------------------------
	//	TargetingFailed (Exposed)
	//---------------------------------------------------------
	function bool TargetingFailed()
	{
		if( TargetNotViable( GetCurrentPosture(), TargetFailureCode, BlockingFriendly ) )
		{
			// Was the shot blocked from a crouched posture?  If so, try it from the standing posture?
			if ( GetCurrentPosture() == 1 && ( TargetFailureCode == FAIL_MuzzleBlocked || TargetFailureCode == FAIL_NoVantage ) )
			{
				if ( TargetNotViable( 2, TargetFailureCode, BlockingFriendly ) )
				{
					// Blocked even from a standing posture.
					return true;
				}
				else
				{
					// We DO have a shot if we stand up.  Do it.
					MyMind.RequestPawnToStand();
					return false;
				}
			}
			else
			{
				// Either we're standing or targeting failed for some reason other than the shot was blocked.
				return true;
			}
		}
	}

	//---------------------------------------------------------
	//	OKToControlFacingPolicy (Exposed)
	//---------------------------------------------------------
	function bool OKToControlFacingPolicy() 
	{ 
		// The Mind can do whatever he wants as long as the FC hasn't locked the facing policy.
		return !bLockFacingPolicy;
	}

//-----------------------------------------
Begin:		// ( state Exposed )
//-----------------------------------------
	StateInfoLabel='Begin_Exposed';

	/////////// GBX:naj - This hack fixes problem where wall-climbing (initiated from NavigationController) interferes with FC's one-off timers.
	/////////// (See bug 11614.)
	if ( bSuspendForWallClimb )
	{
		Sleep( 0.25 );		
		TurnOffTimer();
		Goto( 'Begin' );
	}
	//////////

	// First, test if this is an emergency that doesn't allow for the luxury of reloading.
	if ( MyMind.ShouldMelee() )
	{
		Sleep( 0.25 );
		Goto( 'Begin' );	// Spin your wheels until the Mind switches states for us.
	}
	
	bLockFacingPolicy = false;	// Allow the Mind to set the facing policy as he wills--for now.

	if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
	{
		MyMind.AITracker.StartNewFiringCycle( true );
	}
	
	if ( TheWeapon == None )
	{
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	// Do we need to reload?
	if ( TheWeapon.NeedsToReload() )
	{		
		// Crouch down first if not moving.
		if ( !MyMind.IsNavigating() && !WGPawn.bIsCrouched )
		{
			MyMind.RequestPawnToCrouch();
			while( WGPawn.IsTransitioning() )
				Sleep( 0.1 );		
		}

		TheWeapon.EnableReload();

		while( TheWeapon.IsReloading() )
			Sleep( 0.1 );
	}

	if ( !CanFireWeapon() )
	{
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	StateInfoLabel='Exposed_2';

    // Verify that a target exists.
	if ( Target == None || Target.IsDead() )
	{
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			MyMind.AITracker.AddFiringFactor( Firing_TargetDead );
		}
						
		Goto( 'BackToBegin' );
	}

	// Update our knowledge about the target's location.
	UpdateTargetKnownLocation();

	// Before going further, check if the Grenade Firing Controller wants us to
	// lob a grenade.
	if ( CanThrowGrenade( VSize( TargetLastKnownLoc - WGPawn.Location ) ) )
	{		
		// Stop moving if you're going to throw a grenade.
		NavController.StopManeuvering();
		GotoState( 'ThrowingGrenade' );		
	}
	else if ( bGoingToAssault )
	{
		MyMind.ReportThrowingGrenade( false );
	}

	// No firing allowed while sprinting.
	if ( WGPawn.bIsSprinting )
	{
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	WGPawn.SetWeaponAimedState( WAS_Sighted );
		
	LogSelective( "Checking for opburst..." );
	if ( CheckForOpBurst() && !MyMind.HasFreeOpBurst() )	// Don't send a message if the Unit already knows about it.
	{
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			MyMind.AITracker.AddFiringFactor( Firing_OpBurst );
		}
		// TBD: Notify teammates that I'm firing an op-burst.
		SendOpBurstMessage();
	}

	LogSelective( "Determing target viability of "$Target.Name$"..." );
	if ( TargetingFailed() )
	{
		LogSelective( "Targeting failed for "$Target.Name$"." );
		NotifyTargetFailureMind( TargetFailureCode, BlockingFriendly );

		if ( WGPawn.IsWeaponFiring() )
			WGPawn.StopFiringWeapon();
		StateInfoLabel='Target_Not_Viable';
		
		Goto( 'BackToBegin' );
	}

	bLockFacingPolicy = true;	// Don't allow the Mind to change the facing policy while FC is trying to shoot.
	MyMind.RequestFacingPolicy( FACE_Enemy );

	MyMind.SetAimingAtTarget( Target );
	
	StateInfoLabel='Trying_To_Aim';
	LogSelective( "Trying to aim..." );

	// Don't spend more than 4 seconds aiming at the target.
	/*
	SetOneOffTimer( 4.0 );
	while( !WGPawn.IsAimingAtTarget() && bWaitForTimer )
	{
		Sleep(0.3);
	}
	*/

	StateInfoLabel='Trying_To_Aim_2';

	// Determine the burst length based on the current suppression level of this pawn's unit.
	BurstCount = DetermineBurstCount();

	if ( true/*bIsFrenzied*/ || WGPawn.IsAimingAtTarget() )
	{
		StateInfoLabel='WaitingForBurst';
		LogSelective( "Targeting succeeded, firing at "$Target.Name$"..." );

		if ( BurstCount > 0 )
		{
			MyMind.NotifyPreparingToFire( true, Target );

			TheWeapon.DisableReload();	// Disable reload because when the clip runs out, we want the pawn to crouch first before reloading.
			FireBurstWithTimer();
			while ( IsWeaponFiring() )
				Sleep( 0.1 );

			WGPawn.StopFiringWeapon();

			MyMind.NotifyPreparingToFire( false );
		}

		StateInfoLabel='BurstFinished';
	}
	else
	{
		//log("NAJ**** Pawn is not aiming at target.", 'naj');
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			MyMind.AITracker.AddFiringFactor( Firing_CantAim );
		}
	}	


//-----------------------------------------
BackToBegin:
//-----------------------------------------
	PauseTime = GetPauseTime();
	SetOneOffTimer( PauseTime );
	while( bWaitForTimer && !bSuspendForWallClimb )
		Sleep(0.2);

	Sleep( 0.1 );

	Goto( 'Begin' );
}

//=========================================================
//	State ThrowingGrenade
//=========================================================
state ThrowingGrenade
{
	//---------------------------------------------------------
	//	BeginState
	//---------------------------------------------------------
	function BeginState()
	{
		WGPawn.StopFiringWeapon();
		WGPawn.StartGoingToStand();
	}
	
	//---------------------------------------------------------
	//	IsOKToChangePawnPosture
	//---------------------------------------------------------
	function bool IsOKToChangePawnPosture()
	{
		return false;	// Hey Mind, don't make me crouch when I'm trying to stand!
	}

//-----------------------------------------
Begin:	// State ThrowingGrenade
//-----------------------------------------
	
	StateInfoLabel='Standing_Up';

	DontInterruptMe();

	while( WGPawn.IsTransitioning() )
		Sleep( 0.1 );

	StateInfoLabel='Throwing_Grenade';

	if ( GrenadeFireCtrl.AttackTargetIndex( GrenadeIndex ) )
	{
		if ( bGoingToAssault )
		{
			MyMind.ReportThrowingGrenade( true );
		}

		// Announce to the world that you're lobbing a grenade.
		SpeakThrowingGrenade();

		// Stand still until the grenade has been thrown.
		while( GrenadeFireCtrl.bAttackPending )
			Sleep( 0.1 );		
	}	

	OKToInterruptMe();
	GotoState( 'Exposed' );
}

function NotifyMeleeAnimFinished() {}
function DoMeleeLunge() {}

//=========================================================
//	State Melee
//=========================================================
state Melee
{
	//---------------------------------------------------------
	//	BeginState (Melee)
	//---------------------------------------------------------
	function BeginState()
	{	
		LogSelective( "BeginState." );
		SetFrenzied( true );
		MyMind.SetAimingAtTarget( None );
		TheWeapon.DisableReload();
		PawnMeleeLocation = Vect(0,0,0);
	}

	//---------------------------------------------------------
	//	EndState (Melee)
	//---------------------------------------------------------
	function EndState()
	{
		LogSelective( "EndState." );
		
		TheWeapon.EnableReload();

		// GBX:PAD: Make sure the pawn isn't dying while in melee.  If so, we don't want to zero out the velocity
		// since it causes issues with Karma.
		if (!WGPawn.IsDead())
		{
			WGPawn.Velocity = vect(0,0,0);
		}

		if ( WGPawn.MyUnit != None )
		{
			WGPawn.MyUnit.StopMeleeTarget( WGPawn );
		}
	}

	//---------------------------------------------------------
	//	CanChargeEnemy (Melee)
	//---------------------------------------------------------
	// Logic: Pawn must be within a certain distance and facing the target
	// to do a melee charge.
	function bool CanChargeEnemy( out byte bTraceBlocked ) 
	{
		local float DistToTarget;
		local Vector Vect1, Vect2, HitLoc, HitNorm;
		local Actor HitActor;
		local bool bResult;

		DistToTarget = VSize( Target.Location - WGPawn.Location );
		
		Vect1 = Vector( WGPawn.Rotation );
		Vect1.Z = 0;
		Vect1 = Normal( Vect1 );
		Vect2 = Target.Location - WGPawn.Location;
		Vect2.Z = 0;
		Vect2 = Normal( Vect2 );
		
		// Do a last-minute linetrace to make sure there's no geometry between me and him.
		bTraceBlocked = 0;
		HitActor = Trace( HitLoc, HitNorm, Target.Location, WGPawn.Location,, MeleeTraceExtent );

		if ( HitActor == None || HitActor == Target || HitActor == WGPawn )
		{
			bResult = ( DistToTarget <= MeleeStrikeDist && ( Vect1 dot Vect2 >= MeleeFacingDot ) );
		}
		else
		{
			bTraceBlocked = 1;
		}

		LogSelective( "CanChargeEnemy: "$bResult$" ; trace blocked: "$bTraceBlocked );

		return bResult;
	}

	//---------------------------------------------------------
	//	DoMeleeLunge (Melee)
	//---------------------------------------------------------
	function DoMeleeLunge() 
	{
		local float DistToTarget;
		local Vector NewVelo;

		DistToTarget = VSize( Target.Location - WGPawn.Location );
		if ( DistToTarget >= MeleeRootMotionDist )
		{
			NewVelo = MeleeChargeSpeed * Normal( Target.Location - WGPawn.Location );
			NewVelo.Z = 200.0;
			WGPawn.AddVelocity( NewVelo );
		}
	}

	//---------------------------------------------------------
	//	ChargeEnemy (Melee)
	//---------------------------------------------------------
	function ChargeEnemy() 
	{
		local Pawn PlayerPawn;
		LogSelective( "ChargeEnemy." );

		NavController.StopManeuvering();
		WGPawn.ResetLookAtImmediate( true, true, true );
		WGPawn.SetRotation( Rotator( Target.Location - WGPawn.Location ) );						

		bWaitForCallback = true;

		PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
		Level.TheAISpeechManager.PlaySpeech(
			WGPawn,
			PlayerPawn,
			'Melee',
			,
			,
			0.0,
			Target,
			8.0,
			5.0
		);

		WGPawn.PlayMelee( 0 );
	}
	
	//---------------------------------------------------------
	//	CanShootEnemy (Melee)
	//---------------------------------------------------------
	function bool CanShootEnemy()
	{
		local bool bResult;

		// Certain weapons (e.g. K98) are way too slow to shoot at all when this close to the enemy.
		bResult = ( TheWeapon.HasAmmo() && TheWeapon.CanShootDuringMelee() );

		LogSelective( "CanShootEnemy: "$bResult );
		return bResult;
	}

	//---------------------------------------------------------
	//	NotifyMeleeAnimFinished (Melee)
	//---------------------------------------------------------
	function NotifyMeleeAnimFinished() 
	{
		local WargamePawn aPawn;
		
		bWaitForCallback = false;

		// GBX:PAD: Make sure this guy is still alive since otherwise it resets the velocity down to 0 and will kill
		// the ragdoll physics.
		if (!WGPawn.IsDead())
		{
			WGPawn.SetRotation( Rotator( Target.Location - WGPawn.Location ) );

			foreach WGPawn.TouchingActors( class'WargamePawn', aPawn )
			{
				if ( aPawn == Target )
				{
					NavController.ManeuverToVector( WGPawn.Location + 100.0 * Normal( WGPawn.Location - Target.Location ) );
					return;
				}
			}

			NavController.StopManeuvering();
			WGPawn.Velocity = Vect( 0,0,0 );
		}
	}

	//---------------------------------------------------------
	//	FriendlyBlockingMelee (Melee)
	//---------------------------------------------------------
	function bool FriendlyBlockingMelee( out gbxPawn BlockingFriendly )
	{
		local Vector EndTrace, ChargeVector, ToFriendly;
		local gbxPawn OneFriendly;
		local int index;
		local float Dist, DistToTarget, DotVal;

		EndTrace = Target.Location;

		ChargeVector = EndTrace - WGPawn.Location;
		DistToTarget = VSizeIgnoreZ( ChargeVector );
		ChargeVector.Z = 0;
		ChargeVector = Normal( ChargeVector );

		// Compare the dot-product of the melee charge direction with a vector to each
		// friendly in the map.  If the dot-product is sufficiently large ( near 1.0 ),
		// and the friendly is closer to us than the target is, this means a 
		// friendly is blocking our charge path.
		if ((WGPawn.MyUnit != None) && (WGPawn.MyUnit.IsA('MultiplayerUnit')))
		{
			index = WGPawn.GetNextTeammateByTeam( MultiplayerUnit(WGPawn.MyUnit).Team, 0, OneFriendly );
		}
		else
		{
			index = WGPawn.GetNextTeammate( 0, OneFriendly );
		}

		while( index != -1 )
		{
			if ( OneFriendly != WGPawn && !OneFriendly.IsDead() )
			{
				Dist = VSizeIgnoreZ( OneFriendly.Location - WGPawn.Location );

				//if ( Dist < ( DistToTarget + 75.0 ) )
				if ( Dist < DistToTarget + 75.0 )
				{
					ToFriendly = OneFriendly.Location - WGPawn.Location;
					ToFriendly.Z = 0;
					ToFriendly = Normal( ToFriendly );

					DotVal = ToFriendly dot ChargeVector;
					if ( DotVal >= MeleeFriendlyFireDot )
					{
						BlockingFriendly = WargamePawn( OneFriendly );
						LogSelective( "FriendlyBlockingMelee: true; "$BlockingFriendly.Name );
						return true;
					}					
				}
			}

			if ((WGPawn.MyUnit != None) && (WGPawn.MyUnit.IsA('MultiplayerUnit')))
			{
				index = WGPawn.GetNextTeammateByTeam( MultiplayerUnit(WGPawn.MyUnit).Team, index, OneFriendly );
			}
			else
			{
				index = WGPawn.GetNextTeammate( index, OneFriendly );
			}
		}

		BlockingFriendly = None;

		LogSelective( "FriendlyBlockingMelee: false." );
		return false;
	}	


//-----------------------------------------
Begin:	// State Melee
//-----------------------------------------

	// Look your enemy right in the eyes.
	WGPawn.SetLookAtPoint( Target.Location + Target.EyePosition() + MeleeEyesOffset, true, true );

	LogSelective( "Checking for friendlies blocking melee..." );

	if ( FriendlyBlockingMelee( BlockingFriendly ) )
	{
		TargetFailureCode = FAIL_FriendlyInWay;
		NotifyTargetFailureMind( TargetFailureCode, BlockingFriendly );
		Sleep( 0.1 );
		Goto( 'Begin' );
	}	

	// Check if we can claim this enemy as a melee target.
	if ( WGPawn.MyUnit != None && WGPawn.MyUnit.RequestMeleeTarget( WGPawn, Target ) )
	{
		if ( CanChargeEnemy( bMeleeTraceBlocked ) )
		{
			ChargeEnemy();
			
			while( bWaitForCallback )
				Sleep( 0.1 );		
		}	
		else if ( bMeleeTraceBlocked == 0 && VSize( WGPawn.Location - PawnMeleeLocation ) > 0.000001f )
		{
			// Not close enough to charge yet.  Move straight for your target.
			LogSelective( "Maneuvering directly toward target..." );
			NavController.ManeuverToVector( Target.Location + 100.0 * Normal( WGPawn.Location - Target.Location ) );
			
			PawnMeleeLocation = WGPawn.Location;
			Sleep( 0.2 );
			Goto( 'Begin' );
		}
		else
		{
			TargetFailureCode = FAIL_CantMelee;
			NotifyTargetFailureMind( TargetFailureCode );
			Sleep( 0.1 );
			// Mind should have yanked us out of this state by now.
		}
	}	
	else
	{
		TargetFailureCode = FAIL_CantClaimMelee;
		NotifyTargetFailureMind( TargetFailureCode );
		Sleep( 0.1 );
		// Mind should have yanked us out of this state by now.
	}
	
	Sleep( 0.1 );
	Goto( 'Begin' );
}

function SetFacingDirection( optional bool bAboutToFire ) {}

//=========================================================
//	State FFCBase
//=========================================================
// This state is a container for functions common to the family
// of FiringFromCover(tm) states, otherwise known as FFC.
//
state FFCBase
{
	//---------------------------------------------------------
	//	BeginState (FFCBase)
	//---------------------------------------------------------
	function BeginState()
	{
		LogSelective( "BeginState()" );
		bWaitForCallback = false;
		TurnOffTimer();
	}

	//---------------------------------------------------------
	//	EndState (FFCBase)
	//---------------------------------------------------------
	function EndState()
	{
		LogSelective( "EndState()" );
		bWaitForCallback = false;
		TurnOffTimer();
		WGPawn.StopFiringWeapon();
	}	

	//---------------------------------------------------------
	//	IsFiringFromCover (FFCBase)
	//---------------------------------------------------------
	function bool IsFiringFromCover() 
	{ 
		return true; 
	}

	//---------------------------------------------------------
	//	CheckPendingState (FFCBase)
	//---------------------------------------------------------
	// Check to see if a pending-state was set while we were locked.
	// If that state is one of the FFC family of states, just go directly
	// to it.  If that state is outside of the FFC family, it will
	// be handled by CheckShouldLeaveFFC().
	//
	function CheckPendingState() 
	{
		local Name TempState;

		if ( PendingStateChange != '' && PendingStateChange != 'Exposed' )
		{
			LogSelective( "CheckPendingState: Going to pending state "$PendingStateChange );
			TempState = PendingStateChange;
			PendingStateChange = '';
			GotoState( TempState );		// Warning: don't put any code after this GotoState().
		}
	}

	//---------------------------------------------------------
	//	CheckShouldLeaveFFC (FFCBase)
	//---------------------------------------------------------
	function CheckShouldLeaveFFC()
	{
		// ASSUMPTION: bDontInterruptMe is false.

		if ( PendingStateChange != '' )
		{
			LogSelective( "CheckShouldLeaveFFC(): A Pending State awaits us: "$PendingStateChange );
			GotoState( 'LeavingFFC' );
		}		
	}

	//-----------------------------------------------------
	//	IsAtLowCover (FFCBase)
	//-----------------------------------------------------
	function bool IsAtLowCover()
	{
		local bool bResult;		

		if ( Threat == None )
		{
			bResult =	MyMind.HasAnyLowCover( WGPawn.MyClaimedNavPoint ) &&
						!MyMind.HasAnyCrouchedCover( WGPawn.MyClaimedNavPoint );
		}
		else if ( WGPawn.MyClaimedNavPoint.bIsNavigationPoint )
		{
			bResult =	( NavigationPoint( WGPawn.MyClaimedNavPoint ).ProvidesCoverFrom( Threat.Location, 0 ) && 
						 !NavigationPoint( WGPawn.MyClaimedNavPoint ).ProvidesCoverFrom( Threat.Location, 1 ) );
		}
		else if ( WGPawn.MyClaimedNavPoint.bIsNavigationPointLite )
		{
			bResult =	( NavigationPointLite( WGPawn.MyClaimedNavPoint ).ProvidesCoverFrom( Threat.Location, 0 ) && 
						 !NavigationPointLite( WGPawn.MyClaimedNavPoint ).ProvidesCoverFrom( Threat.Location, 1 ) );
		}

		LogSelective( "IsAtLowCover(): "$bResult );
		return bResult;
	}

	//---------------------------------------------------------
	//	VantageNoLongerValid (FFCBase)
	//---------------------------------------------------------
	// Called by outsiders (Mind, namely).
	function bool VantageNoLongerValid()
	{		
		// This point is bad for vantage if the target is behind you.
		// (unless you are standing with your back to a full-height wall.
		local bool bResult;
		local Vector ToTargetVect, WallFacingVect;
		
		if ( WGPawn.m_bStandingBackToWall )
		{
			LogSelective( "VantageNoLongerValid: Pawn is standing with back to a wall, so he really *has* no vantage, does he?" );
			return false;	// Standing with back to full-height wall.
		}

		if ( WGPawn == None || Target == None )
		{
			return false;
		}
		
		// Target must be visible for us to comment on whether vantage is valid.
		if ( MyMind.GetTargetExposure( Target ) < 0.0001f )
		{
			return false;
		}
		
		UpdateTargetKnownLocation();

		ToTargetVect = Normal( TargetLastKnownLoc - WGPawn.Location );
		if ( !MyMind.GetWallFacingVector( false, true, WallFacingVect ) )
			WallFacingVect = Vector( WGPawn.Rotation );

		bResult = ( ToTargetVect dot WallFacingVect <= 0 );

		if ( bResult )
		{
			LogSelective( "VantageNoLongerValid: true for Target "$Target.Name );
		}

		return bResult;
	}

	//---------------------------------------------------------
	//	Tick (FFCBase)
	//---------------------------------------------------------
	function Tick( float DeltaTime )
	{
		Super.Tick( DeltaTime );

		LerpLocation( DeltaTime );

		if ( Level.TimeSeconds >= NextCheckLeaveFFCTime )
		{			
			NextCheckLeaveFFCTime = Level.TimeSeconds + CheckLeaveFFCInterval;
			if ( !bDontInterruptMe )
				CheckShouldLeaveFFC();
		}		
	}

	//---------------------------------------------------------
	//	Timer (FFCBase)
	//---------------------------------------------------------
	function Timer()
	{
		TurnOffTimer();
	}

	//---------------------------------------------------------
	//	DontInterruptMe (FFCBase)
	//---------------------------------------------------------
	function DontInterruptMe()
	{
		bDontInterruptMe = true;
	}

	//---------------------------------------------------------
	//	OKToInterruptMe (FFCBase)
	//---------------------------------------------------------
	function OKToInterruptMe()
	{
		LogSelective( "OKToInterruptMe()." );
		bDontInterruptMe = false;
		CheckPendingState();
		CheckShouldLeaveFFC();
	}

	//---------------------------------------------------------
	//	NotifySuppressed (FFCBase)
	//---------------------------------------------------------
	function NotifySuppressed()
	{
		Global.NotifySuppressed();
		WGPawn.StopFiringWeapon();
		TurnOffTimer();
	}

	//---------------------------------------------------------
	//	NotifyRally (FFCBase)
	//---------------------------------------------------------
	function NotifyRally()
	{
		Global.NotifyRally();
		TurnOffTimer();		
	}

	//---------------------------------------------------------
	//	CanCornerLook (FFCBase)
	//---------------------------------------------------------
	function bool CanCornerLook( out ECornerDir Direction )
	{
		// Don't peek unless your back is to the target.
		if ( !WGPawn.MyClaimedNavPoint.IsA( 'CornerPoint' ) || !WGPawn.m_bCornerHunkered )
			return false;

		return true;
	}	

	//---------------------------------------------------------
	//	FaceTowardWalls (FFCBase)
	//---------------------------------------------------------
	function FaceTowardWalls()
	{
		local Rotator NavPointRot;
		local Vector HitNormal, NavPointLoc;
		local NavigationPoint NavPoint;
		local NavigationPointLite NavPointLite;
		local bool bIsDirectional;

		bIsDirectional = false;
		if (WGPawn.MyClaimedNavPoint.bIsNavigationPoint)
		{
			NavPoint = NavigationPoint( WGPawn.MyClaimedNavPoint );
			bIsDirectional = NavPoint.bDirectional;
			NavPointLoc = NavPoint.Location;
			NavPointRot = NavPoint.Rotation;
		}
		else if ( WGPawn.MyClaimedNavPoint.bIsNavigationPointLite )
		{
			NavPointLite = NavigationPointLite( WGPawn.MyClaimedNavPoint );
			NavPointLoc = NavPointLite.Location;
			NavPointRot = NavPointLite.Rotation;
		}

		if ( bIsDirectional )
		{
			HitNormal = Vector( NavPointRot );
			HitNormal.Z = 0;
			HitNormal = Normal( HitNormal );

			MyMind.RequestFacingPolicy( FACE_Vector );
			MyMind.FacingVector = WGPawn.Location + 1000 * -HitNormal;
		}
		else
			MyMind.FaceTowardWalls();
	}

	//---------------------------------------------------------
	//	SetFacingDirection (FFCBase)
	//---------------------------------------------------------
	function SetFacingDirection( optional bool bAboutToFire )
	{
		if ( IsAtLowCover() && Target != None && MyMind.Enemy != None )
		{
			MyMind.RequestFacingPolicy( FACE_Enemy );
		}
		else if ( WGPawn.m_bCornerHunkered || WGPawn.m_bUsingCrouchedCover /*|| IsAtLowCover()*/ )
		{
			if ( bAboutToFire && Target != None && MyMind.Enemy != None )
			{
				MyMind.RequestFacingPolicy( FACE_Enemy );
			}
			else
			{
				FaceTowardWalls();
				if ( (WGPawn != None) && (MyMind.Enemy != None) )
					WGPawn.ResetLookAt( true,true,true );
			}
		}
		else
		if ( !WGPawn.bIsCrouched && !IsAtLowCover() )
		{
			MyMind.FaceAwayFromWalls();
			if ( (WGPawn != None) && (MyMind.Enemy != None) )
			{
				WGPawn.ResetLookAt( true,true,true );
				WGPawn.bDoTorsoTwist = false;
			}
		}
	}

	//---------------------------------------------------------
	//	IsNearCoverPoint (FFCBase)
	//---------------------------------------------------------
	function bool IsNearCoverPoint()
	{
		local Vector CoverLoc;

		if (WGPawn.MyClaimedNavPoint.bIsNavigationPoint)
			CoverLoc = NavigationPoint(WGPawn.MyClaimedNavPoint).Location;
		else if (WGPawn.MyClaimedNavPoint.bIsNavigationPointLite)
			CoverLoc = NavigationPointLite(WGPawn.MyClaimedNavPoint).Location;

		return VSizeIgnoreZ( CoverLoc - WGPawn.Location ) <= DestinationRadius;
	}

	//---------------------------------------------------------
	//	CanPeekAboveWall (FFCBase)
	//---------------------------------------------------------
	function bool CanPeekAboveWall()
	{
		local bool bProvidesStandingCover, bProvidesCrouchedCover;

		bProvidesStandingCover = false;
		bProvidesCrouchedCover = false;

		if ( Threat == None )
		{
			bProvidesStandingCover = MyMind.HasAnyStandingCover( WGPawn.MyClaimedNavPoint );
			bProvidesCrouchedCover = MyMind.HasAnyCrouchedCover( WGPawn.MyClaimedNavPoint );
		}
		else if (WGPawn.MyClaimedNavPoint.bIsNavigationPoint)
		{
			bProvidesStandingCover = NavigationPoint(WGPawn.MyClaimedNavPoint).ProvidesCoverFrom( Threat.Location, 2 );
			bProvidesCrouchedCover = NavigationPoint(WGPawn.MyClaimedNavPoint).ProvidesCoverFrom( Threat.Location, 1 );
		}
		else if (WGPawn.MyClaimedNavPoint.bIsNavigationPointLite)
		{
			bProvidesStandingCover = NavigationPointLite(WGPawn.MyClaimedNavPoint).ProvidesCoverFrom( Threat.Location, 2 );
			bProvidesCrouchedCover = NavigationPointLite(WGPawn.MyClaimedNavPoint).ProvidesCoverFrom( Threat.Location, 1 );
		}

		if ( bProvidesCrouchedCover && !bProvidesStandingCover && !WGPawn.m_bCornerHunkered && WGPawn.bIsCrouched )
			return true;
		else
			return false;
	}

	//---------------------------------------------------------
	//	RequestStopFiringFromCover (FFCBase)
	//---------------------------------------------------------
	function RequestStopFiringFromCover( optional bool bForGesture ) 
	{
		PendingStateChange = 'Exposed';
		LogSelective( "RequestStopFiringFromCover(). PendingState="$PendingStateChange$" ; bDontInterrupt="$bDontInterruptMe$" ; IsTransitioning()="$WGPawn.IsTransitioning() );
		if ( !bDontInterruptMe && !WGPawn.IsTransitioning() )
		{
			GotoState( 'LeavingFFC' );
		}
	}

	//---------------------------------------------------------
	//	RequestPlayGesture
	//---------------------------------------------------------
	function RequestPlayGesture( Name Gesture )
	{
		if ( Gesture == '' )
		{
			LogSelective( "RequestPlayGesture: Canceled." );
		}
		else
		{
			LogSelective( "RequestPlayGesture: Gesture=="$Gesture );
		}
		PendingGesture = Gesture;
	}
}

//---------------------------------------------------------
//	LerpLocation
//---------------------------------------------------------
function LerpLocation( float DeltaTime )
{
	local Vector TravelVect;	
	local float DistToNode;

	if ( !bLerpLocation || WGPawn.MyClaimedNavPoint == None )
		return;

	TravelVect = GetLocation( WGPawn.MyClaimedNavPoint ) - WGPawn.Location;
	DistToNode = VSize( TravelVect );

	if ( DistToNode <= MyMind.DestinationRadius && !MyMind.IsNavigating() )
	{
		TravelVect.Z = 0;
		WGPawn.SetLocation( WGPawn.Location + DeltaTime * LerpMultiplier * TravelVect );
	}	
}

//=========================================================
//	State FiringFromCover
//=========================================================
state FiringFromCover extends FFCBase
{
	//-----------------------------------------------------
	//	BeginState (FiringFromCover)
	//-----------------------------------------------------
	function BeginState()
	{
		Super.BeginState();

		if ( WGPawn.MyClaimedNavPoint != None && WGPawn.MyClaimedNavPoint.IsA( 'TankCornerPoint' ) )
		{
			bLerpLocation = true;
		}

		bMountSuccessful = false;

		// Turn off head-tracking (ONLY if you currently have an Enemy!!!)
		if ( (WGPawn != None) && (MyMind.Enemy != None) )
			WGPawn.bDoHeadTurn = false;

		if ( MyMind != None )
			MyMind.RequestFacingPolicy( FACE_NoChange );

		// Stop firing any lingering weapon burst, and don't allow reloading until we're ready for it.
		if ( WGPawn != None )
			WGPawn.StopFiringWeapon();
		if ( TheWeapon != None )
			TheWeapon.DisableReload();
	}

	//-----------------------------------------------------
	//	EndState (FiringFromCover)
	//-----------------------------------------------------
	function EndState()
	{
		Super.EndState();
		
		if ( MountCtrl != None )
		{
			MountCtrl.StopMountAction();
		}	
	}	

	//---------------------------------------------------------
	//	DoMountAction (FiringFromCover)
	//---------------------------------------------------------
	function bool DoMountAction()
	{
		// Use the Mount Controller to maneuver the pawn precisely to the cover point,
		// and to play the appropriate mounting animation.			
		local bool bProvidesStandingCover, bProvidesCrouchedCover, bProvidesLowCover;
		local Vector NavPointLoc, WallFacingVect;		
		local CornerPoint Corner;
		local NavigationPoint NavPoint;
		local NavigationPointLite NavPointLite;				
		local Rotator NavRot, WallFacingRot;

		//LogSelective( "DoMountAction: Threat=="$Threat$" ; ClaimedNav=="$WGPawn.MyClaimedNavPoint );

		// The pawn may be standing at a corner point but not actually in combat.  Mount the corner anyway.
		if ( Threat == None )
		{
			if ( WGPawn.MyClaimedNavPoint.IsA( 'CornerPoint' ) )
			{							
				Corner = CornerPoint( WGPawn.MyClaimedNavPoint );
				NavRot = Corner.Rotation;
				NavRot.Pitch = 0;
				if ( Corner.ProvidesCoverFrom( Corner.Location - 500.0*Vector( Corner.Rotation ), 2 ) )
				{
					bWaitForCallback = true;
					MountCtrl.DoMountAction( Mount_MountCornerStanding, WGPawn.MyClaimedNavPoint, true, true, class'FiringControllerCallback', Rotator( Vect(-1,0,0)>>NavRot) );
				}
				else
				{
					bWaitForCallback = true;
					MountCtrl.DoMountAction( Mount_MountCornerCrouched, WGPawn.MyClaimedNavPoint, true, true, class'FiringControllerCallback', Rotator( Vect(-1,0,0)>>NavRot) );
				}
				return true;
			}
			else
			{
				// No threats around, but use cover points anyway.
				bProvidesStandingCover = MyMind.HasAnyStandingCover( WGPawn.MyClaimedNavPoint );
				bProvidesCrouchedCover = MyMind.HasAnyCrouchedCover( WGPawn.MyClaimedNavPoint );
				bProvidesLowCover = MyMind.HasAnyLowCover( WGPawn.MyClaimedNavPoint );
			}
		}
		else
		{
			// Otherwise, the pawn is in combat and is assumed to have a threat.
			if ( WGPawn.MyClaimedNavPoint.bIsNavigationPoint )
			{
				NavPoint = NavigationPoint( WGPawn.MyClaimedNavPoint );
				NavPointLoc = NavPoint.Location;	
				bProvidesStandingCover = NavPoint.ProvidesDoubleCoverFrom( Threat.Location, 2 );
				bProvidesCrouchedCover = NavPoint.ProvidesCoverFrom( Threat.Location, 1 );
				bProvidesLowCover = NavPoint.ProvidesCoverFrom( Threat.Location, 0 );
			}
			else if ( WGPawn.MyClaimedNavPoint.bIsNavigationPointLite )
			{
				NavPointLite = NavigationPointLite( WGPawn.MyClaimedNavPoint );
				NavPointLoc = NavPointLite.Location;
				bProvidesStandingCover = NavPointLite.ProvidesDoubleCoverFrom( Threat.Location, 2 );
				bProvidesCrouchedCover = NavPointLite.ProvidesCoverFrom( Threat.Location, 1 );
				bProvidesLowCover = NavPointLite.ProvidesCoverFrom( Threat.Location, 0 );
			}
		}

		//LogSelective( "DoMountAction: bProvidesStandingCover=="$bProvidesStandingCover$" ; bProvidesCrouchedCover=="$bProvidesCrouchedCover$" ; bProvidesLowCover "$bProvidesLowCover );
		if ( !WGPawn.m_bStandingBackToWall || !IsNearCoverPoint() )
		{			
			// Test 1: Is this a corner point?
			if ( WGPawn.MyClaimedNavPoint.IsA( 'CornerPoint' ) && bProvidesCrouchedCover )
			{
				Corner = CornerPoint( WGPawn.MyClaimedNavPoint );
				NavRot = Corner.Rotation;
				NavRot.Pitch = 0;
				if ( bProvidesStandingCover )
				{
					bWaitForCallback = true;
					MountCtrl.DoMountAction( Mount_MountCornerStanding, WGPawn.MyClaimedNavPoint, true, true, class'FiringControllerCallback', Rotator( Vect(-1,0,0)>>NavRot) );
				}
				else
				{
					bWaitForCallback = true;
					MountCtrl.DoMountAction( Mount_MountCornerCrouched, WGPawn.MyClaimedNavPoint, true, true, class'FiringControllerCallback', Rotator( Vect(-1,0,0)>>NavRot) );
				}
			}
			else
			{
				if ( bProvidesStandingCover )
				{
					//LogSelective( "DoMountAction: Mounting cover standing up." );
					if ( MyMind.GetWallFacingVector( true, false, WallFacingVect ) )
						WallFacingRot = Rotator( WallFacingVect );
					else
						WallFacingRot = WGPawn.Rotation;

					bWaitForCallback = true;										
					MountCtrl.DoMountAction( Mount_MountCoverStanding, WGPawn.MyClaimedNavPoint, true, true, class'FiringControllerCallback', WallFacingRot );
				}
				else if ( bProvidesCrouchedCover )
				{
					//LogSelective( "DoMountAction: Mounting cover crouched." );
					if ( MyMind.GetWallFacingVector( false, true, WallFacingVect ) )
						WallFacingRot = Rotator( WallFacingVect );
					else
						WallFacingRot = WGPawn.Rotation;

					bWaitForCallback = true;
					MountCtrl.DoMountAction( Mount_MountCoverCrouched, WGPawn.MyClaimedNavPoint, true, true, class'FiringControllerCallback', WallFacingRot );
				}
				else	// Low cover
				{
					//LogSelective( "DoMountAction: Mounting low cover." );
					if ( MyMind.GetWallFacingVector( false, true, WallFacingVect ) )
						WallFacingRot = Rotator( WallFacingVect );
					else
						WallFacingRot = WGPawn.Rotation;

					bWaitForCallback = true;
					MountCtrl.DoMountAction( Mount_MountCoverLow, WGPawn.MyClaimedNavPoint, true, false, class'FiringControllerCallback', WallFacingRot );
				}
			}

			return true;
		}
		else
		{
			// Already mounted.
			return false;
		}
	}

	//---------------------------------------------------------
	//	SkipMountAction (FiringFromCover)
	//---------------------------------------------------------
	// Where DoMountAction() gets a pawn into his "hunkered" position, 
	// this function goes straight to the shootin'.
	//
	function bool SkipMountAction( out name NextStateName )
	{
		local ECornerDir LeanDirection;
		local NavigationPoint NavPoint;
		local NavigationPointLite NavPointLite;
		local bool bProvidesStandingCover, bProvidesCrouchedCover, bProvidesLowCover;

		if ( Threat == None )
		{
			bProvidesStandingCover = MyMind.HasAnyStandingCover( WGPawn.MyClaimedNavPoint );
			bProvidesCrouchedCover = MyMind.HasAnyCrouchedCover( WGPawn.MyClaimedNavPoint );
			bProvidesLowCover = MyMind.HasAnyLowCover( WGPawn.MyClaimedNavPoint );
		}
		else if ( WGPawn.MyClaimedNavPoint.bIsNavigationPoint )
		{
			NavPoint = NavigationPoint( WGPawn.MyClaimedNavPoint );
			bProvidesStandingCover = NavPoint.ProvidesCoverFrom( Threat.Location, 2 );
			bProvidesCrouchedCover = NavPoint.ProvidesCoverFrom( Threat.Location, 1 );
			bProvidesLowCover = NavPoint.ProvidesCoverFrom( Threat.Location, 0 );
		}
		else if ( WGPawn.MyClaimedNavPoint.bIsNavigationPointLite )
		{
			NavPointLite = NavigationPointLite( WGPawn.MyClaimedNavPoint );
			bProvidesStandingCover = NavPointLite.ProvidesCoverFrom( Threat.Location, 2 );
			bProvidesCrouchedCover = NavPointLite.ProvidesCoverFrom( Threat.Location, 1 );
			bProvidesLowCover = NavPointLite.ProvidesCoverFrom( Threat.Location, 0 );
		}

		// Test 1: Is this a corner point?
		if ( WGPawn.MyClaimedNavPoint.IsA( 'CornerPoint' ) && bProvidesCrouchedCover )
		{
			if ( CornerPoint( WGPawn.MyClaimedNavPoint ).IsLeftCorner )
				LeanDirection = CDIR_Right;
			else
				LeanDirection = CDIR_Left;		

			if ( bProvidesStandingCover )
			{
				return false;	// Can't skip the mount sequence.
			}
			else
			{
				WGPawn.CompleteCornerMount( LeanDirection, true );
				WGPawn.m_bStandingOverCorner = true;				
				NextStateName = 'FireOverCorner';
			}
		}
		else
		{
			if ( bProvidesStandingCover )
			{
				return false;	// Can't skip the mount sequence.
			}
			else if ( bProvidesCrouchedCover )
			{
				WGPawn.SetUsingCrouchedCover( true, true );
				NextStateName = 'FireOverWall';
			}
			else
			{
				// The low cover mount sequence is so quick, why bother?
				return false;
			}
		}

		// Additional setup code that would've been executed had we traveled through the normal entry sequence.
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			MyMind.AITracker.StartNewFiringCycle();
		}
		MyMind.NotifyPreparingToFire( false );

		if ( WGPawn.bIsCrouched )
			WGPawn.StartGoingToStand();

		SetFacingDirection( true );

		if ( WGPawn.MyClaimedNavPoint != None && WGPawn.MyClaimedNavPoint.IsA( 'TankCornerPoint' ) )
		{
			bLerpLocation = true;
		}

		LogSelective( "SkipMountAction: true." );
		return true;
	}
	
//-----------------------------------------
Begin:		// ( state FiringFromCover )
//-----------------------------------------
		
	if ( bPermittedToOpBurst && SkipMountAction( SkipToStateName ) )
	{		
		GotoState( SkipToStateName, 'ConsiderGesturing' );
	}

	DontInterruptMe();

	if ( DoMountAction() )
	{		
		LogSelective( "Doing mount action..." );
		while( bWaitForCallback )
				Sleep( 0.1 );
		
		OKToInterruptMe();
		if ( bMountSuccessful )
		{
			GotoState( 'HunkeredDown' );
		}
		else
		{
			Sleep( 0.1 );
			Goto( 'Begin' );
		}
	}
	else	
	{
		// Already mounted.
		OKToInterruptMe();
		GotoState( 'HunkeredDown' );
	}
}

//=========================================================
//	State HunkeredDown
//=========================================================
state HunkeredDown extends FFCBase
{	
	//-----------------------------------------------------
	//	BeginState (HunkeredDown)
	//-----------------------------------------------------
	function BeginState()
	{
		Super.BeginState();
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			MyMind.AITracker.StartNewFiringCycle();
		}

		MyMind.NotifyPreparingToFire( false );
	}

	//-----------------------------------------------------
	//	EndState (HunkeredDown)
	//-----------------------------------------------------
	function EndState()
	{
		Super.EndState();
		WGPawn.SetBackToWall( false );
	}

	//-----------------------------------------------------
	//	GetPauseTime (HunkeredDown)
	//-----------------------------------------------------
	function float GetPauseTime()
	{
		local Range PauseRange;

		if ( TheWeapon == None )
		{
			return 0.0;
		}

		if ( Threat == None )
		{
			return RandRange( PauseTime_High_Veteran.Min, PauseTime_High_Veteran.Max );
		}

		if ( bPermittedToOpBurst || IsAtLowCover() )
		{
			return TheWeapon.GetPauseTimeExposed();
		}

		// In single player, the player's teams don't care about suppression but they
		// determine their pause time mainly based on boldness.
		if ( Level.UseMPStyleFatigue() )
		{
			// Multiplayer pawns (U.S. and German)			
			if ( HasTargetOrder() )
				return RandRange( 
					PauseTime_HumanControlledMP_Targeting.Min, 
					PauseTime_HumanControlledMP_Targeting.Max );
			else
				return RandRange( 
					PauseTime_HumanControlledMP.Min, 
					PauseTime_HumanControlledMP.Max );

		}
		else if( !Level.UseMPStyleFatigue() && Level.Game.IsPawnOnSameTeamAsPlayer(WGPawn) )
		{
			// Singleplayer U.S. pawns
			if ( HasTargetOrder() )
				return RandRange( 
					PauseTime_HumanControlledSP_Targeting.Min, 
					PauseTime_HumanControlledSP_Targeting.Max );
			else
				return RandRange( 
					PauseTime_HumanControlledSP.Min, 
					PauseTime_HumanControlledSP.Max );
		}		
		else
		{
			if ( MyMind.GetSuppressionLevel() == SL_UNSUPPRESSED )
			{
				return RandRange( PauseTime_Low.Min, PauseTime_Low.Max );
			}
			else if ( MyMind.GetSuppressionLevel() == SL_SUPPRESSED )
			{
				switch( WGPawn.MyUnit.BaseSkillLevel )
				{
					case SKILL_Novice: 
						PauseRange = PauseTime_High_Novice;
						break;
					case SKILL_Intermediate: 
						PauseRange = PauseTime_High_Interm;
						break;
					case SKILL_Advanced: 
						PauseRange = PauseTime_High_Advanced;
						break;
					case SKILL_Veteran: 
					case SKILL_Invincible:
						PauseRange = PauseTime_High_Veteran;
						break;
				}

				return RandRange( PauseRange.Min, PauseRange.Max );
			}
		}
	}

	//---------------------------------------------------------
	//	ShouldPeekThisRound (HunkeredDown)
	//---------------------------------------------------------
	function bool ShouldPeekThisRound()
	{
		if ((Level.NetMode == NM_StandAlone) && (WGPawn.PawnTeam == TEAM_US))
		{
			// is this game configured to hold fire and is it not time to fire yet?
			if (Level.Game.bHoldFire && ((Level.TimeSeconds - Level.Game.fHoldFireTime) > 30.0))
			{
				return true;
			}
		}

		if ( Threat == None )
			return true;
		else
		// No need to peek if we must fire an op-burst now.
		if ( bPermittedToOpBurst || bGoingToAssault || HasTargetOrder() || IsAtLowCover() )		
			return false;

		// When being assaulted, remain hunkered down for a while, to act "terrified".
		if( MyMind.IsTerrified() )
		{
			return false;
		}

		return ( MyMind.GetSuppressionLevel() == SL_SUPPRESSED );
	}

	//---------------------------------------------------------
	//	ShouldFireThisRound (HunkeredDown)
	//---------------------------------------------------------
	function bool ShouldFireThisRound()
	{
		if ((Level.NetMode == NM_StandAlone) && (WGPawn.PawnTeam == TEAM_US))
		{
			// is this game configured to hold fire and is it not time to fire yet?
			if (Level.Game.bHoldFire && ((Level.TimeSeconds - Level.Game.fHoldFireTime) > 30.0))
			{
				return false;
			}
		}

		if ( Threat == None )
			return false;		
		else if ( bPermittedToOpBurst || bGoingToAssault || HasTargetOrder() || IsAtLowCover() )
			return true;

		// MP games: never stop shooting.
		if ( Level.UseMPStyleFatigue() )
		{
			return true;
		}

		// When being assaulted, remain hunkered down for a while, to act "terrified".
		if( MyMind.IsTerrified() )
		{
			return false;
		}

		return ( MyMind.GetSuppressionLevel() == SL_UNSUPPRESSED );
	}

	//---------------------------------------------------------
	//	NotifyPrepareAssault (HunkeredDown)
	//---------------------------------------------------------
	function NotifyPrepareAssault()
	{
		Super.NotifyPrepareAssault();
		if ( bDontInterruptMe )
		{
			PendingStateChange = 'ConsiderFiringOptions';
		}
		else
		{
			GotoState( 'ConsiderFiringOptions' );
		}
	}	

//-----------------------------------------
Begin:	// (state HunkeredDown)
//-----------------------------------------
	
	LogSelective( "Beginning hunker..." );		

	SetFacingDirection();

	// At tank corner points, give the pawn an extra nudging to put him right on top of the node.
	if ( WGPawn.MyClaimedNavPoint != None && WGPawn.MyClaimedNavPoint.IsA( 'TankCornerPoint' ) && !IsNearCoverPoint() )
	{		
		bLerpLocation = true;	// Should be true anyway, but...
		Sleep( 0.25 );
		Goto( 'Begin' );
	}

	// The lerp code has by this point pushed us close enough.
	bLerpLocation = false;

	if ( TheWeapon == None )
	{
		LogSelective( "Pawn doesn't have a weapon yet!" );
		Sleep( 1.0 );
		Goto( 'Begin' );
	}

	//LogSelective( "Giving pawn opportunity to reload..." );
	DontInterruptMe();
	TheWeapon.EnableReload();

	// Our boy might be reloading.  Hang back until finished.
	while( TheWeapon.IsReloading() )
		Sleep( 0.1 );

	OKToInterruptMe();
	
	PauseTime = GetPauseTime();
		
	LogSelective( "Hunker-pausing...PauseTime: "$PauseTime );
	Sleep( 0.1 );
	SetOneOffTimer( PauseTime );

	while( bWaitForTimer && !bPermittedToOpBurst && !bGoingToAssault && PendingStateChange == '' )		
	{
		Sleep( 0.1 );
	}
	
	if ( WGPawn.m_bStandingBackToWall )
	{
		LogSelective( "Standing w/ back to wall, no firing options available." );
		TargetFailureCode = FAIL_NoVantage;
		NotifyTargetFailureMind( TargetFailureCode );
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	LogSelective( "Checking if should peek/fire this round..." );
	if ( ShouldPeekThisRound() )
		GotoState( 'Peeking' );
	else
	if ( ShouldFireThisRound() )
		GotoState( 'ConsiderFiringOptions' );
	else
	{
		Sleep( 0.1 );
		Goto( 'Begin' );
	}
}

//=========================================================
//	State Peeking
//=========================================================
state Peeking extends FFCBase
{
	//---------------------------------------------------------
	//	NotifyAssaulting (Peeking)
	//---------------------------------------------------------
	/* DEPRECATED.
	function NotifyAssaulting() 
	{
		bGoingToAssault = true;
		GotoState( 'ConsiderFiringOptions' );
	}
	*/

	//---------------------------------------------------------
	//	NotifyPrepareAssault (Peeking)
	//---------------------------------------------------------
	function NotifyPrepareAssault()
	{
		Super.NotifyPrepareAssault();
		GotoState( 'ConsiderFiringOptions' );
	}
	
	//---------------------------------------------------------
	//	LerpLocation (Peeking)
	//---------------------------------------------------------
	function LerpLocation( float DeltaTime ) {}

	//---------------------------------------------------------
	//	ShouldFireThisRound (Peeking)
	//---------------------------------------------------------
	function bool ShouldFireThisRound()
	{
		if ((Level.NetMode == NM_StandAlone) && (WGPawn.PawnTeam == TEAM_US))
		{
			// is this game configured to hold fire and is it not time to fire yet?
			if (Level.Game.bHoldFire && ((Level.TimeSeconds - Level.Game.fHoldFireTime) > 30.0))
			{
				return false;
			}
		}

		if ( bPermittedToOpBurst || bGoingToAssault || HasTargetOrder() )		
			return true;

		// MP games: never stop shooting.
		if ( Level.UseMPStyleFatigue() )
		{
			return true;
		}

		// When being assaulted, remain hunkered down for a while, to act "terrified".
		if( MyMind.IsTerrified() )
		{
			return false;
		}

		return ( MyMind.GetSuppressionLevel() == SL_UNSUPPRESSED );
	}


//-----------------------------------------
Begin:	// (state Peeking)
//-----------------------------------------

	// Peek.
	if ( CanCornerLook( PeekDirection ) )
	{
		LogSelective( "Peeking around corner..." );

		// Peek around the corner.
		DontInterruptMe();

		WGPawn.LeanAroundCornerToPeek();

		while ( WGPawn.IsTransitioning() )
			Sleep( 0.2 );

		// While peeking, check if an opportunistic burst is available.
		CheckForOpBurst();

		WGPawn.ReturnToCorner();

		while ( WGPawn.IsTransitioning() )
			Sleep( 0.2 );

		OKToInterruptMe();		
	}
	else if ( CanPeekAboveWall() )
	{
		LogSelective( "Peeking over wall..." );

		// Peek over the wall.
		DontInterruptMe();

		WGPawn.StandFromCoverToPeek();

		while( WGPawn.IsTransitioning() )
			Sleep( 0.2 );

		// While peeking, check if an opportunistic burst is available.
		CheckForOpBurst();

		WGPawn.StartGoingToCrouch();

		while( WGPawn.IsTransitioning() )
			Sleep( 0.2 );

		OKToInterruptMe();
	}	

	// Consider whether we're going to fire this round.
	if ( ShouldFireThisRound() )
		GotoState( 'ConsiderFiringOptions' );
	else
		GotoState( 'HunkeredDown' );
}

//=========================================================
//	State ConsiderFiringOptions
//=========================================================
state ConsiderFiringOptions extends FFCBase
{
	//-----------------------------------------------------
	//	PositionIsClear (ConsiderFiringOptions)
	//-----------------------------------------------------
	function bool PositionIsClear( Vector TestLoc )
	{
		local Actor EncroachedActor;
		return !WGPawn.CheckEncroachment( TestLoc, WGPawn.Rotation, EncroachedActor );
	}		

	//-----------------------------------------------------
	//	HasShotAroundCorner (ConsiderFiringOptions)
	//-----------------------------------------------------
	function bool HasShotAroundCorner()
	{
		local bool bResult;
		local Vector FutureLocation;

		if (WGPawn.MyClaimedNavPoint.bIsNavigationPoint)
			FutureLocation = WGPawn.WhereWillIBeWhenCornerFiring( NavigationPoint(WGPawn.MyClaimedNavPoint).Rotation, true );
		else if (WGPawn.MyClaimedNavPoint.bIsNavigationPointLite)
			FutureLocation = WGPawn.WhereWillIBeWhenCornerFiring( NavigationPointLite(WGPawn.MyClaimedNavPoint).Rotation, true );

		log(WGPawn$".HasShotAroundCorner()");
		bResult = ( 
			PositionIsClear( FutureLocation ) && 
			!TargetNotViableFromLocation(	FutureLocation, 
											GetCurrentPosture(), 
											TargetFailureCode, 
											BlockingFriendly ) );

		LogSelective( "HasShotAroundCorner() at "$Target.Name$": "$bResult );
		return bResult;
	}

	//-----------------------------------------------------
	//	HasShotOverCorner (ConsiderFiringOptions)
	//-----------------------------------------------------
	function bool HasShotOverCorner()
	{
		local bool bResult;
		bResult = ( WGPawn.bIsCrouched && HasShotOverWall() );	

		LogSelective( "HasShotOverCorner() at "$Target.Name$": "$bResult );
		return bResult;
	}

	//-----------------------------------------------------
	//	HasShotOverWall (ConsiderFiringOptions)
	//-----------------------------------------------------
	function bool HasShotOverWall()
	{
		local bool bResult;
		bResult = !TargetNotViable( 2, TargetFailureCode, BlockingFriendly );

		LogSelective( "HasShotOverWall() at "$Target.Name$": "$bResult$" ; with SeeLoc=="$SeeLoc$" ; SuppressLoc="$SuppressLoc );
		return bResult;
	}	

	//-----------------------------------------------------
	//	HasShotFromVantagePoint (ConsiderFiringOptions)
	//-----------------------------------------------------
	function bool HasShotFromVantagePoint()
	{
		local bool bResult;

		bResult = false;

		LogSelective( "HasShotFromVantagePoint(): Friendly in the way: "$!bResult );

		return bResult;
	}

	//---------------------------------------------------------
	//	LerpLocation (ConsiderFiringOptions)
	//---------------------------------------------------------
	function LerpLocation( float DeltaTime ) {}

//-----------------------------------------
Begin:	// (state ConsiderFiringOptions)
//-----------------------------------------
	
	LogSelective( "Considering firing options..." );	

	TargetFailureCode = FAIL_None;		// In preparation for changing it below...

	// Can the weapon even fire right now?
	if ( !CanFireWeapon() )
	{
		GotoState( 'HunkeredDown' );
	}

	if ( Target == None || Target.IsDead() )
	{
		TargetFailureCode = FAIL_TargetDead;
		NotifyTargetFailureMind( TargetFailureCode );
		GotoState( 'HunkeredDown' );
	}
		
	if ( CanCornerLook( PeekDirection ) )
	{
		LogSelective( "Testing corner-firing options." );

		// Test 1: Does this pawn have a pending gesture to do?  If so, make sure he will be standing when he does it.
		if ( PendingGesture != '' )
		{
			if ( WGPawn.bIsCrouched )
				GotoState( 'FireOverCorner' );
		}

		// Don't even think about it if your target is behind you!
		if ( Normal( Target.Location - WGPawn.Location ) dot Vector( WGPawn.Rotation ) > 0 )
		{
			bHasShotAroundCorner = HasShotAroundCorner();	// Includes check for encroachment
			bHasShotOverCorner = HasShotOverCorner();
		}	
		else
		{
			bHasShotAroundCorner = false;
			bHasShotOverCorner = false;
		}

		if ( bHasShotAroundCorner && bHasShotOverCorner )
		{
			// When op-bursting, always choose to fire over the corner.  It's just more dang dramatic.
			// Otherwise, it's a coin toss between the two.
			if ( IsTrue( RecentTroubleShootingOverCorner ) )
			{
				LogSelective( "Technically has a shot over corner but skipping it because I've had trouble with that lately..." );
				GotoState( 'FireAroundCorner' );
			}
			else if ( bPermittedToOpBurst )
				GotoState( 'FireOverCorner' );			
			else if ( Rand(2) == 0 )
				GotoState( 'FireAroundCorner' );
			else
				GotoState( 'FireOverCorner' );
		}
		else if ( bHasShotAroundCorner )
			GotoState( 'FireAroundCorner' );
		else if ( bHasShotOverCorner )
			GotoState( 'FireOverCorner' );
		else
		{
			LogSelective( "Pawn has NO shot around or over corner." );
			if ( TargetFailureCode == FAIL_None )
				TargetFailureCode = FAIL_NoVantage;
			NotifyTargetFailureMind( TargetFailureCode, BlockingFriendly );
			GotoState( 'HunkeredDown' );
		}
	}
	else if ( WGPawn.bIsCrouched && IsAtLowCover() )
	{
		GotoState( 'FireFromLowCover' );
	}
	else if ( HasShotOverWall() )
	{
		GotoState( 'FireOverWall' );
	}
	else
	{
		if ( TargetFailureCode == FAIL_None )
			TargetFailureCode = FAIL_NoVantage;
		NotifyTargetFailureMind( TargetFailureCode, BlockingFriendly );
		GotoState( 'HunkeredDown' );
	}
}

//=========================================================
//	State FireUponTarget
//=========================================================
state FireUponTarget extends FFCBase
{
	//-----------------------------------------------------
	//	BeginState (FireUponTarget)
	//-----------------------------------------------------
	function BeginState()
	{
		Super.BeginState();
		TheWeapon.DisableReload();	// When in FFC, don't allow reloads while exposed to enemy fire.
		WGPawn.bDoTorsoTwist = true;
		
		MyMind.NotifyPreparingToFire( true, Target );
	}

	//-----------------------------------------------------
	//	EndState (FireUponTarget)
	//-----------------------------------------------------
	function EndState() 
	{
		LogSelective( "EndState()." );
		WGPawn.StopFiringWeapon();
	}

	//---------------------------------------------------------
	//	NotifyTakeHit (FireUponTarget)
	//---------------------------------------------------------
	function NotifyTakeHit( Pawn InstigatedBy, Vector HitLocation )
	{
		if ( !bDontInterruptMe )
		{
			GotoState( GetNextStateName() );
		}
		else
		{
			PendingStateChange = GetNextStateName();
		}
	}

	//-----------------------------------------------------
	//	PositionSelf (FireUponTarget)
	//-----------------------------------------------------
	function PositionSelf() {}
	
	//-----------------------------------------------------
	//	IsReadyToFire (FireUponTarget)
	//-----------------------------------------------------
	function bool IsReadyToFire() 
	{
		return true; 
	}

	//-----------------------------------------------------
	//	AimAtTargetWithTimer (FireUponTarget)
	//-----------------------------------------------------
	function AimAtTargetWithTimer() 
	{
		// Check for opportunistic burst.
		if ( CheckForOpBurst() && !MyMind.HasFreeOpBurst() )
			SendOpBurstMessage();

		// Don't spend more than 3 seconds aiming at the target.
		SetOneOffTimer( 3.0 );		
		WGPawn.SetWeaponAimedState( WAS_Sighted );
		MyMind.SetAimingAtTarget(Target);
	}

	//-----------------------------------------------------
	//	FireBurstWithTimer (FireUponTarget)
	//-----------------------------------------------------
	function FireBurstWithTimer() 
	{
		LogSelective( "FireBurstWithTimer()" );

		if ( bGoingToAssault || bIsFrenzied )
		{
			if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
			{
				MyMind.AITracker.AddFiringFactor( Firing_OpBurst );
			}
			TheWeapon.StartBerserk();
		}
		else if ( bPermittedToOpBurst )
		{
			if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
			{
				MyMind.AITracker.AddFiringFactor( Firing_OpBurst );
			}
			TheWeapon.StartOpBurst();
		}
		else
		{
			TheWeapon.StopBerserk();
		}

		// Don't spend more than 7 seconds firing burst.
		SetOneOffTimer( 7.0 );
		BurstCount = DetermineBurstCount();
		LastSuccessfulShotTime = Level.TimeSeconds;
		
		bBurstInterrupted = false;
		WGPawn.FireWeaponBurst( BurstCount );
	}	

	//-----------------------------------------------------
	//	CanShootAtTarget (FireUponTarget)
	//-----------------------------------------------------
	function bool CanShootAtTarget() 
	{ 
		local bool bResult;
		local Vector	VectView;
		
		if ( Target == None )
			return false;
		
		if (Level.bUrbanCover && WGPawn.m_bCornerFiring && !WGPawn.bIsCrouched)
		{
			VectView = WGPawn.WhereWillIBeWhenCornerFiring( NavigationPoint(WGPawn.MyClaimedNavPoint).Rotation, true );
			bResult = !TargetNotViableFromLocation( VectView, GetCurrentPosture(), TargetFailureCode, BlockingFriendly );
		}
		else
		{
			bResult = !TargetNotViable( GetCurrentPosture(), TargetFailureCode, BlockingFriendly );
		}

		LogSelective( "CanShootAtTarget() "$Target.Name$": "$bResult );
		return bResult;
	}

	//-----------------------------------------------------
	//	IsAimingAtTarget (FireUponTarget)
	//-----------------------------------------------------
	function bool IsAimingAtTarget() 
	{ 
		local bool bResult;
		bResult = WGPawn.IsAimingAtTarget();

		LogSelective( "IsAimingAtTarget() "$Target.Name$": "$bResult );
		return bResult;
	}

	//-----------------------------------------------------
	//	IsFiringBurst (FireUponTarget)
	//-----------------------------------------------------
	function bool IsFiringBurst() 
	{ 
		return	WGPawn.IsWeaponFiring() && 
				bWaitForTimer && 
				(Level.TimeSeconds - LastSuccessfulShotTime) < SecondsBeforeKillingBurst; 
	}	

	//---------------------------------------------------------
	//	ReactToAllyBlocking (FireUponTarget)
	//---------------------------------------------------------
	function ReactToAllyBlocking( gbxPawn BlockingActor )
	{
		LogSelective( "ReactToAllyBlocking()." );

		// Kill currently firing burst.
		WGPawn.StopFiringWeapon();
		TurnOffTimer();
		TargetFailureCode = FAIL_FriendlyInWay;
		NotifyTargetFailureMind( TargetFailureCode, BlockingActor );

		bDontStayUp = true;
	}

	//-----------------------------------------------------
	//	CanThrowGrenade (FireUponTarget)
	//-----------------------------------------------------
	function bool CanThrowGrenade( float DistToTarget )
	{
		LogSelective( "CanThrowGrenade(): false." );
		// Override this in other states.
		return false;
	}

	//-----------------------------------------------------
	//	CanReloadOutInOpen (FireUponTarget)
	//-----------------------------------------------------
	function bool CanReloadOutInOpen()
	{
		LogSelective( "CanReloadOutInOpen: "$bPermittedToOpBurst );
		return bPermittedToOpBurst;
	}

	//-----------------------------------------------------
	//	ReportCouldntAim (FireUponTarget)
	//-----------------------------------------------------
	function ReportCouldntAim()
	{
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			// GBX:naj - This seems redundant, doesn't it?
			MyMind.AITracker.AddFiringFactor( Firing_CantAim );
		}

		TargetFailureCode = FAIL_NoVantage;
		NotifyTargetFailureMind( TargetFailureCode );
	}

	//-----------------------------------------------------
	//	ShouldStayUp (FireUponTarget)
	//-----------------------------------------------------
	function bool ShouldStayUp()
	{
		local bool bResult;

		// Stay up if:
		// 1) I'm not suppressed and I don't need to reload;
		// OR
		// 2) I am permitted to do an op-burst and my target is still alive.
		//
		if ( bDontStayUp || bBurstInterrupted )		
		{
			bDontStayUp = false;
			bResult = false;
		}
		else
		{
			// Uncomment the following text to make unsuppressed pawns fire until their clips are empty.
			bResult =	( 	//( MyMind.GetSuppressionLevel() == SL_UNSUPPRESSED && !TheWeapon.NeedsToReload() ) || 
							( bGoingToAssault ) ||
							( bPermittedToOpBurst && !Target.IsDead() ) );
		}

		LogSelective( "ShouldStayUp(): "$bResult );
		return bResult;
	}

	//-----------------------------------------------------
	//	LerpLocation (FireUponTarget)
	//-----------------------------------------------------
	function LerpLocation( float DeltaTime ) {}

	//-----------------------------------------------------
	//	GetNextState (FireUponTarget)
	//-----------------------------------------------------
	function Name GetNextStateName() { return 'GoBackToCover'; }

//-----------------------------------------
Begin:		// state FireUponTarget
//-----------------------------------------	

	StateInfoLabel='Positioning_Self';
	DontInterruptMe();	

	LogSelective( "Positioning self..." );
	PositionSelf();	

	LogSelective( "Getting ready to fire..." );
	while ( !IsReadyToFire() )
		Sleep( 0.1 );

	OKToInterruptMe();		
	
//-----------------------------------------
ConsiderGesturing:
//-----------------------------------------
	LogSelective( "Checking if should do a gesture." );
	if ( PendingGesture != '' )
	{
		LogSelective( "Gesturing.  PendingGesture=="$PendingGesture );
		WGPawn.PlayGestureAnim( PendingGesture, true );
		PendingGesture = '';

		Sleep( 1.5 );	// Replace this with a wait-for-callback.
	}

//-----------------------------------------
ConsiderGrenade:
//-----------------------------------------

	// Update our knowledge about the target's location.
	UpdateTargetKnownLocation();

	LogSelective( "Checking if should throw grenade..." );
	if ( Target != None && CanThrowGrenade( VSize( TargetLastKnownLoc - WGPawn.Location ) ) )
	{
		NavController.StopManeuvering();
		if ( GrenadeFireCtrl.AttackTargetIndex( GrenadeIndex ) )
		{			
			DontInterruptMe();
			if ( bGoingToAssault )
			{
				MyMind.ReportThrowingGrenade( true );
			}
			Goto( 'ThrowingGrenadeFFC' );	// Label, not state!
		}
	}
	else if ( bGoingToAssault )
	{
		MyMind.ReportThrowingGrenade( false );
	}

	StateInfoLabel='Evaluating_Target';

	LogSelective( "Checking if can shoot at target..." );
	if( !CanShootAtTarget() )
	{
		LogSelective( "CANNOT shoot at target." );
		NotifyTargetFailureMind( TargetFailureCode );
		GotoState( GetNextStateName() );
	}

//-----------------------------------------
AimAndFire:
//-----------------------------------------
	StateInfoLabel='Aiming';

	// If we're firing op-bursts, it's ok to reload out in the open.
	if ( CanReloadOutInOpen() )
	{
		TheWeapon.EnableReload();
		while( TheWeapon.IsReloading() )
			Sleep( 0.1 );
	}	

	LogSelective( "Aiming at target..." );
	AimAtTargetWithTimer();

	//while ( !IsAimingAtTarget() && bWaitForTimer )
		//Sleep( 0.1 );

	TurnOffTimer();

	if ( true/*IsAimingAtTarget()*/ )
	{
		StateInfoLabel='Firing';
		LogSelective( "Firing burst." );
		FireBurstWithTimer();
		while ( IsFiringBurst() )
			Sleep( 0.1 );
			
		TurnOffTimer();
		WGPawn.StopFiringWeapon();	

		// Comment on the status of our target: if suppressed, let the player know!
		MyMind.ReportSuppressionStatus();		
	}
	else
	{
		ReportCouldntAim();
		GotoState( GetNextStateName() );
	}

	StateInfoLabel='Done_Firing';
	// If we are firing op-bursts, don't hunker down.
	if ( ShouldStayUp() )
	{
		// Pause for the very briefest of spells and shoot again.
		Sleep( 0.3 );
		Goto( 'ConsiderGesturing' );
	}
	else
		GotoState( GetNextStateName() );

//-----------------------------------------
ThrowingGrenadeFFC:
//-----------------------------------------
	StateInfoLabel='Throwing_Grenade';
	LogSelective( "[ThrowingGrenadeFFC]" );

	// Announce to the world that you're lobbing a grenade.
	SpeakThrowingGrenade();

	while( GrenadeFireCtrl.bAttackPending )
			Sleep( 0.1 );

	OKToInterruptMe();

	if ( ShouldStayUp() )
	{
		Sleep( 0.1 );
		//Goto( 'ConsiderGrenade' );
		Goto( 'ConsiderGesturing' );
	}
	else
		GotoState( GetNextStateName() );
}

//=========================================================
//	State FireFromLowCover
//=========================================================
state FireFromLowCover extends FireUponTarget
{	
	function BeginState()
	{
		Super.BeginState();
		MyMind.RequestFacingPolicy( FACE_Enemy );
	}

	//-----------------------------------------------------
	//	ShouldStayUp (FireFromLowCover)
	//-----------------------------------------------------
	function bool ShouldStayUp()
	{
		return false;
	}	

	//-----------------------------------------------------
	//	GetNextState (FireFromLowCover)
	//-----------------------------------------------------
	function Name GetNextStateName() 
	{ 
		return 'GoBackToLowCover'; 
	}
}

//=========================================================
//	State FireOverWall
//=========================================================
state FireOverWall extends FireUponTarget
{
	//-----------------------------------------------------
	//	PositionSelf (FireOverWall)
	//-----------------------------------------------------
	function PositionSelf()
	{
		WGPawn.StartGoingToStand();
		MyMind.RequestFacingPolicy( FACE_Enemy );
	}

	//-----------------------------------------------------
	//	IsReadyToFire (FireOverWall)
	//-----------------------------------------------------
	function bool IsReadyToFire() 
	{ 
		return !WGPawn.IsTransitioning(); 
	}

	//-----------------------------------------------------
	//	CanThrowGrenade (FireOverWall)
	//-----------------------------------------------------
	function bool CanThrowGrenade( float DistToTarget )
	{
		return Global.CanThrowGrenade( DistToTarget );
	}	
}


//=========================================================
//	State FireAroundCorner
//=========================================================
state FireAroundCorner extends FireUponTarget
{
	//-----------------------------------------------------
	//	BeginState (FireAroundCorner)
	//-----------------------------------------------------
	function BeginState()
	{
		Super.BeginState();
	}

	//-----------------------------------------------------
	//	EndState (FireAroundCorner)
	//-----------------------------------------------------
	function EndState()
	{
		Super.EndState();
		// This is here in case the pawn leaned out to fire, and then got pulled out of FFC, 
		// and thus wasn't able to play the corner-fire dismount animation.
		WGPawn.bNoTurnBody = false;
	}

	//-----------------------------------------------------
	//	CanThrowGrenade (FireAroundCorner)
	//-----------------------------------------------------
	function bool CanThrowGrenade( float DistToTarget )
	{
		return Global.CanThrowGrenade( DistToTarget );
	}

	//-----------------------------------------------------
	//	CanReloadOutInOpen (FireAroundCorner)
	//-----------------------------------------------------
	function bool CanReloadOutInOpen()
	{
		return bPermittedToOpBurst && !WGPawn.bIsCrouched && !Level.bUrbanCover;
	}

	//-----------------------------------------------------
	//	ShouldStayUp (FireAroundCorner)
	//-----------------------------------------------------
	function bool ShouldStayUp()
	{
		// Allow corner-firing pawns to stay out if they are standing.
		// (We don't have reload anims for the crouch case).
		if ( WGPawn.bIsCrouched )
		{
			return bPermittedToOpBurst && !TheWeapon.NeedsToReload();
		}
		else
		{
			return bPermittedToOpBurst && !TheWeapon.NeedsToReload();  //NAC: added the check for the weapon reload here as well.  It was happening that guys bPermittedToOpBurst would be true, but they couldnt fire the weapon because they needed to reload...so they just stood there and did nothing. 
		}
	}

	//-----------------------------------------------------
	//	PositionSelf (FireAroundCorner)
	//-----------------------------------------------------
	function PositionSelf()
	{
		local Rotator CornerPointRot;

		MyMind.RequestFacingPolicy( FACE_NoChange );

		MyMind.SetAimingAtTarget(Target);
		
		CornerPointRot = GetRotation( WGPawn.MyClaimedNavPoint );
		CornerPointRot.Pitch = 0;
		WGPawn.LeanAroundCornerToFire( CornerPointRot );

	}

	//-----------------------------------------------------
	//	IsReadyToFire (FireAroundCorner)
	//-----------------------------------------------------
	function bool IsReadyToFire() 
	{ 
		return !WGPawn.IsTransitioning(); 
	}

	//-----------------------------------------------------
	//	GetNextStateName (FireAroundCorner)
	//-----------------------------------------------------
	function Name GetNextStateName() { return 'GoBackToCorner';	}
}

//=========================================================
//	State FireOverCorner
//=========================================================
state FireOverCorner extends FireUponTarget
{
	//-----------------------------------------------------
	//	PositionSelf (FireOverCorner)
	//-----------------------------------------------------
	function PositionSelf()
	{
		MyMind.RequestFacingPolicy( FACE_Enemy );
		MyMind.SetAimingAtTarget(Target);
		WGPawn.StandUpToFireOverCorner();
	}
	
	//-----------------------------------------------------
	//	IsReadyToFire (FireOverCorner)
	//-----------------------------------------------------
	function bool IsReadyToFire() 
	{ 
		return !WGPawn.IsTransitioning(); 
	}	

	//-----------------------------------------------------
	//	GetNextStateName (FireOverCorner)
	//-----------------------------------------------------
	function Name GetNextStateName() { return 'GoBackToCorner';	}

	//-----------------------------------------------------
	//	CanThrowGrenade (FireOverCorner)
	//-----------------------------------------------------
	function bool CanThrowGrenade( float DistToTarget )
	{
		return Global.CanThrowGrenade( DistToTarget );
	}

	//-----------------------------------------------------
	//	NotifyTargetFailureMind (FireOverCorner)
	//-----------------------------------------------------
	function NotifyTargetFailureMind( ETargetFailure FailureCode, optional gbxPawn Blocker )
	{
		Global.NotifyTargetFailureMind( FailureCode, Blocker );
		SetFlagTrueTimed( RecentTroubleShootingOverCorner, 10.0f );
	}
}

//=========================================================
//	State GoBackToCover
//=========================================================
state GoBackToCover extends FFCBase
{
	//---------------------------------------------------------
	//	ReturnToCover (GoBackToCover)
	//---------------------------------------------------------	
	function bool ReturnToCover() 
	{
		WGPawn.BreakOutOfHunker();
		MyMind.RequestFacingPolicy( FACE_Destination );
		NavController.ManeuverToActor( WGPawn.MyClaimedNavPoint, false );
		
		// Don't take more than 10 seconds to get back to the cover point.
		SetOneOffTimer( 10.0 );
		
		return true; 
	}
	
	//---------------------------------------------------------
	//	ReturningToCover (GoBackToCover)
	//---------------------------------------------------------
	function bool ReturningToCover() 
	{ 
		return ( MyMind.IsNavigating() && !IsNearCoverPoint() && bWaitForTimer );
		//return ( !IsNearCoverPoint() && bWaitForTimer );
	}

	//---------------------------------------------------------
	//	LerpLocation (GoBackToCover)
	//---------------------------------------------------------
	//function LerpLocation( float DeltaTime ) {}

	//---------------------------------------------------------
	//	GetNextStateName (GoBackToCover)
	//---------------------------------------------------------
	function Name GetNextStateName() { return 'FiringFromCover'; }

//-----------------------------------------
Begin:		// state GoBackToCover
//-----------------------------------------	

	DontInterruptMe();

	if ( !ReturnToCover() )
	{
		MyMind.RequestStopFiringFromCover();
	}

	while ( ReturningToCover() )
		Sleep( 0.1 );

	OKToInterruptMe();

	GotoState( GetNextStateName() );
}

//=========================================================
//	State GoBackToCorner
//=========================================================
state GoBackToCorner extends GoBackToCover
{
	//---------------------------------------------------------
	//	PositionIsClear (GoBackToCorner)
	//---------------------------------------------------------
	function bool PositionIsClear( Vector TestLoc )
	{
		local Actor EncroachedActor;
		return !WGPawn.CheckEncroachment( TestLoc, WGPawn.Rotation, EncroachedActor );
	}

	//---------------------------------------------------------
	//	ReturnToCover (GoBackToCorner)
	//---------------------------------------------------------
	function bool ReturnToCover() 
	{
		// Don't lean back if someone else is occupying our corner position.
		if ( !PositionIsClear( WGPawn.LastCornerPosition ) )
		{
			LogSelective( "ReturnToCover() failed because someone is occupying our spot." );
			return false;
		}
		
		WGPawn.ReturnToCorner();

		return true;
	}
	
	//---------------------------------------------------------
	//	ReturningToCover (GoBackToCorner)
	//---------------------------------------------------------
	function bool ReturningToCover() 
	{ 	
		return WGPawn.IsTransitioning();
	}

	//---------------------------------------------------------
	//	GetNextStateName (GoBackToCorner)
	//---------------------------------------------------------
	function Name GetNextStateName() 
	{ 
		return 'HunkeredDown'; 
	}
}

//=========================================================
//	State GoBackToLowCover
//=========================================================
state GoBackToLowCover extends GoBackToCover
{
	//---------------------------------------------------------
	//	ReturnToCover (GoBackToLowCover)
	//---------------------------------------------------------	
	function bool ReturnToCover() 
	{
		return true; 
	}

	//---------------------------------------------------------
	//	ReturningToCover (GoBackToLowCover)
	//---------------------------------------------------------
	function bool ReturningToCover() 
	{ 	
		return false;
	}

	//---------------------------------------------------------
	//	GetNextStateName (GoBackToLowCover)
	//---------------------------------------------------------
	function Name GetNextStateName() 
	{ 
		if ( Target != None && !Target.IsDead() )
			return 'FireFromLowCover'; 
		else
			return 'HunkeredDown';
	}
}

//=========================================================
//	State LeavingFFC
//=========================================================
state LeavingFFC
{
	//------------------------------------------------------
	//	BeginState (LeavingFFC)
	//------------------------------------------------------
	function BeginState()
	{
		WGPawn.StopFiringWeapon();
		LogSelective( "BeginState()." );
	}

	//------------------------------------------------------
	//	EndState (LeavingFFC)
	//------------------------------------------------------
	function EndState()
	{
		LogSelective( "EndState()." );
		bWaitForCallback = false;
		TurnOffTimer();
		
		WGPawn.bDoHeadTurn = true;		
		WGPawn.SetBackToWall( false );
		WGPawn.BreakOutOfHunker();

		SetFlagValue( RecentTroubleShootingOverCorner, false );

		WGPawn.StopFiringWeapon();

		MyMind.NotifyFiringFromCoverDone();
		
		if ( MountCtrl != None )
		{
			MountCtrl.StopMountAction();
		}

		PendingStateChange = '';
	}

	//------------------------------------------------------
	//	LerpLocation (LeavingFFC)
	//------------------------------------------------------
	function LerpLocation( float DeltaTime ) {}

	//------------------------------------------------------
	//	IsHunkeredAtCorner (LeavingFFC)
	//------------------------------------------------------
	function bool IsHunkeredAtCorner( out ECornerDir Direction )
	{
		// Don't peek unless your back is to the target.
		if ( !WGPawn.MyClaimedNavPoint.IsA( 'CornerPoint' ) || !WGPawn.m_bCornerHunkered )
			return false;

		return true;
	}


//-----------------------------------------
Begin:		// state LeavingFFC
//-----------------------------------------

	if ( WGPawn.m_bCornerHunkered && !WGPawn.m_bCornerFiring && !WGPawn.m_bStandingOverCorner )
	{
		bWaitForCallback = true;		
		
		if ( MountCtrl != None )
		{
			MountCtrl.DoMountAction( Mount_DismountCornerNoRootMotion, None, false, false, class'FiringControllerCallback', WGPawn.Rotation );

			while( bWaitForCallback )
				Sleep( 0.1 );
		}
	}

	if ( PendingStateChange != '' && PendingStateChange != 'LeavingFFC' )
	{
		GotoState( PendingStateChange );
	}
	else
	{
		GotoState( 'Exposed' );
	}
}

//=========================================================
//	State WaitingForDestruction
//=========================================================
state WaitingForDestruction
{
	function Possess(Pawn aPawn) {}
	function Timer() {}
	function Tick( float DeltaTime ) {}
	function Think() {}
	function bool ApproveShot( Rotator AimRotator ) { return false; }
	function SetTarget( Pawn NewTarget ) {}
	function StartFiringFromCover( Pawn NewTarget ) {}
	function SetFrenzied( bool bFrenzied ) {}
	function NotifyTargeting() {}
	function RefreshTarget( Pawn tPawn, float tPriority ) {}
	function StartMelee() {}
	function StopMelee() {}
}

//---------------------------------------------------------
//	DisplayDebug
//---------------------------------------------------------
simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	local String WeapPosture;

	Canvas.DrawColor.R = 0;
	Canvas.DrawColor.G = 255;
	Canvas.DrawColor.B = 255;
	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("FIRINGCONTROLLER: "$Self.name$"  PAWN: "$Pawn.Name, false);	

	Canvas.DrawColor.R = 255;
	Canvas.DrawColor.G = 255;
	Canvas.DrawColor.B = 255;

	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("STATE: "$GetStateName(), false, 0.9, 0.9);

	if ( !NoShow )
	{		
		Canvas.DrawColor.R = 0;
		Canvas.DrawColor.G = 255;
		Canvas.DrawColor.B = 255;

	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("TARGET: "$Target, false, 0.9, 0.9);

	YPos += YL;
	Canvas.SetPos(4,YPos);
		if ( MyMind.GetSuppressionLevel() == SL_UNSUPPRESSED )
		Canvas.DrawText("SUPPRESSION LEVEL: NOT suppressed", false, 0.9, 0.9);
		else if ( MyMind.GetSuppressionLevel() == SL_SUPPRESSED )
		Canvas.DrawText("SUPPRESSION LEVEL: SUPPRESSED", false, 0.9, 0.9);

	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("COVER POINT: "$Pawn.MyClaimedNavPoint, false, 0.9, 0.9);

	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("SEE LOCATION: "$SeeLoc, false, 0.9, 0.9);

	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("SUPPRESSION LOCATION: "$SuppressLoc, false, 0.9, 0.9);

	switch( Pawn.eWeaponAimedState )
	{
		case WAS_Relaxed:
			WeapPosture = "RELAXED";
			break;
		case WAS_AimedHip:
			WeapPosture = "AIMED-HIP";
			break;
		case WAS_Sighted:
			WeapPosture = "SIGHTED";
			break;
	}
	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("WEAPON POSTURE: "$WeapPosture, false, 0.9, 0.9 );

	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("IS AIMING AT TARGET: "$Pawn.IsAimingAtTarget(), false, 0.9, 0.9 );

	Canvas.SetDrawColor(255,255,255);

	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("STATE LABEL: "$StateInfoLabel, false, 0.9, 0.9 );

	//if ( IsInState('FiringFromCover') )
	if ( IsFiringFromCover() )
	{
		// GBX:PAD: WG_HUD does not exist any more, so we need to change these over to something valid
//		Canvas.DrawTile3D(Texture't_interface_mb.debug.FC_RedLight', Pawn.Location + Vect(0,0,50), 64, 64, 0, 0, 64, 64);
	}
	else if ( IsInState('Exposed') )
	{
		// GBX:PAD: WG_HUD does not exist any more, so we need to change these over to something valid
//		Canvas.DrawTile3D(Texture't_interface_mb.debug.FC_GreenLight', Pawn.Location + Vect(0,0,50), 64, 64, 0, 0, 64, 64);
	}
	
	YPos += YL;
	Canvas.SetPos(4,YPos);
	}

	if ( GrenadeFireCtrl != None )
	{
		GrenadeFireCtrl.DisplayDebug( Canvas, YL, YPos );
	}
}

//---------------------------------------------------------
//	MissShotAgainstAssaulter
//---------------------------------------------------------
event bool MissShotAgainstAssaulter()
{
	local float ProbDivertShot;

	// MP games: Never give shot protection to assaulters.	
	if ( Level.UseMPStyleFatigue() )
		return false;

	if ( Target.MyUnit != None && WGPawn.MyUnit != None )
	{
		if ( Target.MyUnit.NumMembers >= ( WGPawn.MyUnit.NumMembers - 1 ) )
		{
			return true;
		}
		else 
		{
			ProbDivertShot = Target.MyUnit.NumMembers / WGPawn.MyUnit.NumMembers;
			if ( FRand() <= ProbDivertShot )
			{
				return true;
			}
		}
	}

	return false;
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	//DestinationRadius=50.0
	DestinationRadius=10.0

	MeleeStrikeDist=200.0
	MeleeRootMotionDist=250.0
	MeleeChargeSpeed=500.0
	MeleeEyesOffset=Vect(0,0,50.0)
	MeleeTooCloseToHuman=350.0
	MeleeFriendlyFireDot=0.9
	MeleeFacingDot=0.9

	FrustrationRate=0.0166666 // Takes about 60 seconds to become fully frustrated
	FrustrationBegin=12.0 // Frustration doesn't begin for 12 seconds
	CheckVantageShotInterval=0.5
	CheckLeaveFFCInterval=0.5

	PauseTime_Low=(Min=1.0,Max=2.0)
	PauseTime_High_Novice=(Min=10.0,Max=15.0)
	PauseTime_High_Interm=(Min=6.0,Max=12.0)
	PauseTime_High_Advanced=(Min=5.0,Max=10.0)
	PauseTime_High_Veteran=(Min=4.0,Max=8.0)
	PauseTime_HumanControlledSP=(Min=6.0,Max=10.0)
	PauseTime_HumanControlledSP_Targeting=(Min=0.5,Max=1.2)
	PauseTime_HumanControlledMP=(Min=1.0,Max=4.0)
	PauseTime_HumanControlledMP_Targeting=(Min=0.4,Max=1.2)

	GrenadeFCClass=class'GrenadeFiringController'
	MyLogSelectName="FCINFANTRY"

	LerpMultiplier=0.96

	ApproveShotCutoffDot=0.7071

	MeleeTraceExtent=(X=40,Y=40,Z=40 )
	RemoteRole=ROLE_None
}