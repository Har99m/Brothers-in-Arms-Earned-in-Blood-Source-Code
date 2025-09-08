//=============================================================================
// WargameGameInfo
// GBX:PAD: FIX ME: This is currently a confusing mess and needs to be revised.
//=============================================================================
class WargameGameInfo extends WargameMPGameInfo
    config;



//#exec OBJ LOAD FILE=teamsymbols_ut2003.utx
//#exec OBJ LOAD File=announcermain.uax

var int NumRounds;
var globalconfig int NetWait;       // time to wait for players in netgames w/ bNetReady (typically team games)
var globalconfig int MinNetPlayers; // how many players must join before net game will start
var globalconfig int RestartWait;

// client game rendering options
var globalconfig bool bNoCoronas;					// don't display team coronas on player shoulders
var globalconfig bool bForceDefaultCharacter;		// all characters shown using default (jugg male) mesh

var globalconfig bool bTournament;  // number of players must equal maxplayers for game to start
var config bool bPlayersMustBeReady;// players must confirm ready for game to start
var config bool bForceRespawn;
var config bool bAdjustSkill;
var bool	bAllowTrans;
var bool    bWaitForNetPlayers;     // wait until more than MinNetPlayers players have joined before starting match
var bool    bMustJoinBeforeStart;   // players can only spectate if they join after the game starts
var bool	bFirstBlood;
var bool	bQuickStart;
var bool	bStartedCountDown;
var bool	bFinalStartup;
var bool	bOverTimeBroadcast;
var bool	bKillBots;
var bool    bCustomBots;

var byte StartupStage;              // what startup message to display
var int RemainingTime, ElapsedTime;
var int CountDown;
var float AdjustedDifficulty;
var int PlayerKills, PlayerDeaths;
var class<LevelGameRules> LevelRulesClass;
var LevelGameRules LevelRules;		// level designer overriding of game settings (hook for mod authors)
var config float SpawnProtectionTime;
var WargameTeamInfo EnemyRoster;
var string EnemyRosterName;
var string DefaultEnemyRosterClass;

var config float	FriendlyFireScale; //scale friendly fire damage by this value

// Bot related info
var     int         RemainingBots;
var     int         InitialBots;

var NavigationPoint LastPlayerStartSpot;    // last place player looking for start spot started from
var NavigationPoint LastStartSpot;          // last place any player started from

var     int         NameNumber;             // append to ensure unique name if duplicate player name change requested

var int             EndMessageWait;         // wait before playing which team won the match
var transient int   EndMessageCounter;      // end message counter
//DHW+ No longer used
//var Sound           EndGameSound[2];        // end game sounds
//var Sound AltEndGameSound[2];
//DHW-
var int             SinglePlayerWait;       // single-player wait delay before auto-returning to menus

var globalconfig string NamePrefixes[10];		// for bots with same name
var globalconfig string NameSuffixes[10];		// for bots with same name

var actor EndGameFocus;
var PlayerController StandalonePlayer;
var config int DefaultMaxLives;
var config int LateEntryLives;	// defines how many lives in a player can still join

var array<gbxPlayerController>		m_aPlayersNeedingUbiComValidation;

// mc - localized PlayInfo descriptions & extra info
var private localized string DMPropsDisplayText[10];

var() float ADR_Kill;
var() float ADR_MajorKill;
var() float ADR_MinorError;
var() float ADR_MinorBonus;
var() float ADR_KillTeamMate;

function PostBeginPlay()
{
	NameNumber = rand(10);

    Super.PostBeginPlay();
    GameReplicationInfo.RemainingTime = RemainingTime;
    InitTeamSymbols();
//    GetBotTeam(InitialBots);
//    if ( FIXME LoadingSinglePlayerLadderMatch )
//		OverrideInitialBots();

	if (m_aPlayersNeedingUbiComValidation.Length > 0 )
	{
		m_aPlayersNeedingUbiComValidation.Remove( 0, m_aPlayersNeedingUbiComValidation.Length);
	}
}

function OverrideInitialBots()
{
	InitialBots = GetBotTeam().OverrideInitialBots(InitialBots,None);
}

event PreLogin
(
    string Options,
    string Address,
    out string Error,
    out string FailCode
)
{
	local controller C;

	Super.PreLogin(Options,Address,Error,FailCode);
	if ( (Error == "") && (FailCode == "") && (MaxLives > 0) )
	{
		// check that game isn't too far along
		for ( C=Level.ControllerList; C!=None; C=C.NextController )
		{
			if ( (C.PlayerReplicationInfo != None) && (C.PlayerReplicationInfo.NumLives > 1) )
			{
				Error = "LastManStanding game already in progress";
				FailCode = "GAMESTARTED";
				return;
			}
		}
	}
}

/* Reset()
reset actor to initial state - used when restarting level without reloading.
*/
function Reset()
{
    Super.Reset();
    ElapsedTime = NetWait - 3;
    bWaitForNetPlayers = ( Level.NetMode != NM_StandAlone );
	bStartedCountDown = false;
	bFinalStartup = false;
    CountDown = Default.Countdown;
    RemainingTime = 60 * TimeLimit;
    GotoState('PendingMatch');
}

/* CheckReady()
If tournament game, make sure that there is a valid game winning criterion
*/
function CheckReady()
{
    if ( (GoalScore == 0) && (TimeLimit == 0) )
    {
        TimeLimit = 20;
        RemainingTime = 60 * TimeLimit;
    }
}

// Monitor killed messages for fraglimit
function Killed( Controller Killer, Controller Killed, Pawn KilledPawn, class<DamageType> damageType )
{
	local bool bEnemyKill;

	bEnemyKill = ( !bTeamGame || ((Killer != None) && (Killer != Killed) && (Killed != None)
								&& (Killer.PlayerReplicationInfo != None) && (Killed.PlayerReplicationInfo != None)
								&& (Killer.PlayerReplicationInfo.Team != Killed.PlayerReplicationInfo.Team)) );

	if ( (gbxPawn(KilledPawn) != None) && (gbxPawn(KilledPawn).Spree > 4) )
	{
		EndSpree(Killer, Killed);
	}
	if ( (Killer != None) && Killer.bIsPlayer && (Killed != None) && Killed.bIsPlayer )
	{
		DamageType.static.IncrementKills(Killer);

		if ( !bFirstBlood && (Killer != Killed) && bEnemyKill )
		{
			bFirstBlood = True;
			// GBX:PAD: Getting rid of the FirstBloodMessage script
//			BroadcastLocalizedMessage( class'FirstBloodMessage', 0, Killer.PlayerReplicationInfo );
			SpecialEvent(Killer.PlayerReplicationInfo,"first_blood");
		}
		if ( (Killer != Killed)
			&& (!bTeamGame || (Killed.PlayerReplicationInfo.Team != Killer.PlayerReplicationInfo.Team))
			&& (gbxPawn(Killer.Pawn) != None) )
		{
			gbxPawn(Killer.Pawn).Spree++;
			if ( gbxPawn(Killer.Pawn).Spree > 4 )
				NotifySpree(Killer, gbxPawn(Killer.Pawn).Spree);
		}
	}
    Super.Killed(Killer, Killed, KilledPawn, damageType);
}

