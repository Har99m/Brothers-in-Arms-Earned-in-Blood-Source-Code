class gbx_MPDebriefing extends gbx_MPBase
	abstract;

var automated GUILabel lblWinner;
var automated GUILabel lblNextMission;

var int WinningTeam;
var localized string TeamNames[3];
var localized string StringNextMission;

const WINNER_ICON_SCALE = 1.75;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    bShowOnlineIcon=class'GameService.GameService'.static.IsInLobby();
	Super.InitComponent(MyController, MyOwner);

//###+ lbouchard : LINKLOSS: Check the connection link for Ubi.com Games
    if (!IsSystemLinkGame())
		bRequireLink=true;
//###- 

	Controller.LoadPlayerControllerBindings();

	OnBButtonEvent = OnBButton;
	OnYButtonEvent = OnYButton;

	OnOpen = DebriefingOpen;
	OnClose = DebriefingClose;

//	edReason = moEditBox(MyComponents[0]);

	lblProfileName[0].bUseTextColorForStyle = true;
	lblProfileName[1].bUseTextColorForStyle = true;
	lblProfileName[2].bUseTextColorForStyle = true;
	lblProfileName[3].bUseTextColorForStyle = true;

	// TODO PARIS REMOVEME
	if (PlayerOwner().bIsDemo)
	{
		SetupBButton();
	}

	// if we're in live mode, enable the y button
	if (PlayerOwner().Level.AuthMode == AM_Live)
	{
		SetupYButton(StrPlayers);
	}

	RemapComponents();
	editText.SetFocus(None);

	SetupPlayerNames();
}

function SetupPlayerNames()
{
	Super.SetupPlayerNames();

	// get rid of the 3,4 slots if there are only 2 players
	if (PlayerOwner().GameReplicationInfo.MaxPlayers <= 2)
	{
		lblProfileName[2].Hide();
		lblProfileName[3].Hide();
	}
	else
	{
		lblProfileName[2].Show();
		lblProfileName[3].Show();
	}
}

function bool ShouldShowControllerInfo(int inPlayerIndex)
{
	return (inPlayerIndex < PlayerOwner().GameReplicationInfo.MaxPlayers);
}

function DebriefingOpen()
{
	WargameMultiplayerScoreboard(PlayerOwner().myHUD.Scoreboard).TeamBoxYOffsetPercentage = 0.15;

	SetTimer(0.15, true);
	Timer();
}

function DebriefingClose(optional Bool bCancelled)
{
	WargameMultiplayerScoreboard(PlayerOwner().myHUD.Scoreboard).TeamBoxYOffsetPercentage = WargameMultiplayerScoreboard(PlayerOwner().myHUD.Scoreboard).default.TeamBoxYOffsetPercentage;

	KillTimer();
}

function SetWinningTeamCaptions()
{
	lblWinner.SetCaption( GetWinningTeam() );
}

function Timer()
{
	if (WinningTeam == 0)
	{
		WinningTeam = GetWinningTeamIndex();
		SetWinningTeamCaptions();
	}

	if (lblNextMission != None)
		lblNextMission.SetCaption( StringNextMission $ GetNextMission() );

	SetupPlayerNames();
}

function bool ScreenOnDraw(Canvas C)
{
	local Scoreboard thescoreboard;
	thescoreboard = PlayerOwner().myHUD.Scoreboard;
	
	if (thescoreboard != None)
	{
		thescoreboard.DrawScoreboard(C, PlayerOwner().myHUD.ScaleX, PlayerOwner().myHUD.ScaleY, true);
	}

	if (Controller.bIsConsole)
	{
		DrawAttachedPlayerStatusIcon(C, 2, lblProfileName[2], false);
		DrawAttachedPlayerStatusIcon(C, 3, lblProfileName[3], true);
	}

	return Super.ScreenOnDraw(C);
}

function OnBButton()
{
	Controller.PlayClickSound(EClickSound.CS_Back);
	Controller.OpenMenu(class'GameEngine'.default.PopupMPMenuClass, "NOCLOSEALL");
}

// Y button will open the players list if in a Live game.
function OnYButton()
{
	class'gbx_LivePlayersList'.static.LaunchPlayersList(Controller, Controller.FindPlayerForControllerIndex(Controller.ControllerId));
}

function int GetWinningTeamIndex()
{
	return PlayerOwner().GameReplicationInfo.WinningTeam;
}

function string GetWinningTeam()
{
	return TeamNames[ WinningTeam ];
}

function string GetNextMission()
{
	return class'Gameplay.gbxMPMissionList'.static.FindMissionName(GetNextMapName(), true);
}

function string GetNextMapName();

function bool ScreenOnDrawPre(Canvas C)
{
	if (!Controller.bIsConsole)
	{
		if (bVisible)
		{
			DrawBars(C, 0.10);

			if (editText.bHasFocus)
				C.SetDrawColor(180,180,160,255);
			else
				C.SetDrawColor(100,100,80,255);

			editText.DrawComponentBackground(C);
		}

		return false;
	}
	else
	{
		return Super.ScreenOnDrawPre(C);
	}
}


//###+ lbouchard : LINKLOSS: Make sure we don't test the link on Open, it seems like to crashes the game
function TestLinkLiveLoss(optional bool bOpened)
{
    if (!bOpened)
    {
		Super.TestLinkLiveLoss(bOpened);
    }
}
//###

function DoLinkLoss(bool bOpened)
{
	if (!Controller.MenuIsOpen("GUI.gbx_DlgLinkLost") && !Controller.MenuIsOpen("GUI.gbx_LiveErrorMessage"))
	{
		HandleLossErrors(-2, false, true);
		if (!bOpened)
		{
			Controller.ReplaceMenu("GUI.gbx_DlgLinkLost");
		}
		else
		{
			Controller.CloseMenu(false);
		}
		bRequireLink = false;
		return;
	}
}

defaultproperties
{
	Begin Object Class=GUILabel Name=clblWinner
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Center
		WinWidth=0.90
		WinHeight=0.050000// NOMERGE 0.08
		WinLeft=0.0500
		WinTop=0.09// NOMERGE 0.17
		bNeverFocus=true
		bMultiLine=true
		bDrawToFit=true
	End Object
	lblWinner=clblWinner

	Begin Object Class=GUILabel Name=clblNextMission
		StyleName="MenuOptionLabel"
		DrawMenuState=2
		TextAlign=TXTA_Center
		WinWidth=0.825
		WinHeight=0.05000
		WinLeft=0.0875000
		WinTop=0.570000// NOMERGE 0.670000
		bNeverFocus=true
	End Object

	// player name labels
	lblProfileName(2)=clblPlayerName3_Alt// NOMERGE
	lblProfileName(3)=clblPlayerName4_Alt// NOMERGE

	ScreenTitle="After Action Report"

    StringProfile="Player:"

	bAllowedAsLast=true
	bRequireFullScreen=true

	TeamNames(0) = "Mission Aborted!"
	TeamNames(1) = "Americans Win!"
	TeamNames(2) = "Germans Win!"

	StringNextMission="Next Mission : "
	bCloseNonTopMost=true
}