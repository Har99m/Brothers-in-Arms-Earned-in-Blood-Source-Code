class gbxStatsManager extends Info;


//#if XLIVE_STATS_WEEKLY
//const TOTAL_LEADERBOARDS_PER_GAMETYPE = 3;
//const TOTAL_LEADERBOARDS = 6; //TOTAL_LEADERBOARDS_PER_GAMETYPE * 2;
//#else
const TOTAL_LEADERBOARDS_PER_GAMETYPE = 2;
const TOTAL_LEADERBOARDS = 4; //TOTAL_LEADERBOARDS_PER_GAMETYPE * 2;
//#endif

struct StatsState
{
	var int TotalGames;
	var int TotalWins;
	var int ELORating;
	var int XBLRating;
	var bool SPCompleted;
	var bool BogusData; // This is an emergency catch that any stats-related function is allowed to set to true in the event something
						// goes terribly wrong during the calculations. This will prevent uploads from occuring, will assert-fail in 
						// debug builds and will dump messages to the log explaining the problem
};

struct GPlayer
{
	var PlayerReplicationInfo PRI; //for matchup during the initialization loop
	var string xuid;

	// -1 for non-local players, 0 for main player, 1 if the split-screen "extra" player
	// Can be used (as long as it isn't -1) to index into the Game array for storing stats
	var int SplitIndex;

	//these are updated after the initial pass, based on data from the server
	var StatsState State[TOTAL_LEADERBOARDS];
};


/* Basic Overview

After the user clicks to join, spawn this actor.
SetInitialState gets information about players, and sends everything to state AwaitingQuery.
AwaitingQuery waits for stats information, and then calls GameBegin
GameBegin figures out Win/Loss stats, and writes out Loss states at the beginning of the game.

At end of game, this actor calls GameEnd, which optionally writes out precalculated Win stats
*/

var array<GPlayer> GPlayers;

struct LocalPlayerData
{
	var PlayerController PC;
	var StatsState WinStats[TOTAL_LEADERBOARDS], LossStats[TOTAL_LEADERBOARDS];
};

const LOCAL_PLAYERS = 2; // Should only have at max 2 local players with splitscreen
var LocalPlayerData LocalPlayers[LOCAL_PLAYERS];


var bool bGameEnded;

var bool bShouldWriteStats; // did we accumulate any stats that we need to write out?

var int LocalPlayerCount; // total number of local players playing


static function StatLog(coerce string Str)
{
// Uncomment to get debugging statistics for stats retrieval and uploading. Very useful when debugging.
//	Log(Str,'Stats');
}

function SetInitialState()
{
	Super.SetInitialState();
	StatLog("PostBeginPlay");
	// Figure out who is playing today and setup the GPlayers array
	BuildGPlayersArray();
	// Query for these players' statistics
	QueryGPlayerStats();
}

function BuildGPlayersArray()
{
	local PlayerReplicationInfo PRI;
	local PlayerController PC;
	local GPlayer GPlayer;
	local int i;
	
	StatLog("  BuildGPlayersArray - PlayerReplicationInfos");
	
	LocalPlayerCount = 0;
	// foreach player in the game
	foreach DynamicActors(class'PlayerReplicationInfo',PRI)
	{
		StatLog("    PRI is "$PRI);
		// Setup the relevant info if they aren't a guest player
		if( !PRI.bIsGuest )
		{
			GPlayer.PRI = PRI;
			GPlayer.xuid = PRI.xuid;
			GPlayer.SplitIndex = -1;
			StatLog("      Non-Guest, xuid is "$PRI.xuid$", Team "$GPlayer.PRI.Team);
			GPlayers[GPlayers.Length] = GPlayer;
		}
	}
	
	StatLog("  BuildGPlayersArray - Local PlayerControllers");
	// foreach local player in the game
	for( PC = Level.PlayerControllerList; PC != None; PC = PC.nextPlayerController )
	{
		StatLog("    PC is "$PC$", Player is "$PC.Player);
		// if they are a local player
		if( Viewport(PC.Player) != None )
		{
			PRI = PC.PlayerReplicationInfo;
			StatLog("      PRI is "$PRI);
			assert( PRI != None );
	
			if( !PRI.bIsGuest )
			{
				for( i=0; i<GPlayers.Length; i++ )
				{
					if( GPlayers[i].PRI == PRI )
					{
						GPlayers[i].SplitIndex = PC.Player.SplitIndex;
						StatLog("      Player "$i$" Non-Guest, xuid is "$PRI.xuid$", SplitIndex is "$GPlayers[i].SplitIndex);
					}
				}
				LocalPlayerCount++;
				LocalPlayers[PC.Player.SplitIndex].PC = PC;
			}
		}
	}

	StatLog("    LocalPlayerCount is "$LocalPlayerCount);
}

