class NDemo_Options extends gbx_MenuLayoutScreen;

var moSpinListControl				spnInvert;
var moSpinListControl				spnShowSuppression;

var WargamePlayerController			EditPlayerController;
var WargamePlayerInput				EditPlayerInput;

var bool							bCurrentInvert;
var bool							bCurrentShowSuppression;

var localized array<string>			StringListVolume;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	EditPlayerController = WargamePlayerController(PlayerOwner());
	EditPlayerInput = WargamePlayerInput(EditPlayerController.GetPlayerInput());

	OnAButtonEvent = OnApply;

	spnInvert = moSpinListControl(MyComponents[0]);
	spnShowSuppression = moSpinListControl(MyComponents[1]);

	spnInvert.AddFromList(StringListNoYes);
	spnShowSuppression.AddFromList(StringListNoYes);

	bCurrentInvert = !EditPlayerInput.bInvertMouse;
	bCurrentShowSuppression = !EditPlayerController.bNoSuppressionIcons;

	SetNoYesOption(spnInvert, bCurrentInvert);
	SetNoYesOption(spnShowSuppression, bCurrentShowSuppression);
}

function OnApply()
{
	if (PageOptionsChanged())
	{
		if (NoYesOptionChanged(spnInvert, bCurrentInvert))
		{
			EditPlayerInput.bInvertMouse = !GetNoYesOption(spnInvert);
		}
		if (NoYesOptionChanged(spnShowSuppression, bCurrentShowSuppression))
		{
			EditPlayerController.bNoSuppressionIcons = !GetNoYesOption(spnShowSuppression);
		}

		EditPlayerController.SaveConfig();
		EditPlayerInput.SaveConfig();
	}

	BaseOnAButton();
}

function EnableApply(optional bool bDisabled)
{
	if (bDisabled)
		SetupAButton();
	else
		SetupAButton(ACaption);
}

function OnComponentChanged(int button, GUIComponent Sender)
{
	EnableApply(!PageOptionsChanged());
}

function bool PageOptionsChanged()
{
	return NoYesOptionChanged(spnInvert, bCurrentInvert) || NoYesOptionChanged(spnShowSuppression, bCurrentShowSuppression);
}

static function SetNoYesOption(out moSpinListControl ctrl, bool bSetYes)
{
	if (bSetYes)
		ctrl.SetIndex(1);
	else
		ctrl.SetIndex(0);
}
static function bool GetNoYesOption(out moSpinListControl ctrl)
{
	return ctrl.GetIndex() == 1;
}
static function bool NoYesOptionChanged(out moSpinListControl ctrl, bool bOldYes)
{
	return GetNoYesOption(ctrl) != bOldYes;
}

defaultproperties
{
	ScreenTitle="Demo Options"
	ACaption="Apply"
	PagePlayerIndex=-2;

	MyComponents(0)=cSpinMenuOption
	MyComponents(1)=cSpinMenuOption

	MyCaptions(0)="Invert Vertical Axis"
	MyCaptions(1)="Show Suppression Icons"
}
