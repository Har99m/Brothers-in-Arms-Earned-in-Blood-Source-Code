//=============================================================================
// WargameSkirmish - New co-op game mode for BIA 1.5
//=============================================================================
class WargameSkirmish extends WargameMultiplayer
    config;

// constants
const NUM_SKILLSETS	= 3;
const MAX_SKILL_LEVEL = 9;
const NUM_DIFFICULTY_LEVELS = 4;
var string SKILLSET_NAMES[NUM_SKILLSETS];

enum SKILLSET
{
	SK_ACCURACY,					// Passed over as SDiff1
	SK_TACTICS,					// Passed over as SDiff2
	SK_SUPPRESSION,					// Passed over as SDiff3
};

enum ESkirmishGameType
{
	SGT_Objective,
	SGT_TimeChallenge,
	SGT_Defense,
	SGT_TourOfDuty,
	SGT_None,
};

// internal state
var ETeamIdentifier		PlayerTeam;		// This keeps track of which team the human players are on
var int					iSkillSets[NUM_SKILLSETS];
var int					iSkillChoice;	// one of the skill levels or custom
var int					iSkillToD;		// tour of duty tier level
var ESkirmishGameType	GameType;
var EUnitType			PlayerRoleChoice[2];
var int					iFireTeams[2];
var int					iFireTeamsCurrent[2];

var int					TimeRemaining;	// victory condition dumps this value here, placed into gri.finalscore when the game is over.

var	array<string>							ToDMapsUS,ToDMapsDE;

function PostBeginPlay()
{
	//log(self $ " WargameSkirmish::PostBeginPlay(): MaxTeams = " $ MaxTeams $ ", MaxTeamSize = " $ MaxTeamSize, 'MP');

	Super.PostBeginPlay();
}

function InitGameReplicationInfo()
{
	Super.InitGameReplicationInfo();
	
	GameReplicationInfo.GameType = GT_SKIRMISH;
}

function int GetSkillLevel()
{
	return iSkillSets[SKILLSET.SK_TACTICS];
}

event InitGame( string Options, out string Error )
{
	local string InOpt;
	local int tempInt;
	//local int test[NUM_SKILLSETS];

	//log(self $ " WargameSkirmish::InitGame(): Options = " $ Options, 'MP');

	super.InitGame( Options, Error );

	if (MaxPlayers == 1)
	{
		bPauseable=True;
	}
    
	// Set the MP fatigue style flag
	Level.m_bMPStyleFatigue = false;
	Level.m_bMPStyleWeapons = false;
	//log(self $ " WargameSkirmish::InitGame(): Level.m_bMPStyleFatigue: "$Level.m_bMPStyleFatigue$ " Level.m_bMPStyleWeapons: " $Level.m_bMPStyleWeapons, 'MP');

	// TODO:  Not passed to us ATM...maybe this turns into a setting to override SkillLevel defined in the LevelInfo?
	InOpt = ParseOption( Options, "Difficulty");
	if( InOpt != "" )
	{
		GameDifficulty = FClamp(int(InOpt), EDifficulty.DIFF_Easy, EDifficulty.DIFF_Authentic);

		Level.DifficultyLevel = EDifficulty(GameDifficulty);
		//log( "WargameSkirmish::InitGame() Applied difficulty=" $ Level.DifficultyLevel );
	}

	GameType = SGT_None;
	InOpt = ParseOption( Options, "SMode" );
	if ( InOpt != "" )
	{
		switch(int(InOpt))
		{
		case 0:
		case 1:
		case 2:
		case 3:
			GameType = ESkirmishGameType(int(InOpt));
			break;
		}
	}
	if ( GameType == SGT_None )
	{
		log( "WargameSkirmish::InitGame() WARNING... INVALID OR MISSING GAME TYPE", 'MP' );
	}
	else
	{
		log( "WargameSkirmish::InitGame() GameType=" $GameType, 'MP' );
	}

	InOpt = ParseOption( Options, "SSkill" );
	if ( InOpt != "" )
		iSkillChoice = int(InOpt);		

	// Save the skill values passed to us (passed over as 0-9 values)
	InOpt = ParseOption( Options, "SDiff1" );
	if (GameType == SGT_TourOfDuty)
	{
		if ( InOpt != "" )
			iSkillToD = int(InOpt);		

		log( "WargameSkirmish::InitGame() Tour of Duty: Tour #"$iSkillToD, 'MP' );
					
		// setup the skills based on what tour the player is on
		switch ( iSkillToD )
		{
			case 1:
				iSkillSets[SKILLSET.SK_ACCURACY] = 0;				
				iSkillSets[SKILLSET.SK_TACTICS] = 0;
				iSkillSets[SKILLSET.SK_SUPPRESSION] = 0;
				break;
			case 2:
				iSkillSets[SKILLSET.SK_ACCURACY] = 2;				
				iSkillSets[SKILLSET.SK_TACTICS] = 1;
				iSkillSets[SKILLSET.SK_SUPPRESSION] = 2;
				break;
			case 3:
				iSkillSets[SKILLSET.SK_ACCURACY] = 4;				
				iSkillSets[SKILLSET.SK_TACTICS] = 2;
				iSkillSets[SKILLSET.SK_SUPPRESSION] = 4;
				break;
			case 4:
				iSkillSets[SKILLSET.SK_ACCURACY] = 6;				
				iSkillSets[SKILLSET.SK_TACTICS] = 3;
				iSkillSets[SKILLSET.SK_SUPPRESSION] = 6;
				break;
			default:
				// Subtract 4 from iSkillToD to figure out how many levels we should add to each skill
				tempInt = iSkillToD - NUM_DIFFICULTY_LEVELS;
				iSkillSets[SKILLSET.SK_ACCURACY] = min( 6 + tempInt, 9/*max accuracy*/ );				
				iSkillSets[SKILLSET.SK_TACTICS] = min( 3 + tempInt, 3/*max tactics*/ );
				iSkillSets[SKILLSET.SK_SUPPRESSION] = min( 6 + tempInt, 9/*max suppression*/ );
				break;
		}
	}
	else
	{
		if ( InOpt != "" )
			iSkillSets[SKILLSET.SK_ACCURACY] = int(InOpt);		

		InOpt = ParseOption( Options, "SDiff2" );
		if ( InOpt != "" )
			iSkillSets[SKILLSET.SK_TACTICS] = int(InOpt);		

		InOpt = ParseOption( Options, "SDiff3" );
		if ( InOpt != "" )
			iSkillSets[SKILLSET.SK_SUPPRESSION] = int(InOpt);		
	}

	InOpt = ParseOption( Options, "ft1" );
	if ( InOpt != "" )
		iFireTeams[0] = int(InOpt);
		
	InOpt = ParseOption( Options, "ft2" );
	if ( InOpt != "" )
		iFireTeams[1] = int(InOpt);
		
	InOpt = ParseOption( Options, "SRole" );
	if ( InOpt != "" )
	{
		if (int(InOpt) == 1)
		{
			log( "WargameSkirmish::InitGame() Roles are Fire/Assault", 'MP' );
			PlayerRoleChoice[0] = UnitType_Base;
			PlayerRoleChoice[1] = UnitType_Assault;
		}
		else
		{
			log( "WargameSkirmish::InitGame() Roles are Assault/Fire", 'MP' );
			PlayerRoleChoice[0] = UnitType_Assault;
			PlayerRoleChoice[1] = UnitType_Base;
		}
	}
	else
	{
		log( "WargameSkirmish::InitGame() WARNING... NO ROLE SPECIFIED", 'MP' );
	}

	log( "WargameSkirmish::InitGame() SkillAccuracy=" $iSkillSets[SKILLSET.SK_ACCURACY]$ " SkillTactics="$iSkillSets[SKILLSET.SK_TACTICS]$" SkillSuppression: "$iSkillSets[SKILLSET.SK_SUPPRESSION], 'MP' );

	//IncrementRandomSkillSet(test);

	// Setup difficulty manager now that we have the skill sets
	Level.DifficultyManager.SetDifficulty(DIFF_Easy);
}

