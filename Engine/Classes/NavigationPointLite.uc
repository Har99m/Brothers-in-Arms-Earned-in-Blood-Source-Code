//=============================================================================
// NavigationPointLite.
//
// NavigationPoints are organized into a network to provide AIControllers
// the capability of determining paths to arbitrary destinations in a level
//
// A NavigationPointLite gets automatically created when a NavigationPoint
// is created.  The variables of NavigationPointLite get automatically modified
// when it's matching NavigationPoint actor is modified (in UnrealEd).
//
//=============================================================================
class NavigationPointLite extends ActorLite
	notplaceable
	native;


// *!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!
//
// KEEP THESE FIELDS ORDERED SO THAT THE STRUCTURE PACKING USES THE LEAST AMOUNT
// OF SPACE.  4 BYTES VARIABLES SHOULD BE FIRST, THEN 2 BYTE VARIABLES, THEN 1
// BYTE VARIABLES, THEN BITFIELDS.
//
// *!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!*!


// Actor variables...
//var Material	Texture;			// Sprite texture.if DrawType=DT_Sprite
//var bool		bHidden;			// Is hidden during gameplay.
var float 		CollisionRadius;	// Radius of collision cyllinder.
var float 		CollisionHeight;	// Half-height cyllinder.
var	const vector	Location;		// Actor's location; use Move to set.
var	const rotator 	Rotation;		// Rotation.
var const Actor	Base;           	// Actor we're standing on.
var name		Tag;				// Actor's tag name.
var const PhysicsVolume PhysicsVolume;	// physics volume this actor is currently in
var const byte 	Physics;


//------------------------------------------------------------------------------
// NavigationPoint variables
var const ActorLite nextOrdered;	// for internal use during route searches
var const ActorLite prevOrdered;	// for internal use during route searches
var const ActorLite previousPath;
var Pickup	InventoryCache;			// used to point to dropped weapons
var Pawn Claimant;

var float	InventoryDist;
var float	CoverRadius;

var int visitedWeight;
var const int bestPathWeight;
var int cost;			// added cost to visit this pathnode
var int ExtraCost;		// Extra weight added by level designer
var int		UnitsThatHaveThisInCache;  // this is basically used as a semaphore to keep track of how to render the sprite
var transient int TransientCost;	// added right before a path finding attempt, cleared afterward.
var	transient int FearCost[2];		// extra weight diminishing over time (used for example, to mark path where bot died) (one for each team)

var bool bIsDoorwayOrChokePoint;  // true if this NavigationPoint is in a doorway or narrow opening
var bool bDoNotUseAsDestinationPoint;  // true if point is for Navigation only (never used as DesiredDestination point)
var bool bFormationPointSearchBlocker;  // true if you don't want this node (or nodes it connects to) included in Formation Point search
var bool taken;					// set when a creature is occupying this spot
var() bool bCodeBlocked;		// node blocked by code
var() bool bVehicleBlocked;		// node blocked by vechicle
var() bool bLevelDesignBlocked;	// node blocked by level designer
var bool bPropagatesSound;		// this navigation point can be used for sound propagation (around corners)
var bool bNeverUseStrafing;		// shouldn't use bAdvancedTactics going to this point
var bool bAlwaysUseStrafing;	// shouldn't use bAdvancedTactics going to this point
var const bool bForceNoStrafing;// override any LD changes to bNeverUseStrafing
var	bool bSpecialMove;			// if true, Pawn will call SuggestMovePreparation() when moving toward this node
var const bool  bPathsChanged;	// used for incremental path rebuilding in the editor
var bool bSpecialForced;		// paths that are forced should call the SpecialCost() and SuggestMovePreparation() functions
var bool bTanksCanUse;			// Whether this pathnode can be used by a tank

var const byte CoverBits[3];  // 'byte' allows for 8 cover directions, index 0=low, index 1=crouched, index 2=standing

enum ETeamNavPointLite
{
	NAVL_TeamAnyLite,
	NAVL_TeamUSLite,
	NAVL_TeamGermanLite
};

var() ETeamNavPointLite TeamNavPoint;

var transient bool bEndPoint;	// used by C++ navigation code
var transient bool bTransientEndPoint; // set right before a path finding attempt, cleared afterward.


// Actor functions...
native final function bool SetLocation( vector NewLocation );


event PreBeginPlay()
{
	ExtraCost = Max(ExtraCost,0);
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
//jlb	TriggerEvent(Event, self, Pawn(Incoming));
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
//	Texture=Texture'Engine.S_PathNode';
//	bHidden=true;

	// this should be the twice the value as in gbxPawn...
	CollisionRadius=+00056.000000;
	// this should be the same as gbxPawn...
	CollisionHeight=+00084.000000;

	CoverRadius=300.0;
}
