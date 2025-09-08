class gbx_PopupMenuMPServer extends gbx_PopupMenuBase;

var localized string				StringPromptEndGame;
var localized string				StringPromptRestartGame;

var bool							bPromptingRestart;
var bool							bPaused;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    bShowOnlineIcon=class'GameService.GameService'.static.IsInLobby();

	Super.InitComponent(MyController, MyOwner);

	Controller.LoadPlayerControllerBindings();

	if (PlayerOwner().Level.AuthMode != AM_Live)
		MyComponents[1].Hide();

	if (!EnableFriendsMenu())
		MyComponents[2].Hide();

    if (!class'GameService.GameService'.static.IsInLobby())
		MyComponents[7].Hide();

	if (!PlayerOwner().Level.Game.IsA('WargameSkirmish') || (WargameSkirmish(PlayerOwner().Level.Game).GameType == SGT_TourOfDuty))
		MyComponents[5].Hide();

	LayoutControlArray(MyComponents, LayoutPivotPoint, LayoutSpacing, LayoutPivotStyle);
	MapControls();

	Controller.DebouncePlayerControllers();

	EnableDebugMenu();

	// pause the game
	if(PlayerOwner().Level.Game.bPauseable && PlayerOwner().Level.Game.IsA('WargameSkirmish') && (PlayerOwner().Level.Pauser == None))
	{
		PlayerOwner().SetPause(true);
		bPaused = true;
	}
	OnClose = InternalOnClose;

	DisableSelectAButton();
}

function InternalOnClose(optional Bool bCancelled)
{
	if (bPaused)
		PlayerOwner().SetPause(false);
}

function bool ScreenOnDraw(Canvas C)
{
	if (Controller.bIsConsole)
		DrawAdornmentIcons(C, MyComponents[2]);

	return Super.ScreenOnDraw(C);
}

static function DoEndGame(GUIController C, bool bRestart)
{
	local GameInfo Game;

	Game = C.ViewportOwner.Actor.Level.Game;

	if (bRestart && Game.IsA('WargameSkirmish'))
	{
		// prevent player from moving around and rotating their view while the map reloads...
		C.ViewportOwner.Actor.bInterpolating = true;

		if (C.ViewportOwner.Actor != None)
		{
			C.ViewportOwner.Actor.bIsEndingMission = true;
		}
		ServerTravelSkirmish(C, C.ViewportOwner.Actor.Level.GetLevelFileName(), WargameSkirmish(Game).GetRulesString());
	}
	else
	{
		C.CloseAll(false);
		Game.EndGame(None, "aborted");
	}
}

function bool EndGameAnswer(string answer)
{
	if (answer ~= "YES")
	{
		DoEndGame(Controller, bPromptingRestart);
		return false;
	}

	return true;
}

function PromptEndGame(bool bIsRestart)
{
	local gbx_ScreenQuestion dlg;

	bPromptingRestart = bIsRestart;
	if (bPromptingRestart)
	{
		Controller.OpenMenu("GUI.gbx_DlgMPRestartMission");
	}
	else
	{
		// actually end mission to lobby
		if ((WargameSkirmish(PlayerOwner().Level.Game) != None) && (WargameSkirmish(PlayerOwner().Level.Game).GameType == SGT_TourOfDuty))
			dlg = LaunchQuestionDialog(Controller, class'gbx_SkirmishGameOverServer'.default.StringPromptToLobbyToD, "YESNO AREYOUSURE");
		else
			dlg = LaunchQuestionDialog(Controller, StringPromptEndGame, "YESNO AREYOUSURE");

		dlg.OnAnswer = EndGameAnswer;
	}
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// Resume
			Controller.CloseAll(false); return true; break;

		case 1: // Players
			class'gbx_LivePlayersList'.static.LaunchPlayersList(Controller, Controller.FindPlayerForControllerIndex(Controller.ControllerId), true);
			return true;

		case 2: // Friends
			class'gbx_LiveFriendsList'.static.LaunchFriendsList(Controller, Controller.FindPlayerForControllerIndex(Controller.ControllerId), true);
			return true;

		case 3:	// Options
			if (Controller.bIsConsole){			//NAC Added for PC Options menu support
				return Controller.OpenMenu("GUI.gbx_MenuOptions", String(Controller.FindPlayerForControllerIndex(Controller.ControllerId)) ); 
				break;
			}
			else{
				return Controller.OpenMenu("GUI.gbx_MenuOptionsPC", String(Controller.FindPlayerForControllerIndex(Controller.ControllerId)) ); 
				break;
			}

		case 4: // Return to Lobby
			PromptEndGame(false);
			return true;

		case 5: // Restart Mission (skirmish only)
			PromptEndGame(true);
			return true;

		case 6: // Quit Mission
			return Controller.OpenMenu("GUI.gbx_DlgQuitToMenu"); break;

		case 7: // Logoff Ubi.com
			return Controller.OpenMenu("GUI.gbx_DlgLogoffToMenu"); break;
	}

	return false;
}

event Timer()
{
	UpdateFriendsMenuItem(2);
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_PopupMenuMP");
}

defaultproperties
{
	LayoutSpacing=0.01
	MyComponents(0)=cBlockMenuButton
	MyComponents(1)=cBlockMenuButton
	MyComponents(2)=cBlockMenuButton
	MyComponents(3)=cBlockMenuButton
	MyComponents(4)=cBlockMenuButton
	MyComponents(5)=cBlockMenuButton
	MyComponents(6)=cBlockMenuButton
	MyComponents(7)=cBlockMenuButton

	MyCaptions(0)="Resume Game"
	MyCaptions(1)="Players List"
	MyCaptions(2)="Friends List"
	MyCaptions(3)="Options"
	MyCaptions(4)="End Mission"
	MyCaptions(5)="Restart Mission"
	MyCaptions(6)="Quit to Main Menu"
	MyCaptions(7)="Logoff Ubi.com"

	//WinLeft=0.2
	//WinTop=0.2
	//WinWidth=0.6
	//WinHeight=0.6

	bAllowedAsLast=true
	bRequireFullScreen=true
	ACaption="Select"

	StringPromptEndGame="You are about to end the current mission."
	StringPromptRestartGame="You are about to restart the current mission."
	bShowProfileLabels=false
}
