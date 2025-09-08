class gbx_SkirmishGameOverServer extends gbx_SkirmishGameOver;

var localized string					StringToLobby;
var localized string					StringToNextMission;
var localized string					StringPromptToLobby;
var localized string					StringPromptToLobbyToD;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
}

function BuildPlayerList()
{
	local array<PlayerReplicationInfo> pList;

	GetPlayerList(PlayerOwner(), pList, false, false);		// local players
	GetPlayerList(PlayerOwner(), pList, true, true);		// remote players

	if (pList.Length > 0)
		Players[0] = pList[0];

	if (pList.Length > 1)
		Players[1] = pList[1];
}

function MovePlayerToLobby(PlayerReplicationInfo PRI)
{
	local PlayerController PC;
	
	if (PRI != None)
	{
		PC = class'gbx_MPLobbyPlayer'.static.FindPlayerControllerForPRI(PlayerOwner(), PRI);
		if (PC != None)
		{
			PC.ClientGotoState('Debriefing_SkirmishLobby', '');
		}
	}
}

function DoMoveToLobby()
{
	class'GameProfile'.static.ClearProfileCheckpoint(PlayerOwner().Level, true);

	// move the clients to the lobby
	WargameSkirmish(PlayerOwner().Level.Game).GotoState('MatchOver_Lobby');
}
function bool CheckpointPromptAnswer(string answer)
{
	if ((answer ~= "YES") || (answer ~= "OK"))
	{
		DoMoveToLobby();
		return false;
	}

	return true;
}

function OnAButton()
{
	Controller.PlayClickSound(EClickSound.CS_Back);
	Controller.OpenMenu("GUI.gbx_DlgMPRestartMission");
}

function OnXButton()
{
	Controller.PlayClickSound(EClickSound.CS_Back);
	DoMoveToLobby();
}

function StateHandleAButton()
{
	if (!DidPlayersWin())
	{
		Global.OnAButton();
	}
	else
	{
		OnXButton();
	}
}

function int GetBestTimeRemaining()
{
	local int waves;
	local float bestTime1, bestTime2;

	if (SkirmishGetMapStats(class'gbx_ProfileManager'.Static.GetProfileForController(self, 0), waves, bestTime1))
	{
		if (SkirmishGetMapStats(class'gbx_ProfileManager'.Static.GetProfileForController(self, 1), waves, bestTime2))
			bestTime1 = Max(bestTime1, bestTime2);

		if (DidPlayersWin())
			bestTime1 = Max(bestTime1,GetTimeScore());

		return bestTime1;
	}

	return Super.GetBestTimeRemaining();
}

// =======================================================================================================================================================
// State management
// =======================================================================================================================================================
state WaitingForScores
{
	function BeginState()
	{
		SetScreenCaption();
		SetTimer(0.1, true);
	}
	function EndState()
	{
		if (!DidPlayersWin())
		{
			SetupAButton(XCaption);
			SetupXButton(StringToLobby);
		}
		else
		{
			SetupAButton(StringToLobby);
			SetupXButton();
		}
	}
}

state SKR_Objective
{
	function OnXButton()
	{
		local gbx_ScreenQuestion dlg;
		if (!DidPlayersWin() && class'GameProfile'.static.ProfileHasCheckpoint(PlayerOwner().Level, true))
		{
			Controller.PlayClickSound(EClickSound.CS_Back);

			dlg = LaunchQuestionDialog(Controller, StringPromptToLobby, "YESNO AREYOUSURE");
			dlg.OnAnswer = CheckpointPromptAnswer;
		}
		else
		{
			Global.OnXButton();
		}
	}
	function bool Work_SavePlayerScores()
	{
		SkirmishSaveMapStats( class'gbx_ProfileManager'.Static.GetProfileForController(self, 0), 0, 0 );
		SkirmishSaveMapStats( class'gbx_ProfileManager'.Static.GetProfileForController(self, 1), 0, 0 );
		return true;
	}
	function OnAButton()
	{
		StateHandleAButton();
	}
}

state SKR_Time
{
	function bool Work_SavePlayerScores()
	{
		SkirmishSaveMapStats( class'gbx_ProfileManager'.Static.GetProfileForController(self, 0), 0, GetTimeScore() );
		SkirmishSaveMapStats( class'gbx_ProfileManager'.Static.GetProfileForController(self, 1), 0, GetTimeScore() );
		return true;
	}
	function OnAButton()
	{
		StateHandleAButton();
	}
}

state SKR_Defense
{
	function BeginState()
	{
		Super.BeginState();
		SetupAButton(XCaption);
		SetupXButton(StringToLobby);
	}
	function bool Work_SavePlayerScores()
	{
		SkirmishSaveMapStats( class'gbx_ProfileManager'.Static.GetProfileForController(self, 0), GetWavesScore(), 0 );
		SkirmishSaveMapStats( class'gbx_ProfileManager'.Static.GetProfileForController(self, 1), GetWavesScore(), 0 );
		return true;
	}
}

state SKR_ToD
{
	function BeginState()
	{
		Super.BeginState();

		if (!DidPlayersWin())
		{
			SetupAButton(XCaption);
			SetupXButton(StringToLobby);
		}
		else if (CompletedTier())
		{
			SetupAButton(StringToLobby);
			SetupXButton();
		}
		else
		{
			SetupAButton(StringToNextMission);
			SetupXButton(StringToLobby);
		}
	}
	function OnAButton()
	{
		if (!DidPlayersWin())
		{
			class'gbx_ScreenABXY'.static.ServerTravelSkirmish(Controller, 
				WargameSkirmish(PlayerOwner().Level.Game).FindNextToDMap(true), 
				WargameSkirmish(PlayerOwner().Level.Game).GetRulesString(false));
		}
		else if (CompletedTier())
		{
			Global.OnXButton();
		}
		else
		{
			// if we've only completed a mission, simply launch the next one here.
			class'gbx_ScreenABXY'.static.ServerTravelSkirmish(Controller, 
				GRI.NextMapName, 
				WargameSkirmish(PlayerOwner().Level.Game).GetRulesString(true));
		}
	}
	function OnXButton()
	{
		local gbx_ScreenQuestion dlg;

		if (DidPlayersWin())
		{
			Controller.PlayClickSound(EClickSound.CS_Back);

			dlg = LaunchQuestionDialog(Controller, StringPromptToLobbyToD, "YESNO AREYOUSURE");
			dlg.OnAnswer = CheckpointPromptAnswer;
		}
		else
		{
			Global.OnXButton();
		}
	}
	function bool Work_SavePlayerScores()
	{
		local string clientPlayer;

		clientPlayer = class'gbx_ProfileManager'.Static.GetProfileForController(self, 1);

		// save the server slot (always player 0)
		class'GameProfile'.static.SetToDLevelForProfile(PlayerOwner().Level, class'gbx_ProfileManager'.Static.GetProfileForController(self, 0), GRI.MaxPlayers > 1, GRI.FinalScore);

		// save the client if it exists
		if (clientPlayer != "")
			class'GameProfile'.static.SetToDLevelForProfile(PlayerOwner().Level, clientPlayer, GRI.MaxPlayers > 1, GRI.FinalScore);

		return true;
	}
}

defaultproperties
{
	ACaption="Continue"
	XCaption="Restart Mission"

	StringToLobby="To Lobby"
	StringToNextMission="To Next Mission"
	StringPromptToLobby="You are about to quit the current mission.  Your saved checkpoint will be lost."
	StringPromptToLobbyToD="You are about to quit the current Tour of Duty.  Your progress will be lost."
}