function int GetMapLeaderboardID()
{
	local int MapIndex, MapNumber;
	// Find the map leaderboard number for this game
	MapIndex = class'gbxMPMissionList'.static.FindMapIndex(Level.GetLevelFileName());
	MapNumber = class'gbxMPMissionList'.static.GetMissionID(MapIndex);
	
	return MapNumber;
}

function QueryGPlayerStats()
{
	local int i;
	local string List;
	local int MapLeaderboardID;

	StatLog("  QueryGPlayerStats");

	MapLeaderboardID = GetMapLeaderboardID();
	
	// Foreach player we're playing against, add them to the string
	for(i=0;i<GPlayers.Length;i++)
	{
		List = List @ GPlayers[i].xuid;
	}
	StatLog("    List of xuids is "$List);

	// Tell the native code to query for these players
	StatLog("CC: "$"XLIVE STAT_PLAYER_QUERY"@MapLeaderboardID@List);
	Level.ConsoleCommand("XLIVE STAT_PLAYER_QUERY"@MapLeaderboardID@List);
	StatLog("    Called console command, going to AwaitingQuery");
	GotoState('AwaitingQuery');
}


function GameEnd()
{
	// Can't process the winner here, because GRI.Winner hasn't been set yet.
	// Normally we just need to wait a tick to let GRI.Winner get set correctly
	// (ClientGameEnded->GameEnd is called before CheckEndGame sets GRI.Winner)
	// But in the case of multiplayer where things get replicated, wait some time
	// before processing. 0.5 seconds should be enough to allow GRI.Winner 
	// to be replicated from the server.. Since this is called from ClientGameEnded,
	// which also needs to be replicated, theoretically they'd arrive the same tick.
	// The 0.5 seconds is a just-in-case to allow for packet variability and such.
	// Welcome to the world of fudge factors in MP :)
	
	StatLog("GameEnd(), setting bGameEnded, currently "$bGameEnded$", to true");
	bGameEnded = true;
	SetTimer(0.5, false);
}

function Timer()
{
	if( bGameEnded )
	{
		RealGameEnded();
		bGameEnded = false;
	}
}

// This function is called at the game end, and figures out who won.
// Then it uploads the winning stats if they are needed.
function RealGameEnded()
{
	local PlayerController PC;
	local int Iterations;
	
	StatLog("RealGameEnded()");

	foreach dynamicActors(class'PlayerController',PC)
	{
		if( Viewport(PC.Player) != None && !PC.PlayerReplicationInfo.bIsGuest)
		{
			MaybeWriteWinStats(PC);
			Iterations++;
		}
	}
	assert( Iterations == LocalPlayerCount );
	WriteStats();
}

function MaybeWriteWinStats( PlayerController PC )
{
	local int TeamID;
	local TeamInfo TeamWinner;
	local PlayerReplicationInfo priWinner;

	assert( PC.PlayerReplicationInfo.Team != None );

	// Grab the players team
	TeamID = PC.PlayerReplicationInfo.Team.TeamIndex;
	StatLog("  Player's Team is "$TeamID);
		
	// Get the winning team
	TeamWinner = TeamInfo(PC.GameReplicationInfo.Winner);
	priWinner = PlayerReplicationInfo(PC.GameReplicationInfo.Winner);
	StatLog("  GRI.Winner is "$PC.GameReplicationInfo.Winner$", TeamWinner is "$TeamWinner$", priWinner is "$priWinner);
	if( priWinner != None )
		TeamWinner = priWinner.Team;
	StatLog("  Winning Team is "$TeamWinner);
	if( TeamWinner != None )
	{
		if( TeamWinner.TeamIndex == TeamID )
		{
			StatLog("  Player Won");
			// write out the winning values
			PreWriteStats(PC,true);
		}
		else
		{
			StatLog("  Player Lost: not writing stats");
		}
	}
	else
	{
		Log("Stats: Winner wasn't set, so stats were not uploaded, and both players lose.");
		Log("Stats: This should only happen with End Mission.");
	}
}

