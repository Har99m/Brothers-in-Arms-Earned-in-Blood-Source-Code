//=============================================================================
// ReachSpec.
//
// A Reachspec describes the reachability requirements between two NavigationPoints
//
//=============================================================================
class ReachSpec extends Object
	native;

var	int		Distance;
var	const ActorLite Start;		// navigationpoint at start of this path
var	const ActorLite End;		// navigationpoint at endpoint of this path (next waypoint or goal)
var	int		CollisionRadius;
var	int		CollisionHeight;
var	int		reachFlags;			// see EReachSpecFlags definition in UnPath.h
var	int		MaxLandingVelocity;
var	byte	bPruned;
var	const bool	bForced;

var const byte CoverBits[3];  // 'byte' allows for 8 cover directions, index 0=low, index 1=crouched, index 2=standing
