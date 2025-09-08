class gbx_ProfileManager extends gbx_ScreenABXY;

var Automated gbx_ProfileDisplay			CurrentProfileDisplay;

var Automated GUIListBox					ProfileListBox;
var Automated GUILabel						lblHeader;
var Automated GUILabel						lblNoProfiles;

var int										WorkingPlayerIndex;		// player index we're editing (usually 0)
var bool									bRequireChooseProfile;	// disable 'back' if true
var bool									bCloseAfterLoading;		// we double clicked so close the ui after the profile loads.
var string									InitialProfileName;
var string									CreateProfileName;
var name									DefCameraView;			// tracks the current known camera view so we can avoid multiple switches.

var localized string						StringCaptionNoProfiles;
var localized string						StringSelectProfile;
var localized string						StringCurrentProfile;
var localized string						StringDeletePrompt;
var localized string						StringCreatePrompt;
var localized string						StringCreateError;
var localized string						StringMustCreateError;
var localized string						StringCreateErrorInvalid;
var localized string						StringCreateErrorInUse;
var localized string						StringCreateErrorEmpty;
var localized string						StringFriendlyPrompt;
var localized string						StringLoadingProfileData;
var localized string						StringCreatingProfile;

var localized string						DefaultProfileName;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnOpen = ProfileManagerOpen;
	OnAButtonEvent = OnChooseProfile;
	OnBButtonEvent = OnDone;
	OnYButtonEvent = OnCreateProfile;
	OnXButtonEvent = OnDeleteProfile;

	ProfileListBox.List.OnDrawItem	= DrawListItem;
	ProfileListBox.List.SelectedImage = None;
	ProfileListBox.List.OnListItemDblClick = ProfileListItemOnDblClick;
	ProfileListBox.OnChange = ProfileListOnChange;

	bRequireChooseProfile = false;
	bCloseAfterLoading = false;
	lblNoProfiles.SetCaption(StringCaptionNoProfiles);
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);

	if (Param1 != "")
	{
		// TODO PLAYER INDEX
		WorkingPlayerIndex = int(Param1);
	}

	InitialProfileName = GetProfileForController(self, WorkingPlayerIndex);
	RefreshProfileList();

	GUILog("Opened profile manager for Player=" $WorkingPlayerIndex);
}

function ProfileManagerOpen()
{
	RefreshProfileList();
}

function RefreshProfileList(optional string newSelection)
{
	local int i, newIndex;
	local array<string> list;

	// force controller 0 to pick a profile if it doesn't exist or is bad
	if (WorkingPlayerIndex == 0)
	{
		bRequireChooseProfile = !ControllerProfileExists(self, WorkingPlayerIndex) || 
								!class'Engine.GameProfile'.Static.VerifyProfile(PlayerOwner().Level, GetProfileForController(self, WorkingPlayerIndex));
	}

	// remember old selection
	newIndex = 0;
	if (newSelection == "")
		newSelection = ProfileListBox.List.SelectedText();

	ProfileListBox.List.Clear();

	GetProfileList(self, list);
	for (i=0; i<list.Length; i++)
	{
		if (list[i] ~= newSelection)
			newIndex = i;

		ProfileListBox.List.Add(list[i]);
	}

	// show/hide stuff if the list is empty/not
	if (ProfileListBox.ItemCount() == 0)
	{
		bRequireChooseProfile = true;

		ProfileListBox.Hide();
		CurrentProfileDisplay.Hide();
		lblNoProfiles.Show();
		lblHeader.Hide();

		SetupAButton();
		SetupXButton();
	}
	else
	{
		ProfileListBox.List.SetIndex(newIndex);
		ProfileListBox.List.SetTopItem(newIndex);

		ProfileListBox.Show();
		CurrentProfileDisplay.Show();
		lblNoProfiles.Hide();
		lblHeader.Show();

		SetupAButton(Default.ACaption);
		if (WorkingPlayerIndex != 0)
		{
			if (GetProfileForController(self, WorkingPlayerIndex) != "")
				SetupXButton(stringLeave);
			else
				SetupXButton();
		}
		else
		{
			SetupXButton(Default.XCaption);
		}
	}

	// disable B button if we can't go back
	// also set the header
	if (bRequireChooseProfile)
	{
		SetupBButton();
		lblHeader.SetCaption( StringSelectProfile );
	}
	else
	{
		SetupBButton(StringBack);
		lblHeader.SetCaption( StringCurrentProfile $ GetProfileForController(self, WorkingPlayerIndex) );
	}
}

