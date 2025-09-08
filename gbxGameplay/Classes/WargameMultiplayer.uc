//=============================================================================
// WargameMultiplayer
//=============================================================================
class WargameMultiplayer extends WargameGameInfo
    config;
    
enum EPlayerCreationMode
{
	PlayerCreationMode_FromScratch,
	PlayerCreationMode_JustThePawn
};

enum EFieldPromotionResult
{
	FieldPromotionResult_Promoted,		// Player can and will promote into requested soldier
	FieldPromotionResult_TargetDead,	// Player cannot promote because specified soldier has died, but there are other AI soldiers remaining
	FieldPromotionResult_AllAlliesDead,	// Player cannot promote because no soldiers are alive
};

var bool ForMemoryReport;
var bool bGameEndingTime; // the time after victory is declared before we go to oracle cam

var int MaxTeams;
var int MaxTeamSize;
var	WargameTeamInfo Teams[2];
var float GameOnTime;
var int next_map_index;

var array<gbxVictoryCondition> VictoryConditionsToNotifyOnKilledEvent;

function InitGameReplicationInfo()
{
	Super.InitGameReplicationInfo();
	
	GameReplicationInfo.GameType = GT_MULTIPLAYER;
}

event InitGame( string Options, out string Error )
{
	log(self $ " WargameMultiplayer::InitGame(): Options = " $ Options, 'MP');

	if (HasOption(Options, "MEMORYREPORT" ))
	{
		ForMemoryReport = true;
	}
	log(self $ " WargameMultiplayer::InitGame(): ForMemoryReport = " $ ForMemoryReport, 'MP');

	// Set the MP fatigue style flag
	Level.m_bMPStyleFatigue = true;
	Level.m_bMPStyleWeapons = true;
	log(self $ " WargameMultiplayer::InitGame(): Level.m_bMPStyleFatigue: "$Level.m_bMPStyleFatigue$ " Level.m_bMPStyleWeapons: " $Level.m_bMPStyleWeapons, 'MP');


	Super.InitGame(Options, Error);
}

function PostBeginPlay()
{
	local int x;

	log(self $ " WargameMultiplayer::PostBeginPlay(): MaxTeams = " $ MaxTeams $ ", MaxTeamSize = " $ MaxTeamSize, 'MP' );

	GameReplicationInfo.bAllowTextChat = true;

	for (x = 0;x < MaxTeams;x++)
	{
		Teams[x] = spawn(class'WargameTeamInfo');
        // PSV: 5/12/2004 TEAM_None == 0 so start at index of 1		
        Teams[x].TeamIndex = x+1;  
		GameReplicationInfo.Teams[x] = Teams[x];

		if (ETeamIdentifier(Teams[x].TeamIndex) == TEAM_US)
		{
			Teams[x].TeamToGetNameFrom = class'gbxTeamAllies';
		}
		if (ETeamIdentifier(Teams[x].TeamIndex) == TEAM_German)
		{
			Teams[x].TeamToGetNameFrom = class'gbxTeamAxis';
		}
	}

	Super.PostBeginPlay();
}

event PlayerController Login
(
    string Portal,
    string Options,
    out string Error
)
{
    local PlayerController NewPlayer;

	// Fix bug 5239: Spectators shouldn't be part of teams; this option keeps them from becoming a member of a team
	if (GameReplicationInfo.bMatchHasBegun)
	{
		Options = "?SpectatorOnly=true"$Options;
	}

	NewPlayer = Super.Login(Portal,Options,Error);
	
	NewPlayer.PlayerReplicationInfo.NumLives = 0; // The default is 0 if no gbxMPReinforcementRules Actor exists in the map...

	return NewPlayer;
}

function Logout(controller Exiting)
{
	local gbxPlayerController exitingPC;
	local gbxPlayerController remainingPC;

	//Log(self $ " WargameMultiplayer::Logout() Controller " $ Exiting $ " is leaving", 'JWS');

	// When a player exits, give his teammate leftover reinforcements and kill his AI guys
	// since it is too difficult to transfer control of the AI guys
	exitingPC = gbxPlayerController(Exiting);
	
	if (exitingPC != None)
	{
		remainingPC = GetNonSpectatingTeammatePlayerController(exitingPC);

		//Log(self $ " WargameMultiplayer::Logout() found teammate " $ remainingPC, 'JWS');

		exitingPC.LastPlayerUnit.KillMembers(true);

		exitingPC.PlayerReplicationInfo.Team.RemoveFromTeam(exitingPC);

		if (remainingPC != None)
		{
			//Log(self $ " WargameMultiplayer::Logout() teammate had " $ remainingPC.PlayerReplicationInfo.NumLives $ " reinforcements, leaving had " $ exitingPC.PlayerReplicationInfo.NumLives, 'JWS');
			remainingPC.PlayerReplicationInfo.NumLives += exitingPC.PlayerReplicationInfo.NumLives;
			exitingPC.PlayerReplicationInfo.NumLives = 0;
			//Log(self $ " WargameMultiplayer::Logout() teammate now has " $ remainingPC.PlayerReplicationInfo.NumLives $ " reinforcements", 'JWS');
		}
	}

    Super.Logout(Exiting);
}

function gbxPlayerController GetNonSpectatingTeammatePlayerController(PlayerController PC)
{
	local gbxPlayerController teammate;

	//Log(self $ "WargameMultiplayer::GetTeammatePlayerController() looking for teammate for " $ PC $ " on team " $ PC.PlayerReplicationInfo.Team.TeamIndex, 'JWS');

	foreach DynamicActors(class'gbxPlayerController', teammate)
	{
		//Log(self $ "WargameMultiplayer::GetTeammatePlayerController() checking " $ teammate $ " on team " $ teammate.PlayerReplicationInfo.Team.TeamIndex, 'JWS');

		if (teammate.PlayerReplicationInfo.Team.TeamIndex == PC.PlayerReplicationInfo.Team.TeamIndex &&
			teammate != PC &&
			!teammate.IsSpectating())
		{
			//Log(self $ "WargameMultiplayer::GetTeammatePlayerController() matched!", 'JWS');

			break;
		}
		else
		{
			//Log(self $ "WargameMultiplayer::GetTeammatePlayerController() wrong team or same guy, moving on", 'JWS');
			teammate = None;
		}
	}

	return teammate;
}

function int GetNumPlayers()
{
	return NumPlayers + NumSpectators;
}

function StartMatch()
{
	BroadcastLocalizedMessage(class'gbxMPTrainingMessage', 1);

	Super.StartMatch();
}

function bool SlowMotionDeath()
{
	return true;
}

function bool ShouldRespawn(Pickup Other)
{
	// GBX:PAD: Single player wargame should not respawn weapons.
	return false;
}

function AddDefaultInventory( pawn PlayerPawn )
{
}

function RestartGame()
{
	local string nextmap;
	local string hostName;
	local string authMode;

//	Level.GetLocalPlayerController().ConsoleCommand("open "$GetURLMap());

	if ( Level.NetMode == NM_DedicatedServer )
	{
		hostName = ServerName;   //JER: Changed to make dedicated servers show correct name on game switch

		if (Level.AuthMode == AM_SystemLink)
		{
			authMode = "?SystemLink";
		}
		else if (Level.AuthMode == AM_SplitScreen)
		{
			authMode = "?SplitScreen";
		}
		else
		{
			hostName = class'GameService.GameService'.static.GetServerName();
		}

		ReplaceText(hostName, " ", "_");
		nextmap = class'Gameplay.gbxMPMissionList'.static.GetMap(next_map_index) $ "?wascycle=1" $ authMode $ "?HostName=" $ hostName;

		class'GameService.GameService'.static.UpdateGameData(class'Gameplay.gbxMPMissionList'.static.GetMap(next_map_index));

		Level.ServerTravel(nextmap, false);

		return;
	}

	if (gbxHUD(Level.GetLocalPlayerController().MyHUD) != None)
	{
		gbxHUD(Level.GetLocalPlayerController().MyHUD).m_eHudMode = HudModeDead;
	}
}

