class PerceptionOpBurst extends Perception;


function AffectMind( Mind aMind )
{
	if( aMind.Pawn != Sender )	// If I didn't send the message...
	{
		aMind.NotifyDoingOpBurst();
	}
}

function AffectUnit( Unit aUnit, float assumedDistanceFromUnit )
{	
}

defaultproperties
{
	bBroadcastLOSBlocked=false
	bBroadcastRadially=true

	BroadcastRadius=2048
	DupeRadius=2048

	bDupable=true
	DupeTime=2
}