event PlayerController Login
(
    string Portal,
    string Options,
    out string Error
)
{
    local PlayerController NewPlayer;

	NewPlayer = Super.Login(Portal,Options,Error);
	
	NewPlayer.PlayerReplicationInfo.NumLives = 0; 
	
	// set the player's lobby client number if we're a spectator as this is skipped for spectators
    if ( NewPlayer.PlayerReplicationInfo.bOnlySpectator )
		NewPlayer.PlayerReplicationInfo.LobbyClientNum = GetLobbyClientNum();
	
	return NewPlayer;
}

function Logout(controller Exiting)
{
	//Log(self $ " WargameSkirmish::Logout() Controller " $ Exiting $ " is leaving", 'MP');

    Super.Logout(Exiting);
}

function Killed( Controller Killer, Controller Killed, Pawn KilledPawn, class<DamageType> damageType )
{
	local int x;
	local gbxPlayerController CoopPC;
	local gbxPawn gbxKilledPawn, gbxCoopPawn;
	local MultiplayerUnit KilledMPUnit, CoopMPUnit;
	local Unit KilledSubUnit;
	local int KilledNumLivingMembers, CoopNumLivingMembers;
	local int OpenSubUnitIndex;

	//Log( " WargameSkirmish::Killed() Killed: "$Killed$ " KilldedPawn: "$KilledPawn, 'MP' );
	Super.Killed( Killer, Killed, KilledPawn, damageType );

	// Check to see if this was a player that died...if so, reassign any AI guys he has remaining in his unit
	if ( Killed.bIsHumanPlayer )
	{
		//Log( " WargameSkirmish::Killed() Killed controller is a human player!", 'MP' );

		gbxKilledPawn = gbxPawn(KilledPawn);
		KilledMPUnit = MultiplayerUnit(gbxKilledPawn.MyUnit);

		CoopPC = GetNonSpectatingTeammatePlayerController( PlayerController(Killed) );

		if ( CoopPC != None && !CoopPC.IsDead() )
		{
			gbxCoopPawn = gbxPawn(CoopPC.Pawn);
			CoopMPUnit = MultiplayerUnit(gbxCoopPawn.MyUnit);

			KilledNumLivingMembers = KilledMPUnit.GetNumLivingMembers( true );
			CoopNumLivingMembers = CoopMPUnit.GetNumLivingMembers( true );

			//Log( " WargameSkirmish::Killed() CoopPC: "$CoopPC$ " gbxCoopPawn: "$gbxCoopPawn$ " CoopMPUnit: "$CoopMPUnit, 'MP' );
			//Log( " WargameSkirmish::Killed() KilledNumLivingMembers: "$KilledNumLivingMembers$ " CoopNumLivingMembers: " $CoopNumLivingMembers, 'MP' );

			// Are there any AI guys left alive?
			if ( KilledNumLivingMembers > 0 )
			{
				// There are so figure out which sub unit is free under the alive coop player
				if ( CoopNumLivingMembers > 0 )
				{
					if ( CoopMPUnit.SubUnits[0] == None )
						OpenSubUnitIndex = 0;
					else if ( CoopMPUnit.SubUnits[1] == None )
						OpenSubUnitIndex = 1;
					else
						OpenSubUnitIndex = -1;	// What in da hizell?

					//OpenSubUnitIndex
				}

				//log( "WargameSkirmish::Killed() OpenSubUnitIndex: "$OpenSubUnitIndex, 'MP' );

				if ( OpenSubUnitIndex != -1 )
				{
					// attach new doods
					//log( "WargameSkirmish::Killed() KilledMPUnit.NumSubUnits: "$KilledMPUnit.NumSubUnits, 'MP' );

					// Check to see if killed player has any guys remaining
					for ( x = 0; x < KilledMPUnit.NumSubUnits; x++ )
					{
						KilledSubUnit = KilledMPUnit.SubUnits[x];

						//log( "WargameSkirmish::Killed() KilledSubUnit: " $KilledSubUnit, 'MP' );

						if ( KilledSubUnit != None )
						{
							// Remove sub unit and add to coop player
							//log( "WargameSkirmish::Killed() KilledMPUnit.NumSubUnits before removal: " $KilledMPUnit.NumSubUnits, 'MP' );
							KilledMPUnit.RemoveSubUnit( KilledSubUnit );
							//log( "WargameSkirmish::Killed() KilledMPUnit.NumSubUnits after removal: " $KilledMPUnit.NumSubUnits, 'MP' );
							//log( "WargameSkirmish::Killed() CoopMPUnit.NumSubUnits before removal: " $CoopMPUnit.NumSubUnits, 'MP' );
							CoopMPUnit.AddSubUnit( KilledSubUnit );
							//log( "WargameSkirmish::Killed() CoopMPUnit.NumSubUnits before removal: " $CoopMPUnit.NumSubUnits, 'MP' );
							break;
						}
					}

					//Log( self$ " WargameSkirmish::Killed() Incrementing iReplicatedReinforcements variable of Unit so effect happens on client.", 'MP');	
					CoopMPUnit.SubUnits[OpenSubUnitIndex].iReplicatedReinforcements++;
				}
			}
			/*else
			{
				log( "WargameSkirmish::Killed() KillPawn doesn't have any living members in his unit!", 'MP' );
			}*/
		}

		// Human player was killed
		// Notify registered victory conditions 
		for( x = 0; x < VictoryConditionsToNotifyOnKilledEvent.Length; ++x )
		{
			//log( "WargameSkirmish::Killed() About to notify VC: "$VictoryConditionsToNotifyOnKilledEvent[x], 'MP' );
			VictoryConditionsToNotifyOnKilledEvent[x].NotifyPlayerCasualty( KilledPawn );		
		}
	}	
	else
	{
		// AI player was killed
		//log( "WargameSkirmish::Killed() Killed controller is an AI player!", 'MP' );

		// Notify registered victory conditions
		for( x = 0; x < VictoryConditionsToNotifyOnKilledEvent.Length; ++x )
		{
			//log( "WargameSkirmish::Killed() About to notify VC: "$VictoryConditionsToNotifyOnKilledEvent[x], 'MP' );
			VictoryConditionsToNotifyOnKilledEvent[x].NotifyAICasualty( KilledPawn, Killer.Pawn );
		}
	}
}