function bool ChangeTeam(Controller Other, int num, bool bNewTeam)
{
	return ChangeTeamMP(other, num, bNewTeam, 0);
}

function bool ChangeTeamMP(Controller Other, int num, bool bNewTeam, int desiredTeamId)
{
	local WargameTeamInfo NewTeam;

	log(self $ " WargameMultiplayer::ChangeTeamMP() Requested change to team = " $ num $ ", desiredTeamId = " $ desiredTeamId $ ", bNewTeam = " $ bNewTeam, 'MP');

	/*
	if ( bMustJoinBeforeStart && GameReplicationInfo.bMatchHasBegun )
		return false;	// only allow team changes before match starts
	*/

	if ( Other.IsA('PlayerController') && Other.PlayerReplicationInfo.bOnlySpectator )
	{
		Other.PlayerReplicationInfo.Team = None;
		return true;
	}

	NewTeam = GetTeam(ETeamIdentifier(num));

	if ( NewTeam.Size >= MaxTeamSize )
		return false;	// no room on either team

	// check if already on this team
	if ( Other.PlayerReplicationInfo.Team == NewTeam )
		return false;

	Other.StartSpot = None;

	if ( Other.PlayerReplicationInfo.Team != None )
	{
		Other.PlayerReplicationInfo.Team.RemoveFromTeam(Other);
	}

	if ( NewTeam.AddToTeam(Other, desiredTeamId) )
	{
		BroadcastLocalizedMessage( GameMessageClass, 3, Other.PlayerReplicationInfo, None, NewTeam );

		if ( bNewTeam && PlayerController(Other)!=None )
			GameEvent("TeamChange",""$num,Other.PlayerReplicationInfo);
	}

	return true;
}

function WargameTeamInfo GetTeam( ETeamIdentifier team )
{
	local WargameTeamInfo result;
	
	if ( team == TEAM_US )
		result = Teams[0];
	else if ( team == TEAM_German )
		result = Teams[1];
	else
		result = None;
	
	return result;
}

function ETeamIdentifier GetTeamByIndex( int index )
{
	local ETeamIdentifier result;

	if ( index == 1 )
		result = TEAM_US;
	else if ( index == 2 )
		result = TEAM_German;
	else 
		result = TEAM_None;

	return result;
}

function int GetTeamIndex( ETeamIdentifier team )
{
	local int result;
	
	if ( team == TEAM_US )
		result = 0;
	else //if ( team == TEAM_German )
		result = 1;
    	
	return result;
}


/* Return a picked team number if none was specified
*/
function byte PickTeam(byte num, Controller C)
{
	local int rslt;
	local ETeamIdentifier thisTeam;
	local ETeamIdentifier otherTeam;

	thisTeam = GetTeamByIndex(num);

	if ( thisTeam == TEAM_None )
		thisTeam = TEAM_US;

	log(self $ " WargameMultiplayer::PickTeam() begin: Requested team = " $ num, 'MP' );

	if ((thisTeam != TEAM_US) && (thisTeam != TEAM_German))
	{
		thisTeam = TEAM_US;
	}	

	if (thisTeam == TEAM_US)
		otherTeam = TEAM_German;
	else
		otherTeam = TEAM_US;

	if (GetTeam(thisTeam).Size > GetTeam(otherTeam).Size)
	{
		rslt = otherTeam;
	}
	else
	{
		rslt = thisTeam;
	}

	log(self $ " WargameMultiplayer::PickTeam() end: Assigned team = " $ rslt, 'MP' );
	return rslt;
}

/* Rate whether player should choose this NavigationPoint as its start
*/
function float RatePlayerStart(NavigationPoint N, byte Team, Controller Player, int nCheckpointID)
{
	local float rslt;
	local gbxMPPlayerStart P;

	P = gbxMPPlayerStart(N);
	
	if ( P == None )
	{
		rslt = -10000000;
	}
	else
	{
		log(self $ " WargameMultiplayer::RatePlayerStart() start: Team = " $ Team, 'MP' );
		
		//When Player is None go ahead and pick any spot.
		if (Player == None)
		{
			rslt = Super.RatePlayerStart(N,Team,Player,nCheckpointID);
		}
		else
		{
			if ( Player.PlayerReplicationInfo != None )
			{
				if ( (Team == P.TeamNumber) )
				{
					if (P.RandomInsteadOfTeamMemberID)
					{
						rslt = 100000.0f + FRand() * 1000.0f;			
					}
					else if ( Player.PlayerReplicationInfo.TeamID == P.TeamMemberID )
					{
						rslt = 100000.0f;
					}
					else
					{
						rslt = -9000000;
					}
				}
				else
				{
					rslt = -9000000;
				}
			}
			else
			{
				rslt = -9000000;
			}
		}

		log(self $ " WargameMultiplayer::RatePlayerStart() end: rslt = " $ rslt, 'MP' );
	}

	return rslt;
}

function CheckScore(PlayerReplicationInfo Scorer)
{
}

// Similar logic as what is found in the base classes without all the crap that we don't need
// Also adds support for scoring units, and keeping the team score in the TeamInfo
function ScoreKill(Controller Killer, Controller Other)
{
	local PlayerReplicationInfo OtherPRI;
	local PlayerReplicationInfo KillerPRI;

	if (!bGameEndingTime)
	{
		OtherPRI = Other.PlayerReplicationInfo;
		KillerPRI = Killer.PlayerReplicationInfo;

		if ( OtherPRI != None )
		{
			if ( (MaxLives > 0) && (OtherPRI.NumLives >=MaxLives) )
				OtherPRI.bOutOfLives = true;
		}

		if( (killer == Other) || (killer == None) )
		{
			// we don't want to score suicides, so do nothing
		}
		else if ( KillerPRI != None )
		{
			KillerPRI.Score += 1;
			KillerPRI.Kills++;

			if (KillerPRI.Team != None)
			{
				KillerPRI.Team.Score += 1;
			}
			else if (KillerPRI.Unit != None)
			{
				KillerPRI.Unit.Team.Score += 1;
			}

			if (KillerPRI.Unit != None)
			{
				KillerPRI.Unit.Score += 1;
			}

			ScoreEvent(KillerPRI,1,"frag");
		}

		if ( GameRulesModifiers != None )
		{
			GameRulesModifiers.ScoreKill(Killer, Other);
		}

		if ( (Killer != None) || (MaxLives > 0) )
		{
			CheckScore(Killer.PlayerReplicationInfo);
		}
	}
}

