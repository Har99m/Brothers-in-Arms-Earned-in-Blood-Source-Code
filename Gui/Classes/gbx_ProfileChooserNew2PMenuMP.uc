
class gbx_ProfileChooserNew2PMenuMP extends gbx_ProfileChooserMenuBase;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
}

function bool MenuButtonActivated(GUIComponent which, int buttonIndex)
{
	if (!Super.MenuButtonActivated(which, buttonIndex)) return false;

	switch(buttonIndex)
	{
	case 1: MyChooserRoot.GotoState('LiveView'); break;
	case 2: MyChooserRoot.GotoState('ChangeProfile'); break;
	case 3: 
		if(Controller.bIsConsole){	//NAC Added for PC Options menu support
			Controller.OpenMenu("GUI.gbx_MenuOptions", "1"); 
			break;
		}
		else{
			Controller.OpenMenu("GUI.gbx_MenuOptions", "1"); 
			break;
		}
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

defaultproperties
{
	MyComponents(0)=cChooserMenuButton
	MyComponents(1)=cChooserMenuButton
	MyComponents(2)=cChooserMenuButton
	MyComponents(3)=cChooserMenuButton

	MyCaptions(0)="Ready"
	MyCaptions(1)="Xbox Live"
	MyCaptions(2)="Profile"
	MyCaptions(3)="Options"

	IsReadyButton(0)=true
	IsReadyButton(1)=false
	IsReadyButton(2)=false
	IsReadyButton(3)=false

	StringPanelHeader="Multiplayer"
}
