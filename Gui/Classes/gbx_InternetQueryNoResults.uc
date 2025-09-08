class gbx_InternetQueryNoResults extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAnswer = QueryNoResultsAnswer;
}

function bool QueryNoResultsAnswer(string answer)
{
	if (answer == "YES")
	{
		Controller.ReplaceMenu("GUI.gbx_InternetCreateMatch", LParam1);
		return false;
	}

	return true;
}

defaultproperties
{
	ScreenTitle="No Matches Found"
	StringAutoTextPrompt="Would you like to create a new match?"
	QuestionType=SQT_YESNO
	PromptType=SPT_None
}