//
// Restart a player.
//
function RestartPlayer( Controller aPlayer )
{
	local gbxPlayerController pController;
	local EFieldPromotionResult result;
	local int OriginalNumLives;
	
	log(self $ " WargameMultiplayer::RestartPlayer(): aPlayer = " $ aPlayer $ ", aPlayer.PreviousPawnClass = " $ aPlayer.PreviousPawnClass, 'MP');

	//If this is our first restart then spawn the player normally, otherwise this is a field promotion.
	if (aPlayer.PreviousPawnClass == NONE)
	{
		log(self $ " WargameMultiplayer::RestartPlayer(): First restart, spawning player normally.", 'MP');
		CreatePlayer(aPlayer, PlayerCreationMode_FromScratch);
	}
	else
	{
		result = FieldPromotion(aPlayer);
		if ( result != FieldPromotionResult_Promoted )
		{
			if (result == FieldPromotionResult_TargetDead)
			{
				pController = gbxPlayerController(aPlayer);
				pController.bFieldPromoteAutochoose = true;

				result = FieldPromotion(aPlayer);
				Log( self$ " WargameMultiplayer::RestartPlayer(): Requested promotion target failed.  Retry result =" $ result, 'MP');
			}

			// Why did field promotion fail?
			if ( result == FieldPromotionResult_AllAlliesDead )
			{
				//Let's try and send in the reinforcements.
				if (aPlayer.PlayerReplicationInfo.NumLives > 0)
				{
					log(self $ " WargameMultiplayer::RestartPlayer(): Sending in reinforcements! NumLives = " $ aPlayer.PlayerReplicationInfo.NumLives, 'MP');

					// Fix Bug 9754: On some maps, the player has no fireteams, and so the FireteamSpawnController won't decrement NumLives
					// in that case, ensure at least one life is lost when restarting.
					OriginalNumLives = aPlayer.PlayerReplicationInfo.NumLives;
					
					CreatePlayer(aPlayer, PlayerCreationMode_FromScratch);

					if (aPlayer.PlayerReplicationInfo.NumLives == OriginalNumLives)
					{
						aPlayer.PlayerReplicationInfo.NumLives -= 1;

						if ( aPlayer.PlayerReplicationInfo.NumLives <= 0 )
						{	
							aPlayer.PlayerReplicationInfo.bOutofLives = true;
						}	
					}
				}
				else
				{
					log(self $ " WargameMultiplayer::RestartPlayer(): No reinforcements. NumLives = " $ aPlayer.PlayerReplicationInfo.NumLives$ " Going to spectating state!", 'MP');
					WargamePlayerController(aPlayer).ServerSpectate();
				}
			}
			else
			{
				Log( self$ " WargameMultiplayer::RestartPlayer(): Failed promotion, result =" $ result, 'MP');
			}
		}
	}
	
	log(self $ " WargameMultiplayer::RestartPlayer() end: aPlayer.Pawn = " $ aPlayer.Pawn, 'MP');
}

function EFieldPromotionResult FieldPromotion( Controller aPlayer )
{
	local EFieldPromotionResult result;
	local InfantryUSA aiGuy;
	local gbxPlayerController pController;
	local bool bLivingAISoldiers;

	log(self $ " WargameMultiplayer::FieldPromotion()", 'MP');

	result = FieldPromotionResult_TargetDead;
	bLivingAISoldiers = false;

	pController = gbxPlayerController(aPlayer);

	if ( pController != None )
	{
		//Log("ViewTarget: " $ pController.ViewTarget $ " bFieldPromoteAutochoose " $pController.bFieldPromoteAutochoose, 'PSV');

		// PSV: 5/17/2004 After coming out of Field Promoting state, check for ViewTarget
		if ( pController.bFieldPromoteAutochoose || pController.ViewTarget == None )
		{
			//Log("WargameMultiplayer::FieldPromotion No ViewTarget so automatically choosing one.", 'PSV');
			
			//Search all InfantryUSA looking for a friendly aiGuy to possess.
			foreach DynamicActors( class'InfantryUSA', aiGuy )
			{
				if (FieldPromotionCanPromote( aPlayer, aiGuy ) == true)
				{
					log(self $ " WargameMultiplayer::FieldPromotion(): Possessing " $ aiGuy, 'MP');
					
					FieldPromotionRemoveAIAddPlayer(aiGuy, aPlayer);
					result = FieldPromotionResult_Promoted;
					break;
				}
			}
		}
		else
		{
			//Log("WargameMultiplayer::FieldPromotion Yes!  We have a viewTarget.", 'PSV');
			
			aiGuy = InfantryUSA(pController.ViewTarget);
			if (FieldPromotionCanPromote( aPlayer, aiGuy ) == true)
			{
				//Log("WargameMultiplayer::FieldPromotion Field Promoting now!", 'PSV');
																
				FieldPromotionRemoveAIAddPlayer(aiGuy, aPlayer);
				result = FieldPromotionResult_Promoted;
			}
		}
	}

	if (result != FieldPromotionResult_Promoted)
	{
		if ( aiGuy.IsDead() )
		{
			//log(self $ " WargameMultiplayer::FieldPromotion(): Requested AI guy has died. ", 'PSV');
			result = FieldPromotionResult_TargetDead;
		}
		
		//Search all InfantryUSA to see this player has any living AI soldiers
		foreach DynamicActors( class'InfantryUSA', aiGuy )
		{
			if (FieldPromotionCanPromote( aPlayer, aiGuy ) == true)
			{
				//log(self$ " WargameMultiplayer::FieldPromotion() Found a living AI soldier. ", 'PSV');
				bLivingAISoldiers = true;
				break;
			}
		}

		if ( !bLivingAISoldiers )
		{
			log(self $ " WargameMultiplayer::FieldPromotion(): No available AI guys. ", 'MP');
			result = FieldPromotionResult_AllAlliesDead;
		}
	}
	
	return result;
}

function bool FieldPromotionCanPromote( Controller aPlayer, InfantryUSA aiGuy )
{
	local bool rslt;
	local MultiplayerUnit aiGuysUnit;
	
	rslt = false;
	
	if ((aPlayer != None) && (aiGuy != None))
	{
		if (!aiGuy.IsAPlayerPawn())
		{
			log(self $ " WargameMultiplayer::FieldPromotion(): Considering aiGuy = " $ aiGuy, 'MP');
			if ((!aiGuy.IsDead()) && (aiGuy.MyUnit != None))
			{
				aiGuysUnit = MultiplayerUnit(aiGuy.MyUnit);
				
				if ((aiGuysUnit.Team == aPlayer.PlayerReplicationInfo.Team.TeamIndex) && (aiGuysUnit.TeamMemberId == aPlayer.PlayerReplicationInfo.TeamID))
				{
					rslt = true;
				}
			}
		}
	}
	
	return rslt;
}

