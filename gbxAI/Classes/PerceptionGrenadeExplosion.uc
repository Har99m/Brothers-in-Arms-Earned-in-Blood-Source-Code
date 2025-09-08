/////////////////////////////////////////////////////////////////////////
/// PerceptionGrenadeExplosion
///
/// Used by grenades to notify all pawns in the area about the explosion
/////////////////////////////////////////////////////////////////////////
class PerceptionGrenadeExplosion extends Perception;


function AffectMind( Mind aMind ) {}

function AffectUnit( Unit aUnit, float assumedDistanceFromUnit )
{
	local float Normalized, Temp;

	// Scale the suppression based on the distance of the explosion from the target.
	// At 600 units or closer, do full suppression.  From 600 to 1000 units, scale gradually down.
	Temp = ( assumedDistanceFromUnit - 600.0 ) / ( 1000.0 - 600.0 );
	Normalized = 1.0 - FClamp( Temp, 0.0, 1.0 );
	aUnit.DoGradedSuppressionGrenade( Normalized * 1.5f );
}

function AffectTank( TankController TC )
{
	if ( TC.Pawn != Sender )
	{
		TC.SeeExplosion( Instigator );
	}
}


defaultproperties
{
	bBroadcastLOSBlocked = false;
}