function int GetWavesScore()
{
	local PlayerController PC;
    local int score;
	
    for (PC=Level.PlayerControllerList; PC!=None; PC=PC.NextPlayerController )
	{
        if ( PC.PlayerReplicationInfo != None )
		{
			if (!PC.PlayerReplicationInfo.bOnlySpectator)
			{
				if (PC.PlayerReplicationInfo.PlayerID == 0)
				{
					score = PC.PlayerReplicationInfo.WavesScore;
					break;
				}
			}
		}
	}

	return Max(0,score-1);
}

function int GetTotalKills()
{
	local PlayerController PC;
    local int score, i;
	
    for (PC=Level.PlayerControllerList; PC!=None; PC=PC.NextPlayerController )
	{
        if ( PC.PlayerReplicationInfo != None )
		{
			if (!PC.PlayerReplicationInfo.bOnlySpectator)
			{
				score += PC.PlayerReplicationInfo.Score;
				for (i=0; i<GameReplicationInfo.URIArray.Length; i++)
				{
					if (GameReplicationInfo.URIArray[i].BelongsToPlayer(PC.PlayerReplicationInfo))
					{
						score += GameReplicationInfo.URIArray[i].Score;
					}
				}
			}
		}
	}

	return score;
}

function EndGame(PlayerReplicationInfo Winner, string Reason )
{
//	local	PlayerController	aPlayer;
	
	// GBX:PAD: If the game is paused, we need to make sure to unpause it here or it will hose down the ending game
	// logic.
	if (bPauseable && (Level.Pauser != None))
	{
		Level.GetLocalPlayerController().SetPause( false );
	}
	
	Super.EndGame(Winner, Reason);

	// clear from sentinel
	GameReplicationInfo.FinalScore = 0;
	GameReplicationInfo.TotalKills = GetTotalKills();
	GameReplicationInfo.Skirmish_Mode = GameType;
	GameReplicationInfo.Skirmish_Skill = iSkillChoice;

	switch(int(GameType))
	{
	case 0:	// SGT_Objective
		break;
	case 1:	// SGT_TimeChallenge
		GameReplicationInfo.FinalScore = TimeRemaining;
		break;
	case 2:	// SGT_Defense
		GameReplicationInfo.FinalScore = GetWavesScore();
		break;
	case 3:	// SGT_TourOfDuty
		GameReplicationInfo.NextMapName = FindNextToDMap();
		GameReplicationInfo.FinalScore = iSkillToD;
		break;
	}

// GBX:PAD: The skirmish end game fade is a "potential" TCR violation, so lets remove it and not take the chance.
//	for(aPlayer = Level.PlayerControllerList; aPlayer != None; aPlayer = aPlayer.NextPlayerController)
//	{
//		aPlayer.FadePlayerScreen( 1, 2.0, true );
//	}
}

