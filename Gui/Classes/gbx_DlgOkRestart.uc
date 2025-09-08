class gbx_DlgOkRestart extends gbx_ScreenQuestion;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAnswer = MyAnswer;
}

function bool MyAnswer(string answer)
{
	return true;
}

defaultproperties
{
	QuestionType=SQT_OK
	PromptType=SPT_None
	StringAutoTextPrompt="Changes will not take effect until you restart the game."
}
