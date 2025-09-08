
class gbx_ProfileChooserNewBase extends GUIPage;

var automated	gbx_ProfileChooserPressStart	PressStartChooser;
var automated 	gbx_ProfileSelect				ProfileSelect;
var Automated	gbx_ProfileChooser_LiveSignIn	AccountChooser;
var	Automated	gbx_ProfileChooserNewMenuLiveOnly	LiveOnlyMenu;

var				gbx_ProfileChooserMenuBase		MPViewMenu;
var				gbx_ProfileChooserMenuBase		LiveViewMenu;

var	gbx_ProfileChooserSubMenu				ActiveMenu;
var	gbx_ProfileScreenBase					ChooserBase;

var automated 	GUIHelpButton				hbtnA;
var automated 	GUIHelpButton				hbtnB;
var	float									hbtnALeft[2];
var	float									hbtnBLeft[2];

var string									SignInAccountName;
var bool									bIsGuest;
var bool									bAllowSkipStartState;
var bool									bInitializing;
var bool									bReady, bCancel;
var bool									bSignInShouldAutoExit;
var bool									bSignInReturnToMPView;
var bool									bNoForceSignIn;
var bool									bSignInLastTest;


var localized string						StrSigningIn;
var localized string						StrSignIn;
var localized string						StrSignOut;
var localized string						StringWaiting;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	InitExecution();

	Super.InitComponent(MyController, MyOwner);
	ChooserBase = gbx_ProfileScreenBase(MyOwner);

	hBtnA.WinLeft = hbtnALeft[PagePlayerIndex];
	hBtnB.WinLeft = hbtnBLeft[PagePlayerIndex];
}

// nothing happens until this function is called!
function SetMode(bool bSignIn)
{
	if (!bSignIn && (GetControllerIndex() != -1) && (ChooserBase.LParam2 != ""))
	{
		if ((ChooserBase.LParam2 ~= "LINK") || (ChooserBase.LParam2 ~= "SPLIT"))
		{
			if (HasProfile())
				GotoState('MPView');
			else
				GotoState('PickProfile');

			return;
		}
		else if ((ChooserBase.LParam2 ~= "LIVE") || Controller.LiveFunc.IsSignedIn(PagePlayerIndex))
		{
			if (!HasProfile())
				GotoState('PickProfile');
			else
				GotoState('LiveView');

			return;
		}
	}
	
	if ((PagePlayerIndex == 1) && (GetControllerIndex() != -1))
		GotoState('PickProfile');
	else
		GotoState('Init');
}

function RefreshSignIn()
{
	local string workaroundForBug9705;

	if ((GetControllerIndex() == 0) && (Controller.LiveFunc.GetAuthState() ~= "SIGNING_ON_SILENT"))
	{
		SignInAccountName = StrSigningIn;
		bIsGuest = false;
	}
	else
	{
		workaroundForBug9705 = Controller.LiveFunc.GetGamerTag(PagePlayerIndex);
		SignInAccountName = workaroundForBug9705;
		bIsGuest = Controller.LiveFunc.IsGuest(PagePlayerIndex);
	}
}

function bool HandleXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if (GetControllerIndex() != Controller.ControllerId) return false;

	if (ActiveMenu != None)
	{
		// eat a,b,start,back if the help button isn't active
		switch(iCode)
		{
		case XC_A:
		case XC_Start:
			if (!hbtnA.bVisible) return true;
			break;

		case XC_B:
		case XC_Back:
			if (!hbtnB.bVisible) return true;
			break;

		}

		return ActiveMenu.HandleXControllerEvent(Id, iCode);
	}

	return false;
}

function DoFullUpdate()
{
	if (ActiveMenu != None)
		ActiveMenu.FullUpdate();
}

function DrawChooser(Canvas C)
{
	if (ActiveMenu != None)
		ActiveMenu.DrawChooserPanel(C);
}

function SetReady(bool bReady)
{
	if (ActiveMenu != None)
		ActiveMenu.SetReady(bReady);
}

function bool CanOtherCancel()
{
	if (PagePlayerIndex == 0)
		return ChooserBase.CanCancel(1);
	else if (PagePlayerIndex == 1)
		return ChooserBase.CanCancel(0);

	return false;
}

function bool IsOtherReady()
{
	if (PagePlayerIndex == 0)
		return ChooserBase.IsReady(1);
	else if (PagePlayerIndex == 1)
		return ChooserBase.IsReady(0);

	return false;
}

function ChooseNewProfile();

function HideAll()
{
	PressStartChooser.Hide();
	ProfileSelect.Hide();
	AccountChooser.Hide();
	MPViewMenu.Hide();
	LiveViewMenu.Hide();
	LiveOnlyMenu.Hide();
}

function Tick()
{
	RefreshSignIn();

	if (ActiveMenu != None)
		ActiveMenu.Tick();
}

function ShowPanel(gbx_ProfileChooserSubMenu panel)
{
	HideAll();

	ActiveMenu = panel;
	panel.Show();
}