function AddGameSpecificInventory(Pawn p)
{
    // FIXME_MERGE if ( bAllowTrans )
    // FIXME_MERGE     p.CreateInventory("Weapons.TransLauncher");
    Super.AddGameSpecificInventory(p);
}

// Parse options for this game...
event InitGame( string Options, out string Error )
{
    local string InOpt;
    local bool bAutoNumBots;

    // find Level's LevelGameRules actor if it exists
    ForEach AllActors(class'LevelGameRules', LevelRules)
        break;
    if ( LevelRules != None )
		LevelRules.UpdateGame(self);

    Super.InitGame(Options, Error);

    SetGameSpeed(GameSpeed);
    MaxLives = Max(0,GetIntOption( Options, "MaxLives", MaxLives ));
    if ( MaxLives > 0 )
		bForceRespawn = true;
	else if ( DefaultMaxLives > 0 )
	{
		bForceRespawn = true;
		MaxLives = DefaultMaxLives;
	}
    GoalScore = Max(0,GetIntOption( Options, "GoalScore", GoalScore ));
    TimeLimit = Max(0,GetIntOption( Options, "TimeLimit", TimeLimit ));
    TimeLimit = 0; //SDJ 05/18/2004: No legacy time limit management please.
	if ( DefaultMaxLives > 0 )
		TimeLimit = 0;
	InOpt = ParseOption( Options, "Translocator");
    // For instant action, use map defaults
    if ( InOpt != "" )
    {
        log("Translocators: "$bool(InOpt));
        bAllowTrans = bool(InOpt);
    }
    InOpt = ParseOption( Options, "bAutoNumBots");
    if ( InOpt != "" )
    {
        log("bAutoNumBots: "$bool(InOpt));
        bAutoNumBots = bool(InOpt);
    }
    InOpt = ParseOption( Options, "AutoAdjust");
    if ( InOpt != "" )
    {
        bAdjustSkill = bool(InOpt);
        log("Adjust skill "$bAdjustSkill);
    }
    InOpt = ParseOption( Options, "PlayersMustBeReady");
    if ( InOpt != "" )
    {
    	log("PlayerMustBeReady: "$Bool(InOpt));
        bPlayersMustBeReady = bool(InOpt);
    }


	EnemyRosterName = ParseOption( Options, "DMTeam");

    if (bAutoNumBots)
    {
        MaxPlayers = Level.RecommendedNumPlayers;
        MinPlayers = Level.RecommendedNumPlayers;

        if ((MinPlayers & 1) == 1)
            MinPlayers++;

        if( MinPlayers < 2 )
            MinPlayers = 2;

		if ( bTeamgame && (MinPlayers < 4) )
			MinPlayers = 4;

        InitialBots = Max(0,MinPlayers - 1);
    }
    else
    {
        MinPlayers = Clamp(GetIntOption( Options, "MinPlayers", MinPlayers ),0,32);
        InitialBots = Clamp(GetIntOption( Options, "NumBots", InitialBots ),0,32);
    }

    RemainingTime = 60 * TimeLimit;

    InOpt = ParseOption( Options, "WeaponStay");
    if ( InOpt != "" )
    {
        log("WeaponStay: "$bool(InOpt));
        bWeaponStay = bool(InOpt);
    }

    bTournament = (GetIntOption( Options, "Tournament", 0 ) > 0);
    if ( bTournament )
        CheckReady();
    bWaitForNetPlayers = ( Level.NetMode != NM_StandAlone );

    InOpt = ParseOption(Options,"QuickStart");
    if ( InOpt != "" )
		bQuickStart = true;

    AdjustedDifficulty = GameDifficulty;
}

function Texture GetRandomTeamSymbol(int base)
{
    local string SymbolName;
    local int SymbolIndex;

    SymbolIndex = base + Rand(9);

// ZONER: TODO: Replace reference to TeamSymbtols_UT2003 texture to a wargame specific texture set
    if (SymbolIndex < 9)
        SymbolName = "TeamSymbols_UT2003.Sym0" $ SymbolIndex+1;
    else
        SymbolName = "TeamSymbols_UT2003.Sym" $ SymbolIndex+1;

    return Texture(DynamicLoadObject(SymbolName, class'Texture'));
}

/* AcceptInventory()
Examine the passed player's inventory, and accept or discard each item
* AcceptInventory needs to gracefully handle the case of some inventory
being accepted but other inventory not being accepted (such as the default
weapon).  There are several things that can go wrong: A weapon's
AmmoType not being accepted but the weapon being accepted -- the weapon
should be killed off. Or the player's selected inventory item, active
weapon, etc. not being accepted, leaving the player weaponless or leaving
the HUD inventory rendering messed up (AcceptInventory should pick another
applicable weapon/item as current).
*/
event AcceptInventory(pawn PlayerPawn, bool bAccept)
{
	if (!bAccept)
	{
		return;
	}

    while ( PlayerPawn.Inventory != None )
        PlayerPawn.Inventory.Destroy();

    PlayerPawn.Weapon = None;
    PlayerPawn.SelectedItem = None;
    AddDefaultInventory( PlayerPawn );
}

function bool CheckEndGame(PlayerReplicationInfo Winner, string Reason)
{
	local bool result;
	
	result = Super.CheckEndGame(Winner, Reason);

	if (result)
	{
		EndTime = Level.TimeSeconds + EndTimeDelay;
		GameReplicationInfo.Winner = Winner;
		GameReplicationInfo.WinReason = Reason;
	}

	return result;
}

