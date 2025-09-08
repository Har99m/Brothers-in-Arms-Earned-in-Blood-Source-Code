class PerceptionTankShellExplosion extends Perception;


function AffectMind( Mind aMind ) {}

function AffectUnit( Unit aUnit, float assumedDistanceFromUnit )
{
	local float Normalized, Temp;

	// Scale the suppression based on the distance of the explosion from the target.
	// At 1024 units or closer, do full (1.0) suppression.  From 1024 to 2000 units, scale gradually down from 1.0 to 0.0.
	Temp = ( assumedDistanceFromUnit - 1024.0 ) / ( 2000.0 - 1024.0 );
	Normalized = 1.0 - FClamp( Temp, 0.0, 1.0 );
	aUnit.DoGradedSuppressionGrenade( Normalized * 5.0 );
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
	BroadcastRadius=2000
}