function SetupAButton(optional string newCap, optional string newHint) { class'gbx_ScreenABXY'.Static.SetupHelpButton(hBtnA, newCap, newHint); }
function SetupBButton(optional string newCap, optional string newHint) { class'gbx_ScreenABXY'.Static.SetupHelpButton(hBtnB, newCap, newHint); }

function ScreenClosed(bool bCancelled)
{
	if (ActiveMenu != None)
		ActiveMenu.ScreenClosed(bCancelled);
}


// these are called by the submenus to move the process along
function StateNext();
function StateBack();

function string GetProfileName()
{
	return class'gbx_ProfileManager'.Static.GetProfileForController(self, PagePlayerIndex);
}

function SetProfile(string ProfileName)
{
	class'gbx_ProfileManager'.Static.SetProfileForController(self, PagePlayerIndex, ProfileName);
}

function bool HasProfile()
{
	return GetProfileName() != "";
}

function bool TestReady()
{
	if (ActiveMenu != None)
		return ActiveMenu.TestReady();

	return bReady;
}

function DoneSignOut(optional Bool bCancelled);
// =======================================================================================================================================================
// =======================================================================================================================================================
// state logic
// =======================================================================================================================================================
// =======================================================================================================================================================

// =======================================================================================================================================================
// state Init
// =======================================================================================================================================================
state Init
{
	function BeginState()
	{
		bReady = false;
		bCancel = false;
		bInitializing = true;

		HideAll();

		GotoState('PressStart');

		bAllowSkipStartState = false;
		bInitializing = false;
	}
}

state CommonBase
{/*
	function Tick()
	{
		if (!Controller.LiveFunc.IsControllerConnected(GetControllerIndex()))
		{
			GotoState('Init');
		}

		Global.Tick();
	}*/
}

state PressStart
{
	function BeginState()
	{
		local int controllerIndex;
		local gbx_LiveDlgSignOut dlg;
		Super.BeginState();

		// if we are allowed to skip, jump if we are connected and have a profile
		if (!bAllowSkipStartState || (Controller.bHandledInput && !Controller.LiveFunc.IsControllerConnected(GetControllerIndex())) || !HasProfile())
		{
			controllerIndex = GetControllerIndex();

			if (!bInitializing)
			{
				// 2P signs out at this point
				if ((PagePlayerIndex == 1) && Controller.LiveFunc.IsSignedIn(PagePlayerIndex))
				{
					ChooserBase.SetReady(0, false);

					dlg = class'gbx_LiveDlgSignOut'.static.PromptSignOut(Controller, PagePlayerIndex);
					dlg.OnClose = DoneSignOut;
					return;
				}

				// reset in-use state for this controller
				if (controllerIndex != -1)
				{
					GUILog("resetting inuse for controller="$controllerIndex);
					Controller.ControllerIdInUse[controllerIndex] = 0;
				}
			}

			// both panels unbind their controller
			Controller.BindPlayerToController(PagePlayerIndex, -1);

			bCancel = true;
			ShowPanel(PressStartChooser);
		}
		else
		{
			StateNext();
		}
	}

	function DoneSignOut(optional Bool bCancelled)
	{
		local int controllerIndex;

		GUILog("DONE SIGNING OUT PLAYER");
		if (!gbx_LiveDlgSignOut(Controller.ActivePage).bSignedOut)
		{
			StateNext();
		}
		else
		{
			controllerIndex = GetControllerIndex();

			// reset in-use state for this controller
			if (controllerIndex != -1)
			{
				GUILog("resetting inuse for controller="$controllerIndex);
				Controller.ControllerIdInUse[controllerIndex] = 0;
			}

			// both panels unbind their controller
			Controller.BindPlayerToController(PagePlayerIndex, -1);

			bCancel = true;
			ShowPanel(PressStartChooser);
		}
	}

	function bool HandleXControllerEvent(byte Id, eXControllerCodes iCode)
	{
		if ((GetControllerIndex() == -1) && (Controller.FindPlayerForControllerIndex(Id) == -1))
		{
			switch(iCode)
			{
			case XC_A:
			case XC_Start:
				GUILog("PressStart::HandleXControllerEvent: Binding to player " $PagePlayerIndex);
				Controller.BindPlayerToController(PagePlayerIndex, Id);
				RefreshSignIn();

				StateNext();
				return true;

			case XC_B:
			case XC_Back:
				if (CanOtherCancel())
				{
					StateBack();
					return true;
				}

				return false;
			}
		}

		return Global.HandleXControllerEvent(Id, iCode);
	}

	function EndState()
	{
		bReady = false;
		bCancel = false;
	}

	function StateBack()
	{
		bCancel = true;
	}

	function StateNext()
	{
		GotoState('PickProfile');
	}
}

// user is forced to pick a profile or go back to start
state PickProfile extends CommonBase
{
	function BeginState()
	{
		Super.BeginState();

		if (HasProfile())
		{
			StateNext();
		}
		else
		{
			ShowPanel(ProfileSelect);
		}
	}

	function StateBack()
	{
		SetProfile("");
		GotoState('PressStart');
	}

	function StateNext()
	{
		GotoState('MPView');
	}
}

