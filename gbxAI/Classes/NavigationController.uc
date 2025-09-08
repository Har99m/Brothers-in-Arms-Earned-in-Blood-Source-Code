class NavigationController extends Actor
	notplaceable
	native;

var Mind 			MyMind;				// Mind that possesses the Pawn.
var AIController 	MyController;  		// AI Controller that possesses this Pawn
var MountController	MountCtrl;			// Reference to a MountController.
var gbxPawn			gbxPawn;			// Pawn that is being controlled
var float			TickTime;			// the next time the NavigationController should perform movement checks
var float			StartMoveTime;		// for checking if Pawn get stuck
var vector			StartMoveLoc;

var EFacingPolicy 	FacingPolicy;
var EFacingPolicy	SavedFacingPolicy;

const NUM_MAX_THREATS=16;

// Navigation variables...
var float CoverWeight;			// weight to use when navigating with cover
var	ECoverType CurrentCoverPosture;  // desired posture for Pawn when navigating with cover
var ECoverType PreviousCoverPostureRequest;
var Vector	vDestination;
var ActorLite aDestination;
var ActorLite NavPathNode;		// current PathNode actor in the navigation path
var ActorLite PrevNavPathNode;			// previous node returned from SetNextNavPoint (for checking if Pawn is in infinite navigation loop)
var float	JumpTime;
var float	fCheckBlockingPawnTime;
var Actor	PreviousActorHit;
var float	fCheckBlockingWorldTime;
var int		BlockingWorldCount;
var float	UseShortestPathDistance;	// use the shortest path instead of covered path if direct path distance is less than this amount
var array<ActorLite> MyBlockedNodes;	// a list of NavigationPoints that I tried to get to but was blocked by something
var float	OriginalPathDistance;		// keep track of the original path distance when re-pathfinding due to blocked nodes
var array<ActorLite> OneTimeBlockedNodes;	// allow external code to temporarily block some nodes from pathfinding (this is a one-off thing)
var Vector vThreatLocations[NUM_MAX_THREATS];
var int numThreatLocations;
var ReachSpec	WallClimbReachSpec;
var ActorLite	WallClimbNode1;			// first node in the Wall Climb animation sequence
var ActorLite	WallClimbNode2;			// second node in the Wall Climb animation sequence
var vector		WallClimbNode1Loc;
var vector		WallClimbNode2Loc;
var Pawn	WallClimbToucher;			// Pawn who is blocking one of the Wall Climb Nodes
var float	fWallClimbMoveTimer;		// save the MoveTimer value while waiting for other Pawns climbing a wall
var float	fWaitForWallClimbTimeout;	// timeout for waiting for a Pawn to move away from a wall climb path node

// Playing special animations while maneuvering stuff (climbing over walls, climbing through windows, etc)...
var vector	FocalPointDuringAnim;		// where to look at while special animation is playing (i.e. direction to face)
var vector	LocationDuringAnim;			// location where the Pawn should always be while playing this animation (others aren't allowed to change this)
var rotator	RotationDuringAnim;			// desired rotation during the animation

// boolean variables (keep together for better packing)...
var bool    bIsNavigating;				// are we currently navigating toward some location?
var bool    bIsNavPointSet;				// have we determined the navitation destination and/or navigation path yet?
var bool	bNeedsToJump;
var bool	bNeedsToWallClimb;
var bool	bFollowUnitPath;
var bool	bIsWallClimbing;			// is this Pawn currently climbing over a wall?
var bool	bIsApproachingWallClimbNode;	// is the next node in the navigation path a wall climb node?
var bool 	bWaitingForWallClimbPathNode;	// are we currently waiting for someone who's blocking a wall climb node?
var bool	bDoCallbackMountCtrl;		// Flag whether this maneuver action will need to call MountController back.
var bool	bWaitingOnAnimDone;			// are we waiting for special animation to finish playing?
var	bool	bPreciseNavBeforeAnim;		// set to true when we must navigate with precision to the nav point where animation starts
var bool	bIsMindDisabled;			// used to turn on/off Mind and FiringController during wall climb animations
var bool	bIsCollisionDisabled;		// used only in Wall Climbing when can't place (FarMoveActor) Pawn on top of start PathNode
var bool	bDrawMoveDirection;
var bool	bDrawPath;


enum ENavMountAnims
{
	NavMount_WallClimb,
	NavMount_ClimbThroughWindow
};


