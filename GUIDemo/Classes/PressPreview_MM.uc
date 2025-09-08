class PressPreview_MM extends gbx_MenuLayoutScreen;

var string								strOnOpenTarget;	// if set, jump to this screen on open

var localized string					StringStartGame;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

 	OnCanClose = MM_CanClose;
	OnOpen = MM_OnOpen;

	// clear out disconnect class, just in case
	class'GameEngine'.default.DisconnectMenuClass = "";
	class'GameEngine'.static.StaticSaveConfig();

	MyComponents[2].EnableControl( false );
//	MyComponents[5].EnableControl( false );

	class'gbx_ProfileManager'.Static.SetupCameraView(self);
}

function NewProfileDone(string currentString, bool bCancelled)
{
	local bool result;
	GUILog("NewProfileDone " $currentString);

	if (!bCancelled)
	{
		result = class'Engine.GameProfile'.Static.CreateDefaultGameProfile(PlayerOwner().Level, currentString);
	}
	else
	{
		currentString = "";
	}

	if (result)
	{
		class'gbx_ProfileManager'.Static.SetProfileForController(self, 0, currentString);
	}
	else
	{
		class'gbx_ProfileManager'.Static.WarnCreateProfileFailed(self, currentString, bCancelled);
	}
}

function bool MM_CanClose(optional Bool bCancelled)
{
	return false;
}

function bool ScreenOnDraw(Canvas C)
{
	return Super.ScreenOnDraw(C);
}

function MM_OnOpen()
{
	local string S;
	local gbx_ScreenTextEntry dlg;
	local GameProfile gProfile;

	// if we have no profiles, create our default here
	if (class'Engine.GameProfile'.Static.GetProfileCount(PlayerOwner().Level) == 0)
	{
		dlg = class'gbx_ProfileManager'.Static.PromptNewProfile(self);
		dlg.EntryFinished = NewProfileDone;
		return;
	}

	// disable continue if we can't load the profile
	if (!class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 0))
	{
		Controller.OpenMenu("GUI.gbx_ProfileManager", "0");
		MyComponents[0].EnableControl( false );
		return;
	}
	else
	{
		if (!PlayerOwner().bIsDemo)
		{
			MyComponents[0].EnableControl( true );
		}
	}

	if (strOnOpenTarget != "")
	{
		S = strOnOpenTarget;
		strOnOpenTarget = "";

		if (!ShouldBlockMenuOpen(S, false))
		{
			Controller.OpenMenu(S);
			return;
		}
	}

	// change the caption of the "continue" button if this is a fresh game
	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PlayerOwner().Level );
	if (gProfile != None)
	{
		if (gProfile.LastMissionCompleted == -1)
		{
			MyComponents[0].SetCaption(StringStartGame);
		}
		else
		{
			MyComponents[0].SetCaption(MyCaptions[0]);
		}

		class'GameProfile'.Static.UnloadProfile( PlayerOwner().Level, gProfile );
	}

	Controller.BindPlayerToController(0, -1);
	Controller.BindPlayerToController(1, -1);
}

function bool ShouldBlockMenuOpen(string target, bool bInitialEntry)
{
	// TODO PARIS REMOVEME
	if (PlayerOwner().bIsDemo)
		return false;

	if (target == "GUI.gbx_MenuMP")
	{
		// always reject if no player 1 profile
		if (!class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 0))
			return true;

		// reject initially for player 2
		if (bInitialEntry && Controller.bIsConsole)
			return (Controller.LiveFunc.IsControllerConnected(1) && !class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 1));
	}
	else if (target == "GUI.gbx_MenuSP")
	{
		// always reject if no player 1 profile
		if (!class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 0))
			return true;
	}

	return false;
}

function OpenScreen(string menu)
{
	// prompt profiles if player 2 is connected but has no profile
	// or if player 1 has no profile
	if (ShouldBlockMenuOpen(menu, true))
	{
		// TODO: put bool in controller that remembers if we bugged this controller for profile/signin.
		strOnOpenTarget = menu;
		Controller.OpenMenu("GUI.gbx_ProfileManager");
	}
	else
	{
		Controller.OpenMenu(menu);
	}
}

