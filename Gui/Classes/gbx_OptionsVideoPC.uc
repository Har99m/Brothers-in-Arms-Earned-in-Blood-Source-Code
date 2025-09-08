class gbx_OptionsVideoPC extends gbx_OptionsScreen;

var string							sCurrentResolution;
var int								iCurrentResolutionIndex;
var int								iCurrentGamma;
var int								iCurrentBrightness;
var int								iCurrentContrast;
var bool							bCurrentVsync;
var int								iCurrentAFiltering;  //Anisotropic Filtering
var bool							bInitializing;

var localized array<string>			StringListGBC;  //Gamma, Brightness, Contrast...they all use the same list
var localized array<string>			StringListAF;	//AFiltering
var localized array<string>			StringListRes;  //TODO:  Import the list of valid resolutions into this list

struct resolutionSetting{
	var string resolution;
	var array<string>refreshRates;
};

var array<resolutionSetting> Resolutions;
const OPTION_RESOLUTION		= 0;
//const OPTION_REFRESHRATE	= 1;
const OPTION_GAMMA			= 1;
const OPTION_BRIGHTNESS		= 2;
const OPTION_CONTRAST		= 3;
const OPTION_VSYNC			= 4;
const OPTION_AFILTERING		= 5;

var WargamePlayerController		EditPlayerController;


//NAC +
function int GetStringOptionIndex(int iCtrlIndex, string s, array<string> stringArray){
	local int i;

	for (i=0; i<stringArray.Length;i++){
		//loop through the components and see which index the string is at, return that index
		if (stringArray[i]==s){
			return i;
		}
	}
	return 0;
}
//NAC -


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i,j, refresh, refNum;
	local int resNum;
	local string resString, refString;
	local string width, height,wxh;

	Super.InitComponent(MyController, MyOwner);

	refNum = 0;
	bInitializing = true;  // avoid setting video options prematurely (otherwise screen flickers)

	resNum = int(ConsoleCommand("NUMD3DMODES"));
	Resolutions.Insert(0,resNum);  
	for (i=0; i<resNum;i++){
		resString = ConsoleCommand("GETD3DMODE" @i);
		width = ParseToken(resString);
		height = ParseToken(resString);
		refresh = int(ParseToken(resString));
		wxh=width$"x"$height;
		Resolutions[i].resolution=wxh;

		Resolutions[i].refreshRates.Insert(0,refresh);
		for (j=0;j<refresh;j++){
			refString = ConsoleCommand("GETD3DREFRESHRATE MODE="$i$" NUM="$j);
			Resolutions[i].refreshRates[j] = refString;
		}
		StringListRes[i] = Resolutions[i].resolution;
		if (refresh > refNum){
			refNum=refresh;
		}
	}
	//StringListRefresh.Insert(0,refNum);
	moSpinListControl(MyComponents[OPTION_RESOLUTION]).AddFromList(StringListRes);
	moSpinListControl(MyComponents[OPTION_GAMMA]).AddFromList(StringListGBC);
	moSpinListControl(MyComponents[OPTION_BRIGHTNESS]).AddFromList(StringListGBC);
	moSpinListControl(MyComponents[OPTION_CONTRAST]).AddFromList(StringListGBC);
	moSpinListControl(MyComponents[OPTION_VSYNC]).AddFromList(StringListOffOn);
	moSpinListControl(MyComponents[OPTION_AFILTERING]).AddFromList(StringListAF);
	bInitializing = false;
}

