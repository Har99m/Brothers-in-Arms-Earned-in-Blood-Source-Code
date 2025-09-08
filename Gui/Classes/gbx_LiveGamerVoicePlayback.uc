class gbx_LiveGamerVoicePlayback extends gbx_LiveGamerVoice;

// start command is in LParam1

var automated GUIButton			btnPlay;
var automated GUIButton			btnStop;

var bool						bPlayedMessage;
var float						RecordPlayStartTime;

var localized string			StringErrorDownload;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	InitExecution();

	Super.InitComponent(MyController, MyOwner);
	OnClose = VoicePlaybackClosed;
	OnBButtonEvent = OnBButton;
	OnYButtonEvent = OnFeedback;

	btnPlay.SetCaption(StrPlay);
	btnStop.SetCaption(StrStop);

	btnPlay.OnClick = OnPlay;
	btnStop.OnClick = OnStop;

	RecordPlayStartTime = PlayerOwner().Level.UniversalTimeSeconds;
	SetTimer(0.1, true);
	GotoState('NoData');
}

function VoicePlaybackClosed(optional bool bCancelled)
{
	EnableXHV(false);
}

function SetupHelpButtons()
{
	if (FocusedControl == btnPlay)
	{
		SetupAButton(StrPlay);
	}
	else if (FocusedControl == btnStop)
	{
		SetupAButton(StrStop);
	}
}

event SetFocus(GUIComponent Who)
{
	Super.SetFocus(Who);
	SetupHelpButtons();
}

function OnBButton()
{
	BaseOnBButton();
}

function bool OnPlay(GUIComponent Sender)	{return true;}
function bool OnStop(GUIComponent Sender)	{return true;}
function bool OnGet(GUIComponent Sender)	{return true;}

function Timer()
{
	Super.Timer();
}

function bool ScreenOnDraw(Canvas C)
{
	return Super.ScreenOnDraw(C);
}

function StoreStartTime()
{
	RecordPlayStartTime = PlayerOwner().Level.UniversalTimeSeconds;
}
function float TimeElapsed()
{
	if (RecordPlayStartTime > 0.0)
		return PlayerOwner().Level.UniversalTimeSeconds - RecordPlayStartTime;
	else
		return 0.0;
}

function SetRecordCaption();
function float GetProgressTime()
{
	return FClamp(TimeElapsed(), 0, MAX_RECORD_TIME);
}

function OnFeedback()
{
	local gbx_LiveVoicePlaybackOptions dlg;

	Controller.PlayClickSound(EClickSound.CS_Click);
	Controller.OpenMenu("GUI.gbx_LiveVoicePlaybackOptions");

	dlg = gbx_LiveVoicePlaybackOptions(Controller.ActivePage);
	dlg.PagePlayerIndex = PagePlayerIndex;
	dlg.SetUp(CurrentGamer);
}

state NoData
{
	function BeginState()
	{
		btnPlay.EnableControl(true);
		btnStop.EnableControl(false);

		RecordPlayStartTime = 0.0;

		SetupHelpButtons();
		SetRecordCaption();
	}

	function SetRecordCaption()
	{
		lblCaption.SetCaption( StrCapNoMessage );
	}

	function bool ScreenOnDraw(Canvas C)
	{
		DrawProgressBar(C, 0);
		return Global.ScreenOnDraw(C);
	}

	function SetupHelpButtons()
	{
		Global.SetupHelpButtons();
		SetupBButton(StringBack);
		SetupXButton();
	}

	function bool OnPlay(GUIComponent Sender)
	{
		GotoState('Downloading');
		return true;
	}
}

