class gbx_OptionsGame extends gbx_OptionsScreen;

var localized array<string>			StringListCrosshairs;
var GUISpinListControl				spnCrosshair;

var bool							bGermanMode;
var bool							bCurrentSuppIcon;
var bool							bCurrentSubtitles;
var bool							bCurrentHints;
var bool							bCurrentTraining;
var bool							bCurrentNames;
var bool							bLCDEnabled;
var bool							bCurrentRemoveWeaponFromHud;
var int								iCurrentCrosshair;

var array<Canvas.CanvasIcon>		CrosshairIcons;

var WargamePlayerController		EditPlayerController;

const OPTION_SUPP_ICON		= 0;
const OPTION_CROSSHAIR		= 1;
const OPTION_SUBTITLES		= 2;
const OPTION_HINTS			= 3;
const OPTION_TRAINING		= 4;
const OPTION_NAMES			= 5;
const OPTION_LCD			= 6;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	moSpinListControl(MyComponents[OPTION_SUPP_ICON]).AddFromList(StringListOffOn);
	moSpinListControl(MyComponents[OPTION_CROSSHAIR]).AddFromList(StringListCrosshairs);
	moSpinListControl(MyComponents[OPTION_SUBTITLES]).AddFromList(StringListOffOn);
	moSpinListControl(MyComponents[OPTION_HINTS]).AddFromList(StringListOffOn);
	moSpinListControl(MyComponents[OPTION_TRAINING]).AddFromList(StringListOffOn);
	moSpinListControl(MyComponents[OPTION_NAMES]).AddFromList(StringListOffOn);
	moSpinListControl(MyComponents[OPTION_LCD]).AddFromList(StringListNoYes);

	spnCrosshair = moSpinListControl(MyComponents[OPTION_CROSSHAIR]).MySpinListControl;

	MyComponents[OPTION_HINTS].Hide();

	bGermanMode = PlayerOwner().GetLanguage() ~= "det";
	bLCDEnabled = ConsoleCommand("LCD_AVAILABLE") ~= "TRUE";

	if (!bLCDEnabled)
		MyComponents[OPTION_LCD].Hide();

	DoComponentLayout();
}

function PageOptionsInit()
{
	local bool bIsMP, bIsSkirmish, bIsAuthentic, bIsMenu;

	local PlayerController PC;
	PC = PlayerOwner();
	EditPlayerController = WargamePlayerController(PC);

	bCurrentSuppIcon = !EditPlayerController.bNoSuppressionIcons;
	bCurrentSubtitles = !EditPlayerController.bDisableSubtitles;
//	bCurrentHints = !EditPlayerController.bDisableHints;
	bCurrentTraining = !EditPlayerController.bDisableTraining;
	bCurrentNames = !EditPlayerController.bFriendlyFireIDDisable;
	bCurrentRemoveWeaponFromHud = EditPlayerController.bRemoveWeaponFromHud;

	iCurrentCrosshair = EditPlayerController.iCrossHairIndex;

	SetNoYesOption(OPTION_SUPP_ICON, bCurrentSuppIcon);
	SetNoYesOption(OPTION_SUBTITLES, bCurrentSubtitles);
//	SetNoYesOption(OPTION_HINTS, bCurrentHints);
	SetNoYesOption(OPTION_TRAINING, bCurrentTraining);
	SetNoYesOption(OPTION_NAMES, bCurrentNames);
	SetNoYesOption(OPTION_LCD, bCurrentRemoveWeaponFromHud);

	SetIntOption(OPTION_CROSSHAIR, iCurrentCrosshair);

	bIsMP = PlayerOwner().Level.NetMode != NM_Standalone;
	bIsMenu = PlayerOwner().Level.IsMenuMap();
	if (bIsMP)
		bIsSkirmish = PlayerOwner().GameReplicationInfo.GameType == GT_Skirmish;
	else if (!bIsMenu)
		bIsAuthentic = PlayerOwner().Level.DifficultyManager.GetDifficulty() == DIFF_Authentic;

	if (bIsSkirmish)
	{
		EnableOption(OPTION_SUPP_ICON, true);
		EnableOption(OPTION_SUBTITLES, false);
//		EnableOption(OPTION_HINTS, true);
		EnableOption(OPTION_TRAINING, false);
		EnableOption(OPTION_NAMES, false);
		EnableOption(OPTION_CROSSHAIR, true);
	}
	else if (bIsMP)
	{
		EnableOption(OPTION_SUPP_ICON, false);
		EnableOption(OPTION_SUBTITLES, false);
//		EnableOption(OPTION_HINTS, true);
		EnableOption(OPTION_TRAINING, false);
		EnableOption(OPTION_NAMES, false);
		EnableOption(OPTION_CROSSHAIR, false);
	}
	else if (bIsAuthentic)
	{
		EnableOption(OPTION_SUPP_ICON, false);
		EnableOption(OPTION_SUBTITLES, false);
//		EnableOption(OPTION_HINTS, true);
		EnableOption(OPTION_TRAINING, false);
		EnableOption(OPTION_NAMES, true);
		EnableOption(OPTION_CROSSHAIR, false);
	}
}

function bool PageOptionsChanged()
{
	return	NoYesOptionChanged(OPTION_SUPP_ICON, bCurrentSuppIcon) ||
			NoYesOptionChanged(OPTION_SUBTITLES, bCurrentSubtitles) ||
//			NoYesOptionChanged(OPTION_HINTS, bCurrentHints) ||
			NoYesOptionChanged(OPTION_TRAINING, bCurrentTraining) ||
			NoYesOptionChanged(OPTION_NAMES, bCurrentNames) ||
			(bLCDEnabled && NoYesOptionChanged(OPTION_LCD, bCurrentRemoveWeaponFromHud)) ||
			IntOptionChanged(OPTION_CROSSHAIR, iCurrentCrosshair);
}

