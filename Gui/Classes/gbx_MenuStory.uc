class gbx_MenuStory extends gbx_MenuLayoutScreen;

var localized string					StringStartGame;

// cache some goodies for the current profile
var int LastMission, LastDifficulty, SaveMissionDifficulty;
var string SaveMissionName;
var bool bProfileCached;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	if (((default.LastMission == -1) || (PlayerOwner().Level.MissionManager.GetContinueMission(default.LastMission) == "")) && (default.SaveMissionName == ""))
	{
		MyComponents[0].SetCaption(StringStartGame);
	}
	else
	{
		MyComponents[0].SetCaption(MyCaptions[0]);
	}
	
	DisableSelectAButton();
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// continue/begin game
			OnContinue();
			return true;

		case 1:	// chapters
			Controller.BindPlayerToController(0, Controller.ControllerId);
			Controller.OpenMenu("GUI.gbx_MenuSP"); return true; break;
			return true;
	}

	return false;
}

function OnContinue()
{
	local GUIController C;
	local string S;

	if (!default.bProfileCached)
	{
		GUILog("OnContinue - Unknown profile!");

		Controller.OpenMenu("GUI.gbx_ProfileManager", "0");
		MyComponents[0].EnableControl( false );
		return;
	}
	else
	{
		Controller.BindPlayerToController(0, Controller.ControllerId);

		if (default.SaveMissionName != "")
		{
			// apply the controllers
			Controller.ApplyControllersToViewports();

                        if (Controller.bIsDemoVersion)
                        {
			     if (default.SaveMissionName == "D08_1030_CLOSEQUARTERS")
			          ConsoleCommand("DEMO_LEVEL_START_CQ");
			     else if (default.SaveMissionName == "D15_1130_BOOKENDS")
			          ConsoleCommand("DEMO_LEVEL_START_INTRO");
                        }
			LoadSPMap(default.SaveMissionName, default.SaveMissionDifficulty );
			Controller.CloseAll(false);
		}
		else
		{
			GUILog("OnContinue - no savegamee exists, choosing continue map.");
			GUILog("LastMission = " $default.LastMission);

			S = PlayerOwner().Level.MissionManager.GetContinueMission(default.LastMission);
			if ((default.LastMission == -1) || (S == ""))	// haven't started the game yet or continuing to another demo map
			{
				// start from the top, after asking for difficulty
				Controller.OpenMenu("GUI.gbx_SPChooseDifficulty");
			}
			else
			{
				// apply the controllers
				Controller.ApplyControllersToViewports();

				C = Controller;

                                if (C.bIsDemoVersion)
                                {
				     if (S == "D08_1030_CLOSEQUARTERS")
				          ConsoleCommand("DEMO_LEVEL_START_CQ");
				     else if (S == "D15_1130_BOOKENDS")
				          ConsoleCommand("DEMO_LEVEL_START_INTRO");
                                }
				LoadSPMap(S, default.LastDifficulty );
				C.CloseAll(false);
			}
		}
	}
}


static function CacheGameProfileInfo(GameProfile profile)
{
	if (profile == None)
	{
		default.LastMission = -1;
		default.LastDifficulty = -1;
		default.SaveMissionDifficulty = -1;
		default.SaveMissionName = "";
		default.bProfileCached = false;
	}
	else
	{
		default.LastMission = profile.LastMissionCompleted;
		default.LastDifficulty = profile.LastDifficultyCompleted;
		default.SaveMissionName = profile.SaveMissionName;
		default.SaveMissionDifficulty = profile.SaveMissionDifficulty;
		default.bProfileCached = true;
	}
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_MenuSP");
	C.PreloadMenu("GUI.gbx_SPChooseDifficulty");
}

defaultproperties
{
	LayoutSpacing=0.01
	MyComponents(0)=cBlockMenuButton
	MyComponents(1)=cBlockMenuButton

	MyCaptions(0)="Continue"
	MyCaptions(1)="Chapters"

	ScreenTitle="Story"
	ACaption="Select"
	StringStartGame="Begin Game"
}