function ProfileListOnChange(GUIComponent Sender)
{
	local string S;

	S = ProfileListBox.List.SelectedText();
	if (S != "")
		CurrentProfileDisplay.SetFromProfile( ProfileListBox.List.SelectedText() );
}

function DrawListItem(Canvas C, int Item, float X, float Y, float W, float H, bool bSelected)
{
	local eMenuState drawState;
	local int XL, YL;
	local string S;

	if (Item == -1)
		return;

	if( bSelected )
		drawState = MSAT_Focused;
	else
		drawState = MSAT_Blurry;

	S = ProfileListBox.List.GetItemAtIndex(Item);
	ProfileListBox.List.Style.DrawTextToFit( C, drawState, X, Y, W-2, H, TXTA_Center, S );
	ProfileListBox.List.Style.TextSize( C, drawState, S, XL, YL );

	if (bSelected)
	{
		Y += YL-2;
		W = X + 0.5*(W+XL);
		X = 0;
		class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, C, X, Y, W);
	}
}

function bool DeleteProfileAnswer(string answer)
{
	local bool bIsCurrent;

	if (answer ~= "YES")
	{
		bIsCurrent = ProfileListBox.List.SelectedText() == GetProfileForController(self, WorkingPlayerIndex);
		DeleteProfile( self, ProfileListBox.List.SelectedText(), bIsCurrent );

		if (bIsCurrent)
			bRequireChooseProfile = true;
	}

	return true;
}

function bool Work_LoadingProfile()
{
	local string S;
	S = ProfileListBox.List.SelectedText();
/*
	if (WorkingPlayerIndex == 0)
	{
		if ((S != "") && (S != InitialProfileName))
		{
			class'Engine.GameProfile'.Static.ProfileCheckpoints(PlayerOwner().Level, "LOAD", S);
		}
	}
*/
	return true;
}

function Work_LoadingDone(optional Bool bCancelled)
{
	GUILog("Work_LoadingDone:: sel=" $ ProfileListBox.List.SelectedText() $ " index=" $ WorkingPlayerIndex);
	SetProfileForController( self, WorkingPlayerIndex, ProfileListBox.List.SelectedText() );
	RefreshProfileList();

	// always close after we load.
	Controller.CloseMenu(false);
}

function OnDone()
{
	BaseOnBButton();
}

function ProfileListItemOnDblClick(GUIComponent Sender, int Item)
{
	ProfileListBox.List.SetIndex(Item);

	if (hbtnA.bVisible)
	{
		bCloseAfterLoading = true;
		OnChooseProfile();
	}
}

function OnChooseProfile()
{
	local gbx_ScreenExtendedWork dlg;

	Controller.PlayClickSound(EClickSound.CS_Click);

	GUILog("OnChooseProfile:: sel=" $ ProfileListBox.List.SelectedText() $ " current=" $ GetProfileForController(self, WorkingPlayerIndex));

	// verify the profile first!
	if (!class'gbx_DlgCorruptContent'.Static.VerifyProfile(self, ProfileListBox.List.SelectedText()))
		return;

	if (ProfileListBox.List.SelectedText() != GetProfileForController(self, WorkingPlayerIndex))
	{
		dlg = LaunchWorkDialog(Controller, StringLoadingProfileData,, 1.0);
		dlg.DoWork = Work_LoadingProfile;
		dlg.OnClose = Work_LoadingDone;
	}
	else
	{
		Controller.CloseMenu(false);
	}
}

function OnDeleteProfile()
{
	local string S;
	local gbx_ScreenQuestion result;

	Controller.PlayClickSound(EClickSound.CS_Click);

	if (WorkingPlayerIndex != 0)
	{
		SetProfileForController(self, WorkingPlayerIndex, "");

		RefreshProfileList();
	}
	else
	{
		S = StringDeletePrompt;
		ReplaceText( S, "<PROFILE>", ProfileListBox.List.SelectedText() );
		result = LaunchQuestionDialog(Controller, S, "YESNO NONE");
		result.OnAnswer = DeleteProfileAnswer;
	}
}

function OnCreateProfile()
{
	local gbx_ScreenTextEntry dlg;

	Controller.PlayClickSound(EClickSound.CS_Click);

	if (class'gbx_DlgLowStorage'.static.VerifyProfileSpace(self))
	{
		dlg = PromptNewProfile(self);
		dlg.EntryFinished = ProfileNameDone;
	}
}

