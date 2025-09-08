//=============================================================================
// ActorLite: The base class of Actor.
//=============================================================================
class ActorLite extends Object
	abstract
	native;

// ActorLite is currently used for NavigationPointLite classes.  This allows
// for a lightweight (small memory footprint) object that has the same variables
// and functions that a NavigationPoint object would have (without having to
// include all the unnecessary stuff from the bloated Actor class).

// store a boolean indicating whether this object is a NavigationPointLite object or
// a NavigationPoint object (this keeps us from having to do a IsA() or Cast<> on
// this object at run-time which can be a performance problem).
var bool bIsNavigationPointLite;
var bool bIsNavigationPoint;

var const array<ReachSpec> PathList; //index of reachspecs (used by C++ Navigation code)
var const ActorLite nextNavigationPoint;


defaultproperties
{
}
