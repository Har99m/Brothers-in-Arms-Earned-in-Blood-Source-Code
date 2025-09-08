//=============================================================================
// NavigationPoint.
//
// NavigationPoints are organized into a network to provide AIControllers
// the capability of determining paths to arbitrary destinations in a level
//
//=============================================================================
class NavigationPoint extends Actor
	hidecategories(Lighting,LightColor,Karma,Force)
	native;

//------------------------------------------------------------------------------
// NavigationPoint variables
var() name ProscribedPaths[4];	// list of names of NavigationPoints which should never be connected from this path
var() name ForcedPaths[4];		// list of names of NavigationPoints which should always be connected from this path
var() name JumpPaths[2];			// list of names of NavigationPoints which can be jumped to from here
var() name WallClimbPaths[2];	// list of names of NavigationPoints which can be reached by climbing over a wall
var() name WindowClimbThroughPath; // name of NavigationPoint which can be reached by climbing through a window

var int visitedWeight;
var const int bestPathWeight;
var const ActorLite nextOrdered;	// for internal use during route searches
var const ActorLite prevOrdered;	// for internal use during route searches
var const ActorLite previousPath;
var int cost;					// added cost to visit this pathnode
var() int ExtraCost;			// Extra weight added by level designer
var transient int TransientCost;	// added right before a path finding attempt, cleared afterward.
var	transient int FearCost[2];		// extra weight diminishing over time (used for example, to mark path where bot died) (one for each team)

var() bool bIsDoorwayOrChokePoint;  // true if this NavigationPoint is in a doorway or narrow opening
var() bool bDoNotUseAsDestinationPoint;  // true if point is for Navigation only (never used as DesiredDestination point)
var() bool bFormationPointSearchBlocker;  // true if you don't want this node (or nodes it connects to) included in Formation Point search
var bool taken;					// set when a creature is occupying this spot
var() bool bCodeBlocked;		// node blocked by code
var() bool bVehicleBlocked;		// node blocked by vechicle
var() bool bLevelDesignBlocked;	// node blocked by level designer
var() bool bPropagatesSound;	// this navigation point can be used for sound propagation (around corners)
var() bool bOneWayPath;			// reachspecs from this path only in the direction the path is facing (180 degrees)
var() bool bNeverUseStrafing;	// shouldn't use bAdvancedTactics going to this point
var() bool bAlwaysUseStrafing;	// shouldn't use bAdvancedTactics going to this point
var const bool bForceNoStrafing;// override any LD changes to bNeverUseStrafing
var const bool bAutoBuilt;		// placed during execution of "PATHS BUILD"
var	bool bSpecialMove;			// if true, Pawn will call SuggestMovePreparation() when moving toward this node
var	const bool	bNotBased;		// used by path builder - if true, no error reported if node doesn't have a valid base
var const bool  bPathsChanged;	// used for incremental path rebuilding in the editor
var bool		bDestinationOnly; // used by path building - means no automatically generated paths are sourced from this node
var	bool		bSourceOnly;	// used by path building - means this node is not the destination of any automatically generated path
var bool		bSpecialForced;	// paths that are forced should call the SpecialCost() and SuggestMovePreparation() functions
var bool		bMustBeReachable;	// used for PathReview code
var() bool	bTanksCanUse;		// Whether this pathnode can be used by a tank

var Pickup	InventoryCache;		// used to point to dropped weapons
var float	InventoryDist;

var int		UnitsThatHaveThisInCache;  // this is basically used as a semaphore to keep track of how to render the sprite

var() float CoverRadius;

var transient bool bEndPoint;	// used by C++ navigation code
var transient bool bTransientEndPoint; // set right before a path finding attempt, cleared afterward.

const NAV_MAX_VANTAGE_DIST = 10000;

const NAV_COVER_LOW    = 0;
const NAV_COVER_CROUCHED = 1;
const NAV_COVER_STANDING = 2;

// WARNING!!! - These MUST match the values defined in gbxCharacters\Infantry.uc...
const GBXPAWN_COLLISIONRADIUS = 28.0;
const GBXPAWN_COLLISIONHEIGHT = 84.0;  // 168 units high
//OLD const GBXPAWN_CROUCHHEIGHT    = 51.0;  // 102 units high
const GBXPAWN_CROUCHHEIGHT    = 45.0;  // 90 units high
//OLD const GBXPAWN_LOWHEIGHT     = 31.5;  // 63 units high
const GBXPAWN_LOWHEIGHT     = 24.0;  // 48 units high

var const byte CoverBits[3];  // 'byte' allows for 8 cover directions, index 0=low, index 1=crouched, index 2=standing

var Pawn Claimant;

var NavigationPointLite NavPointLite;

enum ETeamNavPoint
{
	NAV_TeamAny,
	NAV_TeamUS,
	NAV_TeamGerman
};

var() ETeamNavPoint TeamNavPoint;
var(Display) Material	Texture_US;			// Sprite texture.if DrawType=DT_Sprite
var(Display) Material	Texture_German;		// Sprite texture.if DrawType=DT_Sprite


function PostBeginPlay()
{
	bIsNavigationPoint = true;
	ExtraCost = Max(ExtraCost,0);
	Super.PostBeginPlay();
}

event int SpecialCost(Pawn Seeker, ReachSpec Path);

// Accept an actor that has teleported in.
// used for random spawning and initial placement of creatures
event bool Accept( actor Incoming, actor Source )
{
	// Move the actor here.
	taken = Incoming.SetLocation( Location );
	if (taken)
	{
		Incoming.Velocity = vect(0,0,0);
		Incoming.SetRotation(Rotation);
	}
	Incoming.PlayTeleportEffect(true, false);
	TriggerEvent(Event, self, Pawn(Incoming));
	return taken;
}

/* DetourWeight()
value of this path to take a quick detour (usually 0, used when on route to distant objective, but want to grab inventory for example)
*/
event float DetourWeight(Pawn Other,float PathWeight);

/* SuggestMovePreparation()
Optionally tell Pawn any special instructions to prepare for moving to this goal
(called by Pawn.PrepareForMove() if this node's bSpecialMove==true
*/
event bool SuggestMovePreparation(Pawn Other)
{
	return false;
}

/* ProceedWithMove()
Called by Controller to see if move is now possible when a mover reports to the waiting
Pawn that it has completed its move
*/
function bool ProceedWithMove(Pawn Other)
{
	return true;
}

/* MoverOpened() & MoverClosed() used by NavigationPoints associated with movers */
function MoverOpened();
function MoverClosed();

/* Used by FiringController to decide what posture will provide a vantage to the enemy at this point. */
native function bool ProvidesCoverFrom( Vector ThreatLocation, int Posture );

native function bool ProvidesDoubleCoverFrom( Vector ThreatLocation, int Posture );

native function ActorLite FindNearestUnclaimedNeighbor();

defaultproperties
{
	Texture=Texture'Engine.S_PathNode'
	bPropagatesSound=true
	bStatic=true
	bNoDelete=true
	bHidden=true
	bCollideWhenPlacing=true
	SoundVolume=0

	// this should be the twice the value as in gbxPawn...
	CollisionRadius=+00056.000000
	// this should be the same as gbxPawn...
	CollisionHeight=+00084.000000

	CoverRadius=300.0

	NavPointLite=None
	TeamNavPoint=NAV_TeamAny

	Texture_US=Texture'Engine.S_PathNodeUS'
	Texture_German=Texture'Engine.S_PathNodeGerman'
}
