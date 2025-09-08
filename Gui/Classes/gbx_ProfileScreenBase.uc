
class gbx_ProfileScreenBase extends gbx_ScreenABXY;
//	Abstract;

// param1 : SIGNIN | PROFILE
// param2 : auto-signin account

var automated 	gbx_ProfileChooserNew1P	ProfileChooser;
var automated 	gbx_ProfileChooserNew2P	ProfileChooser2;

var int	ConnectedControllerCount;
var int	UsedControllerCount;
var string AutoSignInAccount;
var bool LiveOnlyMode;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	OnXControllerEvent=PS_OnXControllerEvent;
	OnCanClose = PS_CanClose;
	OnOpen = PS_OnOpen;
	SetTimer(0.25f, true);
}

event HandleParameters(string Param1, string Param2)
{
//	local int iP1, i;
	Super.HandleParameters(Param1, Param2);

	if (Param1 == "SIGNIN")
	{
		AutoSignInAccount = Param2;
		LiveOnlyMode = AutoSignInAccount != "";

		ProfileChooser.SetMode(true);
		ProfileChooser2.SetMode(true);
	}
	else
	{
		ProfileChooser.SetMode(false);
		ProfileChooser2.SetMode(false);
	}
}

function PS_OnOpen()
{
	FullUpdate();
	Timer();
}

function bool PS_CanClose(optional Bool bCancelled)
{
	// handle this ourselves
	return false;
}

function bool ScreenOnDraw(Canvas C)
{
	C.DrawColor = Controller.BackgroundBoxColor;
	DrawBackground(C, HorizontalOffset(0.495), VerticalOffset(0.20), 0.01*ActualWidth(), 0.60*ActualHeight());

	ProfileChooser.DrawChooser(C);
	ProfileChooser2.DrawChooser(C);

	return Super.ScreenOnDraw(C);	// still do the other stuff
}


function bool PS_OnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if (ProfileChooser.HandleXControllerEvent(Id, iCode))
	{
		TestExitConditions();
		return true;
	}
	if (ProfileChooser2.HandleXControllerEvent(Id, iCode))
	{
		TestExitConditions();
		return true;
	}

	return true;
}

function CountConnectedControllers()
{
	local int i;

	ConnectedControllerCount = 0;
	UsedControllerCount = 0;

	for (i=0; i<4; i++)
	{
		if (Controller.LiveFunc.IsControllerConnected(i))
			ConnectedControllerCount++;
	}

	if (Controller.CurrentControllers[0] != -1) UsedControllerCount++;
	if (Controller.CurrentControllers[1] != -1) UsedControllerCount++;
}

event Timer()
{
	CountConnectedControllers();

	ProfileChooser.Tick();
	ProfileChooser2.Tick();

	TestExitConditions();
}

function TestExitConditions()
{
	if (CanCancel(0) && CanCancel(1))
	{
		ProfileChooser.ScreenClosed(true);
		ProfileChooser2.ScreenClosed(true);

		// ok hacksaw time.  if our parent is gbx_MenuMain, we need to unset "strOnOpenTarget" because we cancelled
		if (gbx_MenuMain(ParentPage) != None)
			gbx_MenuMain(ParentPage).strOnOpenTarget = "";

		Controller.CloseMenu(true);
		return;
	}
	else if (IsReady(0) && IsReady(1))
	{
		ProfileChooser.ScreenClosed(false);
		ProfileChooser2.ScreenClosed(false);
		return;
	}
}

function bool CanCancel(int index)
{
	if (index == 0)
		return ProfileChooser.bCancel;
	else if (index == 1)
		return ProfileChooser2.bCancel;

	return false;
}

function bool IsReady(int index)
{
	if (index == 0)
		return ProfileChooser.TestReady();
	else if (index == 1)
		return ProfileChooser2.TestReady();

	return false;
}

function name GetPlayerState(int index)
{
	if (index == 0)
		return ProfileChooser.GetStateName();
	else if (index == 1)
		return ProfileChooser2.GetStateName();

	return '';
}

function SetReady(int index, bool bReady)
{
	if (index == 0)
		ProfileChooser.SetReady(bReady);
	else if (index == 1)
		ProfileChooser2.SetReady(bReady);
}

function FullUpdate()
{
	ProfileChooser.DoFullUpdate();
	ProfileChooser2.DoFullUpdate();
}

function bool ShouldShowControllerInfo(int index)
{
	if (index == 0)
		return ProfileChooser.GetControllerIndex() != -1;
	else if (index == 1)
		return ProfileChooser2.GetControllerIndex() != -1;

	return true;
}

function int GetControllerInfoIndex(int inPlayerIndex)
{
	return Controller.GetControllerIndexForPlayer(inPlayerIndex);
}

function TestLinkLiveLoss(optional bool bOpened)
{
	local int i1, i2;

	if (!Controller.bIsConsole || ((Controller.ActivePage != self) && !Controller.ActivePage.IsTopMost()))
		return;

	if (Controller.bHandledInput && (Controller.ActivePage == self))
	{
		i1 = Controller.GetControllerIndexForPlayer(0);
		i2 = Controller.GetControllerIndexForPlayer(1);

		if (class'gbx_DlgControllerLost'.static.TestLostController(self, i1))
			return;
		if (class'gbx_DlgControllerLost'.static.TestLostController(self, i2))
			return;
	}

	if (PlayerOwner().Level.UniversalTimeSeconds > fNextLinkLiveTest)
	{
		fNextLinkLiveTest = PlayerOwner().Level.UniversalTimeSeconds + LINK_LIVE_TEST_INTERVAL;

		if (ProfileChooser.TestLinkLiveLoss(bOpened))
		{
			if (!bOpened)
			{
				DoLiveLoss(bOpened);
			}
		}
		if (ProfileChooser2.TestLinkLiveLoss(bOpened))
		{
			if (!bOpened)
			{
				DoLiveLoss(bOpened);
			}
		}
	}
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveFriendsList");
	C.PreloadMenu("GUI.gbx_LiveLeaderboardMapSelect");
	C.PreloadMenu("GUI.gbx_LiveDlgSignOut");
//	C.PreloadMenu("GUI.gbx_LiveDlgContentDownload");
	C.PreloadMenu("GUI.gbx_LiveQueryQuickMatch");
	C.PreloadMenu("GUI.gbx_LiveOptiMatchRules");
	C.PreloadMenu("GUI.gbx_LiveCreateMatch");
	if(C.bIsConsole)
		C.PreloadMenu("GUI.gbx_MenuOptions");
	else 
		C.PreloadMenu("GUI.gbx_MenuOptionsPC"); //NAC added for PC Options menu support
	C.PreloadMenu("GUI.gbx_CreateMatchSplitScreen");
	C.PreloadMenu("GUI.gbx_BrowseMatchSysLink");
	C.PreloadMenu("GUI.gbx_LiveEnterPasscode");
}


defaultproperties
{
	Begin Object Class=gbx_ProfileChooserNew1P Name=cPM_ProfileChooser
		WinLeft=0.0
		PagePlayerIndex=0
	End Object
	Begin Object Class=gbx_ProfileChooserNew2P Name=cPM_ProfileChooser2
		WinLeft=0.50
		PagePlayerIndex=1
	End Object
	ProfileChooser=cPM_ProfileChooser
	ProfileChooser2=cPM_ProfileChooser2

	ScreenTitle="Multiplayer"
	BCaption=""
	BHint=""
}