// user wants to change their profile
state ChangeProfile extends CommonBase
{
	function BeginState()
	{
		Super.BeginState();
		ShowPanel(ProfileSelect);
	}

	function StateBack()
	{
		GotoState('MPView');
	}

	function StateNext()
	{
		GotoState('MPView');
	}
}

state ChangeSignIn extends CommonBase
{
	function BeginState()
	{
		bSignInShouldAutoExit = !Controller.LiveFunc.IsSignedIn(PagePlayerIndex) || (Controller.LiveFunc.GetAuthState() ~= "SIGNING_ON_SILENT");
		ShowPanel(AccountChooser);
	}

	function EndState()
	{
		bSignInReturnToMPView = false;
	}

	function StateNext()
	{
		GotoState('LiveView');
	}

	function StateBack()
	{
		if (bSignInReturnToMPView || !Controller.LiveFunc.IsSignedIn(PagePlayerIndex))
		{
			if (ChooserBase.LiveOnlyMode)
			{
				GotoState('PressStart');
			}
			else
			{
				GotoState('MPView');
			}
		}
		else
		{
			GotoState('LiveView');
		}
	}

	function Tick()
	{
		Super.Tick();

		if (bSignInShouldAutoExit && Controller.LiveFunc.IsSignedIn(PagePlayerIndex))
		{
			ChooserBase.FullUpdate();
			StateNext();
		}
	}
}

// displays the "MULTIPLAYER VIEW" menu choices
state MPView extends CommonBase
{
	function BeginState()
	{
		Super.BeginState();

		if (ChooserBase.LiveOnlyMode)
		{
			GotoState('LiveOnlyView');
		}
		else
		{
			// show the MP view panel
			ShowPanel(MPViewMenu);
		}
	}

	function EndState()
	{
		bReady = false;
		bCancel = false;
	}
}

// displays the "LIVE VIEW" menu choices
state LiveView extends CommonBase
{
	function BeginState()
	{
		Super.BeginState();

		if (ChooserBase.LiveOnlyMode)
		{
			GotoState('LiveOnlyView');
		}
		else
		{
			if (Controller.LiveFunc.IsSignedIn(PagePlayerIndex))
			{
				// show the Live view panel
				ShowPanel(LiveViewMenu);
			}
			else
			{
				bSignInReturnToMPView = true;
				GotoState('ChangeSignIn');
			}
		}
	}

	function StateBack()
	{
		GotoState('MPView');
	}
}


// displays the "LIVE VIEW" menu choices
state LiveOnlyView extends CommonBase
{
	function BeginState()
	{
		Super.BeginState();

		if (bNoForceSignIn || Controller.LiveFunc.IsSignedIn(PagePlayerIndex))
		{
			// show the Live view panel
			ShowPanel(LiveOnlyMenu);
			bNoForceSignIn = false;
		}
		else
		{
			bSignInReturnToMPView = true;
			GotoState('ChangeSignIn');
		}
	}

	function StateBack()
	{
		GotoState('PressStart');
	}
}

function bool TestLinkLiveLoss(optional bool bOpened)
{
	local bool oldSignIn;

	if (GetControllerIndex() == -1)
		bSignInLastTest = false;

	if (ActiveMenu.bRequireLive)
	{
		oldSignIn = bSignInLastTest;
		bSignInLastTest = Controller.LiveFunc.IsSignedIn(PagePlayerIndex);
		return oldSignIn && !bSignInLastTest;
	}
	else if (bSignInLastTest)
	{
		if (!Controller.LiveFunc.IsSignedIn(PagePlayerIndex))
			bSignInLastTest = false;
	}

	return false;
}

defaultproperties
{
	Begin Object Class=gbx_ProfileChooserPressStart Name=cPM_PressStart
	End Object
	PressStartChooser=cPM_PressStart

	Begin Object Class=gbx_ProfileSelect Name=cPM_ProfileSelect
	End Object
	ProfileSelect=cPM_ProfileSelect
	
	Begin Object Class=gbx_ProfileChooser_LiveSignIn Name=cPC_AcctChooser
	End Object
	AccountChooser=cPC_AcctChooser

	Begin Object Class=gbx_ProfileChooserNewMenuLiveOnly Name=cPCLiveOnly
	End Object
	LiveOnlyMenu=cPCLiveOnly

	Begin Object Class=GUIHelpAButton Name=cMP_hbtnA
		WinLeft=0.0
		WinTop=0.820000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
		bScaleToParent=false
		bBoundToParent=false
	End Object
	hbtnA=cMP_hbtnA
	hbtnALeft(0)=0.0375
	hbtnALeft(1)=0.5

	Begin Object Class=GUIHelpBButton Name=cMP_hbtnB
		WinLeft=0.5
		WinTop=0.820000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
		bScaleToParent=false
		bBoundToParent=false
	End Object
	hbtnB=cMP_hbtnB
	hbtnBLeft(0)=0.26875
	hbtnBLeft(1)=0.73125


	WinWidth=0.5000
	WinHeight=1.00000
	WinTop=0.00000

	SignInAccountName=""

	StrSigningIn="Signing In..."
	StrSignIn="Sign-In"
	StrSignOut="Sign-Out"
}
