class gbx_MPLobbyServer extends gbx_MPLobby;


var int					ServerPlayerSlot;

var localized string	strRemovePlayer;
var localized string	strBeginGame;
var localized string	strCancelCountdown;
var localized string	strSpeedupCountdown;

var float				CountdownStopTime;					

var bool				ServerMayPlayAlone;
var bool				AllowUnbalancedTeams;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	GUILog("Opening server lobby....");
	Super.InitComponent(MyController, MyOwner);

	// initialize the server player slot to be the same as the player slot the server is in
	SetServerPlayerSlot(PlayerMarkers[0].MyPlayerSlot);	// server is always controller 0
}

function Timer()
{
	local gbx_MPLobbyPlayer selPlayer;
	local int marker;

	Super.Timer();

	selPlayer = PlayerSlots[ServerPlayerSlot];
	if (selPlayer != None)
	{
		marker = GetPlayerMarkerAttachedToSlot(selPlayer.MyPlayerSlot);

		if ((marker != -1) && (marker != FindPlayerMarkerForController(Controller.GetControllerIndexForPlayer(0)) ))
		{
			SetupXButton(strRemovePlayer);
		}
		else
		{
			SetupXButton();
		}
	}

	if (AllReady())
		SetupAButtonCaptions(strBeginGame, StrReady);
	else
		SetupAButtonCaptions("", StrReady);
}

function int GetAttachmentSlotForLocalPlayer(int localControllerNum)
{
	if (localControllerNum == Controller.GetControllerIndexForPlayer(0))
		return ServerPlayerSlot;

	return Super.GetAttachmentSlotForLocalPlayer(localControllerNum);
}

function SetServerPlayerSlot(int slot)
{
	GUILog("Setting ServerPlayerSlot=" $slot $" with current server player slot=" $PlayerMarkers[0].MyPlayerSlot);
	ServerPlayerSlot = slot;
}

function OnChooseSlot(int marker, int slot)
{
	Super.OnChooseSlot(marker, slot);
	if (Controller.ControllerID == Controller.GetControllerIndexForPlayer(0))	// the "host" controller
	{
		SetServerPlayerSlot(slot);
	}
}

function int PrevSlot(int marker)
{
	local int slot;

	// if we're the host controller and attached, move the cursor instead
	if ((Controller.ControllerID == Controller.GetControllerIndexForPlayer(0)) && PlayerMarkers[marker].IsAttached())
	{
		slot = GetPrevSlot(ServerPlayerSlot);
		OnChooseSlot(marker, slot);
		return slot;
	}
	
	return Super.PrevSlot(marker);
}

function int NextSlot(int marker)
{
	local int slot;

	// if we're the host controller and attached, move the cursor instead
	if ((Controller.ControllerID == Controller.GetControllerIndexForPlayer(0)) && PlayerMarkers[marker].IsAttached())
	{
		slot = GetNextSlot(ServerPlayerSlot);
		OnChooseSlot(marker, slot);
		return slot;
	}
	
	return Super.NextSlot(marker);
}

function int ChangeTeam(int marker)
{
	local int slot;

	// if we're the host controller and attached, move the cursor instead
	if ((Controller.ControllerID == Controller.GetControllerIndexForPlayer(0)) && PlayerMarkers[marker].IsAttached())
	{
		slot = GetTeamChangeSlot(ServerPlayerSlot);
		OnChooseSlot(marker, slot);
		return slot;
	}

	return Super.ChangeTeam(marker);
}

function bool AllReady()
{
	local int plUSA, plGerman;
	if (GetPlayerCounts(plUSA, plGerman))
	{
		return AllowUnbalancedTeams || (abs(plUSA - plGerman) <= 1);
	}

	return false;
}

NotInShip function ShouldAllowServerToPlayAlone()
{
	ServerMayPlayAlone = true;	
}

