class PerceptionPawnHit extends Perception;



var() Pawn PawnHit;
var bool bWarningShot;

function AffectMind( Mind aMind )
{
	if( aMind.Pawn != PawnHit && aMind.Pawn != Sender )
	{
		if ( bWarningShot && PawnHit.IsHumanControlled() )
		{
			aMind.SeePlayerWarningShot( PawnHit );
		}
		else
		{
		aMind.SeePawnHit( PawnHit );
	}
}
}

function AffectUnit( Unit aUnit, float assumedDistanceFromUnit )
{
	if( !bWarningShot && aUnit != None )
	{
		UnitControllerAI( aUnit.MyUnitController ).MemberSawPawnHit( PawnHit );
	}
}

event bool ActorWasDeleted( Actor anActor )
{
	Super.ActorWasDeleted( anActor );
	
	if (PawnHit == anActor)
	{
		PawnHit = None;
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
