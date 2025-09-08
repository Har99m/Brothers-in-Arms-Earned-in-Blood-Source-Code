class gbx_LiveDlgUserHasMessage extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAnswer = MyAnswer;

	SetTextPrompt(Localize( "Errors", "XONLINE_S_LOGON_USER_HAS_MESSAGE", "XboxLive" ));
}

function bool MyAnswer(string answer)
{
	if (answer ~= "A")
	{
		Controller.OpenMenu("GUI.gbx_LiveDashboardConfirm","XLD_LAUNCH_DASHBOARD_ACCOUNT_MANAGEMENT");
		return false;
	}

	return true;
}

defaultproperties
{
    ScreenTitle="Message Waiting"

	ACaption="Read Now"
	BCaption="Read Later"

	QuestionType=SQT_CUSTOM
	PromptType=SPT_None
}