//
// Restart a player.
// Overridden because they don't want the ability to field promote in skirmish
//
function RestartPlayer( Controller aPlayer )
{
	//log(self $ " WargameSkirmish::RestartPlayer(): aPlayer = " $ aPlayer $ ", aPlayer.PreviousPawnClass = " $ aPlayer.PreviousPawnClass, 'MP');

	//If this is our first restart then spawn the player normally, otherwise the game is over
	if (aPlayer.PreviousPawnClass == NONE)
	{
		//log(self $ " WargameSkirmish::RestartPlayer(): First restart, spawning player normally.", 'MP');
		CreatePlayer(aPlayer, PlayerCreationMode_FromScratch);
	}
	else
	{
		//log(self$ " WargameSkirmish::RestartPlayer() moving to spectating state.");
		WargamePlayerController(aPlayer).ServerSpectate();
		
	}
	
	//log(self $ " WargameSkirmish::RestartPlayer() end: aPlayer.Pawn = " $ aPlayer.Pawn, 'MP');
}

auto state PreMatch
{
	function TeamsAssignPlayersBasedOnLobbySettings()
	{
		local XBoxAddr EmptyAddr;
		local PlayerController PC;
		local ETeamIdentifier desiredTeam;
        local int desiredTeamId;
		local int voiceChannel;
		local int index, playerindex;
		local gbxDisplayList.EMissionGameType GameType;
		
		// set up the teams
		log(self $ " WargameSkirmish::TeamsAssignPlayersBasedOnLobbySettings(): Setting up teams. NumPlayers: "$NumPlayers, 'MP');
        for (PC=Level.PlayerControllerList; PC!=None; PC=PC.NextPlayerController )
		{
            if ( PC.PlayerReplicationInfo != None )
			{
				if (!PC.PlayerReplicationInfo.bOnlySpectator)
				{
					//Get the desired team and desiredTeamId
					
					// set team 
					index = class'Gameplay.gbxMPMissionList'.static.FindMapIndex(PC.Level.GetLevelFileName());
					GameType = class'Gameplay.gbxMPMissionList'.static.GetGameType(index);
					
					if ( GameType == MGT_Skirmish_DE )
						desiredTeam = ETeamIdentifier.TEAM_German;
					else
						desiredTeam = ETeamIdentifier.TEAM_US;
						
					// TODO: Remove hardcoded roles
//					desiredTeamId = PC.PlayerReplicationInfo.LobbyGetPlayerTeamRole();
					playerindex = PC.PlayerReplicationInfo.PlayerID;
					if (playerindex > 1)
					{
						playerindex = 1;
					}
					desiredTeamId = PlayerRoleChoice[playerindex];

					//Enforce the team selection.
					log("     Player = " $ PC $ ", requesting team = " $ desiredTeam $ ", teamRole = " $ desiredTeamId, 'MP');
					ChangeTeamMP(PC, desiredTeam, false, desiredTeamId);
				}
					
				// close their lobby
				PC.ClientCloseMenu(true,,true);

				if (!PC.PlayerReplicationInfo.bOnlySpectator)
				{
					//Set voice chat for in game play.
					if (NumPlayers <= 2)
					{
						//With two or less players everyone can still talk to everyone else.
						voiceChannel = VoiceChannelAllPlayers;
					}
					else
					{
						//With more than two players in the game players can only chat with their teammates.
						if (desiredTeam == ETeamIdentifier.TEAM_US)
						{
							voiceChannel = VoiceChannelUS;
						}
						else
						{
							voiceChannel = VoiceChannelGerman;
						}
					}

					PC.ServerChangeChannel(PC, EmptyAddr, 0, -VoiceChannel - 4);
				}
			}
		}

		PlayerTeam = desiredTeam;
	}
}

State MatchOver
{
	function MoveToDebriefing(PlayerController PC)
	{
		PC.ClientLateJoinToDebrefing('LateJoinToDebrefing_Skirmish');
	}
}

State MatchOver_Lobby extends MatchOver
{
	function BeginState()
	{
		local PlayerController PC;
		log("PlayerController" @self @"entering MatchOver_Lobby state", 'guilog');

		Super.BeginState();

		// move existing players
        for (PC=Level.PlayerControllerList; PC!=None; PC=PC.NextPlayerController )
		{
            if ( PC.PlayerReplicationInfo != None )
			{
				MoveToDebriefing(PC);
			}
		}
	}
	function MoveToDebriefing(PlayerController PC)
	{
		PC.ClientLateJoinToDebrefing('LateJoinToDebrefing_SkirmishLobby');
	}
}

// Returns skill values zero based (0-9)
function int GetSkillValue(int skill)
{
	//Log( " WargameSkirmish::GetSkillValue()", 'MP' );

	return iSkillSets[SKILLSET(skill)];
}

// Returns skill values zero based (0-9)
function GetSkillValues(out int skillSets[NUM_SKILLSETS])
{
	local int i;
	//Log( " WargameSkirmish::GetSkillValues()", 'MP' );

	for(i=0; i<NUM_SKILLSETS; i++)
	{
		skillSets[i] = iSkillSets[i];
	}
}

