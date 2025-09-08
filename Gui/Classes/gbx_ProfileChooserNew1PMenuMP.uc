
class gbx_ProfileChooserNew1PMenuMP extends gbx_ProfileChooserMenuBase;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
}

function SetMenuButtonEnabled(int index, bool bEnable)
{
	if (bEnable)
	{
		switch(index)
		{
		case 1:	// System Link
			bEnable = Controller.LiveFunc.IsLinkActive();
			break;

		case 0:	// split screen
		case 2:	// Live
		case 3:	// profile
		case 4:	// options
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
	case 0: MyChooserRoot.GotoState('LiveView'); break;
	case 3: MyChooserRoot.GotoState('ChangeProfile'); break;
	case 4: 
		if (Controller.bIsConsole){			//NAC Added for PC Options menu support
			Controller.OpenMenu("GUI.gbx_MenuOptions", "0"); 
			break;
		}
		else{
			Controller.OpenMenu("GUI.gbx_MenuOptionsPC", "0"); 
		}
	}

	return true;
}

function ScreenClosed(bool bCancelled)
{
	local int i;

	if (!bCancelled)
	{
		i = GetComponentIndex(MyFocusedControl);
		switch(i)
		{
		case 2: SetReady(false); Controller.OpenMenu("GUI.gbx_CreateMatchSplitScreen"); break;
		case 1: SetReady(false); Controller.OpenMenu("GUI.gbx_BrowseMatchSysLink"); break;
		}
	}
}

function bool TestReady()
{
	local int i;

	if (MyChooserRoot.bReady)
	{
		// system link requres the other controller to be ready too
		i = GetComponentIndex(MyFocusedControl);
		if (i == 2)
		{
			return MyChooserRoot.IsOtherReady() && (MyChooserRoot.ChooserBase.GetPlayerState(1) != 'PressStart');
		}
	}

	return MyChooserRoot.bReady;
}

defaultproperties
{
	MyComponents(0)=cChooserMenuButton
	MyComponents(1)=cChooserMenuButton
	MyComponents(2)=cChooserMenuButton
	MyComponents(3)=cChooserMenuButton
	MyComponents(4)=cChooserMenuButton

	MyCaptions(0)="Xbox Live"
	MyCaptions(1)="System Link"
	MyCaptions(2)="Split Screen"
	MyCaptions(3)="Profile"
	MyCaptions(4)="Options"

	IsReadyButton(0)=false
	IsReadyButton(1)=true
	IsReadyButton(2)=true
	IsReadyButton(3)=false
	IsReadyButton(4)=false

	StringPanelHeader="Multiplayer"
}
