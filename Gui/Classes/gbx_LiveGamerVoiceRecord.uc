class gbx_LiveGamerVoiceRecord extends gbx_LiveGamerVoice;

var automated GUIButton			btnPlay;
var automated GUIButton			btnStop;
var automated GUIButton			btnRecord;
var automated GUIButton			btnSend;

var string 						FinishedCommand;
var string 						FinishedErr;

var float						RecordedSeconds;
var float						RecordPlayStartTime;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	InitExecution();

	Super.InitComponent(MyController, MyOwner);
	OnClose = VoiceRecordClosed;
	OnBButtonEvent = OnBButton;

	btnRecord.SetCaption(StrRecord);
	btnPlay.SetCaption(StrPlay);
	btnStop.SetCaption(StrStop);
	btnSend.SetCaption(StrSend);

	btnPlay.OnClick = OnPlay;
	btnStop.OnClick = OnStop;
	btnRecord.OnClick = OnRecord;
	btnSend.OnClick = OnSend;

	// manually set up the navigation links
	btnRecord.SetLinkOverrides(btnSend, btnSend, btnPlay, btnStop);
	btnStop.SetLinkOverrides(btnSend, btnSend, btnRecord, btnPlay);
	btnPlay.SetLinkOverrides(btnSend, btnSend, btnStop, btnRecord);
	btnSend.SetLinkOverrides(btnRecord, btnPlay, btnRecord, btnPlay);
	MapControls();

	RecordPlayStartTime = PlayerOwner().Level.UniversalTimeSeconds;
}

function SetUp(out gbx_LiveGamerList.Gamer G)
{
	Super.SetUp(G);

	SetTimer(0.1, true);
	EnableXHV(true);

	if (bHasCommunicator)
		GotoState('NoData');
	else
		GotoState('NoCommunicator');
}

function VoiceRecordClosed(optional bool bCancelled)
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
	else if (FocusedControl == btnRecord)
	{
		SetupAButton(StrRecord);
	}
	else if (FocusedControl == btnSend)
	{
		SetupAButton(StringDone);
	}
}

function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	return Super.SAB_OnXControllerEvent(Id, iCode);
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

function BackToNoData()
{
	if (!IsInState('NoData'))
	{
		GotoState('NoData');
	}
}

function OnDeleteMessage()
{
	Controller.PlayClickSound(EClickSound.CS_Click);
	BackToNoData();
}

function HandleCommunicatorLoss()
{
	Super.HandleCommunicatorLoss();
	GotoState('NoCommunicator');
}

function HandleCommunicatorFound()
{
	Super.HandleCommunicatorFound();
	BackToNoData();
}

function HandleLossErrors(int iLostController, bool bLostLive, bool bLostLink)
{
	if (iLostController != -2)
	{
		BackToNoData();
	}

	Super.HandleLossErrors(iLostController, bLostLive, bLostLink);
}

function bool OnPlay(GUIComponent Sender)	{return true;}
function bool OnStop(GUIComponent Sender)	{return true;}
function bool OnRecord(GUIComponent Sender) {return true;}
function bool OnSend(GUIComponent Sender)	{return true;}

function Timer()
{
	Super.Timer();
}

