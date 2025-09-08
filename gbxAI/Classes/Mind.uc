//=============================================================================
// Main AI controller responsible for all infantry pawns in the game.
//
// Authors: Jeff Wofford, Neil Johnson, Jeff Broome, Patrick Deupree, Stephen Palmer,
// Gearbox Software.
//=============================================================================
class Mind extends gbxAIController
	native;


var WargamePawn WGPawn;
var name	PawnName;			// GBX:naj - I use this to keep track of the last pawn possessed by this mind for debug purposes.

var() float TimerInterval;
var		float StateStartTime;	// When did we enter the current state?
var()	float StateStickTime;	// How long should we stay in a state before allowing a shift to a new one? (Can be overridden)
var		float PostureStartTime;	// When did we begin the current posture?
var()	float PostureStickTime;	// How long should we stay in the current posture before allowing a shift to a new one?

// Assistants.
var class<FiringControllerInfantry> FiringControllerClass;
var FiringControllerInfantry FiringController;
var class<NavigationController> NavigationControllerClass;
var NavigationController NavigationController;
var MountController	MountController;
var GrenadeFiringController	GrenadeFiringController;	// Stored only temporarily while 'changing minds'.
var SalutationsController SalutationsController;

// Perception ////////////////////////////////////////////////////////

var float	NearbyBulletAnimDelay;	// How long do I have to wait to be allowed to play the nearby bullet animation?
var float	NextNearbyBulletAnimTime;
var float	SurpriseCosThetaMin,
			SurpriseCosThetaMax;	// The minimum and maximum dot-products used with view-cone surprise calculations.
var float	SurpriseCosThetaMin_Firing,
			SurpriseCosThetaMax_Firing;
var float	MinNoticeSneakerDist;	// Within this distance, it is impossible to not notice a surprise-attacker.
var float	MaxNoticeSneakerDist;	// Outside this distance, a surprise-attacker will not be noticed unless the victim is facing him or the surprise-attacker shoots at him.
var float	NoticeSneakerShrinkFactor;
var float	TargetForgetDist;		// Under certain conditions, forget about a target if he's traveled this far since last we saw him.
var float	SurpriseDecayTime;		// The time it takes the shock of being surprise-attacked to wear off.
var float	TargetForgetTimeMP_Long,
			TargetForgetTimeMP_Short;		// Two timer variables representing the time that it takes to for
var float	TargetForgetTimeSP;
var float	DistractionForgetfulnessMP;	// The amount per think-tick to subtract a target's LastContactTime if I'm distracted by other enemies.

const GRENADE_COWER_TIME = 3.0;

// Grenades
var (Perception) float		GrenadeTossBackMaxDist;	// Maximum distance from a landed grenade where we will try to return the grenade to sender
var (Perception) float		GrenadeFusePanicTime;	// Number of seconds remaining on the grenade's fuse where pawn's will take drastic evasive action
var (Perception) float		GrenadeReactionDelay;	// Number of seconds before pawn will react to a perceived grenade
var array<gbxExplosive>		PerceivedGrenades;		// Array of live grenades that I have noticed
var float					GrenadeCowerStopTime;	// Time to stop cowering.
var int						iReturnGrenadeIndex;	// Index of the grenade we are going to return
var float					GrenadeReactionStartTime; // Time when we went into FleeGrenade state
var int						iTNTindex;				//NAC:when TNT is planted, this is the index into the PerceivedGrenades Array

// Targetting ////////////////////////////////////////////////////////

var(MindTarget) float MaxTargetRange;						// TODO probably should come from weapon.
var(MindTarget) float TargetPriorityScalarDistance;
var(MindTarget) float TargetPriorityScalarReallyClose;
var(MindTarget) float TargetPriorityScalarAttackLevel;
var(MindTarget) float TargetPriorityScalarAlreadyTargetted;
var(MindTarget) float TargetPriorityScalarTargetExposureToMe;
var(MindTarget) float TargetPriorityScalarMyExposureToTarget;
var(MindTarget) float TargetPriorityScalarInAssignedUnit;
var(MindTarget) float TargetPriorityScalarHumanPlayer;
var(MindTarget) float TargetPriorityScalarTargetImpervious;
var(MindTarget) float TargetPriorityScalarSurprisedBy;

var(MindTarget)	float	StealNodePatience;
var				float	TimeLastNoHadVantage;
var				float	TimeLastBlockedByFriendly;
var				float	TimeLastShotAtAssignedUnit;

var				gbxPawn	BlockingFriendly;

// This struct is similar to a bool, but also tracks when the state of the bool has changed.
struct native export TargetInfo
{
	var gbxPawn		Target;
	var int			bIgnored;
	var float		TargetPriority;
	var float		ActualAttackLevel;		// How much is this target actually shooting at me?
	var float		DistractionLevel;		// How much is this target distracting me?
	var float		RelegationTime;
	var float		LastCSSTime;			// The last time this target was checked for CSS exposure.
	var float		LastEvaluationTime;		// The last time this target was evaluated at all.
	var float		LastContactTime;		// The last time I had contact with this target, either seeing it or being shot at by it.
	var float		LastSurprisedTime;		// The last time I was surprised by this target.

	var float		TargetDistance;
	var float		TargetExposureToMe;
	var float		MyExposureToTarget;
	var float		TargetOutOfViewRating;

	var float		TargetPriorityDistance;
	var float		TargetPriorityReallyClose;
	var float		TargetPriorityAttackLevel;
	var float		TargetPriorityInAssignedUnit;
	var float		TargetPriorityAlreadyTargetted;
	var float		TargetPriorityHumanPlayer;
	var float		TargetPriorityTargetExposureToMe;
	var float		TargetPriorityMyExposureToTarget;
	var float		TargetPriorityTargetImpervious;
	var float		TargetPrioritySurprisedBy;
	var float		TargetTotalWeight;	
	var Vector		LastKnownLocation;
	var ActorLite	RelegatedNavPoint;
};

var array<TargetInfo> TargetQueue;
var Flag		TargetSuppressed;
var Flag		SpokeAboutSuppression;
var Flag		VantageLost;
var Flag		FriendlyDead;
var Flag		MultipleFriendliesDead;
var Flag		BeingBlockedByPlayer;
var Flag		IveBeenFlanked;
var Flag		MeleeAttemptFailed;
var Flag		StoppedAndIdle;
var Flag		PlayerIsTalkingToMe;
var Flag		NotifyTargetFailureCalled;
var Flag		TargetOrderRulesInEffect;
var Flag		HasExtendedDeadlockProtection;
var Flag		PawnShoutedCoveringFire;
var Flag		PawnShoutedCantHitTarget;
var Unit		LastEnemyUnit;
var Unit		LastAssignedTargetUnit;
var int			ndxEnemyInQueue;		// The index of Enemy in TargetQueue, as of the last PrioritizeTargets call.
var float		LastTimeNearbyTrace;
var int			NumTracesPerSpeech;
var float		TimeBetweenSpeeches;

var float TargetOrderRulesDuration;
var float TimeLastTargetSort;
var float MaxSecondsPerNTF;
var(MindTarget) float ForceTargetSortInterval;

var(MindTarget) float TargetEvaluationIntervalFar;
var(MindTarget) float TargetCSSIntervalMedium;
var(MindTarget) float TargetRangeMedium;
var(MindTarget) float TargetRangeFar;

var ECoverType DesiredCoverType;

var float RelegationDuration;

var float AttackLevelDecay;
var float DistractionLevelDecay;

var Pawn MyKiller;	// keep track of who killed me so it can be reported in PerceptionPawnDied message.

// Threat ////////////////////////////////////////////////////////////

var array< TargetInfo > WorstThreats;
var array< Vector > ThreatLocations;
const MAX_WORST_THREATS = 3;

// Maneuver ///////////////////////////////////////////////////////////

var(MindManeuver) float  DestinationRadius;				// How far from the desired destination is "close enough"?

var float			fApproachingTime;

// Facing //////////////////////////////////////////////////////////////////////

var(MindFacing) EFacingPolicy	FacingPolicy;
var(MindFacing) Vector			FacingVector;
var(MindFacing) Actor			FacingActor;
var				Vector			BaseAlertDirection;
var				float			NextShiftFacingTime;

// Combat Radii ////////////////////////////////////////////////////
var float CombatRadius_Melee;
var float CombatRadius_NoGrenades;
var float CombatRadius_Deadlock;
var float CombatRadius_Grenade;
var float CombatRadius_NoOpBurst;
var float CombatRadius_NoWarningShots;
var float CombatRadius_MaxMeleePursuit;
var float CombatRadius_AlwaysMiss;
var float CombatRadius_NoFFC;
var float CombatRadius_CommentaryEnemies;
var float CombatRadius_CommentaryPlayer;
var float CombatRadius_NoRelegation;
var float CombatRadius_NoTurretUsage;

var Name		PendingState;
var Name		PendingGestureAnim;
var ActorLite	PendingDestination;

// Cover and Vantage ///////////////////////////////////////////////
var PathExclusionTracker ExclusionTracker;
var float	LastSwitchedCoverTime;
var Range	ForceSwitchCoverInterval_Low;
var Range	ForceSwitchCoverInterval_High;
var float	LastLookedForCoverTime;
var float	ForceLookForCover;
var float	NoVantageDueToFriendlyCosTheta;
var float	FlankAlarmDuration;

// Static Targets ///////////////////////////////////////////////
enum ETargetModes
{
	TargetMode_Normal,
	TargetMode_SingleTarget,
	TargetMode_Sweep
};

var float			m_flLastTargetTime;
var float			m_flTotalTargetTime;
var Actor			m_aTarget1;
var Actor			m_aTarget2;
var gbxPawn			m_aTargetPawn;
var ETargetModes	m_nTargetMode;

var Rotator RotationRateInCombat;
var Rotator RotationRateRelaxed;

const TARGET_UNITS_PER_SEC = 300.0f;

var int				m_nTargetDir;

enum ENodeSearch
{
	NodeSearch_None,
	NodeSearch_Elsewhere,
	NodeSearch_ElsewhereNew,
	NodeSearch_Anywhere,
	NodeSearch_AnywhereHasCover,
	NodeSearch_AnywhereForgetCover,
	NodeSearch_Approaching,
	NodeSearch_BetterCover,
	NodeSearch_BetterVantageWithCover,
};

struct native SLastNodeSearch
{
	var ENodeSearch SearchType;
	var EMoveReason MoveReason;
	var bool bMustLeaveCover;
	var bool bMustHaveVantage;
	var Actor Other;
	var Vector MovementDirection;
};
var SLastNodeSearch LastNodeSearch;

// NavigationPoint/CoverPoint/VantagePoint selection scoring tuneables...
var(MindNavScoring) float ScoringNavPointFORMCDistance;  // clamped maximum distance between navpoint and formation center
var(MindNavScoring) float ScoringNavPointFORMCDistanceScale;  // scale factor to divide navpoint-FORMC distance by
var(MindNavScoring) float ScoringCoverPawnDistance;  // clamped maximum distance between cover point and pawn's current location
var(MindNavScoring) float ScoringCoverPawnDistanceScale;  // scale factor to divide cover-pawn distance by
var(MindNavScoring) float ScoringCoverAdjacentDirection;  // amount to add to total score if cover point provides cover in a sector next to the threat direction sector
var(MindNavScoring) float ScoringCornerCoverHasVantage;  // amount to add to total score if the cover point is a corner point that has vantage
var(MindNavScoring) float ScoringHasVantage;	// amount to add to total score if the cover point has vantage

// AI soldiers want to keep the same relative locations when a formation moves (relative to the center of the formation).  We keep track
// of where the "ideal" location would be based on where the soldier was before the move order was given (relative to the formation center)
// and taking into account if the unit formation has rotated based on the "facing direction" of the unit at the new formation center...
var(MindNavScoring) float ScoringCoverNearFormationIdealDistance;  // clamped maximum distance between cover point and ideal formation location
var(MindNavScoring) float ScoringCoverNearFormationIdealDistanceScale;  // scale factor to divide cover-ideal distance by
var(MindNavScoring) float FearCostScale;  // scale factor to multiply NavigationPoint.FearCost by

// DEBUGGING ////////////////////////////////////////////////////////////

var Name PawnToWatch;
var String MyLogSelectName;

var transient AIDebugTracker	AITracker;

//////////////////////////////// Packed bools
var bool	bPreparingFire;
var bool	bBestTargetRelegated;
var bool	bFleeGrenades;				// Toggle fleeing grenades at all
var bool	bGrenadePanic;				// I'm in panic mode.
var bool	bFleeingGrenade;			// Used to know if we're already navigating toward a safe spot
var bool	bReturningGrenade;			// Used to know if we are currently returning grenade to sender
var bool	bDontInterruptMe;			// I'm in the middle of something important, so don't change states!
var bool	bEnemiesTooCloseForFFC;
var bool	bTargetQueueNeedsSort;
var bool	bMatchAttackLevels;
var bool	bRetainSubcontrollers;
var bool	bShouldAssault;
var bool	bLastCoverCheckFailed;
var bool	bDontLetMindTick;
var bool	bShiftFacingLeft;
var bool	bAtLeastOnePerfectCover;	// Used in FindBestDestination().
var bool	bAtLeastOnePartialCover;	// Used in FindBestDestination().
var bool	bAtLeastOneFurtherAway;		// Used in FindBestDestination().
var bool	bAntsyGermans;
var bool	bCanReportSuppressionStatus;
var bool	bUseScriptedTargets;
var bool	m_fTargetVisible;
var bool	m_fDisableAI;
var bool	m_fChangeTarget;
var bool	bLogSelect;
var bool	bUseAIDebugging;
var bool	bPendingFormationChange;
var config	bool NoShow;
//////////////////////////////// end Packed bools

/////////////////////////////////////////////////////////////////////////
// Basic Functions
/////////////////////////////////////////////////////////////////////////

native function InitializeAIDebugTracker();
native function FindBestDestination( out ActorLite CoverPoint, bool bIgnoreCover, bool bMustHaveVantage, bool bIveBeenFlanked, Array<vector> Threats, bool bEvalAssignedTargetUnit, Pawn Enemy, bool bUseFormationCache, vector SearchCenter, float SearchRadius, Array<ActorLite> ExcludeNavPoints, out byte bHasPerfectCover, out byte bHasPartialCover, optional out Vector DummyThreatLocation );
native function PrioritizeTargets();
native function int FindTargetInQueue( Pawn potentialTarget );
native function bool CoverNoLongerValid();
native function SetContactedTarget( int ndx );
native function bool CanSeeOrSuppress( Pawn Other, out Vector SeeLocation, out int bIsHeadShot, out Vector SuppressLocation, out Vector FailLoc, optional int Posture );
native function bool CanSeeOrSuppressFromPoint( Pawn Other, Vector FromLocation, out Vector SeeLocation, out int bIsHeadShot, out Vector SuppressLocation, out Vector FailLoc, optional int Posture );
native function ActorLite FindFarthestDestinationFromVector( vector loc, float radius, optional bool bRequireLOS, optional float cosFrustumCull );
native function BuildGrenadeExcludeList(array<ActorLite> ExcludeList, vector GrenadeLocation, float DamageRadius);
native function UpdateFatigue(Float DeltaTime);
native function InitTargetInfo( out TargetInfo targetInfo );

function PostBeginPlay()
{
	Super.PostBeginPlay();

	InitializeAIDebugTracker();
}

//---------------------------------------------------------
//	LogSelective
//---------------------------------------------------------
// Selective logging function.  Use this in place of Log() wherever possible.
// Using the "logselect" console command at runtime causes only those log messages
// that pertain to an individual pawn to be printed out.
//
function LogSelective( String msg )
{
	if ( bLogSelect )
	{ 
		if ( PawnToWatch == '' || PawnToWatch == Pawn.Name )
		{
			log( MyLogSelectName$": NAJ**** "$WGPawn.Name$" ["$GetStateName()$"]: "$msg, 'naj');
		}
		else if ( PawnToWatch == 'InfantryUSA' && Pawn.IsA( 'InfantryUSA' ) )
		{
			log( MyLogSelectName$": NAJ**** "$WGPawn.Name$" ["$GetStateName()$"]: "$msg, 'naj' );
		}
		else if ( PawnToWatch == 'InfantryGermany' && Pawn.IsA( 'InfantryGermany' ) )
		{
			log( MyLogSelectName$": NAJ**** "$WGPawn.Name$" ["$GetStateName()$"]: "$msg, 'naj' );
		}
	}
}

//---------------------------------------------------------
//	SetPawnToWatch
//---------------------------------------------------------
function SetPawnToWatch( Name APawnToWatch )
{
	if ( APawnToWatch != '' )
	{
		bLogSelect = true;
		Default.bLogSelect = true;
		PawnToWatch = APawnToWatch;
		Default.PawnToWatch = APawnToWatch;
	}
	else
	{
		bLogSelect = false;
		Default.bLogSelect = false;
	}

	FiringController.SetPawnToWatch( APawnToWatch );		
}

//---------------------------------------------------------
//	PrePossessTransfer
//---------------------------------------------------------
function PrePossessTransfer( Mind OldMind, MountController NewMC, FiringControllerInfantry NewFC, GrenadeFiringController NewGFC, NavigationController NewNC, AIDebugTracker NewAITracker, PathExclusionTracker NewExclusionTracker )
{
	local int i;

	MountController = NewMC;
	MountController.ResetController();

	FiringController = NewFC;
	GrenadeFiringController = NewGFC;
	NavigationController = NewNC;

	if ( NewAITracker != None )
	{
		AITracker = NewAITracker;
		AITracker.SetMind( self );  // this also calls InitializeTracker()
	}

	ExclusionTracker = NewExclusionTracker;
	ExclusionTracker.ClearList();

	///////////////////////////	
	// Copy this Mind's TargetQueue into the new Mind.
	TargetQueue.Length = OldMind.TargetQueue.Length;

	for( i=0; i < OldMind.TargetQueue.Length; ++i )
	{
		TargetQueue[i] = OldMind.TargetQueue[i];
	}

	Enemy = OldMind.Enemy;
	ndxEnemyInQueue = OldMind.ndxEnemyInQueue;
	FiringController.SetTarget( OldMind.Enemy );

	bUseAIDebugging = OldMind.bUseAIDebugging;
	///////////////////////////
}

//---------------------------------------------------------
//	Possess
//---------------------------------------------------------
function Possess(Pawn aPawn)
{
	Super.Possess(aPawn);

	Pawn.bNoTurnBody = false;

	Pawn.SetMovementPhysics();
	if (Pawn.Physics != PHYS_Walking)
		Pawn.SetPhysics(PHYS_Falling);

	ClientSwitchToBestWeapon();

	PawnName = aPawn.Name;
	WGPawn = WargamePawn( aPawn );

	if ( bUseAIDebugging && AITracker == None )
	{
		AITracker = new( None ) class'AIDebugTracker';		
	}		
	if ( MountController == None )
	{
		MountController = Spawn( class'MountController' );		
	}
	if ( NavigationController == None )
	{
		NavigationController = Spawn( NavigationControllerClass );		
	}
	if ( FiringController == None )
	{
		FiringController = Spawn( FiringControllerClass );		
	}
	if ( ExclusionTracker == None )
	{
		ExclusionTracker = Spawn( class'PathExclusionTracker' );
	}
	if ( SalutationsController == None && Level.NetMode == NM_Standalone && WGPawn.IsA( 'InfantryUSA' ) )
	{
		SalutationsController = Spawn( class'SalutationsController' );
		SalutationsController.Initialize( Self, WGPawn );
	}

	if ( GrenadeFiringController != None )
	{
		FiringController.SetGrenadeFiringController( GrenadeFiringController );
		GrenadeFiringController = None;	// Don't need it around anymore.
	}

	NavigationController.SetMind(Self);
	NavigationController.SetMountController( MountController );		
	MountController.SetNavigationController( NavigationController );
	FiringController.SetMind( Self );
	FiringController.SetNavController( NavigationController );
	FiringController.SetMountController( MountController );		
	FiringController.Initialize();

	AITracker.SetMind( Self );
	MountController.Possess(WGPawn);
	NavigationController.Possess(WGPawn);
	FiringController.Possess(aPawn);

	// Lock position to the pawn's position
	SetLocation( aPawn.Location );
	SetBase( aPawn );

	fApproachingTime = 0.0;

	TransitionToCombatReady();
}

//---------------------------------------------------------
//	UnPossess
//---------------------------------------------------------
function UnPossess()
{
	// if ( !bRetainSubcontrollers )  ???
	if ( FiringController != None )
	{
		FiringController.PrepareForDestroy();		
	}
	if ( NavigationController != None )
	{
		NavigationController.PrepareForDestroy();
	}

	Super.UnPossess();
}

//---------------------------------------------------------
//	StartJob
//---------------------------------------------------------
function StartJob( optional EJobType NewJob )
{
	// Override this in Mind subclasses.
	WGPawn.Job = NewJob;
	WGPawn.PlayWaiting();
}

//---------------------------------------------------------
//	NotifyFormationCenterChange
//---------------------------------------------------------
function NotifyFormationCenterChange()
{
	LogSelective( "NotifyFormationCenterChange GLOBAL. Queueing up the request for later." );
	bPendingFormationChange = true;
}

//---------------------------------------------------------
//	PrepareForFormationCenterChange
//---------------------------------------------------------
// Called for all FORMC changes.
function PrepareForFormationCenterChange()
{
	// Any time a new move order is given, clear the list of excluded nodes.
	ExclusionTracker.ClearList();

	LastAssignedTargetUnit = None;
	SetFlagValue( TargetOrderRulesInEffect, false );
}

//---------------------------------------------------------
//	RespondToPlayerUse
//---------------------------------------------------------
function RespondToPlayerUse() 
{
	if ( SalutationsController != None )
		SalutationsController.RespondToPlayerUse();
}

//---------------------------------------------------------
//	SetPlayerAddressingMe
//---------------------------------------------------------
function SetPlayerAddressingMe( bool bAddressing )
{
	if ( !bAddressing )
		return;

	SetFlagValue( PlayerIsTalkingToMe, bAddressing );
	WGPawn.LookAtPlayerOverShoulder( bAddressing );
	
	if ( IsTrue( PlayerIsTalkingToMe ) && IsTrue( StoppedAndIdle ) )
	{
		GotoState( 'RelaxedTalkingToPlayer' );
	}
}

//---------------------------------------------------------
//	IsNavigating
//---------------------------------------------------------
function bool IsNavigating()
{
	if ( NavigationController == None )
		return false;
	else
		return NavigationController.bIsNavigating;
}

//---------------------------------------------------------
//	ClaimNavPoint
//---------------------------------------------------------
function bool ClaimNavPoint( ActorLite NavPoint )
{
	local ActorLite LastNavPoint;

	LastNavPoint = WGPawn.MyClaimedNavPoint;

	if ( WGPawn.ClaimNavPoint( NavPoint ) )
	{
		TimeLastNoHadVantage = 0.0;
		TimeLastBlockedByFriendly = 0.0;
		BlockingFriendly = None;

		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.AddCoverPathNode( NavPoint );
			AITracker.SetMoveSuccess( true );
		}

		if ( LastNavPoint != WGPawn.MyClaimedNavPoint )
			ClearRelegations();

		return true;
	}
	else
		return false;
}


//---------------------------------------------------------
//	DisplayDebug
//---------------------------------------------------------
simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	local int i;

	Canvas.DrawColor.R = 255;
	Canvas.DrawColor.B = 0;
	Canvas.DrawColor.G = 0;
	//Super.DisplayDebug(Canvas,YL, YPos);

	Canvas.DrawText("MIND: "$Self.name$"  PAWN: "$WGPawn.Name, false);
	YPos += YL;
	Canvas.SetPos(4,YPos);

	Canvas.DrawColor.R = 255;
	Canvas.DrawColor.B = 255;
	Canvas.DrawColor.G = 255;
	Canvas.DrawText("STATE: "$GetStateName(), false, 0.9, 0.9);
	YPos += YL;
	Canvas.SetPos(4,YPos);
	

	//if ( !NoShow )
	//{
		Canvas.DrawColor.R = 255;
		Canvas.DrawColor.B = 0;
		Canvas.DrawColor.G = 0;
	
		Canvas.DrawText("     Unit: " $ WGPawn.MyUnit $ " Unit.Tag: " $ WGPawn.MyUnit.Tag, false, 0.9, 0.9);
		YPos += YL;
		Canvas.SetPos(4,YPos);

		for( i = 0; i < WorstThreats.Length; ++i )
		{
			Canvas.DrawText("     WorstThreat[" $ i $ "]: " $ WorstThreats[ i ].Target, false, 0.9, 0.9 );
			YPos += YL;
			Canvas.SetPos(4,YPos);
		}

		Canvas.DrawText("     ---- TargetQueue ----", false, 0.9, 0.9);
		YPos += YL;
		Canvas.SetPos(4,YPos);
		Canvas.DrawText("     Best Target Relegated: "$bBestTargetRelegated, false, 0.9, 0.9);
		YPos += YL;
		Canvas.SetPos(4,YPos);

		for( i = 0; i < TargetQueue.Length; ++i )
		{
			Canvas.DrawText("          Target: " $ TargetQueue[ i ].Target
				$ "    Priority: " $ TargetQueue[ i ].TargetPriority
				//$ "    DistP: " $ TargetQueue[ i ].TargetPriorityDistance
				//$ "    AttackLvl: " $ TargetQueue[ i ].ActualAttackLevel
				//$ " DistrctLvl: " $ TargetQueue[ i ].DistractionLevel
				//$ " ExposureToMe: " $ TargetQueue[ i ].TargetExposureToMe
				//$ " MyExposure: " $ TargetQueue[ i ].MyExposureToTarget
				$ " LstContact: "$TargetQueue[ i ].LastContactTime
				//$ " OutOfView: "$TargetQueue[ i ].TargetOutOfViewRating
				//$ " Surp: "$TargetQueue[ i ].TargetPrioritySurprisedBy
				//$ " Ignore: "$TargetQueue[ i ].bIgnored
				//$ " Releg: "$( Level.TimeSeconds < TargetQueue[ i ].RelegationTime )
				, false, 0.9, 0.9);
			YPos += YL;
			Canvas.SetPos(4,YPos);
		}

		Canvas.DrawText("     ---------------------", false, 0.9, 0.9);
		YPos += YL;
		Canvas.SetPos(4,YPos);
//	}

	if ( MountController != None )
		MountController.DisplayDebug( Canvas, YL, YPos );
	if ( FiringController != None )
		FiringController.DisplayDebug( Canvas, YL, YPos );
	if ( NavigationController != None )
		NavigationController.DisplayDebug( Canvas, YL, YPos );
}

//---------------------------------------------------------
//	DisplayDebugSpecial
//---------------------------------------------------------
simulated function DisplayDebugSpecial( HUD H )
{
	
	local int i;
	local vector LobNormal, vDest;

	//if( WGPawn.MyClaimedNavPoint != None )
	//{
	//	if (WGPawn.MyClaimedNavPoint.bIsNavigationPoint)
	//		H.Draw3DLine( Pawn.Location, NavigationPoint(WGPawn.MyClaimedNavPoint).Location, class'Canvas'.Static.MakeColor(64,64,0));
	//	else if (WGPawn.MyClaimedNavPoint.bIsNavigationPointLite)
	//		H.Draw3DLine( Pawn.Location, NavigationPointLite(WGPawn.MyClaimedNavPoint).Location, class'Canvas'.Static.MakeColor(64,64,0));
	//}

	for( i = 0; i < FiringController.GrenadeFireCtrl.TargetLobInfos.Length; ++i )
	{
		if (FiringController.GrenadeFireCtrl.TargetLobInfos[i].LobVector != vect(0,0,0))
		{
			LobNormal = Normal(FiringController.GrenadeFireCtrl.TargetLobInfos[ i ].LobVector);
			vDest = (WGPawn.Location + WGPawn.EyeHeight* vect(0,0,1));// * LobNormal;
			H.Draw3DLine( vDest, vDest+(LobNormal * 250), class'Canvas'.Static.MakeColor(0, 255, i * 32 ));
		}
	}

}

//---------------------------------------------------------
//	DontInterruptMe
//---------------------------------------------------------
event DontInterruptMe()
{
	bDontInterruptMe = true;
}

//---------------------------------------------------------
//	OKToInterruptMe
//---------------------------------------------------------
event OKToInterruptMe()
{
	local Name StateToGoto;

	bDontInterruptMe = false;

	if ( PendingState != '' )
	{				
		if ( GetStateName() != PendingState ) 
		{						
			StateToGoto = PendingState;			
		}
		else
		{
			LogSelective( "OKToInterruptMe(): Already in state "$PendingState );
		}

		PendingState = '';

		if ( StateToGoto != '' )
		{
			LogSelective( "OKToInterruptMe(): Going to "$StateToGoto );
			GotoState( StateToGoto );
			return;		// Warning: Don't put any code after GotoState().
		}
	}
}

//---------------------------------------------------------
//	IsUnitLeader
//---------------------------------------------------------
function bool IsUnitLeader()
{
	return WGPawn.MyUnit != None && WGPawn.MyUnit.Leader == WGPawn;
}

//---------------------------------------------------------
//	SetEnemy
//---------------------------------------------------------
function bool SetEnemy( Pawn newEnemy )
{
	//Log( " Mind::SetEnemy() newEnemy="$newEnemy, 'MP' );
	
	if ( WGPawn == None )
		return false;

	// Sanity check: Check that the 'enemy' is not actually on your own team!
	if ( newEnemy != None && WGPawn.PawnTeam == newEnemy.PawnTeam )
	{
		//log( "Mind::SetEnemy() Pawn "$WGPawn$" cannot set teammate "$newEnemy$" as his enemy!", 'MP' );
		return false;
	}

	// Last check: If the "notarget" console command has been entered, don't set human players as enemies.
	if ( newEnemy != None && newEnemy.IsHumanControlled() )
	{
		if ( gbxPlayerController( newEnemy.Controller ).bNeverEnemy )
			return false;
	}

	// If the battle is just starting, set the pawn to fully fatigued.
	if ( Enemy == None && newEnemy != None )
	{
		LogSelective( "Setting enemy "$newEnemy$" for the first time, jogging fatigue." );
		JogFatigue( WGPawn.FatigueJog_Rotation );
	}	

	if( newEnemy != Enemy )
	{
		Enemy = newEnemy;

		FiringController.SetTarget( newEnemy );

		// Reset the flag that we use for tracking the suppression status of our enemy.
		if ( Enemy == None )
		{
			LastEnemyUnit = None;
			SetInitialFlagValue( TargetSuppressed, false );
		}
		else if ( gbxPawn(newEnemy).MyUnit != None && gbxPawn(newEnemy).MyUnit != LastEnemyUnit )
		{
			LastEnemyUnit = gbxPawn(newEnemy).MyUnit;

			if (  gbxPawn(newEnemy).MyUnit.MyUnitController != None )
				SetInitialFlagValue( TargetSuppressed, (gbxPawn(newEnemy).MyUnit.MyUnitController.GetSuppressionLevel() == SL_SUPPRESSED ) );
			else
				SetInitialFlagValue( TargetSuppressed, false );
		}

		// GBX:PAD: Make sure to update the ground speed if these guys change their enemy.  If they have an enemy, we
		// don't want them to limp, but if they don't, they should go back to limping.
		WGPawn.UpdateGroundSpeed();

		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.AnalyzeEnemies();
		}
		return true;
	}

	if ( bUseAIDebugging && AITracker != None )
	{
		AITracker.AnalyzeEnemies();
	}
	return false;
}

