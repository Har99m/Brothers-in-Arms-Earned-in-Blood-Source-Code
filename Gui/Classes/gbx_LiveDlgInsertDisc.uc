class gbx_LiveDlgInsertDisc extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);

    ReplaceText( lblTextPrompt.Caption, "<GAME>", Param1 );
}

defaultproperties
{
    ScreenTitle="Game Disc Required"

	QuestionType=SQT_BACK
	PromptType=SPT_None
	StringAutoTextPrompt="Please insert game disc for|<GAME>"

	PagePlayerIndex=-3
}
