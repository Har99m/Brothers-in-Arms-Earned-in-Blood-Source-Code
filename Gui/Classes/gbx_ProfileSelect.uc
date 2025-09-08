
class gbx_ProfileSelect extends gbx_ProfileChooserSubMenu;

var Automated GUISpinListControl			ProfileList;
var Automated gbx_ProfileDisplay			CurrentProfileDisplay;

var localized string						StringNewProfile;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	ProfileList.OnChange = ProfileListChanged;
}

function BuildProfileList()
{
	local array<string> AvailableProfiles;
	
	class'gbx_ProfileManager'.Static.GetProfileList(self, AvailableProfiles);
	AddStringListItem(AvailableProfiles, StringNewProfile);

	ProfileList.Clear();
	ProfileList.AddFromList(AvailableProfiles);
}

function ProfileListChanged(GUIComponent Sender)
{
	CurrentProfileDisplay.SetFromProfile( ProfileList.Get(), (ProfileList.GetIndex() == ProfileList.ItemCount()-1) );
}

function SubMenuOnShow()
{
	local int i;
	Super.SubMenuOnShow();

	BuildProfileList();

	i = FindMyProfile();
	if (i == -1) i = 0;
	ProfileList.SetIndex(i);
}

function int FindMyProfile()
{
	local int i;
	local string S;

	S = MyChooserRoot.GetProfileName();
	for (i=0; i<ProfileList.ItemCount(); i++)
	{
		if (S ~= ProfileList.GetAt(i))
			return i;
	}

	return -1;
}

function ProfileNameDone(string currentString, bool bCancelled)
{
	if (!bCancelled)
	{
		if (class'gbx_ProfileManager'.Static.CreateNewProfile(self, currentString))
		{
			MyChooserRoot.SetProfile(currentString);
			Super.OnAButton();
		}
	}
}

function bool Work_LoadingProfile()
{
	return true;
}

function Work_LoadingDone(optional Bool bCancelled)
{
	MyChooserRoot.SetProfile( ProfileList.Get() );
	MyChooserRoot.StateNext();
}

function OnAButton()
{
	local gbx_ScreenTextEntry dlg;
	local gbx_ScreenExtendedWork wdlg;

	if (ProfileList.GetIndex() == ProfileList.ItemCount()-1)
	{
		Controller.PlayClickSound(EClickSound.CS_Click);

		if (class'gbx_DlgLowStorage'.static.VerifyProfileSpace(MyChooserRoot))
		{
			dlg = class'gbx_ProfileManager'.Static.PromptNewProfile(self);
			dlg.EntryFinished = ProfileNameDone;
		}
	}
	else
	{
		Controller.PlayClickSound(EClickSound.CS_Click);

		if (ProfileList.Get() ~= class'gbx_ProfileManager'.Static.GetProfileForController(self, MyChooserRoot.PagePlayerIndex))
		{
			MyChooserRoot.StateNext();
		}
		else
		{
			// verify the profile first!
			if (class'gbx_DlgCorruptContent'.Static.VerifyProfile(self, ProfileList.Get()))
			{
				wdlg = MyChooserRoot.ChooserBase.LaunchWorkDialog(Controller, class'gbx_ProfileManager'.default.StringLoadingProfileData,, 1.0);
				wdlg.DoWork = Work_LoadingProfile;
				wdlg.OnClose = Work_LoadingDone;
			}
		}
	}
}

function bool OnCursor(byte Id, eXControllerCodes iCode)
{
	switch(iCode)
	{
	case XC_PadLeft:
	case XC_PadRight:
		ProfileList.OnXControllerEvent(Id, iCode);
		return true;
	}

	return false;
}

function SetupHelpButtons()
{
	MyChooserRoot.SetupAButton(MyChooserRoot.ChooserBase.StringSelect);
	MyChooserRoot.SetupBButton(MyChooserRoot.ChooserBase.StringBack);
}

defaultproperties
{
	Begin Object Class=GUISpinListControl name=cProfileList
		WinTop=0.16
		WinWidth=0.865
		WinLeft=0.0675
		WinHeight=0.066
	End Object
	ProfileList=cProfileList

	Begin Object Class=gbx_ProfileDisplay Name=cProfileDisplay
//		bScaleToParent=false
		WinTop=0.16
		WinWidth=0.865
		WinLeft=0.0675
		WinHeight=0.66
		bNoName=true
	End Object
	CurrentProfileDisplay=cProfileDisplay

//	bForceScaleToParent=false
	StringNewProfile="New Profile"
	StringPanelHeader="Choose Profile"
}
