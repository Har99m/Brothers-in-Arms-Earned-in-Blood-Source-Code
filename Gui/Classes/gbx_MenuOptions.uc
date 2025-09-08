class gbx_MenuOptions extends gbx_MenuLayoutScreen;

var string						strOld1PProfile;
var bool						bDone;
var bool						bSettingsChanged;
var bool						bSwappedProfiles;
var int							oldControllerIndex;
var int							EditPlayerIndex;
var int							EditControllerIndex;

var WargamePlayerController		EditPlayerController;
var WargamePlayerInput			EditPlayerInput;

var localized string			strSavingProfile;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnOpen = OptionsOpen;
	OnClose = OptionsClose;
	OnBButtonEvent = OnBButton;
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);
	
	if (Param1 != "")
	{
		PagePlayerIndex = int(Param1);
		EditPlayerIndex = PagePlayerIndex;
	}

	if (PagePlayerIndex == -1)
	{
		EditControllerIndex = Controller.ControllerId;
		PagePlayerIndex = 0;
		EditPlayerIndex = 0;

		oldControllerIndex = Controller.GetControllerIndexForPlayer(PagePlayerIndex);
		Controller.BindPlayerToController(PagePlayerIndex, EditControllerIndex);
	}
	else
	{
		EditControllerIndex = Controller.GetControllerIndexForPlayer(PagePlayerIndex);
	}

	// disable the live menu.
	if (!class'gbx_OptionsLive'.static.ShouldEnableMenu(self, EditPlayerIndex))
	{
		MyComponents[4].Hide();
		DoComponentLayout();
	}

	SwapProfiles();
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// Controls
			return Controller.OpenMenu("GUI.gbx_OptionsControllerConfig"); break;

		case 1:	// Controller Options
			return Controller.OpenMenu("GUI.gbx_OptionsController"); break;

		case 2:	// Audio Options
			return Controller.OpenMenu("GUI.gbx_OptionsAudio"); break;

//		case 3:	// Video Options
//			return Controller.OpenMenu("GUI.gbx_OptionsVideo"); break;

		case 3: // Game Options
			return Controller.OpenMenu("GUI.gbx_OptionsGame"); break;

		case 4: // Xbox Live
			return Controller.OpenMenu("GUI.gbx_OptionsLive"); break;
	}

	return false;
}

function RestoreProfiles()
{
	if (strOld1PProfile != "")//((PagePlayerIndex != 0) && (strOld1PProfile != ""))
	{
		// switch the folgers crystals back
		class'gbx_ProfileManager'.Static.SetProfileForController(self, 0, strOld1PProfile, true);
		GUILog("gbx_MenuOptions: restoring " $strOld1PProfile $" as profile 0");
	}
}

function bool ShouldSwapProfiles()
{
	return Controller.GetPlayerControllerForPlayer(EditPlayerIndex) == None;
}

function SwapProfiles()
{
	local gbx_ScreenExtendedWork dlg;

	if (ShouldSwapProfiles())//(PagePlayerIndex != 0) && class'gbx_ProfileManager'.Static.ControllerProfileExists(self,PagePlayerIndex))
	{
		if (class'gbx_ProfileManager'.Static.GetProfileForController(self, 0) != class'gbx_ProfileManager'.Static.GetProfileForController(self, 1))
		{
			dlg = LaunchWorkDialog(Controller, class'gbx_ProfileManager'.Default.StringLoadingProfileData);
			dlg.DoWork = Work_SwitchingProfiles;
			return;
		}
	}

	GetEditObjects();
}

function OptionsOpen()
{
	if (bDone)
	{
		Controller.CloseMenu(false);
	}
}

function OptionsClose(optional Bool bCancelled)
{
	if (oldControllerIndex != -2)
		Controller.BindPlayerToController(PagePlayerIndex, oldControllerIndex);

	EditPlayerController = None;
	EditPlayerInput = None;
}

function OnBButton()
{
	local gbx_ScreenExtendedWork dlg;

	if (bSettingsChanged)
	{
		bDone = true;
		Controller.PlayClickSound(EClickSound.CS_Back);

		dlg = LaunchWorkDialog(Controller, strSavingProfile,, 3.0); //DLEVY changed time from 2.0 for bug #8837
		dlg.DoWork = Work_SavingProfiles;
	}
	else
	{
		RestoreProfiles();
		BaseOnBButton();
	}
}

function bool Work_SwitchingProfiles()
{
	strOld1PProfile = class'gbx_ProfileManager'.Static.GetProfileForController(self, 0);
	class'gbx_ProfileManager'.Static.SetProfileForController(self, 0, class'gbx_ProfileManager'.Static.GetProfileForController(self, PagePlayerIndex), true);

	GUILog("gbx_MenuOptions: replacing " $strOld1PProfile $" with " $ class'gbx_ProfileManager'.Static.GetProfileForController(self, 0) $" as profile 0");

	GetEditObjects();

	return true;
}

function bool Work_SavingProfiles()
{
//	EditPlayerController.SaveConfig();
//	EditPlayerInput.SaveConfig();
	ConsoleCommand("LOADSAVE PROFILE UPDATENAMED GAMEPADINDEX=" $EditPlayerController.Player.GamePadIndex @"NAME=\"" $ class'gbx_ProfileManager'.Static.GetProfileForController(self, EditPlayerIndex) $"\"");

	RestoreProfiles();
	return true;
}

function GetEditObjects()
{
	local PlayerController PC;

	PC = Controller.GetPlayerControllerForPlayer(EditPlayerIndex);
	if (PC == None)
	{
		PC = PlayerOwner();
	}

	EditPlayerController = WargamePlayerController(PC);
	EditPlayerInput = WargamePlayerInput(EditPlayerController.GetPlayerInput());

	GUILog("Editing Player=" $EditPlayerIndex $", Controller=" $EditControllerIndex @":" @EditPlayerController @"," @EditPlayerInput);
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_OptionsControllerConfig");
	C.PreloadMenu("GUI.gbx_OptionsController");
	C.PreloadMenu("GUI.gbx_OptionsAudio");
	C.PreloadMenu("GUI.gbx_OptionsGame");
	C.PreloadMenu("GUI.gbx_OptionsLive");
}

defaultproperties
{
	PagePlayerIndex=-1
	EditPlayerIndex=0
	EditControllerIndex=-1
	oldControllerIndex=-2

	LayoutSpacing=0.01
	MyComponents(0)=cBlockMenuButton
	MyComponents(1)=cBlockMenuButton
	MyComponents(2)=cBlockMenuButton
	MyComponents(3)=cBlockMenuButton
	MyComponents(4)=cBlockMenuButton

	MyCaptions(0)="Controls"
	MyCaptions(1)="Controller Options"
	MyCaptions(2)="Audio/Video"
	MyCaptions(3)="Game"
	MyCaptions(4)="Xbox Live"

	ScreenTitle="Options"
	ACaption="Select"

	strSavingProfile="Saving profile..."
}