event PlayerController Login
(
    string Portal,
    string Options,
    out string Error
)
{
    local PlayerController NewPlayer;
	local Controller C;

	if ( MaxLives > 0 )
	{
		// check that game isn't too far along
		for ( C=Level.ControllerList; C!=None; C=C.NextController )
		{
			if ( (C.PlayerReplicationInfo != None) && (C.PlayerReplicationInfo.NumLives > LateEntryLives) )
			{
				Options = "?SpectatorOnly=true"$Options;
				break;
			}
		}
	}

    NewPlayer = Super.Login(Portal,Options,Error);
    if ( bMustJoinBeforeStart && GameReplicationInfo.bMatchHasBegun )
        WargamePlayerController(NewPlayer).bLatecomer = true;

	if ( DefaultMaxLives == 1 )
	{
	    for ( C=Level.ControllerList; C!=None; C=C.NextController )
			if ( C.PlayerReplicationInfo.bOutOfLives )
			{
				NewPlayer.PlayerReplicationInfo.bOutOfLives = true;
				NewPlayer.PlayerReplicationInfo.NumLives = 1;
			}
	}

	if ( Level.NetMode == NM_Standalone )
	{
		if( NewPlayer.PlayerReplicationInfo.bOnlySpectator )
		{
			// Compensate for the space left for the player
			if ( !bCustomBots )
			InitialBots++;
		}
		else
			StandalonePlayer = NewPlayer;
	}

    return NewPlayer;
}

event PostLogin( playercontroller NewPlayer )
{
	local int iPlayerIndex;
	local bool bIsDedicatedInternetServer;

    Super.PostLogin(NewPlayer);
    WargamePlayerController(NewPlayer).PlayStartUpMessage(StartupStage);

	//log("LAPSUSX : Postlogin for " $ NewPlayer @ NewPlayer!=Level.GetLocalPlayerController());

	if (NewPlayer.IsA('gbxPlayerController'))
	{
		bIsDedicatedInternetServer = (Level.AuthMode != AM_SystemLink) && (Level.NetMode == NM_DedicatedServer);

		if ((class'GameService.GameService'.static.IsInLobby() || bIsDedicatedInternetServer) && NewPlayer!=Level.GetLocalPlayerController())
		{
			iPlayerIndex = m_aPlayersNeedingUbiComValidation.Length;
			m_aPlayersNeedingUbiComValidation[iPlayerIndex] = gbxPlayerController(NewPlayer);
			gbxPlayerController(NewPlayer).TimeOfUbiComValidationRequest = Level.TimeSeconds;
			gbxPlayerController(NewPlayer).RequestAuthIdFromClient();
			//log("LAPSUSX : Player added to the 'NEED AUTH' list | List.lenght " $ m_aPlayersNeedingUbiComValidation.Length );
		}
		else
		{
			gbxPlayerController(NewPlayer).TimeOfUbiComValidationRequest = 0;
		}
		
		if (NewPlayer == Level.GetLocalPlayerController())
		{
		    class'GameService.GameService'.static.GetUserName(NewPlayer.PlayerReplicationInfo.ubicomname);
		    //log("PUTAIN ! " $ NewPlayer.PlayerReplicationInfo.role @ NewPlayer.PlayerReplicationInfo.ubicomname);
        }
		    
	}
}

simulated event Tick(float Delta)
{
	local int i;
	local GameService.PLAYER_STATUS ePlayerStatus;
	local int iErrorType, iErrorNumber;
	local gbxPlayerController Ctrl;
	
	Super.Tick(Delta);
	

	
	for(i=0; i < m_aPlayersNeedingUbiComValidation.Length; i++)
	{
		if (m_aPlayersNeedingUbiComValidation[i] == None)
			continue;
		
		if (m_aPlayersNeedingUbiComValidation[i].TimeOfUbiComValidationRequest == -1)	
		{
			//Response from client has been received, ask ubi.com to validate his authorisation
			class'GameService.GameService'.static.MemberJoinServer(m_aPlayersNeedingUbiComValidation[i].StoredUbiComUserName,m_aPlayersNeedingUbiComValidation[i].StoredAutorizationID);
			m_aPlayersNeedingUbiComValidation[i].TimeOfUbiComValidationRequest = -2;
			//log("LAPSUSX : Player response received " $ m_aPlayersNeedingUbiComValidation[i]);
		}
		else if (m_aPlayersNeedingUbiComValidation[i].TimeOfUbiComValidationRequest == -2)	
		{
			//Waiting from reply from ubi.com about this player
			if (class'GameService.GameService'.static.MemberJoinServerIsFinished(m_aPlayersNeedingUbiComValidation[i].StoredAutorizationID))
			{
				//log("LAPSUSX : Ubi.com response received for " $ m_aPlayersNeedingUbiComValidation[i]);
				m_aPlayersNeedingUbiComValidation[i].TimeOfUbiComValidationRequest = -3;
				class'GameService.GameService'.static.MemberJoinServerGetResult(m_aPlayersNeedingUbiComValidation[i].StoredAutorizationID, ePlayerStatus, iErrorType, iErrorNumber);
				
				if (ePlayerStatus == E_GS_PLAYER_VALID)
				{
					//log("LAPSUSX : Ubi.com VALIDATED " $ m_aPlayersNeedingUbiComValidation[i]);
					//Player successfully validated, remove him from the need auth list
					m_aPlayersNeedingUbiComValidation[i].TimeOfUbiComValidationRequest = -4;
					m_aPlayersNeedingUbiComValidation.Remove(i,1);
				}
				else
				{
					/*
					//log("LAPSUSX : Ubi.com did NOT validate " $ m_aPlayersNeedingUbiComValidation[i]);
					log("          ePlayerStatus = " $ ePlayerStatus);
					log("          iErrorType    = " $ iErrorType);
					log("          iErrorNumber  = " $ iErrorNumber);
					*/
				}
			}
		}
		else if (m_aPlayersNeedingUbiComValidation[i].TimeOfUbiComValidationRequest == -3)	
		{
			//Response from ubi.com has been received and was negative
			//or the guy never sent his info
			//either way, kick this guy out

			Ctrl = m_aPlayersNeedingUbiComValidation[i];
			m_aPlayersNeedingUbiComValidation.Remove(i,1);
			Ctrl.NotifyClientOfKickout();
			if (NetConnection(Ctrl.Player) != None)
				Ctrl.Destroy();
		}
		else if (m_aPlayersNeedingUbiComValidation[i].TimeOfUbiComValidationRequest >=0 && 
		         m_aPlayersNeedingUbiComValidation[i].TimeOfUbiComValidationRequest + 90 < Level.TimeSeconds)
		{
			//Delay expired, flag him for kickout
			m_aPlayersNeedingUbiComValidation[i].TimeOfUbiComValidationRequest = -3;
		}
	}
}

