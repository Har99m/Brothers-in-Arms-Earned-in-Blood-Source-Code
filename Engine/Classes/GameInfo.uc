//=============================================================================
// GameInfo.
//
// The GameInfo defines the game being played: the game rules, scoring, what actors
// are allowed to exist in this game type, and who may enter the game.  While the
// GameInfo class is the public interface, much of this functionality is delegated
// to several classes to allow easy modification of specific game components.  These
// classes include GameInfo, AccessControl, Mutator, BroadcastHandler, and GameRules.
// A GameInfo actor is instantiated when the level is initialized for gameplay (in
// C++ UGameEngine::LoadMap() ).  The class of this GameInfo actor is determined by
// (in order) either the DefaultGameType if specified in the LevelInfo, or the
// DefaultGame entry in the game's .ini file (in the Engine.Engine section), unless
// its a network game in which case the DefaultServerGame entry is used.
//
//=============================================================================
class GameInfo extends Info
	native;


cpptext
{
	void AGameInfo::AddFearedNode( UActorLite* pNode );
}

//-----------------------------------------------------------------------------
// Variables.

var bool				bRestartLevel;			// Level should be restarted when player dies
var bool				bPauseable;				// Whether the game is pauseable.
var bool				bOraclePauseable;		// GEARBOX/jmw:add - Oracle cam semi-pause mode.
var config bool			bWeaponStay;			// Whether or not weapons stay when picked up.
var	bool				bCanChangeSkin;			// Allow player to change skins in game.
var bool				bTeamGame;				// This is a team game.
var	bool				bGameEnded;				// set when game ends
var	bool				bOverTime;
var localized bool		bAlternateMode;
var	bool				bCanViewOthers;
var bool				bDelayedStart;
var bool				bWaitingToStartMatch;
var globalconfig bool	bChangeLevels;
var	bool				bAlreadyChanged;
var bool				bLoggingGame;			// Does this gametype log?
var globalconfig bool	bEnableStatLogging;		// If True, games will log
var config bool			bAllowWeaponThrowing;
var config bool			bAllowBehindView;
var globalconfig bool	bAdminCanPause;
var bool				bGameRestarted;
var bool				bKeepSamePlayerStart;	// used in post login
var bool				bDestroyVisibleDeadBodies; // Should the game avoid removing dead bodies that are in the player's view?
var globalconfig bool	bNoShadows;				// If true, then don't render shadows for characters
var globalconfig bool	bBlobShadowsOnly;		// Don't do stencil shadows, just blobs
var globalconfig bool	bCheatsEnabled;			// GBX:naj - Set this to true to enable cheats.  Yatta!
var bool				bWasCycle;
var bool				bNoLobby;
var config bool			bHoldFire;				// don't fire until the player has fired

var float				DestroyDeadBodyTimer;	// How long to wait before removing bodies from the world
var float				fHoldFireTime;			// last time the player fired his weapon or last time a pawn was fired upon

var globalconfig float	GameDifficulty;
var globalconfig int	GoreLevel;				// 0=Normal, increasing values=less gore
var globalconfig float	AutoAim;				// How much autoaiming to do (1 = none, 0 = always).
												// (cosine of max error to correct)
var globalconfig float	GameSpeed;				// Scale applied to game rate.
var float				StartTime;

var string				DefaultPlayerClassName;

// user interface
var string			ScoreBoardType;			// Type of class<Menu> to use for scoreboards. (gam)
var string			BotMenuType;			// Type of bot menu to display.
var string			RulesMenuType;			// Type of rules menu to display.
var string			SettingsMenuType;		// Type of settings menu to display.
var string			GameUMenuType;			// Type of Game dropdown to display.
var string			MultiplayerUMenuType;	// Type of Multiplayer dropdown to display.
var string			GameOptionsMenuType;	// Type of options dropdown to display.
var config string	HUDType;				// HUD class this game uses.
var string			MapListType;			// Maplist this game uses.
var string			MapPrefix;				// Prefix characters for names of maps for this game type.
var string			BeaconName;				// Identifying string used for finding LAN servers.
var string			activemutators;			///JER
var config string	ServerName;			// rss: made config for ini setting
var config string	ShortName;			// rss: made config for ini setting

var globalconfig int	MaxSpectators;			// Maximum number of spectators.
var int					NumSpectators;			// Current number of spectators.
var globalconfig int	MaxPlayers;
var int					NumPlayers;				// number of human players
//SDJ 04/09/2004: From UC.
// gam: Xbox Live! ---
var()   globalconfig int	NumReservedSlots;	// number of spaces to keep for invited players
var()   int					NumInvitedPlayers;	// number of invited players connected
// --- gam
var	int					NumBots;				// number of non-human players (AI controlled but participating as a player)
var int					CurrentID;
var localized string	DefaultPlayerName;
var localized string	GameName;
var float				FearCostFallOff;		// how fast the FearCost in NavigationPoints falls off
var int					MaxFearCost;			// maximum allowed value for FearCost in NavigationPoints

var config int			GoalScore;				// what score is needed to end the match
var config int			MaxLives;				// max number of lives for match, unless overruled by level's GameDetails
var config int			TimeLimit;				// time limit in minutes

var array<ActorLite>	FearedNodes;

// Message classes.
var class<LocalMessage>		DeathMessageClass;
var class<GameMessage>		GameMessageClass;
var	name					OtherMesgGroup;

//-------------------------------------
// GameInfo components
var string MutatorClass;
var Mutator BaseMutator;				// linked list of Mutators (for modifying actors as they enter the game)
var globalconfig string AccessControlClass;
var AccessControl AccessControl;		// AccessControl controls whether players can enter and/or become admins
var GameRules GameRulesModifiers;		// linked list of modifier classes which affect game rules
var string BroadcastHandlerClass;
var BroadcastHandler BroadcastHandler;	// handles message (text and localized) broadcasts

var class<PlayerController> PlayerControllerClass;	// type of player controller to spawn for players logging in
var string PlayerControllerClassName;

// ReplicationInfo
var() class<GameReplicationInfo> GameReplicationInfoClass;
var GameReplicationInfo GameReplicationInfo;
var bool bWelcomePending;

// Stats - jmw
var GameStats                   GameStats;				// Holds the GameStats actor
var globalconfig string				GameStatsClass;			// Type of GameStats actor to spawn

// jij ---
// Voice chatters & channels
struct VoiceChatter
{
	var PlayerController Chatter;
	var XboxAddr xbAddr;
	var int PortNo;
};

struct VoiceChannel
{
    var() int NumChatters;
};

var array<VoiceChatter> VoiceChatters;
var() array<VoiceChannel> VoiceChannels;
var() int NumVoiceChannels;

const VoiceChannelAllPlayers=2;
const VoiceChannelUS=3;
const VoiceChannelGerman=4;
// --- jij

// Cheat Protection
var globalconfig string			SecurityClass;

var() String ScreenShotName;
var() String DecoTextName;
var() String Acronym;

// localized PlayInfo descriptions & extra info
var private localized string GIPropsDisplayText[11];
var private localized string GIPropsExtras[2];

// GBX:naj - added 10/28/03 - Suppression Cache interface pointer.
var transient ISeeAndSuppressCache CSSCache;

// GBX:sjp - oracle cam flag
var bool	bOracleCamActive;		// TODO remove globalized oracle system.

native function UpdateFearCostFallOff();


function SetCurrentGameProfile(GameProfile gProfile)
{
    local Manifest savedGameManifest;
    local int i;
    local string gameName;

    Level.CurrentGameProfile = gProfile;

    if (gProfile == None)
    {
        savedGameManifest = Level.SaveGameGetManifest();
        for (i=0; i < savedGameManifest.ManifestEntries.Length; ++i)
        {
            if (savedGameManifest.ManifestEntries[i].gProfile != None)
            {
                gameName = GameProfile(savedGameManifest.ManifestEntries[i].gProfile).GetGameName();
                Level.SaveGameUnloadPackage(gameName);
            }
        }
    }
}
// --- sjs, amb

function PreBeginPlay()
{
	StartTime = 0;
	SetGameSpeed(GameSpeed);
	GameReplicationInfo = Spawn(GameReplicationInfoClass);
	InitGameReplicationInfo();
	// Create stat logging actor.
    InitLogging();
}

function UpdatePrecacheMaterials()
{
	PrecacheGameTextures(Level);
}

function UpdatePrecacheStaticMeshes()
{
	PrecacheGameStaticMeshes(Level);
}

static function PrecacheGameTextures(LevelInfo myLevel);
static function PrecacheGameStaticMeshes(LevelInfo myLevel);
static function PrecacheGameMeshes(LevelInfo myLevel);

function string FindPlayerByID( int PlayerID )
{
    local int i;

    for( i=0; i<GameReplicationInfo.PRIArray.Length; i++ )
    {
        if( GameReplicationInfo.PRIArray[i].PlayerID == PlayerID )
            return GameReplicationInfo.PRIArray[i].PlayerName;
    }
    return "";
}

static function bool UseLowGore()
{
	return ( Default.bAlternateMode || (Default.GoreLevel > 0) );
}

function PostBeginPlay()
{
	if (GameStats!=None)
	{
		GameStats.NewGame();
		GameStats.ServerInfo();
	}

	if (Level.NetMode != NM_Standalone)
		bHoldFire = false;  // if this game is NOT single player, turn the "hold fire" feature off
}

/* Reset()
reset actor to initial state - used when restarting level without reloading.
*/
function Reset()
{
	Super.Reset();
	bGameEnded = false;
	bOverTime = false;
	bWaitingToStartMatch = true;
	InitGameReplicationInfo();
}