state Downloading
{
	function BeginState()
	{
		btnPlay.EnableControl(false);
		btnStop.EnableControl(false);

		SetupHelpButtons();
		SetRecordCaption();

		EnableXHV(true);
		if ( !("SUCCESS" ~= ConsoleCommand( LParam1 )) )
		{
			DownloadError();
		}
	}

	function SetRecordCaption()
	{
		lblCaption.SetCaption( StrCapDownloading );
	}

	function bool ScreenOnDraw(Canvas C)
	{
		DrawProgressBar(C, 0);
		return Global.ScreenOnDraw(C);
	}

	function SetupHelpButtons()
	{
		SetupBButton();
		SetupAButton();
		SetupXButton();
	}

	function Timer()
	{
		local string test;
		
		Global.Timer();
		test = ConsoleCommand("XLIVE FRIENDS USER=" $ PagePlayerIndex @ "PUMP_VOICE_DOWNLOAD");
		if (test ~= "COMPLETE")
		{
			test = ConsoleCommand( "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "SEND_VOICE_DOWNLOAD_TO_XHV");
			if (test ~= "SUCCESS")
			{
				GotoState('GotMessage');
			}
			else
			{
				DownloadError();
			}
		}
		else if (test ~= "FAILURE")
		{
			DownloadError();
		}
	}

	function DownloadError()
	{
		LaunchErrorDialog(Controller, StringErrorDownload, "OK NONE");
		GotoState('NoData');
	}
}

state GotMessage
{
	function BeginState()
	{
		btnPlay.EnableControl(true);
		btnStop.EnableControl(false);

		btnPlay.SetFocus(None);

		SetupHelpButtons();
		SetRecordCaption();

		if (!bPlayedMessage && (Controller.ActivePage == self))
			OnPlay(None);
	}

	function SetRecordCaption()
	{
		lblCaption.SetCaption( StrCapMessageRtrieved );
	}

	function bool ScreenOnDraw(Canvas C)
	{
		DrawProgressBar(C, 0);
		return Global.ScreenOnDraw(C);
	}

	function SetupHelpButtons()
	{
		Global.SetupHelpButtons();
		SetupBButton(StringBack);
		SetupXButton();
	}

	function bool OnPlay(GUIComponent Sender)
	{
		GotoState('Playing');
		return true;
	}
}

state Playing
{
	function BeginState()
	{
		btnPlay.EnableControl(false);
		btnStop.EnableControl(true);

		btnStop.SetFocus(None);

		SetupHelpButtons();
		SetRecordCaption();

		StoreStartTime();
		ConsoleCommand("XHV_START_PLAYBACK");
	}

	function EndState()
	{
		RecordPlayStartTime = 0.0;
		ConsoleCommand("XHV_STOP_PLAYBACK");
		bPlayedMessage = true;
	}

	function SetupHelpButtons()
	{
		Global.SetupHelpButtons();
		SetupBButton(StringCancel);
		SetupXButton();
	}

	function SetRecordCaption()
	{
		lblCaption.SetCaption( FormatCaptionString(StrCapPlaying, GetProgressTime()) );
	}

	function bool ScreenOnDraw(Canvas C)
	{
		DrawProgressBar(C, GetProgressTime() / MAX_RECORD_TIME);
		return Global.ScreenOnDraw(C);
	}

	function Timer()
	{
		Global.Timer();

		if (ConsoleCommand("XHV_IS_PLAYING") == "FALSE")
		{
			GUILog("Playback complete");
			OnStop(None);
		}

		SetRecordCaption();
	}

	function HandleLossErrors(int iLostController, bool bLostLive, bool bLostLink)
	{
		if (iLostController != -2)
		{
			OnStop(None);
		}

		Global.HandleLossErrors(iLostController, bLostLive, bLostLink);
	}
	function bool OnStop(GUIComponent Sender)
	{
		GotoState('GotMessage');
		return true;
	}
	function OnBButton()
	{
		Controller.PlayClickSound(EClickSound.CS_Change);
		OnStop(None);
	}
	function OnFeedback()
	{
		OnStop(None);
		Global.OnFeedback();
	}
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveVoicePlaybackOptions");
}

defaultproperties
{
	ScreenTitle="Play Message"
	YCaption="Message Options"

	// the buttons
	Begin Object Class=GUIButton Name=cBtnPlay
		StyleName="TextButton"
		WinWidth=0.200000
		WinHeight=0.05000
		WinLeft=0.4000000
		WinTop=0.450000
		TabOrder=0
		bForceCaps=true
	End Object
	btnPlay=cBtnPlay
	Begin Object Class=GUIButton Name=cBtnStop
		StyleName="TextButton"
		WinWidth=0.200000
		WinHeight=0.05000
		WinLeft=0.65000000
		WinTop=0.450000
		TabOrder=0
		bForceCaps=true
	End Object
	btnStop=cBtnStop

	StringErrorDownload="An error occurred while downloading the voice message."
	StringInfoHeader="Message From :"
}
