class PerceptionImpact extends Perception;



var() float ImpactSeverity;

function AffectMind( Mind aMind )
{
	if( aMind.Pawn != Sender )	// If I didn't shoot the bullet...
	{
		aMind.SeeImpact( Pawn( Sender ), ImpactSeverity * ( NumDupes + 1 ), VSize( aMind.Pawn.Location - GetLocation() ));
	}
}

function AffectUnit( Unit aUnit, float assumedDistanceFromUnit )
{
	if( aUnit != None )
	{
		UnitControllerAI( aUnit.MyUnitController ).MemberSawImpact( Pawn( Sender ), assumedDistanceFromUnit, ImpactSeverity );
	}
}

defaultproperties
{
	bHasLocation=true
	bUseSenderLocation=false
	BroadcastRadius=1000	// was 1400 for a long time
	DupeRadius=700
	DupeTime=2

	ImpactSeverity=1.0
}