// PostBeginPlay is called when the actor spawns...
event PostBeginPlay()
{
	TickTime = 0.0f;
	fCheckBlockingPawnTime = 0.0f;
	fCheckBlockingWorldTime = 0.0f;
	BlockingWorldCount = 0;

	bIsMindDisabled = false;
	bIsNavigating = false;  // not initially navigating towards a point or actor
	bWaitingOnAnimDone = false;
	bIsApproachingWallClimbNode = false;
	bWaitingForWallClimbPathNode = false;
	CurrentCoverPosture = Cover_Standing;  // pawns spawn standing up
	PreviousCoverPostureRequest = CurrentCoverPosture;
	bIsCollisionDisabled = false;
}

function PrepareForDestroy()
{
	StopManeuvering();
	gbxPawn = None;
	GotoState( 'WaitingForDestruction' );
}

function Destroyed()
{
	UnBlockAllNodes();

	bWaitingOnAnimDone = false;
	bIsWallClimbing = false;

	MyMind = None;  // prevent references to/in destroyed objects
	MyController = None;
	MountCtrl = None;		// Mind is responsible for deleting it.
	gbxPawn = None;
	
	Disable( 'Tick' );
	Disable( 'Timer' );

	Super.Destroyed();
}

// Navigation Controller setup stuff after Pawn is possessed by AIController...

function SetMind(Mind NewMind)
{
	MyMind = NewMind;
	MyController = NewMind;
}

function SetMountController( MountController NewMountCtrl )
{
	MountCtrl = NewMountCtrl;
}

function Possess(gbxPawn aPawn)
{
	gbxPawn = aPawn;

	gbxPawn.bNavigateUsingCover = false;

	// AI Pawns have difficulty stopping at PathNodes if the DecelRate isn't increased from the default...
	gbxPawn.DecelRate=192.0;
}

function SetFacingPolicy( EFacingPolicy policy )
{
	FacingPolicy = policy;
}

function UnBlockAllNodes()
{
	local int index;

	if (MyBlockedNodes.Length > 0)
	{
		for (index = 0; index < MyBlockedNodes.Length; index++)
		{
			if (MyBlockedNodes[index].bIsNavigationPoint)
				NavigationPoint(MyBlockedNodes[index]).bCodeBlocked = false;
			else if (MyBlockedNodes[index].bIsNavigationPointLite)
				NavigationPointLite(MyBlockedNodes[index]).bCodeBlocked = false;
		}

		MyBlockedNodes.Remove(0, MyBlockedNodes.Length);  // empty the list of blocked nodes
	}
}


// Maneuvering functions (with and without cover)...

function ManeuverToVector( Vector dest )
{
	vDestination = dest;
	aDestination = None;

	StartMoveTime = Level.TimeSeconds;
	StartMoveLoc = gbxPawn.Location;

	bIsNavigating = true;
	gbxPawn.bNavigateUsingCover = false;  // no cover pathfinding required

	gbxPawn.Anchor = None;
	MyController.RouteGoal = None;

	UnBlockAllNodes();

	WallClimbNode1 = None;
	WallClimbNode2 = None;
	bIsWallClimbing = false;
	bIsApproachingWallClimbNode = false;
	bWaitingForWallClimbPathNode = false;
	fWaitForWallClimbTimeout = -1.0f;

	OriginalPathDistance = 0.0f;

	bIsNavPointSet = false;  // haven't set up navigation point and/or navigation path yet
	PreviousActorHit = None;  // haven't steered around anyone yet

	bNeedsToJump = false;
	bNeedsToWallClimb = false;
}

function bool ManeuverToActor( ActorLite dest, bool bStayCloseToUnitPath, optional bool bCallbackMountCtrl )
{
	local Pawn destClaimant;	

	destClaimant = None;
	if (dest.bIsNavigationPoint)
		destClaimant = NavigationPoint(dest).Claimant;
	else if (dest.bIsNavigationPointLite)
		destClaimant = NavigationPointLite(dest).Claimant;

	// is the desired destination already claimed by someone (other than me)?
	if ( destClaimant != None && destClaimant != gbxPawn )
	{
		Log(name $ " - ManeuverToActor: Trying to move to " $ dest.name $ " claimed by someone else (" $ destClaimant.name $ ")");
		return false;  // return error if already claimed
	}

	aDestination = dest;

	StartMoveTime = Level.TimeSeconds;
	StartMoveLoc = gbxPawn.Location;

	bIsNavigating = true;
	gbxPawn.bNavigateUsingCover = false;  // no cover pathfinding required

	gbxPawn.Anchor = None;
	MyController.RouteGoal = None;

	UnBlockAllNodes();

	WallClimbNode1 = None;
	WallClimbNode2 = None;
	bIsWallClimbing = false;
	bIsApproachingWallClimbNode = false;
	bWaitingForWallClimbPathNode = false;
	fWaitForWallClimbTimeout = -1.0f;

	OriginalPathDistance = 0.0f;

	bFollowUnitPath = bStayCloseToUnitPath;  // generate path that is close to the Unit's path (to keep guys together)
	bIsNavPointSet = false;  // haven't set up navigation point and/or navigation path yet
	PreviousActorHit = None;  // haven't steered around anyone yet

	bNeedsToJump = false;
	bNeedsToWallClimb = false;

	bDoCallbackMountCtrl = bCallbackMountCtrl;

	return true;
}

