class gbx_DlgSPRestartMission extends gbx_ScreenQuestion;

// Param1: [CHECKPOINT|RESTART]

var bool bLoadCheckpoint;

var localized string StringPromptRestart;
var localized string StringPromptReload;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAnswer = MyAnswer;
}

event HandleParameters(string Param1, string Param2)
{
	local GameProfile gProfile;
	local int LastMission, FirstIncomplete, LastDifficulty, SaveMissionDifficulty;
	local string SaveMissionName;
	
	Super.HandleParameters(Param1, Param2);

	if (Param1 ~= "CHECKPOINT")
	{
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

//			if ((PlayerOwner().Level.MissionManager.GetMissionName( LastMission ) == SaveMissionName) && (LastDifficulty == SaveMissionDifficulty))
			if (SaveMissionName != "")
			{
				bLoadCheckpoint = true;
			}
			else
			{
				bLoadCheckpoint = bool(ConsoleCommand("SAVEGAMEEXISTS 1"));
			}
		}
		else
		{
			bLoadCheckpoint = bool(ConsoleCommand("SAVEGAMEEXISTS 1"));
		}
	}

	if (bLoadCheckpoint)
	{
		SetTextPrompt(StringPromptReload);
	}
	else
	{
		SetTextPrompt(StringPromptRestart);
	}
}

function bool MyAnswer(string answer)
{
	local GameProfile	gProfile;
	local int LastMission, FirstIncomplete, LastDifficulty, SaveMissionDifficulty;
	local string SaveMissionName;

	log(self$".MyAnswer( "$answer$" ) - "$bLoadCheckpoint);			
	if (answer == "YES")
	{
		if (bLoadCheckpoint)
		{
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

//				if ( (PlayerOwner().Level.MissionManager.GetMissionName( LastMission ) == SaveMissionName) && (LastDifficulty == SaveMissionDifficulty))
				if (SaveMissionName != "")
				{
					LoadSPMap(SaveMissionName, SaveMissionDifficulty );
				}
				else
				{
					PlayerOwner().ClientTravel( "?load=1", TRAVEL_Absolute, false); 
				}
			}
			else
			{
				PlayerOwner().ClientTravel( "?load=1", TRAVEL_Absolute, false); 
			}
		}
		else
		{
			gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PlayerOwner().Level );
			if (gProfile != None)
			{
				PlayerOwner().Level.MissionManager.ClearCheckpointData( gProfile );
				class'GameProfile'.Static.UnloadProfile( PlayerOwner().Level, gProfile, true );
			}
			LoadSPMap(PlayerOwner().Level.GetLevelFileName(), int(PlayerOwner().Level.DifficultyManager.GetDifficulty()));
		}
	}

	return true;
}

defaultproperties
{
	bLoadCheckpoint=false;
	QuestionType=SQT_YESNO
	PromptType=SPT_AREYOUSURE_PROGRESS
//	StringAutoTextPrompt="You are about to restart the current chapter."

	StringPromptRestart="You are about to restart the current chapter."
	StringPromptReload="You are about to reload the last saved checkpoint."
}