function FieldPromotionRemoveAIAddPlayer( InfantryUSA aiGuy, Controller aPlayer )
{
	local MultiplayerUnit aiGuysUnit;
	local Controller aiGuysController;
	local Pawn newPawn;
	local gbxPlayerPawn newPlayerPawn;	
	local vector   startLocation;
	local rotator  startRotation;
	local string RequiredEquipment[16];
	local int i;
	local int m;
	
    // Uncomment for distance based health bonus
	//local InfantryUSA Soldier;
	//local float ClosestEnemyDistance, EnemyDistance, MaximumEnemyDistance;
    //local int MaxHealthBonus;        
    local float HealthBonusLength;
	
	
	log(self $ " WargameMultiplayer::FieldPromotion(): Promoting " $ aiGuy, 'MP');
	
	aiGuysUnit = MultiplayerUnit(aiGuy.MyUnit);
	aiGuysController = aiGuy.Controller;
	
	//Stop any looping firing sounds that the AI might have been playing
	log("FieldPromotionRemoveAIAddPlayer("$aiGuy$","$aPlayer$") About to iterate through fire modes on weapon: "$aiGuy.Weapon, 'DevSound');
	for ( m = 0; m < aiGuy.Weapon.NUM_FIRE_MODES; m++)
    {
        if (aiGuy.Weapon.FireModeClass[m] != None)
        {
			if (aiGuy.Weapon.FireMode[m].bIsFiring)
			{
                log("FieldPromotionRemoveAIAddPlayer() aiGuy.Weapon: "$aiGuy.Weapon$ " aiGuy.Weapon.FireModeClass[$m$]: "$aiGuy.Weapon.FireModeClass[m]$ " is currently firing, so calling StopFire().", 'DevSound');
                aiGuy.Weapon.StopFire(m);
            }
        }
    }
		
	//Remember important data from this aiGuy.
	startLocation = aiGuy.Location;
	startRotation = aiGuy.Rotation;
	startRotation.Pitch = 0;	// PSV: 8/12/2004 Center the pitch because the aiGuy's like to look in weird directions.
	for ( i=0; i<16; i++ )
	{
		RequiredEquipment[i] = aiGuy.RequiredEquipment[i];
	}
						
	//Remove this guy from his unit.
	aiGuysUnit.RemoveMember(aiGuy);

	//Disconnect aiGuy from its AI Controller.
	aiGuysController.Unpossess();
	
	// Unclaim aiGuy's nav points
	aiGuy.IAmDying();

	//Destroy this aiGuy and his controller.
	aiGuy.destroy();
	aiGuysController.destroy();
		
	newPawn = CreatePlayer(aPlayer, PlayerCreationMode_JustThePawn, startLocation, startRotation);
	log(self $ " WargameMultiplayer::FieldPromotion(): newPawn = " $ newPawn, 'MP');
	
	newPlayerPawn = gbxPlayerPawn(newPawn);
	
	//Set this pawn to be player controlled.
	aPlayer.Possess(newPlayerPawn);
	
	//Setup the promoted player's weapons.
	for ( i=0; i<16; i++ )
	{
		newPlayerPawn.RequiredEquipment[i] = RequiredEquipment[i];
		log(self $ " WargameMultiplayer::FieldPromotion(): RequiredEquipment[" $ i $ "] = " $ newPlayerPawn.RequiredEquipment[i], 'MP');
	}
	newPlayerPawn.AddDefaultInventory();
	
	// PSV: 8/12/2004 Testing out health bonus for reinforcing player
	HealthBonusLength = 3.0;

	// One size fits all health bonus
	newPlayerPawn.Health = 175;
	Log( self$ " WargameMultiplayer::FieldPromotionRemoveAIAddPlayer() Adding health reinforcement bonus: newPlayerPawn.Health = " $newPlayerPawn.Health, 'PSV' );
	
	// Set a timer to remove extra health (If the player fires, it will be remove instantly)
	newPlayerPawn.SetTimer( HealthBonusLength, false );

	/* 
	// Distance based health bonus
	MaxHealthBonus = 50;
	MaximumEnemyDistance = 5000.0;
	ClosestEnemyDistance = MaximumEnemyDistance;

	// Find the closest enemy to the player's new location
	ForEach DynamicActors(class'InfantryUSA', Soldier)
	{
		Log( self$ " Soldier.PawnTeam = " $Soldier.PawnTeam$ " newPlayerPawn.PawnTeam = " $newPlayerPawn.PawnTeam, 'PSV' );
		if ( Soldier.PawnTeam != newPlayerPawn.PawnTeam )
		{
			EnemyDistance = VSize(Soldier.Location - newPlayerPawn.Location);
			Log( self$ " Found an enemy!  EnemyDistance = " $EnemyDistance, 'PSV' );
			if ( EnemyDistance < ClosestEnemyDistance )
				ClosestEnemyDistance = EnemyDistance;
		}
	}

	Log( self$ " ClosestEnemyDistance = " $ClosestEnemyDistance, 'PSV' );

	if ( ClosestEnemyDistance < MaximumEnemyDistance )
	{
		// Scale extra health by distance to closest enemy
		newPlayerPawn.Health = 150 + ( ClosestEnemyDistance / MaximumEnemyDistance ) * MaxHealthBonus;

		Log( self$ " newPlayerPawn.Health = " $newPlayerPawn.Health, 'PSV' );

		// Set a timer to remove extra health (If the player fires, it will be remove instantly)
		newPlayerPawn.SetTimer( HealthBonusLength, false );
	}*/

	//Set the promoted player's orientation.
	aPlayer.ClientSetRotation( startRotation );
}

