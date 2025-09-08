//=============================================================================
// TankCornerPoint
//
// CornerPoint nodes spawned around tanks that move when the tank moves
//=============================================================================

class TankCornerPoint extends CornerPoint
	native;


native function SetCoverBits(byte low, byte crouched, byte standing);


defaultproperties
{
	bStatic=false  // can't be static and must be deletable for tank cover nodes to work
	bNoDelete=false
}