function ManeuverToVectorWithCover( Vector dest, Vector ThreatLocation, optional float fCoverWeight )
{
	vDestination = dest;
	aDestination = None;

	StartMoveTime = Level.TimeSeconds;
	StartMoveLoc = gbxPawn.Location;

	bIsNavigating = true;
	gbxPawn.bNavigateUsingCover = true;  // use cover points and cover paths when pathfinding

	gbxPawn.Anchor = None;
	MyController.RouteGoal = None;

	UnBlockAllNodes();

	WallClimbNode1 = None;
	WallClimbNode2 = None;
	bIsWallClimbing = false;
	bIsApproachingWallClimbNode = false;
	bWaitingForWallClimbPathNode = false;
	fWaitForWallClimbTimeout = -1.0f;

	OriginalPathDistance = 0.0f;

	vThreatLocations[0] = ThreatLocation;
	numThreatLocations = 1;

  	// cover weight range is 0.0 - 1.0 (0.0 = don't care about cover, 1.0 = strongly want cover)
	CoverWeight = fCoverWeight;

	bIsNavPointSet = false;  // haven't set up navigation point and/or navigation path yet
	PreviousActorHit = None;  // haven't steered around anyone yet

	bNeedsToJump = false;
	bNeedsToWallClimb = false;
}

function bool ManeuverToActorWithCover( ActorLite dest, Vector ThreatLocation, bool bStayCloseToUnitPath, optional float fCoverWeight )
{
	local Pawn destClaimant;

	destClaimant = None;
	if (dest.bIsNavigationPoint)
		destClaimant = NavigationPoint(dest).Claimant;
	else if (dest.bIsNavigationPointLite)
		destClaimant = NavigationPointLite(dest).Claimant;

	// is the desired destination already claimed by someone (other than me)?
	if ( destClaimant != None && destClaimant != gbxPawn )
	{
		Log(name $ " - ManeuverToActorWithCover: Trying to move to " $ dest.name $ " claimed by someone else (" $ destClaimant.name $ ")");
		return false;  // return error if already claimed
	}

	aDestination = dest;

	StartMoveTime = Level.TimeSeconds;
	StartMoveLoc = gbxPawn.Location;

	bIsNavigating = true;
	gbxPawn.bNavigateUsingCover = true;  // use cover points and cover paths when pathfinding

	gbxPawn.Anchor = None;
	MyController.RouteGoal = None;

	UnBlockAllNodes();

	WallClimbNode1 = None;
	WallClimbNode2 = None;
	bIsWallClimbing = false;
	bIsApproachingWallClimbNode = false;
	bWaitingForWallClimbPathNode = false;
	fWaitForWallClimbTimeout = -1.0f;

	OriginalPathDistance = 0.0f;

	vThreatLocations[0] = ThreatLocation;
	numThreatLocations = 1;

  	// cover weight range is 0.0 - 1.0 (0.0 = don't care about cover, 1.0 = strongly want cover)
	CoverWeight = fCoverWeight;

	bFollowUnitPath = bStayCloseToUnitPath;  // generate path that is close to the Unit's path (to keep guys together)
	bIsNavPointSet = false;  // haven't set up navigation point and/or navigation path yet
	PreviousActorHit = None;  // haven't steered around anyone yet

	bNeedsToJump = false;
	bNeedsToWallClimb = false;

	return true;
}

function StopManeuvering()
{
	if (!bIsNavigating)  // ignore if not currently maneuvering
		return;

	UnBlockAllNodes();

	if (gbxPawn != None)
		gbxPawn.Acceleration = vect(0,0,0);

	bIsNavigating = false;
}

// callback from NavigationController.cpp when maneuver is complete
event ManeuverComplete()
{
	UnBlockAllNodes();

	if ( bDoCallbackMountCtrl )
	{
		MountCtrl.ManeuverFinished( true );	// successful
		bDoCallbackMountCtrl = false;
	}
	else
		MyMind.ManeuverComplete();
}