function ChangeLoadOut(PlayerController P, string LoadoutName)
{
    local class<gbxPawn> NewLoadout;

    NewLoadout = class<gbxPawn>(DynamicLoadObject(LoadoutName,class'Class'));
    if ( (NewLoadout != None)
        && ((WargameTeamInfo(P.PlayerReplicationInfo.Team) == None) || WargameTeamInfo(P.PlayerReplicationInfo.Team).BelongsOnTeam(NewLoadout)) )
    {
        P.PawnClass = NewLoadout;
        if (P.Pawn!=None)
            P.ClientMessage("Your next class is "$P.PawnClass.Default.MenuName);
    }
}

function RestartPlayer( Controller aPlayer )
{
	//local float			cX, cY, cX2, cY2;

	log( self$ " WargameGameInfo::RestartPlayer() aPlayer: "$aPlayer, 'MP');

    if ( bMustJoinBeforeStart && (WargamePlayerController(aPlayer) != None)
        && WargamePlayerController(aPlayer).bLatecomer )
	{
        log( self$ " WargameGameInfo::RestartPlayer() return 1", 'MP');       
		return;
	}

    if ( aPlayer.PlayerReplicationInfo.bOutOfLives )
	{
        log( self$ " WargameGameInfo::RestartPlayer() return 2", 'MP');       
		return;
	}

    if ( aPlayer.IsA('Bot') && TooManyBots(aPlayer) )
    {
		log( self$ " WargameGameInfo::RestartPlayer() return 3", 'MP');       
		aPlayer.Destroy();
        return;
    }


	Super.RestartPlayer(aPlayer);

	// remove the deathcam effect on respawn
	if( aPlayer.Pawn.IsHumanControlled() && gbxPlayerPawn(aPlayer.Pawn) != None )
	{
		gbxPlayerPawn(aPlayer.Pawn).DisableDeathView();
	}

	if ( (aPlayer.Pawn != None) && (gbxPlayerStart(aPlayer.Pawn.LastStartSpot) != None) && (Infantry(aPlayer.Pawn).TriggerOnDeath == '') )
		Infantry(aPlayer.Pawn).TriggerOnDeath = gbxPlayerStart(aPlayer.Pawn.LastStartSpot).TriggerOnDeath;
}

function ForceAddBot()
{
    // add bot during gameplay
    if ( Level.NetMode != NM_Standalone )
        MinPlayers = Max(MinPlayers+1, NumPlayers + NumBots + 1);
    AddBot();
}

function bool AddBot(optional string botName)
{
    return true;
}

function AddDefaultInventory( pawn PlayerPawn )
{
    if ( gbxPawn(PlayerPawn) != None )
        gbxPawn(PlayerPawn).AddDefaultInventory();
    SetPlayerDefaults(PlayerPawn);
}

function bool CanSpectate( PlayerController Viewer, bool bOnlySpectator, actor ViewTarget )
{
    if ( ViewTarget == None )
        return false;
	if ( Controller(ViewTarget) != None )
		return ( (Controller(ViewTarget).PlayerReplicationInfo != None)
				&& !Controller(ViewTarget).PlayerReplicationInfo.bOnlySpectator );
    return ( (Level.NetMode == NM_Standalone) || bOnlySpectator );
}

function bool ShouldRespawn(Pickup Other)
{
//	return false;
// GBX:PAD: For now I don't see Wargame having weapon respawn and announcers, but just in case this code is still
// here but commented out
   return ( Other.ReSpawnTime!=0.0 );
}

function string GetUniquePlayerName(Controller Other, string inName)
{
	local int index;
	local string result;
    local Controller APlayer;
	local bool bChanged;

	index = 1;
	result = inName;

	do
	{
		bChanged = false;

		for( APlayer=Level.ControllerList; APlayer!=None; APlayer=APlayer.nextController )
		{
			if ( APlayer.bIsPlayer && (Other != APlayer) && (APlayer.PlayerReplicationInfo.playername ~= result) )
			{
				bChanged = true;
				result = "(" $index $")";
				result = Left(inName, 15-Len(result)) $ result;
				index++;
				break;
			}
		}

		log("result=" $result);
	} until(!bChanged);

	return result;
}

function ChangeName(Controller Other, string S, bool bNameChange)
{
    local Controller APlayer,C;

    if ( S == "" )
        return;

	log("ChangeName" @other @S);
    if (Other.PlayerReplicationInfo.playername~=S)
        return;

	S = Left(S,20);
    ReplaceText(S, " ", "_");

    for( APlayer=Level.ControllerList; APlayer!=None; APlayer=APlayer.nextController )
        if ( APlayer.bIsPlayer && (Other != APlayer) && (APlayer.PlayerReplicationInfo.playername~=S) )
        {
            if ( Other.IsA('PlayerController') )
            {
				S = GetUniquePlayerName(Other, S);
				log("ChangeName duplicate name changed to" @S);
//                PlayerController(Other).ReceiveLocalizedMessage( GameMessageClass, 8 );
				break;
			}
            else
            {
                S = NamePrefixes[NameNumber%10]$S$NameSuffixes[NameNumber%10];
                NameNumber++;
                break;
            }
        }

	if( bNameChange )
		GameEvent("NameChange",s,Other.PlayerReplicationInfo);

    Other.PlayerReplicationInfo.SetPlayerName(S);
    // notify local players
    if  ( bNameChange )
		for ( C=Level.ControllerList; C!=None; C=C.NextController )
			if ( (PlayerController(C) != None) && (Viewport(PlayerController(C).Player) != None) )
				PlayerController(C).ReceiveLocalizedMessage( class'GameMessage', 2, Other.PlayerReplicationInfo );
}

function Logout(controller Exiting)
{
    Super.Logout(Exiting);
    if ( Exiting.IsA('Bot') )
        NumBots--;
    if ( !bKillBots )
		RemainingBots++;
    if ( !NeedPlayers() || AddBot() )
        RemainingBots--;
    if ( MaxLives > 0 )
         CheckMaxLives(none);
	
	if(Exiting.IsA('gbxPlayerController') && gbxPlayerController(Exiting).TimeOfUbiComValidationRequest < 0 && Exiting != Level.GetLocalPlayerController())
	{
		//If we wanted to check that player actually successfully validated, just check TimeOfUbiComValidationRequest == -4
		//log("LAPSUSX : Logout for " $ Exiting);
		class'GameService.GameService'.static.MemberLeaveServer(gbxPlayerController(Exiting).StoredUbiComUserName, gbxPlayerController(Exiting).StoredAutorizationID);
	}
}

function bool NeedPlayers()
{
    if ( Level.NetMode == NM_Standalone )
        return ( RemainingBots > 0 );
    if ( bMustJoinBeforeStart )
        return false;
    return (NumPlayers + NumBots < MinPlayers);
}