function bool EverybodyReadyToGo()
{
	local int plUSA, plGerman;
	local bool bAllReady;

	bAllReady = GetPlayerCounts(plUSA, plGerman);

	// 2v1, 2v2, 1v1
	// TODO: what to do when it's 1v0
	if (!bAllReady)
	{
		// TODO: allow server to start game anyway?
		GUILog("Lobby StartGameClick - all players not ready");
		return false;
	}
	else if ( abs(plUSA - plGerman) > 1 )
	{
		// TODO: notify that the teams are out of wack
		GUILog("Lobby StartGameClick - teams unbalanced, USA=" $plUSA $" German=" $plGerman);
		return AllowUnbalancedTeams;
	}
	else if ( (plUSA + plGerman) == 1 )
	{
		ShouldAllowServerToPlayAlone();

		if (!ServerMayPlayAlone)
		{
			Controller.OpenMenu("GUI.gbx_DlgServerPlayAlone");
		}

		return ServerMayPlayAlone;
	}
	else
	{
		return true;
	}
}

function ResolvePlayerAssignments()
{
	local WargamePlayerController PC;
	local PlayerReplicationInfo pri;
	local GameInfo gi;

	gi = PlayerOwner().Level.Game;

	ForEach PlayerOwner().DynamicActors(class'WargamePlayerController', PC)
	{
		pri = PC.PlayerReplicationInfo;

		// Bug 8848: Guys that joined during the countdown should become spectators
		if (FindPlayerMarker(pri) == -1)
		{
			pri.bIsSpectator = true;
			pri.bOnlySpectator = true;
			pri.bOutOfLives = true;

			gi.NumSpectators++;
			gi.NumPlayers--;

			PC.ServerSpectate();
			PC.ClientGotoState('Spectating', 'Begin');
		}
	}
}

// need to figure out what to do if the server op decides to "just go"
function bool TryStartGame()
{
	if (EverybodyReadyToGo())
	{
		ResolvePlayerAssignments();
		ConsoleCommand("SetGameOn 1");
		Controller.CloseAll(false);
	
		class'GameService.GameService'.static.StartMatch();
		
		return true;
	}
}

// on the server, X button detaches a player from the current slot
function OnXButton()
{
	local int marker;
	local gbx_MPLobbyPlayer selPlayer;

	if (Controller.ControllerId == Controller.GetControllerIndexForPlayer(0))
	{
		selPlayer = PlayerSlots[ServerPlayerSlot];
		if (selPlayer != None)
		{
			marker = GetPlayerMarkerAttachedToSlot(selPlayer.MyPlayerSlot);
			if (marker != -1)
			{
				PlayerMarkers[marker].AttachToSlot(false);
			}
		}
	}
}

function OnBButton()
{
	local int marker;

	marker = FindPlayerMarkerForController(Controller.ControllerId);
	if (marker != -1)
	{
		if (PlayerMarkers[marker].IsAttached())
		{
			PlayerMarkers[marker].AttachToSlot(false);

			// resynchronize the marker with the server cursor
			if (Controller.ControllerID == Controller.GetControllerIndexForPlayer(0))
			{
				PlayerMarkers[marker].SetPlayerSlot(ServerPlayerSlot);
				OnChooseSlot(marker, ServerPlayerSlot);
			}
		}
		else
		{
			Controller.PlayClickSound(EClickSound.CS_Back);
			Controller.OpenMenu(class'GameEngine'.default.PopupMPMenuClass, "NOCLOSEALL");
		}
	}
}


function OnAButton()
{
	local int marker;

	if (!Controller.bIsConsole || (Controller.ControllerId == Controller.GetControllerIndexForPlayer(0)))
	{
		marker = FindPlayerMarkerForController(Controller.GetControllerIndexForPlayer(0));
		if (PlayerMarkers[marker].IsAttached())
		{
			Controller.PlayClickSound(EClickSound.CS_Click);

			if (EverybodyReadyToGo())
			{
				StartCountdown();
			}
			return;
		}
	}

	Super.OnAButton();
}

