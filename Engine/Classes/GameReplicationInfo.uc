//=============================================================================
// GameReplicationInfo.
//=============================================================================
class GameReplicationInfo extends ReplicationInfo
	native nativereplication;


// Which game info class is currently running?
enum EGameType
{
	GT_SINGLEPLAYER,
	GT_MULTIPLAYER,
	GT_SKIRMISH
};

var string GameName;						// Assigned by GameInfo.
var string GameClass;						// Assigned by GameInfo.
var string mutators;                        //Assigned by GameInfo JER
var bool bTeamGame;							// Assigned by GameInfo.
var EGameType GameType;						// Assigned by GameInfo.
var bool bStopCountDown;
var bool bAllowTextChat;

//SDJ 04/12/2004: From UC.
var bool bJoinable;                         // gam -- joinable by anybody
var bool bInvitable;                        // gam -- joinable by invite

var bool bMatchHasBegun;
var bool bTeamSymbolsUpdated;

var int LobbyCountdownTime;

// skirmish lobby setting replication
var int Skirmish_Team;
var int Skirmish_Mode;
var int Skirmish_Skill;
var int Skirmish_Skills[3];
var string Skirmish_Mission;
var int Skirmish_ToDSkills[2];

var int  RemainingTime, ElapsedTime, RemainingMinute;
var float SecondCount;
var int GoalScore;
var int TimeLimit;
var int MaxLives;
var int MaxPlayers;							// CEK: need to replicate this for the lobby
var int FinalScore;							// holds -1 if final scores have not yet been updated, otherwise gametype specific "score" value
var int TotalKills;

var TeamInfo Teams[2];

var() globalconfig string ServerName;		// Name of the server, i.e.: Bob's Server.
var() globalconfig string ShortName;		// Abbreviated name of server, i.e.: B's Serv (stupid example)
var() globalconfig string AdminName;		// Name of the server admin.
var() globalconfig string AdminEmail;		// Email address of the server admin.
var() globalconfig int	  ServerRegion;		// Region of the game server.

var() globalconfig string MOTDLine1;		// Message
var() globalconfig string MOTDLine2;		// Of
var() globalconfig string MOTDLine3;		// The
var() globalconfig string MOTDLine4;		// Day

var Actor Winner;			// set by gameinfo when game ends
var byte WinningTeam;		// this is lame, but it helps to solve Bug 9280
var string WinReason;		// GEARBOX - set by the gameinfo when the game ends 2003-06-22 JWS
var string NextMapName;		// GEARBOX - set by the debriefing screen when game ends 2004-06-22 JWS

var() array<PlayerReplicationInfo> PRIArray;
var() array<UnitReplicationInfo> URIArray;

var vector FlagPos;	// replicated 2D position of one object

enum ECarriedObjectState
{
    COS_Home,
    COS_HeldFriendly,
    COS_HeldEnemy,
    COS_Down,
};
var ECarriedObjectState CarriedObjectState[2];

// stats
var int MatchID;

replication
{
	reliable if ( bNetDirty && (Role == ROLE_Authority) )
		RemainingMinute, bStopCountDown, Winner, WinningTeam, WinReason, NextMapName, Teams, LobbyCountdownTime,
		FlagPos, CarriedObjectState, bMatchHasBegun, MatchID, bInvitable, bJoinable,
		Skirmish_Team, Skirmish_Mode, Skirmish_Skill, Skirmish_Skills, Skirmish_Mission,
		GameType, Skirmish_ToDSkills, FinalScore, TotalKills;

	reliable if ( bNetInitial && (Role==ROLE_Authority) )
		GameName, GameClass, bTeamGame,
		RemainingTime, ElapsedTime,MOTDLine1, MOTDLine2,
		MOTDLine3, MOTDLine4, ServerName, ShortName, AdminName,
		AdminEmail, ServerRegion, GoalScore, MaxLives, TimeLimit, MaxPlayers, bAllowTextChat, mutators; //JER
}

simulated function SetCarriedObjectState(int Team, name NewState)
{
	switch( NewState )
	{
		case 'Down':
			CarriedObjectState[Team] = COS_Down;
			break;
		case 'HeldEnemy ':
			CarriedObjectState[Team] = COS_HeldEnemy;
			break;
		case 'Home ':
			CarriedObjectState[Team] = COS_Home;
			break;
		case 'HeldFriendly ':
			CarriedObjectState[Team] = COS_HeldFriendly;
			break;
	}
}

