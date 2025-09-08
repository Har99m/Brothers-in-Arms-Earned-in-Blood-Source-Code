
class gbx_ProfileChooserNew2PMenuLive extends gbx_ProfileChooserMenuBase;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
}

function DrawChooserPanel(Canvas C)
{
	local Canvas.CanvasIcon icon;

	MyChooserRoot.ChooserBase.GetNotificationIcon(MyChooserRoot.PagePlayerIndex, icon);
	MyChooserRoot.ChooserBase.DrawAttachedPlayerIcon(C, icon, MyComponents[1], true);

	Super.DrawChooserPanel(C);
}

function SetMenuButtonEnabled(int index, bool bEnable)
{
	if (bEnable)
	{
		switch(index)
		{
		case 1:	// friends/leaderboard only if signed in and not a guest
		case 2:
			bEnable = !MyChooserRoot.bIsGuest && (MyChooserRoot.SignInAccountName != "");
			break;

		case 3:	// can "change" signin at any time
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
	case 1: class'gbx_LiveFriendsList'.static.LaunchFriendsList(Controller, MyChooserRoot.PagePlayerIndex, true); break;
	case 2: class'gbx_LiveLeaderboardMapSelect'.static.LaunchLeaderboard(Controller, MyChooserRoot.PagePlayerIndex); break;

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
	if (!bCancelled)
	{
		SetReady(false);
	}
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
	MyCaptions(1)="Friends List"
	MyCaptions(2)="Leaderboard"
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
