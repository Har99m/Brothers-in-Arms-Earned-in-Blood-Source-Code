
class gbx_ProfileChooserNew1PMenuLive extends gbx_ProfileChooserMenuBase;

var float					ContentDownloadCheckTime;
var float					ContentDownloadCheckInterval;
var bool					bContentAvailable;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
}

function SubMenuOnShow()
{
	ContentDownloadCheckTime = PlayerOwner().Level.UniversalTimeSeconds;

	Super.SubMenuOnShow();
}

function Tick()
{
	Super.Tick();

	if (!Controller.LiveFunc.IsSignedIn(MyChooserRoot.PagePlayerIndex) && MyChooserRoot.bReady)
		SetReady(false);
/*
	if (PlayerOwner().Level.UniversalTimeSeconds >= ContentDownloadCheckTime)
	{
        bContentAvailable = ConsoleCommand("XLIVE NEW_CONTENT") ~= "YES";
		ContentDownloadCheckTime = PlayerOwner().Level.UniversalTimeSeconds + ContentDownloadCheckInterval;

		if (bContentAvailable)
			MyComponents[7].pulseStyle = CPS_Slow;
		else
			MyComponents[7].pulseStyle = CPS_None;
	}
*/
}

function DrawChooserPanel(Canvas C)
{
	local Canvas.CanvasIcon icon;

	MyChooserRoot.ChooserBase.GetNotificationIcon(MyChooserRoot.PagePlayerIndex, icon);
	MyChooserRoot.ChooserBase.DrawAttachedPlayerIcon(C, icon, MyComponents[3], false);

	Super.DrawChooserPanel(C);
}

// DS-BEGIN
// Changed around because the indicies changes
function SetMenuButtonEnabled(int index, bool bEnable)
{
	if (bEnable)
	{
		switch(index)
		{
		case 0:	// quick only available if signed in
		case 1:	// opti only available if signed in
		case 2:	// create only available if signed in
		case 6:	// can sign out if we're signed in
			bEnable = MyChooserRoot.SignInAccountName != "";
			break;

		case 3:	// friends only if signed in and not a guest
		case 4: // Leaderboard only if signed in and not a guest
//		case 7:	// Bug 8806 : Prevent guests from downloading content.
			bEnable = !MyChooserRoot.bIsGuest && (MyChooserRoot.SignInAccountName != "");
			break;

		case 5:	// can "change" signin at any time
			break;
		}
	}

	Super.SetMenuButtonEnabled(index, bEnable);
}
// DS-END

// DS-BEGIN
// Changed around because the indicies changes
function bool MenuButtonActivated(GUIComponent which, int buttonIndex)
{
	if (!Super.MenuButtonActivated(which, buttonIndex)) return false;

	switch(buttonIndex)
	{
	case 3: 
		class'gbx_LiveFriendsList'.static.LaunchFriendsList(Controller, MyChooserRoot.PagePlayerIndex, true);
		break;
	case 4:
		class'gbx_LiveLeaderboardMapSelect'.static.LaunchLeaderboard(Controller, MyChooserRoot.PagePlayerIndex);
		break;
	case 5: 
		MyChooserRoot.GotoState('ChangeSignIn');
		break;

	case 6: 
		class'gbx_LiveDlgSignOut'.static.PromptSignOut(Controller, MyChooserRoot.PagePlayerIndex);
		break;

//	case 7: Controller.OpenMenu("GUI.gbx_LiveDlgContentDownload"); break;
	}

	return true;
}
// DS-END

function ScreenClosed(bool bCancelled)
{
	local int i;

	if (!bCancelled)
	{
		i = GetComponentIndex(MyFocusedControl);
		switch(i)
		{
		case 0: SetReady(false); Controller.OpenMenu("GUI.gbx_LiveQueryQuickMatch"); break;
		case 1: SetReady(false); Controller.OpenMenu("GUI.gbx_LiveOptiMatchRules"); break;
		case 2: SetReady(false); Controller.OpenMenu("GUI.gbx_LiveCreateMatch"); break;
		}
	}
}


// DS-BEGIN
// Some new components, some index changes
defaultproperties
{
	MyComponents(0)=cChooserMenuButton
	MyComponents(1)=cChooserMenuButton
	MyComponents(2)=cChooserMenuButton
	MyComponents(3)=cChooserMenuButton
	MyComponents(4)=cChooserMenuButton
	MyComponents(5)=cChooserMenuButton
	MyComponents(6)=cChooserMenuButton
//	MyComponents(7)=cChooserMenuButton

	MyCaptions(0)="Quick Match"
	MyCaptions(1)="OptiMatch"
	MyCaptions(2)="Create Match"
	MyCaptions(3)="Friends List"
	MyCaptions(4)="Leaderboard"
	MyCaptions(5)="Change Sign-In"
	MyCaptions(6)="Sign-Out"
//	MyCaptions(7)="Downloads"

	IsReadyButton(0)=true
	IsReadyButton(1)=true
	IsReadyButton(2)=true
	IsReadyButton(3)=false
	IsReadyButton(4)=false
	IsReadyButton(5)=false
	IsReadyButton(6)=false
	IsReadyButton(7)=false

	StringPanelHeader="Xbox Live"
	ContentDownloadCheckInterval=3

	bRequireLive=true
}
// DS-END

