//=============================================================================
// PlayerReplicationInfo.
//=============================================================================
class PlayerReplicationInfo extends ReplicationInfo
	native nativereplication;



var float				Score;			// Player's current score.
var float				Deaths;			// Number of player's deaths.
var CarriedObject		HasFlag;
var int					Ping;				// packet loss packed into this property as well
var Volume				PlayerVolume;
var ZoneInfo            PlayerZone;
var int					NumLives;

var string				PlayerName;		// Player name, or blank if none.
var string				OldName, PreviousName;		// Temporary value.
var int					PlayerID;		// Unique id number.
var TeamInfo			Team;			// Player Team
var int					TeamID;			// Player position in team.
var class<VoicePack>	VoiceType;
var bool				bAdmin;				// Player logged in as Administrator
var bool				bIsFemale;
var bool				bIsSpectator;
var bool				bOnlySpectator;
var bool				bWaitingPlayer;
var bool				bReadyToPlay;
var bool				bOutOfLives;
var bool				bBot;
var bool				bWelcomed;			// set after welcome message broadcast (not replicated)
var bool				bReceivedPing;
var bool				bHasFlag;

// GBX:CEK: 5/17/2004 - Lobby functionality
var bool				bLobbyAttached;		// handles ready in skirmish
var int					LobbyPlayerSlot;	// also handles role choice in skirmish
var int					LobbyClientNum;
var int					SkirmishToDLevel[2];// continue level for Skirmish:tour of duty mode. (US/DE)

var int WavesScore;							// Holds the number of defense waves someone has cleared.

// Time elapsed.
var int					StartTime;

var localized String	StringDead;
var localized String    StringSpectating;
var localized String	StringUnknown;
var localized String	StringGuest;

var String              UbicomName;

// gam --- needed for XLive players list
var String xuid;
var String Gamertag;
var bool bIsGuest;
var bool bHasVoice;
var bool bVoiceBanned;
var bool bHasCommunicator;
var int VoiceChatterHandle;
var int Skill;
// --- gam

// jij ---
var int VoiceChannel;
// --- jij

// added 2004-10-13 JWS
var UnitReplicationInfo	Unit;

var int					GoalsScored;		// not replicated - used on server side only
var int					Kills;				// not replicated

replication
{
	// Things the server should send to the client.
	reliable if ( bNetDirty && (Role == Role_Authority) )
		Score, Deaths, bHasFlag, PlayerVolume, PlayerZone,
		PlayerName, Team, TeamID, VoiceType, bIsFemale, bAdmin,
		bIsSpectator, bOnlySpectator, bWaitingPlayer, bReadyToPlay,
		bOutOfLives, 
		xuid, Gamertag, bIsGuest, bHasVoice, bVoiceBanned, bHasCommunicator, Skill, VoiceChannel, VoiceChatterHandle, // gam, jij
		bLobbyAttached, LobbyPlayerSlot, LobbyClientNum, NumLives, Unit, SkirmishToDLevel, WavesScore;

	reliable if ( bNetDirty && (!bNetOwner || bDemoRecording) && (Role == Role_Authority) )
		Ping;
	reliable if ( bNetInitial && (Role == Role_Authority) )
		StartTime, bBot;
        
    reliable if ( Role == Role_Authority )
        UbicomName;

	// GBX:CEK: 5/17/2004 - Lobby functionality
	reliable if (Role < Role_Authority)
		SetLobbyPlayerSlot, SetLobbyAttached, SetSkirmishToDLevel;
}

function PostBeginPlay()
{
	if ( Role < ROLE_Authority )
		return;
    if (AIController(Owner) != None)
        bBot = true;
	StartTime = Level.Game.GameReplicationInfo.ElapsedTime;
	Timer();
	SetTimer(1.5 + FRand(), true);
}

simulated function PostNetBeginPlay()
{
	local GameReplicationInfo GRI;

	ForEach DynamicActors(class'GameReplicationInfo',GRI)
	{
		GRI.AddPRI(self);
		break;
	}
}

simulated function Destroyed()
{
	local GameReplicationInfo GRI;

	ForEach DynamicActors(class'GameReplicationInfo',GRI)
        GRI.RemovePRI(self);

	SetOwner(None);  // prevent references to/in destroyed objects

    super.Destroyed();
}

/* Reset()
reset actor to initial state - used when restarting level without reloading.
*/
function Reset()
{
	Super.Reset();
	Score = 0;
	Deaths = 0;
	SetFlag(None);
	bReadyToPlay = false;
	NumLives = 0;
	bOutOfLives = false;
}

function SetFlag(CarriedObject NewFlag)
{
	HasFlag = NewFlag;
	bHasFlag = (HasFlag != None);
}

simulated function string GetHumanReadableName()
{
	if (!bBot && (Level.AuthMode == AM_Live))
	{
		if (bIsGuest)
			return StringGuest @ Gamertag;
		else
			return Gamertag;
	}

	return PlayerName;
}

simulated function string GetLocationName()
{
    if( ( PlayerVolume == None ) && ( PlayerZone == None ) )
    {
    	if ( (Owner != None) && Controller(Owner).IsInState('Dead') )
        	return StringDead;
        else
        	return StringSpectating;
    }

	if( ( PlayerVolume != None ) && ( PlayerVolume.LocationName != class'Volume'.Default.LocationName ) )
		return PlayerVolume.LocationName;
	else if( PlayerZone != None && ( PlayerZone.LocationName != "" )  )
		return PlayerZone.LocationName;
    else if ( Level.Title != Level.Default.Title )
		return Level.Title;
	else
        return StringUnknown;
}