function PageOptionsInit()
{
	local PlayerController PC;
	PC = PlayerOwner();
	EditPlayerController = WargamePlayerController(PC);
	sCurrentResolution = PC.ConsoleCommand("GetCurrentRes");  //Get the current Resolution
	iCurrentResolutionIndex = GetStringOptionIndex(OPTION_RESOLUTION,sCurrentResolution,StringListRes);
	iCurrentGamma = EditPlayerController.iScreenGamma;
	iCurrentBrightness = EditPlayerController.iScreenBrightness;
	iCurrentContrast = EditPlayerController.iScreenContrast;
	bCurrentVsync = EditPlayerController.bUseVsync;
	iCurrentAFiltering = GetStringOptionIndex(OPTION_AFILTERING,string(OptionsMenuPagePC.EditPlayerController.iAFiltering),StringListAF);


	SetIntOption(OPTION_RESOLUTION, iCurrentResolutionIndex);
	SetIntOption(OPTION_GAMMA, iCurrentGamma);
	SetIntOption(OPTION_BRIGHTNESS, iCurrentBrightness);
	SetIntOption(OPTION_CONTRAST, iCurrentContrast);
	SetNoYesOption(OPTION_VSYNC, bCurrentVsync);
	SetIntOption(OPTION_AFILTERING, iCurrentAFiltering);
}

function bool RequiresRestart()
{
	return	NoYesOptionChanged(OPTION_VSYNC, bCurrentVsync) ||
			IntOptionChanged(OPTION_AFILTERING, iCurrentAFiltering);
}

function bool PageOptionsChanged()
{
	if (RequiresRestart())
		lblTextPrompt.SetCaption(class'gbx_DlgOkRestart'.default.StringAutoTextPrompt);
	else
		lblTextPrompt.SetCaption("");

	return	IntOptionChanged(OPTION_RESOLUTION, iCurrentResolutionIndex) ||
			IntOptionChanged(OPTION_GAMMA, iCurrentGamma) ||
			IntOptionChanged(OPTION_BRIGHTNESS, iCurrentBrightness) ||
			IntOptionChanged(OPTION_CONTRAST, iCurrentContrast) ||
			NoYesOptionChanged(OPTION_VSYNC, bCurrentVsync) ||
			IntOptionChanged(OPTION_AFILTERING, iCurrentAFiltering);
}

function OnComponentChanged(int button, GUIComponent Sender)
{
	if (bInitializing)
		return;

	Super.OnComponentChanged(button, Sender);

	switch(button)
	{
	case OPTION_GAMMA:
		// NOTE: somebody was adding 1 to the Int value of OPTION_GAMMA here which is NOT correct, the correct code is below - GBX:jlb
		ConsoleCommand("GAMMA" @ (float(GetIntOption(OPTION_GAMMA) ) / 10.0f) + 0.5);
		break;
	case OPTION_BRIGHTNESS:
		ConsoleCommand("BRIGHTNESS" @ float(GetIntOption(OPTION_BRIGHTNESS)) / 10.0f);
		break;
	case OPTION_CONTRAST:
		ConsoleCommand("CONTRAST" @ float(GetIntOption(OPTION_CONTRAST)) / 10.0f);
		break;
	}
}

//TODO: Finish this function
function PageOptionsSave()
{
	local string s;
	local PlayerController PC;
	local bool restart;
	

	restart = false;
	PC = PlayerOwner();
	EditPlayerController = WargamePlayerController(PC);
	if (IntOptionChanged(OPTION_BRIGHTNESS, iCurrentBrightness))
	{
		EditPlayerController.iScreenBrightness = GetIntOption(OPTION_BRIGHTNESS);
	}

	if (IntOptionChanged(OPTION_GAMMA, iCurrentGamma))
	{
		EditPlayerController.iScreenGamma = GetIntOption(OPTION_GAMMA);
	}

	if (IntOptionChanged(OPTION_CONTRAST, iCurrentContrast))
	{
		EditPlayerController.iScreenContrast = GetIntOption(OPTION_CONTRAST);
	}

	if (IntOptionChanged(OPTION_AFILTERING, iCurrentAFiltering))
	{
		s = StringListAF[moSpinListControl(MyComponents[OPTION_AFILTERING]).GetIndex()];
		ConsoleCommand("ANISOTROPICLEVEL" @s);
		EditPlayerController.iAFiltering = int(s);
		restart = true;
	}
	
	if (NoYesOptionChanged(OPTION_VSYNC, bCurrentVSync)){
		EditPlayerController.bUseVSync = GetNoYesOption(OPTION_VSYNC);
		if (GetNoYesOption(OPTION_VSYNC))
			ConsoleCommand("VSYNCPC 1");
		else
			ConsoleCommand("VSYNCPC 0");
		restart = true;
	}

	if (IntOptionChanged(OPTION_RESOLUTION, iCurrentResolutionIndex))
	{
		s = StringListRes[moSpinListControl(MyComponents[OPTION_RESOLUTION]).GetIndex()];
		Controller.ReplaceMenu("GUI.gbx_OptionsDlgChangeRes", s);
//		ConsoleCommand("SETRES" @s);
	}
	else if (restart)
	{
		Controller.ReplaceMenu("GUI.gbx_DlgOkRestart" );	//NAC: Replace this menu with the menu that tells them that effects won't change until user restarts
	}
}