simulated function name GetCarriedObjectState(int Team)
{
	switch( CarriedObjectState[Team] )
	{
		case COS_Down:
			return 'Down';
		case COS_HeldEnemy:
			return 'HeldEnemy';
		case COS_Home:
			return 'Home';
		case COS_HeldFriendly:
			return 'HeldFriendly';
	}
	return '';
}

simulated function PostNetBeginPlay()
{
	local PlayerReplicationInfo PRI;
	local UnitReplicationInfo URI;

	ForEach DynamicActors(class'PlayerReplicationInfo',PRI)
	{
		AddPRI(PRI);
	}

	ForEach DynamicActors(class'UnitReplicationInfo',URI)
	{
		AddURI(URI);
	}

	if ( Level.NetMode == NM_Client )
		TeamSymbolNotify();
}

simulated function TeamSymbolNotify()
{
	local Actor A;

	if ( (Teams[0] == None) || (Teams[1] == None)
		|| (Teams[0].TeamIcon == None) || (Teams[1].TeamIcon == None) )
		return;
	bTeamSymbolsUpdated = true;
	ForEach AllActors(class'Actor', A)
		A.SetGRI(self);
}

simulated function PostBeginPlay()
{
	if( Level.NetMode == NM_Client )
	{
		// clear variables so we don't display our own values if the server has them left blank
		ServerName = "";
		AdminName = "";
		AdminEmail = "";
		MOTDLine1 = "";
		MOTDLine2 = "";
		MOTDLine3 = "";
		MOTDLine4 = "";
	}

	SecondCount = Level.TimeSeconds;
	SetTimer(1, true);
}

/* Reset()
reset actor to initial state - used when restarting level without reloading.
*/
function Reset()
{
	Super.Reset();
	Winner = None;
	WinningTeam = 0;
}

simulated function Timer()
{
	if ( Level.NetMode == NM_Client )
	{
		if (Level.TimeSeconds - SecondCount >= Level.TimeDilation)
		{
			ElapsedTime++;
			if ( RemainingMinute != 0 )
			{
				RemainingTime = RemainingMinute;
				RemainingMinute = 0;
			}
			if ( (RemainingTime > 0) && !bStopCountDown )
				RemainingTime--;
			SecondCount += Level.TimeDilation;
		}
		if ( !bTeamSymbolsUpdated )
			TeamSymbolNotify();
	}
}

simulated function AddPRI(PlayerReplicationInfo PRI)
{
    PRIArray[PRIArray.Length] = PRI;
}

simulated function RemovePRI(PlayerReplicationInfo PRI)
{
    local int i;

    for (i=0; i<PRIArray.Length; i++)
    {
        if (PRIArray[i] == PRI)
            break;
    }

    if (i == PRIArray.Length)
    {
        log("GameReplicationInfo::RemovePRI() pri="$PRI$" not found.", 'Error');
        return;
    }

    PRIArray.Remove(i,1);
	}

simulated function GetPRIArray(out array<PlayerReplicationInfo> pris)
{
    local int i;
    local int num;

    pris.Remove(0, pris.Length);
    for (i=0; i<PRIArray.Length; i++)
    {
        if (PRIArray[i] != None)
            pris[num++] = PRIArray[i];
    }
}

simulated function AddURI(UnitReplicationInfo URI)
{
    URIArray[URIArray.Length] = URI;
}

simulated function RemoveURI(UnitReplicationInfo URI)
{
    local int i;

    for (i=0; i<URIArray.Length; i++)
    {
        if (URIArray[i] == URI)
            break;
    }

    if (i == URIArray.Length)
    {
        log("GameReplicationInfo::RemoveURI() URI="$URI$" not found.", 'Error');
        return;
    }

    URIArray.Remove(i,1);
}

simulated function GetURIArray(out array<UnitReplicationInfo> URIs)
{
    local int i;
    local int num;

    URIs.Remove(0, URIs.Length);
    for (i=0; i<URIArray.Length; i++)
    {
        if (URIArray[i] != None)
            URIs[num++] = URIArray[i];
    }
}

defaultproperties
{
	CarriedObjectState[0]=FLAG_Home
	CarriedObjectState[1]=FLAG_Home
	bStopCountDown=true
	RemoteRole=ROLE_SimulatedProxy
	bAlwaysRelevant=True
	ServerName="Another Server"
	ShortName="Server"
	MOTDLine1=""
	MOTDLine2=""
	MOTDLine3=""
	MOTDLine4=""

	LobbyCountdownTime=-1
	FinalScore=-1
	TotalKills=0

	bNetNotify=true
	GameType=GT_SINGLEPLAYER
}
