class PerceptionPawnDied extends Perception;


var() Pawn PawnDied;
var() Pawn Killer;  // Pawn who killed me


function AffectMind( Mind aMind )
{
	if( aMind.Pawn != PawnDied && aMind.Pawn != Sender )
	{
		aMind.SeePawnDied( PawnDied );
	}
}

function AffectUnit( Unit aUnit, float assumedDistanceFromUnit )
{
	if( aUnit != None )
	{
		UnitControllerAI( aUnit.MyUnitController ).MemberSawPawnDie( PawnDied );
	}
}

function AffectTank( TankController TC )
{
	if( TC.Pawn != PawnDied && TC.Pawn != Sender )
	{
		TC.SeePawnKilled( PawnDied, Killer );
	}
}

event bool ActorWasDeleted( Actor anActor )
{
	Super.ActorWasDeleted( anActor );
	
	if (PawnDied == anActor)
	{
		PawnDied = None;
	}
	if (Killer == anActor)
	{
		Killer = None;
	}
	return false;
}

defaultproperties
{
	bBroadcastLOSBlocked=false
	bBroadcastRadially=true

	BroadcastRadius=2048
	DupeRadius=400
	DupeTime=2
}