function bool ScreenOnDraw(Canvas C)
{
	DrawProgressBar(C, GetProgressTime() / MAX_RECORD_TIME);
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

state NoCommunicator
{
	function BeginState()
	{
		EnableDelete(false);

		btnRecord.EnableControl(false);
		btnPlay.EnableControl(false);
		btnStop.EnableControl(false);
		btnSend.EnableControl(false);

		RecordedSeconds = 0.0;
		RecordPlayStartTime = 0.0;

		SetupHelpButtons();
		SetRecordCaption();
	}
	function SetRecordCaption()
	{
		local string S;

		S = StrInsertCommunicator;
		ReplaceText(S, "<PORT>", String(GetControllerIndex() + 1));
		lblCaption.SetCaption( S );
	}
	function SetupHelpButtons()
	{
		SetupAButton();
		SetupBButton(StringCancel);
	}
	function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
	{
		switch(iCode)
		{
			case XC_PadUp:
			case XC_PadDown:
			case XC_PadLeft:
			case XC_PadRight:
				return true;
		}

		return Global.SAB_OnXControllerEvent(Id, iCode);
	}
}

state NoData
{
	function BeginState()
	{
		EnableDelete(false);

		btnRecord.EnableControl(true);
		btnPlay.EnableControl(false);
		btnStop.EnableControl(false);
		btnSend.EnableControl(false);

		btnRecord.SetFocus(None);

		RecordedSeconds = 0.0;
		RecordPlayStartTime = 0.0;

		SetupHelpButtons();
		SetRecordCaption();
	}

	function SetRecordCaption()
	{
		lblCaption.SetCaption( FormatCaptionString(StrCapNothingRecorded, 0) );
	}

	function SetupHelpButtons()
	{
		Global.SetupHelpButtons();
		SetupBButton(StringCancel);
	}

	function bool OnRecord(GUIComponent Sender)
	{
		GotoState('Recording');
		return true;
	}

	function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
	{
		switch(iCode)
		{
			case XC_PadUp:
			case XC_PadDown:
			case XC_PadLeft:
			case XC_PadRight:
				return true;
		}

		return Global.SAB_OnXControllerEvent(Id, iCode);
	}
}

state PreRecording
{
	function BeginState()
	{
		GotoState('Recording');
	}
}

state Recording
{
	function BeginState()
	{
		btnRecord.EnableControl(false);
		btnPlay.EnableControl(false);
		btnStop.EnableControl(true);
		btnSend.EnableControl(false);

		btnStop.SetFocus(None);

		SetupHelpButtons();
		SetRecordCaption();

		RecordedSeconds = 0.0;
		StoreStartTime();
		ConsoleCommand("XHV_START_RECORDING");
		EnableDelete(true);
	}

	function EndState()
	{
		RecordedSeconds = GetProgressTime();
		RecordPlayStartTime = 0.0;
		ConsoleCommand("XHV_STOP_RECORDING");
	}

	function SetupHelpButtons()
	{
		Global.SetupHelpButtons();
		SetupBButton(StringCancel);
	}

	function SetRecordCaption()
	{
		lblCaption.SetCaption( FormatCaptionString(StrCapRecording, GetProgressTime()) );
	}

	function Timer()
	{
		Global.Timer();

		if (TimeElapsed() > MAX_RECORD_TIME)
			OnStop(None);
		if (ConsoleCommand("XHV_IS_RECORDING") == "FALSE")
			OnStop(None);

		SetRecordCaption();
	}

	function bool OnStop(GUIComponent Sender)
	{
		GotoState('Recorded');
		return true;
	}
	function OnBButton()
	{
		OnStop(None);
	}
	function OnDeleteMessage()
	{
		ConsoleCommand("XHV_STOP_RECORDING");
		Global.OnDeleteMessage();
	}
	function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
	{
		switch(iCode)
		{
			case XC_PadUp:
			case XC_PadDown:
			case XC_PadLeft:
			case XC_PadRight:
				return true;
		}

		return Global.SAB_OnXControllerEvent(Id, iCode);
	}
}

state Recorded
{
	function BeginState()
	{
		btnRecord.EnableControl(true);
		btnPlay.EnableControl(true);
		btnStop.EnableControl(false);
		btnSend.EnableControl(true);

		btnPlay.SetFocus(None);

		SetupHelpButtons();
		SetRecordCaption();
		EnableDelete(true);
	}

	function SetupHelpButtons()
	{
		Global.SetupHelpButtons();
		SetupBButton(StringCancel);
	}

	function SetRecordCaption()
	{
		lblCaption.SetCaption( FormatCaptionString(StrCapRecorded, RecordedSeconds) );
	}

	function bool OnPlay(GUIComponent Sender)
	{
		GotoState('Playing');
		return true;
	}
	function bool OnSend(GUIComponent Sender)
	{
		if( "SUCCESS" != ConsoleCommand(FinishedCommand) )
		{
			Controller.LiveFunc.LiveErrorMessage(FinishedErr, true, "XONLINE_E_FRIENDS_LIST_ERROR");
			return true;
		}
		else
		{
			GotoState('Uploading');
			//BaseOnAButton();
			return true;
		}
	}
	function bool OnRecord(GUIComponent Sender)
	{
		GotoState('Recording');
		return true;
	}
}

state Playing
{
	function BeginState()
	{
		btnRecord.EnableControl(false);
		btnPlay.EnableControl(false);
		btnStop.EnableControl(true);
		btnSend.EnableControl(false);

		btnStop.SetFocus(None);

		SetupHelpButtons();
		SetRecordCaption();

		StoreStartTime();
		ConsoleCommand("XHV_START_PLAYBACK");
		EnableDelete(true);
	}

	function EndState()
	{
		RecordPlayStartTime = 0.0;
		ConsoleCommand("XHV_STOP_PLAYBACK");
	}

	function SetupHelpButtons()
	{
		Global.SetupHelpButtons();
		SetupBButton(StringCancel);
	}

	function SetRecordCaption()
	{
		lblCaption.SetCaption( FormatCaptionString(StrCapPlaying, GetProgressTime()) );
	}

	function Timer()
	{
		Global.Timer();

		if (TimeElapsed() > RecordedSeconds)
			OnStop(None);
		if (ConsoleCommand("XHV_IS_PLAYING") == "FALSE")
			OnStop(None);

		SetRecordCaption();
	}

	function bool OnStop(GUIComponent Sender)
	{
		GotoState('Recorded');
		return true;
	}
	function OnBButton()
	{
		OnStop(None);
	}
	function OnDeleteMessage()
	{
		ConsoleCommand("XHV_STOP_PLAYBACK");
		Global.OnDeleteMessage();
	}

	function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
	{
		switch(iCode)
		{
			case XC_PadUp:
			case XC_PadDown:
			case XC_PadLeft:
			case XC_PadRight:
				return true;
		}

		return Global.SAB_OnXControllerEvent(Id, iCode);
	}
}

state Uploading
{
	function BeginState()
	{
		EnableDelete(false);
		btnRecord.EnableControl(false);
		btnPlay.EnableControl(false);
		btnStop.EnableControl(false);
		btnSend.EnableControl(false);

		btnPlay.SetFocus(None);

		SetupHelpButtons();
		SetupAButton();
		SetupBButton();

		SetRecordCaption();
		SetTimer(0.1, true);
	}

	function Timer()
	{
		local string test;
		
		Global.Timer();
		test = ConsoleCommand("XLIVE FRIENDS USER=" $ PagePlayerIndex @ "PUMP_VOICE_UPLOAD");
		log("PUMP_VOICE_UPLOAD returned " $ test, 'MP');
		if (test != "SUCCESS")
		{
			if (test != "COMPLETE")
			{
				Controller.LiveFunc.LiveErrorMessage(FinishedErr, true, "XONLINE_E_FRIENDS_LIST_ERROR");
			}
			else
			{
				Controller.CloseMenu(false);
			}
		}
	}

	function HandleCommunicatorLoss();

	function SetupHelpButtons()
	{
		Global.SetupHelpButtons();
	}

	function SetRecordCaption()
	{
		lblCaption.SetCaption( FormatCaptionString(StrCapUploading, RecordedSeconds) );
	}

	function bool OnPlay(GUIComponent Sender)
	{
		return false;
	}
	function bool OnSend(GUIComponent Sender)
	{
		return false;
	}
	function bool OnRecord(GUIComponent Sender)
	{
		return false;
	}

	function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
	{
		switch(iCode)
		{
			case XC_PadUp:
			case XC_PadDown:
			case XC_PadLeft:
			case XC_PadRight:
				return true;
		}

		return Global.SAB_OnXControllerEvent(Id, iCode);
	}
}

defaultproperties
{
	ScreenTitle="Record Message"

	// the buttons
	Begin Object Class=GUIButton Name=cBtnRecord
		StyleName="TextButton"
		WinWidth=0.200000
		WinHeight=0.05000
		WinLeft=0.1500000
		WinTop=0.450000
		TabOrder=0
		bForceCaps=true
	End Object
	btnRecord=cBtnRecord
	Begin Object Class=GUIButton Name=cBtnStop
		StyleName="TextButton"
		WinWidth=0.200000
		WinHeight=0.05000
		WinLeft=0.4000000
		WinTop=0.450000
		TabOrder=0
		bForceCaps=true
	End Object
	btnStop=cBtnStop
	Begin Object Class=GUIButton Name=cBtnPlay
		StyleName="TextButton"
		WinWidth=0.200000
		WinHeight=0.05000
		WinLeft=0.65000000
		WinTop=0.450000
		TabOrder=0
		bForceCaps=true
	End Object
	btnPlay=cBtnPlay

	Begin Object Class=GUIButton Name=cBtnSend
		StyleName="TextButton"
		WinWidth=0.200000
		WinHeight=0.05000
		WinLeft=0.40000000
		WinTop=0.510000
		TabOrder=0
		bForceCaps=true
	End Object
	btnSend=cBtnSend

	StringInfoHeader="Message To :"
}