// callback from NavigationController.cpp when maneuver failed
event ManeuverFailed()
{
	UnBlockAllNodes();

	if ( bDoCallbackMountCtrl )
	{
		MountCtrl.ManeuverFinished( false );	// failed
		bDoCallbackMountCtrl = false;
	}
	else
		MyMind.ManeuverFailed();
}

event StartMountAnimation(ENavMountAnims MountAnim)
{
	local int index;

	gbxPawn.StopAnimating(true);

	gbxPawn.FlushAnimQueueChannel( 0 );

	for (index=1; index <= 16; index++)
		gbxPawn.FlushAnimQueueChannel( index, false, true );

	RotationDuringAnim = gbxPawn.Rotation;
	RotationDuringAnim.Yaw = rotator(FocalPointDuringAnim - LocationDuringAnim).Yaw;

	RotationDuringAnim.Pitch = RotationDuringAnim.Pitch & 65535;
	RotationDuringAnim.Yaw = RotationDuringAnim.Yaw & 65535;
	RotationDuringAnim.Roll = RotationDuringAnim.Roll & 65535;

	if (MountAnim == NavMount_WallClimb)
	{
		MountCtrl.DoMountAction( Mount_NavigationWallClimb, None, false, true, class'NavigationControllerCallback', RotationDuringAnim );
	}
	else if (MountAnim == NavMount_ClimbThroughWindow)
	{
		MountCtrl.DoMountAction( Mount_NavigationClimbThroughWindow, None, false, true, class'NavigationControllerCallback', RotationDuringAnim );
	}
}

function MountFinished( bool bSuccess, EMountAction MountAction )
{
	// wall climbover/windowthru animation is done, okay to interrupt me now...
	MyMind.OKToInterruptMe();

	MyMind.SetFacingPolicy(SavedFacingPolicy);  // restore the saved facing policy (from native code)

//jlb - this is WRONG because the Pawn HASN'T teleported yet until the NEXT animation plays!!!...
//	NavPoint = GetNearestNavpoint(gbxPawn.Location, -1.0f, false, true, false, false, gbxPawn);
//
//	if (gbxPawn.ReachedDestination(NavPoint))
//	{
//		gbxPawn.SetMyRecentlyTouchedNavPoint(NavPoint);
//	}

	gbxPawn.SetMyRecentlyTouchedNavPoint(WallClimbNode2);  // HACKHACK!!! - fix for WRONG above!!!

	bWaitingOnAnimDone = false;
	bIsWallClimbing = false;
	bIsApproachingWallClimbNode = false;
	bWaitingForWallClimbPathNode = false;

	bPreciseNavBeforeAnim = false;
}

event RequestPawnToStand()
{
	MyMind.RequestPawnToStand();
	PreviousCoverPostureRequest = Cover_Standing;
}

event RequestPawnToCrouch()
{
	MyMind.RequestPawnToCrouch();
	PreviousCoverPostureRequest = Cover_Crouched;
}

event RequestPawnToGoProne()
{
//DISABLED	MyMind.RequestPawnToGoProne();
	MyMind.RequestPawnToCrouch();
	PreviousCoverPostureRequest = Cover_Low;
}


function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	//local string str;
	Canvas.SetDrawColor(0,255,0);
	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("NAVCONTROLLER: "$Self.name, false);
	YPos += YL;
	Canvas.SetPos(4,YPos);
}

//=========================================================
//	State WaitingForDestruction
//=========================================================
state WaitingForDestruction
{
	function Possess(gbxPawn aPawn) {}
	function ManeuverToVector( Vector dest ) {}
	function bool ManeuverToActor( ActorLite dest, bool bStayCloseToUnitPath, optional bool bCallbackMountCtrl ) { return false; }
	function ManeuverToVectorWithCover( Vector dest, Vector ThreatLocation, optional float fCoverWeight ) {}
	function bool ManeuverToActorWithCover( ActorLite dest, Vector ThreatLocation, bool bStayCloseToUnitPath, optional float fCoverWeight ) { return false; }
	function ManeuverComplete() {}
	function ManeuverFailed() {}
	function StartMountAnimation(ENavMountAnims MountAnim) {}
	function MountFinished( bool bSuccess, EMountAction MountAction ) {}
}

defaultproperties
{
	bHidden=true

	FacingPolicy=FACE_Destination
	UseShortestPathDistance=1500.0

	RemoteRole=ROLE_None
}