//------------------------------------------------------------------------------
// Game Querying.

function GetServerDetails( out ServerResponseLine ServerState )
{
	local int i;

	Super.GetServerDetails( ServerState );

	i = ServerState.ServerInfo.Length;

	// goalscore
	ServerState.ServerInfo.Length = i+1;
	ServerState.ServerInfo[i].Key = "goalscore";
	ServerState.ServerInfo[i++].Value = string(GoalScore);

	// timelimit
	ServerState.ServerInfo.Length = i+1;
	ServerState.ServerInfo[i].Key = "timelimit";
	ServerState.ServerInfo[i++].Value = string(TimeLimit);

	// minplayers
	ServerState.ServerInfo.Length = i+1;
	ServerState.ServerInfo[i].Key = "minplayers";
	ServerState.ServerInfo[i++].Value = string(MinPlayers);

	// translocator
	ServerState.ServerInfo.Length = i+1;
	ServerState.ServerInfo[i].Key = "translocator";
	if( bAllowTrans )
		ServerState.ServerInfo[i++].Value = "true";
	else
		ServerState.ServerInfo[i++].Value = "false";

	// weaponstay
	ServerState.ServerInfo.Length = i+1;
	ServerState.ServerInfo[i].Key = "weaponstay";
	if( bWeaponStay )
		ServerState.ServerInfo[i++].Value = "true";
	else
		ServerState.ServerInfo[i++].Value = "false";
}

function InitGameReplicationInfo()
{
    Super.InitGameReplicationInfo();
    GameReplicationInfo.GoalScore = GoalScore;
    GameReplicationInfo.TimeLimit = TimeLimit;
}

function InitTeamSymbols()
{
    // default team textures (for banners, etc.)
//    if ( GameReplicationInfo.Teams[0].TeamIcon == None )
//		GameReplicationInfo.Teams[0].TeamIcon = GetRandomTeamSymbol(1);
//    if ( GameReplicationInfo.Teams[1].TeamIcon == None )
//		GameReplicationInfo.Teams[1].TeamIcon = GetRandomTeamSymbol(10);
	GameReplicationInfo.TeamSymbolNotify();
}

//------------------------------------------------------------------------------

function WargameTeamInfo GetBotTeam(optional int TeamBots)
{
	local class<WargameTeamInfo> RosterClass;

	if ( EnemyRoster != None )
		return EnemyRoster;

	if ( EnemyRosterName != "" )
	{
		RosterClass = class<WargameTeamInfo>(DynamicLoadObject(EnemyRosterName,class'Class'));
		if ( RosterClass != None)
			EnemyRoster = spawn(RosterClass);
	}
    if ( EnemyRoster == None )
    {
		RosterClass = class<WargameTeamInfo>(DynamicLoadObject(DefaultEnemyRosterClass,class'Class'));
		if ( RosterClass != None)
			EnemyRoster = spawn(RosterClass);
	}
	EnemyRoster.Initialize(TeamBots);
	return EnemyRoster;
}

function PreLoadNamedBot(string BotName)
{
	EnemyRoster.AddNamedBot(BotName);
}

function PreLoadBot()
{
	EnemyRoster.AddRandomPlayer();
}

/* initialize a bot which is associated with a pawn placed in the level
*/
function InitPlacedBot(Controller C, WargameRosterEntry R)
{
}

function WargameTeamInfo FindTeamFor(Controller C)
{
    return GetBotTeam();
}

simulated function PostLoadGame()
{
	Super.PostLoadGame();

	if ( CSSCache == None )
	{
		CSSCache = new( None ) class'SeeAndSuppressCache';
		SeeAndSuppressCache( CSSCache ).Initialize();
	}
}

//------------------------------------------------------------------------------
// Game States

function StartMatch()
{
    local bool bTemp;
	local int Num;

	if( CSSCache == None )
	{
		// Create the Suppression Cache and attach it to the interface pointer.
		CSSCache = new( None ) class'SeeAndSuppressCache'; // GBX:naj - modified 3/11/04
		SeeAndSuppressCache(CSSCache).Initialize();
	}

    GotoState('MatchInProgress');
    if ( Level.NetMode == NM_Standalone )
        RemainingBots = InitialBots;
    else
        RemainingBots = 0;
    GameReplicationInfo.RemainingMinute = RemainingTime;
    Super.StartMatch();
    bTemp = bMustJoinBeforeStart;
    bMustJoinBeforeStart = false;
    while ( NeedPlayers() && (Num<16) )
    {
		if ( AddBot() )
			RemainingBots--;
		Num++;
    }
    bMustJoinBeforeStart = bTemp;
    log("START MATCH");
}

function EndGame(PlayerReplicationInfo Winner, string Reason )
{
    Super.EndGame(Winner, Reason);
    if ( bGameEnded )
        GotoState('MatchOver');
}

/* FindPlayerStart()
returns the 'best' player start for this player to start from.
*/
function NavigationPoint FindPlayerStart(Controller Player, optional byte InTeam, optional string incomingName)
{
    local NavigationPoint Best;

    if ( (Player != None) && (Player.StartSpot != None) )
        LastPlayerStartSpot = Player.StartSpot;

    Best = Super.FindPlayerStart(Player, InTeam, incomingName );
    if ( Best != None )
        LastStartSpot = Best;
    return Best;
}

function PlayEndOfMatchMessage()
{
	//DHW + No longer used
	//local controller C;

 //   if ( (PlayerReplicationInfo(GameReplicationInfo.Winner).Deaths == 0)
	//	&& (PlayerReplicationInfo(GameReplicationInfo.Winner).Score >= 5) )
 //   {
	//	for ( C = Level.ControllerList; C != None; C = C.NextController )
	//	{
	//		if ( C.IsA('PlayerController') )
	//		{
	//			if ( (C.PlayerReplicationInfo == GameReplicationInfo.Winner) || C.PlayerReplicationInfo.bOnlySpectator )
	//				PlayerController(C).PlayAnnouncement(AltEndGameSound[0],1,true);
	//			else
	//				PlayerController(C).PlayAnnouncement(AltEndGameSound[1],1,true);
	//		}
	//	}
	//}
 //   else
 //   {
	//	for ( C = Level.ControllerList; C != None; C = C.NextController )
	//	{
	//		if ( C.IsA('PlayerController') && !C.PlayerReplicationInfo.bOnlySpectator )
	//		{
	//			if (C.PlayerReplicationInfo == GameReplicationInfo.Winner)
	//				PlayerController(C).PlayAnnouncement(EndGameSound[0],1,true);
	//			else
	//				PlayerController(C).PlayAnnouncement(EndGameSound[1],1,true);
	//		}
	//	}
	//}
	//DHW -
}

