class gbx_LiveFeedbackScreen extends gbx_LiveGamerScreen;

var String						FeedbackCommand;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = InternalOnAButton;

	MapControls();
	FocusFirst(none);
}

// just want to eat the default behavior
function InternalOnAButton();

function bool ConfirmAnswer(string answer)
{
	if (answer == "YES")
	{
		Controller.PlayClickSound(EClickSound.CS_Click);

		DoSendFeedback();	
		return false;
	}

	FeedbackCommand = "";
	return true;
}

function bool DoSendFeedback()
{
	if ("SUCCESS" != ConsoleCommand( FeedbackCommand ))
	{
		Controller.LiveFunc.LiveErrorMessage("PLAYER_SEND_FEEDBACK_FAILED", true);
		return false;
	}
	else
	{
		Controller.ReplaceMenu("GUI.gbx_LiveGamerFeedbackSent");
		return true;
	}
}

function OpenFeedbackConfirm(String FeedbackText)
{
	local gbx_LiveGamerFeedbackConfirm dlg;

	Controller.OpenMenu("GUI.gbx_LiveGamerFeedbackConfirm");

	dlg = gbx_LiveGamerFeedbackConfirm(Controller.ActivePage);
	if (dlg == None)
	{
		GUILog("##### OpenFeedbackConfirm failed to open the feedback confirm dialog #####");
		return;
	}

	dlg.OnAnswer = ConfirmAnswer;
	dlg.SetUp(CurrentGamer, FeedbackText);
}

function HandleFeedback(string FeedbackEnum, optional string ConfirmCaption)
{
	FeedbackCommand = "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "PLAYER FEEDBACK" @ FeedbackEnum @ "GAMERTAG=\"" $ CurrentGamer.Gamertag $ "\"";
	GUILog("HandleFeedback:"@FeedbackCommand);

	if (ConfirmCaption != "")
	{
		OpenFeedbackConfirm( ConfirmCaption );
	}
	else
	{
		DoSendFeedback();
	}
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveGamerFeedbackSent");
	C.PreloadMenu("GUI.gbx_LiveGamerFeedbackConfirm");
}

defaultproperties
{
	PagePlayerIndex=-3
	ScreenTitle="Send Feedback"
	LayoutPivotPoint=0.525
	LayoutSpacing=0.005
	LayoutPivotStyle=LA_Center

	Begin Object Class=GUIButton Name=cFeedbackButton
		StyleName="MenuOptionCaption"
		WinWidth=0.800000
		WinHeight=0.04500
		WinLeft=0.100000
		WinTop=0.250000
		TabOrder=0
		bForceCaps=true
	End Object
	Begin Object Class=GUILabel Name=cFeedbackHeader
		TextAlign=TXTA_Center
		StyleName="SquareButton"
		WinWidth=0.800000
		WinHeight=0.055000
		WinLeft=0.100000
		WinTop=0.250000
		bNeverFocus=true
		bTabStop=false
		bAcceptsInput=false
		bTransparent=false
		bForceCaps=true
	End Object

	StringInfoHeader="Feedback For :"

	ACaption="Choose"
	BCaption="Cancel"
}
