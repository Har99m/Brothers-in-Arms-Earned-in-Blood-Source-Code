class PerceptionIncreasedAttackLevel extends Perception;



var() Pawn Attacker;
var float AttackLevel;

function SetAttackLevel( float newAttackLevel )
{
	AttackLevel = newAttackLevel;
}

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

	if( Attacker != None && aMind.Pawn != None && aMind != Sender && aMind.Pawn.SameTeamAs( mindSender.Pawn ))
	{
		aMind.MatchFriendsAttackLevel( mindSender, Attacker, AttackLevel );
	}
}

event bool ActorWasDeleted( Actor anActor )
{
	Super.ActorWasDeleted( anActor );
	if (Attacker == anActor)
	{
		Attacker = None;
	}
	return false;
}

defaultproperties
{
	bUseSenderLocation=true

	bBroadcastLOSBlocked=false
	bBroadcastRadially=true
	BroadcastRadius=2048

	DupeRadius=1024
	DupeTime=1
}
