class gbx_LiveDlgJoinServerFull extends gbx_ScreenQuestion;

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
	QuestionType=SQT_CONTINUE
	PromptType=SPT_None
	StringAutoTextPrompt="The game does not have enough openings. Press ENTER to continue."	// DO NOT MERGE INTO XBOX

	PagePlayerIndex=-3
}