//---------------------------------------------------------
//	ChangeMind
//---------------------------------------------------------
function gbxAIController ChangeMind( optional class<gbxAIController> NewMindClass ) 
{
	local Mind NewMind;
	local WargamePawn Temp;

	Self.Disable( 'Tick' );
	Self.Disable( 'Timer' );

	NavigationController.StopManeuvering();

	if ( NewMindClass == None )
		NewMindClass = class'Mind';
	
	WGPawn.bNoTurnBody = false;

	NewMind = Mind( Spawn( NewMindClass, Self.Owner ) );
	
	Self.bRetainSubcontrollers = true;

	// Always be in the "sighted" pose when changing from one Mind to another (unlike when changing from a ScriptedController to a Mind).
	WGPawn.SetWeaponAimedState( WAS_Sighted );

	// Transfer over all subcontrollers except the FiringController.
	NewMind.PrePossessTransfer( Self, MountController, None, FiringController.GetGrenadeFC(), NavigationController, AITracker, ExclusionTracker );	
	NewMind.Possess( WGPawn );
	
	// Destroy the FiringController.
	FiringController.Destroy();
	FiringController = None;

	if ( SalutationsController != None )
	{
		SalutationsController.Destroy();
		SalutationsController = None;
	}

	PostMindChangeTasks( NewMind );
	
	Temp = WGPawn;
	Self.Pawn = None;
	Self.WGPawn = None;
	
	Self.Destroy();

	NewMind.Timer();
	return NewMind;
}

// Extended by subclasses.
function PostMindChangeTasks( Mind NewMind ) 
{
}

//---------------------------------------------------------
//	SetDesiredDestination
//---------------------------------------------------------
function SetDesiredDestination( ActorLite CoverPoint, optional bool bMustLeaveCover )
{	
	LogSelective( "SetDesiredDestination() [global]: CoverPoint="$CoverPoint );
	if ( CoverPoint != None )
	{
		ClaimNavPoint( CoverPoint );  // claim the destination point
		LogSelective( "SetDesiredDestination(): Maneuvering to actor "$CoverPoint$" without cover, claimednavpoint="$WGPawn.MyClaimedNavPoint );
		NavigationController.ManeuverToActor( CoverPoint, true );
	}
}

//---------------------------------------------------------
//	NavigationPointStolen
//---------------------------------------------------------
event NavigationPointStolen(ActorLite NavPoint)
{
	LogSelective( "ERROR: NavigationPointStolen() [global]." );	
	
	if ( NavPoint != None )
	{
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.StartNewMove();
			AITracker.AddMoveReason( ReasonMove_CoverPointStolen );
			LastNodeSearch.MoveReason = ReasonMove_CoverPointStolen;
		}
		DecideDestAnywhere();
	}
}

//---------------------------------------------------------
//	RequestPlayGesture
//---------------------------------------------------------
// Make sure to override this in states where animation synch is important (i.e. FiringFromCover).
function bool RequestPlayGesture( Name GestureAnimName, bool bNoInterrupt )
{
	if ( GestureAnimName != '' )
		return WGPawn.PlayGestureAnim( GestureAnimName, bNoInterrupt );
}

//---------------------------------------------------------
//	DecideDestCore
//---------------------------------------------------------
function bool DecideDestCore( bool bRequireVantage, ActorLite NavPoint, Vector DummyThreatLoc, optional bool bMustLeaveCover )
{
	LogSelective( "DecideDestCore(): CoverPoint="$NavPoint$" ; DummyThreatLoc="$DummyThreatLoc );

	if ( bUseAIDebugging && AITracker != None )
	{
		if ( bRequireVantage )
		{
			AITracker.AddMoveReason( ReasonMove_DesireVantage );
			LastNodeSearch.MoveReason = ReasonMove_DesireVantage;
		}

		if ( IsTrue( IveBeenFlanked ) )
		{
			AITracker.AddMoveReason( ReasonMove_Flanked );
			LastNodeSearch.MoveReason = ReasonMove_Flanked;
		}
	}	
	
	if ( NavPoint == None )
	{
		LogSelective( "DecideDestCore(): No nav point found.  Failure." );
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.SetMoveSuccess( false );
		}			
		return false;
	}
		
	LogSelective( "DecideDestCore(): Claiming Nav point "$NavPoint.Name );
	SetDesiredDestination( NavPoint, bMustLeaveCover );
	return true;		
}

//---------------------------------------------------------
//	DecideDestElsewhereNew
//---------------------------------------------------------
function bool DecideDestElsewhereNew( bool bMustHaveVantage, optional bool bIsRepeat )
{
	local ActorLite NavPoint;
	local array<ActorLite> ExclusionList;
	local Vector DummyThreatLoc;
	local byte bPerfectCover, bPartialCover;

	LogSelective( "DecideDestElsewhereNew()." );

	if ( !bIsRepeat )
	{
		ExclusionTracker.AddToList( WGPawn.MyClaimedNavPoint );
	}
	ExclusionTracker.GetList( ExclusionList );
	FindBestDestination( NavPoint, false, bMustHaveVantage, IsTrue( IveBeenFlanked ), ThreatLocations, false, Enemy, true, vect(0,0,0), 0.0, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );

	LastNodeSearch.SearchType = NodeSearch_ElsewhereNew;
	LastNodeSearch.bMustLeaveCover = false;
	LastNodeSearch.bMustHaveVantage = bMustHaveVantage;
	LastNodeSearch.Other = None;

	return DecideDestCore( bMustHaveVantage, NavPoint, DummyThreatLoc );
}

//---------------------------------------------------------
//	DecideDestElsewhere
//---------------------------------------------------------
function bool DecideDestElsewhere( optional bool bIsRepeat )
{
	local ActorLite NavPoint;
	local array<ActorLite> ExclusionList;
	local Vector DummyThreatLoc;
	local byte bPerfectCover, bPartialCover;

	LogSelective( "DecideDestElsewhere()." );	
	
	ExclusionTracker.ClearList();
	
	if ( !bIsRepeat )
	{
		ExclusionTracker.AddToList( WGPawn.MyClaimedNavPoint );
	}
	ExclusionTracker.GetList( ExclusionList );
	FindBestDestination( NavPoint, false, false, IsTrue( IveBeenFlanked ), ThreatLocations, false, Enemy, true, vect(0,0,0), 0.0, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );

	LastNodeSearch.SearchType = NodeSearch_Elsewhere;
	LastNodeSearch.bMustLeaveCover = false;
	LastNodeSearch.Other = None;

	return DecideDestCore( false, NavPoint, DummyThreatLoc );
}

//---------------------------------------------------------
//	DecideDestAnywhere
//---------------------------------------------------------
function bool DecideDestAnywhere( optional bool bMustLeaveCover )
{
	local ActorLite NavPoint;
	local array<ActorLite> ExclusionList;
	local Vector DummyThreatLoc;
	local byte bPerfectCover, bPartialCover;

	LogSelective( "DecideDestAnywhere()." );	
	
	ExclusionTracker.ClearList();
	ExclusionTracker.GetList( ExclusionList );
	FindBestDestination( NavPoint, false, false, IsTrue( IveBeenFlanked ), ThreatLocations, false, Enemy, true, vect(0,0,0), 0.0, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );

	// This function is called for OrderMoves, so returning empty-handed is not an option.
	// If the search failed, do it again with a radius check instead of using the formation cache.
	if ( NavPoint == None && WGPawn.MyUnit != None && WGPawn.MyUnit.FormationCenter != None )
	{
		LogSelective( "DecideDestAnywhere(): WARNING!! Node search failed using formation cache, so doing radius-based search!" );
		FindBestDestination( NavPoint, false, false, IsTrue( IveBeenFlanked ), ThreatLocations, false, Enemy, false, GetLocation( WGPawn.MyUnit.FormationCenter ), 1500.0f, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );
	}

	LastNodeSearch.SearchType = NodeSearch_Anywhere;
	LastNodeSearch.bMustLeaveCover = bMustLeaveCover;
	LastNodeSearch.Other = None;

	return DecideDestCore( false, NavPoint, DummyThreatLoc, bMustLeaveCover );
}

//---------------------------------------------------------
//	DecideDestAnywhereHasPerfectCover
//---------------------------------------------------------
function bool DecideDestAnywhereHasPerfectCover()
{
	local ActorLite NavPoint;
	local array<ActorLite> ExclusionList;
	local Vector DummyThreatLoc;
	local byte bPerfectCover, bPartialCover;

	LogSelective( "DecideDestAnywhereHasPerfectCover()." );	
	
	ExclusionTracker.ClearList();
	ExclusionTracker.GetList( ExclusionList );
	FindBestDestination( NavPoint, false, false, IsTrue( IveBeenFlanked ), ThreatLocations, false, Enemy, true, vect(0,0,0), 0.0, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );

	// TBD: Decide whether to accept this node based on its cover potential.	
	if ( bPerfectCover != 1 )
	{
		LogSelective( "DecideDestAnywhereHasPerfectCover: NavPoint "$NavPoint$" does not provide perfect cover.  Doing nothing." );
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.AddMoveReason( ReasonMove_InsufficientCover );
			AITracker.SetMoveSuccess( false );
		}
		return false;
	}
	
	LastNodeSearch.SearchType = NodeSearch_AnywhereHasCover;
	LastNodeSearch.Other = None;

	return DecideDestCore( false, NavPoint, DummyThreatLoc );
}

//---------------------------------------------------------
//	DecideDestAnywhereForgetCover
//---------------------------------------------------------
function bool DecideDestAnywhereForgetCover( optional bool bMustHaveVantage )
{
	local ActorLite NavPoint;
	local array<ActorLite> ExclusionList;
	local Vector DummyThreatLoc;
	local byte bPerfectCover, bPartialCover;

	LogSelective( "DecideDestAnywhereForgetCover()." );

	ExclusionTracker.ClearList();
	ExclusionTracker.GetList( ExclusionList );
	
	FindBestDestination( NavPoint, true, false, false, ThreatLocations, false, Enemy, true, vect(0,0,0), 0.0, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );

	// It's REALLY important that this function not return empty-handed; if FBD() failed, try it again without using the node cache.
	if ( NavPoint == None && WGPawn.MyUnit.FormationCenter != None )
		FindBestDestination( NavPoint, true, bMustHaveVantage, false, ThreatLocations, false, Enemy, false, GetLocation( WGPawn.MyUnit.FormationCenter ), 2.0f*WGPawn.MyUnit.FormationRadius, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );

	LastNodeSearch.SearchType = NodeSearch_AnywhereForgetCover;
	LastNodeSearch.bMustLeaveCover = false;
	LastNodeSearch.bMustHaveVantage = bMustHaveVantage;
	LastNodeSearch.Other = None;

	return DecideDestCore( false, NavPoint, DummyThreatLoc );
}

//---------------------------------------------------------
//	DecideDestElsewhereForgetCover
//---------------------------------------------------------
function bool DecideDestElsewhereForgetCover( optional bool bMustHaveVantage )
{
	local ActorLite NavPoint;
	local array<ActorLite> ExclusionList;
	local Vector DummyThreatLoc;
	local byte bPerfectCover, bPartialCover;

	LogSelective( "DecideDestElsewhereForgetCover()." );

	ExclusionTracker.AddToList( WGPawn.MyClaimedNavPoint );
	ExclusionTracker.GetList( ExclusionList );
	
	FindBestDestination( NavPoint, true, false, false, ThreatLocations, false, Enemy, true, vect(0,0,0), 0.0, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );

	LastNodeSearch.SearchType = NodeSearch_AnywhereForgetCover;
	LastNodeSearch.bMustLeaveCover = false;
	LastNodeSearch.bMustHaveVantage = bMustHaveVantage;
	LastNodeSearch.Other = None;

	return DecideDestCore( false, NavPoint, DummyThreatLoc );

}

//---------------------------------------------------------
//	DecideDestApproaching
//---------------------------------------------------------
function bool DecideDestApproaching( Actor OtherActor, Vector OtherMovementDirection )
{
	local ActorLite NavPoint;
	local array<ActorLite> ExclusionList;
	local Vector DummyThreatLoc;
	local Vector NewCenter;
	local ActorLite OnePoint;
	local float SqDistance;
	local Vector v_dir, v_temp;
	local Vector NavLoc;
	local int index;
	local vector vPawnDir, vOtherActorDir, vCross;
	local rotator rTemp;
	local bool bIsOnLeftSide;
	local byte bPerfectCover, bPartialCover;

	LogSelective( "DecideDestApproaching()." );

	// determine if the Pawn is to the left or right of the approaching actor...
	vPawnDir = Normal(WGPawn.Location - OtherActor.Location);  // direction from other actor to pawn
	vOtherActorDir = Normal(Vector(OtherActor.Rotation));  // direction other actor is facing

	vCross = vPawnDir cross vOtherActorDir;
	if (vCross.Z >= 0)
		bIsOnLeftSide = true;
	else
		bIsOnLeftSide = false;

	if (bIsOnLeftSide)
	{
		// pick a point to the left of the approaching actor...
		rTemp = OtherActor.Rotation;
		rTemp.Yaw = (rTemp.Yaw - 16384) & 65535;
		vOtherActorDir = Normal(Vector(rTemp));
	}
	else
	{
		// pick a point to the right of the approaching actor...
		rTemp = OtherActor.Rotation;
		rTemp.Yaw = (rTemp.Yaw + 16384) & 65535;
		vOtherActorDir = Normal(Vector(rTemp));
	}

	// determine the center point for the FindBestDestination() call...
	NewCenter = OtherActor.Location + (vOtherActorDir * (OtherActor.CollisionRadius + (4 * WGPawn.CollisionRadius)));

	ExclusionTracker.ClearList();

	// temporarily block nodes between the Pawn and the approaching actor...
	if (NavigationController != None)
	{
		SqDistance = VSizeSquared(OtherActor.Location - WGPawn.Location);
		v_dir = Normal(OtherActor.Location - WGPawn.Location);

		if (NavigationController.OneTimeBlockedNodes.Length > 0)
			NavigationController.OneTimeBlockedNodes.Remove(0, NavigationController.OneTimeBlockedNodes.Length);

		for (OnePoint=Level.NavigationPointList; OnePoint!=None; OnePoint=OnePoint.nextNavigationPoint)
		{
			NavLoc = GetLocation( OnePoint );

			if (VSizeSquared(NavLoc - WGPawn.Location) < SqDistance)
			{
				v_temp = Normal(NavLoc - WGPawn.Location);

				if ((v_dir dot v_temp) > 0.866)  // 30 degrees
				{
					index = NavigationController.OneTimeBlockedNodes.Length;
					NavigationController.OneTimeBlockedNodes.Length = index + 1;
					NavigationController.OneTimeBlockedNodes[index] = OnePoint;

				}

				if ((v_dir dot v_temp) > 0)  // 180 degrees
				{
					ExclusionTracker.AddToList( OnePoint );  // exclude navigation points in front of the tank
				}
			}
		}
	}

	ExclusionTracker.GetList( ExclusionList );

	FindBestDestination( NavPoint, false, false, false, ThreatLocations, false, Enemy, false, NewCenter, WGPawn.MyUnit.FormationRadius * 2.0f, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );

	if (NavPoint == None)  // search failed, try the other side of the approaching vehicle...
	{
		if (!bIsOnLeftSide)  // if first attempt was on right, try the left side now...
		{
			// pick a point to the left of the approaching actor...
			rTemp = OtherActor.Rotation;
			rTemp.Yaw = (rTemp.Yaw - 16384) & 65535;
			vOtherActorDir = Normal(Vector(rTemp));
		}
		else  // else, first attempt was on the left, try the right side now...
		{
			// pick a point to the right of the approaching actor...
			rTemp = OtherActor.Rotation;
			rTemp.Yaw = (rTemp.Yaw + 16384) & 65535;
			vOtherActorDir = Normal(Vector(rTemp));
		}

		// determine the center point for the FindBestDestination() call...
		NewCenter = OtherActor.Location + (vOtherActorDir * (OtherActor.CollisionRadius + (4 * WGPawn.CollisionRadius)));

		// try again with the new NewCenter...
		FindBestDestination( NavPoint, false, false, false, ThreatLocations, false, Enemy, false, NewCenter, WGPawn.MyUnit.FormationRadius * 2.0f, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );

		if (NavPoint == None)  // search failed, try to the rear of the approaching vehicle...
		{
			rTemp = OtherActor.Rotation;
			rTemp.Yaw = (rTemp.Yaw + 32768) & 65535;
			vOtherActorDir = Normal(Vector(rTemp));

			// determine the center point for the FindBestDestination() call...
			NewCenter = OtherActor.Location + (vOtherActorDir * (OtherActor.CollisionRadius + (4 * WGPawn.CollisionRadius)));

			// try again with the new NewCenter...
			FindBestDestination( NavPoint, false, false, false, ThreatLocations, false, Enemy, false, NewCenter, WGPawn.MyUnit.FormationRadius * 2.0f, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );
		}
	}

	ExclusionTracker.ClearList();

	if (NavPoint != None)
	{
		LastNodeSearch.SearchType = NodeSearch_Approaching;
		LastNodeSearch.bMustLeaveCover = false;
		LastNodeSearch.Other = OtherActor;
		LastNodeSearch.MovementDirection = OtherMovementDirection;

		return DecideDestCore( false, NavPoint, DummyThreatLoc );
	}

	return false;
}

//---------------------------------------------------------
//	DecideDestBetterCover
//---------------------------------------------------------
function bool DecideDestBetterCover( bool bMustHaveVantage, optional bool bIsRepeat )
{
	local ActorLite NavPoint;
	local array<ActorLite> ExclusionList;
	local Vector DummyThreatLoc;//, FORMC;
	local byte bPerfectCover, bPartialCover;
	
	LogSelective( "DecideDestBetterCover()." );

	ExclusionTracker.ClearList();
	
	if ( WGPawn.MyUnit == None || WGPawn.MyUnit.FormationCenter == None )
	{
		LogSelective( "DecideDestBetterCover: ERROR: Null Unit or FORMC" );
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.SetMoveSuccess( false );
		}
		return false;
	}

	if ( !bIsRepeat )
	{
		ExclusionTracker.AddToList( WGPawn.MyClaimedNavPoint );
	}
	ExclusionTracker.GetList( ExclusionList );
	FindBestDestination( NavPoint, false, bMustHaveVantage, IsTrue( IveBeenFlanked ), ThreatLocations, false, Enemy, true, vect(0,0,0), 0.0, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );

	LogSelective( "DecideDestBetterCover: CP: "$NavPoint );
	if ( NavPoint == None )
	{
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.SetMoveSuccess( false );
		}
		return false;
	}
	
	//FORMC = GetLocation( WGPawn.MyUnit.FormationCenter );
	
	// If I haven't been flanked, I can afford to be choosy; 
	// don't actually accept this point unless it provides at least partial cover.
	// GBX:naj - No, require *perfect* cover, otherwise, you'll see pawns abandon good cover spots to go out into the open.
	//if ( !bIveBeenFlanked && bPerfectCover == 0 && bPartialCover == 0 )
	if ( IsFalse( IveBeenFlanked ) && bPerfectCover == 0 )
	{
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.AddMoveReason( ReasonMove_InsufficientCover );
			AITracker.SetMoveSuccess( false );
		}
		LogSelective( "DecideDestBetterCover: CP does not provide perfect cover, so why go there?" );
		return false;
	}
	
	LastNodeSearch.SearchType = NodeSearch_BetterCover;
	LastNodeSearch.bMustLeaveCover = false;
	LastNodeSearch.bMustHaveVantage = bMustHaveVantage;
	LastNodeSearch.Other = None;

	return DecideDestCore( false, NavPoint, DummyThreatLoc );				
}

//---------------------------------------------------------
//	DecideDestBetterVantageWithCover
//---------------------------------------------------------
function bool DecideDestBetterVantageWithCover()
{
	local ActorLite NavPoint;
	local array<ActorLite> ExclusionList;
	local Vector DummyThreatLoc;
	local Pawn FindDestEnemy;
	//local float ExpandedRadius;
	local byte bPerfectCover, bPartialCover;
	local bool bEvaluateAssignedTargetUnit;
	
	LogSelective( "DecideDestBetterVantageWithCover()." );

	if ( WGPawn.MyUnit == None || WGPawn.MyUnit.FormationCenter == None )
	{
		LogSelective( "DecideDestBetterVantageWithCover: ERROR: Null Unit or FORMC" );
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.SetMoveSuccess( false );
		}
		return false;
	}

	if ( IsTrue( TargetOrderRulesInEffect ))
	{
		bEvaluateAssignedTargetUnit = true;
		FindDestEnemy = None;
	}
	else
	{
		bEvaluateAssignedTargetUnit = false;
		FindDestEnemy = Enemy;
	}

	ExclusionTracker.AddToList( WGPawn.MyClaimedNavPoint );
	ExclusionTracker.GetList( ExclusionList );
	FindBestDestination( NavPoint, false, true, IsTrue( IveBeenFlanked ), ThreatLocations, bEvaluateAssignedTargetUnit, FindDestEnemy, true, vect(0,0,0), 0.0, ExclusionList, bPerfectCover, bPartialCover, DummyThreatLoc );

	LogSelective( "DecideDestBetterVantageWithCover: CP: "$NavPoint );
	// We really should try harder if the node search came back empty-handed.  Expand the radius and try again.
	/*
	if ( NavPoint == None && WGPawn.MyUnit.FormationCenter != None && IsTrue( TargetOrderRulesInEffect ) )		
	{
		LogSelective( "DecideDestBetterVantageWithCover: Trying again with an expanded radius." );
		ExpandedRadius = Min( 2.0f*WGPawn.MyUnit.FormationRadius, MaxRadiusForBetterVantageSearch );
		ExpandedRadius = Max( ExpandedRadius, WGPawn.MyUnit.FormationRadius );
		FindBestDestination( NavPoint, false, true, IsTrue( IveBeenFlanked ), ThreatLocations, bEvaluateAssignedTargetUnit, FindDestEnemy, false, GetLocation( WGPawn.MyUnit.FormationCenter ), ExpandedRadius, ExclusionList, bPerfectCover, bPartialCover, 0.3f, DummyThreatLoc );

		if ( NavPoint == None )
		{
			LogSelective( "DecideDestBetterVantageWithCover: No nav point found the second time, either." );
		}
	}
	else
	{
		LogSelective( "DecideDestBetterVantageWithCover: Couldn't do an expanded radius re-try.  FormationCenter=="$WGPawn.MyUnit.FormationCenter$" ; TargetOrderRulesInEffect=="$IsTrue( TargetOrderRulesInEffect ) );
	}
	*/
	
	if ( NavPoint == None )
	{
		LogSelective( "DecideDestBetterVantageWithCover: NULL nav point.  Failure." );		

		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.SetMoveSuccess( false );
		}
		return false;
	}
	// If I haven't been flanked, I can afford to be choosy; 
	// don't actually accept this point unless it provides at least partial cover.
	// GBX:naj - No, require *perfect* cover, otherwise, you'll see pawns abandon good cover spots to go out into the open.
	else if ( IsFalse( IveBeenFlanked ) && bPerfectCover == 0 )
	{
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.AddMoveReason( ReasonMove_InsufficientCover );
			AITracker.SetMoveSuccess( false );
		}
		LogSelective( "DecideDestBetterVantageWithCover: CP does not provide perfect cover, so why go there?" );
		ExclusionTracker.AddToList( NavPoint );
		return false;
	}
	
	LastNodeSearch.SearchType = NodeSearch_BetterVantageWithCover;
	LastNodeSearch.bMustLeaveCover = false;
	LastNodeSearch.bMustHaveVantage = true;
	LastNodeSearch.Other = None;

	if ( Level.Game.GameReplicationInfo.GameType != GT_MULTIPLAYER && Level.Game.IsPawnOnSameTeamAsPlayer(WGPawn) && !IsFrenzied() )
	{
		SetFlagTrueTimed( HasExtendedDeadlockProtection, 10.0f );
	}

	return DecideDestCore( false, NavPoint, DummyThreatLoc );
}

//---------------------------------------------------------
//	RepeatLastNodeSearch
//---------------------------------------------------------
function RepeatLastNodeSearch()
{
	LogSelective( "RepeatLastNodeSearch()." );

	// Do NOT repeat node searches when these pawns are firing at scripted targets.
	if ( bUseScriptedTargets )
		return;

	if (	LastNodeSearch.SearchType == NodeSearch_Anywhere /*|| 
			LastNodeSearch.SearchType == NodeSearch_AnywhereHasCover || 
			LastNodeSearch.SearchType == NodeSearch_BetterCover*/ )
	{
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.StartNewMove();
			AITracker.AddMoveReason( LastNodeSearch.MoveReason );
		}

		switch( LastNodeSearch.SearchType )
		{
			case NodeSearch_Anywhere:
				DecideDestAnywhere( LastNodeSearch.bMustLeaveCover );
				break;
			/*
			case NodeSearch_AnywhereHasCover:
				DecideDestAnywhereHasPerfectCover();
				break;	
			case NodeSearch_BetterCover:
				DecideDestBetterCover( LastNodeSearch.bMustHaveVantage, true );
				break;
			*/
		}
	}
}

/////////////// UTILITY FUNCTIONS FOR DETERMINING COVER /////////////////////////////////////////////////////////////////

//---------------------------------------------------------
//	HasAnyStandingCover
//---------------------------------------------------------
function bool HasAnyStandingCover( ActorLite NavPoint )
{
	local byte CoverBits;

	if ( NavPoint.bIsNavigationPoint )
	{
		CoverBits = NavigationPoint( NavPoint ).CoverBits[2];
	}
	else
	if ( NavPoint.bIsNavigationPointLite )
	{
		CoverBits = NavigationPointLite( NavPoint ).CoverBits[2];
	}

	return ( CoverBits != 0x0 );
}

//---------------------------------------------------------
//	HasAnyCrouchedCover
//---------------------------------------------------------
function bool HasAnyCrouchedCover( ActorLite NavPoint )
{
	local byte CoverBits;

	if ( NavPoint.bIsNavigationPoint )
	{
		CoverBits = NavigationPoint( NavPoint ).CoverBits[1];
	}
	else
	if ( NavPoint.bIsNavigationPointLite )
	{
		CoverBits = NavigationPointLite( NavPoint ).CoverBits[1];
	}

	return ( CoverBits != 0x0 );
}

//---------------------------------------------------------
//	HasAnyLowCover
//---------------------------------------------------------
function bool HasAnyLowCover( ActorLite NavPoint )
{
	local byte CoverBits;

	if ( NavPoint == None )
	{
		return false;
	}
	if ( NavPoint.bIsNavigationPoint )
	{
		CoverBits = NavigationPoint( NavPoint ).CoverBits[0];
	}
	else
	if ( NavPoint.bIsNavigationPointLite )
	{
		CoverBits = NavigationPointLite( NavPoint ).CoverBits[0];
	}

	return ( CoverBits != 0x0 );
}

//---------------------------------------------------------
//	ProvidesCoverFrom
//---------------------------------------------------------
function bool ProvidesCoverFrom( Vector ThreatDir, ActorLite NavPoint, int Posture )
{
	if ( NavPoint == None )
	{
		return false;
	}

	else if ( NavPoint.bIsNavigationPoint )
	{
		return ( NavigationPoint( NavPoint ).ProvidesCoverFrom( ThreatDir, Posture ) );
	}
	else if ( NavPoint.bIsNavigationPointLite )
	{
		return ( NavigationPointLite( NavPoint ).ProvidesCoverFrom( ThreatDir, Posture ) );
	}
	else
		return false;
}

//---------------------------------------------------------
//	ProvidesStandingCoverFrom
//---------------------------------------------------------
function bool ProvidesStandingCoverFrom( Vector ThreatDir, ActorLite NavPoint )
{
	return ProvidesCoverFrom( ThreatDir, NavPoint, 2 );
}

//---------------------------------------------------------
//	ProvidesCrouchedCoverFrom
//---------------------------------------------------------
function bool ProvidesCrouchedCoverFrom( Vector ThreatDir, ActorLite NavPoint )
{
	local bool bResult;
	bResult = ProvidesCoverFrom( ThreatDir, NavPoint, 1 );

	//LogSelective( "ProvidesCrouchedCoverFrom: "$bResult$", ThreatDir="$ThreatDir$" ; NavPoint="$NavPoint );
	return bResult;
}

//---------------------------------------------------------
//	ProvidesLowCoverFrom
//---------------------------------------------------------
function bool ProvidesLowCoverFrom( Vector ThreatDir, ActorLite NavPoint )
{
	local bool bResult;
	bResult = ProvidesCoverFrom( ThreatDir, NavPoint, 0 );

	//LogSelective( "ProvidesLowCoverFrom: "$bResult$", ThreatDir="$ThreatDir$" ; NavPoint="$NavPoint );
	return bResult;
}

//---------------------------------------------------------
//	ProvidesLowOrCrouchedCoverFrom
//---------------------------------------------------------
function bool ProvidesLowOrCrouchedCoverFrom( Vector ThreatDir, ActorLite NavPoint )
{
	local bool bResult;
	bResult = ( ProvidesLowCoverFrom( ThreatDir, NavPoint ) || ProvidesCrouchedCoverFrom( ThreatDir, NavPoint ) );

	//LogSelective( "ProvidesLowOrCrouchedCoverFrom: "$bResult$", ThreatDir="$ThreatDir$" ; NavPoint="$NavPoint );
	return bResult;
}

//---------------------------------------------------------
//	IsCoveredAtThisNode - CALLED BY OUTSIDERS
//---------------------------------------------------------
event bool IsCoveredAtThisNode( ActorLite aNode )
{
	// Conditions:
	// 1) aNode is the Pawn's claimed nav point;
	// 2) The Pawn is not moving or is within 25 units of the node;
	// 3) The FiringController is in FiringFromCover.

	if ( WGPawn.MyClaimedNavPoint != aNode )
	{
		return false;
	}
	else if ( /*!IsInState( 'RelaxedAtCorner' ) &&*/ !IsInState( 'FiringFromCover' ) )
	{
		return false;
	}
	else if ( !NavigationController.bIsNavigating )
	{
		return true;
	}
	else if ( VSizeIgnoreZ( WGPawn.Location - GetLocation( aNode ) ) <= 25.0 )
	{
		return true;
	}
	else
	{
		return false;
	}
}

//---------------------------------------------------------
//	NotifyTeammateShootingAtTarget
//---------------------------------------------------------
function NotifyTeammateShootingAtTarget( gbxPawn Teammate, gbxPawn theTarget )
{
	// TODO: Make sure we don't ignore this target.
	AddTarget( theTarget, true );
}

//---------------------------------------------------------
//	NotifyPreparingToFire
//---------------------------------------------------------
// Reduce the pawn's chances of noticing sneaking enemies when firing shots.
function NotifyPreparingToFire( bool bPreparing, optional gbxPawn IntendedTarget )
{
	bPreparingFire = bPreparing;

	if ( bPreparingFire )
	{
		SurpriseCosThetaMax = SurpriseCosThetaMax_Firing;
		SurpriseCosThetaMin = SurpriseCosThetaMin_Firing;

		if ( IntendedTarget != None )
		{
			WGPawn.MyUnit.NotifyTeammatesOfTarget( WGPawn, IntendedTarget );
		}
	}	
}

