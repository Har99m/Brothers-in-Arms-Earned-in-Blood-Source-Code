class gbx_PopupMenuSP extends gbx_PopupMenuBase;

var bool						bIsIntro;
var bool						bHasProfiles;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local GameProfile gProfile;
	local int LastMission, FirstIncomplete, LastDifficulty, SaveMissionDifficulty;
	local string SaveMissionName;
	
	Super.InitComponent(MyController, MyOwner);

	bIsIntro = PlayerOwner().Level.MissionManager.FindCurrentMission() == 0;
	bHasProfiles = class'Engine.GameProfile'.Static.GetProfileCount(PlayerOwner().Level, true) > 0;
/*
// CEK:FIRSTBOOT
	// if we're in the intro with no profiles, just quit to the "press start" screen immediately
	if (bIsIntro && !bHasProfiles)
	{
		class'GameEngine'.default.DisconnectMenuClass = class'GameEngine'.default.InitialMenuClass;
		class'GameEngine'.static.StaticSaveConfig();
		ConsoleCommand("disconnect");
		return;
	}
*/
	Controller.LoadPlayerControllerBindings();

	if ((gbx_SPMissionOver(ParentPage) != None) || (gbx_DlgSoldiersDied(ParentPage) != None))
	{
		MyComponents[0].Hide();
	}

	// load the current profile's savegame and checkpoint data
	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PlayerOwner().Level );
	if (gProfile != None)
	{
		LastMission = gProfile.LastMissionCompleted;
		LastDifficulty = gProfile.LastDifficultyCompleted;
		FirstIncomplete = gProfile.FindFirstIncompleteMission();
		SaveMissionName = gProfile.SaveMissionName;
		SaveMissionDifficulty = gProfile.SaveMissionDifficulty;
		class'GameProfile'.Static.UnloadProfile( PlayerOwner().Level, gProfile );

//		if ( ((PlayerOwner().Level.MissionManager.GetMissionName( LastMission ) != SaveMissionName) || (LastDifficulty != SaveMissionDifficulty)) && !bool(ConsoleCommand("SAVEGAMEEXISTS 1")))
		if (SaveMissionName == "")
		{
			MyComponents[2].Hide();
		}
	}
	else
	{
		if ( !bool(ConsoleCommand("SAVEGAMEEXISTS 1")) )	// do we have a saved checkpoint?
		{
			MyComponents[2].Hide();
		}
	}

	if (!EnableFriendsMenu())
		MyComponents[3].Hide();

	if (bIsIntro)
	{
		// disable restart/reload
		MyComponents[2].Hide();
/*
// CEK:FIRSTBOOT
		// disable options/friends/quit if we have no profiles (first-boot run)
		if (!bHasProfiles)
		{
			MyComponents[3].Hide();
			MyComponents[4].Hide();
			MyComponents[5].Hide();
		}
*/
	}
	else
	{
		MyComponents[6].Hide();
	}

	DoComponentLayout();

	// pause the game
	if(PlayerOwner().Level.Pauser == None)
		PlayerOwner().SetPause(true);

	OnXButtonEvent = OpenCheatsMenu;
	OnClose = InternalOnClose;

	// EnableDebugMenu may override X
	EnableDebugMenu();

	DisableSelectAButton();
}

function InternalOnClose(optional Bool bCancelled)
{
	PlayerOwner().SetPause(false);
}

function OpenCheatsMenu()
{
	Controller.OpenMenu("GUI.gbx_MenuCheats" );
}

function bool ScreenOnDraw(Canvas C)
{
	if (Controller.bIsConsole)
		DrawAdornmentIcons(C, MyComponents[3]);

	return Super.ScreenOnDraw(C);
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// Resume
			Controller.CloseAll(false); return true; break;

		case 1: // Restart Mission
			return Controller.OpenMenu("GUI.gbx_DlgSPRestartMission", "RESTART"); break;

		case 2: // Reload Chapter
			return Controller.OpenMenu("GUI.gbx_DlgSPRestartMission", "CHECKPOINT"); break;

		case 3: // Friends
			class'gbx_LiveFriendsList'.static.LaunchFriendsList(Controller, 0, true);
			return true;

		case 4:	// Options
			if(Controller.bIsConsole){ //NAC: ADDED for PC Options Menu
				return Controller.OpenMenu("GUI.gbx_MenuOptions", String(Controller.FindPlayerForControllerIndex(Controller.ControllerId))); break;}
			else{return Controller.OpenMenu("GUI.gbx_MenuOptionsPC", String(Controller.FindPlayerForControllerIndex(Controller.ControllerId))); break;}//NAC: ADDED for PC Options Menu
			//return Controller.OpenMenu("GUI.gbx_MenuOptions", String(Controller.FindPlayerForControllerIndex(Controller.ControllerId)) ); break;

		case 5: // Quit Mission
			return Controller.OpenMenu("GUI.gbx_DlgQuitToMenu"); break;

		case 6: // Skip Intro
			return Controller.OpenMenu("GUI.gbx_DlgQuitToMenu","SKIP"); break;
	}

	return false;
}

event Timer()
{
	UpdateFriendsMenuItem(3);
}

function bool ShouldShowControllerInfo(int inPlayerIndex)
{
	if (bIsIntro && !bHasProfiles)
		return false;

	return Super.ShouldShowControllerInfo(inPlayerIndex);
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_DlgSPRestartMission");
	C.PreloadMenu("GUI.gbx_LiveFriendsList");
	if (C.bIsConsole)					//NAC Added for PC Options menu support
		C.PreloadMenu("GUI.gbx_MenuOptions");
	else
		C.PreloadMenu("GUI.gbx_MenuOptionsPC");
	C.PreloadMenu("GUI.gbx_DlgQuitToMenu");
	C.PreloadMenu("GUI.gbx_MenuCheats");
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
	MyComponents(6)=cBlockMenuButton

	MyCaptions(0)="Resume Chapter"
	MyCaptions(1)="Restart Chapter"
	MyCaptions(2)="Reload Checkpoint"
	MyCaptions(3)="Friends List"
	MyCaptions(4)="Options"
	MyCaptions(5)="Quit Chapter"
	MyCaptions(6)="Skip Intro"

	//WinLeft=0.2
	//WinTop=0.2
	//WinWidth=0.6
	//WinHeight=0.6

	bAllowedAsLast=true
	ACaption="Select"
	XCaption="Cheats"
}
