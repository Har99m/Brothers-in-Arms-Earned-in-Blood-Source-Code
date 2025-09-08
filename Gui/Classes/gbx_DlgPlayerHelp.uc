class gbx_DlgPlayerHelp extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	SetButtonLayout(SBL_2Centered);
	OnAnswer = MyAnswer;
}

function bool MyAnswer(string answer)
{
	local GUIController C;
	local GameProfile gProfile;

	C = Controller;
	C.PlayClickSound(EClickSound.CS_Click);

	if (answer == "A")
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PlayerOwner().Level );
		if (gProfile != None)
		{
			if (PlayerOwner().Level.Game.IsA('WargameSkirmish'))
			{
				gProfile.SkirmishHelpWithCheckpoint(PlayerOwner().Level);
				gProfile.SkirmishDisableCheckpointReload();
			}
			else
			{
				gProfile.HelpWithCheckpoint(PlayerOwner().Level);
				gProfile.DisableCheckpointReload();
			}

			PlayerOwner().Level.MissionManager.CacheGameProfile(gProfile);

			class'GameProfile'.Static.UnloadProfile( PlayerOwner().Level, gProfile, true );
		}
	}

	if (PlayerOwner().Level.Game.IsA('WargameSkirmish'))
		class'gbx_PopupMenuMPServer'.static.DoEndGame(Controller, true);
	else
		class'gbx_SPMissionFailed'.static.DoReload(PlayerOwner());

	C.CloseAll(false);

	return false;
}

defaultproperties
{
	QuestionType=SQT_CUSTOM
	PromptType=SPT_NONE

	ACaption="Heal then Reload"
	BCaption="Reload Checkpoint"
	StringAutoTextPrompt="War sometimes isn't fair, but a video game should be.  Would you like to heal your squad?"
}
