class PerceptionOrderMove extends Perception;



var() edfindable Actor aDestination;
var() Vector vDestination;		// This is used if aDestination == None.

function AffectMind( Mind aMind )
{
	local vector dest;

	if( aDestination != None )
	{
		dest = aDestination.Location;
	}
	else
	{
		dest = vDestination;
	}
	aMind.SetAssignedDestination( dest );
}

event bool ActorWasDeleted( Actor anActor )
{
	Super.ActorWasDeleted( anActor );
	if (aDestination == anActor)
	{
		aDestination = None;
	}
	return false;
}

defaultproperties
{
	bBroadcastLOSBlocked=false
	bBroadcastRadially=false

	bDupable=false
}
