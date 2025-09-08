//=============================================================================
// gbxInspectorUnitMP
// Displays the pawn inspectors for members of this unit
//=============================================================================
class gbxInspectorUnitMP extends gbxInspectorUnit;

static function bool ShouldDrawInspectorForTeam(PlayerController owner, ETeamIdentifier team)
{
	local bool rslt;

	rslt = false;
	if ( (owner != None) && (Owner.Pawn != None) )
	{
		if (Owner.Pawn.PawnTeam == team)
		{
			rslt = true;
		}
	}

	return rslt;
}