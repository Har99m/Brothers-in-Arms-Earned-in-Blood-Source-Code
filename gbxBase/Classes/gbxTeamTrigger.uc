//=============================================================================
// gbxTeamTrigger.
//=============================================================================

class gbxTeamTrigger extends gbxTrigger
	placeable;

var() ETeamIdentifier m_TriggerTeam;

function bool IsRelevant(actor Other)
{
	local Pawn p;
	p = Pawn(other);

	if (Super.IsRelevant(Other) && p != None)
	{
		Log(self $ " gbxTeamTrigger::Trigger() touched by " $ p $ " on team " $ p.PawnTeam );

		if ( p.PawnTeam == m_TriggerTeam )
			return TRUE;
	}
	else
	{
		return FALSE;
	}
}