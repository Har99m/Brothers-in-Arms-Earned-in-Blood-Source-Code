class Perception extends gbxMessage
	abstract
	transient;


function AffectMind( Mind aMind )
{
	// Override Me.
}

function AffectUnit( Unit aUnit, float assumedDistanceFromUnit )
{
	// Override Me.
}

function AffectTank( TankController TC )
{
	// Override Me.
}


defaultproperties
{
	bUseSenderLocation=true
	bBroadcastRadially=true
	BroadcastRadius=1024
	bDupable=true
	DupeRadius=512
	DupeTime=3
}
