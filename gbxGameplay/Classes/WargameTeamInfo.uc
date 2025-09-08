//=============================================================================
// WargameTeamInfo.
// includes list of bots on team for multiplayer games
//
//=============================================================================

class WargameTeamInfo extends TeamInfo
	placeable;



var() WargameRosterEntry DefaultRosterEntry;
var() export editinline array<WargameRosterEntry> Roster;
var() class<gbxPawn> AllowedTeamMembers[32];
var() byte TeamAlliance;
var int DesiredTeamSize;
var Color HudTeamColor;
var string TeamSymbolName;
var class<TeamInfo> TeamToGetNameFrom;

var array<string> RosterNames;  // promoted from Team/DM rosters

replication
{
	reliable if (bNetDirty && Role == ROLE_Authority)
		TeamToGetNameFrom;
}

/* Reset()
reset actor to initial state - used when restarting level without reloading.
*/
function Reset()
{
	Super.Reset();
	if ( !WargameMPGameInfo(Level.Game).bTeamScoreRounds )
		Score = 0;
}

function int OverrideInitialBots(int N, WargameTeamInfo T)
{
	return N;
}

function bool AllBotsSpawned()
{
	return false;
}

function Initialize(int TeamBots);

simulated function class<Pawn> NextLoadOut(class<Pawn> CurrentLoadout)
{
	local int i;
	local class<Pawn> Result;

	Result = AllowedTeamMembers[0];

	for ( i=0; i<ArrayCount(AllowedTeamMembers) - 1; i++ )
	{
		if ( AllowedTeamMembers[i] == CurrentLoadout )
		{
			if ( AllowedTeamMembers[i+1] != None )
				Result = AllowedTeamMembers[i+1];
			break;
		}
		else if ( AllowedTeamMembers[i] == None )
			break;
	}

	return Result;
}

function bool NeedsBotMoreThan(WargameTeamInfo T)
{
	return ( (DesiredTeamSize - Size) > (T.DesiredTeamSize - T.Size) );
}

function WargameRosterEntry ChooseBotClass(optional string botName)
{
    if (botName == "")
        return GetNextBot();

    return GetNamedBot(botName);
}

function WargameRosterEntry GetRandomPlayer();

function bool AlreadyExistsEntry(string CharacterName, bool bNoRecursion)
{
	return false;
}

function AddRandomPlayer()
{
	local int j;

	j = Roster.Length;
	Roster.Length = Roster.Length + 1;
	Roster[j] = GetRandomPlayer();
	Roster[j].PrecacheRosterFor(self);
}

function AddNamedBot(string BotName)
{
	local int j;

	j = Roster.Length;
	Roster.Length = Roster.Length + 1;
	Roster[j] = GetNamedBot(BotName);
	Roster[j].PrecacheRosterFor(self);
}

function WargameRosterEntry GetNextBot()
{
	local int i;

	for ( i=0; i<Roster.Length; i++ )
		if ( !Roster[i].bTaken )
		{
			Roster[i].bTaken = true;
			return Roster[i];
		}
	i = Roster.Length;
	Roster.Length = Roster.Length + 1;
	Roster[i] = GetRandomPlayer();
	Roster[i].bTaken = true;
	return Roster[i];
}

function WargameRosterEntry GetNamedBot(string botName)
{
    return GetNextBot();
}

function bool AddToTeam( Controller Other, optional int desiredTeamId )
{
	local bool bResult;

	bResult = Super.AddToTeam(Other, desiredTeamId);

	//SDJ 03/11/2004: Ignore this for now.
	//if ( bResult && (Other.PawnClass != None) && !BelongsOnTeam(Other.PawnClass) )
	//	Other.PawnClass = DefaultPlayerClass;

	return bResult;
}

/* BelongsOnTeam()
returns true if PawnClass is allowed to be on this team
*/
function bool BelongsOnTeam(class<Pawn> PawnClass)
{
	local int i;

	for ( i=0; i<ArrayCount(AllowedTeamMembers); i++ )
		if ( PawnClass == AllowedTeamMembers[i] )
			return true;

	return false;
}

simulated function string GetHumanReadableName()
{
	if ( TeamToGetNameFrom != None)
		return TeamToGetNameFrom.default.TeamName;
	else
		return Super.GetHumanReadableName();
}

defaultproperties
{
	HudTeamColor=(R=255,G=255,B=255,A=255)
	DesiredTeamSize=8
}