//---------------------------------------------------------
//	NotifyPawnIsShooting
//---------------------------------------------------------
event NotifyPawnIsShooting()
{
	// Clear the exclusion list only if we're stopped at a nav point.
	if ( !NavigationController.bIsNavigating )
		ExclusionTracker.ClearList();

	// Clear the target-failure information, because clearly nothing is hindering our shot.
	TimeLastBlockedByFriendly = 0.0;
	TimeLastNoHadVantage = 0.0;
	BlockingFriendly = None;

	if ( bUseAIDebugging && AITracker != None )
	{
		AITracker.AddFiringFactor( Firing_ShotOK );
	}

	SetInitialFlagValue( VantageLost, false );
	SetInitialFlagValue( BeingBlockedByPlayer, false );
	
	if ( WGPawn.MyUnit != None )
	{
		if ( HasTargetOrder() && WGPawn.MyUnit.IsInTargetUnit( gbxPawn( Enemy ) ) )
		{
			TimeLastShotAtAssignedUnit = Level.TimeSeconds;
		}
	}
}

//---------------------------------------------------------
//	HasBeenShootingWell
//---------------------------------------------------------
function bool HasBeenShootingWell()
{
	return ( IsFalse( VantageLost ) );
}

//---------------------------------------------------------
//	HasHadVantageProblems
//---------------------------------------------------------
function bool HasHadVantageProblems()
{
	return ( IsTrue( VantageLost ) && TimeSinceRaised( VantageLost ) > 5.0 );
}

//---------------------------------------------------------
//	TimeLastShotAtAssignedUnit
//---------------------------------------------------------
function float GetTimeLastShotAtAssignedUnit()
{
	return TimeLastShotAtAssignedUnit;
}

//---------------------------------------------------------
//	HasVantageOnUnit
//---------------------------------------------------------
function bool HasVantageOnUnit( Unit aUnit )
{
	local int iEnemyUnitMember, iTarget;

	if( aUnit == None || aUnit.bDeleteMe )
	{
		return false;
	}

	// I have vantage on a unit if at least one of the unit's members is in my target queue and I have exposure on that member.

	// TODO argh painful O(N^2) algorithm. Maybe identify vantaged units during CalculateTargetPriorities() and store for later access here.

	for( iEnemyUnitMember = 0; iEnemyUnitMember < aUnit.NumMembers; ++iEnemyUnitMember )
	{
		for( iTarget = 0; iTarget < TargetQueue.Length; ++iTarget )
		{
			if( TargetQueue[ iTarget ].Target == aUnit.Members[ iEnemyUnitMember ] &&
				TargetQueue[ iTarget ].TargetExposureToMe > 0 )
			{
/*				Log( name $ "<" $ GetStateName() $ ">.HasVantageOnUnit( " $ aUnit $ " ) found known target " $ TargetQueue[ iTarget ].Target $
					" with exposure " $ TargetQueue[ iTarget ].TargetExposureToMe, 'unit' );
*/
				return true;
			}
		}
	}

	return false;
}

//---------------------------------------------------------
//	GetTargetExposure
//---------------------------------------------------------
native function float GetTargetExposure( Pawn aTarget );

//---------------------------------------------------------
//	PostNetBeginPlay
//---------------------------------------------------------
function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();

	Level.MessageManager.AddListener( Self );
}

//---------------------------------------------------------
//	GetFiringController
//---------------------------------------------------------
function FiringControllerBase GetFiringController()
{
	return FiringController;
}

//---------------------------------------------------------
//	ReplaceFiringController
//---------------------------------------------------------
function ReplaceFiringController( FiringControllerInfantry NewFC )
{
	FiringController = NewFC;
	FiringController.SetMind( Self );
	FiringController.Possess( WGPawn );
}

//---------------------------------------------------------
//	GetMountController
//---------------------------------------------------------
function MountController GetMountController()
{
	return MountController;	// May be None
}

//---------------------------------------------------------
//	PawnDied
//---------------------------------------------------------
function PawnDied(Pawn P)
{
	local PerceptionPawnDied percep;

//	Log( Name $ "(" $ Pawn.Name $ ").PawnDied( " $ P $ " )", 'Mind' );

	Super.PawnDied( P );

	if( P != WGPawn )
	{
		Log( "WARNING: " $ Name $ "(" $ Pawn.Name $ ").PawnDied( " $ P $ " ) called for P != WGPawn.", 'Mind' );
		return;
	}

	percep = new( None ) class'PerceptionPawnDied'; // GBX:naj - modified 3/11/04
	percep.PawnDied = P;
	percep.Killer = MyKiller;

	P.PostGBXMessage( percep );

	// Pawn should leave unit.
	if ( WGPawn != None && WGPawn.MyUnit != None )
	{
		WGPawn.MyUnit.RemoveMember( WGPawn );
	}

	Destroy();
}

function WasKilledBy(Controller Other)
{
	if (Other.Pawn != None)
		MyKiller = Other.Pawn;
	else
		MyKiller = None;
}


//---------------------------------------------------------
//	Destroyed
//---------------------------------------------------------
function Destroyed()
{
	Level.MessageManager.RemoveListener( Self );

	Disable( 'Tick' );
	Disable( 'Timer' );

	if (TargetQueue.Length > 0)
		TargetQueue.Remove(0, TargetQueue.Length);

	WGPawn = None;  // prevent references to/in destroyed objects

	if ( !bRetainSubcontrollers )
	{
		if ( FiringController != None )
		{
			FiringController.Destroy();
			FiringController = None;  // prevent references to/in destroyed objects
		}
		
		if ( NavigationController != None )
		{
			NavigationController.Destroy();
			NavigationController = None;  // prevent references to/in destroyed objects
		}

		if ( MountController != None )
		{
			MountController.Destroy();
			MountController = None;    // prevent references to/in destroyed objects
		}

		if ( ExclusionTracker != None )
		{
			ExclusionTracker.Destroy();
			ExclusionTracker = None;    // prevent references to/in destroyed objects
		}

		if ( SalutationsController != None )
		{
			SalutationsController.Destroy();
			SalutationsController = None;  // prevent references to/in destroyed objects
		}
		// delete AITracker?  How?
	}

	Super.Destroyed();
}

//---------------------------------------------------------
//	Timer
//---------------------------------------------------------
function Timer()
{
	if(TimerRate != TimerInterval)
		SetTimer( TimerInterval, true );

	if( Pawn == None || Pawn.bDeleteMe || WGPawn == None || WGPawn.MyUnit == None || WGPawn.MyUnit.bDeleteMe )
	{
		return;
	}

	UpdateActualAttackLevels();
	UpdateForgetfulness();	

	// Deal with finished goals and empty queues.
	if( IsTargetDead() || IsTargetNoTarget() )
	{
		RemoveTargetFromQueue( Enemy );
		SetEnemy( None );
		FiringController.SetTarget( None );
	}

	// Check if a prior Assault command is still valid.
	if ( bShouldAssault && !IsInState( 'Assaulting' ) )
	{
		if ( WGPawn.MyUnit.AssignedTargetUnit == None || WGPawn.MyUnit.AssignedTargetUnit.GetNumLivingMembers() == 0 )
		{
			StopAssault();
		}
	}

	// Occasionally force a re-sort of the target and destination queues by setting their "needs sort" flags.
	if( Level.TimeSeconds > TimeLastTargetSort + ForceTargetSortInterval )
	{
		bTargetQueueNeedsSort = true;
	}

	// Sort queues as necessary.
	if ( bUseScriptedTargets )
	{
		SetEnemy( m_aTargetPawn );
	}
	else if( bTargetQueueNeedsSort )
	{
		PrioritizeTargets();
		
		// Assign best Target.
		if( ndxEnemyInQueue >= 0 && ndxEnemyInQueue < TargetQueue.Length )
		{
			SetEnemy( TargetQueue[ ndxEnemyInQueue ].Target );
		}
		else
		{
			SetEnemy( None );
		}

		// Assign worst threat.
		if( TargetQueue.Length > 0 )
		{
			FindWorstThreats();
		}
		else if ( WorstThreats.Length > 0 )
		{
			WorstThreats.Remove( 0, WorstThreats.Length );
			ThreatLocations.Remove( 0, ThreatLocations.Length );
		}

		UpdateFlankAlarm();
		AnnounceTargetPriorities();
		UpdateEnemySuppressionKnowledge();
		CheckDeadTeammateStatus();
	}

	///////// Update miscellaneous flags.
	if ( IsInCombat() || Enemy != None || IsNavigating() )
		SetFlagValue( StoppedAndIdle, false );			
	else
		SetFlagValue( StoppedAndIdle, true );

	if ( IsTrue( HasExtendedDeadlockProtection ) )
	{
		// No extended deadlock protection if not in the middle of movement, if frenzied, or if the pawn has been flanked.
		if ( !IsNavigating() || IsTrue( IveBeenFlanked ) || IsFrenzied() )
			SetFlagValue( HasExtendedDeadlockProtection, false );	
	}
	///////// End update miscellaneous flags.

	if ( !bDontInterruptMe )
	{
		DecideState();
		DecideWeaponAim();

		if( !IsInState('FiringFromCover') )
		{
			DecidePosture();
			DecideMaxSpeed();
		}
		
		DecideFacingPolicy();

		FiringController.Think(); // SJP: This just passes through to the grenade firing controller right now.
	}
}


//---------------------------------------------------------
//	UpdateFlankAlarm
//---------------------------------------------------------
function UpdateFlankAlarm()
{
	// Has the flank alarm been activated?  See if it's time to shut it off.
	if ( IsTrue( IveBeenFlanked ) )
	{
		if ( TimeSinceRaised( IveBeenFlanked ) > FlankAlarmDuration )
		{
			if ( !CoverNoLongerValid() && !FiringController.VantageNoLongerValid() )	// if cover is valid		
				SetFlagValue( IveBeenFlanked, false );
		}
	}
	else
	{
		// See if we should activate the flank alarm.
		if ( Enemy != None && WGPawn.MyUnit != None )
		{
			if ( WGPawn.MyUnit.MyUnitController.PawnIsOnUnitFlank( gbxPawn( Enemy ) ) )
			{
				SetFlagValue( IveBeenFlanked, true );
				SpeakWeveBeenFlanked();
			}
		}
	}
}

//---------------------------------------------------------
//	AnnounceTargetPriorities
//---------------------------------------------------------
function AnnounceTargetPriorities()
{
	local int i;
	local UnitControllerAI UnitConAI;

	if( WGPawn.MyUnit != None )
	{
		UnitConAI = UnitControllerAI(WGPawn.MyUnit.MyUnitController);
	}

	for( i = 0; i < TargetQueue.Length; ++i )
	{
		if( UnitConAI != None )
		{
			UnitConAI.UnitMemberUpdatedTarget( TargetQueue[ i ].Target );
		}

		FiringController.RefreshTarget( TargetQueue[ i ].Target, TargetQueue[ i ].TargetPriority );
	}
}

//---------------------------------------------------------
//	UpdateEnemySuppressionKnowledge
//---------------------------------------------------------
function UpdateEnemySuppressionKnowledge()
{
	local Pawn PlayerPawn;

        // PSV: 6/20/2005 Prevent script warning accessing None
	if ( WGPawn.MyUnit.GetControllingPlayerController() != None )
	PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
	else
		PlayerPawn = None;

	if (	Enemy == None || !Enemy.IsA( 'gbxPawn' ) || 
			gbxPawn(Enemy).MyUnit.MyUnitController == None )
		return;

	// Update the state of the flag we use to track our enemy's suppression status.
	if ( gbxPawn(Enemy).MyUnit.MyUnitController.GetSuppressionLevel() == SL_SUPPRESSED )
		SetFlagValue( TargetSuppressed, true );
	else
		SetFlagValue( TargetSuppressed, false );

	// If the enemy becomes unsuppressed, this is urgent to report.
	if ( IsLowered( TargetSuppressed ) )
	{
		Level.TheAISpeechManager.PlaySpeech(
			WGPawn,
			PlayerPawn,
			'EnemyUnsuppressed',
			,
			,
			0.0,
			WGPawn.MyUnit,
			5.0,
			2.0
		);
	}
	// Report on the enemy's suppression status, but only try to speak once every 10 seconds or so.
	else if ( IsFalse( SpokeAboutSuppression ) )
	{
		if ( IsTrue( TargetSuppressed ) )
		{
			if ( bCanReportSuppressionStatus )
			{
				Level.TheAISpeechManager.PlaySpeech(
					WGPawn,
					PlayerPawn,
					'EnemySuppressed',
					,
					,
					0.0,
					WGPawn.MyUnit,
					5.0,
					5.0
				);
				SetFlagTrueTimed( SpokeAboutSuppression, 20.0f );
			}
			else if ( TimeSinceRaised( TargetSuppressed ) > 20.0f )
			{
				Level.TheAISpeechManager.PlaySpeech(
					WGPawn,
					PlayerPawn,
					'FlankTheEnemy',
					,
					,
					0.0,
					WGPawn.MyUnit,
					4.0,
					5.0
				);
				SetFlagTrueTimed( SpokeAboutSuppression, 20.0f );
			}
		}
	}		
	
	bCanReportSuppressionStatus = false;
}

//---------------------------------------------------------
//	CheckDeadTeammateStatus
//---------------------------------------------------------
function CheckDeadTeammateStatus()
{
	local Pawn PlayerPawn;
	
	if ( IsRaised( MultipleFriendliesDead ) )
	{
		PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
		Level.TheAISpeechManager.PlaySpeech(
			WGPawn,
			PlayerPawn,
			'AlliesDying',
			,
			,
			3.0,
			WGPawn.MyUnit,
			5.0,
			6.0
		);
		SetFlagValue( MultipleFriendliesDead, false );	// Clear out the "multiple dead" flag so it can be triggered again for the next death.
		
		SetInitialFlagValue( FriendlyDead, false );		// Refresh the "at least one dead" flag so that it has a fresh timestamp.
		SetFlagValue( FriendlyDead, true );
	}

	// Decay flags after about 2 minutes.
	if ( IsTrue( FriendlyDead ) && TimeSinceRaised( FriendlyDead ) > 120.0 )
	{
		SetFlagValue( FriendlyDead, false );
	}

}

//---------------------------------------------------------
//	ReportSuppressionStatus
//---------------------------------------------------------
function ReportSuppressionStatus() 
{
	bCanReportSuppressionStatus = true;	
}

//---------------------------------------------------------
//	UpdateActualAttackLevels
//---------------------------------------------------------
function UpdateActualAttackLevels()
{
	local int i;

	for( i = 0; i < TargetQueue.Length; ++i )
	{
		TargetQueue[ i ].ActualAttackLevel = FClamp( TargetQueue[ i ].ActualAttackLevel - AttackLevelDecay, 0, 1 );
		TargetQueue[ i ].DistractionLevel = FClamp( TargetQueue[ i ].DistractionLevel - DistractionLevelDecay, 0, 1 );
	}
}

//---------------------------------------------------------
//	UpdateForgetfulness
//---------------------------------------------------------
function UpdateForgetfulness()
{
	// Singleplayer only.
	local float CurSuppressionNormalized;

	// GBX:naj - bug 8368.
	if ( Level.Game.GameReplicationInfo.GameType != GT_MULTIPLAYER )
	{
		CurSuppressionNormalized = FClamp( 1.0f - WGPawn.MyUnit.MyUnitController.GetSuppressionLevelAnalog() / 2.0f, 0.0, 1.0f );
		TargetForgetTimeSP = FClamp( CurSuppressionNormalized * Default.TargetForgetTimeSP, 3.0, Default.TargetForgetTimeSP );	
	}
}

//---------------------------------------------------------
//	NotifyUnitOfOpBurst
//---------------------------------------------------------
function NotifyUnitOfOpBurst()
{
	if ( WGPawn != None && WGPawn.MyUnit != None )
	{
		WGPawn.MyUnit.NotifyMemberDoingOpBurst( WGPawn );
	}
}

//---------------------------------------------------------
//	NotifyDoingOpBurst
//---------------------------------------------------------
function NotifyDoingOpBurst()
{
	FiringController.NotifyDoingOpBurst();
}

//---------------------------------------------------------
//	CanDoOpBurst
//---------------------------------------------------------
function bool CanDoOpBurst() 
{
	// TBD: Keep a variable here that is set by either PrioritizeTargets()
	// or by a NotifyOpportunisticBurst() call from a teammate.
	//
	// return bCanDoOpportunisticBurst;

	return false;
}

//---------------------------------------------------------
//	AdjustAimNew
//---------------------------------------------------------
function Rotator AdjustAimNew(Ammunition Ammo, Vector ProjStart, Rotator AimRotator, optional out int bSkipDoTrace )
{
	return FiringController.AdjustAimNew( Ammo, ProjStart, AimRotator, bSkipDoTrace );
}

//---------------------------------------------------------
//	ReceiveGBXMessage
//---------------------------------------------------------
// True == Message has been stored away for later use; caller should not delete it after calling this function.
// False == Message has *not* been stored away; caller may delete msg if necessary after calling this function.
function bool ReceiveGBXMessage( gbxMessage msg )
{
	local bool bKeep;

	if ( Pawn == None )
	{
		return false;
	}

	bKeep = false;  // not storing the message away by default

//	Log( Name $ "(" $ Pawn.Name $ ").ReceiveGBXMessage()", 'Mind' );
	if( msg.IsA( 'Perception' ))
	{
		Perception( msg ).AffectMind( Self );
		
		// GBX:PAD: Ensure that WGPawn.MyUnit exists since otherwise it dumps a bunch of accessed none messages in the log files.
		if ((WGPawn.MyUnit != None) && (UnitControllerAI(WGPawn.MyUnit.MyUnitController) != None))
		{
			bKeep = UnitControllerAI( WGPawn.MyUnit.MyUnitController ).ReceiveMemberMessage( msg, VSize( Pawn.Location - msg.GetLocation() ) );
		}
	}

	return bKeep;
}

//---------------------------------------------------------
//	RequestFacingPolicy
//---------------------------------------------------------
function bool RequestFacingPolicy( EFacingPolicy policy )
{
	// If this function returns true, your request has been accepted and you can set FacingActor or FacingVector, if needed, as desired.
	// If the function returns false, your request has been denied and you should not set FacingActor or FacingVector.

	SetFacingPolicy( policy );
	return true;
}

//---------------------------------------------------------
//	SetFacingPolicy
//---------------------------------------------------------
event bool SetFacingPolicy( EFacingPolicy policy )
{
	// NOTE: This check MUST occur BEFORE the 'if (bDontInterruptMe)' check below, since the NavigationController
	// mounting and climing over walls REQUIRES this function to return 'true' in the MountController
	if (policy == FacingPolicy)
		return true;  // already set to this policy, do nothing, just return 'true';

	if ( bDontInterruptMe )
		return false;  // don't allow changes right now

	// External classes shouldn't call this directly unless you're really confident you want to override. Use RequestFacingPolicy() instead.
	FacingPolicy = policy;

	// make sure the NavigationController knows what facing policy to use
	if (NavigationController != None)
		NavigationController.SetFacingPolicy( policy );

	return true;
}

//---------------------------------------------------------
//	GetLastKnownLocation
//---------------------------------------------------------
// Warning!  Check the sign of the TargetDistance value returned from this function.
function Vector GetLastKnownLocation( gbxPawn theTarget, out float TargetDistance )
{
	local int ndx;

	ndx = FindTargetInQueue( theTarget );

	if ( ndx > -1 )
	{
		TargetDistance = TargetQueue[ ndx ].TargetDistance;
		return TargetQueue[ ndx ].LastKnownLocation;
	}
	else
	{
		TargetDistance = -1.0f;
		return Vect(0,0,0);
	}
}

//---------------------------------------------------------
//	SetAimingAtTarget
//---------------------------------------------------------
function SetAimingAtTarget( gbxPawn theTarget )
{
	local int ndx;

	if ( theTarget == None )
		WGPawn.SetAimingAtTarget( None );
	else
	{
		ndx = FindTargetInQueue( theTarget );

		if ( TargetQueue[ ndx ].TargetExposureToMe > 0 )
		{
			WGPawn.SetAimingAtTarget( theTarget );
		}
		else
		{
			WGPawn.SetAimingAtTarget( None );
			WGPawn.SetAimAtPoint( TargetQueue[ ndx ].LastKnownLocation, true );
		}
	}
}

//---------------------------------------------------------
//	ImplementFacingPolicy
//---------------------------------------------------------
event ImplementFacingPolicy()
{
	local int ndx;

	switch( FacingPolicy )
	{
		case FACE_NoChange:
			bRotateToDesired=false;
			break;

		case FACE_Destination:
			bRotateToDesired = true;
//			FocalPoint = Destination;	// Do nothing. Low-level navigation code handles this policy.
			Focus = None;
			WGPawn.ResetLookAt( false, false, true );
			break;

		case FACE_Vector:
			bRotateToDesired = true;
			FocalPoint = FacingVector;
			Focus = None;
			break;

		case FACE_Actor:
			bRotateToDesired = true;
			Focus = FacingActor;
			break;

		case FACE_Enemy:
			// Face the Enemy himself if he is visible.  Otherwise, face his last known location.			
			bRotateToDesired = true;

			ndx = FindTargetInQueue( Enemy );

			if ( ndx > -1 )
			{
				if ( TargetQueue[ ndx ].TargetExposureToMe > 0.25 )
				{
					Focus = Enemy;
				}
				else
				{
					Focus = None;
					FocalPoint = TargetQueue[ ndx ].LastKnownLocation;
				}
			}
			else
			{
				Focus = Enemy;
			}

			break;

		default:
			Warn( class $ ".ImplementFacingPolicy(): Unknown facing policy." );
			break;
	}
}

//---------------------------------------------------------
//	Tick
//---------------------------------------------------------
function Tick( float DeltaTime )
{
	local float	flTime, flPct;
	local Vector vecTarget;

	if( Pawn == None )
	{
		WGPawn = None;
		return;
	}

	// Update our pawn.
	if( Pawn != WGPawn )
	{
		WGPawn = WargamePawn( Pawn );
	}

	if( WGPawn == None )
	{
		return;
	}

	// Update the location of the scripted target pawn, if one is being used by this pawn.
	if ( bUseScriptedTargets )
	{
		if (m_nTargetMode == TargetMode_Sweep)
		{
			flTime = Level.TimeSeconds - m_flLastTargetTime;
			if (flTime > m_flTotalTargetTime)
			{
				m_nTargetDir *= -1;
				m_flLastTargetTime = Level.TimeSeconds;
				flTime = 0.0f;
			}
			
			if (m_nTargetDir > 0)
			{
				flPct = flTime / m_flTotalTargetTime;
			}
			else
			{
				flPct = (m_flTotalTargetTime - flTime) / m_flTotalTargetTime;
			}
			
			if ( m_aTargetPawn != None && m_aTarget1 != None && m_aTarget2 != None )
			{
				vecTarget.X = Lerp( flPct, m_aTarget1.Location.X, m_aTarget2.Location.X );
				vecTarget.Y = Lerp( flPct, m_aTarget1.Location.Y, m_aTarget2.Location.Y );
				vecTarget.Z = Lerp( flPct, m_aTarget1.Location.Z, m_aTarget2.Location.Z );
				
				m_aTargetPawn.SetLocation( vecTarget );
			}
		}
	}

	// is wall climbing animation in progress?  don't let normal Mind process this Tick, but MUST call Super.Tick() otherwise won't rotate
	if (bDontLetMindTick)
	{
		Super.Tick( DeltaTime );
		return;
	}

	if( FacingPolicy == FACE_Enemy && Enemy == None )
	{
		if ( IsNavigating() )
		{
			SetFacingPolicy( FACE_Destination );
		}
		else
		{
			SetFacingPolicy( FACE_NoChange );
		}
	}
	
	ImplementFacingPolicy();

	UpdateFatigue(DeltaTime);

	AdjustSurpriseability( DeltaTime );

	Super.Tick( DeltaTime );
}

//---------------------------------------------------------
//	GetFatigueRecoveryRate
//---------------------------------------------------------
event float GetFatigueRecoveryRate()
{
	// GBX:PAD: This prevents a ton of accessed none messages in maps where a unit is not defined.
	if (WGPawn.MyUnit == None)
		return WGPawn.FatigueRecovery_Novice;
		
	// Recovery rate is based on this pawn's unit's skill level.
	switch ( WGPawn.MyUnit.BaseSkillLevel )
	{
		case SKILL_Novice:
			return WGPawn.FatigueRecovery_Novice;
		case SKILL_Intermediate:
			return WGPawn.FatigueRecovery_Interm;
		case SKILL_Advanced:
			return WGPawn.FatigueRecovery_Advanced;
		case SKILL_Veteran:
		case SKILL_Invincible:
			return WGPawn.FatigueRecovery_Veteran;
	}

	return WGPawn.FatigueRecovery_Novice;
}

//---------------------------------------------------------
//	AdjustSurpriseability
//---------------------------------------------------------
function AdjustSurpriseability( float DeltaTime )
{
	local float CurSuppressionNormalized;
	
	if ( !bPreparingFire )
	{
		// GBX:naj - bug 8368.
		if ( Level.Game.GameReplicationInfo.GameType != GT_MULTIPLAYER )
		{
			// Singleplayer surprise model: Surpriseability viewcone is tied directly to suppression level.
			if ( WGPawn.MyUnit != None && WGPawn.MyUnit.MyUnitController != None )
			{
				CurSuppressionNormalized = FClamp( WGPawn.MyUnit.MyUnitController.GetSuppressionLevelAnalog() / 2.0f, 0.0, 1.0f );
				SurpriseCosThetaMax = Default.SurpriseCosThetaMax + CurSuppressionNormalized * (SurpriseCosThetaMax_Firing - Default.SurpriseCosThetaMax);
				SurpriseCosThetaMin = Default.SurpriseCosThetaMin + CurSuppressionNormalized * (SurpriseCosThetaMin_Firing - Default.SurpriseCosThetaMin);
			}
		}
		else
		{
			// Multiplayer surprise model.  Surpriseability only goes down when firing weapon and decays by a fixed rate.
			if ( SurpriseCosThetaMax > Default.SurpriseCosThetaMax )
			{
				SurpriseCosThetaMax -= 0.25 * DeltaTime;
				SurpriseCosThetaMax = FClamp( SurpriseCosThetaMax, Default.SurpriseCosThetaMax, SurpriseCosThetaMax_Firing );
			}
			if ( SurpriseCosThetaMin > Default.SurpriseCosThetaMin )
			{
				SurpriseCosThetaMin -= 0.25 * DeltaTime;
				SurpriseCosThetaMin = FClamp( SurpriseCosThetaMin, Default.SurpriseCosThetaMin, SurpriseCosThetaMin_Firing );
			}
		}
	}
}

//---------------------------------------------------------
//	ClampFatigueSpecial
//---------------------------------------------------------
function ClampFatigueSpecial()
{
	// If the pawn is suppressed, don't let his fatigue value go below 1.0.
	// If the pawn is not suppressed, don't let his fatigue value go above 1.0.
	if ( GetSuppressionLevel() == SL_UNSUPPRESSED )
	{
		//Super.ClampFatigueSpecial();
		if( IsBerserk() )
		{
			m_flFatigue = 0.0;
		}
		else
		{
			m_flFatigue = FClamp( m_flFatigue, 0.0, 1.0 );
		}
	}
	else
	{
		m_flFatigue = 1.0;
	}
}

//---------------------------------------------------------
//	IsTargetExposed
//---------------------------------------------------------
function bool IsTargetExposed( gbxPawn theTarget )
{
	local int ndx;

	ndx = FindTargetInQueue( theTarget );
	if( ndx > -1 )
		return ( TargetQueue[ ndx ].TargetExposureToMe >= 1.0 );
	else
		return false;
}

//---------------------------------------------------------
//	AmIExposedToTarget
//---------------------------------------------------------
function bool AmIExposedToTarget( gbxPawn theTarget )
{
	local int ndx;

	ndx = FindTargetInQueue( theTarget );	
	if( ndx >= 0 )
		return ( TargetQueue[ ndx ].MyExposureToTarget >= 1.0 );
	else
		return false;
}

//---------------------------------------------------------
//	IsPointExposedToTarget
//---------------------------------------------------------
// Expensive line trace within.  Use with caution.
function bool IsPointExposedToTarget( Vector TestPoint, gbxPawn theTarget )
{
	return FastTrace( TestPoint, TheTarget.Location );
}

/////////////////////////////////////////////////////////////////////////
// Queue Management
/////////////////////////////////////////////////////////////////////////

// Target Queue /////////////////////////////////////////////////////////

//---------------------------------------------------------
//	RelegateEnemy
//---------------------------------------------------------
function RelegateEnemy()
{
	local int ndx;	

	// Enemy looks good but no way to kill it. Send it back in the queue.
	
	// But no relegating human targets.
	if ( Enemy == None /*|| Enemy.IsHumanControlled()*/ )
		return;	

	ndx = FindTargetInQueue( Enemy );
	
	if( ndx >= 0 )
	{
		if ( TargetQueue[ ndx ].TargetDistance >= CombatRadius_NoRelegation )
		{
			TimeLastNoHadVantage = 0.0;
			TargetQueue[ ndx ].RelegationTime = Level.TimeSeconds + RelegationDuration;
			TargetQueue[ ndx ].RelegatedNavPoint = TargetQueue[ ndx ].Target.MyClaimedNavPoint;
		}
	}
}

//---------------------------------------------------------
//	ClearRelegations
//---------------------------------------------------------
function ClearRelegations()
{
	local int ndx;

	for( ndx=0; ndx < TargetQueue.Length; ++ndx )
	{
		TargetQueue[ ndx ].RelegationTime = 0.0f;
		TargetQueue[ ndx ].RelegatedNavPoint = None;
	}

	bBestTargetRelegated = false;
}

//---------------------------------------------------------
//	AddTarget
//---------------------------------------------------------
function AddTarget( gbxPawn newTarget, optional bool bDefinitelySeeTarget )
{
	local TargetInfo newTargetInfo;
	local int ndxTarget;
	local PerceptionPawnAddedTarget percep;	
	local Object Regarding;

	// Sanity checks.
	if( newTarget == None || newTarget.SameTeamAs( WGPawn ) )
	{
		return;
	}

	if ( TargetQueue.Length == 0 )
	{
		SetFlagValue( StoppedAndIdle, false );
	}

	newTargetInfo.Target = newTarget;

	// Is this target already in the queue?
	ndxTarget = FindTargetInQueue( newTarget );

	if( ndxTarget < 0 )
	{
		// Add the new target to the end of the list.
		TargetQueue.Length = TargetQueue.Length + 1;
		TargetQueue[ TargetQueue.Length - 1 ] = newTargetInfo;
		InitTargetInfo( TargetQueue[ TargetQueue.Length - 1 ] );
		
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.AddEnemy( newTarget );
		}

		// Alert my friends about this target.
		percep = new( None ) class'PerceptionPawnAddedTarget';
		percep.Target = newTarget;

		WGPawn.PostGBXMessage( percep );
		
		if ( bDefinitelySeeTarget ||
			(	TargetQueue[ TargetQueue.Length - 1 ].TargetExposureToMe >= 0.5 && 
				TargetQueue[ TargetQueue.Length - 1 ].TargetOutOfViewRating <= 0.5 ) )
		{
			if ( WGPawn.MyUnit != None && WGPawn.MyUnit.MyUnitController != None )
			{
				WGPawn.MyUnit.MyUnitController.MemberSurprisedByAttacker( newTarget, WGPawn );	// Calls NotifySurpriseAttack on all unit members.
			}

			if ( newTarget.MyUnit != None )
				Regarding = newTarget.MyUnit;
			else
				Regarding = newTarget;

			SpeakEnemySighted( newTarget, Regarding );
			//WGPawn.NotifyCombatStarted();
			if ( SalutationsController != None )
				SalutationsController.StopTrackingPlayer();
		}
	}
	else
	{		
		// We already know about this target, but update our contact time for him in case he has been ignored.
		// Don't set the contacted time unless target is visible.
		if (	bDefinitelySeeTarget || 
				( TargetQueue[ndxTarget].TargetExposureToMe >= 0.5 && TargetQueue[ndxTarget].TargetOutOfViewRating <= 0.5 ) )
		{
			SetContactedTarget( ndxTarget );
		}
	}
}

