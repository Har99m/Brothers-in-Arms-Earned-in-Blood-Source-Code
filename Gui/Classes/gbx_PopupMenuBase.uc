class gbx_PopupMenuBase extends gbx_MenuLayoutScreen
	Abstract;

var bool						bStartCloses;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	Controller.LoadPlayerControllerBindings();

	bStartCloses = (ParentPage == None) || ParentPage.IsA('gbx_SPMissionOver') || ParentPage.IsA('gbx_DlgSoldiersDied');
	if (bStartCloses)
		bMergeAStart = false;

	if (ParentPage == None)
		Controller.WantMusicNow();

	SetTimer(0.5, true);
}

function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if (bStartCloses)
	{
		if (iCode == XC_Start)
		{
			BaseOnBButton();
			return true;
		}
		else if (iCode == XC_A)
		{
			iCode = XC_Start;
		}
	}

	return Super.SAB_OnXControllerEvent(Id, iCode);
}

function bool EnableFriendsMenu()
{
	return Controller.LiveFunc.GetFirstSignedInController() != -1;
}

event Timer();
function UpdateFriendsMenuItem(int itemIndex)
{
	local bool bEnable;
	local GUIComponent oldFocusedControl;

	bEnable = EnableFriendsMenu(); 
	oldFocusedControl = FocusedControl;

	if (bEnable != MyComponents[itemIndex].bVisible)
	{
		if (bEnable)
		{
			MyComponents[itemIndex].Show();
			DoComponentLayout();
			oldFocusedControl.SetFocus(None);
		}
		else
		{
			MyComponents[itemIndex].Hide();
			DoComponentLayout();
			oldFocusedControl.SetFocus(None);
		}
	}
}

event Opened(GUIComponent Sender)
{
	Super.Opened(Sender);

	// Bug 5398: Play a sound as feedback

	Controller.PlayClickSound(EClickSound.CS_Click);
}

defaultproperties
{
}
