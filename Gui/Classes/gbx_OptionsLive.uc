class gbx_OptionsLive extends gbx_OptionsScreen;

var moSpinListControl				spnAppearOffline;
var moSpinListControl				spnVoiceThroughSpeaker;

var localized array<string>			StringListAppear;
var localized array<string>			StringListVoice;
var localized array<string>			StringListVoiceBanned;

var bool							bVoiceBanned;
var bool							bHasCommunicator;
var bool							bActiveAppearOffline;
var bool							bActiveVoiceThroughSpeaker;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	SetupXButton();

	spnAppearOffline = moSpinListControl(MyComponents[0]);
	spnAppearOffline.AddFromList(StringListAppear);
	
	spnVoiceThroughSpeaker = moSpinListControl(MyComponents[1]);

	if ( "TRUE" == ConsoleCommand( "XLIVE IS_VOICE_BANNED USER=" $ OptionsMenuPage.EditPlayerIndex ) )
	{
		bHasCommunicator = false;
		bVoiceBanned = true;

		spnVoiceThroughSpeaker.AddFromList(StringListVoiceBanned);
		spnVoiceThroughSpeaker.SetIndex(0);
		spnVoiceThroughSpeaker.OnChange = VoiceThroughSpeakerOnChange;
	}
	else
	{
		spnVoiceThroughSpeaker.AddFromList(StringListVoice);

		CommunicatorChanged( PlayerHasCommunicator(self, OptionsMenuPage.EditControllerIndex) );

		SetTimer(0.25, true);
	}	

	bActiveAppearOffline = bool( ConsoleCommand("XLIVE IS_CLOAKED" @OptionsMenuPage.EditPlayerIndex) );
	SetCurrentAppearOffline(bActiveAppearOffline);
}

function SetCurrentAppearOffline(bool bAppearOffline)
{
	GUILog("SetCurrentAppearOffline=" $String(bAppearOffline));
	if (bAppearOffline)
		spnAppearOffline.SetIndex(1);
	else
		spnAppearOffline.SetIndex(0);
}
function bool GetCurrentAppearOffline()
{
	return spnAppearOffline.GetIndex() == 1;
}

function SetCurrentVoiceThroughSpeaker(bool bVoiceThroughSpeaker)
{
	GUILog("SetCurrentVoiceThroughSpeaker=" $String(bVoiceThroughSpeaker));
	if (bVoiceThroughSpeaker)
		spnVoiceThroughSpeaker.SetIndex(1);
	else
		spnVoiceThroughSpeaker.SetIndex(0);
}
function bool GetCurrentVoiceThroughSpeaker()
{
	return spnVoiceThroughSpeaker.GetIndex() == 1;
}

function bool PageOptionsChanged()
{
	return (GetCurrentAppearOffline() != bActiveAppearOffline) || (bHasCommunicator && (GetCurrentVoiceThroughSpeaker() != bActiveVoiceThroughSpeaker));
}

function OnApply()
{
	if (GetCurrentAppearOffline())
		ConsoleCommand("XLIVE SET_CLOAKED" @OptionsMenuPage.EditPlayerIndex @ "1");
	else
		ConsoleCommand("XLIVE SET_CLOAKED" @OptionsMenuPage.EditPlayerIndex @ "0");

	if (bHasCommunicator)
	{
		if (GetCurrentVoiceThroughSpeaker())
			ConsoleCommand("VOICE_SET_TO_SPEAKER" @OptionsMenuPage.EditControllerIndex @ "1");
		else
			ConsoleCommand("VOICE_SET_TO_SPEAKER" @OptionsMenuPage.EditControllerIndex @ "0");
	}

	BaseOnAButton();
}

function VoiceThroughSpeakerOnChange(GUIComponent Sender)
{
	if ( "TRUE" == ConsoleCommand( "XLIVE IS_VOICE_BANNED USER=" $ OptionsMenuPage.EditPlayerIndex ) )
	{
		LaunchQuestionDialog(Controller, Controller.LiveFunc.LocalizedError("VOICE_BANNED_FEATURE_UNAVAILABLE"), "OK NONE" );
	}
}

function CommunicatorChanged(bool bHasComm)
{
	if (bVoiceBanned)
		return;

	bHasCommunicator = bHasComm;

	if (bHasCommunicator)
	{
		bActiveVoiceThroughSpeaker = int( ConsoleCommand("VOICE_GET_TO_SPEAKER" @OptionsMenuPage.EditControllerIndex) ) == 1;
		spnVoiceThroughSpeaker.EnableControl(true);
	}
	else
	{
		bActiveVoiceThroughSpeaker = true;
		spnVoiceThroughSpeaker.EnableControl(false);
	}

	SetCurrentVoiceThroughSpeaker(bActiveVoiceThroughSpeaker);
}

event Timer()
{
	local bool hasComm;
	
	if (!bVoiceBanned)
	{
		hasComm = PlayerHasCommunicator(self, OptionsMenuPage.EditControllerIndex);

		if (hasComm != bHasCommunicator)
			CommunicatorChanged( hasComm );
	}
}

static function bool PlayerHasCommunicator(GUIPage caller, int index)
{
	return int( caller.ConsoleCommand("VOICE_IS_COMMUNICATOR_CONNECTED" @index) ) == 1;
}

static function bool ShouldEnableMenu(GUIPage caller, int inPlayerIndex)
{
	if (!caller.Controller.bIsConsole)
		return false;
	
	if (inPlayerIndex == -1)
		return false;

	// must be signed in and not a guest to use this screen.
	if (!caller.Controller.LiveFunc.IsSignedIn(inPlayerIndex) || caller.Controller.LiveFunc.IsGuest(inPlayerIndex))
		return false;

	return true;
}

defaultproperties
{
	ScreenTitle="Xbox Live Options"

	MyComponents(0)=cSpinMenuOption
	MyComponents(1)=cSpinMenuOption

	MyCaptions(0)="Appear"
	MyCaptions(1)="Voice Playback"

	StringListAppear=("Online","Offline")
	StringListVoice=("Xbox Communicator","Speakers")
	StringListVoiceBanned=("Xbox Communicator")

	bVoiceBanned=false
}
