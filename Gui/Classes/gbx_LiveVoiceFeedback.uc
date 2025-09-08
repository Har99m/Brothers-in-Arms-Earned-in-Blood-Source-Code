class gbx_LiveVoiceFeedback extends gbx_LiveFeedbackScreen;

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
	// Offensive Message
	case 1:
		HandleFeedback("XONLINE_FEEDBACK_NEG_MESSAGE_INAPPROPRIATE", MyCaptions[button]);
		return true;

	// Spam Message
	case 2:
		HandleFeedback("XONLINE_FEEDBACK_NEG_MESSAGE_SPAM", MyCaptions[button]);
		return true;
	}

	return false;
}

defaultproperties
{
	MyComponents(0)=cFeedbackHeader
	MyComponents(1)=cBtnOption
//	MyComponents(2)=cBtnOption

	MyCaptions(0)="Complaints"
	MyCaptions(1)="Offensive Message"
//	MyCaptions(2)="Spam Message"
}