/* InitLogging()
Set up statistics logging
*/
function InitLogging()
{
	local class <GameStats> MyGameStatsClass;

    if ( !bEnableStatLogging || !bLoggingGame || (Level.NetMode == NM_Standalone) || (Level.NetMode == NM_ListenServer) )
		return;

	MyGameStatsClass=class<GameStats>(DynamicLoadObject(GameStatsClass,class'class'));
    if (MyGameStatsClass!=None)
    {
		GameStats = spawn(MyGameStatsClass);
        if (GameStats==None)
        	log("Could to create Stats Object");
    }
    else
    	log("Error loading GameStats ["$GameStatsClass$"]");
}

function Timer()
{
	local int i;

    // If we are a server, broadcast a welcome message.
    if( bWelcomePending )
    {
		bWelcomePending = false;
		if ( Level.NetMode != NM_Standalone )
		{
			for ( i=0; i<GameReplicationInfo.PRIArray.Length; i++ )
				if ( (GameReplicationInfo.PRIArray[i] != None)
					&& !GameReplicationInfo.PRIArray[i].bWelcomed )
				{
					GameReplicationInfo.PRIArray[i].bWelcomed = true;
					if ( !GameReplicationInfo.PRIArray[i].bOnlySpectator )
						BroadcastLocalizedMessage(GameMessageClass, 1, GameReplicationInfo.PRIArray[i]);
				}
		}
	}

	BroadcastHandler.UpdateSentText();

	UpdateFearCostFallOff();
}

// Called when game shutsdown.
event GameEnding()
{
	EndLogging("serverquit");
}

//------------------------------------------------------------------------------
// Replication

function InitGameReplicationInfo()
{
	GameReplicationInfo.bTeamGame = bTeamGame;
	GameReplicationInfo.GameName = GameName;
	GameReplicationInfo.GameClass = string(Class);
    GameReplicationInfo.MaxLives = MaxLives;
    GameReplicationInfo.MaxPlayers = MaxPlayers;
    GameReplicationInfo.mutators = activemutators; //JER
	if (ServerName != "")
		GameReplicationInfo.ServerName = ServerName;
	if (ShortName != "")
		GameReplicationInfo.ShortName = ShortName;
}

native function string GetNetworkNumber();

//------------------------------------------------------------------------------
// Server/Game Querying.

function GetServerInfo( out ServerResponseLine ServerState )
{
	ServerState.ServerName		= GameReplicationInfo.ServerName;
	ServerState.MapName			= Level.GetLevelFileName();//Left(string(Level), InStr(string(Level), "."));
	ServerState.GameType		= Mid( string(Class), InStr(string(Class), ".")+1);
	ServerState.CurrentPlayers	= GetNumPlayers();
	ServerState.MaxPlayers		= MaxPlayers;
	ServerState.IP				= ""; // filled in at the other end.
	ServerState.Port			= GetServerPort();

	ServerState.ServerInfo.Length = 0;
	ServerState.PlayerInfo.Length = 0;
}

function int GetNumPlayers()
{
	return NumPlayers + NumSpectators;
}

function GetServerDetails( out ServerResponseLine ServerState )
{
	local int i;
	local Mutator M;
	local GameRules G;

	i = ServerState.ServerInfo.Length;

	// servermode
	ServerState.ServerInfo.Length = i+1;
	ServerState.ServerInfo[i].Key = "servermode";
	if( Level.NetMode==NM_ListenServer )
		ServerState.ServerInfo[i++].Value = "non-dedicated";
    else
		ServerState.ServerInfo[i++].Value = "dedicated";

	// adminname
	ServerState.ServerInfo.Length = i+1;
	ServerState.ServerInfo[i].Key = "adminname";
	ServerState.ServerInfo[i++].Value = GameReplicationInfo.AdminName;

	// adminemail
	ServerState.ServerInfo.Length = i+1;
	ServerState.ServerInfo[i].Key = "adminemail";
	ServerState.ServerInfo[i++].Value = GameReplicationInfo.AdminEmail;

	// adminemail
	ServerState.ServerInfo.Length = i+1;
	ServerState.ServerInfo[i].Key = "ServerVersion";
	ServerState.ServerInfo[i++].Value = level.EngineVersion;

	// has password
	if( AccessControl.RequiresPassword() )
		{
		ServerState.ServerInfo.Length = i+1;
		ServerState.ServerInfo[i].Key = "password";
		ServerState.ServerInfo[i++].Value = "true";
	}

	// has stats enabled
	ServerState.ServerInfo.Length = i+1;
	ServerState.ServerInfo[i].Key = "gamestats";
	if( GameStats!=None )
		ServerState.ServerInfo[i++].Value = "true";
	else
		ServerState.ServerInfo[i++].Value = "false";

	// game speed
	if( GameSpeed != 1.0 )
			{
		ServerState.ServerInfo.Length = i+1;
		ServerState.ServerInfo[i].Key = "gamespeed";
		ServerState.ServerInfo[i++].Value = string( int(GameSpeed*100)/100.0 );
	}

	// Ask the mutators if they have anything to add.
	for (M = BaseMutator.NextMutator; M != None; M = M.NextMutator)
		M.GetServerDetails(ServerState);

	// Ask the gamerules if they have anything to add.
	for ( G=GameRulesModifiers; G!=None; G=G.NextGameRules )
		G.GetServerDetails(ServerState);
}

function GetServerPlayers( out ServerResponseLine ServerState )
{
    local Mutator M;
	local Controller C;
	local PlayerReplicationInfo PRI;
	local int i;

	i = ServerState.PlayerInfo.Length;

	for( C=Level.ControllerList;C!=None;C=C.NextController )
        {
			PRI = C.PlayerReplicationInfo;
			if( (PRI != None) && !PRI.bBot && MessagingSpectator(C) == None )
            {
			ServerState.PlayerInfo.Length = i+1;
			ServerState.PlayerInfo[i].PlayerNum  = C.PlayerNum;
			ServerState.PlayerInfo[i].PlayerName = PRI.PlayerName;
			ServerState.PlayerInfo[i].Score		 = PRI.Score;
			ServerState.PlayerInfo[i].Ping		 = PRI.Ping;
			i++;
		}
	}

	// Ask the mutators if they have anything to add.
	for (M = BaseMutator.NextMutator; M != None; M = M.NextMutator)
		M.GetServerPlayers(ServerState);
}

//------------------------------------------------------------------------------
// Misc.

// Return the server's port number.
function int GetServerPort()
{
	local string S;
	local int i;

	// Figure out the server's port.
	S = Level.GetAddressURL();
	i = InStr( S, ":" );
	assert(i>=0);
	return int(Mid(S,i+1));
}

function bool SetPause( BOOL bPause, PlayerController P )
{
    if( bPauseable || (bAdminCanPause && (P.IsA('Admin') || P.PlayerReplicationInfo.bAdmin)) || Level.Netmode==NM_Standalone )
	{
		if( bPause )
			Level.Pauser=P.PlayerReplicationInfo;
		else
			Level.Pauser=None;
		return True;
	}
	else return False;
}

// << GEARBOX/jmw:add - Oracle cam special semi-pause mode.
function bool SetOraclePause( BOOL bPause, PlayerController P )
{
    if( bOraclePauseable || Level.Netmode==NM_Standalone )
	{
		if( bPause )
			Level.OraclePauser=P.PlayerReplicationInfo;
		else
			Level.OraclePauser=None;
		return true;
	}
	else return false;
}
// GEARBOX >>

//------------------------------------------------------------------------------
// Voice chat.
// jij ---
function InitializeVoiceChannels()
{
    local int i;

    log("Voice --- Initializing " $ NumVoiceChannels $ " voice channels.");

    VoiceChannels.Insert(0,NumVoiceChannels);
	VoiceChatters.Insert(0,4);

    // initialize each channel
    for(i = 0; i < VoiceChannels.Length; i++)
    {
        VoiceChannels[i].NumChatters = 0;
    }

    // initialize each channel
    for(i = 0; i < VoiceChatters.Length; i++)
    {
        VoiceChatters[i].Chatter = None;
    }
}

function JoinBestVoiceChannel( PlayerController Client, XboxAddr xbAddr, int PortNo, bool InfoValid )
{
    local int i;

    // find the first non-full voice channel
    for(i = 0; i < VoiceChannels.Length; i++)
    {
        if (VoiceChannels[i].NumChatters < 4 && IsVoiceChannelValid(Client,i))
            break;
    }

	if (i != VoiceChannels.Length)
	{
		JoinVoiceChannel(client, xbAddr, PortNo, i, InfoValid);
	}
}

function LeaveVoiceChannel( PlayerController Client, XboxAddr xbAddr, int PortNo, int Channel, bool InfoValid )
{
    local int i;

    if (Channel < 0)
        Channel = Client.VoiceChannel;
    if (Channel < 0)
        return;

    for(i = 0; i < 4; i++)
    {
        if (VoiceChatters[i].Chatter == Client)
        {
            if (!InfoValid)
            {
                xbAddr = VoiceChatters[i].xbAddr;
                PortNo = VoiceChatters[i].PortNo;
            }

            break;
        }
    }

    if (i == 4)
        return;

	VoiceChannels[Channel].NumChatters--;

    // tell this player about everyone else in the channel, and tell everyone else in the channel
    // about this player
    for(i = 0; i < VoiceChatters.Length; i++)
    {
        if (VoiceChatters[i].Chatter != None)
        {
            VoiceChatters[i].Chatter.ClientChangeVoiceChatter( XbAddr, PortNo, false );

			if (VoiceChatters[i].Chatter == Client)
			{
				VoiceChatters[i].Chatter = None;
			}
        }
    }

    Client.bHasVoice = false;
    Client.PlayerReplicationInfo.bHasVoice = false;

    Client.VoiceChannel = -1;
    Client.PlayerReplicationInfo.VoiceChannel = -1;

    if( InfoValid )
        Client.ClientChangeChannel(-1);
}

function bool IsVoiceChannelValid(PlayerController Client, int Channel)
{
    // in non-team games, a player may join any channel
    return true;
}