//---------------------------------------------------------
//	NotifyTargetRemovedFromQueue
//---------------------------------------------------------
event NotifyTargetRemovedFromQueue()
{
	local gbxPawn OneEnemy;
	local bool bMultiplayer, bAllEnemiesDead;
	local int ndx;

	if( WGPawn != None && TargetQueue.Length == 0 )
	{
		bMultiplayer = WGPawn.MyUnit != None && WGPawn.MyUnit.IsA('MultiplayerUnit');

		// Loop through the pawn cache, examining all enemies.  
		// If none are left alive, say, "I think we got 'em all!"
		bAllEnemiesDead = true;

		if ( bMultiplayer)
			ndx = WGPawn.GetNextEnemyByTeam( MultiplayerUnit(WGPawn.MyUnit).Team, 0, OneEnemy );
		else
			ndx = WGPawn.GetNextEnemyByTeam( WGPawn.PawnTeam, 0, OneEnemy );

		while( ndx != -1 )
		{
			if ( !OneEnemy.IsDead() )
			{
				bAllEnemiesDead = false;
				break;
			}
			if ( bMultiplayer)
				ndx = WGPawn.GetNextEnemyByTeam( MultiplayerUnit(WGPawn.MyUnit).Team, ndx, OneEnemy );
			else
				ndx = WGPawn.GetNextEnemyByTeam( WGPawn.PawnTeam, ndx, OneEnemy );
		}

		if ( bAllEnemiesDead )
		{
			SpeakAllEnemiesDead();

			// are we configured to hold fire in this game?, if so, reset the HoldFireTime...
			if (Level.Game.bHoldFire && (Level.Game.fHoldFireTime > 0.0f))
				Level.Game.fHoldFireTime = 0.0f;
		}
	}
}

//---------------------------------------------------------
//	RemoveTargetFromQueue
//---------------------------------------------------------
function RemoveTargetFromQueue( Pawn aTarget )
{
	local int ndxTarget;

	if ( aTarget == None )
		return;

	ndxTarget = FindTargetInQueue( aTarget );

	if( ndxTarget >= 0 )
	{
		TargetQueue.Remove( ndxTarget, 1 );
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.RemoveEnemy( ndxTarget );
		}

		NotifyTargetRemovedFromQueue();
	}
}


//---------------------------------------------------------
//	EnemyCanSeeMe
//---------------------------------------------------------
function bool EnemyCanSeeMe()
{
	local int ndx;

	ndx = FindTargetInQueue( Enemy );
	
	if( ndx >= 0 )
	{
		return TargetQueue[ ndx ].MyExposureToTarget > 0.0f;
	}
	return false;
}

//---------------------------------------------------------
//	CanSeeEnemy
//---------------------------------------------------------
function bool CanSeeEnemy()
{
	local int ndx;

	ndx = FindTargetInQueue( Enemy );

	if( ndx >= 0 )
	{
		return	( TargetQueue[ndx].bIgnored == 0 ) && 
				TargetQueue[ndx].TargetExposureToMe > 0.0;
	}
	return false;
}

//---------------------------------------------------------
//	DistanceToEnemy
//---------------------------------------------------------
function float DistanceToEnemy()
{
	if( Enemy != None )
	{
		return VSize( Enemy.Location - Pawn.Location );
	}
	else
	{
		Log( name $ "<" $ GetStateName() $ ">.DistanceToEnemy() ERROR: called with Enemy == None.", 'mind' );
		return -1.0;
	}
}

//---------------------------------------------------------
//	ShouldMelee
//---------------------------------------------------------
function bool ShouldMelee()
{
	local Vector FORMC;

	if ( WGPawn.MyUnit != None )
	{
		if ( WGPawn.MyUnit.FormationCenter != None )
		{
			if ( WGPawn.MyUnit.FormationCenter.bIsNavigationPoint )
				FORMC = NavigationPoint( WGPawn.MyUnit.FormationCenter ).Location;
			else if ( WGPawn.MyUnit.FormationCenter.bIsNavigationPointLite )
				FORMC = NavigationPointLite( WGPawn.MyUnit.FormationCenter ).Location;
		}

		return
				Enemy != None &&
				Enemy.IsA( 'gbxPawn' ) && gbxPawn( Enemy ).CanBeMeleed() &&
				//EnemyCanSeeMe() &&
				CanSeeEnemy() &&
				DistanceToEnemy() < CombatRadius_Melee &&
				( WGPawn.MyUnit.FormationCenter == None || VSize( Enemy.Location - FORMC ) <= CombatRadius_MaxMeleePursuit ) &&
				!EnemyIsOnADifferentLevel() &&
				( IsFalse( MeleeAttemptFailed ) || TimeSinceRaised( MeleeAttemptFailed ) > 3.0 );	
	}
	else
	{
		return false;
	}
}

//---------------------------------------------------------
//	ShouldFrenzy
//---------------------------------------------------------
function bool ShouldFrenzy()
{
	return
		Enemy != None &&
		EnemyCanSeeMe() &&
		CanSeeEnemy() &&
		DistanceToEnemy() < CombatRadius_NoFFC
		&& !EnemyIsOnADifferentLevel();
}

//---------------------------------------------------------
//	IsFrenzied
//---------------------------------------------------------
function bool IsFrenzied()
{
	return IsInState( 'Frenzied' );
}

//---------------------------------------------------------
//	ShouldAssault
//---------------------------------------------------------
function bool ShouldAssault()
{
	return bShouldAssault;	
}

//---------------------------------------------------------
//	EnemyIsOnADifferentLevel
//---------------------------------------------------------
function bool EnemyIsOnADifferentLevel()
{
	if ( Enemy == None || WGPawn == None )
		return false;

	return ( Abs( Enemy.Location.Z - WGPawn.Location.Z ) > 200.0 );
}

//---------------------------------------------------------
//	NotifyTargetOrder
//---------------------------------------------------------
function NotifyTargetOrder(Unit targetUnit)
{
	local int i;

	if (targetUnit == None)
		return;

	LogSelective( "NotifyTargeting." );

	// When a target order is issued, always clear out relegations and start fresh.
	ClearRelegations();

	// Is this a new target?  If so, clear the excluded pathnodes list.
	if ( targetUnit != LastAssignedTargetUnit )
	{
		ExclusionTracker.ClearList();
		LastAssignedTargetUnit = targetUnit;
	}

	SetFlagValue( TargetOrderRulesInEffect, false );	// To ensure that the "raised" time gets reset...
	SetFlagTrueTimed( TargetOrderRulesInEffect, TargetOrderRulesDuration );

	// notify this member about all Targets in the targetUnit...
	for (i = 0; i < targetUnit.NumMembers; i++)
	{
		AddTarget( targetUnit.Members[i], true );
	}

	// Think now, possibly ahead of schedule.
	Timer();
	
	FiringController.NotifyTargeting();
	
	TimeLastShotAtAssignedUnit = 0.0f;
}

//---------------------------------------------------------
//	NotifyTargetOrderRemoved
//---------------------------------------------------------
function NotifyTargetOrderRemoved()
{
	SetFlagValue( TargetOrderRulesInEffect, false );
}

//---------------------------------------------------------
//	NotifyAssaultOrder
//---------------------------------------------------------
function NotifyAssaultOrder(Unit targetUnit)
{
	local int i;

	if (targetUnit == None)
		return;

	LogSelective( "NotifyAssaulting." );

	// notify this member about all Targets in the targetUnit...
	for (i = 0; i < targetUnit.NumMembers; i++)
	{
		AddTarget( targetUnit.Members[i], true );
	}

	// Think now, possibly ahead of schedule.
	Timer();
}

//---------------------------------------------------------
//	HasTargetOrder
//---------------------------------------------------------
function bool HasTargetOrder()
{
	return WGPawn.MyUnit.HasTargetOrder();
}

//---------------------------------------------------------
//	TimeSinceTargetOrderGiven
//---------------------------------------------------------
function float TimeSinceTargetOrderGiven()
{
	return WGPawn.MyUnit.TimeSinceTargetOrderGiven();
}

//---------------------------------------------------------
//	EnemyIsInTargetUnit
//---------------------------------------------------------
function bool EnemyIsInTargetUnit()
{
	return WGPawn.MyUnit.IsInTargetUnit( gbxPawn( Enemy ) );
}

//---------------------------------------------------------
//	NotifyPrepareAssault
//---------------------------------------------------------
function bool HasFreeOpBurst()
{
	return WGPawn.MyUnit.HasFreeOpBurst();
}

//---------------------------------------------------------
//	NotifyAssaultCommand
//---------------------------------------------------------
function NotifyAssaultCommand()
{
	bShouldAssault = true;

	LogSelective( "NotifyAssaultCommand." );
	if ( FiringController != None )
	{		
		FiringController.NotifyPrepareAssault();
	}	

	NotifyFormationCenterChange();
}

//---------------------------------------------------------
//	StopAssault
//---------------------------------------------------------
function StopAssault()
{
	bShouldAssault = false;
	FiringController.NotifyStopAssaulting();
}

//---------------------------------------------------------
//	IsAssaulting
//---------------------------------------------------------
function bool IsAssaulting()
{
	return IsInState( 'Assaulting' );
}

//---------------------------------------------------------
//	NotifyFiringFromCoverDone
//---------------------------------------------------------
function NotifyFiringFromCoverDone()
{
	Log( name $ "<" $ GetStateName() $ ">.NotifyFiringFromCoverDone(): ERROR Called outside of FiringFromCover state.", 'Mind' );
}

//---------------------------------------------------------
//	FindWorstThreats
//---------------------------------------------------------
function FindWorstThreats()
{
	local int i, j, ndx;
	local bool bAlreadyKnown;
	local array< gbxPawn > LastThreats;

	for( i = 0; i < WorstThreats.Length; ++i )
		LastThreats[i] = WorstThreats[i].Target;

	// Scan the queue for the targets with the highest priority.

	WorstThreats.Remove( 0, WorstThreats.Length );

	for( i = 0; i < TargetQueue.Length; ++i )
	{
		// Try to add this as a worst threat.
		AddWorstThreat( i );
	}

	// TBD: Check if this cycle added any new threats that were unknown before.
	for( ndx = 0; ndx < WorstThreats.Length; ++ndx )
	{
		bAlreadyKnown = false;

		for( j = 0; j < LastThreats.Length; ++j )
		{
			if ( LastThreats[ j ] == WorstThreats[ ndx ].Target )
			{
				bAlreadyKnown = true;
				break;
			}
		}

		if ( !bAlreadyKnown )
			break;
	}

	// Copy the threats' locations into the ThreatLocations array, which will be used in FindBestDestination calls.
	ThreatLocations.Length = WorstThreats.Length;
	for( i = 0; i < WorstThreats.Length; ++i )
	{
		ThreatLocations[ i ] = WorstThreats[ i ].Target.Location;
	}

	// If maneuvering toward a destination node, repeat the last node search if any new threats have been determined.
	if ( !bAlreadyKnown && IsNavigating() )
	{
		RepeatLastNodeSearch();
	}
}

//---------------------------------------------------------
//	IsInWorstThreats
//---------------------------------------------------------
function bool IsInWorstThreats( Pawn aPawn )
{
	local int i;

	for( i = 0; i < WorstThreats.Length; ++i )
	{
		if( WorstThreats[ i ].Target == aPawn )
		{
			return true;
		}
	}

	return false;
}

//---------------------------------------------------------
//	AddWorstThreat
//---------------------------------------------------------
function AddWorstThreat( int ndxTarget )
{
	local int i;

	// GBX:naj - Don't add targets that are marked "ignore me."
	if ( TargetQueue[ ndxTarget ].bIgnored == 1 )
		return;

	// Find which worst threat this target is even worser than. (sic)
	for( i = WorstThreats.Length - 1; i >= 0; --i )
	{
		if( WorstThreats[ i ].TargetPriority > TargetQueue[ ndxTarget ].TargetPriority )
		{
			// This worst threat is worse than the target. If the target is to be added, it will
			// have to be added after this.
			break;
		}
	}

	++i;

	// Don't add this threat off the back end of the array's limit, but do add it if it's in the middle or if the array isn't too long yet.
	if( WorstThreats.Length < MAX_WORST_THREATS || i < ( WorstThreats.Length - 1 ))
	{
		WorstThreats.Insert( i, 1 );
		WorstThreats[ i ] = TargetQueue[ ndxTarget ];
	}

	// Truncate any extra threats so the array doesn't get too long.
	if( WorstThreats.Length > MAX_WORST_THREATS )
	{
		WorstThreats.Remove( MAX_WORST_THREATS, WorstThreats.Length - MAX_WORST_THREATS );
	}
}

//---------------------------------------------------------
//	GetSuppressionLevel
//---------------------------------------------------------
function ESuppressionLevel GetSuppressionLevel()
{
	if( WGPawn.MyUnit == None || UnitControllerAI( WGPawn.MyUnit.MyUnitController ) == None )
	{
		return SL_UNSUPPRESSED;
	}
	else
	{
		return UnitControllerAI( WGPawn.MyUnit.MyUnitController ).GetSuppressionLevel();
	}
}

//---------------------------------------------------------
//	IsTerrified
//---------------------------------------------------------
event bool IsTerrified()
{
	local Pawn PlayerPawn;

	// Must have been flanked and the unit-controller must think we're terrified.
	if ( WGPawn.MyUnit != None && WGPawn.MyUnit.MyUnitController != None )
	{
		if(  WGPawn.MyUnit.MyUnitController.IsTerrified() )
		{
			PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
			Level.TheAISpeechManager.PlaySpeech(
				WGPawn,
				PlayerPawn,
				'Horror',
				,
				,
				0.3,
				WGPawn.MyUnit,
				0.5,
				8.0
			);
			return true;
		}
		else
		{
			return false;
		}
	}
	else
	{
		return false;
	}
}

event bool IsBeingFlankedByAssaulter( gbxPawn Assaulter )
{
	return IsTerrified() && WGPawn.MyUnit.MyUnitController.PawnIsOnUnitFlank( Assaulter );
}

//---------------------------------------------------------
//	IsBerserk
//---------------------------------------------------------
function bool IsBerserk()
{
	if( WGPawn.MyUnit == None || UnitControllerAIInfantry( WGPawn.MyUnit.MyUnitController ) == None )
	{
		return false;
	}
	else
	{
		return UnitControllerAIInfantry( WGPawn.MyUnit.MyUnitController ).IsBerserk();
	}
}

//---------------------------------------------------------
//	NotifySuppressed
//---------------------------------------------------------
function NotifySuppressed() 
{
	// GBX:naj - bug 8368.
	if ( Level.Game.GameReplicationInfo.GameType != GT_MULTIPLAYER )
	{
		MinNoticeSneakerDist *= NoticeSneakerShrinkFactor;
		MaxNoticeSneakerDist *= NoticeSneakerShrinkFactor;
	}

	FiringController.NotifySuppressed();
	LastSwitchedCoverTime = Level.TimeSeconds;	// Reset the timer for German "antsy-ness."
}

//---------------------------------------------------------
//	NotifyRally
//---------------------------------------------------------
function NotifyRally()
{
	// GBX:naj - bug 8368.
	if ( Level.Game.GameReplicationInfo.GameType != GT_MULTIPLAYER )
	{
		MinNoticeSneakerDist = Default.MinNoticeSneakerDist;
		MaxNoticeSneakerDist = Default.MaxNoticeSneakerDist;
	}

	FiringController.NotifyRally();
}

//---------------------------------------------------------
//	GetWorstThreatLocation
//---------------------------------------------------------
function Vector GetWorstThreatLocation()
{
	if( WorstThreats.Length > 0 )
	{
		return WorstThreats[ 0 ].Target.Location;
	}
	else
	{
		return vect( 0, 0, 0 );
	}
}

//---------------------------------------------------------
//	IsInCombat
//---------------------------------------------------------
function bool IsInCombat()
{
	return TargetQueue.Length > 0 && Enemy != None;
}

/////////////////////////////////////////////////////////////////////////
// Perception
/////////////////////////////////////////////////////////////////////////


// Push perceptions

//---------------------------------------------------------
//	SeeGrenade
//---------------------------------------------------------
function SeeGrenade( gbxExplosive Grenade, bool msgFromGrenade )
{
	local int i;
	local bool bRememberGrenade;
	local PerceptionGrenadeNotify GrenadeNotification;
	local Pawn PlayerPawn;

	if ( Grenade == None || Grenade.bDeleteMe )
		return;

	// See if we already know about this grenade
	for(i = 0; i < PerceivedGrenades.Length; i++ )
	{
		if( PerceivedGrenades[i] == Grenade )
		{
			return;
		}
	}

	if (Level.Game.bHoldFire && (WGPawn.PawnTeam == TEAM_US))  // is this game configured to hold fire?...
	{
		Level.Game.fHoldFireTime = Level.TimeSeconds;  // let 'em have it!
	}

	if( VSize(Grenade.Velocity) > 0.0f )
		WGPawn.SetLookingAtTarget( Grenade );

	// If the message came from the grenade, tell everyone around us about it
	if( msgFromGrenade )
	{
		// Create the message if I haven't already.  The message will be sent in the global timer.
		GrenadeNotification = new( None ) class'PerceptionGrenadeNotify';
		GrenadeNotification.vLocation = Grenade.Location;
		GrenadeNotification.bUseSenderLocation = false;
		GrenadeNotification.bHasLocation = true;
		GrenadeNotification.BroadcastRadius = Grenade.DamageRadius;
		GrenadeNotification.Grenade = Grenade;

		SendGBXMessage( GrenadeNotification );

		// Talk about this grenade
		// TBD: Say something about TNT as well.
		if ( Grenade.IsA( 'gbxGrenade' ) )
		{
			PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
			Level.TheAISpeechManager.PlaySpeech(
				WGPawn,
				PlayerPawn,
				'IncomingGrenade',
				,
				,
				0.0,
				WGPawn.MyUnit,
				0.5,
				8.0
			);
		}

		// I know grenades will continuously notify, so let's only take action if the grenade is currently dangerous.
		// I will be sending out a notification though, even if I'm not in danger from the grenade
		if( IsGrenadeDangerous(Grenade) )
		{
			//log("****SJP: "$Pawn$" NOTICED GRENADE! GLocation: "$Grenade.Location$" Velocity: "$Grenade.Velocity  $"    STATE:"$GetStateName(), 'naj');
			bRememberGrenade = true;
		}
	}
	else
	{
		// It's possible that I was told about this grenade, but it won't actually hurt me.
		if( IsGrenadeDangerous(Grenade) )
		{
			//log("****SJP: "$Pawn$" **NOTIFIED** of GRENADE!", 'naj');
			bRememberGrenade = true;
		}
	}

	if( bRememberGrenade )
	{
		PerceivedGrenades.Length = PerceivedGrenades.Length + 1;
		PerceivedGrenades[ PerceivedGrenades.Length - 1 ] = Grenade;

		//log("****SJP: "$Pawn$" **REMEMBERING**  GRENADE!"$bFleeGrenades $" "$bDontLetMindTick $"    STATE:"$GetStateName(), 'naj');
		if( bFleeGrenades && !IsInState( 'FleeGrenade' ) && !bDontLetMindTick)  //make sure not to do any of this if we are climbing a wall
		{
			//NAC: if we are in a frenzied state get the distance between me and the owner of the grenade...if we are greater than the melee distance flee grenade, else continue with the melee beat down!
			if (IsInState('Frenzied'))
			{
				if (VSizeSquared(gbxGrenade(Grenade).PreviousAttachedToPawn.Location-WGPawn.Location) > (CombatRadius_Melee * CombatRadius_Melee))
				{
					RequestPawnToStand();  //NAC: A grenade has been thrown, stand up and MOVE!
					GotoState( 'FleeGrenade' ); //force pawn into flee grenade state
				}
				else 
				{
					FleeGrenadeAction(); //this function does nothing while in frenzied state...this is what we want if we within melee range.
			}
			}
			else
			{
			FleeGrenadeAction();
		}
		}
		else
		{
			log( "*****SJP: "$Pawn$" already in FleeGrenade state.", 'naj' );
		}
	}
}




//---------------------------------------------------------
//	SeeTNT
//---------------------------------------------------------
function SeeTNT( gbxExplosive TNT)
{
	local int i;

	if ( TNT == None || TNT.bDeleteMe )
		return;

	// See if we already know about this TNT
	for(i = 0; i < PerceivedGrenades.Length; i++ )
	{
		if( PerceivedGrenades[i] == TNT )
		{
			return;
		}
	}

	if (Level.Game.bHoldFire && (WGPawn.PawnTeam == TEAM_US))  // is this game configured to hold fire?...
	{
		Level.Game.fHoldFireTime = Level.TimeSeconds;  // let 'em have it!
	}

	iTNTindex = PerceivedGrenades.Length;
	PerceivedGrenades.Length = PerceivedGrenades.Length + 1;
	PerceivedGrenades[ iTNTindex ] = TNT;

	if( bFleeGrenades && !IsInState( 'FleeTNT' ) && TNT.flFuseTime < 5.0)
	{
			GotoState( 'FleeTNT' );//FleeGrenadeAction();
	}
	else
	{
		log( "*****SJP: "$Pawn$" already in FleeGrenade state.", 'SJP' );
	}
}




//---------------------------------------------------------
//	FleeGrenadeAction
//---------------------------------------------------------
function FleeGrenadeAction()
{
	GotoState( 'FleeGrenade' );
}

//---------------------------------------------------------
//	SeeImpact
//---------------------------------------------------------
function SeeImpact( Pawn instigator, float impactSeverity, float distance )
{
	local int ndx;

	if( !Pawn.SameTeamAs( Instigator ) )
	{		
		ConsiderPossibleEnemy( instigator );

		// Note that this guy actually attacked me.
		ndx = FindTargetInQueue( Instigator );
		if( ndx >= 0 )
		{
			TargetQueue[ ndx ].ActualAttackLevel += 0.2;
			TargetQueue[ ndx ].DistractionLevel = 1.0;
			SetContactedTarget( ndx );
			TellFriendsAboutAttackLevel( Instigator, TargetQueue[ ndx ].ActualAttackLevel );
		}

		if (Level.Game.bHoldFire && (WGPawn.PawnTeam == TEAM_US))  // is this game configured to hold fire?...
		{
			Level.Game.fHoldFireTime = Level.TimeSeconds;  // let 'em have it!
		}
	}

	MaybePlayReactToBulletsAnim( FClamp( distance / 200.0, 0, 1 ));
}

//---------------------------------------------------------
//	TellFriendsAboutAttackLevel
//---------------------------------------------------------
function TellFriendsAboutAttackLevel( Pawn anAttacker, float anAttackLevel )
{
	local PerceptionIncreasedAttackLevel percep;

	if ( !bMatchAttackLevels )
		return;

	percep = new( None ) class'PerceptionIncreasedAttackLevel';
	percep.Attacker = anAttacker;
	percep.AttackLevel = anAttackLevel;
	WGPawn.PostGBXMessage( percep );
}

//---------------------------------------------------------
//	MatchFriendsAttackLevel
//---------------------------------------------------------
function MatchFriendsAttackLevel( Mind FriendMind, Pawn anAttacker, float anAttackLevel )
{
	// Someone else near me just updated their attack level for aTarget.  Make sure yours is at least that high.
	// If yours is higher, tell the sender to match yours.
	local int ndx;

	if ( !bMatchAttackLevels || FriendMind == Self )
		return;

	ndx = FindTargetInQueue( anAttacker );
	if( ndx >= 0 )
	{
		if ( anAttackLevel > TargetQueue[ndx].ActualAttackLevel )
		{
			TargetQueue[ ndx ].ActualAttackLevel = anAttackLevel;			
		}
		else if ( anAttackLevel < TargetQueue[ndx].ActualAttackLevel )
		{
			FriendMind.MatchFriendsAttackLevel( Self, anAttacker, TargetQueue[ ndx ].ActualAttackLevel );
		}

		//TargetQueue[ ndx ].LastContactTime = Level.TimeSeconds;
		SetContactedTarget( ndx );
	}
	else if ( anAttacker != None && anAttacker.IsA( 'gbxPawn' ) )
	{
		// New target!
		AddTarget( gbxPawn( anAttacker ) );
		MatchFriendsAttackLevel( FriendMind, anAttacker, anAttackLevel );
	}
}

//---------------------------------------------------------
//	SeePawn
//---------------------------------------------------------
function SeePawn( Pawn Seen )
{
	// Log( Name $ "(" $ Pawn.name $ ").SeePawn( " $ Seen.name $ " )", 'Mind' );
	ConsiderPossibleEnemy( Seen );
}


//---------------------------------------------------------
//	HearNoise
//---------------------------------------------------------
function HearNoise( float Loudness, Actor NoiseMaker )
{
	local Pawn PlayerPawn;

	// Log( Name $ "(" $ Pawn.name $ ").HearNoise( " $ Loudness $ ", " $ NoiseMaker $ " )", 'Mind' );
	if( NoiseMaker.IsA( 'Pawn' ))
	{
		// TODO do uncertainty.
		if( Loudness > 0.15 )
		{
			PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
			Level.TheAISpeechManager.PlaySpeech(
				WGPawn,
				PlayerPawn,
				'HeardNoise',
				,
				,
				0.0,
				Self,
				0.5,
				3.0
			);
			SeePawn( Pawn( NoiseMaker ));
		}
	}
}

//---------------------------------------------------------
//	SeePlayer
//---------------------------------------------------------
function SeePlayer( Pawn Seen )
{
	// Log( Name $ "(" $ Pawn.name $ ").SeePlayer( " $ Seen.name $ " )", 'Mind' );
	SeePawn( Seen );
}

//---------------------------------------------------------
//	SeeMonster
//---------------------------------------------------------
function SeeMonster( Pawn Seen )
{
	// Log( Name $ "(" $ Pawn.name $ ").SeeMonster( " $ Seen.name $ " )", 'Mind' );
	SeePawn( Seen );
}

//---------------------------------------------------------
//	NotifyKilled
//---------------------------------------------------------
function NotifyKilled(Controller Killer, Controller Killed, Pawn Other)
{	
	local int ndx;
	local Pawn PlayerPawn;

	if ( Killed == Self )
	{
		PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
		Level.TheAISpeechManager.PlaySpeech(
			WGPawn,
			None,
			'Death',
			,
			,
			0.0,
			Self,
			0.5,
			3.0
		);
	}
	else if ( Killer == Self )
	{
		SpeakMyTargetDied( Other );
	}
	else if ( Other != None && Killer != None && Other != WGPawn )
	{
		if ( Other.SameTeamAs( WGPawn ) )
		{
			if ( IsTrue( FriendlyDead ) )
				SetFlagValue( MultipleFriendliesDead, true );
			else
				SetFlagValue( FriendlyDead, true );
			SpeakAllyDied( Other );
		}
		else
		{
			// Is this a tank commander?  We're not interested in him--just in his tank.
			if ( Other.IsA( 'gbxPawn' ) && gbxPawn( Other ).IsTankCommander() )
			{
				Other = gbxPawn( Other ).GetMyTank();
			}

			// This is an enemy.  If he is in my targeted unit, reset the flag that determines 
			// when to start suggesting that we should flank.
			if ( IsTrue( TargetSuppressed ) && LastEnemyUnit != None && Other.IsA( 'gbxPawn' ) && gbxPawn( Other ).MyUnit == LastEnemyUnit )
			{
				SetInitialFlagValue( TargetSuppressed, false );
				SetFlagValue( TargetSuppressed, true );
			}

			// Get this target from the TargetQueue and check its exposure rating to determine if we should even say anything.
			ndx = FindTargetInQueue( Other );

			if ( ndx >= 0 && TargetQueue[ ndx ].TargetExposureToMe > 0 )
			{
				SpeakEnemyDied( Other );
			}
		}
	}

	Super.NotifyKilled( Killer, Killed, Other );
}

//---------------------------------------------------------
//	SeePawnDied
//---------------------------------------------------------
function SeePawnDied( Pawn Seen )
{
	// Seeing your friends get killed.
	if ( Seen != WGPawn && Seen.Controller != None && !Seen.Controller.IsA( 'ScriptedController' ) )
	{
		if( Pawn.SameTeamAs( Seen ) )
		{
			if ( IsTrue( FriendlyDead ) )
				SetFlagValue( MultipleFriendliesDead, true );
			else
				SetFlagValue( FriendlyDead, true );

			SpeakAllyDied( Seen );

			if (Level.Game.bHoldFire && (WGPawn.PawnTeam == TEAM_US))  // is this game configured to hold fire?...
			{
				Level.Game.fHoldFireTime = Level.TimeSeconds;  // let 'em have it!
			}
		}
		else
		{
			SpeakEnemyDied( Seen );
		}
	}
}

//---------------------------------------------------------
//	SpeakEnemySighted
//---------------------------------------------------------
function SpeakEnemySighted( gbxPawn newTarget, Object Regarding )
{
	local name SpeechName;
	local Pawn PlayerPawn;

	// Is this target a tank?
	if ( newTarget.IsTank() )
	{
		SpeechName = 'SeeEnemyTank';
	}
	else
	{
		// Is this target manning an emplaced weapon, like an MG42 or an AT gun? - or the new Pak88
		if ( ( newTarget.bIsManningTurret || newTarget.bIsManning88 ) && newTarget.Turret != None )
		{
			if ( newTarget.Turret.IsMortar() )
			{
				SpeechName = 'MortarTeam';
			}
			else if ( newTarget.Turret.IsAntiTank() )
			{
				SpeechName = 'SeeAT';
			}
			else if ( newTarget.Turret.IsPak88() )
			{
				SpeechName = 'SeePak88';
			}
			else if ( newTarget.Turret.IsMachineGun() )
			{
				SpeechName = 'SeeMG42';
			}
			else
			{
				SpeechName = 'EnemySighted';
			}
		}
		else
		{
			// Is this enemy carrying a Panzerfaust or Bazooka?
			if ( newTarget.Weapon != None && newTarget.Weapon.IsA( 'gbxWeapon' ) && gbxWeapon( newTarget.Weapon ).IsRocketLauncher() )
			{
				SpeechName = 'RocketLauncherSighted';
			}
			else 
			{
				if( TargetQueue.Length == 1 )	// Is this the first enemy we've seen?  Say so!
				{				
					SpeechName = 'EnemySighted';
				}			
				else	// It may not be the first enemy, but report anyway.
				{
					SpeechName = 'EnemyFireTeam';
				}
			}
		}
	}

	PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
	Level.TheAISpeechManager.PlaySpeech(
		WGPawn,
		PlayerPawn,
		SpeechName,
		,
		,
		0.2,
		Regarding,
		3.0,
		5.0
	);
	//log( "Mind::SpeakEnemySighted() - PlaySpeech( " $ WGPawn $ ", " $ PlayerPawn $ ", " $ SpeechName, 'RSC' );
}

//---------------------------------------------------------
//	SpeakOuttaTheWayBuddy
//---------------------------------------------------------
function SpeakOuttaTheWayBuddy( gbxPawn BlockingPlayer )
{
	Level.TheAISpeechManager.PlaySpeech(
		WGPawn,
		BlockingPlayer,
		'OuttaTheWay',
		,
		,
		0.0,
		BlockingPlayer,
		3.0,
		5.0
	);
}

