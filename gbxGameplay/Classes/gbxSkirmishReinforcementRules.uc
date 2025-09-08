// Class that defines reinforcement rules on a per-map basis in skirmish mode.
// PSV 4/12/2005
class gbxSkirmishReinforcementRules extends gbxReinforcementRules
	placeable;

// Properties
// The reinforcement rules are defined for each team in each of the following situations:
// Solo - playing with yourself (pervert!)
// Coop - playing with a homie

var(Reinforcements) int Solo;
var(Reinforcements) int Coop;

// Internal State

function int GetReinforcementsForTeam(ETeamIdentifier TeamID, int USTeamSize, int DETeamSize)
{
	local int result;

	result = 0;

	if (USTeamSize == 1)
	{
		result = Solo;
	}
	else if (USTeamSize == 2)
	{
		result = Coop;
	}

	return result;
}

defaultproperties
{
	Solo = 1
	Coop = 1
}