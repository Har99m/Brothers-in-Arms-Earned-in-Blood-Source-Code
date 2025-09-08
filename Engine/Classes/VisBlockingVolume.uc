//=============================================================================
// VisBlockingVolume:  a bounding volume
// used to block visibility for AI Pawns
//=============================================================================

class VisBlockingVolume extends Volume
	native;

var() float NoVisBlockDistance;  // don't block visibility if start of trace is less than this distance away

defaultproperties
{
	bVisBlockingVolume=true
	bCollideActors=true
	bBlockZeroExtentTraces=false
	bBlockNonZeroExtentTraces=false
	NoVisBlockDistance=2000.0
}
