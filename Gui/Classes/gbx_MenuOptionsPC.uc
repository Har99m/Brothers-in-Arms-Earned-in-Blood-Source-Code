class gbx_MenuOptionsPC extends gbx_MenuLayoutScreen;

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

	if (((PlayerOwner().Level.NetMode != NM_Standalone) && (PlayerOwner().GameReplicationInfo.GameType == GT_Multiplayer))
		|| ((PlayerOwner().Level.NetMode == NM_Standalone) && (PlayerOwner().Level.DifficultyManager.GetDifficulty() == DIFF_Authentic)))
	{
		MyComponents[5].EnableControl(false);
	}

	hbtnA.EnableControl(false);  //NAC Disable the 'Select' component.  It has no use for PC
	DoComponentLayout();

	GetEditObjects();
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// Control Options
			return Controller.OpenMenu("GUI.gbx_OptionsControlsPC"); break;

		case 1:	// Input Options
			return Controller.OpenMenu("GUI.gbx_OptionsInputPC"); break;

		case 2:	// Audio Options
			return Controller.OpenMenu("GUI.gbx_OptionsAudioPC"); break;

		case 3:	// Video Options
			return Controller.OpenMenu("GUI.gbx_OptionsVideoPC"); break;

		case 4: // Performance Options
			return Controller.OpenMenu("GUI.gbx_OptionsPerformancePC"); break;

		case 5: // Game Options
			return Controller.OpenMenu("GUI.gbx_OptionsGame"); break;
	}

	return false;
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
	ConsoleCommand("LOADSAVE PROFILE UPDATENAMED GAMEPADINDEX=" $EditPlayerController.Player.GamePadIndex @"NAME=\"" $ class'gbx_ProfileManager'.Static.GetProfileForController(self, EditPlayerIndex) $"\"");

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

	C.PreloadMenu("GUI.gbx_OptionsControlsPC");
	C.PreloadMenu("GUI.gbx_OptionsInputPC");
	C.PreloadMenu("GUI.gbx_OptionsAudioPC");
	C.PreloadMenu("GUI.gbx_OptionsVideoPC");
	C.PreloadMenu("GUI.gbx_OptionsPerformancePC");
	C.PreloadMenu("GUI.gbx_OptionsGame");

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
	MyComponents(5)=cBlockMenuButton

	MyCaptions(0)="Controls"
	MyCaptions(1)="Input Options"
	MyCaptions(2)="Audio"
	MyCaptions(3)="Video"
	MyCaptions(4)="Performance"
	MyCaptions(5)="Game Options"

	ScreenTitle="Options"
	ACaption="Select"

	strSavingProfile="Saving profile..."
}