function bool JoinVoiceChannel( PlayerController Client, XboxAddr xbAddr, int PortNo, int Channel, bool InfoValid )
{
    local int i;

	log(self $ " GameInfo::JoinVoiceChannel(): Client = " $ Client $ ", Channel = " $ Channel, 'MP');

    // fail on invalid channel requests
    if (Channel < 0 || Channel >= VoiceChannels.Length)
        return false;

    // fail if the requested channel is full
    if (VoiceChannels[Channel].NumChatters == 4)
        return false;

    // fail if game conditions prevent this player to join this channel
    if (!IsVoiceChannelValid(Client,Channel))
        return false;

    if (!InfoValid)
    {
        if (Client.VoiceChannel < 0)
            return false;

        // find this player in their current channel
        for(i = 0; i < 4; i++)
        {
            if (VoiceChatters[i].Chatter == Client)
            {
                xbAddr = VoiceChatters[i].xbAddr;
                PortNo = VoiceChatters[i].PortNo;
                break;
            }
        }

        if (i == 4)
            return false;
    }

    // leave the channel the player is currently in
    if (Client.bHasVoice && Client.VoiceChannel >= 0)
        LeaveVoiceChannel(Client,xbAddr,PortNo,Client.VoiceChannel,true);

	xbAddr.VoiceChannel = Channel;

    // join the new channel
	VoiceChannels[Channel].NumChatters++;

    // tell this player about everyone else, and tell everyone else about this player
	for(i = 0; i < VoiceChatters.Length; i++)
	{
		if (VoiceChatters[i].Chatter != None)
		{
			Client.ClientChangeVoiceChatter( VoiceChatters[i].XbAddr, VoiceChatters[i].PortNo, true );
			VoiceChatters[i].Chatter.ClientChangeVoiceChatter( XbAddr, PortNo, true );
		}
	}
	Client.ClientChangeVoiceChatter( XbAddr, PortNo, true, true );

	for(i = 0; i < VoiceChatters.Length; i++)
    {
        if (VoiceChatters[i].Chatter == None)
        {
			VoiceChatters[i].Chatter = Client;
            VoiceChatters[i].xbAddr = xbAddr;
            VoiceChatters[i].PortNo = PortNo;

            break;
        }
    }

    Client.bHasVoice = true;
    Client.PlayerReplicationInfo.bHasVoice = true;

    Client.VoiceChannel = Channel;
    Client.PlayerReplicationInfo.VoiceChannel = Channel;

    Client.ClientChangeChannel(Channel);

    return true;
}
// --- jij

//------------------------------------------------------------------------------
// Game parameters.

//
// Set gameplay speed.
//
function SetGameSpeed( Float T )
{
	local float OldSpeed;

	OldSpeed = GameSpeed;
	GameSpeed = FMax(T, 0.1);
	Level.TimeDilation = GameSpeed;
	if ( GameSpeed != OldSpeed )
    {
		Default.GameSpeed = GameSpeed;
		class'GameInfo'.static.StaticSaveConfig();
	}
	SetTimer(Level.TimeDilation, true);
}

//
// Called after setting low or high detail mode.
//
event DetailChange()
{
	local actor A;
	local zoneinfo Z;

    if( Level.DetailMode == DM_Low )
	{
		foreach DynamicActors(class'Actor', A)
		{
            if( (A.bHighDetail || A.bSuperHighDetail) && !A.bGameRelevant )
                A.Destroy();
        }
    }
    else if( Level.DetailMode == DM_High )
    {
        foreach DynamicActors(class'Actor', A)
        {
            if( A.bSuperHighDetail && !A.bGameRelevant )
				A.Destroy();
		}
	}
	foreach AllActors(class'ZoneInfo', Z)
		Z.LinkToSkybox();
}

//------------------------------------------------------------------------------
// Player start functions

//
// Grab the next option from a string.
//
static function bool GrabOption( out string Options, out string Result )
{
	if( Left(Options,1)=="?" )
	{
		// Get result.
		Result = Mid(Options,1);
		if( InStr(Result,"?")>=0 )
			Result = Left( Result, InStr(Result,"?") );

		// Update options.
		Options = Mid(Options,1);
		if( InStr(Options,"?")>=0 )
			Options = Mid( Options, InStr(Options,"?") );
		else
			Options = "";

		return true;
	}
	else return false;
}

//
// Break up a key=value pair into its key and value.
//
static function GetKeyValue( string Pair, out string Key, out string Value )
{
	if( InStr(Pair,"=")>=0 )
	{
		Key   = Left(Pair,InStr(Pair,"="));
		Value = Mid(Pair,InStr(Pair,"=")+1);
	}
	else
	{
		Key   = Pair;
		Value = "";
	}
}

/* ParseOption()
 Find an option in the options string and return it.
*/
static function string ParseOption( string Options, string InKey )
{
	local string Pair, Key, Value;
	while( GrabOption( Options, Pair ) )
	{
		GetKeyValue( Pair, Key, Value );
		if( Key ~= InKey )
			return Value;
	}
	return "";
}

//
// HasOption - return true if the option is specified on the command line.
//
function bool HasOption( string Options, string InKey )
{
    local string Pair, Key, Value;
    while( GrabOption( Options, Pair ) )
    {
        GetKeyValue( Pair, Key, Value );
        if( Key ~= InKey )
            return true;
    }
    return false;
}

/* Initialize the game.
 The GameInfo's InitGame() function is called before any other scripts (including
 PreBeginPlay() ), and is used by the GameInfo to initialize parameters and spawn
 its helper classes.
 Warning: this is called before actors' PreBeginPlay.
*/
event InitGame( string Options, out string Error )
{
	local string InOpt, LeftOpt;
	local int pos;
	local class<AccessControl> ACClass;
	local class<GameRules> GRClass;
	local class<BroadcastHandler> BHClass;

	log( "InitGame:" @ Options );

    MaxPlayers = Clamp(GetIntOption( Options, "MaxPlayers", MaxPlayers ),0,32);
    MaxSpectators = Clamp(GetIntOption( Options, "MaxSpectators", MaxSpectators ),0,32);
//    GameDifficulty = FMax(0,GetIntOption(Options, "Difficulty", GameDifficulty));

	InOpt = ParseOption( Options, "ServerName" );
	if (InOpt != "")
		ServerName = InOpt;
	InOpt = ParseOption( Options, "ShortName" );
	if (InOpt != "")
		ShortName = InOpt;

	// set up the game difficulty for single player
	if (Level.NetMode == NM_Standalone)
	{
		InOpt = ParseOption( Options, "Difficulty");
		if( InOpt != "" )
		{
			GameDifficulty = FClamp(int(InOpt), EDifficulty.DIFF_Easy, EDifficulty.DIFF_Authentic);

			Level.DifficultyLevel = EDifficulty(GameDifficulty);
			log("Applied difficulty=" $ Level.DifficultyLevel );
		}
		InOpt = ParseOption( Options, "Checkpoint");
		if( InOpt != "" )
		{
			Level.CheckpointID = int(InOpt);
			log("Applied checkpoint id=" $ Level.CheckpointID );
		}
		InOpt = ParseOption( Options, "DebugCheckpoint");
		if( InOpt != "" )
		{
			Level.DebugCheckpointID = int(InOpt);
			log("Applied debug checkpoint id=" $ Level.DebugCheckpointID );
		}
	}

	NumReservedSlots = Min( 32,GetIntOption( Options, "ReservedSlots", NumReservedSlots )); //SDJ 07/21/2004: From UC.

	InOpt = ParseOption( Options, "GameSpeed");
	if( InOpt != "" )
	{
		log("GameSpeed"@InOpt);
		SetGameSpeed(float(InOpt));
	}

    AddMutator(MutatorClass);

	BHClass = class<BroadcastHandler>(DynamicLoadObject(BroadcastHandlerClass,Class'Class'));
	BroadcastHandler = spawn(BHClass);

	InOpt = ParseOption( Options, "AccessControl");
	if( InOpt != "" )
		ACClass = class<AccessControl>(DynamicLoadObject(InOpt, class'Class'));
    if ( ACClass == None )
	{
		ACClass = class<AccessControl>(DynamicLoadObject(AccessControlClass, class'Class'));
		if (ACClass == None)
			ACClass = class'Engine.AccessControl';
	}

	LeftOpt = ParseOption( Options, "AdminName" );
	InOpt = ParseOption( Options, "AdminPassword");
	if( LeftOpt!="" && InOpt!="" )
		ACClass.default.bDontAddDefaultAdmin = true;

	AccessControl = Spawn(ACClass);
//FIXME_MERGE	if (AccessControl != None && LeftOpt!="" && InOpt!="" )
//        AccessControl.SetAdminFromURL(LeftOpt, InOpt);

	InOpt = ParseOption( Options, "GameRules");
	if ( InOpt != "" )
	{
		log("Game Rules"@InOpt);
		while ( InOpt != "" )
		{
			pos = InStr(InOpt,",");
			if ( pos > 0 )
			{
				LeftOpt = Left(InOpt, pos);
				InOpt = Right(InOpt, Len(InOpt) - pos - 1);
			}
			else
			{
				LeftOpt = InOpt;
				InOpt = "";
			}
			log("Add game rules "$LeftOpt);
			GRClass = class<GameRules>(DynamicLoadObject(LeftOpt, class'Class'));
			if ( GRClass != None )
			{
				if ( GameRulesModifiers == None )
					GameRulesModifiers = Spawn(GRClass);
				else
					GameRulesModifiers.AddGameRules(Spawn(GRClass));
			}
		}
	}

	log("Base Mutator is "$BaseMutator);

	InOpt = ParseOption( Options, "Mutator");
	if ( InOpt != "" )
	{
		log("Mutators"@InOpt);

		activemutators = InOpt;//JER

		while ( InOpt != "" )
		{
			pos = InStr(InOpt,",");
			if ( pos > 0 )
			{
				LeftOpt = Left(InOpt, pos);
				InOpt = Right(InOpt, Len(InOpt) - pos - 1);
			}
			else
			{
				LeftOpt = InOpt;
				InOpt = "";
			}
			log("Add mutator "$LeftOpt);
            AddMutator(LeftOpt, true);
		}
	}

	InOpt = ParseOption( Options, "GamePassword");
	if( InOpt != "" )
	{
		AccessControl.SetGamePassWord(InOpt);
		log( "GamePassword" @ InOpt );
	}

    InOpt = ParseOption( Options,"AllowThrowing");
    if ( InOpt != "" )
    	bAllowWeaponThrowing = bool (InOpt);

	InOpt = ParseOption( Options,"AllowBehindview");
    if ( InOpt != "" )
    	bAllowBehindview = bool ( InOpt);

	InOpt = ParseOption(Options, "GameStats");
	if ( InOpt != "")
		bEnableStatLogging = bool(InOpt);
	else
		bEnableStatLogging = false;

	log("GameInfo::InitGame : bEnableStatLogging"@bEnableStatLogging);

	if( HasOption(Options, "DemoRec") )
		Log( Level.ConsoleCommand("demorec"@ParseOption(Options, "DemoRec")) );

    bWasCycle = HasOption( Options,"wascycle" );
    bNoLobby = HasOption( Options,"NoLobby" );

	log("GameInfo::InitGame : bWasCycle="$bWasCycle @"bNoLobby="$bNoLobby);
    // jij ---
    InitializeVoiceChannels();
    // --- jij
}

