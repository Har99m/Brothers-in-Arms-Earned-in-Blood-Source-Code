class gbx_DlgSoldiersDied extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>

var bool							bPerfectVictory;

var localized string				StringPerfectVictory;
var localized string				StringRevive;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	bPerfectVictory = !PlayerOwner().Level.MissionManager.DidSquadmateDie();
	if (bPerfectVictory)
	{
		SetupAButton(StringContinue);
		SetupBButton(StringBack);
		StringAutoTextPrompt = StringPerfectVictory;
	}
	else
	{
		SetupAButton(StringRevive);
		SetupBButton(class'gbx_SPMissionFailed'.default.StringRestart);
	}

	SetupXButton();
	SetButtonLayout(SBL_2Centered);
	OnAnswer = MyAnswer;
}

function bool MyAnswer(string answer)
{
	local GUIController C;
	local GameProfile	gProfile;

	C = Controller;

	if (answer == "A")
	{
		class'gbx_SPMissionBriefing'.static.DoNextMap(Controller);
	}
	else if (bPerfectVictory)
	{
		C.CloseMenu(false);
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

	return false;
}

function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if (iCode == XC_Start)
	{
		Controller.PlayClickSound(EClickSound.CS_Back);
		Controller.OpenMenu(class'GameEngine'.default.PopupSPMenuClass);
		return true;
	}

	return Super.SAB_OnXControllerEvent(Id, iCode);
}

function bool SAB_KeyEvent(out byte Key,out byte State,float delta)
{
	if (Key == 27)	// IK_Escape, IST_Release
	{
		if (State == 3)
		{
			Controller.PlayClickSound(EClickSound.CS_Back);
			Controller.OpenMenu(class'GameEngine'.default.PopupSPMenuClass);
		}
		return true;
	}

	return Super.SAB_KeyEvent(Key, State, delta);
}

defaultproperties
{
	QuestionType=SQT_CUSTOM
	PromptType=SPT_NONE

	ACaption="Continue"
	BCaption="Back"
	StringRevive="Revive and Continue"

	StringAutoTextPrompt="Your victory was earned in blood...  You have lost a soldier who should have survived in Hartsock’s story.  Would you like to revive the dead and continue Hartsock’s story (no penalty)?"
	StringPerfectVictory="Perfect Victory!|You have accomplished your mission and your decisions prevented casualties.  You are commended!"

	bAllowedAsLast=true
	bMergeAStart=false
}