function ProcessChatCommand(string text)
{
	local string PlayerName;
	local string ChatCommand;

	if (Left(text, 1) == "/")
	{
		ChatCommand = Right(text, (Len(text)-1));

		if (Left(ChatCommand, 4) ~= "kick")
		{
			PlayerName = Right(ChatCommand, (Len(ChatCommand)-5)); // length of the word kick plus the space

			if (PlayerName == "")
			{
				ProcessChatCommand("/help");
			}
			else
			{
				txtChatBox.AddText("Kicked " $ PlayerName $ " out of the game session.");
				PlayerOwner().ConsoleCommand("kick " $ PlayerName);
			}
		}
		else if (Left(ChatCommand, 4) ~= "help")
		{
			txtChatBox.AddText("Use /kick <playername> to kick a player from the game session.");
		}
		else
		{
			txtChatBox.AddText("Unrecognized command. Use /help to get help.");
		}
	}
	else
	{
		Super.ProcessChatCommand(text);
	}
}

// =======================================================================================================================================================
// Countdown stuff
// =======================================================================================================================================================

function StartCountdown()
{
	GotoState('Countdown');
}

state CountDown extends CountDownBase
{
	function bool LobbyOnXControllerEvent(byte Id, eXControllerCodes iCode)
	{
		return SAB_OnXControllerEvent(Id, iCode);
	}

	function bool LobbyOnKeyEvent(out byte Key,out byte State,float delta)
	{
		return SAB_KeyEvent(Key, State, delta);
	}

	function OnBButton()
	{
		StopCountdown(COUNTDOWN_ABORTED);
	}

	function OnAButton()
	{
		CountdownStopTime -= 1.0f;
	}

	function OnXButton()
	{
	}

	function OnYButton()
	{
	}

	function StopCountdown(int Status)
	{
		assert(Status < 0);

		if (Status == COUNTDOWN_ABORTED ||
			(Status == COUNTDOWN_SUCCESS && !TryStartGame()))
		{
			UnHideUnwantedControls();
			GotoState('');

			PlayerOwner().GameReplicationInfo.LobbyCountdownTime = COUNTDOWN_ABORTED;
		}
		else
		{
			PlayerOwner().GameReplicationInfo.LobbyCountdownTime = Status;
		}
	}

	function Timer()
	{
		local int difference;
		local float diffBeforeCeil;

		if (PlayerOwner().Level.UniversalTimeSeconds >= CountdownStopTime)
		{
			StopCountdown(COUNTDOWN_SUCCESS);
		}
		else
		{
			diffBeforeCeil = (CountdownStopTime - PlayerOwner().Level.UniversalTimeSeconds);
			difference = Ceil(diffBeforeCeil);
			
			if (difference != PlayerOwner().GameReplicationInfo.LobbyCountdownTime)
			{
				PlayerOwner().GameReplicationInfo.LobbyCountdownTime = difference;
			}
		}

		Super.Timer();
	}

	function TestLinkLiveLoss(optional bool bOpened)
	{
		Super.TestLinkLiveLoss(bOpened);
		//###+ lbouchard: LINKLOSS: We test link loss even on PC, for Ubi.com menus
		//SDJ 03/07/2005: The Ubi.com link test was being done even in LAN games!
		if (!IsSystemLinkGame() && !Controller.LiveFunc.IsLinkActive())
		//oldcode if (Controller.bIsConsole && !Controller.LiveFunc.IsLinkActive())
		//###-
		{
			StopCountdown(COUNTDOWN_ABORTED);
		}
	}

	function HandleLossErrors(int iLostController, bool bLostLive, bool bLostLink)
	{
		StopCountdown(COUNTDOWN_ABORTED);
	}

	function BeginState()
	{
		HideUnwantedControls();

		PlayerOwner().GameReplicationInfo.LobbyCountdownTime = COUNTDOWN_TIME;
		CountdownStopTime = PlayerOwner().Level.UniversalTimeSeconds + COUNTDOWN_TIME;

//		SetupAButton(strSpeedupCountdown);
		SetupBButton(strCancelCountdown);
	}
}

defaultproperties
{
	strRemovePlayer="Unready Player"
	strBeginGame="Begin Game"

	strCancelCountdown="Stop Countdown"
	strSpeedupCountdown="Continue"

	ServerMayPlayAlone=false
	AllowUnbalancedTeams=false
}