function PlayStartupMessage()
{
	local Controller P;

    // keep message displayed for waiting players
    for (P=Level.ControllerList; P!=None; P=P.NextController )
        if ( WargamePlayerController(P) != None )
            WargamePlayerController(P).PlayStartUpMessage(StartupStage);
}

auto State PendingMatch
{
	function RestartPlayer( Controller aPlayer )
	{
		if ( CountDown <= 0 )
			Super.RestartPlayer(aPlayer);
	}

    function bool AddBot(optional string botName)
    {
        if ( Level.NetMode == NM_Standalone )
            InitialBots++;
        if ( botName != "" )
			PreLoadNamedBot(botName);
		else
        PreLoadBot();
        return true;
    }

    function Timer()
    {
        local Controller P;
        local bool bReady;

        Global.Timer();

        // first check if there are enough net players, and enough time has elapsed to give people
        // a chance to join
        if ( NumPlayers == 0 )
			bWaitForNetPlayers = true;
        if ( bWaitForNetPlayers && (Level.NetMode != NM_Standalone) )
        {
             if ( NumPlayers > 0 )
                ElapsedTime++;
            else
                ElapsedTime = 0;
            if ( (NumPlayers == MaxPlayers)
                || ((ElapsedTime > NetWait) && (NumPlayers >= MinNetPlayers)) )
            {
                bWaitForNetPlayers = false;
                CountDown = Default.CountDown;
            }
        }

        if ( (Level.NetMode != NM_Standalone) && (bWaitForNetPlayers || (bTournament && (NumPlayers < MaxPlayers))) )
        {
       		PlayStartupMessage();
            return;
		}

		// check if players are ready
        bReady = true;
        StartupStage = 1;
        if ( !bStartedCountDown && (bTournament || bPlayersMustBeReady || (Level.NetMode == NM_Standalone)) )
        {
            for (P=Level.ControllerList; P!=None; P=P.NextController )
                if ( P.IsA('PlayerController') && (P.PlayerReplicationInfo != None)
                    && P.bIsPlayer && P.PlayerReplicationInfo.bWaitingPlayer
                    && !P.PlayerReplicationInfo.bReadyToPlay )
                    bReady = false;
        }
        if ( bReady )
        {
			bStartedCountDown = true;
            CountDown--;
            if ( CountDown <= 0 )
                StartMatch();
            else
                StartupStage = 5 - CountDown;
        }
		PlayStartupMessage();
    }

    function beginstate()
    {
		bWaitingToStartMatch = true;
        StartupStage = 0;
    }

Begin:
	if ( bQuickStart )
		StartMatch();
}

State MatchInProgress
{
    function Timer()
    {
        local Controller P;

        Global.Timer();
		if ( !bFinalStartup )
		{
			bFinalStartup = true;
			PlayStartupMessage();
		}
        if ( bForceRespawn )
            For ( P=Level.ControllerList; P!=None; P=P.NextController )
            {
                if ( (P.Pawn == None) && P.IsA('PlayerController') && !P.PlayerReplicationInfo.bOnlySpectator )
                    PlayerController(P).ServerReStartPlayer();
            }
        if ( NeedPlayers() && AddBot() && (RemainingBots > 0) )
			RemainingBots--;

        if ( bOverTime )
			EndGame(None,"TimeLimit");
        else if ( TimeLimit > 0 )
        {
            GameReplicationInfo.bStopCountDown = false;
            RemainingTime--;
            GameReplicationInfo.RemainingTime = RemainingTime;
            if ( RemainingTime % 60 == 0 )
                GameReplicationInfo.RemainingMinute = RemainingTime;
            if ( RemainingTime <= 0 )
                EndGame(None,"TimeLimit");
        }
        else if ( (MaxLives > 0) && (NumPlayers + NumBots != 1) )
			CheckMaxLives(none);

        ElapsedTime++;
        GameReplicationInfo.ElapsedTime = ElapsedTime;
    }

    function beginstate()
    {
		local PlayerReplicationInfo PRI;

		ForEach DynamicActors(class'PlayerReplicationInfo',PRI)
			PRI.StartTime = 0;
		ElapsedTime = 0;
		bWaitingToStartMatch = false;
        StartupStage = 5;
        PlayStartupMessage();
        StartupStage = 6;
    }
}

State MatchOver
{
	function RestartPlayer( Controller aPlayer ) {}
	function ScoreKill(Controller Killer, Controller Other) {}
	function int ReduceDamage( int Damage, pawn injured, pawn instigatedBy, vector HitLocation, out vector Momentum, class<DamageType> DamageType )
	{
		return 0;
	}

	function bool ChangeTeam(Controller Other, int num, bool bNewTeam)
	{
		return false;
	}

    function Timer()
    {
        Global.Timer();

        if ( !bGameRestarted && (Level.TimeSeconds > EndTime + RestartWait) )
            RestartGame();

         // play end-of-match message for winner/losers (for single and muli-player)
        EndMessageCounter++;
        if ( EndMessageCounter == EndMessageWait )
	         PlayEndOfMatchMessage();
	}


    function bool NeedPlayers()
    {
        return false;
    }

    function BeginState()
    {
		GameReplicationInfo.bStopCountDown = true;
	}
}

/* Rate whether player should choose this NavigationPoint as its start
*/
function float RatePlayerStart(NavigationPoint N, byte Team, Controller Player, int nCheckpointID)
{
    local PlayerStart P;
    local float Score, NextDist;
    local Controller OtherPlayer;

    P = PlayerStart(N);

    if ( (P == None) || !P.bEnabled || P.PhysicsVolume.bWaterVolume )
        return -10000000;

    //assess candidate
    if ( P.bPrimaryStart )
		Score = 10000000;
	else
		Score = 5000000;
    if ( (N == LastStartSpot) || (N == LastPlayerStartSpot) )
        Score -= 10000.0;
    else
        Score += 3000 * FRand(); //randomize

	if ( Level.TimeSeconds - P.LastSpawnCampTime < 30 )
		Score = Score - (30 - P.LastSpawnCampTime + Level.TimeSeconds) * 1000;

    for ( OtherPlayer=Level.ControllerList; OtherPlayer!=None; OtherPlayer=OtherPlayer.NextController)
        if ( OtherPlayer.bIsPlayer && (OtherPlayer.Pawn != None) )
        {
            if ( OtherPlayer.Pawn.Region.Zone == N.Region.Zone )
                Score -= 1500;
            NextDist = VSize(OtherPlayer.Pawn.Location - N.Location);
            if ( NextDist < OtherPlayer.Pawn.CollisionRadius + OtherPlayer.Pawn.CollisionHeight )
                Score -= 1000000.0;
            else if ( (NextDist < 3000) && FastTrace(N.Location, OtherPlayer.Pawn.Location) )
                Score -= (10000.0 - NextDist);
            else if ( NumPlayers + NumBots == 2 )
            {
                Score += 2 * VSize(OtherPlayer.Pawn.Location - N.Location);
                if ( FastTrace(N.Location, OtherPlayer.Pawn.Location) )
                    Score -= 10000;
            }
        }
    return FMax(Score, 5);
}