function GameBegin()
{
	local int i, j;
	StatLog("GameBegin");
	
	// when the game begins, for each leaderboard
	for(i=0;i<TOTAL_LEADERBOARDS;i++)
	{
		StatLog("  Leaderboard "$i);
		// load up their stats
		GetResults(i);
	}

	for( j=0; j<LocalPlayerCount; j++ )
	{
		assert( Viewport( LocalPlayers[j].PC.Player ) != None );
		StatLog("  Calculating Stats for Player "$j$" of "$LocalPlayerCount$": "$LocalPlayers[j].PC);
		CalcAllStats(LocalPlayers[j].PC);
	}
	WriteStats();
}

function CalcAllStats( PlayerController PC )
{
	local int i;
	
	for(i=0;i<TOTAL_LEADERBOARDS;i++)
	{
		StatLog("    Calculating Stats for Leaderboard "$i$" of "$TOTAL_LEADERBOARDS);
		// calculate the win/loss resulting values
		CalculateNewValues(i,PC);
	}

	// write out "losing" values for the pregame
	PreWriteStats(PC,false);
}

function GetResults(int Leaderboard)
{
	local string Results;
	local int i;
	
	StatLog("    GetResults:");
	StatLog("CC: "$"XLIVE STAT_PLAYER_RESULTS"@Leaderboard);
	Results = Level.GetLocalPlayerController().ConsoleCommand("XLIVE STAT_PLAYER_RESULTS"@Leaderboard);
	StatLog(Results);
	
	i = 0;
	while( Len(Results)>1 )
	{
		assert(GPlayers[i].xuid == ParseToken(Results));
		GPlayers[i].State[Leaderboard].TotalGames = int(ParseToken(Results));
		GPlayers[i].State[Leaderboard].TotalWins = int(ParseToken(Results));
		GPlayers[i].State[Leaderboard].ELORating = int(ParseToken(Results));
		if( GPlayers[i].State[Leaderboard].ELORating < 500 )
			GPlayers[i].State[Leaderboard].ELORating = 1000;
		GPlayers[i].State[Leaderboard].XBLRating = int(ParseToken(Results));
		GPlayers[i].State[Leaderboard].SPCompleted = bool(ParseToken(Results));
		ParseToken(Results); // rating, unneeded here

		StatLog("      Added player "$i$" with xuid "$GPlayers[i].xuid);
		StatLog("        TotalGames is "$GPlayers[i].State[Leaderboard].TotalGames);
		StatLog("        TotalWins is "$GPlayers[i].State[Leaderboard].TotalWins);
		StatLog("        ELORating is "$GPlayers[i].State[Leaderboard].ELORating);
		StatLog("        XBLRating is "$GPlayers[i].State[Leaderboard].XBLRating);
		StatLog("        SPCompleted is "$GPlayers[i].State[Leaderboard].SPCompleted);
		i++;
	}
}

// Copied from GUIComponent.uc. Needed for consolecommand parsing.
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

