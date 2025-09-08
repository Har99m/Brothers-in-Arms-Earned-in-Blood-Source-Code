// GEARBOX 2004-10-06 JWS created
//
// base class of the secondary victory conditions for MP missions.
// These victory conditions specify the rules for the secondary objectives, and
// can be paused (meaning they can be turned on and off) when primary objectives
// deem it necessary.
class gbxSecondaryVictoryCondition extends gbxVictoryCondition
	abstract;

var private gbxPrimaryVictoryCondition PausedBy;

// Can't use states for this stuff because the derived classes make use of states and that conflicts with this
function bool Pause(gbxPrimaryVictoryCondition pauser)
{
	local bool result;

	assert(pauser != None);

	if (PausedBy == None)
	{
		Log(self $ " Victory Condition has been paused by " $ pauser, 'JWS');

		PausedBy = pauser;

		result = true;
	}
	else
	{
		result = false;
	}

	return result;
}

function bool UnPause(gbxPrimaryVictoryCondition unpauser)
{
	local bool result;

	assert(unpauser != None);

	if (PausedBy == unpauser)
	{
		Log(self $ " Victory Condition has been UNpaused by " $ unpauser, 'JWS');

		PausedBy = None;

		result = true;
	}
	else
	{
		result = false;
	}

	return result;
}

function bool CheckForVictory(out ETeamIdentifier WinningTeam, out int reason)
{
	//Log( " gbxSecondaryVictoryCondition::CheckForVictory()", 'MP' );
	if (PausedBy == None)
	{
		return Super.CheckForVictory(WinningTeam, reason);
	}
	else
	{
		return false;
	}
}