function Pawn CreatePlayer( Controller aPlayer, EPlayerCreationMode creationMode, optional Vector location, optional Rotator rotation )
{
	local Pawn rslt;
	// Configure the new player to look right 2004-04-13 JWS
	local CharacterSetup.EMPCharacterTypes	charType;

	local class<CharacterSetup> CharacterSetupClass;
	local Mesh defaultMesh;
	local Mesh newMesh;
	local int defaultCharacterType;
	local class<CharacterSetup> defaultCharacterSetupClass;
	local class<gbxPawn> gbxpClass;
	local ETeamIdentifier defaultTeam;
//	local string		newMenuName, defaultMenuName;
	local int		nHealth, nScore;

	log(self $ " WargameMultiplayer::CreatePlayer(): aPlayer: "$aPlayer$ " creationMode: "$creationMode$ " aPlayer.PlayerReplicationInfo.Team.TeamIndex: "$aPlayer.PlayerReplicationInfo.Team.TeamIndex$" - "$charType, 'MP');

	CharacterSetupClass = class'CharacterSetupMP';
	charType = GetCharacterType( aPlayer );
	
	if (aPlayer.PlayerReplicationInfo.Team.TeamIndex == 1)
	{
		//if (IsA('WargameSkirmish'))
		//{
			switch(charType)
			{
			case SKHartsock:
			case MPPlayer2US:
				newMesh = Mesh(DynamicLoadObject("mp_k_character_us.us_para_mp_hartsock", class'Mesh'));
				break;
			case SKBaker:
			case MPPlayer1US:
				newMesh = Mesh(DynamicLoadObject("mp_k_character_us.us_para_mp_baker", class'Mesh'));
				break;
			case SKCharUSA:
			case SKCharUSB:
			case SKCharUSC:
			case SKCharUSD:
			case MPCharUSA:
			case MPCharUSB:
			case MPCharUSC:
			default:
				newMesh = Mesh(DynamicLoadObject("mp_k_character_us.us_para_mp_doe", class'Mesh'));
				break;
			}
		//}
		//else
		//{
		//	switch(charType)
		//	{
		//	case MPPlayer1US:
		//		newMesh = Mesh(DynamicLoadObject("mp_k_character_us.us_para_mp_hartsock", class'Mesh'));
		//		break;
		//	case MPPlayer2US:
		//		newMesh = Mesh(DynamicLoadObject("mp_k_character_us.us_para_mp_baker", class'Mesh'));
		//		break;
		//	case MPCharUSA:
		//	case MPCharUSB:
		//	case MPCharUSC:
		//	default:
		//		newMesh = Mesh(DynamicLoadObject("mp_k_character_us.us_para_mp_doe", class'Mesh'));
		//		break;
		//	}
		//}
		}
		else
		{
		//if (IsA('WargameSkirmish'))
		//{
			switch(charType)
			{
				//case SKHansEG:
				case SKHansDE:
				case MPPlayer1DE:
				//case MPPlayer1EG:
					newMesh = Mesh(DynamicLoadObject("mp_k_character_de.de_infantry_mp_hans", class'Mesh'));
					break;
				//case SKFransEG:
				case SKFransDE:
				case MPPlayer2DE:
				//case MPPlayer2EG:
					newMesh = Mesh(DynamicLoadObject("mp_k_character_de.de_infantry_mp_heinrick", class'Mesh'));
					break;
				//case SKCharEGA:
				//case SKCharEGB:
				//case SKCharEGC:
				//case SKCharEGD:
				case SKCharDEA:
				case SKCharDEB:
				case SKCharDEC:
				case SKCharDED:
				case MPCharDEA:
				case MPCharDEB:
				case MPCharDEC:
				//case MPCharEGA:
				//case MPCharEGB:
				//case MPCharEGC:
				default:
					newMesh = Mesh(DynamicLoadObject("mp_k_character_de.de_infantry_gunter", class'Mesh'));
					break;
			}
		//}
		//else
		//{
		//	switch(charType)
		//	{
		//		case MPPlayer1DE:
		//		case MPPlayer1EG:
		//			newMesh = Mesh(DynamicLoadObject("mp_k_character_de.de_infantry_mp_hans", class'Mesh'));
		//			break;
		//		case MPPlayer2DE:
		//		case MPPlayer2EG:
		//			newMesh = Mesh(DynamicLoadObject("mp_k_character_de.de_infantry_mp_heinrick", class'Mesh'));
		//			break;
		//		case MPCharDEA:
		//		case MPCharDEB:
		//		case MPCharDEC:
		//		case MPCharEGA:
		//		case MPCharEGB:
		//		case MPCharEGC:
		//		default:
		//			newMesh = Mesh(DynamicLoadObject("mp_k_character_de.de_infantry_gunter", class'Mesh'));
		//			break;
		//	}
		//}
	}

	log(self $ " WargameMultiplayer::CreatePlayer(): aPlayer.PawnClass: "$aPlayer.PawnClass, 'MP');

	if ( aPlayer.PawnClass != None )
	{
		gbxpClass = class<gbxPawn>(aPlayer.PawnClass);
	}
	else
	{
		gbxpClass = class<gbxPawn>(GetDefaultPlayerClass(aPlayer));
	}
/*
	switch (charType)
	{
		case SKCharUSA:
			newMenuName = gbxpClass.Default.MenuName;
			break;
		case SKCharUSB:
			newMenuName = gbxpClass.Default.MenuNameBaker;
			break;
		case SKCharDEA:
			newMenuName = gbxpClass.Default.MenuNameFrans;
			break;
		case SKCharDEB:
			newMenuName = gbxpClass.Default.MenuNameHans;
			break;
	}
*/
	defaultCharacterType = gbxpClass.default.m_nCharType;
	defaultCharacterSetupClass = gbxpClass.default.CharacterSetupClass;
	defaultMesh = gbxpClass.default.Mesh;
	defaultTeam = gbxpClass.default.PawnTeam;
//	defaultMenuName = gbxpClass.default.MenuName;

	// Now make the player look right, call baseclass functionality to spawn him, then reset everything 2004-04-13 JWS
	gbxpClass.default.m_nCharType		  = charType;
	gbxpClass.default.m_nNewCharType      = charType;
	gbxpClass.default.CharacterSetupClass = CharacterSetupClass;
	gbxpClass.default.Mesh				  = newMesh;
	gbxpClass.default.bNoRepMesh		  = false;
	gbxpClass.default.PawnTeam            = ETeamIdentifier(aPlayer.PlayerReplicationInfo.Team.TeamIndex);
/*
	if (newMenuName != "")
	{
		gbxpClass.default.MenuName = newMenuName;
		log(self$".CreatePlayer() - "$gbxpClass.default.MenuName$" - "$defaultMenuName);
	}
*/			
			switch (creationMode)
			{
				case PlayerCreationMode_FromScratch:
					Super.RestartPlayer( aPlayer );
					if (gbxPlayerStart(aPlayer.Pawn.LastStartSpot) != None)
						gbxPlayerStart(aPlayer.Pawn.LastStartSpot).AddDefaultInventory( aPlayer.Pawn );
						
					rslt = aPlayer.Pawn;
					break;
					
				case PlayerCreationMode_JustThePawn:
					rslt = Spawn(gbxpClass,,,location,rotation);
					// PSV: 6/10/2004 The player's original playerstart is stashed in its controller.
					rslt.LastStartSpot = aPlayer.LastStartSpot;
					break;
					
				default:
					rslt = None;
					break;
			}			
			
			if (rslt != None)
			{
				if ( rslt.PawnTeam == TEAM_US )
					gbxPawn(rslt).CreateTeamLogoShadow("t_interface_mb.shadow_us_star");
				else if ( rslt.PawnTeam == TEAM_German )
					gbxPawn(rslt).CreateTeamLogoShadow("t_interface_mb.shadow_de_cross");
			}
			
	gbxpClass.default.PawnTeam            = defaultTeam;
	gbxpClass.default.m_nNewCharType	  = 0;
	gbxpClass.default.m_nCharType		  = defaultCharacterType;
	gbxpClass.default.CharacterSetupClass = defaultCharacterSetupClass;
	gbxpClass.default.Mesh				  = defaultMesh;
	gbxpClass.default.bNoRepMesh		  = true;
//	gbxpClass.default.MenuName            = defaultMenuName;
	
	gbxPawn(rslt).bPawnBlinks = false;

	// Set the pawn's tag name
	if ( aPlayer.LastStartSpot != None && gbxMPPlayerStart(rslt.LastStartSpot).AssignedPawnName != '' )
	{
		//log( self$ " CreatePlayer() assigning pawn new tag name: "$gbxMPPlayerStart(rslt.LastStartSpot).AssignedPawnName, 'MP' );
		rslt.tag = gbxMPPlayerStart(rslt.LastStartSpot).AssignedPawnName;
	}
		
	if ((Level.NetMode != NM_Client) && Level.Game.CanUseCheckpoints(-1))
	{
		nHealth = -1;
		if (Level.MissionManager.SkirmishGetCheckpointPlayerHealth( AnimPawn(rslt), nHealth, nScore ))
		{
			if (nHealth > 0)
			{
				rslt.Health = nHealth;
			}
			
			if ((aPlayer.PlayerReplicationInfo != None) && (nScore > 0))
			{
				aPlayer.PlayerReplicationInfo.Score = nScore;
			}
		}
	}
	
	return rslt;
}

//-------------------------------------------------------------------------------------
// Level gameplay modification

