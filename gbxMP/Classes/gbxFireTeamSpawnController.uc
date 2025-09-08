//=============================================================================
// gbxFireTeamSpawnController: Controls the spawning of player fire teams in mp matches.
//=============================================================================
class gbxFireTeamSpawnController extends gbxBaseFireTeamSpawnController;

var() Name HeadsUpAssaultTeam;
var() Name HeadsUpBaseOfFireTeam;

var() Name PairedAssaultTeam;
var() Name PairedBaseOfFireTeam;

var() Name AdvantagedAssaultTeam;
var() Name AdvantagedBaseOfFireTeam;

var() Name UnderdogAssaultTeam;
var() Name UnderdogBaseOfFireTeam;

function Name GetAppropriateFireTeamName(EUnitType UnitType)
{
	local Name result;
	local int teamSize, opponentSize;
	local WargameMultiplayer mpgi;

	mpgi = WargameMultiplayer(Level.Game);
	result = 'None';

	if (PlayerTeam == TEAM_US)
	{
		teamSize = mpgi.GetTeam(TEAM_US).Size;
		opponentSize = mpgi.GetTeam(TEAM_German).Size;
	}
	else
	{
		teamSize = mpgi.GetTeam(TEAM_German).Size;
		opponentSize = mpgi.GetTeam(TEAM_US).Size;
	}

	if (teamSize == 1 && (opponentSize == 1 || opponentSize == 0) ) // This hack is included for 1 player games, to allow testing
	{
		if (UnitType == UnitType_Assault)
		{
			result = HeadsUpAssaultTeam;
		}
		else if (UnitType == UnitType_Base)
		{
			result = HeadsUpBaseOfFireTeam;
		}
	}
	else if (teamSize == 2 && opponentSize == 2)
	{
		if (UnitType == UnitType_Assault)
		{
			result = PairedAssaultTeam;
		}
		else if (UnitType == UnitType_Base)
		{
			result = PairedBaseOfFireTeam;
		}
	}
	else if (teamSize == 2 && opponentSize == 1)
	{
		if (UnitType == UnitType_Assault)
		{
			result = AdvantagedAssaultTeam;
		}
		else if (UnitType == UnitType_Base)
		{
			result = AdvantagedBaseOfFireTeam;
		}
	}
	else if (teamSize == 1 && opponentSize == 2)
	{
		if (UnitType == UnitType_Assault)
		{
			result = UnderdogAssaultTeam;
		}
		else if (UnitType == UnitType_Base)
		{
			result = UnderdogBaseOfFireTeam;
		}
	}

	return result;
}

function TriggerTeamForMemoryReport()
{
	if (PairedAssaultTeam != 'None')
	{
		TriggerEvent(PairedAssaultTeam, self, None);
	}
	
	if (PairedBaseOfFireTeam != 'None')
	{
		TriggerEvent(PairedBaseOfFireTeam, self, None);
	}
}

function bool IsPlayerUnderdog(ETeamIdentifier Team)
{
	local WargameMultiplayer wgmp;
	local bool result;

	wgmp = WargameMultiplayer(Level.Game);

	if (wgmp != None)
	{
		result = wgmp.IsPlayerUnderdog(Team);
	}
	else
	{
		result = false;
	}

	return result;
}

defaultproperties
{
}