// check if all other players are out
function bool CheckMaxLives(PlayerReplicationInfo Scorer)
{
    local Controller C;
    local PlayerReplicationInfo Living;
    local bool bNoneLeft;

    if ( MaxLives > 0 )
    {
		if ( (Scorer != None) && !Scorer.bOutOfLives )
			Living = Scorer;
        bNoneLeft = true;
        for ( C=Level.ControllerList; C!=None; C=C.NextController )
            if ( (C.PlayerReplicationInfo != None) && C.bIsPlayer
                && !C.PlayerReplicationInfo.bOutOfLives
                && !C.PlayerReplicationInfo.bOnlySpectator )
            {
				if ( Living == None )
					Living = C.PlayerReplicationInfo;
				else if (C.PlayerReplicationInfo != Living)
			   	{
    	        	bNoneLeft = false;
	            	break;
				}
            }
        if ( bNoneLeft )
        {
			if ( Living != None )
				EndGame(Living,"LastMan");
			else
				EndGame(Scorer,"LastMan");
			return true;
		}
    }
    return false;
}

/* CheckScore()
see if this score means the game ends
*/
function CheckScore(PlayerReplicationInfo Scorer)
{
	local controller C;

	if ( CheckMaxLives(Scorer) )
		return;

    if ( (GameRulesModifiers != None) && GameRulesModifiers.CheckScore(Scorer) )
        return;

	if ( Scorer != None )
	{
		if ( (GoalScore > 0) && (Scorer.Score >= GoalScore) )
        EndGame(Scorer,"fraglimit");
		else if ( bOverTime )
		{
			// end game only if scorer has highest score
			for ( C=Level.ControllerList; C!=None; C=C.NextController )
				if ( (C.PlayerReplicationInfo != None)
					&& (C.PlayerReplicationInfo != Scorer)
					&& (C.PlayerReplicationInfo.Score >= Scorer.Score) )
					return;
        	EndGame(Scorer,"fraglimit");
		}
	}
}

function ScoreObjective(PlayerReplicationInfo Scorer, Int Score)
{
    if ( Scorer != None )
    {
        Scorer.Score += Score;
		ScoreEvent(Scorer,Score,"ObjectiveScore");
    }

    if ( GameRulesModifiers != None )
        GameRulesModifiers.ScoreObjective(Scorer,Score);
    CheckScore(Scorer);
}

function ScoreKill(Controller Killer, Controller Other)
{
	local PlayerReplicationInfo OtherPRI;

	OtherPRI = Other.PlayerReplicationInfo;
    if ( OtherPRI != None )
    {
        //OtherPRI.NumLives++; //SDJ 05/18/2004: We don't want this behavior.
        if ( (MaxLives > 0) && (OtherPRI.NumLives >=MaxLives) )
            OtherPRI.bOutOfLives = true;
    }

    Super.ScoreKill(Killer,Other);

    if ( (killer == None) || (Other == None) )
        return;

    if ( bAdjustSkill && (killer.IsA('PlayerController') || Other.IsA('PlayerController')) )
    {
        if ( killer.IsA('AIController') )
            AdjustSkill(AIController(killer), PlayerController(Other),true);
        if ( Other.IsA('AIController') )
            AdjustSkill(AIController(Other), PlayerController(Killer),false);
    }
}

function AdjustSkill(AIController B, PlayerController P, bool bWinner)
{
    if ( bWinner )
    {
        PlayerKills += 1;
        AdjustedDifficulty = FMax(0, AdjustedDifficulty - 2.0/FMin(PlayerKills, 10.0));
        if ( B.Skill > AdjustedDifficulty )
        {
            B.Skill = AdjustedDifficulty;
        }
    }
    else
    {
        PlayerDeaths += 1;
        AdjustedDifficulty = FMin(7.0,AdjustedDifficulty + 2.0/FMin(PlayerDeaths, 10.0));
        if ( B.Skill < AdjustedDifficulty )
            B.Skill = AdjustedDifficulty;
    }
    if ( abs(AdjustedDifficulty - GameDifficulty) >= 1 )
    {
        GameDifficulty = AdjustedDifficulty;
        SaveConfig();
    }
}

// GBX:naj - This function replaces a much larger behemoth from the original Unreal code.  The motivation for replacing it was 
// to force the game to work with our homegrown difficulty and skill systems.
function int ReduceDamage( int Damage, pawn injured, pawn instigatedBy, vector HitLocation, out vector Momentum, class<DamageType> DamageType )
{
	if ( injured.InGodMode() ) // God mode
		return 0;

	if( injured.InDemigodMode() )
	{
		// A pawn in Demigod mode can take damage, but never enough to kill him.
		Damage = Min( Damage, injured.Health - 1 );
	}

	// rss: hook to allow mod authors to have their GameRules take affect
	if ( GameRulesModifiers != None )
		return GameRulesModifiers.NetDamage( Damage, Damage,injured,instigatedBy,HitLocation,Momentum,DamageType );

	// If we are using urban cover, then the guy is at a 3/4 height when "standing" from behind cover, so lop off
	// any collision with the top of the cylinder in this case.
	if ((Level.BaseUnitSkillLevel > SKILL_Intermediate) && gbxPawn(injured).m_bUsingCrouchedCover && !injured.bIsCrouched)
	{
		if (Level.NetMode == NM_StandAlone)
		{
			if (HitLocation.Z > ((injured.CollisionHeight / 4) * 3))
			{
				Damage = 0;
			}
		}
	}
	
	return Level.DifficultyManager.AdjustDamage( Damage, injured, DamageType );
}

// Add one or num bots
function AddNamedBot(string botname)
{
    if (Level.NetMode != NM_Standalone)
        MinPlayers = Max(MinPlayers + 1, NumPlayers + NumBots + 1);
    AddBot(botName);
}