//---------------------------------------------------------
//	SpeakCoveringFire
//---------------------------------------------------------
function SpeakCoveringFire()
{	
	local Pawn PlayerPawn;
	PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
	Level.TheAISpeechManager.PlaySpeech(
		WGPawn,
		PlayerPawn,
		'CoveringFire',
		,
		,
		0.0,
		WGPawn.MyUnit,
		3.0,
		3.0
	);
}

//---------------------------------------------------------
//	SpeakCantHitAssignedTarget
//---------------------------------------------------------
function SpeakCantHitAssignedTarget()
{
	local Pawn PlayerPawn;
	PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
	Level.TheAISpeechManager.PlaySpeech( 
		WGPawn,
		PlayerPawn,
		'CantHitTarget',
		,
		, 
		0.0, 
		WGPawn, 
		3.0, 
		2.0 );
}

//---------------------------------------------------------
//	SpeakAllEnemiesDead
//---------------------------------------------------------
function SpeakAllEnemiesDead()
{
	local Name speechName;
	local Pawn PlayerPawn;

	if ( WGPawn.MyUnit != None && WGPawn.MyUnit.GetNumLivingMembers() > 1 )
		speechName = 'SquadKilled';
	else
		speechName = 'AllEnemiesDead';

	PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;

	Level.TheAISpeechManager.PlaySpeech(
		WGPawn,
		PlayerPawn,
		speechName,
		, //'AffirmativeResponse',
		,
		3.0,
		WGPawn.MyUnit,
		10.0,
		5.0
	);

	// Make some wise-ass remark after a few seconds.
	if ( IsFalse( FriendlyDead ) )
	{
		Level.TheAISpeechManager.PlaySpeech( 
			WGPawn, 
			PlayerPawn,
			'CommentaryUpperHand',
			,
			, 
			5.0, 
			WGPawn.MyUnit, 
			10.0, 
			20.0 
		);
	}
	else
	{
		Level.TheAISpeechManager.PlaySpeech( 
			WGPawn, 
			PlayerPawn,
			'CommentaryLowerHand',
			,
			, 
			5.0, 
			WGPawn.MyUnit, 
			10.0, 
			20.0 
		);
	}
}

//---------------------------------------------------------
//	SpeakWarnPlayerGetDown
//---------------------------------------------------------
function SpeakWarnPlayerGetDown( Pawn PlayerPawn )
{
	if ( PlayerPawn != None && PlayerPawn.IsHumanControlled() )
	{
		Level.TheAISpeechManager.PlaySpeech(
			WGPawn,
			PlayerPawn,
			'NearMiss',
			,
			,
			1.0,
			PlayerPawn,
			3.0,
			10.0
		);
	}
}

//---------------------------------------------------------
//	SpeakAllyHurt
//---------------------------------------------------------
function SpeakAllyHurt( Pawn Ally )
{
	local Pawn PlayerPawn;
	if ( Ally != None )
	{
		if ( Ally.IsHumanControlled() )
		{
			PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
			Level.TheAISpeechManager.PlaySpeech(
				WGPawn,
				PlayerPawn,
				'PlayerWounded',
				'BuddyWounded',
				,
				1.0,
				Ally,
				3.0,
				4.0
			);
		}
		else
		{
			Level.TheAISpeechManager.ShoutNameOf( WGPawn, PlayerPawn, Ally, 'BuddyWounded', 1.0, 3.0, 4.0 );
		}
	}
}

//---------------------------------------------------------
//	SpeakAllyDied
//---------------------------------------------------------
function SpeakAllyDied( Pawn Ally )
{
	local Pawn PlayerPawn;
	if ( Ally != None )
	{
		PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
		if( Ally.IsA('Tank') )
		{
			Level.TheAISpeechManager.PlaySpeech(
				WGPawn,
				PlayerPawn,
				'AlliedTankKilled',
				,
				,
				1.0,
				WGPawn.MyUnit,
				2.0,
				15.0
			);
		}
		else
		{
			Level.TheAISpeechManager.ShoutNameOf( 
				WGPawn, 
				PlayerPawn, 
				Ally, 
				'BuddyDown', 
				1.0, 
				3.0, 
				4.0 
			);
		}
	}
}

//---------------------------------------------------------
//	SpeakEnemyDied
//---------------------------------------------------------
function SpeakEnemyDied( Pawn aTarget )
{
	local name SpeechName;
	local gbxPawn gbxPTarget;
	local Pawn PlayerPawn;

	if ( aTarget != None )
	{
		if ( aTarget.IsA( 'gbxPawn' ) )
		{
			gbxPTarget = gbxPawn( aTarget );
		}

		// Is this target a tank?
		if ( gbxPTarget != None  )
		{
			if( gbxPTarget.IsTank() )
			{
				SpeechName = 'TankKilled';
			}
			else if( gbxPTarget.Turret != None )
			{
				if( gbxPTarget.Turret.IsMachineGun() )
					SpeechName = 'MG42Killed';
				else
					SpeechName = 'EnemyKilled';
			}
			else
			{
				SpeechName = 'EnemyKilled';
			}
		}
		else
		{		
			SpeechName = 'EnemyKilled';
		}

		// Enemy was killed.
		PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
		Level.TheAISpeechManager.PlaySpeech(
			WGPawn,
			PlayerPawn,
			SpeechName,
			,
			,
			1.0,
			WGPawn.MyUnit,
			2.0,
			15.0
		);
	}
}

//---------------------------------------------------------
//	SpeakMyTargetDied
//---------------------------------------------------------
function SpeakMyTargetDied( Pawn aTarget )
{
	local Pawn PlayerPawn;
	if ( aTarget != None )
	{
		// Enemy was killed.
		PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
		Level.TheAISpeechManager.PlaySpeech(
			WGPawn,
			PlayerPawn,
			'ConfirmedKill',
			,
			,
			0.8,
			aTarget,
			2.0,
			7.0
		);
	}
}

//---------------------------------------------------------
//	SpeakWeveBeenFlanked
//---------------------------------------------------------
function SpeakWeveBeenFlanked()
{
	local Pawn PlayerPawn;
	if ( !Level.Game.IsPawnOnSameTeamAsPlayer(WGPawn) )
	{
		PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
		Level.TheAISpeechManager.PlaySpeech(
			WGPawn,
			PlayerPawn,
			'Flanked',
			,
			,
			0.5,
			WGPawn.MyUnit,
			2.0,
			5.0
		);
	}
}

//---------------------------------------------------------
//	SeePawnHit
//---------------------------------------------------------
// NOTE: This function does not really get called all that often...
function SeePawnHit( Pawn Seen )
{
	if ( Seen != WGPawn )
	{
		if( Pawn.SameTeamAs( Seen ))
		{
			SpeakAllyHurt( Seen );

			if (Level.Game.bHoldFire && (WGPawn.PawnTeam == TEAM_US))  // is this game configured to hold fire?...
			{
				Level.Game.fHoldFireTime = Level.TimeSeconds;  // let 'em have it!
			}
		}
		else
		{
			// This is an enemy.  If he is in my targeted unit, reset the flag that determines 
			// when to start suggesting that we should flank.
			if ( IsTrue( TargetSuppressed ) && LastEnemyUnit != None && Seen.IsA( 'gbxPawn' ) && gbxPawn( Seen ).MyUnit == LastEnemyUnit )
			{
				SetInitialFlagValue( TargetSuppressed, false );
				SetFlagValue( TargetSuppressed, true );
			}
		}
	}
}

//---------------------------------------------------------
//	SeePlayerWarningShot
//---------------------------------------------------------
function SeePlayerWarningShot( Pawn PlayerPawn )
{
	if( PlayerPawn != None && Pawn.SameTeamAs( PlayerPawn ))
	{
		SpeakWarnPlayerGetDown( PlayerPawn );

		if (Level.Game.bHoldFire && (WGPawn.PawnTeam == TEAM_US))  // is this game configured to hold fire?...
		{
			Level.Game.fHoldFireTime = Level.TimeSeconds;  // let 'em have it!
		}
	}
}

//---------------------------------------------------------
//	NotifyTakeHit
//---------------------------------------------------------
function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
{
	local PerceptionPawnHit percep;
	local int ndx;
	local Pawn PlayerPawn;

	// Might need to resort targets to prioritize the guy who just shot me.
	bTargetQueueNeedsSort = true;

	Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );

	FiringController.NotifyTakeHit( InstigatedBy, HitLocation );

	ConsiderPossibleEnemy( InstigatedBy );

	percep = new( None ) class'PerceptionPawnHit';
	percep.PawnHit = Pawn;
	Pawn.PostGBXMessage( percep );


	// Note that this guy actually attacked me.
	PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
	ndx = FindTargetInQueue( InstigatedBy );
	if( ndx >= 0 )
	{
		TargetQueue[ ndx ].ActualAttackLevel += 1.0;
		TargetQueue[ ndx ].DistractionLevel = 1.0;
		SetContactedTarget( ndx );
		TellFriendsAboutAttackLevel( Instigator, TargetQueue[ ndx ].ActualAttackLevel );
	}

	//if( Damage <= 25 )
	//{
	//	log( "Mind::NotifyTakeHit() - PlaySpeech( 'LowImpactWound' )", 'RSC' );
	//	Level.TheAISpeechManager.PlaySpeech(
	//		WGPawn,
	//		PlayerPawn,
	//		'LowImpactWound',
	//		,
	//		,
	//		0.0,
	//		Self,
	//		1.0,
	//		2.0
	//	);
	//}
	//else
	//{
			log( "Mind::NotifyTakeHit() - PlaySpeech( 'Wounded' )", 'RSC' );
			Level.TheAISpeechManager.PlaySpeech(
				WGPawn,
				PlayerPawn,
				'Wounded',
				,
				,
				0.0,
				Self,
				1.0,
				2.0
			);
	//}
}

//---------------------------------------------------------
//	NotifyNearbyTrace
//---------------------------------------------------------
function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
{
	local int ndx;
	local vector NearestPoint;		// The nearest point to the pawn that this trace passed through.
	local float MissDistance;		// How far away from me the bullet passed.
	local float MissDistanceRelative;		// How far away from me the bullet passed, scaled and clamped to (0,1)
	local vector TraceNormal;
	local Pawn PlayerPawn;

//	Log( Name $ "(" $ Pawn.Name $ ").NotifyNearbyTrace( " $ Other $ ", ... )", 'Mind' );

	// Ensure the shot came from an enemy.
	if( Pawn.SameTeamAs( Other.Instigator ))
	{
		return;
	}

	TraceNormal = Normal( Start - End );

	NearestPoint = End + TraceNormal * (( Pawn.Location - End ) dot TraceNormal );

	MissDistance = VSize( NearestPoint - Pawn.Location ) - Pawn.CollisionRadius;
	MissDistanceRelative =
		FClamp(
			MissDistance / ( gbxPawn( Pawn ).MyBulletListener.CollisionRadius - Pawn.CollisionRadius ),
			0.0, 1.0 
	);

	ConsiderPossibleEnemy( Other.Instigator );

	// Note that this guy actually attacked me.
	ndx = FindTargetInQueue( Other.Instigator );
	if( ndx >= 0 )
	{
		TargetQueue[ ndx ].ActualAttackLevel += 0.2;
		TargetQueue[ ndx ].DistractionLevel = 1.0;
		SetContactedTarget( ndx );
		TellFriendsAboutAttackLevel( Other.Instigator, TargetQueue[ ndx ].ActualAttackLevel );
	}

	// Notify the unit that a bullet nearly missed me!
	if( WGPawn.MyUnit != None && UnitControllerAI( WGPawn.MyUnit.MyUnitController ) != None )
	{
		UnitControllerAI( WGPawn.MyUnit.MyUnitController ).MemberSawNearbyBullet( Other.Instigator, MissDistanceRelative );
	}

	//log( "Mind::NotifyNearbyTrace() - " $ Level.TimeSeconds $ "-" $ LastTimeNearbyTrace $ ">" $ TimeBetweenSpeeches, 'RSC' );
	//log( "Mind::NotifyNearbyTrace() - Other=" $ Other $ ",MissDistanceRelative" $ MissDistanceRelative, 'RSC' );
	NumTracesPerSpeech++;
	if( Level.TimeSeconds - LastTimeNearbyTrace > TimeBetweenSpeeches )
	{
		PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;

		log( "Mind::NotifyNearbyTrace() - " $ Level.TimeSeconds $ "-" $ LastTimeNearbyTrace $ ">" $ TimeBetweenSpeeches, 'RSC' );
		log( "Mind::NotifyNearbyTrace() - NumTraces=" $ NumTracesPerSpeech, 'RSC' );
		if( NumTracesPerSpeech > 50 )
		{
			// if this is from a gun, just speak about taking fire
			Level.TheAISpeechManager.PlaySpeech(
				WGPawn,
				PlayerPawn,
				'HeavyFire',
				,
				,
				0.0,
				Self,
				1.0,
				2.0
			);
		}
		else
		{
			// if this is from a gun, just speak about taking fire
			Level.TheAISpeechManager.PlaySpeech(
				WGPawn,
				PlayerPawn,
				'ExposedToFire',
				,
				,
				0.0,
				Self,
				1.0,
				2.0
			);
		}

		// save off the time so we dont speak too often
		LastTimeNearbyTrace = Level.TimeSeconds;
		NumTracesPerSpeech=0;
	}

	// Play animations of noticing nearby bullets, depending on how close they are and our suppression level
	MaybePlayReactToBulletsAnim( MissDistanceRelative );
}

function MaybePlayReactToBulletsAnim( float MissDistanceRelative )
{
	local float NearbyBulletAnimChance;
	
	NearbyBulletAnimChance = FClamp(( 1.0 - MissDistanceRelative ) * WGPawn.MyUnit.MyUnitController.GetSuppressionLevelAnalog(), 0.1, 0.75 );

	if( FRand() < NearbyBulletAnimChance && NextNearbyBulletAnimTime < Level.TimeSeconds )
	{
		//log("****** SJP: NearbyBulletAnimChance:"$NearbyBulletAnimChance$" MissDistanceRelative:"$MissDistanceRelative$" Playing anim on "$WGPawn, 'SJP');

		WGPawn.PlayReactToBulletsAnim();

		NextNearbyBulletAnimTime = Level.TimeSeconds + NearbyBulletAnimDelay;
	}
}

//---------------------------------------------------------
//	IsValidEnemy
//---------------------------------------------------------
function bool IsValidEnemy( Pawn aPawn )
{
	if( WGPawn == None )
	{
		Log( "WARNING: " $ name $ ".IsValidEnemy( " $ aPawn $ " ) found WGPawn == None.", 'Mind' );
		return false;
	}

	return (
		aPawn != None &&
		aPawn.Health > 0 &&
		!Pawn.SameTeamAs( aPawn ) &&
		!( aPawn.Controller.IsA( 'WargamePlayerController') && WargamePlayerController( aPawn.Controller ).bNeverEnemy )
	);
}

//---------------------------------------------------------
//	ConsiderPossibleEnemy
//---------------------------------------------------------
function ConsiderPossibleEnemy( Pawn possibleEnemy )
{
	// Log(name $ "(" $ Pawn.name $ ").ConsiderPossibleEnemy(" $ possibleEnemy.name $")", 'Mind');

	if( gbxPawn( possibleEnemy ) != None && IsValidEnemy( possibleEnemy ))
	{
		AddTarget( gbxPawn( possibleEnemy ));
	}
}

//---------------------------------------------------------
//	RejectNTFCall
//---------------------------------------------------------
function bool RejectNTFCall()
{
	if ( IsFalse( NotifyTargetFailureCalled ) )
	{
		// Don't reject; hasn't been called lately.
		SetFlagValue( NotifyTargetFailureCalled, true );
		return false;
	}
	if ( TimeSinceRaised( NotifyTargetFailureCalled ) < MaxSecondsPerNTF )
	{
		LogSelective( "RejectNTFCall: Rejecting because NTF was called really recently..." );
		return true;
	}
	else
	{
		SetFlagValue( NotifyTargetFailureCalled, false );
		return false;
	}
}

//---------------------------------------------------------
//	NotifyTargetFailure
//---------------------------------------------------------
function NotifyTargetFailure( Pawn Target, optional ETargetFailure FailCode, optional gbxPawn TheBlocker )
{	
	if ( Target == None )
	{
		if ( bUseAIDebugging && AITracker != None )
			AITracker.AddFiringFactor( Firing_TargetDead );
		return;
	}

	if ( Target != Enemy )
	{
		FiringController.SetTarget( Enemy );
		return;
	}

	if ( FailCode == FAIL_TargetDead )
	{			
		RemoveTargetFromQueue( Enemy );
		Enemy = None;
		FiringController.SetTarget( None );
	}

	if ( bUseAIDebugging && AITracker != None )
	{
		switch( FailCode )
		{
		case FAIL_None:
			break;
		case FAIL_FriendlyInWay:
			AITracker.AddFiringFactor( Firing_FriendlyInWay );
			break;
		case FAIL_MuzzleBlocked:
			AITracker.AddFiringFactor( Firing_ShotBlocked );
			break;
		case FAIL_TargetDead:
			AITracker.AddFiringFactor( Firing_TargetDead );
			break;
		case FAIL_NoVantage:
			AITracker.AddFiringFactor( Firing_NoVantage );
			break;
		}
	}

	SetFlagValue( VantageLost, true );
}

//---------------------------------------------------------
//	NotifySurpriseAttack
//---------------------------------------------------------
function NotifySurpriseAttack( gbxPawn Attacker, optional gbxPawn Notifier )
{
	local int ndxAttacker;

	// Set the last-contact-time for this attacker to be now, so that
	// we no longer ignore him when he's outside of our field of view.
	ndxAttacker = FindTargetInQueue( Attacker );
	if ( ndxAttacker < 0 )
	{
		AddTarget( Attacker );
		ndxAttacker = FindTargetInQueue( Attacker );
	}
	
	if( ndxAttacker >= 0 )
	{
		SetContactedTarget( ndxAttacker );
	}
}

//---------------------------------------------------------
//	GetCoverCheckCenter
//---------------------------------------------------------
function ActorLite GetCoverCheckCenter()
{
	if( WGPawn.MyUnit != None && WGPawn.MyUnit.FormationCenter != None )
	{
		return WGPawn.MyUnit.FormationCenter;
	}
	else if ( WGPawn != None )
	{
		return WGPawn.MyClaimedNavPoint;
	}
}

//---------------------------------------------------------
//	GrenadeTossCallBack
//---------------------------------------------------------
function GrenadeTossCallBack()
{
	FiringController.GrenadeTossCallBack();
}

/////////////////////////////////////////////////////////////////////////
// Low-level setting determinations
/////////////////////////////////////////////////////////////////////////

//---------------------------------------------------------
//	IsStateSticky
//---------------------------------------------------------
function bool IsStateSticky()
{
	return (Level.TimeSeconds - StateStartTime ) < StateStickTime;
}

//---------------------------------------------------------
//	DecideState
//---------------------------------------------------------
function DecideState()
{
	// Intentionally blank in global.
}

//---------------------------------------------------------
//	DecideWeaponAim
//---------------------------------------------------------
function DecideWeaponAim()
{
	// Intentionally blank in global.
}

//---------------------------------------------------------
//	DecideMaxSpeed
//---------------------------------------------------------
function DecideMaxSpeed()
{
	// Intentionally blank in global.
}

//---------------------------------------------------------
//	DecidePosture
//---------------------------------------------------------
function DecidePosture()
{
	// Intentionally blank in global.
}

//---------------------------------------------------------
//	DecideFacingPolicy
//---------------------------------------------------------
function DecideFacingPolicy()
{
	// Intentionally blank in global.
}

//---------------------------------------------------------
//	BeginState
//---------------------------------------------------------
function BeginState()
{
	StateStartTime = Level.TimeSeconds;

	if ( Pawn != None && WGPawn != None )
	{
		DecidePosture();
		DecideWeaponAim();
		DecideMaxSpeed();
		DecideFacingPolicy();
	}
}

//---------------------------------------------------------
//	LeaveFiringFromCover
//---------------------------------------------------------
function LeaveFiringFromCover( name newState, optional ActorLite NewDestination )
{
	log("NAJ**** ERROR: Mind::LeaveFiringFromCover() global function called.", 'naj');
}

//---------------------------------------------------------
//	FaceAwayFromWalls
//---------------------------------------------------------
function FaceAwayFromWalls()
{
	local int x, i, min, finalMin, size, largestSize;
	local Rotator Temp;
	local byte CoverBits;

	min = -1;
	finalMin = -1;
	size = 0;
	largestSize = 0;

	// GBX:PAD: Ensure that WGPawn and MyClaimedNavPoint exist since otherwise it dumps a bunch of accessed none messages in the log files.
	if ( (WGPawn == None) || (WGPawn.MyRecentlyTouchedNavPoint == None) )
		return;

	//LogSelective( "FaceAwayFromWalls." );

	// Find the largest group of contiguous cover-bits having no cover.  
	// Find the midpoint of this group, and face in that direction.
	// Algorithm: Loop around twice, counting contiguous groups.  After you've
	// gone around a full lap, quit at the first covered bit.
	for ( x = 0; x < 16; ++x )
	{
		//LogSelective( "FaceAwayFromWalls: x="$x );

		// Get the cover bits.  First try the standing bits, and if there is no standing cover try the crouched bits.
		for ( i = 2; i > 0; --i )
		{
			CoverBits = 0;
			if (WGPawn.MyRecentlyTouchedNavPoint.bIsNavigationPoint)
				CoverBits = NavigationPoint(WGPawn.MyRecentlyTouchedNavPoint).CoverBits[i];
			else if (WGPawn.MyRecentlyTouchedNavPoint.bIsNavigationPointLite)
				CoverBits = NavigationPointLite(WGPawn.MyRecentlyTouchedNavPoint).CoverBits[i];
			
			if ( CoverBits != 0x0 )
			{
				break;
			}
		}

		// If there is no cover in the standing and crouched postures, don't do anything.
		if ( CoverBits == 0x0 )
		{
			//LogSelective( "FaceAwayFromWalls: Cover bits iz zero in direction x="$x );
			return;
		}

		if ( ( CoverBits & (1 << (x%8))) == 0 )
		{
			// No cover in this direction.
			//LogSelective( "FaceAwayFromWalls: NO cover in direction x="$x );
			if ( min == -1 )
			{
				min = x;
				size = 1;
			}
			else
			{
				size++;
			}
			
			if ( size > largestSize )
			{
				largestSize = size;
			}
		}
		else
		{			
			// Cover in this direction.
			//LogSelective( "FaceAwayFromWalls: cover in direction x="$x );
			if ( size == largestSize )
			{
				finalMin = min;
				min = -1;
				size = 0;
			}

			if ( x > 7 )
			{
				break;
			}
		}
	}

	if ( largestSize > 0 )
	{
		x = ( ( finalMin + (finalMin+largestSize) ) / 2 ) % 8;
		// DEBUG
		//x = 0;
		//LogSelective( "FaceAwayFromWalls: Best direction x="$x );
		Temp.Yaw = (x * 8192) & 65535;
		
		SetFacingPolicy( FACE_Vector );
		FacingVector = WGPawn.Location + 500.0 * Vector( Temp );

		//LogSelective( "FaceAwayFromWalls: Offset="$( FacingVector - WGPawn.Location ) );
	}
}

function bool GetWallFacingVector( bool bCheckStanding, bool bCheckCrouched, out Vector WallFacingVect )
{
	local int x, i, min, finalMin, size, largestSize;
	local Rotator Temp;
	local byte CoverBits;

	min = -1;
	finalMin = -1;
	size = 0;
	largestSize = 0;

	// GBX:PAD: Ensure that WGPawn and MyClaimedNavPoint exist since otherwise it dumps a bunch of accessed none messages in the log files.
	if ( (WGPawn == None) || (WGPawn.MyRecentlyTouchedNavPoint == None) )
		return false;

	// Corner-point cases are easy.  Use the directional arrow.
	if ( WGPawn.MyRecentlyTouchedNavPoint.IsA( 'CornerPoint' ) )
	{
		Temp = CornerPoint( WGPawn.MyRecentlyTouchedNavPoint ).Rotation;
		Temp.Pitch = 0;
		WallFacingVect = -1 * Vector( Temp );
		return true;
	}

	// Find the largest group of contiguous cover-bits having cover.  
	// Find the midpoint of this group, and face in that direction.
	// Algorithm: Loop around twice, counting contiguous groups.  After you've
	// gone around a full lap, quit at the first uncovered bit.
	for ( x = 0; x < 16; ++x )
	{
		// Get the cover bits.  First try the standing bits, and if there is no standing cover try the crouched bits.
		for ( i = 2; i > 0; --i )
		{			
			CoverBits = 0;

			if ( !bCheckStanding && i == 2 )
				continue;
			else if ( !bCheckCrouched && i == 1 )
				continue;

			if (WGPawn.MyRecentlyTouchedNavPoint.bIsNavigationPoint)
				CoverBits = NavigationPoint(WGPawn.MyRecentlyTouchedNavPoint).CoverBits[i];
			else if (WGPawn.MyRecentlyTouchedNavPoint.bIsNavigationPointLite)
				CoverBits = NavigationPointLite(WGPawn.MyRecentlyTouchedNavPoint).CoverBits[i];

			if ( CoverBits != 0x0 )
			{
				break;
			}
		}

		// If there is no cover in the standing and crouched postures, don't do anything.
		if ( CoverBits == 0x0 )
		{
			return false;
		}

		if ( ( CoverBits & (1 << (x%8))) != 0 )
		{
			// Cover in this direction.
			if ( min == -1 )
			{
				min = x;
				size = 1;
			}
			else
			{
				size++;
			}
			
			if ( size > largestSize )
			{
				largestSize = size;
			}
		}
		else
		{
			// No Cover in this direction.
			if ( size == largestSize )
			{
				finalMin = min;
				min = -1;
				size = 0;
			}

			if ( x > 7 )
			{
				break;
			}
		}
	}

	if ( largestSize > 0 )
	{
		x = ( ( finalMin + (finalMin+largestSize) ) / 2 ) % 8;
		Temp.Yaw = (x * 8192) & 65535;
		
		WallFacingVect = Vector( Temp );
		return true;
	}

	return false;
}

//---------------------------------------------------------
//	FaceTowardWalls
//---------------------------------------------------------
function FaceTowardWalls()
{
	local Vector WallFacingVect;

	if ( GetWallFacingVector( false, true, WallFacingVect ) )
	{
		SetFacingPolicy( FACE_Vector );
		FacingVector = WGPawn.Location + 500.0 * WallFacingVect;
	}
}

//---------------------------------------------------------
//	GrenadesOKAtThisRange
//---------------------------------------------------------
function bool GrenadesOKAtThisRange( float Dist )
{
	local bool bResult;
	
	if ( bShouldAssault )
	{
		return false;
	}
	else
	{
		bResult = ( Dist > CombatRadius_NoGrenades && Dist <= CombatRadius_Grenade );
	}
	LogSelective( "GrenadesOKAtThisRange(): "$bResult );
	
	return bResult;
}

//---------------------------------------------------------
//	ReportThrowingGrenade
//---------------------------------------------------------
// This function reports back to the UnitController that a member is 
// or is not throwing a grenade.  This allows the UC to decide whether
// to make the squad wait to rush the enemy until all grenades have exploded.
function ReportThrowingGrenade( bool bIsThrowing )
{
	LogSelective( "ReportThrowingGrenade: "$bIsThrowing );
	WGPawn.MyUnit.MyUnitController.MemberThrowingGrenade( WGPawn, bIsThrowing );
}

//---------------------------------------------------------
//	FarEnoughFromEnemiesToBlabber
//---------------------------------------------------------
function bool FarEnoughFromEnemiesToBlabber()
{
	local int ndx;
	local float ClosestDistance;
	local bool bAtLeastOne;

	ClosestDistance = 99999;
	for( ndx=0; ndx < TargetQueue.Length; ++ndx )
	{
		if ( TargetQueue[ ndx ].bIgnored == 0 && TargetQueue[ ndx ].TargetDistance < ClosestDistance )
		{
			bAtLeastOne = true;
			ClosestDistance = TargetQueue[ ndx ].TargetDistance;
		}
	}

	if( bAtLeastOne )
		return ClosestDistance > CombatRadius_CommentaryEnemies;
	else
		return true;
}

//---------------------------------------------------------
//	CloseEnoughToPlayerToBlabber
//---------------------------------------------------------
// Traverse up the tree of units and their superunits, looking for a player-pawn.
// When you find one, check his distance from the speaker.
function bool CloseEnoughToPlayerToBlabber()
{
	local gbxPawn PlayerPawn;
	local float DistToPlayer;
	local Unit CurUnit;

	// Find the player first.
	if ( WGPawn.MyUnit == None )
		return false;
	else
	{
		CurUnit = WGPawn.MyUnit;

		while ( PlayerPawn == None )
		{
			if ( CurUnit.Leader != None && CurUnit.Leader.IsHumanControlled() )
				PlayerPawn = CurUnit.Leader;
			else
			{
				if ( CurUnit.SuperUnit != None && CurUnit.SuperUnit != CurUnit )
					CurUnit = CurUnit.SuperUnit;
				else
					return false;
			}
		}

		if ( PlayerPawn != None )
		{
			DistToPlayer = VSize( PlayerPawn.Location - WGPawn.Location );
			if ( DistToPlayer <= CombatRadius_CommentaryPlayer )
			{
				return true;
			}
		}

		return false;
	}	
}

//---------------------------------------------------------
//	Approaching
//---------------------------------------------------------
// This function is called by tanks and other heavy vehicles that
// can potentially squash the Pawn if he doesn't move out the way.
function Approaching(Actor Other, Vector OtherMovementDirection)
{
	// ASSUMPTION: The caller has done all the work of claiming nav points
	// that will be "off-limits" for the next few seconds.  In the case of
	// tanks, these are nodes that are directly in front of the tank for a
	// few feet.

	if ((fApproachingTime + 3.0) > Level.TimeSeconds)
		return;  // ignore approaching messages if one received very recently

	fApproachingTime = Level.TimeSeconds;
	
	if ( bUseAIDebugging && AITracker != None )
	{
		AITracker.StartNewMove();
		AITracker.AddMoveReason( ReasonMove_VehicleApproaching );
		LastNodeSearch.MoveReason = ReasonMove_VehicleApproaching;
	}

	DecideDestApproaching( Other, OtherMovementDirection );
}

function TransitionToRelaxed()
{
	if ( Level.Game.IsPawnOnSameTeamAsPlayer(WGPawn) && WGPawn.eWeaponAimedState == WAS_CombatRelaxed && !WGPawn.IsTransitioning() && MountController != None )
	{
		MountController.DoMountAction( Mount_ChangeToRelaxed, None, false, false, class'RelaxedCallback', WGPawn.Rotation );
	}
}

function TransitionToCombatReady()
{
	if ( Level.Game.IsPawnOnSameTeamAsPlayer(WGPawn) && WGPawn.eWeaponAimedState == WAS_Relaxed && !WGPawn.IsTransitioning() && !WGPawn.m_fDispositionAnimPlaying && MountController != None && !WGPawn.bDontTransitionToCombat )
	{
		MountController.DoMountAction( Mount_ChangeToCombatReady, None, false, false, class'CombatReadyCallback', WGPawn.Rotation );
	}
	else
	{		
		WGPawn.bDontTransitionToCombat = false;
		NotifyCombatReady();
	}
}

function NotifyCombatReady()
{
	local float ThinkStart;

	TimerInterval = Level.AIMaxThinkInterval;
	ThinkStart = 1 + Level.AIGetNextThinkStart();
	SetTimer( ThinkStart, true );

	if ( !IsInCombat() && !bPendingFormationChange)
		SetFlagValue( StoppedAndIdle, true );	// Initial value plus "raised" timestamp.

	GotoState( 'InCombat' );
}