// This function is called by the game engine to determine if an Actor can be spectated upon
// when the player is in the FieldPromoting state.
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
	if (C.bIsPlayer && C.Pawn != None)
	{
		if ( Viewer.IsFieldPromoting() )
		{
			aiGuy = InfantryUSA(C.Pawn);

			if ( FieldPromotionCanPromote( Viewer, aiGuy) )
			{
				rslt = true;
			}
			else
			{
				rslt = false;
			}
		}
		else if ( Viewer.IsSpectating() )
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

function ActivateVictoryConditions(bool gameOn)
{
	local gbxVictoryCondition vc;
	
	foreach DynamicActors(class'gbxVictoryCondition', vc)
	{
		vc.SetGameOn(gameOn);
	}
}

function TriggerMapEvent(bool gameOn)
{
	local Name EventName;
	local PlayerController PC;
	local string MemTag;

	if (gameOn)
	{
		EventName = 'EventGameOn';
	}
	else
	{
		EventName = 'EventGameOff';
	}

	for (PC = Level.PlayerControllerList; PC != None; PC = PC.nextPlayerController)
	{
		if (PC != None && PC.Player.SplitIndex != 1)
		{
		 	PC.ClientTriggerEvent(EventName, None, None);
		}
	}

	PC = Level.GetLocalPlayerController();
	
	if (WargamePlayerController(PC).bCheckpointMemLog)
	{
		if (gameOn)
		{
			MemTag = Level.GetLevelFileName() $ "_Start";
		}
		else
		{
			MemTag = Level.GetLevelFileName() $ "_End";
		}

		PC.ConsoleCommand("STAT REPORTALL " $ MemTag);
		PC.ConsoleCommand("MEM DETAILED " $ MemTag);
		PC.ConsoleCommand("DUMPTIMERS " $ MemTag);
		PC.ConsoleCommand("CLEARTIMERS");
	}
}

function CallInReinforcements( Controller C )
{
	local MultiplayerUnit mpUnit;
	local int iMaxNumberFireTeams;
	local gbxPlayerController PC;
	local gbxPawn pawn;
	local Unit mySubUnit;
	local int iReinforcementType;
	local int iReinforcementIndex;

	//Log( self$ " WargameMultiplayer::CallInReinforcements()", 'PSV');

	// Default to not allowing reinforcements unless told otherwise
	iMaxNumberFireTeams = 0;

	PC = gbxPlayerController( C );

	// Check to see if we think we can call in reinforcements
	if ( PC != None && PC.PlayerReplicationInfo != None )
	{
		// Do we have any soldiers left to reinforce with?
		if ( PC.PlayerReplicationInfo.NumLives > 0 )
		{
			//Log( self$ " WargameMultiplayer::CallInReinforcements() PlayerReplicationInfo.NumLives:" $PC.PlayerReplicationInfo.NumLives, 'PSV');		

			pawn = gbxPawn( PC.Pawn );
			mpUnit = MultiplayerUnit( pawn.MyUnit );
			if ( mpUnit != None )
			{
				//Log( self$ " WargameMultiplayer::CallInReinforcements() mpUnit:" $mpUnit$ " PC.StartSpot: " $pawn.LastStartSpot, 'PSV');
				
				if ( PC.SpawnController != None )
				{
					iMaxNumberFireTeams = GetMaxFireteamsForPlayer(PC);

					// Verify that the player has an empty fireteam
					if ( mpUnit.NumSubUnits < iMaxNumberFireTeams )
					{
						//Log( self$ " WargameMultiplayer::CallInReinforcements() mpUnit.NumSubUnits: " $mpUnit.NumSubUnits$ " iMaxNumberFireTeams:" $iMaxNumberFireTeams, 'PSV');				

						// Figure out which fireteam is still alive
						// There could be none remaining...
						if ( mpUnit.NumSubUnits > 0 )
						{
							if ( mpUnit.SubUnits[0] != None )
							{
								mySubUnit = mpUnit.SubUnits[0];
								iReinforcementIndex = 1;
							}
                            else
							{
								mySubUnit = mpUnit.SubUnits[1];
								iReinforcementIndex = 0;
							}
							
							if ( mySubUnit.UnitType == 0 )
								iReinforcementType = 1;
							else
								iReinforcementType = 0;

							//Log( self$ " WargameMultiplayer::CallInReinforcements() We have 1/2 fireteams, sending reinforcements!", 'PSV');	
							PC.SpawnController.TriggerTeamByUnitType( iReinforcementType, PC );
						}
						else
						{
							if ( iMaxNumberFireTeams == 1 )
							{
								// If we're only allowed one fireteam, trigger the spawn controller so we get the type of fireteam we were assigned by the level designer
								//Log( self$ " WargameMultiplayer::CallInReinforcements() We have 0/1 fireteams, sending reinforcements!", 'PSV');	
								TriggerEvent( pawn.LastStartSpot.Event, self, pawn );
								iReinforcementIndex = 0;
							}
							else
							{
								// Otherwise, just trigger the assault team since both teams are dead
								//Log( self$ " WargameMultiplayer::CallInReinforcements() We have 0/2 fireteams, sending reinforcements!", 'PSV');	
								PC.SpawnController.TriggerTeamByUnitType( 0, PC );
								iReinforcementIndex = 0;
							}
						}
						
						// Notify player that reinforcements have arrived.
						if ( mpUnit.SubUnits[iReinforcementIndex] != None )
						{							
							//Log( self$ " WargameMultiplayer::CallInReinforcements() Incrementing iReplicatedReinforcements variable of Unit so effect happens on client.", 'PSV');	
							mpUnit.SubUnits[iReinforcementIndex].iReplicatedReinforcements++;
						}
						else
						{
							Log( self$ " WargameMultiplayer::CallInReinforcements() ###ERROR!!! Unit just reinforced is not at index " $iReinforcementIndex$ " like it should be!");	
						}
					}
				}
			}
		}
	}
}

// Returns the number of fireteams a player can have depending on team and number of players
function int GetMaxFireteamsForPlayer(gbxPlayerController PC)
{
	local int maxFireteams;

	maxFireteams = 0;

	if (PC.SpawnController != None)
	{
		maxFireteams = PC.SpawnController.GetMaxFireteamsForPlayer(PC);
	}

	return maxFireteams;
}

function int GetNumberofPlayersOnTeam(ETeamIdentifier team)
{
	local int count;
	local WargameTeamInfo teamInfo;

	teamInfo = GetTeam(team);

	log( self$ " GetNumberofPlayersOnTeam() team: " $team$ " teamInfo: "$teamInfo, 'MP' );

	if (teamInfo != None)
	{
		count = teamInfo.Size;
		log( self$ " GetNumberofPlayersOnTeam() count: "$count, 'MP' );
	}

	return count;
}

function int GetNumberOfActualPlayers()
{
	local int count;

	count = GetNumberofPlayersOnTeam(TEAM_US) + GetNumberofPlayersOnTeam(TEAM_German);

	return count;
}

function bool IsPlayerUnderdog( ETeamIdentifier team )
{
	local WargameTeamInfo teamInfo, otherTeamInfo;	
	
	teamInfo = GetTeam( team );

	if ( team == TEAM_US )
	{
		otherTeamInfo = GetTeam(TEAM_German);
	}
	else
	{
		otherTeamInfo = GetTeam(TEAM_US);
	}

	return ( otherTeamInfo.Size > teamInfo.Size );
}

exec function SetGameOn(bool gameOn)
{
	//log( "WargameMultiplayer::SetGameOn("$gameOn$")", 'MP' );
	
	GotoState('PendingMatch');
}


auto state PreMatch
{
	function PutPlayerInLobby( PlayerController NewPlayer )
	{
		// assign a lobby team selection for the new player
		if (NewPlayer.PlayerReplicationInfo.Team.TeamIndex == ETeamIdentifier.TEAM_US)
		{
			log("WargameMultiplayer:PreMatch::PostLogin - " $NewPlayer @"Using current USA team choice.", 'MP');
			NewPlayer.PlayerReplicationInfo.InitializeTeam(ETeamIdentifier.TEAM_US);
		}
		else if (NewPlayer.PlayerReplicationInfo.Team.TeamIndex == ETeamIdentifier.TEAM_German)
		{
			log("WargameMultiplayer:PreMatch::PostLogin - " $NewPlayer @"Using current German team choice.", 'MP');
			NewPlayer.PlayerReplicationInfo.InitializeTeam(ETeamIdentifier.TEAM_German);
		}
		else
		{
			if (NewPlayer.PlayerReplicationInfo.GetLobbyTeamCount(ETeamIdentifier.TEAM_US) <= NewPlayer.PlayerReplicationInfo.GetLobbyTeamCount(ETeamIdentifier.TEAM_German))
			{
				log("WargameMultiplayer:PreMatch::PostLogin - " $NewPlayer @"Choosing USA team.", 'MP');
				NewPlayer.PlayerReplicationInfo.InitializeTeam(ETeamIdentifier.TEAM_US);
			}
			else
			{
				log("WargameMultiplayer:PreMatch::PostLogin - " $NewPlayer @"Choosing German team.", 'MP');
				NewPlayer.PlayerReplicationInfo.InitializeTeam(ETeamIdentifier.TEAM_German);
			}
		}

		// put them in the (correct) lobby state
		if (Level.Game.IsA('WargameSkirmish'))
		{
			if (Level.Game.bNoLobby)
				NewPlayer.GotoState('Lobby_Skirmish_Wait');
			else
				NewPlayer.GotoState('Lobby_Skirmish');
		}
		else
		{
			NewPlayer.GotoState('Lobby');
		}
	}

	event PostLogin( PlayerController NewPlayer )
	{
		Super.PostLogin( NewPlayer );

		PutPlayerInLobby(NewPlayer);
	}

    function BeginState()
    {
        local Controller P;
		local gbxBaseFireTeamSpawnController memoryFireTeamSpawnController;
        
		Super.BeginState();
		log("WargameMultiplayer:PreMatch::BeginState");

		// put all existing players in the lobby
        for (P=Level.ControllerList; P!=None; P=P.NextController )
		{
            if ( P.IsA('PlayerController') && (P.PlayerReplicationInfo != None))
			{
				PutPlayerInLobby(PlayerController(P));
			}
		}

		if (ForMemoryReport == true)
		{
			foreach DynamicActors( class'gbxBaseFireTeamSpawnController', memoryFireTeamSpawnController )
			{
				log(self $ " WargameMultiplayer::PreMatch BeginState(): Triggering " $ memoryFireTeamSpawnController, 'MP');
				memoryFireTeamSpawnController.TriggerTeamForMemoryReport();
			}

			ForMemoryReport = false; //Only do this once.
		}
	}

	function EndState()
	{
		//DS-BEGIN: Force players to tell Xbox Live stats about their joining the game. Pregame call
		local Controller P;
		for (P=Level.ControllerList; P!=None; P=P.NextController )
		{
			if ( P.IsA('PlayerController') && (P.PlayerReplicationInfo != None))
			{
				WargamePlayerController(P).ClientGameStarted();
			}
		}
		//DS-END
		TeamsClearAllPreviousSettings();
		TeamsAssignPlayersBasedOnLobbySettings();
		TeamsAssignReinforcements();
	}
	
	function Tick(float delta)
	{
		local PlayerReplicationInfo pri;
		local int usa_ready_count;
		local int german_ready_count;

		global.Tick(delta);

		usa_ready_count = 0;
		german_ready_count = 0;

		if ( Level.NetMode == NM_DedicatedServer )
		{
			ForEach DynamicActors(class'PlayerReplicationInfo', pri)
			{
				if ( pri.IsTeamUSA() )  // is this USA player ready?
					usa_ready_count++;
				if ( pri.IsTeamGerman() )  // is this German player ready?
					german_ready_count++;
			}

			// see if total number of ready players == MaxPlayers...
			if ((usa_ready_count + german_ready_count) >= Level.Game.MaxPlayers)
			{
				if (abs(usa_ready_count - german_ready_count) <= 1)  // even teams (or only 1 player difference between them)?
				{
					if (GameReplicationInfo.LobbyCountdownTime < 0)
					{
						GameOnTime = Level.UniversalTimeSeconds + 5.0f;  // start in 5 seconds
					}

					GameReplicationInfo.LobbyCountdownTime = Ceil(GameOnTime - Level.UniversalTimeSeconds);

					if (GameOnTime <= Level.UniversalTimeSeconds)
						SetGameOn(true);  // game on dude!

					return;
				}
			}

			GameReplicationInfo.LobbyCountdownTime = -1;  // not all players ready yet
		}
	}
	
	function TeamsClearAllPreviousSettings()
	{
		local Controller P;
		local TeamInfo team;

        for (P=Level.ControllerList; P!=None; P=P.NextController )
		{
            if ( P.IsA('PlayerController') && (P.PlayerReplicationInfo != None))
			{
				team = P.PlayerReplicationInfo.Team;
				if (team != None)
				{
					team.RemoveFromTeam(P);
				}
			}
		}
	}
	
	function TeamsAssignPlayersBasedOnLobbySettings()
	{
		local XBoxAddr EmptyAddr;
		local Controller P;
		local PlayerController PC;
		local ETeamIdentifier desiredTeam;
        local int desiredTeamId;
		local int voiceChannel;
		
		// set up the teams
		log(self $ " WargameMultiplayer::TeamsAssignPlayersBasedOnLobbySettings(): Setting up teams.", 'MP');
        for (P=Level.ControllerList; P!=None; P=P.NextController )
		{
            if ( P.IsA('PlayerController') && (P.PlayerReplicationInfo != None) )
			{
				if (!P.PlayerReplicationInfo.bOnlySpectator)
				{
					//Get the desired team and desiredTeamId
					if (P.PlayerReplicationInfo.IsTeamUSA())
					{
						desiredTeam = ETeamIdentifier.TEAM_US;
					}
					else
					{
						desiredTeam = ETeamIdentifier.TEAM_German;
					}
					desiredTeamId = P.PlayerReplicationInfo.LobbyGetPlayerTeamRole();

					//Enforce the team selection.
					log("     Player = " $ P $ ", requesting team = " $ desiredTeam $ ", teamRole = " $ desiredTeamId, 'MP');
					ChangeTeamMP(P, desiredTeam, false, desiredTeamId);
				}
					
				// close their lobby
				PlayerController(P).ClientCloseMenu(true,,true);

				if (!P.PlayerReplicationInfo.bOnlySpectator)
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

					PC = PlayerController(P);
					PC.ServerChangeChannel(PC, EmptyAddr, 0, -VoiceChannel - 4);
				}
			}
		}
	}

	function TeamsAssignReinforcements()
	{
		local Controller P;
		local TeamInfo team;
		local ETeamIdentifier teamid;
		local int USSize, DESize;
		local gbxReinforcementRules rules;

		USSize = GetTeam(TEAM_US).Size;
		DESize = GetTeam(TEAM_German).Size;

		foreach DynamicActors(class'gbxReinforcementRules', rules)
		{
			break;
		}

		if (rules != None)
		{
			for (P=Level.ControllerList; P!=None; P=P.NextController )
			{
				if ( P.IsA('PlayerController') && (P.PlayerReplicationInfo != None) && (!P.PlayerReplicationInfo.bOnlySpectator) )
				{
					team = P.PlayerReplicationInfo.Team;
					if (team != None)
					{
						teamid = GetTeambyIndex(team.TeamIndex);

						P.PlayerReplicationInfo.NumLives = rules.GetReinforcementsForTeam(teamid, USSize, DESize);
					}
				}
			}
		}
	}

	function bool GetModifiedPlayerStartView( NavigationPoint Start, out vector Loc, out rotator Rot )
	{
		local gbxMPPlayerStart ps;
		local Actor viewActor;
		local bool result;

		ps = gbxMPPlayerStart(Start);

		if (ps != None)
		{
			if (ps.BriefingRoomViewActor != 'None')
			{
				foreach AllActors(class'Actor', viewActor, ps.BriefingRoomViewActor)
				{
					break;
				}
			}

			if (viewActor != None)
			{
				Loc = viewActor.Location;
				Rot = viewActor.Rotation;

				result = true;
			}
		}

		return result;
	}

	// In the briefing room we only want to use start points that are marked for use here, since they have the associated actor for Location and Rotation
	function float RatePlayerStart(NavigationPoint N, byte Team, Controller Player, int nCheckpointID)
	{
		local float rslt;
		local gbxMPPlayerStart P;

		P = gbxMPPlayerStart(N);
		
		if ( P == None )
		{
			rslt = -10000000;
		}
		else
		{
			if ( P.BriefingRoomViewActor == 'None' )
			{
				rslt = 1.0f + FRand() * 1000.0f; // use a small positive number so that if there isn't a briefing room start, the map won't crash.
			}
			else
			{
				rslt = 100000.0f + FRand() * 1000.0f;
			}
		}

		return rslt;
	}
}