//TODO: Finish this function
function PageOptionsCancel()
{
	if (IntOptionChanged(OPTION_BRIGHTNESS, iCurrentBrightness))
	{
		ConsoleCommand("BRIGHTNESS" @ float( iCurrentBrightness) / 10.0f);
	}

	if (IntOptionChanged(OPTION_GAMMA, iCurrentGamma))
	{
		ConsoleCommand("GAMMA" @ (float(iCurrentGamma) / 10.0f)+0.5);
	}

	if (IntOptionChanged(OPTION_CONTRAST, iCurrentContrast))
	{
		ConsoleCommand("CONTRAST" @ float(iCurrentContrast) / 10.0f);
	}

	if (IntOptionChanged(OPTION_AFILTERING, iCurrentAFiltering))
	{
		ConsoleCommand("ANISOTROPICLEVEL" @iCurrentAFiltering);
	}
}


function PageOptionsDefaults()
{
	local string s;
	local PlayerController PC;

	PC = PlayerOwner();
	EditPlayerController = WargamePlayerController(PC);

	//s = EditPlayerController.ConsoleCommand("GetCurrentRes");
	s = GetConfigString("defaultResolution", "Engine.PlayerController", "DefUser");
	SetIntOption(OPTION_RESOLUTION, GetStringOptionIndex(OPTION_RESOLUTION,s,StringListRes));

	s = GetConfigString("iScreenGamma", "Engine.PlayerController", "DefUser");
	SetIntOption(OPTION_GAMMA, int(s));

	s = GetConfigString("iScreenBrightness", "Engine.PlayerController", "DefUser");
	SetIntOption(OPTION_BRIGHTNESS, int(s));

	s = GetConfigString("iScreenContrast", "Engine.PlayerController", "DefUser");
	SetIntOption(OPTION_CONTRAST, int(s));

	s = GetConfigString("iAFiltering", "Engine.PlayerController", "DefUser");
	SetIntOption(OPTION_AFILTERING, GetStringOptionIndex(OPTION_AFILTERING, s,StringListAF));

	s = GetConfigString("bUseVsync", "Engine.PlayerController", "DefUser");
	SetNoYesOption(OPTION_VSYNC, bool(s));
}

defaultproperties
{
	ScreenTitle="Video Options"

	MyComponents(0)=cSpinMenuOption
	MyComponents(1)=cSpinMenuOption
	MyComponents(2)=cSpinMenuOption
	MyComponents(3)=cSpinMenuOption
	MyComponents(4)=cSpinMenuOption
	MyComponents(5)=cSpinMenuOption
	//MyComponents(6)=cSpinMenuOption

	MyCaptions(0)="Resolution"
	//MyCaptions(1)="Refresh Rate"
	MyCaptions(1)="Gamma"
	MyCaptions(2)="Brightness"
	MyCaptions(3)="Contrast"
	MyCaptions(4)="Vsync"
	MyCaptions(5)="Anisotropic Filtering"

	StringListGBC=("0","1","2","3","4","5","6","7","8","9")
	StringListAF = ("0","1","2","4","8","16");
}
