class gbx_SkirmishLobbyServerOffline extends gbx_SkirmishLobbyServer;
// used for solo, splitscreen

var bool			bPlayer1Ready, bPlayer2Ready;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	GUILog("Opening offline server skirmish lobby....");

	// set up the player colors
	lblProfileName[0].TextColor = class'gbxMP.WargameMultiplayerScoreboard'.default.PlayerColors[0];
	lblProfileName[1].TextColor = class'gbxMP.WargameMultiplayerScoreboard'.default.PlayerColors[1];
}

event HandleParameters( string Param1, string Param2 )
{
	Super.HandleParameters(Param1, Param2);

	FindClient(true);
	EnableServerComponents(true);

	if (IsWaitLobby())
	{
		SetPlayerReady(0, true);
	}

	EnableChat(false);
}

function int GetMaxPlayers()
{
	if (LobbyHasPlayer(1))
		return 2;

	return 1;
}

function bool PlayerIsReady(int playerIndex) 
{
	if (playerIndex == 0)
		return bPlayer1Ready;
	else
		return bPlayer2Ready;
}

function bool LocalPlayersReady()
{
	return PlayersReady();
}

function bool LobbyHasPlayer(int playerIndex) 
{
	if (playerIndex == 0)
		return true;
	else
		return (ClientControllerId != -1);
}

function SetPlayerReady(int playerIndex, bool bReady)
{
	if (playerIndex == 0)
	{
		bPlayer1Ready = bReady;
	}
	else
	{
		bPlayer2Ready = bReady;
	}

	Super.SetPlayerReady(playerIndex, bReady);
}

function FindClient(optional bool bForceUpdate)
{
	local int newControllerId;

	if (ClientControllerId != -1)
		return;

	Controller.LoadPlayerControllerBindings();
	newControllerId = Controller.GetControllerIndexForPlayer(1);
	if (bForceUpdate || (ClientControllerId != newControllerId))
	{
		ClientControllerId = newControllerId;

		if (ClientControllerId == -1)
		{
			meClient = default.meClient;
			RoleChooser[1].Hide();
			EnableClientComponents(false);
			DoToDRefresh();
		}
		else
		{
			EnableClientComponents(true);
			if (IsWaitLobby())
			{
				SetPlayerReady(1, true);
			}
			else
			{
				RoleChooser[1].Show();
			}

			savedGameManifest.GetManifestEntry(meClient, class'gbx_ProfileManager'.Static.GetProfileForController(self, 1));
			DoToDRefresh();
		}
	}
}

function bool InitLocalPlayers()
{
	local string ProfileName;

	ProfileName = class'gbx_ProfileManager'.Static.GetProfileForController(self, 0);
	if (ProfileName != "")
	{
		if(savedGameManifest.GetManifestEntry(meServer, ProfileName))
		{
			DoToDRefresh();
			return true;
		}
	}

	return false;
}

function OnAButton()
{
	if (Controller.ControllerId == ServerControllerId)
	{
		Controller.PlayClickSound(EClickSound.CS_Click);	

		if (IsWaitLobby())
		{
			ConsoleCommand("SetGameOn 1");
			Controller.CloseAll(false);
			return;
		}
		else if (PlayersReady())
		{
			if (PlayerOwner().Level.NetMode == NM_Standalone)
			{
				LaunchSkirmish(Controller,1,"NoLobby?SystemLink?" $GetRulesString(), MissionList.GetExtra());
			}
			else
			{
				ServerTravelSkirmish(Controller, MissionList.GetExtra(), GetRulesString());
			}

			return;
		}
	}
	else if ((Controller.ControllerId == ClientControllerId) && IsWaitLobby())
	{
		return;
	}

	Super.OnAButton();
}

function OnBButton()
{
	if ((Controller.ControllerId == ServerControllerId) && (!PlayerIsReady(0) || IsWaitLobby()))
	{
		if (PlayerOwner().Level.NetMode == NM_Standalone)
		{
			Controller.CloseMenu(true);
		}
		else
		{
			Controller.PlayClickSound(EClickSound.CS_Back);
			Controller.OpenMenu(class'GameEngine'.default.PopupMPMenuClass, "NOCLOSEALL");
		}

		return;
	}

	Super.OnBButton();
}

function Timer()
{
	Super.Timer();

	if (!IsWaitLobby() && (PlayerIsReady(0) || (LobbyHasPlayer(1) && PlayerIsReady(1))))
	{
		SetupBButton(class'gbx_MPLobby'.default.StrUnReady);
	}
	else
	{
		SetupBButton(class'gbx_MPLobby'.default.StrMenu);
	}
}

function string GetPlayerStatusCaption(int inPlayerIndex)
{
	return Super(gbx_ScreenABXY).GetPlayerStatusCaption(inPlayerIndex);
}

function RefreshToDLevels()
{
	local int ToDIndex;

	ToDSkillLevels.Length = 0;

	if (IsWaitLobby())
	{
		TryAddToDLevel( MySkirmish.iSkillToD );
	}
	else
	{
		if (IsUsMode())
			ToDIndex = 1;
		else
			ToDIndex = 2;

		if (ClientControllerId != -1)
		{
			TryAddToDLevel( GetScoreFromManifest(meServer, 3, "", true, ToDIndex) );
			TryAddToDLevel( GetScoreFromManifest(meClient, 3, "", true, ToDIndex) );
		}
		else
		{
			TryAddToDLevel( GetScoreFromManifest(meServer, 3, "", false, ToDIndex) );
		}
	}

	Super.RefreshToDLevels();
}

function bool ShouldDisplayPlayerNum()
{ 
	if (GetMaxPlayers() > 1)
		return !(meServer.ProfileName ~= meClient.ProfileName);

	return false;
}

function GetHighScoreInfo(out int Score, out int playerIndex, string mapName, int modechoice, int skillChoice)
{
	Score = -1;

	if (LobbyHasPlayer(playerIndex))
	{
		if (playerIndex == 0)
		{
			Score = GetScoreFromManifest(meServer, modechoice, mapName, (ClientControllerId != -1), skillChoice);
		}
		else if ((playerIndex == 1) && !(meServer.ProfileName ~= meClient.ProfileName))
		{
			Score = GetScoreFromManifest(meClient, modechoice, mapName, (ClientControllerId != -1), skillChoice);
		}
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
