class gbx_LiveDlgContentDownload extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = InternalOnAButton;
}

function InternalOnAButton()
{
//    GUITODO: ConsoleCommand("XLIVE PERSIST");
    ConsoleCommand("XLIVE CONTENT_DOWNLOAD");

	SQ_OnAButton();
}

defaultproperties
{
	QuestionType=SQT_YESNO
	PromptType=SPT_None
	StringAutoTextPrompt="There is new content available for Brothers in Arms.  The content is dowloaded to your Xbox Hard Disk and is accessible through the menu.  Would you like to see what new content is available to download?"

	PagePlayerIndex=-3
}