function CalculateNewValues(int Leaderboard, PlayerController PC )
{
	local array<int> LocalTeamRatings;
	local array<int> EnemyTeamRatings;
	local int LocalPlayerIndex;
	local int LocalTeamPlayerIndex;
	local int i;
	local int ExperienceFactor;
	local bool bTeammate;
	
	StatLog("      CalculateNewValues");
	LocalPlayerIndex = -1;
	LocalTeamPlayerIndex = -1;
	for(i=0;i<GPlayers.Length;i++)
	{
		bTeammate = ( GPlayers[i].PRI.Team == PC.PlayerReplicationInfo.Team );
		StatLog("        Player "$i$", elo rating? "$GPlayers[i].State[Leaderboard].ELORating$", Teammate? "$bTeammate);
		StatLog("        Player "$i$", team: "$GPlayers[i].PRI.Team$" PC.PRI.Team: "$ PC.PlayerReplicationInfo.Team);
		if( bTeammate )
			LocalTeamRatings[LocalTeamRatings.Length] = GPlayers[i].State[Leaderboard].ELORating;
		else
			EnemyTeamRatings[EnemyTeamRatings.Length] = GPlayers[i].State[Leaderboard].ELORating;
			
		StatLog("        GPlayers[i].SplitIndex:"@GPlayers[i].SplitIndex@"PC.Player.SplitIndex:"@PC.Player.SplitIndex);
			
		if( GPlayers[i].SplitIndex == PC.Player.SplitIndex )
		{
			LocalPlayerIndex = i;
			LocalTeamPlayerIndex = LocalTeamRatings.Length-1;
		}
	}
	assert(LocalPlayerIndex >= 0);
	assert(LocalTeamPlayerIndex >= 0);

	StatLog("        LocalPlayer is "$LocalPlayerIndex$", LocalTeamPlayer is "$LocalTeamPlayerIndex);
	
	//TODO: Choose these factors appropriately
	switch( Leaderboard % TOTAL_LEADERBOARDS_PER_GAMETYPE )
	{
	case 0: //total
		ExperienceFactor = 50;
		break;
	case 1: //monthly
		ExperienceFactor = 10;
		break;
	case 2: //weekly
		ExperienceFactor = 100;
		break;
	default:
		warn("Didn't set ExperienceFactor, Leaderboard = "$Leaderboard$", Mod is "$TOTAL_LEADERBOARDS_PER_GAMETYPE$", Result is "$(Leaderboard % TOTAL_LEADERBOARDS_PER_GAMETYPE));
		break;
	}
	assert(ExperienceFactor > 0);
	StatLog("        ExperienceFactor is "$ExperienceFactor);

	//TODO: SETUP SPCOMPLETED??
	
	//LOSS SCENARIO
	StatLog("        Loss Scenario...");

	GPlayers[LocalPlayerIndex].State[Leaderboard].TotalGames++;

	// Copy the sent game state over, and update necessary values
	LocalPlayers[PC.Player.SplitIndex].LossStats[Leaderboard] = GPlayers[LocalPlayerIndex].State[Leaderboard];
	
	// Update Rating and ELORating
	CalculateNewRating(LocalTeamRatings,LocalTeamPlayerIndex,EnemyTeamRatings, 
			false, GPlayers[LocalPlayerIndex].State[Leaderboard].TotalGames, ExperienceFactor,
			LocalPlayers[PC.Player.SplitIndex].LossStats[Leaderboard].XBLRating,
			LocalPlayers[PC.Player.SplitIndex].LossStats[Leaderboard].ELORating);

	//WIN SCENARIO
	StatLog("        Win Scenario...");
	// Copy the sent game state over, and update necessary values
	LocalPlayers[PC.Player.SplitIndex].WinStats[Leaderboard] = GPlayers[LocalPlayerIndex].State[Leaderboard];
	LocalPlayers[PC.Player.SplitIndex].WinStats[Leaderboard].TotalWins++;
	
	// Update Rating and ELORating
	CalculateNewRating(LocalTeamRatings,LocalTeamPlayerIndex,EnemyTeamRatings, 
			true, GPlayers[LocalPlayerIndex].State[Leaderboard].TotalGames, ExperienceFactor, 
			LocalPlayers[PC.Player.SplitIndex].WinStats[Leaderboard].XBLRating, 
			LocalPlayers[PC.Player.SplitIndex].WinStats[Leaderboard].ELORating);
			
	// Sanity checking
	if(LocalTeamPlayerIndex < 0 ||
		LocalPlayerIndex < 0)
	{
		LocalPlayers[PC.Player.SplitIndex].WinStats[Leaderboard].BogusData = true;
		LocalPlayers[PC.Player.SplitIndex].LossStats[Leaderboard].BogusData = true;
	}
}


