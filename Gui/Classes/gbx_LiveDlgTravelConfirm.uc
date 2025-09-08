class gbx_LiveDlgTravelConfirm extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	/* TODO
    if( PC.IsSharingScreen() )
        Question.Text = Question.Text @ class'MenuStart'.default.StringGuestWillGoToo;

    Question.Text = Caps( Question.Text );
	*/

	// TODO: UC version also did some timer thing to verify the current gamer...
}

defaultproperties
{
	QuestionType=SQT_YESNO
	PromptType=SPT_AREYOUSURE_PROGRESS
	StringAutoTextPrompt="You are about to leave the current game to join your friend in an Xbox Live session."

	PagePlayerIndex=-3
}
