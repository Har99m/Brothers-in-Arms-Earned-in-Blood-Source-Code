class gbx_OptionsAudioPC extends gbx_OptionsScreen;

var int								iCurrentMasterVol;
var int								iCurrentAudioMode;
var bool							bCurrentSystemDriver;
var bool							bCurrentReverseStereo;
var bool							bStreamingAudio;


var localized array<string>			StringListVolume;
var localized array<string>			StringListAudioMode;


const OPTION_VOL_MASTER		= 0;
const OPTION_AUDIO_MODE		= 1;
const OPTION_SYSTEM_DRIVER	= 2;
const OPTION_REVERSE_STEREO	= 3;
const OPTION_STREAMING_AUDIO = 4;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	moSpinListControl(MyComponents[OPTION_VOL_MASTER]).AddFromList(StringListVolume);
	moSpinListControl(MyComponents[OPTION_AUDIO_MODE]).AddFromList(StringListAudioMode);
	moSpinListControl(MyComponents[OPTION_SYSTEM_DRIVER]).AddFromList(StringListNoYes);	
	moSpinListControl(MyComponents[OPTION_REVERSE_STEREO]).AddFromList(StringListNoYes);	
	moSpinListControl(MyComponents[OPTION_STREAMING_AUDIO]).AddFromList(StringListNoYes);	

	MyComponents[OPTION_VOL_MASTER].Hide();
	DoComponentLayout();
}

function PageOptionsInit()
{
	iCurrentMasterVol = OptionsMenuPagePC.EditPlayerController.iMasterVolume;
	iCurrentAudioMode = OptionsMenuPagePC.EditPlayerController.iAudioMode;
	bCurrentSystemDriver = OptionsMenuPagePC.EditPlayerController.bSystemDriver;
	bCurrentReverseStereo = OptionsMenuPagePC.EditPlayerController.bReverseStereo;
	bStreamingAudio = OptionsMenuPagePC.EditPlayerController.bStreamingAudio;
	
	SetIntOption(OPTION_VOL_MASTER, iCurrentMasterVol);
	SetIntOption(OPTION_AUDIO_MODE, iCurrentAudioMode);
	SetNoYesOption(OPTION_SYSTEM_DRIVER, bCurrentSystemDriver);
	SetNoYesOption(OPTION_REVERSE_STEREO, bCurrentReverseStereo);
	SetNoYesOption(OPTION_STREAMING_AUDIO, bStreamingAudio);
}

function bool PageOptionsChanged()
{
	return IntOptionChanged(OPTION_AUDIO_MODE, iCurrentAudioMode) ||
		   NoYesOptionChanged(OPTION_SYSTEM_DRIVER, bCurrentSystemDriver) ||
		   NoYesOptionChanged(OPTION_REVERSE_STEREO, bCurrentReverseStereo) ||
		   NOYesOptionChanged(OPTION_STREAMING_AUDIO, bStreamingAudio);
}

function OnComponentChanged(int button, GUIComponent Sender)
{
	Super.OnComponentChanged(button, Sender);

	switch(button)
	{
	//case OPTION_VOL_MASTER:
	//	ConsoleCommand("SetMasterVolume" @GetIntOption(OPTION_VOL_MASTER));
	//	break;
	
	case OPTION_AUDIO_MODE:
		ConsoleCommand("SetAudioMode" @moSpinListControl(MyComponents[OPTION_AUDIO_MODE]).GetIndex());
		break;
			
	case OPTION_SYSTEM_DRIVER:
		ConsoleCommand("SetSystemDriver" @moSpinListControl(MyComponents[OPTION_SYSTEM_DRIVER]).GetIndex());
		break;

	case OPTION_REVERSE_STEREO:
		ConsoleCommand("SetReverseStereo" @moSpinListControl(MyComponents[OPTION_REVERSE_STEREO]).GetIndex());
		break;

	case OPTION_STREAMING_AUDIO:
		ConsoleCommand("SetStreamingAudio" @moSpinListControl(MyComponents[OPTION_STREAMING_AUDIO]).GetIndex());
		break;

	}
}

