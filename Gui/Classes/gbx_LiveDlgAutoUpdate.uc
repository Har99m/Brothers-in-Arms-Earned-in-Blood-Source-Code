class gbx_LiveDlgAutoUpdate extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = InternalOnAButton;
}

function InternalOnAButton()
{
	ConsoleCommand("XLIVE PERSIST");
    ConsoleCommand("XLIVE UPDATE_TITLE");

	SQ_OnAButton();
}

defaultproperties
{
	QuestionType=SQT_Custom
	PromptType=SPT_None
	StringAutoTextPrompt="A required update is available for the Xbox Live service. Press A to update or B to cancel. You cannot connect to Xbox Live until the update is installed."
	ACaption="Update Now"
	BCaption="Cancel"

	PagePlayerIndex=-3
}