simulated function material GetPortrait();
event UpdateCharacter();

function UpdatePlayerLocation()
{
    local Volume V, Best;
    local Pawn P;
    local Controller C;

    C = Controller(Owner);

    if( C != None )
        P = C.Pawn;

    if( P == None )
		{
        PlayerVolume = None;
        PlayerZone = None;
        return;
    }

    if ( PlayerZone != P.Region.Zone )
		PlayerZone = P.Region.Zone;

    foreach P.TouchingActors( class'Volume', V )
    {
        if( V.LocationName == "")
            continue;

        if( (Best != None) && (V.LocationPriority <= Best.LocationPriority) )
            continue;

        if( V.Encompasses(P) )
            Best = V;
		}
    if ( PlayerVolume != Best )
		PlayerVolume = Best;
}

/* DisplayDebug()
list important controller attributes on canvas
*/
simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	if ( Team != None )
		Canvas.DrawText("     PlayerName "$PlayerName$" Team "$Team.GetHumanReadableName()$" has flag "$HasFlag);
	else
		Canvas.DrawText("     PlayerName "$PlayerName$" NO Team");
}

event ClientNameChange()
{
    local PlayerController PC;

	ForEach DynamicActors(class'PlayerController', PC)
		PC.ReceiveLocalizedMessage( class'GameMessage', 2, self );
}

function Timer()
{
    local Controller C;

	UpdatePlayerLocation();
	SetTimer(1.5 + FRand(), true);
	if( FRand() < 0.65 )
		return;

	if( !bBot )
	{
	    C = Controller(Owner);
		if ( !bReceivedPing )
			Ping = int(C.ConsoleCommand("GETPING"));
	}
}

function SetPlayerName(string S)
{
	OldName = PlayerName;
	PlayerName = S;
}

function SetWaitingPlayer(bool B)
{
	bIsSpectator = B;
	bWaitingPlayer = B;
}

// amb ---
function int GetPlayerRecordIndex();
// --- amb

// =======================================================================================================================================================
// Lobby functionality
// =======================================================================================================================================================
function int GetLobbyTeamCount(int team)
{
	local PlayerReplicationInfo pri;
	local int result;

	result = 0;
	ForEach DynamicActors(class'PlayerReplicationInfo', pri)
	{
		switch(team)
		{
		case ETeamIdentifier.TEAM_None:	// "any team"
			if (pri.bLobbyAttached)
				result++;
			break;

		case ETeamIdentifier.TEAM_US:
			if (pri.IsTeamGerman())
				result++;
			break;

		case ETeamIdentifier.TEAM_German:
			if (pri.IsTeamGerman())
				result++;
			break;
		}
	}

	return result;
}

function bool IsSlotOccupied(int slot)
{
	local PlayerReplicationInfo pri;
	ForEach DynamicActors(class'PlayerReplicationInfo', pri)
	{
		if (pri.bLobbyAttached && (pri.LobbyPlayerSlot == slot))
			return true;
	}

	return false;
}

function SetLobbyPlayerSlot(int newSlot)
{
	if (!bLobbyAttached)
	{
		LobbyPlayerSlot = newSlot;
	}
}

function InitializeTeam(ETeamIdentifier team)
{
	local int count;

	if (team == ETeamIdentifier.TEAM_None)
		team = ETeamIdentifier.TEAM_US;

	// each team has 2 "slots"
	// us = 0,1 german = 2,3
	count = GetLobbyTeamCount(team);

	// determine the slot to use
	if (Level.Game.MaxPlayers > 2)
	{
		// in 2v2, each team has 2 slots
		count = count % 2;
	}
	else
	{
		// in 1v1, each only has a single slot
		count = 0;
	}

	if (team == ETeamIdentifier.TEAM_US)
	{
		SetLobbyPlayerSlot(count);
	}
	else
	{
		SetLobbyPlayerSlot(2 + count);
	}
}

function SetLobbyAttached(bool bAttach)
{
	// see if the slot is open first if we're attaching
	// always allow in skirmish
	if (!bAttach || Level.Game.IsA('WargameSkirmish') || !IsSlotOccupied(LobbyPlayerSlot))
		bLobbyAttached = bAttach;
}

function SetSkirmishToDLevel(int newLevelUS, int newLevelDE)
{
	SkirmishToDLevel[0] = newLevelUS;
	SkirmishToDLevel[1] = newLevelDE;
}

static function ETeamIdentifier GetLobbyTeamChoice(int lobbySlot)
{
	switch(lobbySlot)
	{
	case 0:
	case 1:
		return ETeamIdentifier.TEAM_US;

	case 2:
	case 3:
		return ETeamIdentifier.TEAM_German;
	}

	return ETeamIdentifier.TEAM_None;
}

simulated function bool IsTeamGerman()
{
	return bLobbyAttached && ( GetLobbyTeamChoice(LobbyPlayerSlot) == ETeamIdentifier.TEAM_German );
}

simulated function bool IsTeamUSA()
{
	return bLobbyAttached && ( GetLobbyTeamChoice(LobbyPlayerSlot) == ETeamIdentifier.TEAM_US );
}

simulated function int LobbyGetPlayerTeamRole()
{
	local int teamRole;
	
	teamRole = LobbyPlayerSlot % 2;
	return teamRole;
}

defaultproperties
{
	RemoteRole=ROLE_SimulatedProxy
	bAlwaysRelevant=True
    StringSpectating="Spectating"
    StringUnknown="Unknown"
    StringDead="Dead"
	StringGuest="Guest:"
    NetUpdateFrequency=5
    bIsGuest=true
    Skill=50

	VoiceChatterHandle=0
	UbicomName="???"
}