function DoIncrement( int iRand )
{
	local int i;
	
	for( i=0; i<NUM_SKILLSETS; i++ )
	{
		if ( iSkillSets[i] != MAX_SKILL_LEVEL )
		{
			if ( GameType != SGT_Defense || i != SKILLSET.SK_TACTICS )
			{
				if ( iRand == 0 )
				{
					// This is the skill we're bumping up
					Log( " WargameSkirmish::DoIncrement() Incrementing "$SKILLSET_NAMES[i]$" skill by 1.", 'MP' );
					iSkillSets[i]++;
					break;
				}
				--iRand;
			}
		}
	}
}

// For the time being, this function works by randomly adding 1 skill to one of the non-maxed out skillsets
function IncrementRandomSkillSet()
{
	local int i, iRand, iTweakableSkillSets;
	local PlayerController PC;
	Log( " WargameSkirmish::IncrementRandomSkillSet()", 'MP' );

	// Are we in defense mode?  If so,w e don't increment tactical skill because it has no use in defense gametype.
	if ( GameType == SGT_Defense )
	{
/*
		// hard mode increments all skill by one for each wave, easy mode only does one skill
		if ( Level.bDefenseDiffHard )	
		{
			Log( " WargameSkirmish::IncrementRandomSkillSet() HARD DEFENSE MODE.", 'MP' );			
			for( i=0; i<NUM_SKILLSETS; i++ )
			{
				if ( iSkillSets[i] != MAX_SKILL_LEVEL && i != SKILLSET.SK_TACTICS )
				{
					// This is the skill we're bumping up
					Log( " WargameSkirmish::IncrementRandomSkillSet() Incrementing "$SKILLSET_NAMES[i]$" skill by 1.", 'MP' );
					iSkillSets[i]++;
				}
			}
			
			// Skip the condition down below
			iTweakableSkillSets = 0;
		}
		else
		{
*/
			Log( " WargameSkirmish::IncrementRandomSkillSet() EASY DEFENSE MODE.", 'MP' );			
			// How many skillsets are *not* maxed out?
			for( i=0; i<NUM_SKILLSETS; i++ )
			{
				if ( iSkillSets[i] != MAX_SKILL_LEVEL && i != SKILLSET.SK_TACTICS )
					iTweakableSkillSets++;
			}
//		}
	}
	else
	{
		// How many skillsets are *not* maxed out?
		for( i=0; i<NUM_SKILLSETS; i++ )
		{
			if ( iSkillSets[i] < MAX_SKILL_LEVEL )
				iTweakableSkillSets++;
		}
	}

	Log( " WargameSkirmish::IncrementRandomSkillSet() iTweakableSkillSets="$iTweakableSkillSets, 'MP' );

	if ( iTweakableSkillSets > 0 )
	{
		// Randomly picking one to modify is a little weird because the array could be out of order as far as which skillsets are maxed out
		// Ex. array[0] = 8, array[1] = 10, array[2] = 8  The number returned from Rand() will be used to count through the array skipping skillsets
		// that are maxed out along the way.
		iRand = Rand( iTweakableSkillSets );

		DoIncrement( iRand );

		//Log( " WargameSkirmish::IncrementRandomSkillSet() New skill sets are: accuracy="$iSkillSets[0]$" tactics="$iSkillSets[1]$" suppression="$iSkillSets[2], 'MP' );
	}
	else
	{
		// TODO:  What's the plan when a player has reached maximum?  Select a new skill level for LevelInfo.SkillLevel and reset skillsets back to predefined values?
		//Log( " WargameSkirmish::IncrementRandomSkillSet() All skillsets have reached their maximum!", 'MP' );
	}

	Log( " WargameSkirmish::IncrementRandomSkillSet() New skill sets are: accuracy="$iSkillSets[0]$" tactics="$iSkillSets[1]$" suppression="$iSkillSets[2], 'MP' );

	PC = Level.GetLocalPlayerController();

	if ( PC != None )
	{
		PC.GameReplicationInfo.Skirmish_Skills[0] = iSkillSets[0];
		PC.GameReplicationInfo.Skirmish_Skills[1] = iSkillSets[1];
		PC.GameReplicationInfo.Skirmish_Skills[2] = iSkillSets[2];
	}

	// Notify the difficulty manager
	Level.DifficultyManager.SetDifficulty(DIFF_Easy);
}

function bool IsPawnOnSameTeamAsPlayer(Pawn p)
{
	local bool bSame;
	//Log( " WargameSkirmish::IsPawnOnSameTeamAsPlayer() p.PawnTeam="$p.PawnTeam, 'MP' );
	
	if ( p != None )
	{
		if ( p.PawnTeam == PlayerTeam )
			bSame = true;
	}

	//Log( " WargameSkirmish::IsPawnOnSameTeamAsPlayer() bSame="$bSame, 'MP' );

	return bSame;
}

function bool IsPawnOnSameTeamAsPlayerByEnum(ETeamIdentifier team)
{
	local bool bSame;
	//Log( " WargameSkirmish::IsPawnOnSameTeamAsPlayerByEnum() team="$team, 'MP' );

	if ( team == PlayerTeam )
		bSame = true;

	//Log( " WargameSkirmish::IsPawnOnSameTeamAsPlayerByEnum() bSame="$bSame, 'MP' );

	return bSame;
}