function NotifyRelaxed() {}

/////////////////////////////////////////////////////////////////////////
// States
/////////////////////////////////////////////////////////////////////////

//=========================================================
//	State RelaxedTalkingToPlayer
//=========================================================
state RelaxedTalkingToPlayer
{
	//---------------------------------------------------------
	//	BeginState (RelaxedTalkingToPlayer)
	//---------------------------------------------------------
	function BeginState()
	{
		TransitionToRelaxed();
	}

	//---------------------------------------------------------
	//	NotifyRelaxed (RelaxedTalkingToPlayer)
	//---------------------------------------------------------
	function NotifyRelaxed() {}

	//---------------------------------------------------------
	//	NotifyFormationCenterChange (RelaxedTalkingToPlayer)
	//---------------------------------------------------------
	function NotifyFormationCenterChange()
	{
		Global.NotifyFormationCenterChange();
		
		SetFlagValue( PlayerIsTalkingToMe, false );

		Pawn.RotationRate = Pawn.Default.RotationRate;
		RotationRate = Default.RotationRate;
		AcquisitionYawRate = Default.AcquisitionYawRate;
		
		//TransitionToCombatReady();
		if ( SalutationsController != None )
			SalutationsController.StopTrackingPlayer();
		GotoState( 'InCombat' );
	}

	//---------------------------------------------------------
	//	SetPlayerAddressingMe (RelaxedTalkingToPlayer)
	//---------------------------------------------------------
	function SetPlayerAddressingMe( bool bAddressing )
	{
		if ( bAddressing )
			return;		// No use doing anything unless the player has walked away.

		SetFlagValue( PlayerIsTalkingToMe, bAddressing );
		WGPawn.LookAtPlayerOverShoulder( bAddressing );
	}

	//---------------------------------------------------------
	//	DecideState (RelaxedTalkingToPlayer)
	//---------------------------------------------------------
	function DecideState() 
	{
		if ( IsFalse( PlayerIsTalkingToMe ) && TimeSinceLowered( PlayerIsTalkingToMe ) > 2.0f )
		{
			TransitionToCombatReady();
		}
	}

	//---------------------------------------------------------
	//	DecideMaxSpeed (RelaxedTalkingToPlayer)
	//---------------------------------------------------------
	function DecideMaxSpeed() 
	{
	}

	//---------------------------------------------------------
	//	DecideWeaponAim (RelaxedTalkingToPlayer)
	//---------------------------------------------------------
	function DecideWeaponAim()
	{
		WGPawn.SetWeaponAimedState( WAS_Relaxed );
	}

	//---------------------------------------------------------
	//	DecidePosture (RelaxedTalkingToPlayer)
	//---------------------------------------------------------
	function DecidePosture() 
	{
		WGPawn.StartGoingToStand();
	}

	//---------------------------------------------------------
	//	DecideFacingPolicy (RelaxedTalkingToPlayer)
	//---------------------------------------------------------
	function DecideFacingPolicy() 
	{
		local Vector VectToPlayer;

		WGPawn.bDoHeadTurn = true;

		if ( IsTrue( PlayerIsTalkingToMe ) )
		{
			Pawn.RotationRate = RotationRateRelaxed;
			RotationRate = RotationRateRelaxed;
			AcquisitionYawRate = RotationRateRelaxed.Yaw;

			VectToPlayer = Level.GetLocalPlayerController().Pawn.Location - WGPawn.Location;
			VectToPlayer.Z = 0;

			if ( Vector( WGPawn.Rotation ) dot Normal( VectToPlayer ) < 0.95 ) 
				FacingVector = Level.GetLocalPlayerController().Pawn.Location;

			SetFacingPolicy( FACE_Vector );
		}
	}
}

function bool ShouldMoveDueToTargetFailure() { return false; }

//=========================================================
//	State InCombat
//=========================================================
state InCombat
{
	// In this state, we're trying to get under cover as quickly as possible.
	// Later, if we have a target we'll try to attack the target from cover.

	//---------------------------------------------------------
	//	BeginState (InCombat)
	//---------------------------------------------------------
	function BeginState()
	{
		if ( WGPawn.MyUnit == None )
		{
			//log( "******** ERROR: ("$Self.Name$") Pawn "$WGPawn.Name$" has not been assigned a unit!" );
		}

		Global.BeginState();
		LastLookedForCoverTime = Level.TimeSeconds + ForceLookForCover;

		WGPawn.bDoTorsoTwist = true;
		DecideFacingPolicy();	// GBX:naj - added 2/9/04

		// Did a move order get sneaked in before this Mind got initialized?
		if ( bPendingFormationChange )
		{
			LogSelective( "BeginState: There was a FORMC change while in the default state.  Re-executing it now." );
			NotifyFormationCenterChange();
			bPendingFormationChange = false;
		}
	}

	//---------------------------------------------------------
	//	EndState (InCombat)
	//---------------------------------------------------------
	function EndState()
	{
		Global.EndState();
	}

	//---------------------------------------------------------
	//	DecideWeaponAim (InCombat)
	//---------------------------------------------------------
	function DecideWeaponAim()
	{
		if ( WGPawn.eWeaponAimedState == WAS_Relaxed || 
			( IsTrue( StoppedAndIdle ) && TimeSinceRaised( StoppedAndIdle ) > 3.0 ) )
		{
			WGPawn.SetWeaponAimedState( WAS_CombatRelaxed );
		}
	}

	//---------------------------------------------------------
	//	DecideMaxSpeed (InCombat)
	//---------------------------------------------------------
	function DecideMaxSpeed()
	{
		if ( WGPawn == None )
			return;
		else if ( WGPawn.MyUnit == None )
		{
			WGPawn.SetMaxAllowedSpeed( SL_Running );
			return;
		}

		// If I have been ordered to fall in,
		// check if I am so far away from the super unit that I should sprint
		// to keep up.
		if ( WGPawn.MyUnit.bAttachedToSuperUnit )
		{
			if ( WGPawn.MyUnit.IsTooFarFromSuperUnit( WGPawn.Location ) )
			{
				LogSelective( "DecideMaxSpeed: Too far from super-unit." );
				WGPawn.SetMaxAllowedSpeed( SL_Sprinting );
			}
		}
		else
		{
			WGPawn.SetMaxAllowedSpeed( SL_Running );
		}
	}

	//---------------------------------------------------------
	//	NotifyFormationCenterChange (InCombat)
	//---------------------------------------------------------
	function NotifyFormationCenterChange()
	{
		LogSelective( "NotifyFormationCenterChange." );
		
		PrepareForFormationCenterChange();

		if ( bShouldAssault )
		{
			if ( bUseAIDebugging && AITracker != None )
			{
				AITracker.StartNewMove();
				AITracker.AddMoveReason( ReasonMove_Assaulting );
				LastNodeSearch.MoveReason = ReasonMove_Assaulting;
			}
			DecideDestAnywhereForgetCover( true );
		}
		else
		{
			if ( bUseAIDebugging && AITracker != None )
			{
				AITracker.StartNewMove();
				AITracker.AddMoveReason( ReasonMove_MoveOrder );
				LastNodeSearch.MoveReason = ReasonMove_MoveOrder;
			}
			DecideDestAnywhere();
		}
	}

	//---------------------------------------------------------
	//	NotifyTargetFailure (InCombat)
	//---------------------------------------------------------
	function NotifyTargetFailure( Pawn Target, optional ETargetFailure FailCode, optional gbxPawn TheBlocker )
	{
		if ( RejectNTFCall() )
			return;

		Global.NotifyTargetFailure( Target, FailCode, TheBlocker );		

		// Don't do anything until the pawn has stopped maneuvering to his destination.
		if ( NavigationController.bIsNavigating )
			return;

		// If blocked by a friendly who happens to be a human-controlled player, tell him to "get outta da way!"
		if ( FailCode == FAIL_FriendlyInWay )
		{
			if ( TheBlocker != None && TheBlocker.IsHumanControlled() )
			{
				SetFlagValue( BeingBlockedByPlayer, true );

				if ( TimeSinceRaised( BeingBlockedByPlayer ) > 4.0 && CloseEnoughToPlayerToBlabber() )
				{
					SpeakOuttaTheWayBuddy( TheBlocker );
				}
			}
		}

		if ( FailCode == FAIL_NoVantage || FailCode == FAIL_MuzzleBlocked || FailCode == FAIL_FriendlyInWay )
		{
			RelegateEnemy();

			//if ( bBestTargetRelegated )
			if ( ShouldMoveDueToTargetFailure() )
			{
				MoveDueToTargetFailure( FailCode );
			}
		}
	}	
	
	//---------------------------------------------------------
	//	ShouldMoveDueToTargetFailure (InCombat)
	//---------------------------------------------------------
	function bool ShouldMoveDueToTargetFailure()
	{
		local int ndx;

		if ( Enemy == None )
		{
			return false;
		}

		ndx = FindTargetInQueue( Enemy );		

		// You should try moving for vantage if:
		// 1) You've relegated all of your targets;
		// 2) You've been flanked;
		// 3) Your enemy is a human player;
		// 4) Your enemy is within the no-relegation distance.
		//
		return	bBestTargetRelegated || 
				IsTrue( IveBeenFlanked ) || 
				Enemy.IsHumanControlled() || 
				( ndx > -1 && ( TargetQueue[ndx].TargetDistance <= CombatRadius_NoRelegation ) );
	}

	//---------------------------------------------------------
	//	MoveDueToTargetFailure (InCombat)
	//---------------------------------------------------------
	// Substates override this as needed.
	function MoveDueToTargetFailure( ETargetFailure FailCode )
	{
		if ( !bUseScriptedTargets )
		{			
			StartNewMoveAIDebugCam( FailCode );
			DecideDestElsewhereNew( true );
		}
	}

	//---------------------------------------------------------
	//	StartNewMoveAIDebugCam (InCombat)
	//---------------------------------------------------------
	function StartNewMoveAIDebugCam( ETargetFailure FailCode )
	{
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.StartNewMove();
			if ( FailCode == FAIL_FriendlyInWay )
			{								
				AITracker.AddMoveReason( ReasonMove_FriendlyFire );					
				LastNodeSearch.MoveReason = ReasonMove_FriendlyFire;
			}
			else if ( FailCode == FAIL_NoVantage )
			{
				AITracker.AddMoveReason( ReasonMove_NoVantage );
				LastNodeSearch.MoveReason = ReasonMove_NoVantage;
			}
			else if ( FailCode == FAIL_MuzzleBlocked )
			{
				AITracker.AddMoveReason( ReasonMove_MuzzleBlocked );
				LastNodeSearch.MoveReason = ReasonMove_MuzzleBlocked;
			}
		}
	}

	//---------------------------------------------------------
	//	DecidePosture (InCombat)
	//---------------------------------------------------------
	function DecidePosture()
	{
		if ( NavigationController.bIsNavigating )
		{
			RequestPawnToStand();
		}
		// Otherwise, let the FiringController decide facing policy in this state.		

	}

	//---------------------------------------------------------
	//	DecideFacingPolicy (InCombat)
	//---------------------------------------------------------
	function DecideFacingPolicy()
	{
		local Rotator YawOffset;
		local bool bIsInCombat, bHasEnemy, bIsNavigating;
		local name AnimName;
		local float AnimFrame, AnimRate;

		bIsInCombat = IsInCombat();
		bHasEnemy = ( Enemy != None );
		bIsNavigating = IsNavigating();

		////////////////////////////////////////////////////
		// Next: update the rotation speed.
		if	( bIsInCombat || 
				( bIsNavigating && 
				( IsFalse( StoppedAndIdle ) && TimeSinceLowered( StoppedAndIdle ) <= 2.0 ) )
			)
		{
			WGPawn.RotationRate = RotationRateInCombat;
			RotationRate = RotationRateInCombat;
			AcquisitionYawRate = RotationRateInCombat.Yaw;
		}
		else if ( IsTrue( StoppedAndIdle ) && IsFalse( PlayerIsTalkingToMe ) && Level.Game.IsPawnOnSameTeamAsPlayer(WGPawn) )
		{
			Pawn.RotationRate = RotationRateRelaxed;
			RotationRate = RotationRateRelaxed;
			AcquisitionYawRate = RotationRateRelaxed.Yaw;
		}
		else
		{
			Pawn.RotationRate = Pawn.Default.RotationRate;
			RotationRate = Default.RotationRate;
			AcquisitionYawRate = Default.AcquisitionYawRate;
		}

		////////////////////////////////////////////////////
		// Finally, decide where to face.
		if ( !bIsNavigating && bHasEnemy )
		{
			// Always face your enemy when stationary.
			RequestFacingPolicy( FACE_Enemy );
		}
		else if ( FiringController.OKToControlFacingPolicy() )
		{
			// If the pawn has just stopped and is idle (not in combat), make him face away from his formation center.
			if ( IsRaised( StoppedAndIdle) && TimeSinceRaised( StoppedAndIdle ) > 3.0f )
			{
				if ( WGPawn.MyUnit.FormationCenter != None )
					BaseAlertDirection = Normal( WGPawn.Location - GetLocation( WGPawn.MyUnit.FormationCenter ) );
				else
					BaseAlertDirection = Vector( WGPawn.Rotation );

				FacingVector = Pawn.Location + 1000.0 * BaseAlertDirection;
				SetFacingPolicy( FACE_Vector );
				NextShiftFacingTime = Level.TimeSeconds + 10.0f + Rand( 8 );
			}
			// Maybe he has been stopped and idle for a while.  Make him shift his facing direction around to look more lifelike.
			else if ( IsTrue( StoppedAndIdle ) && TimeSinceRaised( StoppedAndIdle ) > 3.0f )
			{	
				if ( NextShiftFacingTime < 0.000001f || Level.TimeSeconds > NextShiftFacingTime )
				{
					// Horrible hack alert:  The pawn combat-ready idle animations look cool but most of them pop badly 
					// when blended with turn anims. Only one of them blends perfectly.  So, don't do any turning 
					// unless that idle is the current playing animation.
					WGPawn.GetAnimParams( 0, AnimName, AnimFrame, AnimRate );
					if ( AnimName == 'standing_idle_combat_1' )
					{
						YawOffset.Yaw = 5460 + FRand()*3642;		// Min 15 deg, max 45 deg.
						if ( bShiftFacingLeft )
							YawOffset.Yaw = Rotator( BaseAlertDirection ).Yaw - YawOffset.Yaw;
						else
							YawOffset.Yaw = Rotator( BaseAlertDirection ).Yaw + YawOffset.Yaw;

						bShiftFacingLeft = !bShiftFacingLeft;
						SetFacingPolicy( FACE_Vector );
						FacingVector = Pawn.Location + 1000.0 * Vector( YawOffset );
						NextShiftFacingTime = Level.TimeSeconds + 10.0f + Rand( 8 );
					}
				}
				
				RequestFacingPolicy( FACE_Vector );
			}
			// Otherwise, face the destination because we're not sure what else to do.
			else
			{				
				RequestFacingPolicy( FACE_Destination );
			}
		}
	}

	//---------------------------------------------------------
	//	CoverPointStolen (InCombat)
	//---------------------------------------------------------
	event CoverPointStolen(ActorLite NavPoint)
	{
		LogSelective( "CoverPointStolen." );

		// another Pawn stole my cover point, check for other available cover points...
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.StartNewMove();
			AITracker.AddMoveReason( ReasonMove_CoverPointStolen );
			LastNodeSearch.MoveReason = ReasonMove_CoverPointStolen;
		}
		DecideDestAnywhere();		// "here" will no longer include the stolen point, since it's been claimed.
	}
	
	//---------------------------------------------------------
	//	NotifyTakeHit (InCombat)
	//---------------------------------------------------------
	// When shot and not currently moving to a destination, by god, get a new destination.
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{
		Global.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );
		if ( !NavigationController.bIsNavigating )
		{
			if ( bUseAIDebugging && AITracker != None )
			{
				AITracker.StartNewMove();
				AITracker.AddMoveReason( ReasonMove_TakingFire );
				LastNodeSearch.MoveReason = ReasonMove_TakingFire;
			}
			DecideDestElsewhere();
		}
	}

	//---------------------------------------------------------
	//	SetDesiredDestination (InCombat)
	//---------------------------------------------------------
	function SetDesiredDestination( ActorLite CoverPoint, optional bool bMustLeaveCover )
	{
		LogSelective( "SetDesiredDestination().  CoverPoint=="$CoverPoint );

		if( CoverPoint != None )
		{
			ClaimNavPoint( CoverPoint );  // claim the destination point

			if( WorstThreats.Length > 0 )
			{
				LogSelective( "SetDesiredDestination(): Maneuvering to actor "$CoverPoint.Name$" with cover." );
				NavigationController.ManeuverToActorWithCover( CoverPoint, WorstThreats[ 0 ].Target.Location, true, 0.5 );
				
				if ( bShouldAssault && !IsInState( 'Assaulting' ) )
				{					
					GotoState( 'Assaulting' );
				}
			}
			else
			{
				LogSelective( "SetDesiredDestination(): Maneuvering to actor without cover." );
				NavigationController.ManeuverToActor( CoverPoint, true );
			}
		}
	}

	//---------------------------------------------------------
	//	RequestFacingPolicy (InCombat)
	//---------------------------------------------------------
	function bool RequestFacingPolicy( EFacingPolicy policy )
	{
		// TEST: ALLOW THE FC TO DETERMINE FACING POLICY.
		return Global.RequestFacingPolicy( policy );
		// Deny FP requests in this state.
		//return false;
	}

	//---------------------------------------------------------
	//	SetEnemy (InCombat)
	//---------------------------------------------------------
	function bool SetEnemy( Pawn newEnemy )
	{
		// GBX:naj - WARNING! This function is a ticking time bomb.  It returns a bool but contains a GotoState().
		local bool bChanged;
		bChanged = Global.SetEnemy( newEnemy );

		// Consider going into firing from cover state.
		if( bChanged && WGPawn.MyClaimedNavPoint != None && ShouldGoIntoFFC() && !bLastCoverCheckFailed )
		{
			GotoState( 'FiringFromCover' );
		}

		return bChanged;
	}

	//---------------------------------------------------------
	//	ManeuverComplete (InCombat)
	//---------------------------------------------------------
	function ManeuverComplete()
	{
		Global.ManeuverComplete();

		LogSelective( "ManeuverComplete().  Considering going into FFC." );

		// Consider going into firing from cover state.
		if( WGPawn.MyClaimedNavPoint != None && ShouldGoIntoFFC())
		{
			GotoState( 'FiringFromCover' );
			return;		// Warning: Don't put any code after this GotoState()!
		}
	}

	//---------------------------------------------------------
	//	DecideState (InCombat)
	//---------------------------------------------------------
	function DecideState()
	{
		if( IsStateSticky() )
		{
			return;
		}

		if ( ShouldMelee() )
		{
			GotoState( 'Melee' );
		}
		else if( ShouldAssault() )
		{
			GotoState( 'Assaulting' );
		}
		else if( ShouldFrenzy() )
		{
			GotoState( 'Frenzied' );
		}
		// Consider going into firing from cover mode.
		else if( WGPawn.MyClaimedNavPoint != None && ShouldGoIntoFFC())
		{
			GotoState( 'FiringFromCover' );
		}
	}

	//---------------------------------------------------------
	//	Timer (InCombat)
	//---------------------------------------------------------
	function Timer()
	{
		Global.Timer();

		// Don't linger in the open very long; try to find a better spot.
		if( IsInCombat() &&
			!bDontInterruptMe &&
			!NavigationController.bIsNavigating &&
			GetStateName() == 'InCombat' &&
			Level.TimeSeconds > LastLookedForCoverTime + ForceLookForCover )
		{
			LogSelective( "Timer(): Looking for a better spot because the pawn has lingered out in the open for too long." );
			LastLookedForCoverTime = Level.TimeSeconds;

			if ( !bUseScriptedTargets && bUseAIDebugging && AITracker != None )
			{
				AITracker.StartNewMove();
				AITracker.AddMoveReason( ReasonMove_Exposed );
				LastNodeSearch.MoveReason = ReasonMove_Exposed;
			}
			
			DecideDestAnywhereHasPerfectCover();
		}
	}	
}

function RequestStopFiringFromCover();
function bool IsAllowedToUseVantage() { return false; }
function DoMeleeLunge() {}
function MoveDueToTargetFailure( ETargetFailure FailCode ) {}

//=========================================================
//	State FiringFromCover
//=========================================================
state FiringFromCover extends InCombat
{
	// In this state, the firing controller manages the pawn in order to keep
	// the pawn in cover

	//---------------------------------------------------------
	//	BeginState (FiringFromCover)
	//---------------------------------------------------------
	function BeginState()
	{
		LogSelective( "BeginState()." );		
		Global.BeginState();

		WGPawn.SetMyRecentlyTouchedNavPoint( WGPawn.MyClaimedNavPoint );
		SetFlagValue( HasExtendedDeadlockProtection, false );

		FiringController.StartFiringFromCover( Enemy );

		LastSwitchedCoverTime = Level.TimeSeconds;
		TimeLastNoHadVantage = 0.0;

		SetFlagValue( StoppedAndIdle, false );		
		SetFlagValue( IveBeenFlanked, false );
	}

	//---------------------------------------------------------
	//	EndState (FiringFromCover)
	//---------------------------------------------------------
	function EndState()
	{
		PendingGestureAnim = '';		// Safeguard.		
	}

	//---------------------------------------------------------
	//	UnPossess (FiringFromCover)
	//---------------------------------------------------------
	// Probably called via an ACTION_ChangeController TriggeredScript call.  Clean up the pawn's cover-logic variables 
	// before handing it over to the new controller.
	function UnPossess()
	{		
		WGPawn.BreakOutOfHunker();
		LogSelective( "Mind.UnPossess." );
		Super.UnPossess();
	}

	//---------------------------------------------------------
	//	IsFiringFromCover (FiringFromCover)
	//---------------------------------------------------------
	function bool IsFiringFromCover()
	{
		return true;
	}

	//---------------------------------------------------------
	//	DecideWeaponAim (FiringFromCover)
	//---------------------------------------------------------
	function DecideWeaponAim()
	{
		if ( WGPawn.m_bStandingBackToWall )
		{
			if ( IsFalse( PlayerIsTalkingToMe ) || IsInCombat() || WGPawn.eWeaponAimedState != WAS_Relaxed )
				Super.DecideWeaponAim();
		}
	}

	//---------------------------------------------------------
	//	DecideMaxSpeed (FiringFromCover)
	//---------------------------------------------------------
	function DecideMaxSpeed()
	{
		// Do nothing in this state.
	}

	//---------------------------------------------------------
	//	DecidePosture (FiringFromCover)
	//---------------------------------------------------------
	function DecidePosture()
	{
		// Do nothing in this state.
	}

	//---------------------------------------------------------
	//	DecideFacingPolicy (FiringFromCover)
	//---------------------------------------------------------
	function DecideFacingPolicy()
	{
		// Turn on head-tracking if the player is talking with the pawn during a non-combat situation.
		if ( WGPawn.m_bStandingBackToWall && IsTrue( PlayerIsTalkingToMe ) && !IsInCombat() )
			WGPawn.bDoHeadTurn = true;
		else
			WGPawn.bDoHeadTurn = false;
	}

	//---------------------------------------------------------
	//	NotifyLosingCoverPoint (FiringFromCover)
	//---------------------------------------------------------
	function NotifyLosingCoverPoint()
	{			
		// Oops. Can't do firing from cover if the cover point is lost. Go back to InCombat.
		LogSelective( "NotifyLosingCoverPoint()." );
		if ( bUseAIDebugging && AITracker != None )
		{
			AITracker.StartNewMove();
			AITracker.AddMoveReason( ReasonMove_CoverPointStolen );
			LastNodeSearch.MoveReason = ReasonMove_CoverPointStolen;
		}
		DecideDestAnywhere();
	}

	//---------------------------------------------------------
	//	NotifyTakeHit (FiringFromCover)
	//---------------------------------------------------------
	// Experiment: Half of the time, make FFC German pawns switch their cover spot when shot.
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{		
		Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );

		if ( !Level.Game.IsPawnOnSameTeamAsPlayer(WGPawn) && Rand(2) == 0 )
		{
			LogSelective( "NotifyTakeHit: I am a German and I just got shot.  Looking for a more protected spot." );
			LastSwitchedCoverTime = Level.TimeSeconds;				
			if ( bUseAIDebugging && AITracker != None )
			{
				AITracker.StartNewMove();
				AITracker.AddMoveReason( ReasonMove_TakingFire );
				LastNodeSearch.MoveReason = ReasonMove_TakingFire;
			}
			
			//DecideDestElsewhere();
			DecideDestBetterCover( false );
		}
	}

	//---------------------------------------------------------
	//	NotifyTargetOrder (FiringFromCover)
	//---------------------------------------------------------
	function NotifyTargetOrder(Unit targetUnit)
	{
		Global.NotifyTargetOrder( targetUnit );

		// Think now, possibly ahead of schedule.
		Timer();
		FiringController.NotifyTargeting();
	}

	//---------------------------------------------------------
	//	MoveDueToTargetFailure (FiringFromCover)
	//---------------------------------------------------------
	// Substates override this as needed.
	function MoveDueToTargetFailure( ETargetFailure FailCode )
	{
		local ActorLite BetterNavPoint;
		local gbxPawn Teammate;

		if ( bUseScriptedTargets )
			return;

		StartNewMoveAIDebugCam( FailCode );

		if( WGPawn.MyUnit != None &&
			WGPawn.MyUnit.TryToStealTeammatesNavPoint( WGPawn, Teammate, BetterNavPoint ) )
		{
			LogSelective( "MoveDueToTargetFailure: Stole new nav point "$BetterNavPoint$" from teammate "$Teammate.Name );						
			ClaimNavPoint( BetterNavPoint );	// It's already been claimed, so this is just a safeguard.			
			SetFlagTrueTimed( HasExtendedDeadlockProtection, 10.0f );		// Extend deadlock protection for this pawn while he moves.
			LeaveFiringFromCover( 'InCombat', BetterNavPoint );
		}
		else
		{
			if ( !DecideDestBetterVantageWithCover() )
			{
				if ( IsTrue( TargetOrderRulesInEffect ) )
				{
					SetFlagValue( TargetOrderRulesInEffect, false );
					SpeakCantHitAssignedTarget();			
					SetFlagTrueTimed( PawnShoutedCantHitTarget, 10.0f );
				}
			}
		}
	}

	//---------------------------------------------------------
	//	IsPostureSticky (FiringFromCover)
	//---------------------------------------------------------
	function bool IsPostureSticky()
	{
		return false;
	}

	//---------------------------------------------------------
	//	RequestFacingPolicy (FiringFromCover)
	//---------------------------------------------------------
	function bool RequestFacingPolicy( EFacingPolicy policy )
	{
		return global.RequestFacingPolicy( policy );
	}

	//---------------------------------------------------------
	//	SetDesiredDestination (FiringFromCover)
	//---------------------------------------------------------
	// This function overrides the normal behavior of claiming nodes and maneuvering to them.
	// Instead, it claims the nodes but doesn't maneuver; it tells the FiringController to break out of
	// firing-from-cover, which requires time and perhaps special animations.
	// The FiringController will call us back at NotifyFiringFromCoverDone() 
	// or NotifyFCReadyToAssault() when it's ready.
	//	
	function SetDesiredDestination( ActorLite CoverPoint, optional bool bMustLeaveCover )
	{
		if ( CoverPoint == WGPawn.MyClaimedNavPoint )
		{
			if ( bMustLeaveCover )
			{
				LogSelective( "SetDesiredDestination(): Requested CoverPoint is the same as my current claimed navpoint.  Leaving FFC but not moving." );			
				CoverPoint = None;
			}
			else
			{
				LogSelective( "SetDesiredDestination(): Requested CoverPoint is the same as my current claimed navpoint.  Doing nothing." );
				return;
			}						
		}
		else
		{
			ClaimNavPoint( CoverPoint );
		}
		
		if ( bShouldAssault )
		{
			LeaveFiringFromCover( 'Assaulting', CoverPoint );
		}
		else
		{
			LeaveFiringFromCover( 'InCombat', CoverPoint );
		}
	}

	//---------------------------------------------------------
	//	RequestStopFiringFromCover (FiringFromCover)
	//---------------------------------------------------------
	function RequestStopFiringFromCover()
	{
		LogSelective( "RequestStopFiringFromCover()." );
		DecideDestAnywhere( true );
	}

	//---------------------------------------------------------
	//	NotifyFiringFromCoverDone (FiringFromCover)
	//---------------------------------------------------------
	function NotifyFiringFromCoverDone()
	{
		OKToInterruptMe();

		if ( PendingGestureAnim != '' )
		{
			WGPawn.PlayGestureAnim( PendingGestureAnim, true );
			PendingGestureAnim = '';
		}

		if ( PendingDestination != None )
		{
			Super.SetDesiredDestination( PendingDestination );
		}

		PendingDestination = None;
	}

	//---------------------------------------------------------
	//	LeaveFiringFromCover (FiringFromCover)
	//---------------------------------------------------------
	function LeaveFiringFromCover( name newState, optional ActorLite NewDestination )
	{
		DontInterruptMe();	// While waiting for the FiringController to finish leaving FFC, don't execute any dangerous code.

		if( PendingState != '' )
		{
			Log( name $ "<" $ GetStateName() $ ">.LeaveFiringFromCover( " $ newState $ " ): WARNING PendingState previously set to "$PendingState, 'Mind' );
		}

		LogSelective( "LeaveFiringFromCover().  Going to "$newState );
		PendingState = newState;
		PendingDestination = NewDestination;
		FiringController.RequestStopFiringFromCover();
	}

	//---------------------------------------------------------
	//	DecideState (FiringFromCover)
	//---------------------------------------------------------
	function DecideState()
	{
		if( IsStateSticky() )
		{
			return;
		}

		if ( ShouldMelee() )
		{
			LogSelective( "FFC.DecideState(); Should melee." );
			LeaveFiringFromCover( 'Melee' );
		}		
		else if( ShouldFrenzy() )
		{
			LogSelective( "FFC.DecideState(); Should frenzy." );
			LeaveFiringFromCover( 'Frenzied' );
		}
		else if ( CoverNoLongerValid() || FiringController.VantageNoLongerValid() )
		{
			//SetFlagValue( IveBeenFlanked, true );
			SpeakWeveBeenFlanked();
			LogSelective( "DecideState().  Cover or Vantage no longer valid." );
			LeaveFiringFromCover( 'InCombat' );
		}
	}

	function RequestPawnToStand() {}
	function RequestPawnToCrouch() {}

	//---------------------------------------------------------
	//	FleeGrenadeAction (FiringFromCover)
	//---------------------------------------------------------
	function FleeGrenadeAction()
	{
		LogSelective( "FleeGrenadeAction()." );
		LeaveFiringFromCover( 'FleeGrenade' );
	}

	//---------------------------------------------------------
	//	SetEnemy (FiringFromCover)
	//---------------------------------------------------------
	function bool SetEnemy( Pawn newEnemy )
	{
		local bool bChanged;
		bChanged = Super.SetEnemy( newEnemy );

		if ( bChanged )
		{
			if ( bShouldAssault )
			{
				if ( bUseAIDebugging && AITracker != None )
				{
					AITracker.StartNewMove();
					AITracker.AddMoveReason( ReasonMove_Assaulting );
					LastNodeSearch.MoveReason = ReasonMove_Assaulting;
				}				
				DecideDestAnywhereForgetCover( true );
			}
			/*
			else if ( CoverNoLongerValid() || FiringController.VantageNoLongerValid() )
			{
				//SetFlagValue( IveBeenFlanked, true );

				LogSelective( "SetEnemy(); Cover no longer valid." );
				if ( bUseAIDebugging && AITracker != None )
				{
					AITracker.StartNewMove();
					AITracker.AddMoveReason( ReasonMove_Exposed );
					LastNodeSearch.MoveReason = ReasonMove_Exposed;
				}
				DecideDestAnywhere();
			}
			*/
		}
		return bChanged;
	}

	//---------------------------------------------------------
	//	Timer (FiringFromCover)
	//---------------------------------------------------------
	function Timer()
	{
		local ESuppressionLevel supLevel;		

		Global.Timer();		

		// Sanity check.
		if ( WGPawn == None || WGPawn.IsDead() || !bAntsyGermans )
			return;

		// Shout 'Covering fire!'
		if ( HasTargetOrder() && TimeSinceTargetOrderGiven() > 3.0f )
		{
			if ( HasBeenShootingWell() && IsFalse( PawnShoutedCoveringFire ) )
			{
				SpeakCoveringFire();
				SetFlagTrueTimed( PawnShoutedCoveringFire, 3.0f );
			}
			else if ( HasHadVantageProblems() && IsFalse( PawnShoutedCantHitTarget ) )
			{
				SpeakCantHitAssignedTarget();
				SetFlagTrueTimed( PawnShoutedCantHitTarget, 10.0f );
			}
		}

		// BEGIN GERMANS ANTSY-NESS
		//
		// GBX:naj - Germans only: every once in a while, switch your cover spot.
		if( !Level.Game.IsPawnOnSameTeamAsPlayer(WGPawn) && !FiringController.bPermittedToOpBurst )
		{
			supLevel = GetSuppressionLevel();

			if ( supLevel == SL_UNSUPPRESSED && Level.TimeSeconds > LastSwitchedCoverTime + RandRange(ForceSwitchCoverInterval_Low.Min, ForceSwitchCoverInterval_Low.Max ) )
			{
				LogSelective( "Timer: I am a German, and I have been stationary for a while.  Changing position." );
				LastSwitchedCoverTime = Level.TimeSeconds;				
				if ( bUseAIDebugging && AITracker != None )
				{
					AITracker.StartNewMove();
					AITracker.AddMoveReason( ReasonMove_Antsy );
					LastNodeSearch.MoveReason = ReasonMove_Antsy;
				}
				
				// Require perfect cover and vantage from your new nav point if you're going to go to the bother of 
				// moving from your current position.
				DecideDestBetterCover( true );
			}
			else
			if ( supLevel == SL_SUPPRESSED && Level.TimeSeconds > LastSwitchedCoverTime + RandRange(ForceSwitchCoverInterval_High.Min, ForceSwitchCoverInterval_High.Max ) )
			{

				LastSwitchedCoverTime = Level.TimeSeconds;
				
				/* Replace the above line with these if you want antsy-ness to happen when suppressed.
				LogSelective( "Timer: I am a German, and I have been stationary for a while.  Changing position." );
				LastSwitchedCoverTime = Level.TimeSeconds;				
				if ( bUseAIDebugging && AITracker != None )
				{
					AITracker.StartNewMove();
					AITracker.AddMoveReason( ReasonMove_Antsy );
				}				
				DecideDestElsewhere( false );
				*/
			}
		}
		// END GERMANS ANTSY-NESS
	}

	//---------------------------------------------------------
	//	NotifyFormationCenterChange (FiringFromCover)
	//---------------------------------------------------------
	function NotifyFormationCenterChange()
	{
		LogSelective( "NotifyFormationCenterChange()." );

		PrepareForFormationCenterChange();

		if ( bShouldAssault )
		{
			if ( bUseAIDebugging && AITracker != None )
			{
				AITracker.StartNewMove();
				AITracker.AddMoveReason( ReasonMove_Assaulting );
				LastNodeSearch.MoveReason = ReasonMove_Assaulting;
			}				
			DecideDestAnywhereForgetCover( true );
		}
		else
		{
			if ( bUseAIDebugging && AITracker != None )
			{
				AITracker.StartNewMove();
				AITracker.AddMoveReason( ReasonMove_MoveOrder );
				LastNodeSearch.MoveReason = ReasonMove_MoveOrder;
			}				
			DecideDestAnywhere();
		}
	}
	
	//---------------------------------------------------------
	//	NavigationPointStolen (FiringFromCover)
	//---------------------------------------------------------
	event NavigationPointStolen(ActorLite NavPoint)
	{		
		LogSelective( "NavigationPointStolen." );

		if ( WGPawn != None && NavPoint != None )
		{
			if ( bUseAIDebugging && AITracker != None )
			{
				AITracker.StartNewMove();
				AITracker.AddMoveReason( ReasonMove_CoverPointStolen );
				LastNodeSearch.MoveReason = ReasonMove_CoverPointStolen;
			}

			SetFlagTrueTimed( HasExtendedDeadlockProtection, 10.0f );		// Extend deadlock protection for this pawn while he finds a new place to go.
			DecideDestAnywhere();
		}
	}

	//---------------------------------------------------------
	//	RequestPlayGesture (FiringFromCover)
	//---------------------------------------------------------
	function bool RequestPlayGesture( Name GestureAnimName, bool bNoInterrupt )
	{
		LogSelective( "RequestPlayGesture: anim: "$GestureAnimName );
		PendingGestureAnim = GestureAnimName;

		FiringController.RequestPlayGesture( PendingGestureAnim );

		return true;	// We're making a leap of faith here that the gesture anim will always play.
	}

	//---------------------------------------------------------
	//	SetPlayerAddressingMe (FiringFromCover)
	//---------------------------------------------------------
	// Overridden from base logic to prevent changing states.
	function SetPlayerAddressingMe( bool bAddressing )
	{
		if ( WGPawn.m_bStandingBackToWall )
		{
			SetFlagValue( PlayerIsTalkingToMe, bAddressing );
			WGPawn.LookAtPlayerOverShoulder( bAddressing );

			if ( IsTrue( PlayerIsTalkingToMe ) && IsTrue( StoppedAndIdle ) )
			{
				TransitionToRelaxed();
			}
			else
			{
				TransitionToCombatReady();
			}
		}
	}

	// Overridden from base logic to prevent changing states.
	function NotifyRelaxed() {}
	function NotifyCombatReady() {}

	simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }	
}