function PreWriteStats( PlayerController PC, bool bWinStats )
{
	local StatsState WriteState;
	local int i;
	local int PlayerIndex;
	local string xuid;
	
	StatLog("  PreWriteStats, Win? "$bWinStats);

	xuid = PC.PlayerReplicationInfo.xuid;
	for(i=0; i<TOTAL_LEADERBOARDS; i++)
	{
		// figure out which state we want to write to the leaderboard
		if( bWinStats )
			WriteState = LocalPlayers[PC.Player.SplitIndex].WinStats[i];
		else
			WriteState = LocalPlayers[PC.Player.SplitIndex].LossStats[i];
		
		// Do some sanity checking before uploading stats. Assert-fail in debug builds.	
		if(	WriteState.TotalWins >= 0 &&
			WriteState.TotalGames >= WriteState.TotalWins &&
			WriteState.ELORating > 0 &&
			WriteState.XBLRating > 0 &&
			!WriteState.BogusData)
		{
			// prepare to write the state
			StatLog("XLIVE STAT_DATA_LOAD"@i@xuid@WriteState.TotalGames@WriteState.TotalWins@WriteState.ELORating@WriteState.XBLRating@WriteState.SPCompleted);
			Level.ConsoleCommand("XLIVE STAT_DATA_LOAD"@i@xuid@WriteState.TotalGames@WriteState.TotalWins@WriteState.ELORating@WriteState.XBLRating@WriteState.SPCompleted);
		}
		else
		{
			log("BOGUS STATS, NOT UPLOADING -- CATASTROPHIC FAILURE!!!");
			Log("NOT DOING XLIVE STAT_DATA_LOAD"@i@xuid@WriteState.TotalGames@WriteState.TotalWins@WriteState.ELORating@WriteState.XBLRating@WriteState.SPCompleted);
			log("Bogus Data = "$WriteState.BogusData);
			for(PlayerIndex = 0; PlayerIndex < GPlayers.Length; PlayerIndex++)
			{
				log("GPlayer "@PlayerIndex@GPlayers[PlayerIndex].PRI@GPlayers[PlayerIndex].xuid@GPlayers[PlayerIndex].SplitIndex@GPlayers[PlayerIndex].PRI.Team);
			}
			assert(false);
		}
	}

	bShouldWriteStats = true;
}

function WriteStats()
{
	local int MapLeaderboardID;

	if( bShouldWriteStats )
	{
		// now actually write all those states we loaded
		MapLeaderboardID = GetMapLeaderboardID();
		StatLog("CC: "$"XLIVE STAT_DATA_WRITE"@MapLeaderboardID);
		Level.ConsoleCommand("XLIVE STAT_DATA_WRITE"@MapLeaderboardID);

		bShouldWriteStats = false;
	}
}


function StatsError()
{
	warn("Error reading GPlayer stats!");
}

// While we wait for data to come back from the server
state AwaitingQuery
{
	// Use the timer while in this state
	simulated function BeginState()
	{
		StatLog("AwaitingQuery.BeginState");
		SetTimer( 0.1, true );
	}
	
	simulated function EndState()
	{
		StatLog("AwaitingQuery.EndState");
		SetTimer( 0, false );
	}

	simulated function Timer()
	{
		local String s;
		StatLog("AwaitingQuery Timer");

		s = ConsoleCommand("XLIVE STAT_GET_STATE");
		StatLog("  State is "$s);
		// ...while we're still reading stats
		if( s == "READING_STATS" )
			return;
		else if ( s == "DONE" )
		{
			// Exit the state, and kickstart the begin game stats stuff
			StatLog("  Leaving State");
			GotoState('');
			GameBegin();
		}
		else if ( s == "ERROR" || s == "BAD_STATE" )
		{
			StatsError();
		}
	}
}

