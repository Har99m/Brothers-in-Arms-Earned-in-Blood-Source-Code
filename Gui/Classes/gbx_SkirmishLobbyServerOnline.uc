class gbx_SkirmishLobbyServerOnline extends gbx_SkirmishLobbyServer;
// used for system link, live

var PlayerReplicationInfo			ServerPlayer;
var PlayerReplicationInfo			ClientPlayer;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	GRI = MyController.ViewportOwner.Actor.GameReplicationInfo;
	ServerPlayer = MyController.ViewportOwner.Actor.PlayerReplicationInfo;

	Super.InitComponent(MyController, MyOwner);

	GUILog("Opening online server skirmish lobby....");
}

event HandleParameters( string Param1, string Param2 )
{
	Super.HandleParameters(Param1, Param2);

	SetClientPlayer(None, true);
	EnableServerComponents(true);

	if (IsWaitLobby())
	{
		SetPlayerReady(0, true);
	}

	EnableChat(GetMaxPlayers() > 1);
}

function int GetMaxPlayers()
{
	return GRI.MaxPlayers;
}

function OnMapChanged(string newMap)
{
	Super.OnMapChanged(newMap);

	GRI.Skirmish_Mission = newMap;
}

function OnTeamChanged(int newTeam)
{
	Super.OnTeamChanged(newTeam);

	GRI.Skirmish_Team = newTeam;
}

function OnRoleChanged(int playerIndex, int roleIndex)
{
	if (playerIndex == 0)
	{
		ServerPlayer.SetLobbyPlayerSlot(roleIndex);
	}
	else if (playerIndex == 1)
	{
		ClientPlayer.SetLobbyPlayerSlot(roleIndex);
	}

	Super.OnRoleChanged(playerIndex, roleIndex);
}

function OnGameTypeChanged(int newGameIndex)
{
	GRI.Skirmish_Mode = newGameIndex;

	Super.OnGameTypeChanged(newGameIndex);
}

function OnSkillChanged(int newSkillIndex, int skillLevels[NUM_SKILLSETS])
{
	Super.OnSkillChanged(newSkillIndex, skillLevels);
	GRI.Skirmish_Skill = newSkillIndex;
	GRI.Skirmish_Skills[0] = skillLevels[0];
	GRI.Skirmish_Skills[1] = skillLevels[1];
	GRI.Skirmish_Skills[2] = skillLevels[2];
}

function bool PlayerIsReady(int playerIndex) 
{
	if (!LobbyHasPlayer(playerIndex))
		return false;

	if (playerIndex == 0)
		return ServerPlayer.bLobbyAttached;
	else
		return ClientPlayer.bLobbyAttached;
}

function bool LocalPlayersReady()
{
	return PlayerIsReady(0);
}

function bool LobbyHasPlayer(int playerIndex) 
{
	return (playerIndex == 0) || (ClientPlayer != None);
}

function SetPlayerReady(int playerIndex, bool bReady)
{
	if (playerIndex == 0)
	{
		ServerPlayer.SetLobbyAttached(bReady);
	}
	else
	{
		if (ClientPlayer != None)
			ClientPlayer.SetLobbyAttached(bReady);
		else
			return;
	}

	Super.SetPlayerReady(playerIndex, bReady);
}

function OnAButton()
{
	if (IsWaitLobby())
	{
		Controller.PlayClickSound(EClickSound.CS_Click);	
		ConsoleCommand("SetGameOn 1");
		Controller.CloseAll(false);
		return;
	}
	else if (PlayersReady())
	{
		Controller.PlayClickSound(EClickSound.CS_Click);	
		ServerTravelSkirmish(Controller, MissionList.GetExtra(), GetRulesString());
		return;
	}
	else if (PlayerIsReady(0))
	{
		Controller.OpenMenu("GUI.gbx_DlgServerPlayAlone");
	}

	Super.OnAButton();
}

function OnBButton()
{
	if (!PlayerIsReady(0) || IsWaitLobby())
	{
		Controller.PlayClickSound(EClickSound.CS_Back);
		Controller.OpenMenu(class'GameEngine'.default.PopupMPMenuClass, "NOCLOSEALL");
		return;
	}

	Super.OnBButton();
}