function AddMutator(string mutname, optional bool bUserAdded)
{
    local class<Mutator> mutClass;
    local Mutator mut;

    mutClass = class<Mutator>(DynamicLoadObject(mutname, class'Class'));
    if (mutClass == None)
        return;

	if ( (mutClass.Default.GroupName != "") && (BaseMutator != None) )
	{
		// make sure no mutators with same groupname
		for ( mut=BaseMutator; mut!=None; mut=mut.NextMutator )
			if ( mut.GroupName == mutClass.Default.GroupName )
				return;
	}

    mut = Spawn(mutClass);
	// mc, beware of mut being none
	if (mut == None)
		return;

	// Meant to verify if this mutator was from Command Line parameters or added from other Actors
	mut.bUserAdded = bUserAdded;

    if (BaseMutator == None)
        BaseMutator = mut;
    else
        BaseMutator.AddMutator(mut);
}

//
// Return beacon text for serverbeacon.
//
event string GetBeaconText()
{
	// GBX:CEK: 5/11/2004 - merged from UC
    local String BeaconText;
    local String MapName;
    local PlayerController PC;
    local String HostName;

    HostName = ServerName;

	for( PC = Level.PlayerControllerList; PC != None; PC = PC.nextPlayerController )
    {
        if( (NetConnection(PC.Player) == None) && (PC.PlayerReplicationInfo != None) )
        {
            HostName = PC.PlayerReplicationInfo.PlayerName;
// PlayerControllerList is in the opposite direction            break;
        }
    }

    MapName = Level.GetLevelFileName();//String(Level);
//    MapName = Left( MapName, InStr(MapName, ".") );
    
    BeaconText = 
        "###" @
        "\"" $ HostName $ "\""  @
		Class @
//        Acronym @
        "\"" $ MapName $ "\"" @
        GetNumPlayers() @
        MaxPlayers @
        "###";

    return( BeaconText );        
}

/* ProcessServerTravel()
 Optional handling of ServerTravel for network games.
*/
function ProcessServerTravel( string URL, bool bItems )
{
	local playercontroller P, LocalPlayer;

    // Pass it along
    BaseMutator.ServerTraveling(URL,bItems);

	EndLogging("mapchange");

	// Notify clients we're switching level and give them time to receive.
	// We call PreClientTravel directly on any local PlayerPawns (ie listen server)
	log("ProcessServerTravel:"@URL);
	foreach DynamicActors( class'PlayerController', P )
		if( NetConnection( P.Player)!=None )
			P.ClientTravel( URL, TRAVEL_Relative, bItems );
		else
		{
			LocalPlayer = P;
			P.PreClientTravel();
		}

	if ( (Level.NetMode == NM_ListenServer) && (LocalPlayer != None) )
        Level.NextURL = Level.NextURL
					 $"?Team="$LocalPlayer.GetDefaultURL("Team")
					 $"?Name="$LocalPlayer.GetDefaultURL("Name")
                     $"?Class="$LocalPlayer.GetDefaultURL("Class")
                     $"?Character="$LocalPlayer.GetDefaultURL("Character");

	// Switch immediately if not networking.
	if( Level.NetMode!=NM_DedicatedServer && Level.NetMode!=NM_ListenServer )
		Level.NextSwitchCountdown = 0.0;
}

native final function bool PreServerTravel(string URL); // gam // GEARBOX - stuff from UC to support rebooting and network games 2004-06-06 JWS

//
// Accept or reject a player on the server.
// Fails login if you set the Error to a non-empty string.
//
event PreLogin
(
	string Options,
	string Address,
	out string Error,
	out string FailCode
)
{
	local bool bSpectator;

    bSpectator = ( ParseOption( Options, "SpectatorOnly" ) ~= "true" );
	AccessControl.PreLogin(Options, Address, Error, FailCode, bSpectator);
}

function int GetIntOption( string Options, string ParseString, int CurrentValue)
{
	local string InOpt;

	InOpt = ParseOption( Options, ParseString );
	if ( InOpt != "" )
	{
		log(ParseString@InOpt);
		return int(InOpt);
	}
	return CurrentValue;
}

// gam ---
event bool AtCapacity( bool bSpectator, bool bInvited )
{
	if ( Level.NetMode == NM_Standalone )
		return false;

	return ((NumPlayers + NumSpectators) >= MaxPlayers);
}

function UpdateCapacity()
{
    local String S;
    
    if( GameReplicationInfo == None )
        return;

    GameReplicationInfo.bJoinable = !AtCapacity(false,false);
    GameReplicationInfo.bInvitable = !AtCapacity(false,true);

    S = "Capacity updated:";
    
    if( GameReplicationInfo.bJoinable )
        S = S @ "joinable,";
    else
        S = S @ "not joinable,";
    
    if( GameReplicationInfo.bInvitable )
        S = S @ "invitable.";
    else
        S = S @ "not invitable.";

    log( S );
}

// --- gam

