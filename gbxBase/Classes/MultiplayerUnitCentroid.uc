//=============================================================================
// MultiplayerUnitCentroid.
//=============================================================================
class MultiplayerUnitCentroid extends MultiplayerUnit
	placeable;

//---------------------------------------------------------
//     CalculateUnitCentroid
//---------------------------------------------------------

simulated function int CalculateUnitCentroid()
{
	local int totalWeight;

	totalWeight = Super.CalculateUnitCentroid();

	if( totalWeight > 0 )
		Self.SetLocation( UnitCentroid );

	return totalWeight;
}

defaultproperties
{
    bCanTeleport=True
    bBlockNonZeroExtentTraces=True
    bCollideActors=True
    CollisionHeight=1.0
    CollisionRadius=1.0
}
