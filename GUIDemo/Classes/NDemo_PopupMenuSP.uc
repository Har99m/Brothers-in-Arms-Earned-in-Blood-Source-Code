class NDemo_PopupMenuSP extends gbx_MenuLayoutScreen;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local GameProfile gProfile;
	local int LastMission, FirstIncomplete, LastDifficulty, SaveMissionDifficulty;
	local string SaveMissionName;
	
	Super.InitComponent(MyController, MyOwner);

	if (gbx_SPMissionOver(ParentPage) != None)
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
			MyComponents[3].Hide();
		}
	}
	else
	{
		if ( !bool(ConsoleCommand("SAVEGAMEEXISTS 1")) )	// do we have a saved checkpoint?
		{
			MyComponents[3].Hide();
		}
	}

	DoComponentLayout();

	OnClose = InternalOnClose;

	// pause the game
	if(PlayerOwner().Level.Pauser == None)
		PlayerOwner().SetPause(true);
}

function InternalOnClose(optional Bool bCancelled)
{
	PlayerOwner().SetPause(false);
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// Resume
			Controller.CloseAll(false); return true; break;

		case 1:	// Controls
			return Controller.OpenMenu("GUIDemo.NDemo_ControlsOverlay" ); break;

		case 2: // Restart Mission
			return Controller.OpenMenu("GUI.gbx_DlgSPRestartMission", "RESTART"); break;

		case 3: // Reload Chapter
			return Controller.OpenMenu("GUI.gbx_DlgSPRestartMission", "CHECKPOINT"); break;

		case 4:	// Options
			return Controller.OpenMenu("GUIDemo.NDemo_Options" ); break;

		case 5: // Quit Mission
			return Controller.OpenMenu("GUI.gbx_DlgQuitToMenu"); break;
	}

	return false;
}

function bool ShouldShowControllerInfo(int inPlayerIndex)
{
	return false;
}


defaultproperties
{
	MyComponents(0)=cBlockMenuButton
	MyComponents(1)=cBlockMenuButton
	MyComponents(2)=cBlockMenuButton
	MyComponents(3)=cBlockMenuButton
	MyComponents(4)=cBlockMenuButton
	MyComponents(5)=cBlockMenuButton

	MyCaptions(0)="Resume Chapter"
	MyCaptions(1)="Controls"
	MyCaptions(2)="Restart Chapter"
	MyCaptions(3)="Reload Checkpoint"
	MyCaptions(4)="Options"
	MyCaptions(5)="Quit Chapter"

	bAllowedAsLast=true
	ACaption="Continue"
}