/* Rate whether player should choose this NavigationPoint as its start
default implementation is for single player game
*/
function float RatePlayerStart(NavigationPoint N, byte Team, Controller Player, int nCheckpointID)
{
    local gbxMPPlayerStart P;
    local int playerindex, desiredTeamId;

	P = gbxMPPlayerStart(N);
	if ( P != None )
	{
		if ((GameType == SGT_Defense) && P.bNotInDefense)
		{
			return 0;
		}
		if (((GameType == SGT_Objective) || (GameType == SGT_TourOfDuty)) && P.bNotInObjective)
		{
			return 0;
		}
		if ((GameType == SGT_TimeChallenge) && P.bNotInTimed)
		{
			return 0;
		}
		playerindex = Player.PlayerReplicationInfo.PlayerID;
		if (playerindex > 1)
		{
			playerindex = 1;
		}
		desiredTeamId = PlayerRoleChoice[playerindex];
		if ((desiredTeamId == 0) &&
			(P.TeamMemberID == MEMBER_One) &&
			(P.m_nCheckpointID == nCheckpointID))
		{
			// GBX:PAD: This is a hack to not make the spawn points screw up for now when running timed mode.
			if ((GameType == SGT_TimeChallenge) && P.bNotInDefense)
			{
				return 1001;
			}
			return 1000;
		}
		if ((desiredTeamId == 1) &&
			(P.TeamMemberID == MEMBER_Two) &&
			(P.m_nCheckpointID == nCheckpointID))
		{
			// GBX:PAD: This is a hack to not make the spawn points screw up for now when running timed mode.
			if ((GameType == SGT_TimeChallenge) && P.bNotInDefense)
			{
				return 1001;
			}
			return 1000;
		}
	}
	return 0;
}

function UpdateFireTeamCount()
{
	local PlayerController	PC;
	local InfantryUSA		aPawn;
	local Unit ledUnit, tempUnit;
	local int	nIdx, nIdx2;
	local int	playerindex, teamSize;
	
	iFireTeamsCurrent[0] = 0;
	iFireTeamsCurrent[1] = 0;
	
	if ( PlayerTeam == TEAM_German )
	    teamSize = GetTeam(TEAM_German).Size;
	else 
	    teamSize = GetTeam(TEAM_US).Size;
	    
    for (PC=Level.PlayerControllerList; PC!=None; PC=PC.NextPlayerController )
	{
		playerindex = PC.PlayerReplicationInfo.PlayerID;
		if (playerindex > 1)
		{
			playerindex = 1;
		}
		foreach DynamicActors( class'InfantryUSA', aPawn )
		{
			if (aPawn.Controller.IsA('PlayerController'))
			{
				continue;
			}
			if (aPawn.IsDead())
			{
				continue;
			}
			if (aPawn.SameTeamAs( PC.Pawn ))
			{
				ledUnit = gbxPlayerController(PC).GetPlayerLedUnit();
				if (ledUnit==None)
					return;

				for(nIdx = 0; nIdx < ledUnit.MAX_SUBUNITS; nIdx++)
				{
					tempUnit = ledUnit.SubUnits[ nIdx ];
					if (tempUnit == None)
					{
						continue;
					}
					if (tempUnit.NumMembers == 0)
						continue;
					for(nIdx2 = 0; nIdx2 < tempUnit.MAX_MEMBERS; nIdx2++)
					{
						if (tempUnit.Members[nIdx2] == aPawn)
						{
//							if (NumPlayers == 1)
//							{
								if (tempUnit.UnitType == UnitType_Assault)
								{
									iFireTeamsCurrent[0] = iFireTeamsCurrent[0] + 1;
								}
								else
								{
									iFireTeamsCurrent[1] = iFireTeamsCurrent[1] + 1;
								}
//							}
//							else
//							{
//								iFireTeamsCurrent[playerindex] = iFireTeamsCurrent[playerindex] + 1;
//							}
						}
					}
				}	
			}
		}
	}
}

function string GetRulesString(optional bool bContinue)
{
	local string result;
	local int    nCheckpointID;
	local GameProfile gProfile;

	result = "?SMode=" $String(int(GameType));

	if (PlayerRoleChoice[0] == UnitType_Base)
		result = result $ "?SRole=1";
	else
		result = result $ "?SRole=0";

	result = result $ "?SSkill=" $iSkillChoice;

	if (GameType == SGT_TourOfDuty)
	{
		result = result $ "?SDiff1=" $iSkillToD;

		if (bContinue)
			result = result $ "?" $BuildFireTeamString();
	}
	else
	{
		if (GameType != SGT_Defense)
		{
			result = result
				$ "?SDiff1=" $iSkillSets[SKILLSET.SK_ACCURACY]
				$ "?SDiff2=" $iSkillSets[SKILLSET.SK_TACTICS]
				$ "?SDiff3=" $iSkillSets[SKILLSET.SK_SUPPRESSION];
		}
		else
		{
			result = result
				$ "?SDiff1=0"
				$ "?SDiff2=0"
				$ "?SDiff3=0";
		}
	}
	
	nCheckpointID = Level.MissionManager.SkirmishLastSavedCheckpointID();
	if ((GameType == SGT_Objective) && (nCheckpointID > 0))
	{
		// increment the reload count
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		Level.MissionManager.CachedGameProfile.SkirmishIncrementCheckpointReload();
		if (gProfile != None)
		{
			Level.MissionManager.UncacheGameProfile( gProfile );
		}
		class'GameProfile'.Static.UnloadProfile( Level, gProfile, true );

		result = result $ "?Checkpoint=" $nCheckpointID;
	}

	return result;
}

function string BuildFireTeamString()
{
	local string szStr;

	if (GameType == SGT_TourOfDuty)
	{
		UpdateFireTeamCount();
		
		szStr = "ft1="$iFireTeamsCurrent[0]$"?ft2="$iFireTeamsCurrent[1];

		return szStr;
	}
	return "";
}

