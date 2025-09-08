class gbx_LiveGamerFeedbackSent extends gbx_ScreenQuestion;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = InternalOnAButton;
}

function InternalOnAButton()
{
	local GUIController c;
	c = Controller;

	SQ_OnAButton();
	c.CloseMenu(false);
}

defaultproperties
{
	PagePlayerIndex=-3
	ScreenTitle="FEEDBACK SENT"
	StringAutoTextPrompt="Your feedback has been sent."

	QuestionType=SQT_OK
	PromptType=SPT_None
}