State MatchInProgress
{
	event PostLogin( PlayerController NewPlayer )
	{
		Super.PostLogin( NewPlayer );

		Log( self$ " WargameMultiplayer:state MatchInProgress::PostLogin() going to state 'Spectating'", 'MP' );

		// put them in the spectator state
		NewPlayer.GotoState('Spectating');
	}

    function BeginState()
    {
		Super.BeginState();

		ActivateVictoryConditions(true);
		TriggerMapEvent(true);

		Level.MissionStartTime = Level.TimeSeconds;
	}

	exec function SetGameOn(bool gameOn)
	{
		//log( "WargameMultiplayer::MatchInProgress::SetGameOn("$gameOn$")", 'MP' );
		
		ActivateVictoryConditions(gameOn);
	}
}

State MatchOver
{
	function ScoreKill(Controller Killer, Controller Other) {}

	event PostLogin( PlayerController NewPlayer )
	{
		Super.PostLogin( NewPlayer );

		MoveToDebriefing(NewPlayer);
	}

	function MoveToDebriefing(PlayerController PC)
	{
		PC.ClientLateJoinToDebrefing('LateJoinToDebrefing');
	}
    function BeginState()
    {
		Super.BeginState();

		ActivateVictoryConditions(false);
		TriggerMapEvent(false);
	}

	exec function SetGameOn(bool gameOn);
}

