class gbx_OptionsController extends gbx_OptionsScreen;

var bool							bCurrentInvert;
var bool							bCurrentVibration;
var int								iCurrentSensVert;
var int								iCurrentSensHorz;

const OPTION_INVERT_THUMBSTICK	= 0;
const OPTION_SENS_HORIZ			= 1;
const OPTION_SENS_VERT			= 2;
const OPTION_CONT_VIBRATION		= 3;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i;
	Super.InitComponent(MyController, MyOwner);

	moSpinListControl(MyComponents[OPTION_INVERT_THUMBSTICK]).AddFromList(StringListNoYes);
	moSpinListControl(MyComponents[OPTION_CONT_VIBRATION]).AddFromList(StringListOffOn);

	for (i=0; i<OptionsMenuPage.EditPlayerInput.LOOK_ACCELERATION_RATE_COUNT; i++)
	{
		moSpinListControl(MyComponents[OPTION_SENS_HORIZ]).Add(String(i+1));
		moSpinListControl(MyComponents[OPTION_SENS_VERT]).Add(String(i+1));
	}

//	moSpinListControl(MyComponents[OPTION_SENS_HORIZ]).AddFromList(StringListSensitivity);
//	moSpinListControl(MyComponents[OPTION_SENS_VERT]).AddFromList(StringListSensitivity);
}

function PageOptionsInit()
{
	bCurrentInvert = !OptionsMenuPage.EditPlayerInput.bInvertMouse;
	bCurrentVibration = OptionsMenuPage.EditPlayerController.bEnableForceFeedback;

	iCurrentSensHorz = OptionsMenuPage.EditPlayerInput.LookYawAcceleration;
	iCurrentSensVert = OptionsMenuPage.EditPlayerInput.LookPitchAcceleration;

	SetNoYesOption(OPTION_INVERT_THUMBSTICK, bCurrentInvert);
	SetNoYesOption(OPTION_CONT_VIBRATION, bCurrentVibration);

	SetIntOption(OPTION_SENS_HORIZ, iCurrentSensHorz);
	SetIntOption(OPTION_SENS_VERT, iCurrentSensVert);
}

function bool PageOptionsChanged()
{
	return	NoYesOptionChanged(OPTION_INVERT_THUMBSTICK, bCurrentInvert) ||
			NoYesOptionChanged(OPTION_CONT_VIBRATION, bCurrentVibration) ||
			IntOptionChanged(OPTION_SENS_HORIZ, iCurrentSensHorz) ||
			IntOptionChanged(OPTION_SENS_VERT, iCurrentSensVert);
}

function PageOptionsSave()
{
	if (NoYesOptionChanged(OPTION_INVERT_THUMBSTICK, bCurrentInvert))
		OptionsMenuPage.EditPlayerInput.bInvertMouse = !GetNoYesOption(OPTION_INVERT_THUMBSTICK);

	if (NoYesOptionChanged(OPTION_CONT_VIBRATION, bCurrentVibration))
		OptionsMenuPage.EditPlayerController.bEnableForceFeedback = GetNoYesOption(OPTION_CONT_VIBRATION);

	if (IntOptionChanged(OPTION_SENS_HORIZ, iCurrentSensHorz))
		OptionsMenuPage.EditPlayerInput.LookYawAcceleration = GetIntOption(OPTION_SENS_HORIZ);

	if (IntOptionChanged(OPTION_SENS_VERT, iCurrentSensVert))
		OptionsMenuPage.EditPlayerInput.LookPitchAcceleration = GetIntOption(OPTION_SENS_VERT);
}

function PageOptionsDefaults()
{
	local string s;

	s = GetConfigString("bInvertMouse", "Engine.PlayerInput", "DefUser");
	SetNoYesOption(OPTION_INVERT_THUMBSTICK, !bool(s));

	s = GetConfigString("bEnableForceFeedback", "Engine.PlayerController", "DefUser");
	SetNoYesOption(OPTION_CONT_VIBRATION, bool(s));

	s = GetConfigString("LookYawAcceleration", "gbxGameplay.WargamePlayerInput", "DefUser");
	SetIntOption(OPTION_SENS_HORIZ, int(s));

	s = GetConfigString("LookPitchAcceleration", "gbxGameplay.WargamePlayerInput", "DefUser");
	SetIntOption(OPTION_SENS_VERT, int(s));
}

defaultproperties
{
	ScreenTitle="Controller Options"

	MyComponents(0)=cSpinMenuOption
	MyComponents(1)=cSpinMenuOption
	MyComponents(2)=cSpinMenuOption
	MyComponents(3)=cSpinMenuOption

	MyCaptions(0)="Invert Thumbstick"
	MyCaptions(1)="Horizontal Sensitivity"
	MyCaptions(2)="Vertical Sensitivity"
	MyCaptions(3)="Controller Vibration"
}
