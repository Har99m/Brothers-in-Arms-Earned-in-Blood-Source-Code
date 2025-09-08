class gbx_SkirmishLobbyClientOnline extends gbx_SkirmishLobby;
// used for system link, live

var PlayerReplicationInfo			ServerPlayer;
var PlayerReplicationInfo			ClientPlayer;
var GUIComponent					OldClientFocusComp;
var bool							bUnknownMapSelected;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	GUILog("Opening online client skirmish lobby....");

	EnableClientComponents(true);
}

event HandleParameters( string Param1, string Param2 )
{
	Super.HandleParameters(Param1, Param2);

	EnableServerComponents(false);
}

function int GetMaxPlayers()
{
	return GRI.MaxPlayers;
}

function EnableClientComponents(bool bEnable)
{
	if (IsWaitLobby())
		bEnable = false;

	if (!bEnable)
		OldClientFocusComp = FocusedControl;

	Super.EnableClientComponents(bEnable);

	if (bEnable)
	{
		OldClientFocusComp.SetFocus(None);
		OldClientFocusComp = None;
	}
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
	return PlayerIsReady(1);
}

function bool LobbyHasPlayer(int playerIndex) 
{
	return (playerIndex == 0) || (ClientPlayer != None);
}

function SetPlayerReady(int playerIndex, bool bReady)
{
	if (playerIndex == 0)
	{
		return;
	}
	else
	{
		if (ClientPlayer != None)
		{
			ClientPlayer.SetLobbyAttached(bReady);
			ClientPlayer.bLobbyAttached = bReady;	// takes time to propagate so set manually
		}
		else
		{
			return;
		}
	}

	Super.SetPlayerReady(playerIndex, bReady);
}

function string GetSelectedMissionName()
{
	if (MissionList.GetExtra() == "-1")
	{
		return GRI.Skirmish_Mission;
	}

	return Super.GetSelectedMissionName();
}

function PopulateMissionList(gbxMPMissionList.EMissionGameType gameType)
{
	Super.PopulateMissionList(gameType);

	MissionList.Add(StringCaptionMission @StringCaptionMissionUnknown,, "-1");
}

function bool LobbyOnKeyEvent(out byte Key,out byte State,float delta)
{
	return SAB_KeyEvent(Key, State, delta);
}

function OnAButton()
{
	if (IsWaitLobby() || PlayerIsReady(1))
	{
		return;
	}
	else if (bUnknownMapSelected)
	{
		Controller.OpenMenu("GUI.gbx_DlgMissingMap", GRI.Skirmish_Mission);
		return;
	}

	Super.OnAButton();
}

function OnBButton()
{
	if (!PlayerIsReady(1) || IsWaitLobby())
	{
		Controller.PlayClickSound(EClickSound.CS_Back);
		Controller.OpenMenu(class'GameEngine'.default.PopupMPMenuClass, "NOCLOSEALL");
		return;
	}

	Super.OnBButton();
}

function Timer()
{
	local int i;

	ServerPlayer = FindRemotePlayer();

	Super.Timer();

	// update the ui to match the GRI
	i = MissionList.MySpinListControl.Find(GRI.Skirmish_Mission, true);
	bUnknownMapSelected = (i == -1);
	if (bUnknownMapSelected)
	{
		if (PlayerIsReady(1) && !IsWaitLobby())
		{
			SetPlayerReady(1, false);
		}

		i = MissionList.ItemCount() - 1;
	}

	SetSpinIndex(MissionList.MySpinListControl, i );

	SetSpinIndex(TeamChooser.MySpinListControl, GRI.Skirmish_Team );
	SetUIModeChoice( ESkirmishGameType(GRI.Skirmish_Mode) );
	SetSpinIndex(SkillChooser.MySpinListControl, GRI.Skirmish_Skill );
	SetSpinIndex(SkillCustomChooser[0].MySpinListControl, GRI.Skirmish_Skills[0] );
	SetSpinIndex(SkillCustomChooser[1].MySpinListControl, GRI.Skirmish_Skills[1] );
	SetSpinIndex(SkillCustomChooser[2].MySpinListControl, GRI.Skirmish_Skills[2] );

	SetSpinIndex(RoleChooser[0], ServerPlayer.LobbyPlayerSlot);
	SetSpinIndex(RoleChooser[1], ClientPlayer.LobbyPlayerSlot);

	SetupPlayerNames();

	if (!PlayerIsReady(1))
	{
		if (IsWaitLobby())
		{
			SetPlayerReady(1, true);
			SetupAButton();
			SetupBButton(class'gbx_MPLobby'.default.StrMenu);
		}
		else
		{
			SetupAButton(class'gbx_MPLobby'.default.StrReady);
			SetupBButton(class'gbx_MPLobby'.default.StrMenu);
		}
	}
	else
	{
		SetupAButton();
		if (!IsWaitLobby())
			SetupBButton(class'gbx_MPLobby'.default.StrUnReady);
		else
			SetupBButton(class'gbx_MPLobby'.default.StrMenu);
	}
}

function CheckForToDSkillChange()
{
	// check for changes to the skirmish tod skill list from the GRI and reload the UI if changes were found.
	if (SkillLevelMissingFromList(GRI.Skirmish_ToDSkills[0]) || SkillLevelMissingFromList(GRI.Skirmish_ToDSkills[1]))
	{
		GUILog("CheckForToDSkillChange: Client detected new ToD levels");

		ToDSkillLevels.Length = 0;
		TryAddToDLevel(GRI.Skirmish_ToDSkills[0]);
		TryAddToDLevel(GRI.Skirmish_ToDSkills[1]);

		ReEnableToDMode();
	}
}

function FindClient(optional bool bForceUpdate)
{
	// hook up the controller ID when it is available
	if (ClientControllerId == -1)
	{
		Controller.LoadPlayerControllerBindings();
		ClientControllerId = Controller.GetControllerIndexForPlayer(0);
		GUILog("Found client player controller" @ClientControllerId);
	}

	// detect changes to the client player
	if (bForceUpdate || (ClientPlayer != PlayerOwner().PlayerReplicationInfo))
	{
		ClientPlayer = PlayerOwner().PlayerReplicationInfo;
		GRI = PlayerOwner().GameReplicationInfo;

		GUILog("Found client player" @ClientPlayer);
		if (IsWaitLobby())
		{
			GUILog("Setting ready in wait lobby");
			SetPlayerReady(1, true);
		}

		// initialize gui
		SetSpinIndex(RoleChooser[1], ClientPlayer.LobbyPlayerSlot);
	}
}

function bool InitLocalPlayers()
{
	// as with the server, this check needs delayed a bit as it can take some time for these to be set up properly
	if ((ClientPlayer != None) && (class'gbx_ProfileManager'.Static.GetProfileForController(self, 0) != ""))
	{
		if(savedGameManifest.GetManifestEntry(meClient, class'gbx_ProfileManager'.Static.GetProfileForController(self, 0)))
		{
			ClientPlayer.SetSkirmishToDLevel( GetScoreFromManifest(meClient, 3, "", true, 1), GetScoreFromManifest(meClient, 3, "", true, 2) );
			return true;
		}
	}

	return false;
}

function bool ReEnableToDMode()
{
	local bool result;

	result = Super.ReEnableToDMode();
	if (result)
	{
		SetSpinIndex(SkillChooser.MySpinListControl, GRI.Skirmish_Skill );
	}

	return result;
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
		Score = GetScoreFromManifest(meClient, modechoice, mapName, true, skillChoice);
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