//
// Calculates the new rating for the local player
// Won't work for guests, don't use it for them. 
//
// LocalPlayerTeamEloRatings - the Elo (Not total!) ratings for the local player's team. DO NOT INCLUDE GUESTS.
// LocalPlayerIndex - an index into LocalPlayerTeamRatings that indicates which player who's new rating you would like
//	to calculate
// OpposingTeamEloRatings - the Elo (Not total!) ratings for the opposing team memebers. DO NOT INCLUDE GUESTS.
// LocalPlayerWon - True if the local player won, false if they lost (or if you would just like to know what would 
//	happen IF they lost)
// ExperienceFactor - a factor used in calcuating how much each game should be worth. Should always be positive
// outNewRating - The final total rating for the local player (Elo + Experience)
// outNewEloRating - The final Elo rating for the local player
// 
function CalculateNewRating(array<int> LocalPlayerTeamEloRatings, int LocalPlayerIndex, 
			  array<int> OpposingTeamEloRatings, bool LocalPlayerWon,
			  int LocalPlayerGamesPlayed, int ExperienceFactor, 
			  out int outNewRating, out int outNewEloRating)
{
	local int LocalPlayerStartingRating, LocalPlayerNewExperience;
	local int i, Inc;
	local float LocalTeamAverageRating, OpposingTeamAverageRating;
	local float EloWeightingFactor, ExpectedRating, Score;
	StatLog("        CalculateNewRating");
	
	LocalPlayerStartingRating = LocalPlayerTeamEloRatings[LocalPlayerIndex];
	
	// Calculate the local player's experience
	LocalPlayerNewExperience = 0;

	// We looked up how to do this in a non-iterative way -- it's frighteningly complex. This works better since we're
	// only dealing with ints.
	// Experience = Sum from 1 to LocalPlayerGamesPlayed of ExperienceFactor/i
	assert(ExperienceFactor > 0);
	for(i = 1; i <= LocalPlayerGamesPlayed; i++)
	{
		// Constantly decreasing function
		Inc = ExperienceFactor/i;
		StatLog("          ExperienceFactor is "$ExperienceFactor$", i is "$i$", Inc is "$Inc);
		if(Inc == 0)
		{
			break;
		}
		LocalPlayerNewExperience += Inc;
		StatLog("          New LocalPlayerNewExperience is "$LocalPlayerNewExperience);
	}
	
	// Perform the Elo calculation
	
	// If the opposing team is composed entirely of guests, no change except for experience
	if(OpposingTeamEloRatings.Length == 0)
	{
		outNewEloRating = LocalPlayerTeamEloRatings[LocalPlayerIndex];
	}
	// Oposing team has some non-guests
	else
	{
		// Calculate team averages
		LocalTeamAverageRating = 0;
		OpposingTeamAverageRating = 0;

		for(i = 0; i < LocalPlayerTeamEloRatings.Length; i++)
		{
			LocalTeamAverageRating += LocalPlayerTeamEloRatings[i];
		}
		LocalTeamAverageRating /= LocalPlayerTeamEloRatings.Length;

		for(i = 0; i < OpposingTeamEloRatings.Length; i++)
		{
			OpposingTeamAverageRating += OpposingTeamEloRatings[i];
		}
		OpposingTeamAverageRating /= OpposingTeamEloRatings.Length;

		// Calculate the weighting factor used by Elo
		EloWeightingFactor = 0;
		if(LocalPlayerStartingRating < 3000)
			EloWeightingFactor = 60.0 - LocalPlayerStartingRating/50.0;
		EloWeightingFactor += 10.0;

		// ExpectedRating = 1 / (1 + 10^((Ra - Rb)/400))
		ExpectedRating = 1.0 / (1.0 + 10 ** ((OpposingTeamAverageRating - LocalTeamAverageRating)/400.0));

		// Calculate score which varies from 0.0 - 1.0
		// For BiA we're suing a simple system. Win, you get 1.0, lose you get 0.0. 
		// This could be changed to reflect how much you helped your team, or whatever.
		if(LocalPlayerWon)
			Score = 1.0;
		else
			Score = 0.0;

		// Final rating calculation. K * (S - Se)
		outNewEloRating = LocalPlayerStartingRating + int(EloWeightingFactor * (Score - ExpectedRating));
	}

	outNewRating = outNewEloRating + LocalPlayerNewExperience;
	StatLog("          InELORating "$LocalPlayerStartingRating$", OutELORating "$outNewEloRating$", OutRating "$outNewRating);
}

defaultproperties
{
     RemoteRole=ROLE_SimulatedProxy
     bStatic=False
     bNoDelete=False
}