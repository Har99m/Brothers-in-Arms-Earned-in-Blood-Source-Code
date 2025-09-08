// Defines reinforcement rules on a per-map basis.
// Created 2004-09-14 JWS
class gbxMPReinforcementRules extends gbxReinforcementRules
	placeable;

// Properties
// The reinforcement rules are defined for each team in each of the following situations:
// Heads up (1v1)
// Paired (2v2)
// Advantaged (2v1)
// Underdog (1v2)

var(Reinforcements) int HeadsUpUS;
var(Reinforcements) int HeadsUpDE;
var(Reinforcements) int PairedUS;
var(Reinforcements) int PairedDE;
var(Reinforcements) int AdvantagedUS;
var(Reinforcements) int AdvantagedDE;
var(Reinforcements) int UnderdogUS;
var(Reinforcements) int UnderdogDE;

// Internal State

function int GetReinforcementsForTeam(ETeamIdentifier TeamID, int USTeamSize, int DETeamSize)
{
	local int result;

	result = 0;

	if (USTeamSize == 1 && DETeamSize == 1)
	{
		if (TeamID == TEAM_US)
		{
			result = HeadsUpUS;
		}
		else if (TeamID == TEAM_German)
		{
			result = HeadsUpDE;
		}
	}
	else if (USTeamSize == 2 && DETeamSize == 2)
	{
		if (TeamID == TEAM_US)
		{
			result = PairedUS;
		}
		else if (TeamID == TEAM_German)
		{
			result = PairedDE;
		}
	}
	else if (USTeamSize == 2 && DETeamSize == 1)
	{
		if (TeamID == TEAM_US)
		{
			result = AdvantagedUS;
		}
		else if (TeamID == TEAM_German)
		{
			result = UnderdogDE;
		}
	}
	else if (USTeamSize == 1 && DETeamSize == 2)
	{
		if (TeamID == TEAM_US)
		{
			result = UnderdogUS;
		}
		else if (TeamID == TEAM_German)
		{
			result = AdvantagedDE;
		}
	}
	else if ( (USTeamSize == 1 && DETeamSize == 0) || (USTeamSize == 0 && DETeamSize == 1) )
	{
		// This case is only supported for debugging purposes...1vs0 is not allowed in the shipping product
		result = 8;
	}

	return result;
}

defaultproperties
{
	HeadsUPUS = 8;
	HeadsUPDE = 8;
	PairedUS = 4;
	PairedDE = 4;
	AdvantagedUS = 4;
	AdvantagedDE = 4;
	UnderdogUS = 10;
	UnderdogDE = 10;
}