//=========================================================
//	State FleeGrenade
//=========================================================
// In this state, there's one or more grenades incoming and we need to decide what to do
state FleeGrenade
{
	//---------------------------------------------------------
	//	BeginState (FleeGrenade)
	//---------------------------------------------------------
	function BeginState()
	{
		GrenadeReactionStartTime = Level.TimeSeconds;
		WGPawn.Weapon.DisableReload();  //NAC:While fleeing grenades, never stop to reload the weapon...A full health meter is better than a fully loaded gun at this point!
	}

	//---------------------------------------------------------
	//	EndState (FleeGrenade)
	//---------------------------------------------------------
	function EndState()
	{
		bReturningGrenade = false;
		bFleeingGrenade = false;
		bLastCoverCheckFailed = false;
		bGrenadePanic = false;
		WGPawn.bWantsToCrouch = false;
		WGPawn.SetCowering( false );
		WGPawn.Weapon.EnableReload();  //NAC: Ok, now feel free to reload and pop a cap!
	}

	//---------------------------------------------------------
	//	DecideWeaponAim (FleeGrenade)
	//---------------------------------------------------------
	function DecideWeaponAim()
	{
		// Do nothing in this state.
	}

	//---------------------------------------------------------
	//	DecideMaxSpeed (FleeGrenade)
	//---------------------------------------------------------
	function DecideMaxSpeed()
	{
		// GBX:PAD: Ensure that WGPawn exists since otherwise it dumps a bunch of accessed none messages in the log files.
		if (WGPawn == None)
		{
			return;
		}

		WGPawn.SetMaxAllowedSpeed( SL_Running );
	}

	//---------------------------------------------------------
	//	DecidePosture (FleeGrenade)
	//---------------------------------------------------------
	function DecidePosture()
	{
		//RequestPawnToStand();
	}

	//---------------------------------------------------------
	//	DecideFacingPolicy (FleeGrenade)
	//---------------------------------------------------------
	function DecideFacingPolicy()
	{
		SetFacingPolicy( FACE_Destination );
	}

	//---------------------------------------------------------
	//	RequestFacingPolicy (FleeGrenade)
	//---------------------------------------------------------
	function bool RequestFacingPolicy( EFacingPolicy policy )
	{
		return global.RequestFacingPolicy( policy );
	}

	//---------------------------------------------------------
	//	CanCrewTurret (FleeGrenade)
	//---------------------------------------------------------
	function bool CanCrewTurret( TurretWeapon TheTurret )
	{
		// No time to crew a turret, I've got a grenade to escape from!
		return false;
	}

	//---------------------------------------------------------
	//	Timer (FleeGrenade)
	//---------------------------------------------------------
	function Timer()
	{
		local int i, ndx, ndx2, TargetOfOpIndex;
		local float DistToGrenade, TimeToDetonation, ThrowAwayLobTime;
		local ActorLite CoverPoint;
		local PlayerController PC;
		local array<ActorLite> ExcludeList;
		local array<Vector> MyLocationArray;
		local vector ThrowAwayLobVector, CoverPointLocation;
		local byte bPerfectCover, bPartialCover;
		local bool bGermanThrowback;

		Global.Timer();

		if (WGPawn.m_bIsCowering)
		{
			if (WGPawn.bWantsToCrouch && (GrenadeCowerStopTime < Level.TimeSeconds))
			{
				WGPawn.bWantsToCrouch = false;
				WGPawn.SetCowering( false );
			}
			
			log( "*****SJP: "$Pawn$" is cowering; exiting FleeGrenade tick", 'SJP' );
			return;
		}

		// Clean up the grenade list
		CleanGrenadeList();

		// If there are no more grenades in the list, go to InCombat
		if( PerceivedGrenades.Length == 0 )
		{
			GotoState( 'InCombat' );
			return;
		}

		i = MostDangerousGrenadeIndex();

		if( i >= 0 && !bReturningGrenade )
		{
			DistToGrenade = VSize(PerceivedGrenades[i].Location - Pawn.Location);
			TimeToDetonation = PerceivedGrenades[i].RealFuseTime - PerceivedGrenades[i].ElapsedFuseTime;

			//NAC: dampening down the frequency at which enemies throw back grenades in SP & SKR 
			bGermanThrowback = true;
			PC = Level.GetLocalPlayerController();
			if (Level.Game.GameReplicationInfo.GameType != GT_MULTIPLAYER && !WGPawn.SameTeamAs(PC.Pawn))
			{
				TargetOfOpIndex = int(RandRange(0,5));  //Hijack this variable
				if (TargetOfOpIndex < 4)
				{
					bGermanThrowback = false;
				}
			}

			if(	TimeToDetonation > GrenadeFusePanicTime && 
				!bFleeingGrenade && !bGrenadePanic && !gbxGrenade( PerceivedGrenades[i] ).IsClaimed() && 
				gbxGrenade( PerceivedGrenades[i] ).bHitGround && 
				DistToGrenade < GrenadeTossBackMaxDist && bGermanThrowback)
			{
				// Find a target of opportunity for this rogue grenade.  We'll query our GrenadeFiringController to see if there is an acceptable target.
				// Sending falst to GetBestTargetIndex tells it to use lax rules about what a good target is; the restrictions placed on grenade targeting
				// by the unit (such as how often the location has been grenaded) are ignored.
				TargetOfOpIndex = FiringController.GrenadeFireCtrl.GetBestTargetIndex( false );

				//log( "*****SJP: "$Pawn$" Searched for TargetofOp; found index "$TargetOfOpIndex, 'NAC' );

				// If we found one, calculate the lobvector to the target
				if(	TargetOfOpIndex >= 0 &&	FiringController.GrenadeFireCtrl.CalculateTarget(TargetOfOpIndex) )
				{
					//log( "*****SJP: "$Pawn$" TargetOfOp lob calculation was successful! Throwing to my enemy.", 'NAC' );
					// If the calculation was successful, throw the grenade
					TossBackGrenade( i, FiringController.GrenadeFireCtrl.TargetLobInfos[TargetOfOpIndex].LobVector );	// Throw back grenade if I first see it on the ground near me
				}
				else
				{
					// No target of oppurtunity exists, so we'll use the navigation code to find cover from the grenade.  Instead of navigating to cover,
					// however, we'll try to throw grenade there.  Therefore, we'll consider all of our unit members as 'threats' so that
					// the grenade will not damage them when it explodes at the returned location.

					ndx2 = 0;

					for( ndx = 0; ndx < WGPawn.MyUnit.MAX_MEMBERS; ++ndx )
					{
						if( WGPawn.MyUnit.Members[ndx] != None )
						{
							MyLocationArray.Length = MyLocationArray.Length + 1;
							MyLocationArray[ndx2] = WGPawn.MyUnit.Members[ndx].Location;
							ndx2++;
						}
					}

					// If no target was found or the vector calculation failed, we'll find a cover point and try to lob the grenade to it
					//log( "*****SJP: "$Pawn$" No TargetOfOp! Looking for a coverpoint to throw the grenade to, away from "$MyLocationArray[0], 'NAC' );
											
					FindBestDestination( CoverPoint, false, false, false, MyLocationArray, false, Enemy, false, Pawn.Location, PerceivedGrenades[i].DamageRadius * 4, ExcludeList, bPerfectCover, bPartialCover );

					if( CoverPoint != None )
					{
						CoverPointLocation = GetLocation(CoverPoint);
					//	Log( "*****SJP: "$Pawn$" FBD returned CoverPt="$CoverPoint$", Location="$CoverPointLocation, 'NAC' );
					}

					if( CoverPoint != None && // Did we find a cover point?
						FiringController.GrenadeFireCtrl.CalculateEffect( CoverPointLocation, PerceivedGrenades[i].DamageRadius ) >= 0.0 && // Is this a safe place to throw the grenade? 
						FiringController.GrenadeFireCtrl.CalculateLobVector( CoverPointLocation, ThrowAwayLobVector, ThrowAwayLobTime ) // Can a lob vector be calculated?
						)
					{
					//	Log( "*****SJP: "$Pawn$" Throwing away grenade to cover node.", 'NAC' );
						TossBackGrenade( i, ThrowAwayLobVector, CoverPointLocation );
					}
					else
					{
					
					//	Log( "*****SJP: "$Pawn$" Running away from grenade; could not find anywhere to throw it!", 'NAC' );
						// Fuggedaboudit, run away
						RequestPawnToStand();
						FindCoverFromGrenade( i, true );
					}
				}
			}
			else if( !bFleeingGrenade )
			{
				RequestPawnToStand();
				// Delay a bit before running away
				if( Level.TimeSeconds - GrenadeReactionStartTime < GrenadeReactionDelay )
					return;

				//log( "*****SJP: "$Pawn$" Starting destination search. bGrenadePanic = "$bGrenadePanic, 'NAC' );
				
				if( bGrenadePanic )
				{
					FindCoverFromGrenade( i, true );	// Find any destination away from the grenade if finding cover is taking too long
				}
				else
				{
					FindCoverFromGrenade( i );	// Try to find cover first
				}
			}
		}
		else
		{
			bFleeingGrenade = false;
		}
		
		if( (bGrenadePanic || i < 0) && !bFleeingGrenade && !bReturningGrenade && !WGPawn.m_bIsCowering )
		{
			NavigationController.StopManeuvering();
			WGPawn.SetCowering( true );
			GrenadeCowerStopTime = Level.TimeSeconds + GRENADE_COWER_TIME;
		}
	}

	//---------------------------------------------------------
	//	CoverPointStolen (FleeGrenade)
	//---------------------------------------------------------
	event CoverPointStolen(ActorLite NavPoint)
	{
		// Do nothing in this state.
	}

	//---------------------------------------------------------
	//	SetDesiredDestination (FleeGrenade)
	//---------------------------------------------------------
	function SetDesiredDestination( ActorLite CoverPoint, bool bMustLeaveCover ) // FleeGrenade
	{
		// Nothing
	}

	//---------------------------------------------------------
	//	IsStateSticky (FleeGrenade)
	//---------------------------------------------------------
	function bool IsStateSticky()
	{
		return true;
	}

	simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }
}

//=========================================================
//	State FleeTNT
//=========================================================
state FleeTNT extends FleeGrenade
{



	//---------------------------------------------------------
	//	DecidePosture (FleeTNT)
	//---------------------------------------------------------
	function DecidePosture()
	{
		//RequestPawnToStand();
	}

	//---------------------------------------------------------
	//	BeginState (FleeTNT)
	//---------------------------------------------------------
	function BeginState()
	{
		GrenadeReactionStartTime = Level.TimeSeconds;
	}

	//---------------------------------------------------------
	//	Timer (FleeTNT)
	//---------------------------------------------------------
	function Timer()
	{
		local Vector MeToTNT;

		Global.Timer();

		if (WGPawn.m_bIsCowering)
		{
			if (WGPawn.bWantsToCrouch && (GrenadeCowerStopTime < Level.TimeSeconds))
			{
				WGPawn.bWantsToCrouch = false;
				WGPawn.SetCowering( false );
			}
			
			log( "*****SJP: "$Pawn$" is cowering; exiting FleeGrenade tick", 'SJP' );
			return;
		}



		// If there are no more grenades in the list, go to InCombat
		if( PerceivedGrenades.Length == 0 )
		{
			GotoState( 'InCombat' );
			return;
		}
	
	
		RequestPawnToStand();
		if( !bFleeingGrenade )
			{
		// Delay a bit before running away
			if( Level.TimeSeconds - GrenadeReactionStartTime < GrenadeReactionDelay )
				return;
			log( "*****SJP: "$Pawn$" Starting destination search. bGrenadePanic = "$bGrenadePanic, 'SJP' );
		
			if( bGrenadePanic )
			{
				FindCoverFromTNT( iTNTIndex, true );	// Find any destination away from the grenade if finding cover is taking too long
			}
			else
			{
				FindCoverFromTNT( iTNTIndex );	// Try to find cover first
			}
		}
	
		else
		{
			bFleeingGrenade = false;
		}
		
		
		MeToTNT = (PerceivedGrenades[iTNTIndex].Location - WGPawn.Location);
		//// If we are far enough away from the TNT, cower down
		if(( VSize(MeToTNT) > PerceivedGrenades[iTNTIndex].DamageRadius*4) && ( VSize(MeToTNT) < PerceivedGrenades[iTNTIndex].DamageRadius*5) && !WGPawn.m_bIsCowering)
		{
			NavigationController.StopManeuvering();
			WGPawn.SetCowering( true );
			GrenadeCowerStopTime = Level.TimeSeconds + GRENADE_COWER_TIME;
		}
	}





}



//=========================================================
//	State Frenzied
//=========================================================
state Frenzied extends InCombat
{
	//---------------------------------------------------------
	//	BeginState (Frenzied)
	//---------------------------------------------------------
	function BeginState()
	{
		Super.BeginState();

		ClearRelegations();

		SetFlagValue( HasExtendedDeadlockProtection, false );
		FiringController.SetFrenzied( true );

		SetFacingPolicy( FACE_Enemy );

		DecideState();

		TimerInterval = 0.2;
		SetTimer( TimerInterval, true );
	}

	//---------------------------------------------------------
	//	EndState (Frenzied)
	//---------------------------------------------------------
	function EndState()
	{
		Super.EndState();

		FiringController.SetFrenzied( false );

		TimerInterval = 0.5;
		SetTimer( TimerInterval, true );
	}

	//---------------------------------------------------------
	//	SetEnemy (Frenzied)
	//---------------------------------------------------------
	function bool SetEnemy( Pawn newEnemy )
	{
		// GBX:naj - WARNING! This function is a ticking time bomb.  It returns a bool but contains a GotoState().
		local bool bChanged, bStayInFrenzied;
		bChanged = Global.SetEnemy( newEnemy );

		bStayInFrenzied = ShouldFrenzy();

		// Bail out of this state if enemy changes.
		if( bChanged && !bStayInFrenzied )
		{
			GotoState( 'InCombat' );
		}

		return bChanged;
	}

	//---------------------------------------------------------
	//	DecideState (Frenzied)
	//---------------------------------------------------------
	function DecideState()
	{
		if( IsStateSticky() )
			return;

		if ( ShouldMelee() )
		{
			GotoState( 'Melee' );
		}		
		else if ( ShouldAssault() )
		{			
			GotoState( 'Assaulting' );
		}
		else if ( !ShouldFrenzy() )
		{
			GotoState( 'InCombat' );
		}
	}

	//---------------------------------------------------------
	//	ManeuverComplete (Frenzied)
	//---------------------------------------------------------
	function ManeuverComplete()
	{
		// Overridden to prevent going into FFC from the Frenzied state.
		LogSelective( "ManeuverComplete().  Doing nothing." );
	}

	//---------------------------------------------------------
	//	DecidePosture (InCombat)
	//---------------------------------------------------------
	function DecidePosture()
	{
		RequestPawnToStand();
	}

	//---------------------------------------------------------
	//	DecideFacingPolicy (Frenzied)
	//---------------------------------------------------------
	// This function was once in Melee, but I decided it needed to be available for all of the Frenzied states.
	function DecideFacingPolicy()
	{
		RequestFacingPolicy( FACE_Enemy );
	}

	//---------------------------------------------------------
	//	RequestPawnToCrouch (Frenzied)
	//---------------------------------------------------------
	function RequestPawnToCrouch() {}

	//---------------------------------------------------------
	//	GrenadesOKAtThisRange (Frenzied)
	//---------------------------------------------------------
	function bool GrenadesOKAtThisRange( float Dist )
	{
		return false;	// Don't throw grenades when frenzied.
	}

	//---------------------------------------------------------
	//	FleeGrenadeAction (Frenzied)
	//---------------------------------------------------------
	// Don't flee grenades when frenzied/assaulting/meleeing.
	function FleeGrenadeAction() {
        }

	//---------------------------------------------------------
	//	DecideMaxSpeed (Frenzied)
	//---------------------------------------------------------
	function DecideMaxSpeed()
	{
		// GBX:PAD: Ensure that WGPawn exists since otherwise it dumps a bunch of accessed none messages in the log files.
		if (WGPawn == None)
		{
			return;
		}		

		WGPawn.SetMaxAllowedSpeed( SL_Running );
	}	

	//---------------------------------------------------------
	//	NotifyTakeHit (Frenzied)
	//---------------------------------------------------------
	// When shot and not currently moving to a destination, by god, get a new destination.
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{
		Global.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );
		if ( !NavigationController.bIsNavigating && !IsFrenzied() )
		{
			LogSelective( "NotifyTakeHit: Looking for a more protected spot." );
			if ( bUseAIDebugging && AITracker != None )
			{
				AITracker.StartNewMove();
				AITracker.AddMoveReason( ReasonMove_TakingFire );
				LastNodeSearch.MoveReason = ReasonMove_TakingFire;
			}							
			DecideDestElsewhere();
		}
	}

	//---------------------------------------------------------
	//	ShouldMoveDueToTargetFailure (Frenzied)
	//---------------------------------------------------------
	function bool ShouldMoveDueToTargetFailure()
	{
		return true;
	}

	//---------------------------------------------------------
	//	MoveDueToTargetFailure (Frenzied)
	//---------------------------------------------------------
	function MoveDueToTargetFailure( ETargetFailure FailCode )
	{
		if ( !bUseScriptedTargets )
		{
			StartNewMoveAIDebugCam( FailCode );
			//DecideDestElsewhereNew( true, true );

			//////////// TEST: Make frenzied pawns more likely to give up on cover.
			DecideDestAnywhereForgetCover( true );
		}
	}	

	//---------------------------------------------------------
	//	ApproveFlinchRequest (Frenzied)
	//---------------------------------------------------------
	function bool ApproveFlinchRequest()
	{
		return false;
	}

	function MaybePlayReactToBulletsAnim( float MissDistanceRelative ) {}	
	simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }
}

//---------------------------------------------------------
//	SendNotifyOfAssault
//---------------------------------------------------------
function SendNotifyOfAssault()
{
	UnitControllerAI( WGPawn.MyUnit.MyUnitController ).OrderAssault( gbxPawn( Enemy ).MyUnit );
}

//=========================================================
//	State Assaulting
//=========================================================
state Assaulting extends Frenzied
{
	//---------------------------------------------------------
	//	BeginState (Assaulting)
	//---------------------------------------------------------
	function BeginState()
	{
		Super.BeginState();

		ExclusionTracker.ClearList();

		if ( WGPawn.Weapon != None )
		{
			WGPawn.Weapon.StopBerserk();
		}
	}

	//---------------------------------------------------------
	//	EndState (Assaulting)
	//---------------------------------------------------------
	function EndState()
	{
		//log("NAJ**** "$Self.Name$" Assaulting.EndState() called.", 'naj');
		Super.EndState();

		StopAssault();


		// TODO speech
	}

	//---------------------------------------------------------
	//	MoveDueToTargetFailure (Assaulting)
	//---------------------------------------------------------
	function MoveDueToTargetFailure( ETargetFailure FailCode )
	{
		if ( !bUseScriptedTargets )
		{
			StartNewMoveAIDebugCam( FailCode );
			DecideDestElsewhereForgetCover( true );
		}
	}

	//---------------------------------------------------------
	//	SetDesiredDestination (Assaulting)
	//---------------------------------------------------------
	function SetDesiredDestination( ActorLite CoverPoint, optional bool bMustLeaveCover )
	{
		if( CoverPoint != None )
		{
			ClaimNavPoint( CoverPoint );  // claim the destination point

			LogSelective( "SetDesiredDestination(): Maneuvering to actor "$CoverPoint.Name$" without cover." );
			NavigationController.ManeuverToActor( CoverPoint, true );
		}
	}

	//---------------------------------------------------------
	//	ManeuverComplete (Assaulting)
	//---------------------------------------------------------
	function ManeuverComplete()	// Overridden to prevent going into cover.
	{
		Global.ManeuverComplete();		
		LogSelective( "ManeuverComplete().  Doing nothing." );
	}

	//---------------------------------------------------------
	//	ManeuverFailed (Assaulting)
	//---------------------------------------------------------
	function ManeuverFailed()
	{		
		if ( WGPawn.MyUnit.Leader == WGPawn )
			WGPawn.MyUnit.SetFormationCenterNearCurrentCentroid( true );

		LogSelective( "ManeuverFailed().  Going to frenzied." );
		GotoState( 'Frenzied' );
	}

	//---------------------------------------------------------
	//	SetEnemy (Assaulting)
	//---------------------------------------------------------
	function bool SetEnemy( Pawn newEnemy )
	{
		local bool bChanged;
		bChanged = Global.SetEnemy( newEnemy );

		// TBD: Do something with bChanged?

		return bChanged;
	}

	//---------------------------------------------------------
	//	TestShouldKeepAssaulting (Assaulting)
	//---------------------------------------------------------
	function TestShouldKeepAssaulting()
	{
		if ( bShouldAssault && WGPawn.MyUnit != None )
		{
			if ( WGPawn.MyUnit.AssignedTargetUnit == None )
			{
				StopAssault();
			}
			else if ( WGPawn.MyUnit.AssignedTargetUnit.GetNumLivingMembers() == 0 )
			{
				StopAssault();
			}
		}
	}
	
	//---------------------------------------------------------
	//	DecideState (Assaulting)
	//---------------------------------------------------------
	function DecideState()
	{
		if( IsStateSticky() )
			return;

		TestShouldKeepAssaulting();

		if ( ShouldMelee() )
		{
			GotoState( 'Melee' );
		}		
		else if( !bShouldAssault )
		{
			GotoState( 'InCombat' );
		}
	}

	//---------------------------------------------------------
	//	DecideMaxSpeed (Assaulting)
	//---------------------------------------------------------
	function DecideMaxSpeed()
	{
		// Sanity checks.
		if ( WGPawn == None || Enemy == None || !Enemy.IsA( 'gbxPawn' ) || gbxPawn( Enemy ).MyUnit == None )
		{
			return;
		}

		// No sprinting if within assault range of our enemy.
		/*
		if ( FacingPolicy == FACE_Destination && VSize( gbxPawn( Enemy ).WGPawn.MyUnit.UnitCentroid - WGPawn.Location ) > CombatRadius_Deadlock )
		{
			WGPawn.SetMaxAllowedSpeed( SL_Sprinting );
		}
		else
		{
		*/
		WGPawn.SetMaxAllowedSpeed( SL_Running );
		//}
	}

	function Timer()
	{
		Global.Timer();
	}

	simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }
}

//=========================================================
//	State Melee
//=========================================================
state Melee extends Frenzied
{
	//---------------------------------------------------------
	//	BeginState (Melee)
	//---------------------------------------------------------
	function BeginState()
	{
		WGPawn.bDoTorsoTwist = false;
		Pawn.Weapon.DisableReload();
		SetFacingPolicy( FACE_Enemy );
		WGPawn.SetLookingAtTarget( Enemy );
		FiringController.StartMelee();
		
		TimerInterval = 0.2;
		SetTimer( TimerInterval, true );
		SetInitialFlagValue( MeleeAttemptFailed, false );
	}

	//---------------------------------------------------------
	//	EndState (Melee)
	//---------------------------------------------------------
	function EndState()
	{
		if ( WGPawn != None )
		{
			if ( WGPawn.Weapon != None )
				WGPawn.Weapon.EnableReload();
			
			FiringController.StopMelee();			
			WGPawn.ResetLookAt( true, true, true );
		}

		SetDesiredDestination( WGPawn.MyClaimedNavPoint );

		TimerInterval = 0.5;
		SetTimer( TimerInterval, true );
	}

	//---------------------------------------------------------
	//	ShouldMelee (Melee)
	//---------------------------------------------------------
	function bool ShouldMelee()
	{
		local Vector FORMC;

		// Sanity check.
		if ( WGPawn.MyUnit == None || WGPawn.MyUnit.FormationCenter == None || WGPawn == None )
		{
			return false;
		}

		// Pawn may not actually have a unit.
		if ( WGPawn.MyUnit == None || WGPawn.MyUnit.FormationCenter == None )
		{
			return Global.ShouldMelee();
		}
		else
		{
			if ( WGPawn.MyUnit.FormationCenter.bIsNavigationPoint )
				FORMC = NavigationPoint( WGPawn.MyUnit.FormationCenter ).Location;
			else if ( WGPawn.MyUnit.FormationCenter.bIsNavigationPointLite )
				FORMC = NavigationPointLite( WGPawn.MyUnit.FormationCenter ).Location;

			//if ( VSize( WGPawn.Location - FORMC ) > CombatRadius_MaxMeleePursuit )
			if ( VSize( Enemy.Location - FORMC ) > CombatRadius_MaxMeleePursuit )
			{
				LogSelective( "ShouldMelee: too far away from FORMC." );
				return false;
			}
			else
			{
				return
					Enemy != None &&
					//EnemyCanSeeMe() &&
					CanSeeEnemy() &&
					!EnemyIsOnADifferentLevel();
			}
		}
	}

	//---------------------------------------------------------
	//	DoMeleeLunge (Melee)
	//---------------------------------------------------------
	function DoMeleeLunge() 
	{
		if ( FiringController != None )
			FiringController.DoMeleeLunge();
	}

	//---------------------------------------------------------
	//	RepeatLastNodeSearch (Melee)
	//---------------------------------------------------------
	function RepeatLastNodeSearch() {}

	//---------------------------------------------------------
	//	NotifyTargetFailure (Melee)
	//---------------------------------------------------------
	function NotifyTargetFailure( Pawn Target, optional ETargetFailure FailCode, optional gbxPawn TheBlocker )
	{
		if ( RejectNTFCall() )
			return;

		// The FiringController couldn't melee attack for some reason.  Go back to being frenzied instead.
		SetFlagValue( MeleeAttemptFailed, true );

		// If someone else is meleeing my target, look for someone else to kill.
		if ( FailCode == FAIL_CantClaimMelee )
		{
			RelegateEnemy();
		}

		GotoState( 'Frenzied' );
	}

	//---------------------------------------------------------
	//	MoveDueToTargetFailure (Melee)
	//---------------------------------------------------------
	function MoveDueToTargetFailure( ETargetFailure FailCode )
	{
		if ( bUseScriptedTargets )
			return;

		LogSelective( "MoveDueToTargetFailure." );

		StartNewMoveAIDebugCam( FailCode );		
		if ( DecideDestElsewhereNew( true ) )
			return;

		// OK, that didn't work...
		NavigationController.StopManeuvering();

		if ( ShouldFrenzy() )
		{			
			GotoState( 'Frenzied' );
		}
		else if ( ShouldAssault() )
		{			
			GotoState( 'Assaulting' );
		}
		else
		{
			GotoState( 'InCombat' );
		}
	}

	//---------------------------------------------------------
	//	NotifyMeleeAnimFinished (Melee)
	//---------------------------------------------------------
	function NotifyMeleeAnimFinished()
	{
		FiringController.NotifyMeleeAnimFinished();
	}

	//---------------------------------------------------------
	//	DecideState (Melee)
	//---------------------------------------------------------
	function DecideState()
	{
		if( IsStateSticky() )
		{
			return;
		}

		if ( ShouldMelee() )
		{
			// Do nothing?
		}
		else if ( ShouldFrenzy() )
		{			
			GotoState( 'Frenzied' );
		}
		else if ( ShouldAssault() )
		{			
			GotoState( 'Assaulting' );
		}
		else
		{
			GotoState( 'InCombat' );
		}
	}

	//---------------------------------------------------------
	//	DecideWeaponAim (Melee)
	//---------------------------------------------------------
	function DecideWeaponAim()
	{
		WGPawn.SetWeaponAimedState( WAS_Sighted );
	}

	//---------------------------------------------------------
	//	DecidePosture (Melee)
	//---------------------------------------------------------
	function DecidePosture()
	{
		RequestPawnToStand();
	}

	//---------------------------------------------------------
	//	GrenadesOKAtThisRange (Melee)
	//---------------------------------------------------------
	function bool GrenadesOKAtThisRange( float Dist )
	{
		return false;
	}

	//---------------------------------------------------------
	//	DecideMaxSpeed (Melee)
	//---------------------------------------------------------
	function DecideMaxSpeed()
	{
		RequestPawnToStand();
		WGPawn.SetMaxAllowedSpeed( SL_Running );
	}

	simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }
}