function PageOptionsSave()
{
	local bool bRestartAudioSystem;

	bRestartAudioSystem = false;

	//if (IntOptionChanged(OPTION_VOL_MASTER, iCurrentMasterVol))
	//{
	//	OptionsMenuPagePC.EditPlayerController.iMasterVolume = GetIntOption(OPTION_VOL_MASTER);
	//	ConsoleCommand("SetMasterVolume" @OptionsMenuPagePC.EditPlayerController.iMasterVolume);
	//}

	if (IntOptionChanged(OPTION_AUDIO_MODE, iCurrentAudioMode))
	{
		OptionsMenuPagePC.EditPlayerController.iAudioMode = GetIntOption(OPTION_AUDIO_MODE);
		ConsoleCommand("SetAudioMode" @moSpinListControl(MyComponents[OPTION_AUDIO_MODE]).GetIndex());
		
		Controller.ReplaceMenu("GUI.gbx_DlgOkRestart" );	//NAC: Replace this menu with the menu that tells them that effects won't change until user restarts
	}

	if (NoYesOptionChanged(OPTION_SYSTEM_DRIVER, bCurrentSystemDriver))
	{
		OptionsMenuPagePC.EditPlayerController.bSystemDriver = GetNoYesOption(OPTION_SYSTEM_DRIVER);
		ConsoleCommand("SetSystemDriver" @moSpinListControl(MyComponents[OPTION_SYSTEM_DRIVER]).GetIndex());
		
		Controller.ReplaceMenu("GUI.gbx_DlgOkRestart" );	//NAC: Replace this menu with the menu that tells them that effects won't change until user restarts
	}
	
	if (NoYesOptionChanged(OPTION_REVERSE_STEREO, bCurrentReverseStereo))
	{
		OptionsMenuPagePC.EditPlayerController.bReverseStereo = GetNoYesOption(OPTION_REVERSE_STEREO);
		ConsoleCommand("SetReverseStereo" @moSpinListControl(MyComponents[OPTION_REVERSE_STEREO]).GetIndex());
	}

	if (NoYesOptionChanged(OPTION_STREAMING_AUDIO, bStreamingAudio))
	{
		OptionsMenuPagePC.EditPlayerController.bStreamingAudio = GetNoYesOption(OPTION_STREAMING_AUDIO);
		ConsoleCommand("SetStreamingAudio" @moSpinListControl(MyComponents[OPTION_STREAMING_AUDIO]).GetIndex());

		Controller.ReplaceMenu("GUI.gbx_DlgOkRestart" );	//NAC: Replace this menu with the menu that tells them that effects won't change until user restarts
	}

	//  PSV: 4/1/2005 No more lame prompting to restart game, let's tear down and recreate the audio engine instead.
	/*if ( bRestartAudioSystem )
	{
		// Stop music.
		log( self$ " Audio system needs to be restarted.  Stopping Music...", 'DevSound' );
		Controller.StopMusic();
		
		log( self$ " Audio system needs to be restarted.  Rebooting sound system...", 'DevSound' );
		PlayerOwner().ConsoleCommand("SOUND_REBOOT");
		
		// Restart music.
		log( self$ " Audio system needs to be restarted.  Restarting Music...", 'DevSound' );
		Controller.StartMusic();
	}*/
}

function PageOptionsCancel()
{

	//if (IntOptionChanged(OPTION_VOL_MASTER, iCurrentMasterVol))
	//{
	//	ConsoleCommand("SetMasterVolume" @iCurrentMasterVol);
	//}

	if (IntOptionChanged(OPTION_AUDIO_MODE, iCurrentAudioMode))
	{
		ConsoleCommand("SetAudioMode" @iCurrentAudioMode);
	}

	if (NoYesOptionChanged(OPTION_SYSTEM_DRIVER, bCurrentSystemDriver))
	{
		if (bCurrentSystemDriver)
			ConsoleCommand("SetSystemDriver 1");
		else
			ConsoleCommand("SetSystemDriver 0");
	}

	if (NoYesOptionChanged(OPTION_REVERSE_STEREO, bCurrentReverseStereo))
	{
		if (bCurrentReverseStereo)
			ConsoleCommand("SetReverseStereo 1");
		else
			ConsoleCommand("SetReverseStereo 0");
	}

	if (NoYesOptionChanged(OPTION_STREAMING_AUDIO, bStreamingAudio))
	{
		if (bStreamingAudio)
			ConsoleCommand("SetStreamingAudio 1");
		else
			ConsoleCommand("SetStreamingAudio 0");
	}
}

function PageOptionsDefaults()
{
	local string s;

	//s = GetConfigString("iMasterVolume", "Engine.PlayerController", "DefUser");
	//SetIntOption(OPTION_VOL_MASTER, int(s));

	s = GetConfigString("iAudioMode", "Engine.PlayerController", "DefUser");
	SetIntOption(OPTION_AUDIO_MODE, int(s));

	s = GetConfigString("bSystemDriver", "Engine.PlayerController", "DefUser");
	SetNoYesOption(OPTION_SYSTEM_DRIVER, bool(s));

	s = GetConfigString("bReverseStereo", "Engine.PlayerController", "DefUser");
	SetNoYesOption(OPTION_REVERSE_STEREO, bool(s));

	s = GetConfigString("bStreamingAudio", "Engine.PlayerController", "DefUser");
	SetNoYesOption(OPTION_STREAMING_AUDIO, bool(s));
}

defaultproperties
{
	ScreenTitle="Audio Options"

	MyComponents(0)=cSpinMenuOption
	MyComponents(1)=cSpinMenuOption
	MyComponents(2)=cSpinMenuOption
	MyComponents(3)=cSpinMenuOption
	MyComponents(4)=cSpinMenuOption


	MyCaptions(0)="Master Volume"
	MyCaptions(1)="Audio Mode"
	MyCaptions(2)="System Driver"
	MyCaptions(3)="Reverse Stereo"
	MyCaptions(4)="Streaming Audio"

	StringListVolume=("Off","1","2","3","4","5","6","7","8","9","10")
	StringListAudioMode=("H/W 3D Audio + EAX","H/W 3D Audio","3D Audio","Safe Mode")
}