function PageOptionsSave()
{
	local PlayerController PC;
	PC = PlayerOwner();
	EditPlayerController = WargamePlayerController(PC);
	if (NoYesOptionChanged(OPTION_SUPP_ICON, bCurrentSuppIcon))
		EditPlayerController.bNoSuppressionIcons = !GetNoYesOption(OPTION_SUPP_ICON);

	if (NoYesOptionChanged(OPTION_SUBTITLES, bCurrentSubtitles))
		EditPlayerController.bDisableSubtitles = !GetNoYesOption(OPTION_SUBTITLES);

//	if (NoYesOptionChanged(OPTION_HINTS, bCurrentHints))
//		OptionsMenuPage.EditPlayerController.bDisableHints = !GetNoYesOption(OPTION_HINTS);

	if (NoYesOptionChanged(OPTION_TRAINING, bCurrentTraining))
		EditPlayerController.bDisableTraining = !GetNoYesOption(OPTION_TRAINING);

	if (NoYesOptionChanged(OPTION_NAMES, bCurrentNames))
		EditPlayerController.bFriendlyFireIDDisable = !GetNoYesOption(OPTION_NAMES);

	if (bLCDEnabled && NoYesOptionChanged(OPTION_LCD, bCurrentRemoveWeaponFromHud))
		EditPlayerController.bRemoveWeaponFromHud = GetNoYesOption(OPTION_LCD);

	if (IntOptionChanged(OPTION_CROSSHAIR, iCurrentCrosshair))
		EditPlayerController.iCrossHairIndex = GetIntOption(OPTION_CROSSHAIR);
}

function PageOptionsDefaults()
{
	local string s;

	s = GetConfigString("bNoSuppressionIcons", "gbxBase.gbxPlayerController", "DefUser");
	SetNoYesOption(OPTION_SUPP_ICON, !bool(s));

	s = GetConfigString("bDisableSubtitles", "Engine.PlayerController", "DefUser");
	SetNoYesOption(OPTION_SUBTITLES, !bool(s));

//	s = GetConfigString("bDisableHints", "Engine.PlayerController", "DefUser");
//	SetNoYesOption(OPTION_HINTS, !bool(s));

	s = GetConfigString("bDisableTraining", "Engine.PlayerController", "DefUser");
	SetNoYesOption(OPTION_TRAINING, !bool(s));

	s = GetConfigString("bFriendlyFireIDDisable", "Engine.PlayerController", "DefUser");
	SetNoYesOption(OPTION_NAMES, !bool(s));

	SetNoYesOption(OPTION_LCD, false);

	s = GetConfigString("iCrossHairIndex", "Engine.PlayerController", "DefUser");
	SetIntOption(OPTION_CROSSHAIR, int(s));
}

function bool ScreenOnDraw(Canvas C)
{
	local int i;
	local float X, Y;
	local bool result;

	result = Super.ScreenOnDraw(C);

	i = GetIntOption(OPTION_CROSSHAIR) - 1;
	if ((i >= 0) && (i < CrosshairIcons.Length))
	{
		X = spnCrosshair.HorizontalOffset(0.5);
		Y = spnCrosshair.VerticalOffset(0.5);
//		C.bNoSmooth = false;
		C.Style = EMenuRenderStyle.MSTY_Additive;
		C.DrawCanvasIcon(X, Y, Controller.CanvasAspectScale, Controller.CanvasScaleY, CrosshairIcons[i]);
//		C.bNoSmooth = true;
	}

	return result;
}

defaultproperties
{
	ScreenTitle="Game Options"

	MyComponents(0)=cSpinMenuOption
	MyComponents(1)=cSpinMenuOption
	MyComponents(2)=cSpinMenuOption
	MyComponents(3)=cSpinMenuOption
	MyComponents(4)=cSpinMenuOption
	MyComponents(5)=cSpinMenuOption
	MyComponents(6)=cSpinMenuOption

	MyCaptions(0)="Suppression Indicators"
	MyCaptions(1)="Crosshair"
	MyCaptions(2)="Subtitles"
	MyCaptions(3)="Hints"
	MyCaptions(4)="Training"
	MyCaptions(5)="Ally Names"
	MyCaptions(6)="Hide Weapon HUD"

	StringListCrosshairs=("Off","","","","","","")

	CrosshairIcons(0)=(Icon=Texture'gbxBase.crosshair_a',U=0,V=0,UL=64,VL=64,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=0.35,ScaleY=0.35,PivotU=0.5,PivotV=0.5)
	CrosshairIcons(1)=(Icon=Texture'gbxBase.crosshair_b',U=0,V=0,UL=64,VL=64,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=0.35,ScaleY=0.35,PivotU=0.5,PivotV=0.5)
	CrosshairIcons(2)=(Icon=Texture'gbxBase.crosshair_c',U=0,V=0,UL=64,VL=64,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=0.35,ScaleY=0.35,PivotU=0.5,PivotV=0.5)
	CrosshairIcons(3)=(Icon=Texture'gbxBase.crosshair_d',U=0,V=0,UL=64,VL=64,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=0.35,ScaleY=0.35,PivotU=0.5,PivotV=0.5)
	CrosshairIcons(4)=(Icon=Texture'gbxBase.crosshair_e',U=0,V=0,UL=64,VL=64,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=0.35,ScaleY=0.35,PivotU=0.5,PivotV=0.5)
	CrosshairIcons(5)=(Icon=Texture'gbxBase.crosshair_f',U=0,V=0,UL=64,VL=64,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=0.35,ScaleY=0.35,PivotU=0.5,PivotV=0.5)
}