function EndGame(PlayerReplicationInfo Winner, string Reason )
{
	local XBoxAddr EmptyAddr;
	local PlayerController PC;
	local int map_index;

	Super.EndGame(Winner, Reason);

	//The game is over, everyone can talk to each other now.
	foreach DynamicActors( class'PlayerController', PC )
	{
		PC.ServerChangeChannel(PC, EmptyAddr, 0, -VoiceChannelAllPlayers - 4);
	}

//	Level.GetLocalPlayerController().ConsoleCommand("open "$GetURLMap());

	if ( Level.NetMode == NM_DedicatedServer )
	{
		map_index = class'Gameplay.gbxMPMissionList'.static.FindMapIndex( Level.GetLevelFileName() );

		if (map_index == -1)  // not found?
		{
			// select another map at random...
			map_index = Rand( class'Gameplay.gbxMPMissionList'.static.GetMissionCount() );
		}
		else
		{
			map_index++;  // switch to the next map in the list
			if (map_index >= class'Gameplay.gbxMPMissionList'.static.GetMissionCount())
				map_index = 0;
		}

		next_map_index = map_index;

		GameReplicationInfo.NextMapName = class'Gameplay.gbxMPMissionList'.static.GetMap(next_map_index);
	}
}

function RegisterForKilledNotify( gbxVictoryCondition VC )
{
	// Make sure Victory Condition is not already registered...not that *ANYBODY* would do something like that :p
	local int i, currentLength;
	local bool bAlreadyRegistered;
	Log( " WargameMultiplayer::RegisterForKilledNotify()", 'MP' );

	if ( VC == None )
		return;

	currentLength = VictoryConditionsToNotifyOnKilledEvent.Length;

	for( i = 0; i < currentLength; ++i )
	{
		if(	( VictoryConditionsToNotifyOnKilledEvent[i] == VC ) )
		{
			Log( " WargameMultiplayer::RegisterForKilledNotify() VC: "$VC$ " already registered for killed notify.", 'MP' );		
			bAlreadyRegistered = true;
			break;
		}		
	}

	if ( !bAlreadyRegistered )
	{
		Log( " WargameMultiplayer::RegisterForKilledNotify() VC: "$VC$ " is now registered for killed notify.", 'MP' );		
		VictoryConditionsToNotifyOnKilledEvent.Insert( currentLength, 1 );
		VictoryConditionsToNotifyOnKilledEvent[currentLength] = VC;
	}
}

function UnregisterForKilledNotify( gbxVictoryCondition VC )
{
	local int i;
	Log( " WargameMultiplayer::UnregisterForKilledNotify()", 'MP' );

	if ( VC == None )
		return;

	for( i = 0; i < VictoryConditionsToNotifyOnKilledEvent.Length; ++i )
	{
		if(	( VictoryConditionsToNotifyOnKilledEvent[i] == VC ) )
		{
			Log( " WargameMultiplayer::UnregisterForKilledNotify() Found VC: "$VC$ " and unregistered for killed notify.", 'MP' );
			VictoryConditionsToNotifyOnKilledEvent.Remove( i, 1 );
			break;
		}		
	}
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
		log( "WargameMulitplayer::GetCharacterType() - returned MPCharUSC, gbxPC=" $ gbxPC, 'RSC' );
		return MPCharUSC;
	}
	else
	{
		aPlayer.LastStartSpot = PlayerStart(FindPlayerStart( aPlayer ));
		if ((aPlayer.LastStartSpot != None) && aPlayer.LastStartSpot.IsA('gbxMPPlayerStart'))
		{
			if (gbxMPPlayerStart(aPlayer.LastStartSpot).TeamMemberID == 0)
			{
				if (aPlayer.PlayerReplicationInfo.Team.TeamIndex == 1)
				{
					log( "WargameMulitplayer::GetCharacterType() - returned MPPlayer1US", 'RSC' );
					return MPPlayer1US;
				}
				else
				{
					if( gbxPC.bUseGermanAccent )
					{
						//log( "WargameMulitplayer::GetCharacterType() - returned MPPlayer1EG", 'RSC' );
						return MPPlayer1DE;	// removing German Accents
						//return MPPlayer1EG;
					}
					else
					{
						//log( "WargameMulitplayer::GetCharacterType() - returned MPPlayer1DE", 'RSC' );
					return MPPlayer1DE;
				}
			}
			}
			else
			{
	if (aPlayer.PlayerReplicationInfo.Team.TeamIndex == 1)
	{
					log( "WargameMulitplayer::GetCharacterType() - returned MPPlayer2US", 'RSC' );
					return MPPlayer2US;
	}
	else
	{
					if( gbxPC.bUseGermanAccent )
					{
						//log( "WargameMulitplayer::GetCharacterType() - returned MPPlayer2EG", 'RSC' );
						return MPPlayer2DE;	// removing German Accents
						//return MPPlayer2EG;
					}
					else
					{
						//log( "WargameMulitplayer::GetCharacterType() - returned MPPlayer2DE", 'RSC' );
					return MPPlayer2DE;
				}
			}
		}
	}
	}

	log( "WargameMulitplayer::GetCharacterType() - returned MPCharUSC", 'RSC' );
	return MPCharUSC;
}

function bool CanUseCheckpoints( int nCheckpointID )
{
	return false;
}

defaultproperties
{
    bDelayedStart=true
    GameName="Airborne Operations"
    ScoreBoardType="gbxMP.WargameMultiplayerScoreboard"
    //ScoreBoardType="gbxGameplay.WargameScoreboard"
    bRestartLevel=True
    bPauseable=False
	FriendlyFireScale=0.0
	MaxTeams = 2
	MaxTeamSize = 2
	BeaconName="Wargame MP"
	MaxPlayers=4
	TimeLimit = 10
	CountDown=0
	NetWait=0
	ForMemoryReport=false
	bTeamGame=true
}