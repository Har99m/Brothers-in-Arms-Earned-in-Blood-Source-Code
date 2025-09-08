class gbx_OptionsInputPC extends gbx_OptionsScreen;

var bool							bCurrentInvert;
var int								iSensitivity;
var PlayerInput						EditPlayerInput;

var localized array<string>			StringListSensitivity; 

const OPTION_INVERT			= 0;
const OPTION_SENSITIVITY		= 1;


var WargamePlayerController		EditPlayerController;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	moSpinListControl(MyComponents[OPTION_INVERT]).AddFromList(StringListNoYes);
	moSpinListControl(MyComponents[OPTION_SENSITIVITY]).AddFromList(StringListSensitivity);
}

function PageOptionsInit()
{
	local PlayerController PC;

	PC = PlayerOwner();
	EditPlayerController = WargamePlayerController(PC);

	EditPlayerInput = EditPlayerController.GetPlayerInput();

	iSensitivity = EditPlayerInput.MouseSensitivity - 1;
	bCurrentInvert = EditPlayerInput.bInvertMouse;

	SetNoYesOption(OPTION_INVERT, bCurrentInvert);
	SetIntOption(OPTION_SENSITIVITY, iSensitivity);
}

function bool PageOptionsChanged()
{
	return	NoYesOptionChanged(OPTION_INVERT, bCurrentInvert) ||
			IntOptionChanged(OPTION_SENSITIVITY, iSensitivity);
}


function PageOptionsSave()
{
	local PlayerController PC;

	PC = PlayerOwner();
	EditPlayerController = WargamePlayerController(PC);

	EditPlayerInput = EditPlayerController.GetPlayerInput();

	if (NoYesOptionChanged(OPTION_INVERT, bCurrentInvert)){
		ConsoleCommand("invertmouse");
	}

	if (IntOptionChanged(OPTION_SENSITIVITY, iSensitivity)){
		ConsoleCommand("SetMouseSensitivity" @GetIntOption(OPTION_SENSITIVITY)+1);
	}
}

function PageOptionsDefaults()
{
	local string s;
	local PlayerController PC;

	PC = PlayerOwner();
	EditPlayerController = WargamePlayerController(PC);

	s = GetConfigString("bInvertMouse", "Engine.PlayerInput", "DefUser");
	SetNoYesOption(OPTION_INVERT, bool(s));

	s = GetConfigString("MouseSensitivity", "Engine.PlayerInput", "DefUser");
	SetIntOption(OPTION_SENSITIVITY, int(s)-1);
}

defaultproperties
{
	ScreenTitle="Input Options"

	MyComponents(0)=cSpinMenuOption
	MyComponents(1)=cSpinMenuOption


	MyCaptions(0)="Invert Mouse"
	MyCaptions(1)="Mouse Sensitivity"

	StringListSensitivity=("1","2","3","4","5");



}