function Timer()
{
	Super.Timer();

	if (ClientPlayer != None)
		SetSpinIndex(RoleChooser[1], ClientPlayer.LobbyPlayerSlot);

	SetupPlayerNames();

	if (!PlayerIsReady(0) || IsWaitLobby())
	{
		SetupBButton(class'gbx_MPLobby'.default.StrMenu);
	}
	else
	{
		SetupBButton(class'gbx_MPLobby'.default.StrUnReady);
	}
}

function SetClientPlayer(PlayerReplicationInfo PRI, optional bool bForce)
{
	if ((bForce || (ClientPlayer == None)) && (PRI != None))
	{
		ClientPlayer = PRI;
		ClientPlayer.SetLobbyPlayerSlot(RoleChooser[1].GetIndex());

		if (!IsWaitLobby())
			RoleChooser[1].Show();

		EnableClientComponents(false);
		DoToDRefresh();
	}
	else if ((bForce || (ClientPlayer != None)) && (PRI == None))
	{
		ClientPlayer = None;

		RoleChooser[1].Hide();
		EnableClientComponents(false);
		DoToDRefresh();
	}
}

function FindClient(optional bool bForceUpdate)
{
	SetClientPlayer(FindRemotePlayer());
}

function bool InitLocalPlayers()
{
	// the initialization of the server needs delayed a bit because the profile is loaded a bit after the screen is constructed
	if ((ServerPlayer != None) && (GetProfileNameForPlayer(ServerPlayer) != ""))
	{
		if(savedGameManifest.GetManifestEntry(meServer, GetProfileNameForPlayer(ServerPlayer)))
		{
			DoToDRefresh();
			return true;
		}
	}

	return false;
}

function int GetToDLevelForPlayer(PlayerReplicationInfo PRI)
{
	if (IsUSMode())
		return PRI.SkirmishToDLevel[0];
	else
		return PRI.SkirmishToDLevel[1];
}

function CheckForToDSkillChange()
{
	// check to see that the server and client's skirmish tod levels are in the list.  If not, refresh
	if ((ServerPlayer != None) && SkillLevelMissingFromList( GetToDLevelForPlayer(ServerPlayer) ) ||
		(ClientPlayer != None) && SkillLevelMissingFromList( GetToDLevelForPlayer(ClientPlayer) ))
	{
		GUILog("CheckForToDSkillChange: Server detected new skirmish skill level choices");
		DoToDRefresh();
	}
}

function RefreshToDLevels()
{
	local int i;

	// refresh the list of tod skill levels on the server
	ToDSkillLevels.Length = 0;

	if (IsWaitLobby())
	{
		TryAddToDLevel( MySkirmish.iSkillToD );
	}
	else
	{
		if (ServerPlayer != None)
		{
			ServerPlayer.SetSkirmishToDLevel( GetScoreFromManifest(meServer, 3, "", true, 1), GetScoreFromManifest(meServer, 3, "", true, 2) );

			TryAddToDLevel( GetToDLevelForPlayer(ServerPlayer) );
		}

		if (ClientPlayer != None)
		{
			TryAddToDLevel( GetToDLevelForPlayer(ClientPlayer) );
		}
	}

	Super.RefreshToDLevels();
	GUILog("CheckForToDSkillChange: Server refreshed available ToD levels");

	// copy to the GRI for the client
	for (i=0; i<2; i++)
	{
		if (i < ToDSkillLevels.Length)
			GRI.Skirmish_ToDSkills[i] = int(ToDSkillLevels[i]);
		else
			GRI.Skirmish_ToDSkills[i] = 0;
	}
}

function bool ShouldShowControllerInfo(int inPlayerIndex)
{
	return (inPlayerIndex < GetMaxPlayers());
}

function GetHighScoreInfo(out int Score, out int playerIndex, string mapName, int modechoice, int skillChoice)
{
	Score = -1;

	if (playerIndex == 0)
	{
		Score = GetScoreFromManifest(meServer, modechoice, mapName, true, skillChoice);
	}

	if (Score == -1)
	{
		playerIndex = -1;
		Super.GetHighScoreInfo(Score, playerIndex, mapName, modeChoice, skillChoice);
	}
}

defaultproperties
{
}
