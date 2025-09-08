// Base class that defines reinforcement rules on a per-map basis.
// PSV 4/12/2005
class gbxReinforcementRules extends Info
	abstract;

function int GetReinforcementsForTeam(ETeamIdentifier TeamID, int USTeamSize, int DETeamSize)
{
	return 0;
}

defaultproperties
{
}