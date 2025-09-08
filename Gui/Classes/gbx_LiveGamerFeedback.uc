class gbx_LiveGamerFeedback extends gbx_LiveFeedbackScreen;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
	// GOOD ATTITUDE
	case 1:
		HandleFeedback("XONLINE_FEEDBACK_POS_ATTITUDE");
		return true;

	// GREAT SESSION
	case 2:
		HandleFeedback("XONLINE_FEEDBACK_POS_SESSION");
		return true;

	// BAD NAME
	case 4:
		HandleFeedback("XONLINE_FEEDBACK_NEG_NICKNAME", MyCaptions[button]);
		return true;

	// POOR GAMEPLAY OR CHEATING
	case 5:
		HandleFeedback("XONLINE_FEEDBACK_NEG_GAMEPLAY", MyCaptions[button]);
		return true;

	// SPAMMING OR SCREAMING
	case 6:
		HandleFeedback("XONLINE_FEEDBACK_NEG_SCREAMING", MyCaptions[button]);
		return true;

	// THREATS OR HARASSMENT
	case 7:
		HandleFeedback("XONLINE_FEEDBACK_NEG_HARASSMENT", MyCaptions[button]);
		return true;

	// CURSING OR LEWDNESS
	case 8:
		HandleFeedback("XONLINE_FEEDBACK_NEG_LEWDNESS", MyCaptions[button]);
		return true;
	}

	return false;
}

defaultproperties
{
	MyComponents(0)=cFeedbackHeader
	MyComponents(1)=cFeedbackButton
	MyComponents(2)=cFeedbackButton
	MyComponents(3)=cFeedbackHeader
	MyComponents(4)=cFeedbackButton
	MyComponents(5)=cFeedbackButton
	MyComponents(6)=cFeedbackButton
	MyComponents(7)=cFeedbackButton
	MyComponents(8)=cFeedbackButton

	MyCaptions(0)="Feedback"
	MyCaptions(1)="Good Attitude"
	MyCaptions(2)="Great Session"
	MyCaptions(3)="Complaints"
	MyCaptions(4)="Bad Name"
	MyCaptions(5)="Cheating"
	MyCaptions(6)="Screaming"
	MyCaptions(7)="Threats or Harassment"
	MyCaptions(8)="Cursing or Lewdness"
}
