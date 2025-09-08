class gbx_PopupMenuMP extends gbx_PopupMenuBase;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    bShowOnlineIcon=class'GameService.GameService'.static.IsInLobby();

	Super.InitComponent(MyController, MyOwner);

	Controller.LoadPlayerControllerBindings();

	if (PlayerOwner().Level.AuthMode != AM_Live)
		MyComponents[1].Hide();

	if (!EnableFriendsMenu())
		MyComponents[2].Hide();
		
    if (!class'GameService.GameService'.static.IsInLobby())
		MyComponents[5].Hide();

	LayoutControlArray(MyComponents, LayoutPivotPoint, LayoutSpacing, LayoutPivotStyle);
	MapControls();

	Controller.DebouncePlayerControllers();

	EnableDebugMenu();

	DisableSelectAButton();
}

function bool ScreenOnDraw(Canvas C)
{
	if (Controller.bIsConsole)
		DrawAdornmentIcons(C, MyComponents[2]);

	return Super.ScreenOnDraw(C);
}

function bool ShouldCloseAll()
{
	return !(LParam1 ~= "NOCLOSEALL");
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// Resume
			if (!ShouldCloseAll())
				Controller.CloseMenu(false); 
			else
				Controller.CloseAll(false); 
			
			return true;

		case 1: // Players
			class'gbx_LivePlayersList'.static.LaunchPlayersList(Controller, Controller.FindPlayerForControllerIndex(Controller.ControllerId), true);
			return true;

		case 2: // Friends
			class'gbx_LiveFriendsList'.static.LaunchFriendsList(Controller, Controller.FindPlayerForControllerIndex(Controller.ControllerId), true);
			return true;

		case 3:	// Options
			if(Controller.bIsConsole){			//NAC Added for PC Options menu support
				return Controller.OpenMenu("GUI.gbx_MenuOptions", String(Controller.FindPlayerForControllerIndex(Controller.ControllerId)) ); 
				break;
			}
			else{
				return Controller.OpenMenu("GUI.gbx_MenuOptionsPC", String(Controller.FindPlayerForControllerIndex(Controller.ControllerId)) ); 
				break;
			}

		case 4: // Quit Mission
			return Controller.OpenMenu("GUI.gbx_DlgQuitToMenu"); break;

		case 5: // Logoff Ubi.com
			return Controller.OpenMenu("GUI.gbx_DlgLogoffToMenu"); break;
	}

	return false;
}

event Timer()
{
	UpdateFriendsMenuItem(2);
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LivePlayersList");
	C.PreloadMenu("GUI.gbx_LiveFriendsList");
	if (C.bIsConsole)							//NAC Added for PC Options menu support
		C.PreloadMenu("GUI.gbx_MenuOptions");
	else
		C.PreloadMenu("GUI.gbx_MenuOptionsPC");
	C.PreloadMenu("GUI.gbx_DlgQuitToMenu");
	C.PreloadMenu("GUI.gbx_MPLobbyClient");
	C.PreloadMenu("GUI.gbx_MPDebriefingClient");
	C.PreloadMenu("GUI.gbx_MPLobbyServer");
	C.PreloadMenu("GUI.gbx_MPDebriefingServer");
	C.PreloadMenu("GUI.gbx_DlgServerPlayAlone");

	C.PreloadMenu("GUI.gbx_SkirmishLobbyServerOffline");
	C.PreloadMenu("GUI.gbx_SkirmishLobbyServerOnline");
	C.PreloadMenu("GUI.gbx_SkirmishLobbyClientOnline");
	C.PreloadMenu("GUI.gbx_SkirmishGameOverClient");
	C.PreloadMenu("GUI.gbx_SkirmishGameOverServer");
}

defaultproperties
{
	LayoutSpacing=0.01
	MyComponents(0)=cBlockMenuButton
	MyComponents(1)=cBlockMenuButton
	MyComponents(2)=cBlockMenuButton
	MyComponents(3)=cBlockMenuButton
	MyComponents(4)=cBlockMenuButton
	MyComponents(5)=cBlockMenuButton

	MyCaptions(0)="Resume Game"
	MyCaptions(1)="Players List"
	MyCaptions(2)="Friends List"
	MyCaptions(3)="Options"
	MyCaptions(4)="Quit to Main Menu"
	MyCaptions(5)="Logoff Ubi.com"

	//WinLeft=0.2
	//WinTop=0.2
	//WinWidth=0.6
	//WinHeight=0.6

	bAllowedAsLast=true
	bRequireFullScreen=true
	ACaption="Select"

	bShowProfileLabels=false
}