function ProfileNameDone(string currentString, bool bCancelled)
{
	local gbx_ScreenExtendedWork dlg;

	GUILog("ProfileNameDone " $currentString);

	if (!bCancelled)
	{
		CreateProfileName = currentString;
		dlg = LaunchWorkDialog(Controller, StringCreatingProfile,, 1.0);
		dlg.DoWork = Work_CreatingProfile;
	}
}

function bool Work_CreatingProfile()
{
	if (CreateNewProfile(self, CreateProfileName, true))
		SetProfileForController(self, WorkingPlayerIndex, CreateProfileName);

	RefreshProfileList(CreateProfileName);
	CreateProfileName = "";

	return true;
}

// =======================================================================================================================================================
// Utility functions for working with profiles
// =======================================================================================================================================================
static function int GetProfileList(GUIComponent me, out array<string> list)
{
	local string S, name;

	S = me.ConsoleCommand("LOADSAVE PROFILE LIST DEVICE=0 UNIQUE=0");

    name = ParseTokenDelimited(s);
    while( name != "" )
    {
		AddStringListItem(list, name);
		name = ParseTokenDelimited(s);
	}

	SortStringList(list);

	return list.Length;
}

static function bool CreateNewProfile(GUIComponent me, string ProfileName, optional bool bReplaceOnWarn)
{
	if (!class'Engine.GameProfile'.Static.CreatePlayerProfile(me.PlayerOwner().Level, ProfileName))
	{
		WarnCreateProfileFailed(me, ProfileName,,bReplaceOnWarn);
		return false;
	}

	return true;
}

static function WarnCreateProfileFailed(GUIComponent me, string ProfileName, optional bool bWarnMustCreate, optional bool bReplace)
{
	local string S;

	if (bWarnMustCreate)
		S = Default.StringMustCreateError;
	else if (ProfileName == "")
		S = Default.StringCreateErrorEmpty @ default.StringFriendlyPrompt;
	else if (!class'Engine.GameProfile'.Static.ProfileNameValid(me.PlayerOwner().Level, ProfileName))
		S = Default.StringCreateError $Default.StringCreateErrorInUse @ default.StringFriendlyPrompt;
	else
		S = Default.StringCreateError $Default.StringCreateErrorInvalid @ default.StringFriendlyPrompt;

	ReplaceText( S, "<PROFILE>", ProfileName );

	if (bReplace)
		me.controller.CloseMenu(false);

	LaunchQuestionDialog(me.Controller, S, "OK NONE");
}

static function DeleteProfile(GUIComponent me, string ProfileName, optional bool bDelCurrent)
{
	// if this profile is set up for 2P, clear it out
	if (GetProfileForController(me, 1) ~= ProfileName)
		SetProfileForController(me, 1, "");

	class'Engine.GameProfile'.Static.DeletePlayerProfile(me.PlayerOwner().Level, ProfileName, bDelCurrent);
}

static function string GetProfileForController(GUIComponent me, int index)
{
	local string result;

	//FIX-ME : CurrentProfiles is hard coded size 2 and this function is often called with index = 2 or 3
	if (index > 1)
		index = 1;

	if (index == 0)
	{
		result = me.PlayerOwner().ProfileName;
		if (result == "")
			result = me.PlayerOwner().GetDefaultURL("Name");
	}
	else
	{
		result = me.Controller.CurrentProfiles[index];
	}

	return result;
}

static function bool ControllerProfileExists(GUIComponent me, int index)
{
	return int( me.ConsoleCommand("LOADSAVE PROFILE INLIST NAME=\"" $GetProfileForController(me, index) $"\"") ) != 0;
}

static function bool LoadProfile(GUIComponent me, int index, string ProfileName)
{
	local string S;

	S = "LOADSAVE PROFILE LOAD DEVICE=0 NAME=" $me.MakeQuotedString(ProfileName);
	if (index != 0)
		S = S @ "GAMEPADINDEX=" $index;

	return bool( me.ConsoleCommand(S) );
}

// set up the camera view for the current profile
static function SetupCameraView(GUIComponent me)
{
	local name CameraView;
	if (me.PlayerOwner().Level.IsMenuMap())
	{
		if (class'gbx_ProfileManager'.Static.ControllerProfileExists(me, 0))
			CameraView = class'Engine.GameProfile'.Static.GetProfileCameraView(me.PlayerOwner().Level, GetProfileForController(me, 0));
		else
			CameraView = class'Engine.gbxMissionMan'.Static.GetCameraView(0);

		GUILog("Switching to camera view " $CameraView);

		if (CameraView != default.DefCameraView)
		{
			default.DefCameraView = CameraView;
			me.PlayerOwner().TriggerEvent( CameraView, me.PlayerOwner().Pawn, me.PlayerOwner().Pawn );
		}
	}
}

