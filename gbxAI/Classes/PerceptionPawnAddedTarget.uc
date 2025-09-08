class PerceptionPawnAddedTarget extends Perception;



var() gbxPawn Target;

function AffectMind( Mind aMind )
{
	local Mind mindSender;

	if (aMind == None)
		return;

	if ( Sender.IsA( 'Pawn' ) )
		mindSender = Mind( Pawn( Sender ).Controller );
	else if ( Sender.IsA( 'Mind' ) )
		mindSender = Mind( Sender );

	if (mindSender == None)
		return;

	if( Target != None && aMind.Pawn != None && aMind != mindSender && aMind.Pawn.SameTeamAs( mindSender.Pawn ))
	{
		// Minds add their friends' targets.
		aMind.AddTarget( Target );
	}
}

event bool ActorWasDeleted( Actor anActor )
{
	Super.ActorWasDeleted( anActor );
	if (Target == anActor)
	{
		Target = None;
	}
	return false;
}

defaultproperties
{
	bUseSenderLocation=true

	bBroadcastLOSBlocked=false
	bBroadcastRadially=true
	BroadcastRadius=2000	// was 6000 for a long time.

	DupeRadius=1024
	DupeTime=2
}