//
// Log a player in.
// Fails login if you set the Error string.
// PreLogin is called before Login, but significant game time may pass before
// Login is called, especially if content is downloaded.
//
event PlayerController Login
(
	string Portal,
	string Options,
	out string Error
)
{
	local NavigationPoint StartSpot;
	local PlayerController NewPlayer;
	local Pawn      TestPawn;
    local string          InName, InAdminName, InPassword, InChecksum, InClass, InCharacter;
	local byte            InTeam;
    local bool bSpectator, bAdmin;
    local class<Security> MySecurityClass;
	local vector startloc;
	local rotator startrot;
	local bool bInvited;
	local bool bIsSplitPlayer;
	local int	i;

	bSpectator = ( ParseOption( Options, "SpectatorOnly" ) ~= "true" );
//FIXME_MERGE	bAdmin = AccessControl.CheckOptionsAdmin(Options);

	//SDJ 07/21/2004: From UC.
	// gam ---
    bInvited = bool(ParseOption( Options, "WasInvited" ) );
	bIsSplitPlayer = bool(ParseOption( Options, "IsSplitPlayer" ) );
    
    if( bInvited )
        log( "Logging in invited player." );
    // --- gam    

    // Make sure there is capacity except for admins. (This might have changed since the PreLogin call).
    if ( !bAdmin && AtCapacity(bSpectator, bInvited) )
	{
		if (!bIsSplitPlayer)
		{
			Error=class'gbxNetworkErrors'.Default.ErrorCodeServerFull;
		}
		else
		{
			Error=class'gbxNetworkErrors'.Default.ErrorCodeServerFullForYou;
		}
		return None;
	}

	// If admin, force spectate mode if the server already full of reg. players
	if ( bAdmin && AtCapacity(false, true))
		bSpectator = true;

	BaseMutator.ModifyLogin(Portal, Options);

	// Get URL options.
	InName     = Left(ParseOption ( Options, "Name"), 20);
	InTeam     = GetIntOption( Options, "Team", 255 ); // default to "no team"
    InAdminName= ParseOption ( Options, "AdminName");
	InPassword = ParseOption ( Options, "Password" );
	InChecksum = ParseOption ( Options, "Checksum" );

	log( "Login:" @ InName );

	//CTL - save/load game fix: begin move
	// Try to match up to existing unoccupied player in level,
	// for savegames and coop level switching.
	ForEach DynamicActors(class'Pawn', TestPawn )
	{
		if ( (TestPawn!=None) && (PlayerController(TestPawn.Controller)!=None) &&
			(PlayerController(TestPawn.Controller).Player==None) && (TestPawn.Health > 0)
			&& (TestPawn.OwnerName~=InName) )
		{
			TestPawn.SetRotation(TestPawn.Controller.Rotation);
			TestPawn.bInitializeAnimation = false; // FIXME - temporary workaround for lack of meshinstance serialization
			TestPawn.PlayWaiting();
			bWaitingToStartMatch = true; //CTL - save/load game fix: added
			bDelayedStart=false; //CTL - save/load game fix: added
			return PlayerController(TestPawn.Controller);
		}
	}
	//CTL - save/load game fix: end move

	// Pick a team (if need teams)
    InTeam = PickTeam(InTeam,None);

	// Find a start spot.
	StartSpot = FindPlayerStart( None, InTeam, Portal );

	if( StartSpot == None )
	{
		Error = GameMessageClass.Default.FailedPlaceMessage;
		return None;
	}
	else
	{
		startloc = StartSpot.Location;
		startrot = StartSpot.Rotation;

		GetModifiedPlayerStartView( StartSpot, startloc, startrot );
	}

		if ( PlayerControllerClass == None )
			PlayerControllerClass = class<PlayerController>(DynamicLoadObject(PlayerControllerClassName, class'Class'));

		NewPlayer = spawn(PlayerControllerClass,,,startloc,startrot);

	// Handle spawn failure.
	if( NewPlayer == None )
	{
		log("Couldn't spawn player controller of class "$PlayerControllerClass);
		Error = GameMessageClass.Default.FailedSpawnMessage;
		return None;
	}

	NewPlayer.StartSpot = StartSpot;

    // Init player's replication info
    NewPlayer.GameReplicationInfo = GameReplicationInfo;
	NewPlayer.GotoState('Spectating');

	if (StartSpot.Skins.Length > 0)
	{
		for( i = 0; i < StartSpot.Skins.Length; i++ )
		{
			NewPlayer.Pawn.Skins[i] = startSpot.Skins[i];
		}
	}

	// Apply security to this controller

	MySecurityClass=class<Security>(DynamicLoadObject(SecurityClass,class'class'));
    if (MySecurityClass!=None)
	{
		NewPlayer.PlayerSecurity = spawn(MySecurityClass,NewPlayer);
	    if (NewPlayer.PlayerSecurity==None)
			log("Could not spawn security for player "$NewPlayer,'Security');
	}
	else
	    log("Unknown security class ["$SecurityClass$"] -- System is no secure.",'Security');

	// Init player's name
	if( InName=="" )
		InName=DefaultPlayerName;
	if( Level.NetMode!=NM_Standalone || NewPlayer.PlayerReplicationInfo.PlayerName==DefaultPlayerName )
		ChangeName( NewPlayer, InName, false );

    if ( bSpectator || NewPlayer.PlayerReplicationInfo.bOnlySpectator )
	{
        NewPlayer.PlayerReplicationInfo.bOnlySpectator = true;
		NewPlayer.PlayerReplicationInfo.bIsSpectator = true;
        NewPlayer.PlayerReplicationInfo.bOutOfLives = true;
		NumSpectators++;
		return NewPlayer;
	}

	// Change player's team.
    if ( !ChangeTeam(newPlayer, InTeam, false) )
	{
		Error = GameMessageClass.Default.FailedTeamMessage;
		return None;
	}
	newPlayer.StartSpot = StartSpot;

    // Init player's administrative privileges and log it
/*FIXME_MERGE    if (AccessControl.AdminLogin(NewPlayer, InAdminName, InPassword))
    {
		AccessControl.AdminEntered(NewPlayer, InAdminName);
    }
*/
	// Set the player's ID.
	NewPlayer.PlayerReplicationInfo.PlayerID = CurrentID++;

	// set the player's lobby client number
	NewPlayer.PlayerReplicationInfo.LobbyClientNum = GetLobbyClientNum();

	InClass = ParseOption( Options, "Class" );

    if (InClass == "")
        InClass = DefaultPlayerClassName;
    InCharacter = ParseOption(Options, "Character");
    NewPlayer.SetPawnClass(InClass, InCharacter);

	NumPlayers++;
    bWelcomePending = true;

	//SDJ 07/21/2004: From UC.
	// gam ---
    newPlayer.bWasInvited = bInvited;
    if( newPlayer.bWasInvited )
    {
        log( "NumInvitedPlayers++" );
        NumInvitedPlayers++;
    }
    // --- gam

	// if delayed start, don't give a Pawn to the player yet
	// Normal for multiplayer games
	if ( bDelayedStart )
	{
		NewPlayer.GotoState('PlayerWaiting');
		return NewPlayer;
	}

/*	Moved to earlier in this function. See https://udn.epicgames.com/lists/showpost.php?list=unprog&id=35548&lessthan=&show=20.
	// Try to match up to existing unoccupied player in level,
	// for savegames and coop level switching.
	ForEach DynamicActors(class'Pawn', TestPawn )
	{
		if ( (TestPawn!=None) && (PlayerController(TestPawn.Controller)!=None) && (PlayerController(TestPawn.Controller).Player==None) && (TestPawn.Health > 0)
			&&  (TestPawn.OwnerName~=InName) )
		{
			NewPlayer.Destroy();
			TestPawn.SetRotation(TestPawn.Controller.Rotation);
			TestPawn.bInitializeAnimation = false; // FIXME - temporary workaround for lack of meshinstance serialization
			TestPawn.PlayWaiting();
			return PlayerController(TestPawn.Controller);
		}
	}
*/
	return newPlayer;
}

function int GetLobbyClientNum()
{
	local Controller P;
	local int i, nextClientNum;

	nextClientNum = 0;
	for (i=1; (i<=4) && (nextClientNum == 0); i++)
	{
		nextClientNum = i;
		for (P=Level.ControllerList; P!=None; P=P.NextController )
		{
			if ( P.IsA('PlayerController') && (P.PlayerReplicationInfo != None))
			{
				if (i == P.PlayerReplicationInfo.LobbyClientNum)
				{
					nextClientNum = 0;
					break;
				}
			}
		}
	}

	if (nextClientNum == 0)
		nextClientNum = 1;

	return nextClientNum;
}

/* StartMatch()
Start the game - inform all actors that the match is starting, and spawn player pawns
*/
function StartMatch()
{
	local Controller P;
	local Actor A;

	if (GameStats!=None)
		GameStats.StartGame();

	// tell all actors the game is starting
	ForEach AllActors(class'Actor', A)
		A.MatchStarting();

	// start human players first
	for ( P = Level.ControllerList; P!=None; P=P.nextController )
		if ( P.IsA('PlayerController') && (P.Pawn == None) )
		{
            if ( bGameEnded )
                return; // telefrag ended the game with ridiculous frag limit
            else if ( PlayerController(P).CanRestartPlayer()  )
				RestartPlayer(P);
		}

	// start AI players
/*	for ( P = Level.ControllerList; P!=None; P=P.nextController )
		if ( P.bIsPlayer && !P.IsA('PlayerController') )
        {
			if ( Level.NetMode == NM_Standalone )
				RestartPlayer(P);
        	else
				P.GotoState('Dead','MPStart');
		}
*/		// TODO testing jmw

	bWaitingToStartMatch = false;
	GameReplicationInfo.bMatchHasBegun = true;
}

//
// Restart a player.
//
function RestartPlayer( Controller aPlayer )
{
	local NavigationPoint startSpot;
	local int TeamNum, i;
	local class<Pawn> DefaultPlayerClass;
	local vector startloc;
	local rotator startrot;

	log( self$ " GameInfo::RestartPlayer() aPlayer: "$aPlayer$ " bRestartLevel: " $bRestartLevel$ " Level.NetMode: " $Level.NetMode, 'MP');

	if( bRestartLevel && Level.NetMode!=NM_DedicatedServer && Level.NetMode!=NM_ListenServer )
	{
		log( self$ " GameInfo::RestartPlayer() About to call restart game :(", 'MP');
		RestartGame();
		return;
	}

	if ( (aPlayer.PlayerReplicationInfo == None) || (aPlayer.PlayerReplicationInfo.Team == None) )
		TeamNum = 255;
	else
		TeamNum = aPlayer.PlayerReplicationInfo.Team.TeamIndex;

	startSpot = FindPlayerStart(aPlayer, TeamNum);
	if( startSpot == None )
	{
		log( self$ " GameInfo::RestartPlayer() No player start found!", 'MP');
		log(" Player start not found!!!");
		return;
	}
	else
	{
		startloc = StartSpot.Location;
		startrot = StartSpot.Rotation;

		GetModifiedPlayerStartView( StartSpot, startloc, startrot );
	}

	if (aPlayer.PreviousPawnClass!=None && aPlayer.PawnClass != aPlayer.PreviousPawnClass)
		BaseMutator.PlayerChangedClass(aPlayer);

	if ( aPlayer.PawnClass != None )
		aPlayer.Pawn = Spawn(aPlayer.PawnClass,,,startloc,startrot);

	log( self$ " GameInfo::RestartPlayer() aPlayer.Pawn: "$aPlayer.Pawn, 'MP');

	if( aPlayer.Pawn==None )
	{
		log("Couldn't spawn player of type "$aPlayer.PawnClass$" at "$StartSpot);
        DefaultPlayerClass = GetDefaultPlayerClass(aPlayer);
		aPlayer.Pawn = Spawn(DefaultPlayerClass,,,startloc,startrot);
	}
	if ( aPlayer.Pawn == None )
	{
		log("Couldn't spawn player of type "$DefaultPlayerClass$" at "$StartSpot);
		aPlayer.GotoState('Dead');
		return;
	}
    aPlayer.Pawn.Anchor = startSpot;
	aPlayer.Pawn.LastStartSpot = PlayerStart(startSpot);
	// PSV: 6/10/2004 Let's also save it in the controller for MP
	aPlayer.LastStartSpot = aPlayer.Pawn.LastStartSpot;
	aPlayer.Pawn.LastStartTime = Level.TimeSeconds;

	// PreviousPawnClass used to be set here, see below... 2005-01-19 JWS

	aPlayer.Possess(aPlayer.Pawn);
	aPlayer.PawnClass = aPlayer.Pawn.Class;
	if (startSpot.Skins.Length > 0)
	{
		for( i = 0; i < startSpot.Skins.Length; i++ )
		{
			aPlayer.Pawn.Skins[i] = startSpot.Skins[i];
		}
	}

    aPlayer.Pawn.PlayTeleportEffect(true, true);
	aPlayer.ClientSetRotation(aPlayer.Pawn.Rotation);
	AddDefaultInventory(aPlayer.Pawn);
	log( self$ " GameInfo::RestartPlayer() About to trigger player start event!", 'MP');
	TriggerEvent( StartSpot.Event, StartSpot, aPlayer.Pawn);

	// ... lame hack to fix Bug 9040: this is set on every spawn, but it is None until the first spawn completes.
	// The MP fireteam spawn controller, which is triggered by the TriggerEvent() call above, checks to see if the spawn is None,
	// and if so, then it uses special rules to affect the reinforcement count. Yeah. 2005-01-19 JWS
	aPlayer.PreviousPawnClass = aPlayer.Pawn.Class;
}

