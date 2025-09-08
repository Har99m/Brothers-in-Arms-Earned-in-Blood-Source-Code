class gbx_SPMissionFailed extends gbx_SPMissionOver;

var() Automated GUILabel			lblBorn;
var() Automated GUILabel			lblDied;

var bool						bHasCheckpoint;
var bool						bNeedsHelp;
var localized string			StringReload;
var localized string			StringRestart;
var localized string			StringCapBorn;
var localized string			StringCapDied;
var localized string			StringCapMissionFailed[2];
var localized string			StringCapPlayerDied[2];



function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local GameProfile gProfile;
	local int LastMission, FirstIncomplete, LastDifficulty, SaveMissionDifficulty;
	local string SaveMissionName;
	local int currentMission;

	Super.InitComponent(MyController, MyOwner);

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

//		if ( (PlayerOwner().Level.MissionManager.GetMissionName( LastMission ) == SaveMissionName) && (LastDifficulty == SaveMissionDifficulty))
		if (SaveMissionName != "")
		{
			bHasCheckpoint = true;
			bNeedsHelp = PlayerOwner().Level.MissionManager.ShouldHelpWithCheckpoint();
		}
		else
		{
			bHasCheckpoint = bool(ConsoleCommand("SAVEGAMEEXISTS 1"));
		}
	}
	else
	{
		bHasCheckpoint = bool(ConsoleCommand("SAVEGAMEEXISTS 1"));
	}

	if (bHasCheckpoint)
		hbtnA.SetCaption(StringReload);
	else
		hbtnA.SetCaption(StringRestart);

	currentMission = PlayerOwner().Level.MissionManager.FindCurrentMission();
	if (CurrentMission == -1)
	{
		GUILog("Warning: Current mission is unknown");
		CurrentMission = 0;
	}

	lblBorn.SetCaption(StringCapBorn);
	lblDied.SetCaption(StringCapDied);
	ReplaceText(lblBorn.Caption, "<DATE>", PlayerOwner().Level.MissionManager.HartsockBornDate);
	ReplaceText(lblDied.Caption, "<DATE>", PlayerOwner().Level.MissionManager.GetMissionDate(CurrentMission));
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);

	if (Param1 ~= "NODEATH")
	{
		lblBorn.Hide();
		lblDied.Hide();
		SetCaptions(StringCapMissionFailed[1],StringCapMissionFailed[0]);
	}
	else
	{
		SetCaptions(StringCapPlayerDied[1],PlayerOwner().Level.MissionManager.PlayerRankName);
	}
}

static function DoReload(PlayerController PC)
{
	local GameProfile gProfile;
	local int LastMission, FirstIncomplete, LastDifficulty, SaveMissionDifficulty;
	local string SaveMissionName;

	// load the current profile's savegame and checkpoint data
	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PC.Level );
	if (gProfile != None)
	{
		LastMission = gProfile.LastMissionCompleted;
		LastDifficulty = gProfile.LastDifficultyCompleted;
		FirstIncomplete = gProfile.FindFirstIncompleteMission();
		SaveMissionName = gProfile.SaveMissionName;
		SaveMissionDifficulty = gProfile.SaveMissionDifficulty;
		class'GameProfile'.Static.UnloadProfile( PC.Level, gProfile );

//		if ( (PlayerOwner().Level.MissionManager.GetMissionName( LastMission ) == SaveMissionName) && (LastDifficulty == SaveMissionDifficulty))
		if (SaveMissionName != "")
		{
//			PC.Level.MissionManager.IncrementCheckpointReload();
			gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PC.Level );
			PC.Level.MissionManager.CachedGameProfile.IncrementCheckpointReload();
			if (gProfile != None)
			{
				PC.Level.MissionManager.UncacheGameProfile( gProfile );
			}
			class'GameProfile'.Static.UnloadProfile( PC.Level, gProfile, true );
			PC.Level.MissionManager.LoadSPMap(SaveMissionName, SaveMissionDifficulty );
		}
		else
		{
			PC.ClientTravel( "?load=1", TRAVEL_Absolute, false); 
		}
	}
	else
	{
		PC.ClientTravel( "?load=1", TRAVEL_Absolute, false); 
	}
}

function OnAButton()
{
	local GUIController C;

	C = Controller;
	C.PlayClickSound(EClickSound.CS_Click);

	if (bHasCheckpoint)
	{
		if (bNeedsHelp)
		{
			C.ReplaceMenu("GUI.gbx_DlgPlayerHelp");
			return;
		}
		else
		{
			DoReload(PlayerOwner());
		}
	}
	else
	{
		PlayerOwner().Level.MissionManager.LoadSPMap(PlayerOwner().Level.GetLevelFileName(), int(PlayerOwner().Level.DifficultyManager.GetDifficulty()));
	}

	C.CloseAll(false);
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_DlgPlayerHelp");
}

defaultproperties
{
	StringCapMissionFailed(0)="Mission Objectives Failed"
	StringCapMissionFailed(1)="American Tank Must Survive"
	StringCapPlayerDied(0)="Sgt. Joe Hartsock"
	StringCapPlayerDied(1)="Killed in Action"

	StringReload="Reload Checkpoint"
	StringRestart="Restart Chapter"
	StringCapBorn="Born: <DATE>"
	StringCapDied="Died: <DATE>"

	Begin Object Class=GUILabel Name=clblBorn
		StyleName="MenuOptionCaption"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bMultiLine=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.05000
		WinLeft=0.100000
		WinTop=0.470000
	End Object
	lblBorn=clblBorn
	Begin Object Class=GUILabel Name=clblDied
		StyleName="MenuOptionCaption"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bMultiLine=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.05000
		WinLeft=0.100000
		WinTop=0.520000
	End Object
	lblDied=clblDied

}
