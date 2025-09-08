class gbx_OptionsAudio extends gbx_OptionsScreen;

var int								iCurrentBrightness;
var int								iCurrentMasterVol;
var int								iCurrentMusicVol;
var bool							bInitializing;

var localized array<string>			StringListVolume;
var localized array<string>			StringListBrightness;

const OPTION_BRIGHTNESS		= 0;
const OPTION_VOL_MASTER		= 1;
const OPTION_VOL_MUSIC		= 2;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	bInitializing = true;  // avoid setting video options prematurely (otherwise screen flickers)
	moSpinListControl(MyComponents[OPTION_BRIGHTNESS]).AddFromList(StringListBrightness);
	moSpinListControl(MyComponents[OPTION_VOL_MASTER]).AddFromList(StringListVolume);
	moSpinListControl(MyComponents[OPTION_VOL_MUSIC]).AddFromList(StringListVolume);
	bInitializing = false;
}

function PageOptionsInit()
{
	iCurrentBrightness = OptionsMenuPage.EditPlayerController.iScreenBrightness;
	iCurrentMasterVol = OptionsMenuPage.EditPlayerController.iMasterVolume;
	iCurrentMusicVol = OptionsMenuPage.EditPlayerController.iMusicVolume;

	SetIntOption(OPTION_BRIGHTNESS, iCurrentBrightness);
	SetIntOption(OPTION_VOL_MASTER, iCurrentMasterVol);
	SetIntOption(OPTION_VOL_MUSIC, iCurrentMusicVol);
}

function bool PageOptionsChanged()
{
	return	IntOptionChanged(OPTION_BRIGHTNESS, iCurrentBrightness) ||
			IntOptionChanged(OPTION_VOL_MASTER, iCurrentMasterVol) ||
			IntOptionChanged(OPTION_VOL_MUSIC, iCurrentMusicVol);
}

function OnComponentChanged(int button, GUIComponent Sender)
{
	if (bInitializing)
		return;

	Super.OnComponentChanged(button, Sender);

	switch(button)
	{
	case OPTION_BRIGHTNESS:
		if (Controller.bIsConsole)
			ConsoleCommand("XBOXBRIGHTNESS" @GetIntOption(OPTION_BRIGHTNESS));
		else
			ConsoleCommand("BRIGHTNESS" @ float(GetIntOption(OPTION_BRIGHTNESS) + 1) / 10.0f);
		break;
	case OPTION_VOL_MASTER:
		ConsoleCommand("SetMasterVolume" @GetIntOption(OPTION_VOL_MASTER));
		break;
	case OPTION_VOL_MUSIC:
		ConsoleCommand("SetMusicVolume" @GetIntOption(OPTION_VOL_MUSIC));
		break;
	}
}

function PageOptionsSave()
{
	if (IntOptionChanged(OPTION_BRIGHTNESS, iCurrentBrightness))
	{
		OptionsMenuPage.EditPlayerController.iScreenBrightness = GetIntOption(OPTION_BRIGHTNESS);
		if (Controller.bIsConsole)
			ConsoleCommand("XBOXBRIGHTNESS" @OptionsMenuPage.EditPlayerController.iScreenBrightness);
		else
			ConsoleCommand("BRIGHTNESS" @ float(OptionsMenuPage.EditPlayerController.iScreenBrightness + 1) / 10.0f);
	}

	if (IntOptionChanged(OPTION_VOL_MASTER, iCurrentMasterVol))
	{
		OptionsMenuPage.EditPlayerController.iMasterVolume = GetIntOption(OPTION_VOL_MASTER);
		ConsoleCommand("SetMasterVolume" @OptionsMenuPage.EditPlayerController.iMasterVolume);
	}

	if (IntOptionChanged(OPTION_VOL_MUSIC, iCurrentMusicVol))
	{
		OptionsMenuPage.EditPlayerController.iMusicVolume = GetIntOption(OPTION_VOL_MUSIC);
		ConsoleCommand("SetMusicVolume" @OptionsMenuPage.EditPlayerController.iMusicVolume);
	}
}

function PageOptionsCancel()
{
	if (IntOptionChanged(OPTION_BRIGHTNESS, iCurrentBrightness))
	{
		if (Controller.bIsConsole)
			ConsoleCommand("XBOXBRIGHTNESS" @iCurrentBrightness);
		else
			ConsoleCommand("BRIGHTNESS" @ float(iCurrentBrightness + 1) / 10.0f);
	}

	if (IntOptionChanged(OPTION_VOL_MASTER, iCurrentMasterVol))
	{
		ConsoleCommand("SetMasterVolume" @iCurrentMasterVol);
	}

	if (IntOptionChanged(OPTION_VOL_MUSIC, iCurrentMusicVol))
	{
		ConsoleCommand("SetMusicVolume" @iCurrentMusicVol);
	}
}

function PageOptionsDefaults()
{
	local string s;

	s = GetConfigString("iScreenBrightness", "Engine.PlayerController", "DefUser");
	SetIntOption(OPTION_BRIGHTNESS, int(s));

	s = GetConfigString("iMasterVolume", "Engine.PlayerController", "DefUser");
	SetIntOption(OPTION_VOL_MASTER, int(s));

	s = GetConfigString("iMusicVolume", "Engine.PlayerController", "DefUser");
	SetIntOption(OPTION_VOL_MUSIC, int(s));
}

defaultproperties
{
	ScreenTitle="Audio/Video Options"

	MyComponents(0)=cSpinMenuOption
	MyComponents(1)=cSpinMenuOption
	MyComponents(2)=cSpinMenuOption

	MyCaptions(0)="Screen Brightness"
	MyCaptions(1)="Master Volume"
	MyCaptions(2)="Music Volume"

	StringListBrightness=("1","2","3","4","5","6","7","8","9","10")
	StringListVolume=("Off","1","2","3","4","5","6","7","8","9","10")
}