function class<Pawn> GetDefaultPlayerClass(Controller C)
{
    local PlayerController PC;
    local String PawnClassName;
    local class<Pawn> PawnClass;

    PC = PlayerController( C );

    if( PC != None )
{
        PawnClassName = PC.GetDefaultURL( "Class" );
        PawnClass = class<Pawn>( DynamicLoadObject( PawnClassName, class'Class') );

        if( PawnClass != None )
            return( PawnClass );
}

    return( class<Pawn>( DynamicLoadObject( DefaultPlayerClassName, class'Class' ) ) );
}

//
// Called after a successful login. This is the first place
// it is safe to call replicated functions on the PlayerPawn.
//
event PostLogin( PlayerController NewPlayer )
{
    local class<HUD> HudClass;
    local class<Scoreboard> ScoreboardClass;
    local String SongName;

	UpdateCapacity();

    // Log player's login.
	if (GameStats!=None)
	{
		GameStats.ConnectEvent(NewPlayer.PlayerReplicationInfo);
		GameStats.GameEvent("NameChange",NewPlayer.PlayerReplicationInfo.playername,NewPlayer.PlayerReplicationInfo);
	}

	if ( !bDelayedStart )
	{
		// start match, or let player enter, immediately
		bRestartLevel = false;	// let player spawn once in levels that must be restarted after every death
		bKeepSamePlayerStart = true;
		if ( bWaitingToStartMatch )
			StartMatch();
		else
			RestartPlayer(newPlayer);
		bKeepSamePlayerStart = false;
		bRestartLevel = Default.bRestartLevel;
	}

	// Start player's music.
    SongName = Level.Song;
    if( SongName != "" && SongName != "None" )
        NewPlayer.ClientSetMusic( SongName, MTRAN_Fade );

	// tell client what hud and scoreboard to use

    if( HUDType != "" )
	{
        HudClass = class<HUD>(DynamicLoadObject(HUDType, class'Class'));
	}

    if( ScoreBoardType != "" )
	{
        ScoreboardClass = class<Scoreboard>(DynamicLoadObject(ScoreBoardType, class'Class'));
	}
    NewPlayer.ClientSetHUD( HudClass, ScoreboardClass );
    // --- gam

	NewPlayer.RequestForceFeedbackProperties(); // jdf

	if ( NewPlayer.Pawn != None )
		NewPlayer.Pawn.ClientSetRotation(NewPlayer.Pawn.Rotation);

    // gam ---
    if( NewPlayer.PlayerReplicationInfo == None )
        log( "Can't set gamertag/xuid yet -- no PRI!!!", 'Error' );
    else
    {
        NewPlayer.PlayerReplicationInfo.Gamertag = NewPlayer.Gamertag;
        NewPlayer.PlayerReplicationInfo.xuid = NewPlayer.xuid;
        NewPlayer.PlayerReplicationInfo.Skill = NewPlayer.Skill;
        NewPlayer.PlayerReplicationInfo.bIsGuest = NewPlayer.bIsGuest;
    }
    // --- gam

	UpdateCapacity();
}

//
// Player exits.
//
function Logout( Controller Exiting )
{
	local bool bMessage;
	local PlayerController PC;
    local XBoxAddr xbAddr; // jij
    local int PortNo; // jij

	bMessage = true;

    PC = PlayerController(Exiting); // gam

	if ( PC != None )
	{
//FIXME_MERGE		if ( AccessControl.AdminLogout( PlayerController(Exiting) ) )
//			AccessControl.AdminExited( PlayerController(Exiting) );

        if ( PC.PlayerReplicationInfo.bOnlySpectator )
		{
			bMessage = false;
				NumSpectators--;
		}
		else
        {
			NumPlayers--;

			//SDJ 07/21/2004: From UC.
			// gam ---
            if( PC.bWasInvited )
                NumInvitedPlayers--;
            // --- gam
        }

		// jij ---
		if ( Level.NetMode == NM_DedicatedServer || Level.NetMode == NM_ListenServer )
        {
            if (PC.bHasVoice && PC.VoiceChannel >= 0)
                LeaveVoiceChannel(PC,xbAddr,PortNo,PC.VoiceChannel,false);
        }
        // --- jij
	}

	// AI guys shouldn't generate quit messages 2005-03-23 JWS
	if (Exiting.PlayerReplicationInfo != None && Exiting.PlayerReplicationInfo.bBot == true)
		bMessage = false;

	if( bMessage && (Level.NetMode==NM_DedicatedServer || Level.NetMode==NM_ListenServer) )
		BroadcastLocalizedMessage(GameMessageClass, 4, Exiting.PlayerReplicationInfo);

	if ( GameStats!=None)
		GameStats.DisconnectEvent(Exiting.PlayerReplicationInfo);

	UpdateCapacity();
}

//
// Examine the passed player's inventory, and accept or discard each item.
// AcceptInventory needs to gracefully handle the case of some inventory
// being accepted but other inventory not being accepted (such as the default
// weapon).  There are several things that can go wrong: A weapon's
// AmmoType not being accepted but the weapon being accepted -- the weapon
// should be killed off. Or the player's selected inventory item, active
// weapon, etc. not being accepted, leaving the player weaponless or leaving
// the HUD inventory rendering messed up (AcceptInventory should pick another
// applicable weapon/item as current).
//
event AcceptInventory(Pawn PlayerPawn, bool bAccept)
{
	//default accept all inventory except default weapon (spawned explicitly)
}

function AddGameSpecificInventory(Pawn p)
{
    local Weapon newWeapon;
    local class<Weapon> WeapClass;
    local Inventory Inv;

    // Spawn default weapon.
    WeapClass = BaseMutator.GetDefaultWeapon();
    if( (WeapClass!=None) && (p.FindInventoryType(WeapClass)==None) )
    {
        newWeapon = Spawn(WeapClass,,,p.Location);
        if( newWeapon != None )
        {
            Inv = None;
            // search Pawn's inventory for a bCanThrowWeapon==false, if we find one, don't call Bringup
            for( Inv=Inventory; Inv!=None; Inv=Inv.Inventory )
            {
                if ( Inv.IsA('Weapon') && Weapon(Inv).bCanThrow==false )
                    break;
            }
            newWeapon.GiveTo(p);
            newWeapon.bCanThrow = false; // don't allow default weapon to be thrown out
        }
    }
}

//
// Spawn any default inventory for the player.
//
function AddDefaultInventory( Pawn PlayerPawn )
{
	local Weapon newWeapon;
	local class<Weapon> WeapClass;

	// Spawn default weapon.
	WeapClass = BaseMutator.GetDefaultWeapon();
	if( (WeapClass!=None) && (PlayerPawn.FindInventoryType(WeapClass)==None) )
	{
		newWeapon = Spawn(WeapClass,,,PlayerPawn.Location);
		if( newWeapon != None )
		{
			newWeapon.GiveTo(PlayerPawn);
            //newWeapon.BringUp();
			newWeapon.bCanThrow = false; // don't allow default weapon to be thrown out
		}
	}
	SetPlayerDefaults(PlayerPawn);
}

/* SetPlayerDefaults()
 first make sure Pawn properties are back to default, then give mutators an opportunity
 to modify them
*/
function SetPlayerDefaults(Pawn PlayerPawn)
{
	PlayerPawn.AirControl = PlayerPawn.Default.AirControl;
    PlayerPawn.GroundSpeed = PlayerPawn.Default.GroundSpeed;
    PlayerPawn.WaterSpeed = PlayerPawn.Default.WaterSpeed;
    PlayerPawn.AirSpeed = PlayerPawn.Default.AirSpeed;
    PlayerPawn.Acceleration = PlayerPawn.Default.Acceleration;
    PlayerPawn.JumpZ = PlayerPawn.Default.JumpZ;
	BaseMutator.ModifyPlayer(PlayerPawn);
}

function NotifyKilled(Controller Killer, Controller Killed, Pawn KilledPawn )
{
	local Controller C;

	for ( C=Level.ControllerList; C!=None; C=C.nextController )
		C.NotifyKilled(Killer, Killed, KilledPawn);
}

function KillEvent(string Killtype, PlayerReplicationInfo Killer, PlayerReplicationInfo Victim, class<DamageType> Damage)
{
	if ( GameStats != None )
		GameStats.KillEvent(KillType, Killer, Victim, Damage);
}

function Killed( Controller Killer, Controller Killed, Pawn KilledPawn, class<DamageType> damageType )
{
    if ( (Killed != None) && Killed.bIsPlayer )
	{
		Killed.PlayerReplicationInfo.Deaths += 1;
        Killed.PlayerReplicationInfo.NetUpdateTime = FMin(Killed.PlayerReplicationInfo.NetUpdateTime, Level.TimeSeconds + 0.3 * FRand());
		BroadcastDeathMessage(Killer, Killed, damageType);

		if ( (Killer == Killed) || (Killer == None) )
		{
			if ( Killer == None )
				KillEvent("K", None, Killed.PlayerReplicationInfo, DamageType);	//"Kill"
			else
				KillEvent("K", Killer.PlayerReplicationInfo, Killed.PlayerReplicationInfo, DamageType);	//"Kill"
		}
		else
		{
			if ( bTeamGame && (Killer.PlayerReplicationInfo != None)
				&& (Killer.PlayerReplicationInfo.Team == Killed.PlayerReplicationInfo.Team) )
				KillEvent("TK", Killer.PlayerReplicationInfo, Killed.PlayerReplicationInfo, DamageType);	//"Teamkill"
			else
				KillEvent("K", Killer.PlayerReplicationInfo, Killed.PlayerReplicationInfo, DamageType);	//"Kill"
		}
	}
    if ( Killed != None )
	ScoreKill(Killer, Killed);
	DiscardInventory(KilledPawn);
    NotifyKilled(Killer,Killed,KilledPawn);
}

