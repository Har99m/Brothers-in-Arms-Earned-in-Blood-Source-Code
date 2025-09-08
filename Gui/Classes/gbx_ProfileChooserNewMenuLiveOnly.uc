
class gbx_ProfileChooserNewMenuLiveOnly extends gbx_ProfileChooserMenuBase;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	// don't need friends list here
	MyComponents[2].Hide();
	DoComponentLayout();
}

function SetMenuButtonEnabled(int index, bool bEnable)
{
	if (bEnable)
	{
		switch(index)
		{
		case 2:	// bah, no friends list here.  complicates things dramatically
			bEnable = false;
			break;

		case 3: // second player can use this freely.  first player can only re-sign-in with the same account
			bEnable = (MyChooserRoot.PagePlayerIndex != 0) || (MyChooserRoot.SignInAccountName == "");
			break;

		case 0:
		case 4:	// can sign out if we're signed in
			bEnable = MyChooserRoot.SignInAccountName != "";
			break;
		}
	}

	Super.SetMenuButtonEnabled(index, bEnable);
}

function bool MenuButtonActivated(GUIComponent which, int buttonIndex)
{
	if (!Super.MenuButtonActivated(which, buttonIndex)) return false;

	switch(buttonIndex)
	{
	case 1: MyChooserRoot.GotoState('ChangeProfile'); break;
	case 2: class'gbx_LiveFriendsList'.static.LaunchFriendsList(Controller, MyChooserRoot.PagePlayerIndex, true); break;

	case 3:
		MyChooserRoot.GotoState('ChangeSignIn');
		break;

	case 4: 
		class'gbx_LiveDlgSignOut'.static.PromptSignOut(Controller, MyChooserRoot.PagePlayerIndex);
		break;
	}

	return true;
}

function ScreenClosed(bool bCancelled)
{
	gbx_LiveDlgAcceptCrossTitle(MyChooserRoot.ChooserBase.ParentPage).bContinueJoin = !bCancelled;
	if (!bCancelled)
		Controller.CloseMenu(false);
}

function Tick()
{
	Super.Tick();

	if (!Controller.LiveFunc.IsSignedIn(MyChooserRoot.PagePlayerIndex) && MyChooserRoot.bReady)
		SetReady(false);
}

defaultproperties
{
	MyComponents(0)=cChooserMenuButton
	MyComponents(1)=cChooserMenuButton
	MyComponents(2)=cChooserMenuButton
	MyComponents(3)=cChooserMenuButton
	MyComponents(4)=cChooserMenuButton

	MyCaptions(0)="Ready"
	MyCaptions(1)="Profile"
	MyCaptions(2)="Friends List"
	MyCaptions(3)="Change Sign-In"
	MyCaptions(4)="Sign-Out"

	IsReadyButton(0)=true
	IsReadyButton(1)=false
	IsReadyButton(2)=false
	IsReadyButton(3)=false
	IsReadyButton(4)=false

	StringPanelHeader="Xbox Live"

	bRequireLive=true
}