/// FIRING RELATED //////////////////////////////////////////////////////

//---------------------------------------------------------
//	IsTargetDead
//---------------------------------------------------------
function bool IsTargetDead()
{
	return Enemy == None || Enemy.IsDead();
}

//---------------------------------------------------------
//	IsTargetNoTarget
//---------------------------------------------------------
function bool IsTargetNoTarget()
{
	local gbxPlayerController gbxPC;

	if ( Enemy == None || !Enemy.IsHumanControlled() )
		return false;

	gbxPC = gbxPlayerController( Enemy.Controller );
	
	return ( gbxPC != None && gbxPC.bNeverEnemy );
}

//---------------------------------------------------------
//	ApproveShot
//---------------------------------------------------------
function bool ApproveShot( Rotator AimRotator )
{
	return FiringController.ApproveShot( AimRotator );
}

/// MANEUVER RELATED ///////////////////////////////////////////////////

//---------------------------------------------------------
//	IsAtDesiredDestination
//---------------------------------------------------------
/*
function bool IsAtDesiredDestination()
{
	if( WGPawn.MyClaimedNavPoint == None )
	{
		// We have no destination, so we're done.
		return true;
	}

	if (WGPawn.MyClaimedNavPoint.bIsNavigationPoint)
	{
		if ( VSize( NavigationPoint(WGPawn.MyClaimedNavPoint).Location - Pawn.Location ) <= DestinationRadius )
			return true;
	}
	else if (WGPawn.MyClaimedNavPoint.bIsNavigationPointLite)
	{
		if ( VSize( NavigationPointLite(WGPawn.MyClaimedNavPoint).Location - Pawn.Location ) <= DestinationRadius )
			return true;
	}

	return false;
}
*/

//---------------------------------------------------------
//	ShouldGoIntoFFC
//---------------------------------------------------------
function bool ShouldGoIntoFFC()
{
	local vector ClaimedNavPointLoc;
	
	if ( WGPawn == None || WGPawn.MyClaimedNavPoint == None )
		return false;

	// Don't go into FFC until the pawn has stopped navigating.
	if ( IsNavigating() )
		return false;

	ClaimedNavPointLoc = GetLocation( WGPawn.MyClaimedNavPoint );

	if ( !IsInCombat() )
	{
		if ( VSizeSquared( ClaimedNavPointLoc - WGPawn.Location ) > DestinationRadius * DestinationRadius )
			return false;
		else
		{
			// OK, we're close enough to the point, but does it actually have any cover bits?
			if ( HasAnyStandingCover( WGPawn.MyClaimedNavPoint ) || HasAnyCrouchedCover( WGPawn.MyClaimedNavPoint ) )
				return true;
			else
				return false;
		}
	}

	if ( Enemy == None )
	{
		LogSelective( "ShouldGoIntoFFC(): false; no enemy." );
		return false;
	}

	// Test 1: Don't do it if enemies are too close to me.
	if ( bEnemiesTooCloseForFFC )
	{
		LogSelective( "ShouldGoIntoFFC(): false; enemies are too close for FFC." );
		return false;
	}

	// Test 3: Don't do it if your chosen enemy is behind your chosen node.	
	if ( Enemy != None && WGPawn.MyClaimedNavPoint.bIsNavigationPoint )
	{
		if ( NavigationPoint( WGPawn.MyClaimedNavPoint ).bDirectional && 
			( Vector( GetRotation( WGPawn.MyClaimedNavPoint ) ) dot Normal( Enemy.Location - WGPawn.Location ) ) >= 0 )
		{
			LogSelective( "ShouldGoIntoFFC(): false; chosen enemy is behind me." );
			return false;
		}
	}

	// Test 4: Does the point provide low or crouched cover?
	if ( !ProvidesLowCoverFrom( Enemy.Location, WGPawn.MyClaimedNavPoint ) && 
		 !ProvidesCrouchedCoverFrom( Enemy.Location, WGPawn.MyClaimedNavPoint ) )
	{
		// No, it doesn't.
		LogSelective( "ShouldGoIntoFFC(): false; Claimed nav point "$WGPawn.MyClaimedNavPoint$" doesn't provide either low or crouched cover." );
		return false;
	}	

	// Test 5: Is the pawn close enough to the point to be considered "on" it?
	if ( VSizeSquared( ClaimedNavPointLoc - WGPawn.Location ) > DestinationRadius * DestinationRadius )
	{
		// Nope.
		LogSelective( "ShouldGoIntoFFC(): false; Pawn is too far away from nav point loc." );
		return false;
	}
	
	// Test 6: Is the cover still valid?
	if ( CoverNoLongerValid() )
	{
		LogSelective( "ShouldGoIntoFFC(): false; Cover is no longer valid." );
		return false;
	}

	LogSelective( "ShouldGoIntoFFC(): true." );
	return true;
}

//---------------------------------------------------------
//	ManeuverComplete
//---------------------------------------------------------
function ManeuverComplete()
{
	//local Pawn PlayerPawn;

	LogSelective( "ManeuverComplete() [global].  Doing nothing." );

	//PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
	//Level.TheAISpeechManager.PlaySpeech(
	//	WGPawn,
	//	PlayerPawn,
	//	'MoveComplete',
	//	,
	//	,
	//	0.0,
	//	WGPawn.MyUnit,
	//	8.0,
	//	5.0
	//);
}

//---------------------------------------------------------
//	ManeuverFailed
//---------------------------------------------------------
function ManeuverFailed()
{
	local Pawn PlayerPawn;

	LogSelective( "ManeuverFailed() [global]." );

	PlayerPawn = WGPawn.MyUnit.GetControllingPlayerController().Pawn;
	Level.TheAISpeechManager.PlaySpeech(
		WGPawn,
		PlayerPawn,
		'CantReachPosition',
		,
		,
		0.0,
		Self,
		1.0,
		2.0
	);
}

/// COVER RELATED ///////////////////////////////////////////////////////

function CoverFound(ECoverType CoverTypeFound, ActorLite NavPoint, int NumThreatsCovered) {/*GBX:naj - deprecated.*/}
function NoCoverFound() {/*GBX:naj - deprecated.*/}
event CoverPointStolen(ActorLite NavPoint) {}

//---------------------------------------------------------
//	VantagePointStolen
//---------------------------------------------------------
event VantagePointStolen(ActorLite NavPoint)
{
	FiringController.VantagePointStolen(NavPoint);
}


/// POSTURE RELATED /////////////////////////////////////////////////////

//---------------------------------------------------------
//	IsPostureSticky
//---------------------------------------------------------
function bool IsPostureSticky()
{
	return Level.TimeSeconds - PostureStartTime < PostureStickTime;
}

//---------------------------------------------------------
//	RequestPawnToStand
//---------------------------------------------------------
function RequestPawnToStand()
{
	if( IsPostureSticky() )
	{
		return;
	}

	// stand up (unless there's a reason not to)...
	if (WGPawn != None)
		WGPawn.StartGoingToStand();

	PostureStartTime = Level.TimeSeconds;
}

//---------------------------------------------------------
//	RequestPawnToCrouch
//---------------------------------------------------------
function RequestPawnToCrouch()
{
	if( IsPostureSticky() || !(WGPawn.bCanCrouch))
	{
		return;
	}

	// change to crouching (unless there's a reason not to)...
	WGPawn.StartGoingToCrouch();

	PostureStartTime = Level.TimeSeconds;
}

//---------------------------------------------------------
//	RequestPawnToGoProne
//---------------------------------------------------------
function RequestPawnToGoProne()
{
	// Removed.
}

/// GRENADE RELATED /////////////////////////////////////////////////////

//---------------------------------------------------------
//	CleanGrenadeList
//---------------------------------------------------------
function CleanGrenadeList()
{
	local bool bRemove;
	local int i;

	do
	{
		bRemove = false;

		for( i = 0; i < PerceivedGrenades.Length; i++ )
		{
			if( PerceivedGrenades[i] != None )
			{
				// Why on earth do gbxGrenades use their own fuse timer system when gbxExplosion already has one???
				if( PerceivedGrenades[i].IsA( 'gbxGrenade' ) )
				{
					if ( PerceivedGrenades[i].ElapsedFuseTime >= PerceivedGrenades[i].RealFuseTime )
						bRemove = true;
				}
				else if ( PerceivedGrenades[i].flFuseTime <= 0 )
				{
					bRemove = true;
				}
			}
			else
			{
				bRemove = true;
			}

			if ( bRemove )
			{
				PerceivedGrenades.Remove( i, 1 );
			}
		}
	} until (!bRemove)
}

//---------------------------------------------------------
//	CleanTNT
//---------------------------------------------------------
function CleanTNT()  //NAC added function to clean out TNT explosives from perceivedgrenades list
{

	if (iTNTIndex >=0)
	{
		PerceivedGrenades.Remove( iTNTIndex, 1 );
		iTNTIndex = -1;
	}
	
}

//---------------------------------------------------------
//	FindCoverFromGrenade
//---------------------------------------------------------
function FindCoverFromGrenade( int iGrenade, optional bool bForcePanic )
{
	local ActorLite CoverPoint;
	local array<ActorLite> ExcludeList;
	local ActorLite EscapePoint;
	local float cosFrustrum;
	local vector DummyThreatLoc;
	local int i;
	local byte bPerfectCover, bPartialCover;

	LogSelective( "FindCoverFromGrenade()." );

	if( PerceivedGrenades[iGrenade] != None )
	{
		//RequestPawnToStand();

		if( !bForcePanic )
		{
			log("****SJP: "$Pawn$" FINDING COVER FROM GRENADE(S)!!", 'SJP');

			bLastCoverCheckFailed = false;

			// 1. Exclude nodes within the damage radius of all grenades
			// 2. Use FindBestDestination as normal, passing my enemies as threat locations
			for( i = 0; i < PerceivedGrenades.Length; i++ )
			{
				BuildGrenadeExcludeList(ExcludeList, PerceivedGrenades[i].Location, PerceivedGrenades[i].DamageRadius);
			}

			if ( bUseAIDebugging && AITracker != None )
			{
				AITracker.StartNewMove();
				AITracker.AddMoveReason( ReasonMove_FleeGrenade );					
			}
			
			FindBestDestination( CoverPoint, false, false, false, ThreatLocations, false, Enemy, true, vect(0,0,0), 0.0, ExcludeList, bPerfectCover, bPartialCover, DummyThreatLoc );

			Log( "*****SJP: "$Pawn$" FindCoverFromGrenade():  FBD returned CoverPt="$CoverPoint, 'SJP' );

			// Handle the results of the cover search.
			if ( CoverPoint != None )
			{
				bLastCoverCheckFailed = false;

				if ( ClaimNavPoint( CoverPoint ) )
				{
					LogSelective( "FindCoverFromGrenade(): Maneuvering to actor without cover." );
					if( NavigationController.ManeuverToActor( CoverPoint, false ) )
					{
						bFleeingGrenade = true;
					}
				}
			}
			else
			{
				bLastCoverCheckFailed = true;
			}
		}

		if( bLastCoverCheckFailed || bForcePanic )
		{
			// If we're not that far away from the grenade, just run as far as possible.  Otherwise, run AWAY from the grenade
			if( VSize( Pawn.Location - PerceivedGrenades[iGrenade].Location ) < 128.0 )
				cosFrustrum = 0.0;
			else
				cosFrustrum = 0.45;

			// Find a nav point away from the grenade.  TODO: factor in all of the grenades
			EscapePoint = FindFarthestDestinationFromVector( PerceivedGrenades[iGrenade].Location,
															 PerceivedGrenades[iGrenade].DamageRadius * 1.50,
															 true,
															 cosFrustrum );

			if( EscapePoint != None )
			{
				log("****SJP: "$Pawn$" No cover found from grenade, moving to "$EscapePoint, 'SJP');
				if ( ClaimNavPoint( EscapePoint ) )
				{
					LogSelective( "FindCoverFromGrenade(): Maneuvering to actor without cover." );
					NavigationController.ManeuverToActor( EscapePoint, false );
					bFleeingGrenade = true;
				}
				else
				{
					log("****SJP: "$Pawn$" WARNING[1]: Destination point was already claimed, cannot find any destination away from grenade! Help!", 'SJP');
				}

			}
			else
			{
				log("****SJP: "$Pawn$" WARNING[2] Cannot find destination to flee from grenade! Help!", 'SJP');
			}
		}
	}
}




//---------------------------------------------------------
//	FindCoverFromTNT
//---------------------------------------------------------
function FindCoverFromTNT( int iTNT, optional bool bForcePanic )
{
	local ActorLite CoverPoint;
	local array<ActorLite> ExcludeList;
	local ActorLite EscapePoint;
	local float cosFrustrum;
	local vector DummyThreatLoc;
	local int i;
	local byte bPerfectCover, bPartialCover;

	LogSelective( "FindCoverFromTNT()." );

	if( PerceivedGrenades[iTNT] != None )
	{
		//RequestPawnToStand();

		if( !bForcePanic )
		{
			//log("****NAC: "$Pawn$" FINDING COVER FROM GRENADE(S)!!", 'NAC');

			bLastCoverCheckFailed = false;

			// 1. Exclude nodes within the damage radius of all grenades
			// 2. Use FindBestDestination as normal, passing my enemies as threat locations
			for( i = 0; i < PerceivedGrenades.Length; i++ )
			{
				BuildGrenadeExcludeList(ExcludeList, PerceivedGrenades[i].Location, PerceivedGrenades[i].DamageRadius*4);
			}

			if ( bUseAIDebugging && AITracker != None )
			{
				AITracker.StartNewMove();
				AITracker.AddMoveReason( ReasonMove_FleeGrenade );					
			}
			
			FindBestDestination( CoverPoint, false, false, false, ThreatLocations, false, Enemy, true, vect(0,0,0), 0.0, ExcludeList, bPerfectCover, bPartialCover, DummyThreatLoc );

			//Log( "*****NAC: "$Pawn$" FindCoverFromTNT():  FBD returned CoverPt="$CoverPoint, 'NAC' );

			// Handle the results of the cover search.
			if ( CoverPoint != None )
			{
				bLastCoverCheckFailed = false;

				if ( ClaimNavPoint( CoverPoint ) )
				{
					LogSelective( "FindCoverFromGrenade(): Maneuvering to actor without cover." );
					if( NavigationController.ManeuverToActor( CoverPoint, false ) )
					{
						bFleeingGrenade = true;
					}
				}
			}
			else
			{
				bLastCoverCheckFailed = true;
			}
		}

		if( bLastCoverCheckFailed || bForcePanic )
		{
			// If we're not that far away from the TNT, just run as far as possible.  Otherwise, run AWAY from the TNT
			if( VSize( Pawn.Location - PerceivedGrenades[iTNTIndex].Location ) < PerceivedGrenades[iTNTIndex].DamageRadius * 4 )
				cosFrustrum = 0.0;
			else
				cosFrustrum = 0.45;

			// Find a nav point away from the grenade.  TODO: factor in all of the grenades
			EscapePoint = FindFarthestDestinationFromVector( PerceivedGrenades[iTNTIndex].Location,
															 PerceivedGrenades[iTNTIndex].DamageRadius * 4,
															 true,
															 cosFrustrum );

			if( EscapePoint != None )
			{
				//log("****NAC: "$Pawn$" No cover found from grenade, moving to "$EscapePoint, 'NAC');
				if ( ClaimNavPoint( EscapePoint ) )
				{
					LogSelective( "FindCoverFromGrenade(): Maneuvering to actor without cover." );
					NavigationController.ManeuverToActor( EscapePoint, false );
					bFleeingGrenade = true;
				}
				else
				{
					log("****NAC: "$Pawn$" WARNING[1]: Destination point was already claimed, cannot find any destination away from TNT! Help!", 'NAC');
				}

			}
			else
			{
				log("****NAC: "$Pawn$" WARNING[2] Cannot find destination to flee from grenade! TNT!", 'NAC');
			}
		}
	}
}




//---------------------------------------------------------
//	TossBackGrenade
//---------------------------------------------------------
function TossBackGrenade( int iGrenade, vector returnVector, optional vector faceVector )
{
	local float TimeToDetonation;
	local gbxGrenade TheGrenade;

	TheGrenade = gbxGrenade( PerceivedGrenades[iGrenade] );
	
	if( TheGrenade != None && TheGrenade.Claim( Pawn ) )
	{
		bReturningGrenade = true;
		iReturnGrenadeIndex = iGrenade; // Save the index of this grenade so we'll toss back the correct one!

		TheGrenade.ThrowVector = returnVector;
		Log( "*****SJP: Tossing away grenade with ThrowVector set at "$TheGrenade.ThrowVector, 'SJP' );

		// If there's over 20% fuse time remaining, ensure there is adequate fuse time to throw the grenade again.  Otherwise, let it detonate soon, possibly in my hand!
		TimeToDetonation = TheGrenade.RealFuseTime - TheGrenade.ElapsedFuseTime;

		if( TimeToDetonation > TheGrenade.RealFuseTime / 5 )
			TheGrenade.RealFuseTime += TheGrenade.RealFuseTime / 2;

		WGPawn.PlayReturnGrenadeThrow();

		if( faceVector != Vect(0,0,0) )
		{
			if( RequestFacingPolicy( FACE_Vector ) )
				FacingVector = faceVector;
		}
	}
}

//---------------------------------------------------------
//	GrenadeTossFromGroundCallBack
//---------------------------------------------------------
function GrenadeTossFromGroundCallBack()
{
	FiringController.GrenadeTossFromGroundCallBack();
}

//---------------------------------------------------------
//	PickupGrenadeFromGroundCallBack
//---------------------------------------------------------
function PickupGrenadeFromGroundCallBack()
{
	gbxGrenade( PerceivedGrenades[iReturnGrenadeIndex] ).AttachToClaimedByPawn();
}

//---------------------------------------------------------
//	IsGrenadeDangerous
//---------------------------------------------------------
function bool IsGrenadeDangerous( gbxExplosive Grenade )
{
	local Vector MeToGrenade;
	local float MeToGrenadeDot;

	if( Grenade == None )
		return false;

	MeToGrenade = (Grenade.Location - Pawn.Location);

	// Is the grenade close enough?
	if( VSize(MeToGrenade) < Grenade.DamageRadius )
	{
		// Is the grenade still moving and above my head?
		if( Grenade.IsA( 'gbxGrenade' ) && !gbxGrenade( Grenade ).bHitGround && Grenade.Location.Z > Pawn.Location.Z + Pawn.CollisionHeight )
		{
			MeToGrenadeDot = Normal(MeToGrenade * vect(1,1,0)) dot Normal(Grenade.Velocity * vect(1,1,0));

			// Is the grenade moving toward me?
			if( MeToGrenadeDot < 0.0 && Grenade.Velocity.Z < 0.0f )
			{
				return true;
			}
		}
		else
		{
			// The grenade has stopped (or is below my head), is there geometry between it and myself?
			if( FastTrace( Pawn.Location, Grenade.Location + vect(0,0,25) ) )
			{
				return true;
			}
		}
	}

	return false;
}

//---------------------------------------------------------
//	MostDangerousGrenadeIndex
//---------------------------------------------------------
function int MostDangerousGrenadeIndex()
{
	local int i, iDanger;


	iDanger = -1;

	// See if we already know about this grenade
	for(i = 0; i < PerceivedGrenades.Length; i++ )
	{
		if( PerceivedGrenades[i] != None )
		{
			if( IsGrenadeDangerous( PerceivedGrenades[i] ) )
			{
				if( iDanger < 0 || (VSize(PerceivedGrenades[i].Location - Pawn.Location) < VSize(PerceivedGrenades[iDanger].Location - Pawn.Location)) )
				{
					iDanger = i;
				}
			}
		}
	}

	return iDanger;
}

//---------------------------------------------------------
//	CleanUpGrenade
//---------------------------------------------------------
function CleanUpGrenade( gbxExplosive aGrenade )
{
	local int i;

//	log(self$".CleanUpGrenade( "$aGrenade$" )");

	if (WGPawn.LookAtTarget == aGrenade)
		WGPawn.SetLookingAtTarget( None );
		
	for( i = 0; i < PerceivedGrenades.Length; i++ )
	{
		if( PerceivedGrenades[i] == aGrenade )
		{
			PerceivedGrenades.Remove( i, 1 );
			break;
		}
	}
}

/// TURRET WEAPON RELATED ///////////////////////////////////////////////

//---------------------------------------------------------
//	CanCrewTurret
//---------------------------------------------------------
function bool CanCrewTurret( TurretWeapon TheTurret )
{
	local int i;
	
	if ( IsAssaulting() )
		return false;

	for( i=0; i < TargetQueue.Length; ++i )
	{
		if ( TargetQueue[i].bIgnored == 0 )
		{
			if ( TargetQueue[i].TargetDistance <= CombatRadius_NoTurretUsage || TargetQueue[i].TargetDistance <= TheTurret.EnemyTooCloseDist )
			{
				return false;
			}
			else
			if ( TargetQueue[i].MyExposureToTarget > 0 && !TheTurret.TargetIsInMyConeOfFire( TargetQueue[i].Target, true ) )	// Use narrow hysteresis to avoid dithering.
			{
				return false;
			}
		}
	}

	return true;
}

simulated function Unit GetUnit()
{
	return WGPawn.MyUnit;
}

//---------------------------------------------------------
//	GetWeaponReloadRate
//---------------------------------------------------------
function float GetWeaponReloadRate()
{
	return FiringController.GetWeaponReloadRate();
}

//---------------------------------------------------------
//	EnableGrenades
//---------------------------------------------------------
function EnableGrenades( bool bEnabled )
{
	if ( bEnabled )
	{
		CombatRadius_NoGrenades = Default.CombatRadius_NoGrenades;
	}
	else
	{
		CombatRadius_NoGrenades = 8000.0f;
	}
}

//---------------------------------------------------------
//	SetScriptedTargets
//---------------------------------------------------------
function SetScriptedTargets( Actor aTarget1, Actor aTarget2 )
{
	bUseScriptedTargets = true;

	if ((m_aTarget1 != aTarget1) || (m_aTarget2 != aTarget2))
		m_fChangeTarget = true;

	m_aTarget1 = aTarget1;
	m_aTarget2 = aTarget2;

	if ( m_aTarget1 != None && m_aTarget2 != None )
	{
		m_flTotalTargetTime = abs(VSize( m_aTarget1.Location - m_aTarget2.Location )) / TARGET_UNITS_PER_SEC;
		if (Rand( 1 ) == 1)
		{
			m_nTargetDir = 1;
		}
		else
		{
			m_nTargetDir = -1;
		}
	}
	else if ( m_aTarget1 == None && m_aTarget2 == None )
	{
		bUseScriptedTargets = false;
		return;
	}

	if (m_aTargetPawn == None)
	{
		m_aTargetPawn = Spawn( class'gbxTargetPawn', self,, m_aTarget1.Location, m_aTarget1.Rotation );
		
		if ( m_fTargetVisible )
		{
			m_aTargetPawn.Texture=Texture'Engine.S_PathNode';
			m_aTargetPawn.SetDrawType(DT_Sprite);
		}

		AddTarget( m_aTargetPawn );
	}
	
	log(self$".SetScriptedTargets( "$aTarget1$", "$aTarget2$" ) - "$m_aTargetPawn);
}

//---------------------------------------------------------
//	SetTargetMode
//---------------------------------------------------------
function SetTargetMode( ETargetModes nTargetMode )
{
	if (m_nTargetMode != nTargetMode)
		m_fChangeTarget = true;
	m_nTargetMode = nTargetMode;
	log(self$".SetTargetMode( "$nTargetMode$" )");
	if ((m_nTargetMode != TargetMode_Normal) && (m_aTargetPawn != None))
	{
		AddTarget( m_aTargetPawn );
	}
	m_flLastTargetTime = Level.TimeSeconds;
}

//---------------------------------------------------------
//	RemoveAllTargetsFromQueue
//---------------------------------------------------------
function RemoveAllTargetsFromQueue()
{
	TargetQueue.Remove( 0, TargetQueue.Length );

	if ( bUseAIDebugging && AITracker != None )
	{
		AITracker.RemoveAllEnemies();
	}

	m_fChangeTarget = false;
}

//=========================================================
// Default Properties
//=========================================================
defaultproperties
{
	bHidden=true

	bIsPlayer=true
	TimerInterval=0.5

	FacingPolicy=FACE_Destination

	FiringControllerClass=class'FiringControllerInfantry'
	NavigationControllerClass=class'NavigationController'

	StateStickTime=1.0
	PostureStickTime=1

	bLastCoverCheckFailed=false

	ForceTargetSortInterval=0.75

	ForceSwitchCoverInterval_Low=(min=10.00,max=15.0)
	ForceSwitchCoverInterval_High=(min=30.00,max=50.0)

	ForceLookForCover=3.0

	DestinationRadius=150.0

	MaxTargetRange=10000.0

	MinNoticeSneakerDist=1300.0
	MaxNoticeSneakerDist=2500.0
	NoticeSneakerShrinkFactor=0.5

	TargetPriorityScalarDistance			=1.0
	TargetPriorityScalarReallyClose			=5.0
	TargetPriorityScalarAttackLevel			=0.12	// was 0.4
	TargetPriorityScalarAlreadyTargetted	=0.1
	TargetPriorityScalarTargetExposureToMe	=0.75
	TargetPriorityScalarMyExposureToTarget	=0.75
	TargetPriorityScalarInAssignedUnit		=2.0
	TargetPriorityScalarHumanPlayer			=0.01
	TargetPriorityScalarTargetImpervious	= -3.0
	TargetPriorityScalarSurprisedBy			= 5.0

	AcquisitionYawRate=30000

	RelegationDuration=10.0

	AttackLevelDecay=0.03
	DistractionLevelDecay=0.1667	

	NearbyBulletAnimDelay=8.0

	GrenadeTossBackMaxDist=128.0
	GrenadeFusePanicTime=1.0
	bFleeGrenades=true
	GrenadeReactionDelay=0.25	
	
	StealNodePatience=2.0

	CombatRadius_Melee=600.0
	CombatRadius_NoGrenades=1000.0	// was 500.0
	CombatRadius_Deadlock=900.0		// was 750.0
	CombatRadius_Grenade=2000.0
	CombatRadius_NoOpBurst=2000.0
	CombatRadius_NoWarningShots=975.0 //was 1800.0// was 1000.0
	CombatRadius_MaxMeleePursuit=1200.0
	CombatRadius_AlwaysMiss=5000.0
	CombatRadius_NoFFC=1200.0
	CombatRadius_CommentaryEnemies=800.0
	CombatRadius_CommentaryPlayer=2000.0
	CombatRadius_NoRelegation=1200.0		// Synchronize with CombatRadius_NoFFC
	CombatRadius_NoTurretUsage=1500.0
	
	TargetCSSIntervalMedium=3.0
	TargetEvaluationIntervalFar=6.0
	TargetRangeMedium=2.0
	TargetRangeFar=4.0

	bAntsyGermans=true

	TargetForgetDist=1000.0f
	TargetForgetTimeSP=30.0f
	TargetForgetTimeMP_Long=30.0f
	TargetForgetTimeMP_Short=15.0f
	DistractionForgetfulnessMP=1.5f
	SurpriseDecayTime=15.0f

	SurpriseCosThetaMax=0.2589			// ~75 degrees on each side of center
	SurpriseCosThetaMin=-0.1736			// ~100 degrees on each side of center
	SurpriseCosThetaMax_Firing=0.7071	// ~45 degrees on each side of center
	SurpriseCosThetaMin_Firing=0.5		// 60 degrees on each side of center
	
	NoVantageDueToFriendlyCosTheta=0.97

	FlankAlarmDuration=15.0f	// When flanked, stay alert for 15 seconds.

	MyLogSelectName="MIND"

	noshow=true
	bLogSelect=false;

	ScoringNavPointFORMCDistance=1000.0
	ScoringNavPointFORMCDistanceScale=50.0
	ScoringCoverPawnDistance=4000.0
	ScoringCoverPawnDistanceScale=40.0
	ScoringCoverAdjacentDirection=25.0
	ScoringCornerCoverHasVantage=100.0
	ScoringHasVantage=100.0
	ScoringCoverNearFormationIdealDistance=1000.0
	ScoringCoverNearFormationIdealDistanceScale=10.0
	FearCostScale=2.0

	RotationRateRelaxed=(Pitch=3072,Yaw=10000,Roll=2048)
	RotationRateInCombat=(Pitch=3072,Yaw=70000,Roll=2048)

	bMatchAttackLevels=false
	bDontLetMindTick=false

	MaxSecondsPerNTF=1.0
	TargetOrderRulesDuration=12.0f
	
	LastTimeNearbyTrace=0
	NumTracesPerSpeech=0
	TimeBetweenSpeeches=7.5
}