static function SetProfileForController(GUIComponent me, int index, string ProfileName, optional bool bNoChangeCameraView)
{
	if ((index == 0) && (ProfileName != ""))
	{
		LoadProfile(me, index, ProfileName);

		if (!bNoChangeCameraView)
			SetupCameraView(me);

		// TODO: warning if failure here
	}

	me.Controller.CurrentProfiles[index] = ProfileName;
}

static function bool TwoProfilesJoined(GUIComponent me)
{
	return ControllerProfileExists(me, 0) && ControllerProfileExists(me, 1);
}

static function SetupProfiles(GUIComponent me, optional bool liveOnly)
{
	local int viewport;

	// first controller is already enabled
	if (!me.Controller.bIsConsole)
		return;

	if ((me.Controller.CurrentProfiles[1] != "") && ( (liveOnly == false) ||
		( (liveOnly == true) && (me.Controller.LiveFunc.IsSignedIn(1) == true) ) ))
	{		
		viewport = 1;

		if ((liveOnly == true) && (me.Controller.LiveFunc.IsSignedIn(0) == false))
		{
			viewport = 0;
		}

		me.ConsoleCommand("XLIVE ADD_RELAUNCH" @viewport @"1" @me.Controller.GetControllerIndexForPlayer(1) @me.MakeQuotedString(me.Controller.CurrentProfiles[1]));
}
	else
	{
		me.ConsoleCommand("XLIVE CLEAR_RELAUNCH");
	}
}

static function gbx_ScreenTextEntry PromptNewProfile(GUIComponent me, optional string profileName)
{
	if (profileName == "")
		profileName = Default.DefaultProfileName;

	return me.Controller.LaunchTextEntry(Default.StringCreatePrompt, me.PlayerOwner().ConsoleCommand("LOADSAVE CHECK_NAME NAME=" $profileName),"PROFILE", 15);
}

defaultproperties
{
	PagePlayerIndex=-1
	WorkingPlayerIndex=0
	ScreenTitle="Profile Manager"

	ACaption="Select"
	XCaption="Delete"
	YCaption="Create"

	Begin Object Class=gbx_ProfileDisplay Name=cProfileDisplay
		WinTop=0.23
		WinWidth=0.40
		WinLeft=0.50
		WinHeight=0.53
	End Object
	CurrentProfileDisplay=cProfileDisplay

	Begin Object class=GUIListBox Name=cProfileList
		WinWidth=0.40
		WinHeight=0.53
		WinLeft=0.05
		WinTop=0.23
        bVisibleWhenEmpty=true
	End Object
	ProfileListBox=cProfileList

	Begin Object Class=GUILabel Name=clblProfileHeader
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Left
		bAcceptsInput=false
		bTabStop=false
		WinWidth=0.900000
		WinHeight=0.050000
		WinLeft=0.05
		WinTop=0.1700000
	End Object
	lblHeader=clblProfileHeader

	Begin Object Class=GUILabel Name=clblNoProfiles
		StyleName="MenuOptionCaption"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false;
		bMultiLine=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.10000
		WinLeft=0.100000
		WinTop=0.500000
	End Object
	lblNoProfiles=clblNoProfiles

	StringCaptionNoProfiles="No Profiles Found..."
	StringCurrentProfile="Current Profile : "
	StringSelectProfile="Choose a Profile"
	StringDeletePrompt="You are about to delete player profile <PROFILE>.  All progress for this profile will be deleted.  Are you sure?"
	StringCreatePrompt="Enter a Profile Name"
	StringCreateError="Unable to create player profile <PROFILE>."
	StringCreateErrorInvalid="The profile name entered contains invalid characters."
	StringCreateErrorInUse="The profile name entered is already in use."
	StringCreateErrorEmpty="Player profile names may not be empty."
	StringFriendlyPrompt="Please enter another profile name."
	StringMustCreateError="You must create a new player profile before continuing."

	StringLoadingProfileData="Loading profile..."
	StringCreatingProfile="Creating profile..."

	DefaultProfileName="JoeHartsock"

}
