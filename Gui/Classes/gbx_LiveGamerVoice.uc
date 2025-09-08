class gbx_LiveGamerVoice extends gbx_LiveGamerScreen;

var automated GUILabel			lblCaption;
var automated GUILabel			lblProgressBack;

var bool						bHasCommunicator;
var bool						bSkipCommunicatorCheck;		// ugly hack to skip the next communicator check after changing XHV_ENABLE

const MAX_RECORD_TIME = 15.0;	// same as XHV_MAX_VOICEMAIL_DURATION_MS

var localized string			StrPlay;
var localized string			StrStop;
var localized string			StrRecord;
var localized string			StrSend;
var localized string			StrDeleteMessage;
var localized string			StrCapNothingRecorded;
var localized string			StrCapNoMessage;
var localized string			StrCapMessageRtrieved;
var localized string			StrCapRecording;
var localized string			StrCapPlaying;
var localized string			StrCapRecorded;
var localized string			StrCapUploading;
var localized string			StrCapDownloading;
var localized string			StrInsertCommunicator;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnXButtonEvent = OnDeleteMessage;
	EnableDelete(false);
}

function SetUp(out gbx_LiveGamerList.Gamer G)
{
	Super.SetUp(G);

	bHasCommunicator = int(ConsoleCommand("VOICE_IS_COMMUNICATOR_CONNECTED " $GetControllerIndex())) != 0;	
}

function EnableDelete(bool bEnable)
{
	if (bEnable)
		SetupXButton(StrDeleteMessage);
	else
		SetupXButton();
}

function EnableXHV(bool bEnable)
{
	if (bEnable)
	{
		ConsoleCommand("XHV_ENABLE " $ GetControllerIndex());
		bSkipCommunicatorCheck = true;
	}
	else
	{
		ConsoleCommand("XHV_DISABLE");
	}
}

function OnDeleteMessage();

function string FormatCaptionString(string base, float time)
{
	ReplaceText( base, "<TIME>", String(int(time + 0.5)) );
	return base;
}

function bool ScreenOnDraw(Canvas C)
{
	// blah, skip the menulayoutscreen
	return Super(gbx_ScreenABXY).ScreenOnDraw(C);
}

function DrawProgressBar(Canvas C, float fraction)
{
	local float L, T, R;

	// background
	C.DrawColor = Controller.BackgroundBoxColor;
	lblProgressBack.DrawComponentBackground(C);

	// empty channel
	L = lblProgressBack.HorizontalOffset(0.05);
	R = lblProgressBack.HorizontalOffset(0.95);
	T = lblProgressBack.VerticalOffset(0.5);
	C.SetDrawColor(0, 0, 0, 255);
	DrawBackground(C, L, T, R-L, 0, 0.0, 3.0);

	// the bar
	if (fraction > 0.0)
	{
		R = lblProgressBack.HorizontalOffset(0.05 + 0.9 * fraction);

		C.DrawColor = Controller.RedLineColor;
		DrawBackground(C, L, T, R-L, 0, 0.0, 3.0);
	}
}

function HandleCommunicatorLoss()
{
	GUILog("HandleCommunicatorLoss");
	bHasCommunicator = false;
}

function HandleCommunicatorFound()
{
	GUILog("HandleCommunicatorFound");
	bHasCommunicator = true;
}

function HandleLossErrors(int iLostController, bool bLostLive, bool bLostLink)
{
	if (bHasCommunicator && (iLostController == GetControllerIndex()))
	{
		HandleCommunicatorLoss();
	}
}

function Timer()
{
	if (bHasCommunicator && !bSkipCommunicatorCheck)
	{
		if (int(ConsoleCommand("VOICE_IS_COMMUNICATOR_CONNECTED " $GetControllerIndex())) == 0)
		{
			HandleCommunicatorLoss();
		}
	}
	else
	{
		if (int(ConsoleCommand("VOICE_IS_COMMUNICATOR_CONNECTED " $GetControllerIndex())) != 0)
		{
			HandleCommunicatorFound();
		}
	}

	bSkipCommunicatorCheck = false;
}

defaultproperties
{
	PagePlayerIndex=-3

	StrPlay="Play"
	StrStop="Stop"
	StrRecord="Record"
	StrSend="Send"
	StrDeleteMessage="Delete Message"
	StrCapNothingRecorded="Nothing Recorded"
	StrCapNoMessage="Press Play to Retrieve Message ..."
	StrCapMessageRtrieved="Message Retrieved"
	StrCapRecording="Recording (<TIME>s) ..."
	StrCapPlaying="Playing (<TIME>s) ..."
	StrCapRecorded="Recorded (<TIME>s)"
	StrCapUploading="Uploading Message ..."
	StrCapDownloading="Retrieving Message ..."
	StrInsertCommunicator="Insert headset to port <PORT>"

	// recording caption
	Begin Object Class=GUILabel Name=clblCaption
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Left
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bTransparent=true
		bDrawToFit=true
		WinWidth=0.700000
		WinHeight=0.050000
		WinLeft=0.15000
		WinTop=0.3400000
	End Object
	lblCaption=clblCaption

	// simple, empty label to contain the progress bar thingy
	Begin Object Class=GUILabel Name=clblProgressBack
		StyleName="MenuOptionLabel"
		TextAlign=TXTA_Left
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bTransparent=true
		WinWidth=0.700000
		WinHeight=0.050000
		WinLeft=0.15000
		WinTop=0.3900000
	End Object
	lblProgressBack=clblProgressBack
}
