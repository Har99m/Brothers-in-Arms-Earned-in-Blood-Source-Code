class gbx_DlgQuitToMenu extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>
var bool						bIsIntro;
var bool						bHasProfiles;
var bool						bSkipIntro;

var() localized string			StringPromptSkipIntro;
var() localized string			StringPromptSP;
var() localized string			StringPromptMPServer;
var() localized string			StringPromptMPClient;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAnswer = MyAnswer;

	bIsIntro = PlayerOwner().Level.MissionManager.FindCurrentMission() == 0;
	bHasProfiles = class'Engine.GameProfile'.Static.GetProfileCount(PlayerOwner().Level, true) > 0;
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);

	bSkipIntro = bIsIntro && (!bHasProfiles || (Param1 ~= "SKIP"));

	if (bIsIntro)
	{
		PromptType=SPT_AREYOUSURE;

		if (bSkipIntro)
			SetTextPrompt(StringPromptSkipIntro);
		else
			SetTextPrompt(StringPromptSP);
	}
	else
	{
		switch (PlayerOwner().Level.NetMode)
		{
		case NM_ListenServer:
		case NM_DedicatedServer:
			PromptType=SPT_NONE;
			SetTextPrompt(StringPromptMPServer);
			break;

		case NM_Client:
			PromptType=SPT_NONE;
			SetTextPrompt(StringPromptMPClient);
			break;

		case NM_Standalone:
			PromptType=SPT_AREYOUSURE_PROGRESS;
			SetTextPrompt(StringPromptSP);
			break;
		}
	}
}

function bool MyAnswer(string answer)
{	
	if (answer == "YES")
	{
		Controller.PlayClickSound(EClickSound.CS_Click);

   
        if (Controller.bIsDemoVersion)   
        {   
			if (PlayerOwner().Level.GetLevelFileName() == "D08_1030_CLOSEQUARTERS")   
            {   
				ConsoleCommand("DEMO_LEVEL_QUIT_CQ");   
            }   
            else if (PlayerOwner().Level.GetLevelFileName() == "D15_1130_BOOKENDS")   
            {   
				ConsoleCommand("DEMO_LEVEL_QUIT_INTRO");   
            }   
        } 


		if ( PlayerOwner().Level.NetMode == NM_DedicatedServer || 
			PlayerOwner().Level.NetMode == NM_ListenServer)
		{
			class'GameService.GameService'.static.UnRegisterServer  ();
			class'GameService.GameService'.static.SetIsServer(0);
		}
		else
		{
			class'GameService.GameService'.static.LeaveServer();
		}

		if (bSkipIntro)
		{
			PlayerOwner().Level.MissionManager.MissionCompleted();
			PlayerOwner().Level.MissionManager.LoadSPMap("");
/*
// CEK:FIRSTBOOT
			if (!bHasProfiles)
			{
				class'GameEngine'.default.DisconnectMenuClass = class'GameEngine'.default.InitialMenuClass;
				class'GameEngine'.static.StaticSaveConfig();
				ConsoleCommand("disconnect");
			}
			else
			{
				PlayerOwner().Level.MissionManager.MissionCompleted();
				PlayerOwner().Level.MissionManager.LoadSPMap("");
			}
*/
		}
		else
		{
			Disconnect(true);
		}

		Controller.CloseAll(false);
	}

	return true;
}

function bool ShouldShowControllerInfo(int inPlayerIndex)
{
	if (bIsIntro && !bHasProfiles)
		return false;

	return Super.ShouldShowControllerInfo(inPlayerIndex);
}


defaultproperties
{
	QuestionType=SQT_YESNO
	PromptType=SPT_AREYOUSURE_PROGRESS

	StringPromptSkipIntro="You are about to skip the intro sequence."
	StringPromptSP="You are about to quit the chapter."
	StringPromptMPServer="Leaving the game now will end this session. Are you sure you want to leave?"
	StringPromptMPClient="You are about to leave the current game. Are you sure you want to leave?"
}