function bool PreventDeath(Pawn Killed, Controller Killer, class<DamageType> damageType, vector HitLocation)
{
	if ( GameRulesModifiers == None )
		return false;
	return GameRulesModifiers.PreventDeath(Killed,Killer, damageType,HitLocation);
}

function bool PreventSever(Pawn Killed,  Name boneName, int Damage, class<DamageType> DamageType)
{
    if ( GameRulesModifiers == None )
        return false;
    return GameRulesModifiers.PreventSever(Killed, boneName, Damage, DamageType);
}

function BroadcastDeathMessage(Controller Killer, Controller Other, class<DamageType> damageType)
{
	if ( (Killer == Other) || (Killer == None) )
        BroadcastLocalized(self,DeathMessageClass, 1, None, Other.PlayerReplicationInfo, damageType);
	else
        BroadcastLocalized(self,DeathMessageClass, 0, Killer.PlayerReplicationInfo, Other.PlayerReplicationInfo, damageType);
}


// %k = Owner's PlayerName (Killer)
// %o = Other's PlayerName (Victim)
// %w = Owner's Weapon ItemName
static native function string ParseKillMessage( string KillerName, string VictimName, string DeathMessage );

exec function Kick( string S )
{
	AccessControl.Kick(S);
}

// This could be implemented by marking it as exec. However, we don't currently have enough text
// to support banning in a nice way. In addition, the built-in support for banning isn't very robust.
// If someone were to implement banning, I suggest integrating the UT2k4 solution for managing all of this
// as it has a lot of features and has been well tested. 2005-03-23 JWS
function KickBan( string S )
{
	AccessControl.KickBan(S);
}

function bool IsOnTeam(Controller Other, int TeamNum)
{
    if ( bTeamGame && (Other != None) && Other.bIsPlayer
		&& (Other.PlayerReplicationInfo.Team != None)
		&& (Other.PlayerReplicationInfo.Team.TeamIndex == TeamNum) )
		return true;
	return false;
}

//-------------------------------------------------------------------------------------
// Level gameplay modification.

//
// Return whether Viewer is allowed to spectate from the
// point of view of ViewTarget.
//
function bool CanSpectate( PlayerController Viewer, bool bOnlySpectator, actor ViewTarget )
{
	return true;
}

/* Use reduce damage for teamplay modifications, etc.
*/
function int ReduceDamage( int Damage, Pawn injured, Pawn instigatedBy, vector HitLocation, out vector Momentum, class<DamageType> DamageType )
{
	local int OriginalDamage;
	local armor FirstArmor;

	OriginalDamage = Damage;

	if( injured.PhysicsVolume.bNeutralZone )
		Damage = 0;
	else if ( injured.InGodMode() ) // God mode
		return 0;
	else if ( (injured.Inventory != None) && (damage > 0) ) //then check if carrying armor
	{
		FirstArmor = injured.inventory.PrioritizeArmor(Damage, DamageType, HitLocation);
		while( (FirstArmor != None) && (Damage > 0) )
		{
			Damage = FirstArmor.ArmorAbsorbDamage(Damage, DamageType, HitLocation);
			FirstArmor = FirstArmor.nextArmor;
		}
	}

// << GEARBOX/jmw:add - Demigod mode
	if( injured.InDemigodMode() )
	{
		// A pawn in Demigod mode can take damage, but never enough to kill him.
		Damage = Min( Damage, injured.Health - 1 );
		Log( self $ ".ReduceDamage( " $ OriginalDamage $ ", " $ injured $ ", " $ instigatedBy $ ", ... ): reducing damage to demigod (Health=" $ injured.Health $ " to " $ Damage, 'jmw' );
	}
// GEARBOX >>

	if ( GameRulesModifiers != None )
		return GameRulesModifiers.NetDamage( OriginalDamage, Damage,injured,instigatedBy,HitLocation,Momentum,DamageType );

	return Damage;
}

//
// Return whether an item should respawn.
//
function bool ShouldRespawn( Pickup Other )
{
	if( Level.NetMode == NM_StandAlone )
		return false;

	return Other.ReSpawnTime!=0.0;
}

/* Called when Pawn has a chance to pick Item up (i.e. when
   the Pawn touches a weapon pickup). Should return true if
   he wants to pick it up, false if he does not want it.
*/
function bool PickupQuery( Pawn Other, Pickup item )
{
	local byte bAllowPickup;

	if ( (GameRulesModifiers != None) && GameRulesModifiers.OverridePickupQuery(Other, item, bAllowPickup) )
		return (bAllowPickup == 1);

	if ( Other.Inventory == None )
		return true;
	else
		return !Other.Inventory.HandlePickupQuery(Item);
}

/* Discard a player's inventory after he dies.
*/
function DiscardInventory( Pawn Other )
{
	Other.Weapon = None;
	Other.SelectedItem = None;
    while ( Other.Inventory != None )
        Other.Inventory.Destroy();
}

/* Try to change a player's name.
*/
function ChangeName( Controller Other, coerce string S, bool bNameChange )
{
	local Controller C;

	if( S == "" )
		return;

	Other.PlayerReplicationInfo.SetPlayerName(S);
    // notify local players
    if ( bNameChange )
		for ( C=Level.ControllerList; C!=None; C=C.NextController )
			if ( (PlayerController(C) != None) && (Viewport(PlayerController(C).Player) != None) )
				PlayerController(C).ReceiveLocalizedMessage( class'GameMessage', 2, Other.PlayerReplicationInfo );
}

/* Return whether a team change is allowed.
*/
function bool ChangeTeam(Controller Other, int N, bool bNewTeam)
{
	return true;
}

/* Return a picked team number if none was specified
*/
function byte PickTeam(byte Current, Controller C)
{
	return Current;
}

/* Send a player to a URL.
*/
function SendPlayer( PlayerController aPlayer, string URL )
{
	aPlayer.ClientTravel( URL, TRAVEL_Relative, true );
}

/* Restart the game.
*/
function RestartGame()
{
	local string NextMap;
    local MapList MyList;

	if ( (GameRulesModifiers != None) && GameRulesModifiers.HandleRestartGame() )
		return;

	if ( bGameRestarted )
		return;
    bGameRestarted = true;

	// these server travels should all be relative to the current URL
	if ( bChangeLevels && !bAlreadyChanged && (MapListType != "") )
	{
		// open a the nextmap actor for this game type and get the next map
		bAlreadyChanged = true;
        MyList = GetMapList(MapListType);
		if (MyList != None)
		{
			NextMap = MyList.GetNextMap();
			MyList.Destroy();
		}
		if ( NextMap == "" )
			NextMap = GetMapName(MapPrefix, NextMap,1);

		if ( NextMap != "" )
		{
			Level.ServerTravel(NextMap, false);
			return;
		}
	}

	Level.ServerTravel( "?Restart", false );
}

function MapList GetMapList(string MapListType)
{
local class<MapList> MapListClass;

	if (MapListType != "")
	{
        MapListClass = class<MapList>(DynamicLoadObject(MapListType, class'Class'));
		if (MapListClass != None)
			return Spawn(MapListClass);
	}
	return None;
}

//==========================================================================
// Message broadcasting functions (handled by the BroadCastHandler)

event Broadcast( Actor Sender, coerce string Msg, optional name Type )
{
	BroadcastHandler.Broadcast(Sender,Msg,Type);
}

function BroadcastTeam( Controller Sender, coerce string Msg, optional name Type )
{
	BroadcastHandler.BroadcastTeam(Sender,Msg,Type);
}

/*
 Broadcast a localized message to all players.
 Most message deal with 0 to 2 related PRIs.
 The LocalMessage class defines how the PRI's and optional actor are used.
*/
event BroadcastLocalized( actor Sender, class<LocalMessage> Message, optional int Switch, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo RelatedPRI_2, optional Object OptionalObject )
{
	BroadcastHandler.AllowBroadcastLocalized(Sender,Message,Switch,RelatedPRI_1,RelatedPRI_2,OptionalObject);
}

/*
 Broadcast a localized objective update to all players.
 Most message deal with 0 to 2 related PRIs.
 The LocalMessage class defines how the PRI's and optional actor are used.
*/
event BroadcastObjective( actor Sender, class<Info> Objective, Name szObjectiveTag, EObjectiveComplete nStatus, int nObjectiveIdx, bool bDisplayMessage, float flLifeTime, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo	RelatedPRI_2 )
{
	BroadcastHandler.AllowBroadcastObjective(Sender, Objective, szObjectiveTag, nStatus, nObjectiveIdx, bDisplayMessage, flLifeTime, RelatedPRI_1, RelatedPRI_2);
}

//==========================================================================

function bool CheckEndGame(PlayerReplicationInfo Winner, string Reason)
{
	local Controller P;

	Log(self $ " GameInfo::CheckEndGame() called with Winner=" $ Winner $ " and Reason=" $ Reason, 'JWS');

	if ( (GameRulesModifiers != None) && !GameRulesModifiers.CheckEndGame(Winner, Reason) )
		return false;

	// all player cameras focus on winner or final scene (picked by gamerules)
	for ( P=Level.ControllerList; P!=None; P=P.NextController )
	{
		P.ClientGameEnded();
        P.GameHasEnded();
	}
	return true;
}

/* End of game.
*/
function EndGame( PlayerReplicationInfo Winner, string Reason )
{
	Log(self $ " GameInfo::EndGame() called with Winner=" $ Winner $ " and Reason=" $ Reason, 'JWS');

	// don't end game if not really ready
	if ( !CheckEndGame(Winner, Reason) )
	{
		bOverTime = true;
		return;
	}

	bGameEnded = true;
	TriggerEvent('EndGame', self, None);
	EndLogging(Reason);
}