simulated function CharacterSetup.EMPCharacterTypes GetCharacterType( Controller aPlayer )
{
	local gbxPlayerController gbxPC;

	log( "WargameSkirmish::GetCharacterType() - aPlayer=" $ aPlayer, 'RSC' );

	gbxPC=gbxPlayerController(Level.GetLocalPlayerController());
	
	//log( "WargameSkirmish::GetCharacterType() - gbxPC=" $ gbxPC, 'RSC' );
	//log( "WargameSkirmish::GetCharacterType() - gbxPC.bUseGermanAccent=" $ gbxPC.bUseGermanAccent, 'RSC' );

	if (!(aPlayer.bIsPlayer) || gbxPC == None )
	{
		log( "WargameSkirmish::GetCharacterType() - returned SKCharUSC, gbxPC=" $ gbxPC, 'RSC' );
		return SKCharUSC;
	}
	else
	{
			if (aPlayer.PlayerReplicationInfo.TeamID == 0)
			{
				if (aPlayer.PlayerReplicationInfo.Team.TeamIndex == 1)
				{
				log( "WargameSkirmish::GetCharacterType() - returned SKHartsock", 'RSC' );
				return SKBaker;
			}
			else
			{
				if( gbxPC.bUseGermanAccent )
				{
					//log( "WargameSkirmish::GetCharacterType() - returned SKHansEG", 'RSC' );
					return SKHansDE;	// removing German Accents
					//return SKHansEG;
				}
				else
				{
					//log( "WargameSkirmish::GetCharacterType() - returned SKHansDE", 'RSC' );
					return SKHansDE;
				}
				}
			}
			else
			{
				if (aPlayer.PlayerReplicationInfo.Team.TeamIndex == 1)
				{
				log( "WargameSkirmish::GetCharacterType() - returned SKBaker", 'RSC' );
				return SKHartsock;
			}
			else
			{
				if( gbxPC.bUseGermanAccent )
				{
					//log( "WargameSkirmish::GetCharacterType() - returned SKFransEG", 'RSC' );
					return SKFransDE;	// removing German Accents
					//return SKFransEG;
				}
				else
				{
					//log( "WargameSkirmish::GetCharacterType() - returned SKFransDE", 'RSC' );
					return SKFransDE;
				}
				}
			}
	}

	log( "WargameSkirmish::GetCharacterType() - returned SKCharUSC", 'RSC' );
	return SKCharUSC;
}

function string FindNextToDMap(optional bool bGetFirstMission)
{
	local int i;
	local gbxMPMissionList.EMissionGameType GameType;

	i = class'Gameplay.gbxMPMissionList'.static.FindMapIndex(Level.GetLevelFileName());
	GameType = class'Gameplay.gbxMPMissionList'.static.GetGameType(i);

	if (bGetFirstMission)
		return GetNextToDMap( GameType != MGT_Skirmish_DE);
	else
		return GetNextToDMap( GameType != MGT_Skirmish_DE, Level.GetLevelFileName() );
}

static function string GetNextToDMap(bool bWantUS, optional string currentMap)
{
	local array<string> list;
	local string result;
	local int i;

	if (bWantUS)
		list = default.ToDMapsUS;
	else
		list = default.ToDMapsDE;

	if (currentMap == "")
	{
		result = list[0];
	}
	else
	{
		for (i=0; i<list.Length; i++)
		{
			if (currentMap ~= list[i])
				break;
		}

		i++;
		if (i < list.Length)
			result = list[i];
	}

	return result;
}

function bool CanUseCheckpoints( int nCheckpointID )
{
	return (GameType == SGT_Objective);
}

function SaveCheckpointID( int nCheckpointID )
{
	Level.MissionManager.SkirmishSaveCheckpointID( nCheckpointID );
}

function ClearCachedValues()
{
	Level.MissionManager.SkirmishClearCachedValues();
}

function bool GetCachedValue( name szValueName, out int nValue )
{
	return Level.MissionManager.SkirmishGetCachedValue( szValueName, nValue );
}