function AddBots(int num)
{
    num = Clamp(num, 0, 32 - (NumPlayers + NumBots));

    while (--num >= 0)
    {
        if ( Level.NetMode != NM_Standalone )
            MinPlayers = Max(MinPlayers + 1, NumPlayers + NumBots + 1);
        AddBot();
    }
}

// Kill all or num bots
function KillBots(int num)
{
    local Controller c, nextC;

    if (num == 0)
        num = NumBots;

    c = Level.ControllerList;
    if ( Level.NetMode != NM_Standalone )
		MinPlayers = 0;
    bKillBots = true;
    while (c != None && num > 0)
    {
        nextC = c.NextController;
        if (KillBot(c))
            --num;
        c = nextC;
    }
    bKillBots = false;
}

function bool KillBot(Controller c)
{
    return true;
}

function ReviewJumpSpots(name TestLabel)
{
}

function NotifySpree(Controller Other, int num)
{
//	local Controller C;

	if ( num == 5 )
		num = 0;
	else if ( num == 10 )
		num = 1;
	else if ( num == 15 )
		num = 2;
	else if ( num == 20 )
		num = 3;
	else if ( num == 25 )
		num = 4;
	else if ( num == 30 )
		num = 5;
	else
		return;

	SpecialEvent(Other.PlayerReplicationInfo,"spree_"$(num+1));

// GBX:PAD: Getting rid of the KillingSpreeMessage script
//	for ( C=Level.ControllerList; C!=None; C=C.NextController )
//		if ( PlayerController(C) != None )
//			PlayerController(C).ReceiveLocalizedMessage( class'KillingSpreeMessage', Num, Other.PlayerReplicationInfo );
}

function EndSpree(Controller Killer, Controller Other)
{
//	local Controller C;

	if ( (Other == None) || !Other.bIsPlayer )
		return;
// GBX:PAD: Getting rid of the KillingSpreeMessage script
//	for ( C=Level.ControllerList; C!=None; C=C.NextController )
//		if ( PlayerController(C) != None )
//		{
//			if ( (Killer == Other) || (Killer == None) || !Killer.bIsPlayer )
//				PlayerController(C).ReceiveLocalizedMessage( class'KillingSpreeMessage', 1, None, Other.PlayerReplicationInfo );
//			else
//				PlayerController(C).ReceiveLocalizedMessage( class'KillingSpreeMessage', 0, Other.PlayerReplicationInfo, Killer.PlayerReplicationInfo );
//		}
}

// This was added to help with clean integration of new skirmish mode.
// This function replaces Pawn.IsA('InfantryUSA') thus the strange condition.
function bool IsPawnOnSameTeamAsPlayer(Pawn p)
{
	local bool bSame;
	//Log( " WargameMultiplayer::IsPawnOnSameTeamAsPlayer()", 'MP' );

	if ( p != None )
	{
		if ( p.IsA( 'InfantryUSA' ) )
			bSame = true;
	}

	//Log( " WargameMultiplayer::IsPawnOnSameTeamAsPlayer() bSame="$bSame, 'MP' );

	return bSame;
}

function bool IsPawnOnSameTeamAsPlayerByEnum(ETeamIdentifier team)
{
	local bool bSame;
	//Log( " WargameGameInfo::IsPawnOnSameTeamAsPlayerByEnum()", 'MP' );

	if ( team == TEAM_US )
		bSame = true;

	//Log( " WargameGameInfo::IsPawnOnSameTeamAsPlayerByEnum() bSame="$bSame, 'MP' );

	return bSame;
}

defaultproperties
{
	bWeaponStay=false
    NumRounds=1
    GoalScore=25
    bLoggingGame=true
    bTournament=false
    CountDown=4
    GameName="WargameGameInfo"
    InitialBots=0
    bRestartLevel=False
    bPauseable=False
    bPlayersMustBeReady=false
    AutoAim=1.000000
    MapPrefix="DM"
    BeaconName="DM"
    MaxPlayers=32
    NetWait=2
    RestartWait=30
    bDelayedStart=false
    // GBX:PAD: Getting rid of this class, so lets make it more generic for now.
//    MutatorClass="UnrealGame.DMMutator"
	MutatorClass="Engine.Mutator"
    MinNetPlayers=1
    bWaitForNetPlayers=true
    SpawnProtectionTime=+2.0
    DefaultPlayerClassName="gbxGameplay.gbxPlayerPawn"
    PlayerControllerClassName="gbxGameplay.WargamePlayerController"
    EndMessageWait=2

    HUDType="gbxHUD.WargameHUD"
    ScoreBoardType="gbxGameplay.WargameScoreboard"

    NamePrefixes(0)="Mr_"
    NamePrefixes(1)=""
    NamePrefixes(2)="The_Real_"
    NamePrefixes(3)="Evil_"
    NamePrefixes(4)=""
    NamePrefixes(5)="Owns_"
    NamePrefixes(6)=""
    NamePrefixes(7)="Evil_"

    NameSuffixes(0)=""
    NameSuffixes(1)="_is_lame"
    NameSuffixes(2)=""
    NameSuffixes(3)=""
    NameSuffixes(4)="_sucks"
    NameSuffixes(5)=""
    NameSuffixes(6)="_OwnsYou"
    NameSuffixes(7)=""
	NameSuffixes(8)="_jr"
	NameSuffixes(9)="'s_clone"

    DMPropsDisplayText(0)="Net Start Delay"
    DMPropsDisplayText(1)="Min. Net Players"
    DMPropsDisplayText(2)="Restart Delay"
    DMPropsDisplayText(3)="Tournament Game"
    DMPropsDisplayText(4)="Players Must Be Ready"
    DMPropsDisplayText(5)="Force Respawn"
    DMPropsDisplayText(6)="Adjust Bots Skill"
    DMPropsDisplayText(8)="Spawn Protection Time"
    DMPropsDisplayText(9)="Allow Translocator"

//    EndGameSound[0]=Sound'AnnouncerMain.You_Have_Won_the_Match'
//    EndGameSound[1]=Sound'AnnouncerMain.You_Have_Lost_the_Match'
//    AltEndGameSound[0]=Sound'AnnouncerMain.Flawless_victory'
//    AltEndGameSound[1]=Sound'AnnouncerMain.Humiliating_defeat'

    ADR_Kill=5.0
    ADR_MajorKill=10.0
    ADR_MinorError=-2.0
    ADR_MinorBonus=5.0
    ADR_KillTeamMate=-5.0

    LateEntryLives=1

	DestroyDeadBodyTimer = 10;
	bDestroyVisibleDeadBodies = true;

	FriendlyFireScale=1.0
}