function EndLogging(string Reason)
{

	if (GameStats == None)
		return;

	GameStats.EndGame(Reason);
	GameStats.Destroy();
	GameStats = None;
}

/* Modify the player start location and rotation if desired. GEARBOX - 2004-06-30 JWS
 */
function bool GetModifiedPlayerStartView( NavigationPoint Start, out vector Loc, out rotator Rot )
{
	return false;
}

/* Return the 'best' player start for this player to start from.
 */
function NavigationPoint FindPlayerStart( Controller Player, optional byte InTeam, optional string incomingName )
{
	local ActorLite AL;
	local NavigationPoint N, BestStart;
	local Teleporter Tel;
	local float BestRating, NewRating;
	local byte Team;
	local int	nCheckpointID;

	// always pick StartSpot at start of match
    if ( (Player != None) && (Player.StartSpot != None) && (Level.NetMode == NM_Standalone)
		&& (bKeepSamePlayerStart || bWaitingToStartMatch || ((Player.PlayerReplicationInfo != None) && Player.PlayerReplicationInfo.bWaitingPlayer))  )
	{
		return Player.StartSpot;
	}

	if ( GameRulesModifiers != None )
	{
		N = GameRulesModifiers.FindPlayerStart(Player,InTeam,incomingName);
		if ( N != None )
		    return N;
	}

	// if incoming start is specified, then just use it
	if( incomingName!="" )
		foreach AllActors( class 'Teleporter', Tel )
			if( string(Tel.Tag)~=incomingName )
				return Tel;

	// use InTeam if player doesn't have a team yet
	if ( (Player != None) && (Player.PlayerReplicationInfo != None) )
	{
		if ( Player.PlayerReplicationInfo.Team != None )
			Team = Player.PlayerReplicationInfo.Team.TeamIndex;
		else
			Team = InTeam; //SDJ 03/10/2004: Use the provided team instead of 0.
	}
	else
		Team = InTeam;

	// This is very slow, and has no meaning for MP anyways. So only do this stuff in SP games. 2004-12-02 JWS
	if (Level.NetMode == NM_Standalone)
	{
		nCheckpointID = Level.MissionManager.GetCheckpointID();
	}
	else
	{
		if (CanUseCheckpoints(-1))
		{
			nCheckpointID = Level.MissionManager.SkirmishGetCheckpointID();
		}
		else
		{
			nCheckpointID = 0;
		}
	}

	for ( AL=Level.NavigationPointList; AL!=None; AL=AL.NextNavigationPoint )
	{
		if (AL.bIsNavigationPoint)
		{
			NewRating = RatePlayerStart(NavigationPoint(AL),Team,Player,nCheckpointID); //SDJ 03/10/2004: Use the Team not InTeam.
			if ( NewRating > BestRating )
			{
				BestRating = NewRating;
				BestStart = NavigationPoint(AL);
			}
		}
	}

	if ( BestStart == None )
	{
		log("Warning - PATHS NOT DEFINED or NO PLAYERSTART");
		foreach AllActors( class 'NavigationPoint', N )
		{
			NewRating = RatePlayerStart(N,Team,Player,nCheckpointID); //SDJ 03/10/2004: Use the Team not 0.
			if ( NewRating > BestRating )
			{
				BestRating = NewRating;
				BestStart = N;
			}
		}
	}

	return BestStart;
}

/* Rate whether player should choose this NavigationPoint as its start
default implementation is for single player game
*/
function float RatePlayerStart(NavigationPoint N, byte Team, Controller Player, int nCheckpointID)
{
	local PlayerStart P;

	P = PlayerStart(N);
	if ( P != None )
	{
		if ( P.bSinglePlayerStart )
		{
			if ( P.bEnabled )
				return 1000;
			return 20;
		}
		return 10;
	}
	return 0;
}

function ScoreObjective(PlayerReplicationInfo Scorer, Int Score)
{
	if ( Scorer != None )
	{
		Scorer.Score += Score;
        /*
		if ( Scorer.Team != None )
			Scorer.Team.Score += Score;
        */
	}
	if ( GameRulesModifiers != None )
		GameRulesModifiers.ScoreObjective(Scorer,Score);

	CheckScore(Scorer);
}

/* CheckScore()
see if this score means the game ends
*/
function CheckScore(PlayerReplicationInfo Scorer)
{
	Log(self $ " GameInfo::CheckScore() called with Scorer=" $ Scorer, 'JWS');

	if ( (GameRulesModifiers != None) && GameRulesModifiers.CheckScore(Scorer) )
		return;
}

function ScoreEvent(PlayerReplicationInfo Who, float Points, string Desc)
{
	if (GameStats!=None)
		GameStats.ScoreEvent(Who,Points,Desc);
}

function TeamScoreEvent(int Team, float Points, string Desc)
{
	if ( GameStats != None )
		GameStats.TeamScoreEvent(Team, Points, Desc);
}

function ScoreKill(Controller Killer, Controller Other)
{
	if( (killer == Other) || (killer == None) )
	{
    	if (Other!=None)
        {
			Other.PlayerReplicationInfo.Score -= 1;
			ScoreEvent(Other.PlayerReplicationInfo,-1,"self_frag");
        }
	}
	else if ( killer.PlayerReplicationInfo != None )
	{
		Killer.PlayerReplicationInfo.Score += 1;
		Killer.PlayerReplicationInfo.Kills++;
		ScoreEvent(Killer.PlayerReplicationInfo,1,"frag");
	}

	if ( GameRulesModifiers != None )
		GameRulesModifiers.ScoreKill(Killer, Other);

    if ( (Killer != None) || (MaxLives > 0) )
	CheckScore(Killer.PlayerReplicationInfo);
}

function bool TooManyBots(Controller botToRemove)
{
	return false;
}

static function string FindTeamDesignation(GameReplicationInfo GRI, actor A)	// Should be subclassed in various team games
{
	return "";
}

// - Parse out % vars for various messages

static function string ParseMessageString(Mutator BaseMutator, Controller Who, String Message)
{
	return Message;
}

function ReviewJumpSpots(name TestLabel);

function TeamInfo OtherTeam(TeamInfo Requester)
{
	return None;
}

exec notinship function KillBots(int num);

exec function AdminSay(string Msg)
{
	local controller C;

	for( C=Level.ControllerList; C!=None; C=C.nextController )
		if( C.IsA('PlayerController') )
		{
			PlayerController(C).ClearProgressMessages();
			PlayerController(C).SetProgressTime(6);
			PlayerController(C).SetProgressMessage(0, Msg, class'Canvas'.Static.MakeColor(255,255,255));
		}
}

function RegisterVehicle(Vehicle V);

function bool SlowMotionDeath()
{
	return false;
}

static simulated function String ParseToken(out String Str)
{
    local String Ret;
    local int len;

    Ret = "";
    len = 0;

	// Skip spaces and tabs.
	while( Left(Str,1)==" " || Asc(Left(Str,1))==9 )
		Str = Mid(Str, 1);

	if( Asc(Left(Str,1)) == 34 )
	{
		// Get quoted String.
		Str = Mid(Str, 1);
		while( Str!="" && Asc(Left(Str,1))!=34 )
		{
			Ret = Ret $ Mid(Str,0,1);
            Str = Mid(Str, 1);
		}
		if( Asc(Left(Str,1))==34 )
			Str = Mid(Str, 1);
	}
	else
	{
		// Get unquoted String.
		for( len=0; (Str!="" && Left(Str,1)!=" " && Asc(Left(Str,1))!=9); Str = Mid(Str, 1) )
            Ret = Ret $ Mid(Str,0,1);
	}

	return Ret;
}

function CallInReinforcements( Controller C )
{
	//Log( self$ " GameInfo::CallInReinforcements()", 'PSV');
}

function bool IsPawnOnSameTeamAsPlayer(Pawn p)
{
	return false;
}

function bool IsPawnOnSameTeamAsPlayerByEnum(ETeamIdentifier team)
{
	return false;
}

function bool CanUseCheckpoints( int nCheckpointID )
{
	return false;
}

function SaveCheckpointID( int nCheckpointID );
function SaveCheckpointIDCustom( int nCheckpointID, string szCustomMapName );
function ClearCachedValues();
function bool GetCachedValue( name szValueName, out int nValue )
{
	return false;
}
function LoadCheckpointInLevel( int nCheckpointID, optional name szPreSaveTrigger, optional name szPostSaveTrigger );

defaultproperties
{
	bAdminCanPause=true
    bDelayedStart=false
	HUDType="gbxHUD.WargameHUD"
	bWaitingToStartMatch=false
	bLoggingGame=False
	MaxPlayers=16
    GameDifficulty=+1.0
    bRestartLevel=True
    bPauseable=True
	bOraclePauseable=True
    bCanChangeSkin=True
	bCanViewOthers=true
    bChangeLevels=True
    AutoAim=0.930000
    GameSpeed=1.000000
    MaxSpectators=2
    DefaultPlayerName="Player"
	GameName="Game"
	MutatorClass="Engine.Mutator"
	BroadcastHandlerClass="Engine.BroadcastHandler"
	DeathMessageClass=class'LocalMessage'
	GameStatsClass="Engine.GameStats"
	bEnableStatLogging=false
	bCheatsEnabled=false
	bAllowWeaponThrowing=true
	AccessControlClass="Engine.AccessControl"
	PlayerControllerClassName="Engine.PlayerController"
	GameMessageClass=class'GameMessage'
	GameReplicationInfoClass=class'GameReplicationInfo'
    SecurityClass="Engine.Security"
    FearCostFalloff=+0.95
	MaxFearCost=2000
    Acronym="???"
	DestroyDeadBodyTimer = 40;
	bDestroyVisibleDeadBodies = false;

    NumVoiceChannels=6

	bHoldFire=false
	fHoldFireTime=-9999.9
}