function LoadCheckpointInLevel( int nCheckpointID, optional name szPreSaveTrigger, optional name szPostSaveTrigger )
{
	local PlayerController		aPlayer, aServerPlayer;
	local gbxPlayerController	agbxPlayer;
	local NavigationPoint		startSpot;
	local int					debugcheckpoint, i, j;
	local gbxCharacterSpawner	anAIStart;
	local gbxMPPlayerStart		aPlayerStart;
	local gbxFireTeamSpawnControllerSkirmish	aTeamSpawner;
	local gbxPawn				aPawn, livePawn, deadPawn;
	local MultiplayerUnit		aUnit, aSubUnit;
	local Pickup				aMcGuffin;

	debugcheckpoint = Level.SkirmishDebugCheckpointID;
	Level.SkirmishDebugCheckpointID = nCheckpointID;
	for( aPlayer = Level.PlayerControllerList; aPlayer != None; aPlayer = aPlayer.NextPlayerController )
	{
		agbxPlayer = gbxPlayerController(aPlayer);
		if ( Viewport(aPlayer.Player) != None )
		{
			aServerPlayer = aPlayer;
		}
		if (aPlayer.PlayerReplicationInfo.bIsSpectator || (aPlayer.Pawn == None) || aPlayer.Pawn.IsDead())
		{
		    aPlayer.PlayerReplicationInfo.bOutOfLives = false;
		    aPlayer.PlayerReplicationInfo.NumLives = 1;
		    aPlayer.PlayerReplicationInfo.bIsSpectator = false;
		    aPlayer.PlayerReplicationInfo.bOnlySpectator = false;
			agbxPlayer.SkirmishEndFieldPromotion();
			CreatePlayer(aPlayer, PlayerCreationMode_FromScratch);
			aPlayer.ServerReStartPlayer();
			aPawn = gbxPawn(aPlayer.Pawn);
			if ((aUnit != None) && (aPawn != None) && (livePawn != None))
			{
				livePawn.MyUnit.RemoveSubUnit( aUnit );
				aPawn.MyUnit.AddSubUnit( aUnit );
			}
			else
			{
				deadPawn = gbxPawn(aPlayer.Pawn);
			}
			foreach DynamicActors( class'Pickup', aMcGuffin )
			{
				if (aMcGuffin.IsA('gbxMcGuffinPickup') && (aMcGuffin.Instigator == None))
				{
					aMcGuffin.SetLocation( aPawn.Location );
				}
			}
		}
		else
		{
			startSpot = FindPlayerStart(aPlayer, aPlayer.PlayerReplicationInfo.Team.TeamIndex);
			aPlayer.Pawn.SetLocation(startSpot.Location);
			aPlayer.Pawn.SetRotation(startSpot.Rotation);
			livePawn = gbxPawn(aPlayer.Pawn);
			for( i = 0; i < livePawn.MyUnit.NumSubUnits; i++ )
			{
				aSubUnit = MultiplayerUnit(livePawn.MyUnit.SubUnits[i]);
				if (aSubUnit != None)
				{
					if (!(livePawn.IsSameFireTeamType( aSubUnit )))
					{
						aUnit = aSubUnit;
					}
					for( j = 0; j < aSubUnit.NumMembers; j++ )
					{
						aPawn = aSubUnit.Members[j];
						if (aPawn != None)
						{
							aPlayerStart = gbxMPPlayerStart(startSpot);
							if (aPlayerStart != None)
							{
								foreach DynamicActors( class'gbxFireTeamSpawnControllerSkirmish', aTeamSpawner, startSpot.event )
								{
									if (aPawn.GetFireTeamType() == EUnitType.UnitType_Assault)
									{
										foreach DynamicActors( class'gbxCharacterSpawner', anAIStart, aTeamSpawner.SoloAssaultTeam )
										{
											if (anAIStart.bSpawnDisabled)
											{
												continue;
											}
											aPawn.SetLocation( anAIStart.Location );
											aPawn.SetRotation( anAIStart.Rotation );
											aPawn.SetPhysics( PHYS_Falling );
											anAIStart.bSpawnDisabled = true;
											break;
										}
									}
									else if (aPawn.GetFireTeamType() == EUnitType.UnitType_Base)
									{
										foreach DynamicActors( class'gbxCharacterSpawner', anAIStart, aTeamSpawner.SoloBaseOfFireTeam )
										{
											if (anAIStart.bSpawnDisabled)
											{
												continue;
											}
											aPawn.SetLocation( anAIStart.Location );
											aPawn.SetRotation( anAIStart.Rotation );
											aPawn.SetPhysics( PHYS_Falling );
											anAIStart.bSpawnDisabled = true;
											break;
										}
									}
								}
							}
						}
					}
				}
			}
			if ((aUnit != None) && (deadPawn != None) && (livePawn != None))
			{
				livePawn.MyUnit.RemoveSubUnit( aUnit );
				deadPawn.MyUnit.AddSubUnit( aUnit );
			}
		}
	}
	
	Level.SkirmishDebugCheckpointID = debugcheckpoint;
}

function Pawn CreatePlayer( Controller aPlayer, EPlayerCreationMode creationMode, optional Vector location, optional Rotator rotation )
{
	local	Pawn	aPawn;
	
	aPawn = Super.CreatePlayer( aPlayer, creationMode, location, rotation );
	if ((aPawn != None) && (PlayerController(aPlayer) != None))
	{
		PlayerController(aPlayer).FadePlayerScreen( 2, 2.0, false );
	}
	
	return aPawn;
}
/*
// This function is called by the game engine to determine if an Actor can be spectated upon
// when the player is in the Spectating state.
function bool CanSpectate( PlayerController Viewer, bool bOnlySpectator, actor ViewTarget )
{
	local bool rslt;
	local InfantryUSA aiGuy;
	local Controller C;

	if ( ViewTarget == None || Controller(ViewTarget) == None)
	{
		Log("WargameMultiplayer::CanSpectate ViewTarget == None!!", 'PSV');
		return false;
	}

	rslt = false;

	C = Controller(ViewTarget);
	if (C.Pawn != None)
	{
		if ( Viewer.IsSpectating() )
		{
			// Make sure the target is alive...
			if ( C.Pawn.IsDead() )
			{
				rslt = false;
			}
			else
			{
				rslt = true;
			}
		}

		// Bug 4147: Only allow players to spectate pawns on the same team
		if (Viewer.PlayerReplicationInfo.Team != None && (Viewer.PlayerReplicationInfo.Team.TeamIndex != C.Pawn.PawnTeam) )
		{
			rslt = false;
		}
	}

	return rslt;
}
*/
defaultproperties
{
    SKILLSET_NAMES[0] = "Accuracy"
	SKILLSET_NAMES[1] = "Tactics"
	SKILLSET_NAMES[2] = "Suppression"
	
	iFireTeams[0]=-1
	iFireTeams[1]=-1
 
	ScoreBoardType="gbxMP.WargameSkirmishScoreboard"

	ToDMapsUS=("SKR_US_Bunker","SKR_US_BrokenTanks","SKR_US_SniperHill","SKR_US_Railyard","SKR_US_TakingTheHill")
	ToDMapsDE=("SKR_DE_DDayDrop","SKR_DE_Hamlet","SKR_DE_Warehouse","SKR_DE_HoldingTheLine","SKR_DE_CityFighting")
}