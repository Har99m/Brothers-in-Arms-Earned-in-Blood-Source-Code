class gbx_DlgServerPlayAlone extends gbx_ScreenQuestion;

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
	ScreenTitle="Attention"

	QuestionType=SQT_CONTINUE
	PromptType=SPT_None
	StringAutoTextPrompt="At least 2 players must be in the game and ready before it can begin."

	PagePlayerIndex=-3
}