function OnContinue()
{
	local GameProfile gProfile;
	local int LastMission, FirstIncomplete, LastDifficulty, SaveMissionDifficulty;
	local string SaveMissionName;


	// load the current profile's savegame and checkpoint data
	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PlayerOwner().Level );
	if (gProfile == None)
	{
		GUILog("OnContinue - Unknown profile!");

		// hmm TODO
	}
	else
	{
		LastMission = gProfile.LastMissionCompleted;
		LastDifficulty = gProfile.LastDifficultyCompleted;
		FirstIncomplete = gProfile.FindFirstIncompleteMission();
		SaveMissionName = gProfile.SaveMissionName;
		SaveMissionDifficulty = gProfile.SaveMissionDifficulty;
		class'GameProfile'.Static.UnloadProfile( PlayerOwner().Level, gProfile );

		Controller.BindPlayerToController(0, Controller.ControllerId);

		if (SaveMissionName != "")
		{
			// apply the controllers
			Controller.ApplyControllersToViewports();

			LoadSPMap(SaveMissionName, SaveMissionDifficulty );
			Controller.CloseAll(false);
		}
		else if ( bool(ConsoleCommand("SAVEGAMEEXISTS 1")) )	// do we have a saved checkpoint?
		{
			GUILog("OnContinue - loading savegame.");

			// apply the controllers
			Controller.ApplyControllersToViewports();

			// Load it
			PlayerOwner().ClientTravel( "?load=1", TRAVEL_Absolute, false); 
		}
		else
		{
			GUILog("OnContinue - no savegamee exists, choosing continue map.");

			if (LastMission == -1) // havent started yet.. 
			{
				// start from the top, after asking for difficulty
				Controller.OpenMenu("GUI.gbx_SPChooseDifficulty", class'PressPreview_Chapters'.default.DemoMaps[0]);
			}
			else if (FirstIncomplete == -1)	// the game has been finished.
			{
				// TODO: start from the next highest difficulty?  or start from the top?
				Controller.OpenMenu("GUI.gbx_SPChooseDifficulty", class'PressPreview_Chapters'.default.DemoMaps[0]);
			}
			else // fire up the next mission in the list on the last used difficulty
			{
				// apply the controllers
				Controller.ApplyControllersToViewports();

				LoadSPMap(PlayerOwner().Level.MissionManager.GetContinueMission(LastMission), LastDifficulty );
				Controller.CloseAll(false);
			}
		}
	}
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// Continue
			OnContinue(); return true; break;

		case 1:	// Chapters
			Controller.BindPlayerToController(0, Controller.ControllerId);
			OpenScreen("GUIDemo.PressPreview_Chapters"); return true; break;

		case 2:	// Multiplayer
			return true;

		case 3: // Options
			return Controller.OpenMenu("GUI.gbx_MenuOptions"); break;

		case 4: // Profiles
			return Controller.OpenMenu("GUI.gbx_ProfileManager"); break;

		case 5:	// Extras
			OpenScreen("GUIDemo.PressPreview_Extras"); return true; break;
	}

	return false;
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUIDemo.PressPreview_Chapters");
	C.PreloadMenu("GUI.gbx_ProfileManager");
	C.PreloadMenu("GUIDemo.PressPreview_Extras");
	C.PreloadMenu("GUI.gbx_SPChooseDifficulty");
	C.PreloadMenu("GUI.gbx_MenuOptions");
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

	MyCaptions(0)="Continue"
	MyCaptions(1)="Chapters"
	MyCaptions(2)="Multiplayer"
	MyCaptions(3)="Options"
	MyCaptions(4)="Profiles"
	MyCaptions(5)="Extras"

	bAllowedAsLast=true

	ScreenTitle="Press Preview"
	ACaption="Continue"
	BCaption=""
	StringStartGame="Begin Game"
}
