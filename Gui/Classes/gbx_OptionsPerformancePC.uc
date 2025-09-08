class gbx_OptionsPerformancePC extends gbx_OptionsScreen;

var bool							bCurrentTexDetail;
var int								iCurrentTexDetail;

var bool							bBlobShadowsOnly;
var bool							bNoShadows;
var int								iCurrentShadows;

var bool							bCurrentCube;
var int								iCurrentCube;
var bool							bCurrentHDRL;

var int								iCurrentDecals;

var float							fCurrentGrass;
var int								iCurrentGrass;

var localized array<string>			StringListShadows;
var localized array<string>			StringListReflections;
var localized array<string>			StringListDecalsLimit;   
var localized array<string>			StringListGrass; 
var localized array<string>			StringListTexDetail;  

const OPTION_SHADOWS		= 0;
const OPTION_REFLECTIONS	= 1;
const OPTION_DECALS			= 2;
const OPTION_GRASS			= 3;
const OPTION_HDRL			= 4;	//High Dynamic Range Lighting
const OPTION_TEXDETAIL		= 5;



function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	AddListReversed(OPTION_SHADOWS, StringListShadows);
	AddListReversed(OPTION_DECALS, StringListDecalsLimit);
	AddListReversed(OPTION_GRASS, StringListGrass);

	moSpinListControl(MyComponents[OPTION_REFLECTIONS]).AddFromList(StringListReflections);
	moSpinListControl(MyComponents[OPTION_HDRL]).AddFromList(StringListOffOn);
	moSpinListControl(MyComponents[OPTION_TEXDETAIL]).AddFromList(StringListTexDetail);
}

function AddListReversed(int compIndex, array<string> srcList)
{
	local int i, c;
	local array<string> list;

	list.length = srcList.Length;
	c = 0;
	for (i=srcList.Length-1; i>=0; i--)
	{
		list[c] = srcList[i];
		c++;
	}

	moSpinListControl(MyComponents[compIndex]).AddFromList(list);
}

function PageOptionsInit()
{
	local GameInfo gi;
	local ImpactManager im;
	
	gi = PlayerOwner().Level.Game;
	im = ImpactManager(PlayerOwner().Level.TheImpactManager);
	//Texture Detail init
	bCurrentTexDetail = OptionsMenuPagePC.EditPlayerController.bLowDetailTextures;
	if (bCurrentTexDetail)
		iCurrentTexDetail = 0;
	else
		iCurrentTexDetail = 1;

	// Shadow init
	bBlobShadowsOnly = gi.bBlobShadowsOnly;
	bNoShadows = gi.bNoShadows;

	if (bNoShadows)
		iCurrentShadows = 0;
	else if (bBlobShadowsOnly)
		iCurrentShadows = 1;
	else 
		iCurrentShadows = 2;

	//Reflection init
	bCurrentCube = OptionsMenuPagePC.EditPlayerController.bUseCube;
	if (bCurrentCube)
		iCurrentCube = 0;
	else
		iCurrentCube = 1;

	//HDRL init
	bCurrentHDRL = OptionsMenuPagePC.EditPlayerController.bFullTimeHDR;

	//Decals init
	switch (im.MaxBulletDecals){
		case 24:
			iCurrentDecals = 0;  //Low
			break;
		case 64:
			iCurrentDecals = 1;	//Medium
			break;
		case 256:
			iCurrentDecals = 2;	//High
			break;
	}
	
	//Grass init
	fCurrentGrass = OptionsMenuPagePC.EditPlayerController.fGrassDetail;
	if (fCurrentGrass == 0.0){
		iCurrentGrass = 0;				//Off
	}
	else if (fCurrentGrass == 0.5){
		iCurrentGrass = 1;				//Low
	}
	else if (fCurrentGrass == 1.0){
		iCurrentGrass = 2;				//Medium
	}
	else{
		iCurrentGrass = 3;				//High
	}
	
	SetIntOption(OPTION_SHADOWS, iCurrentShadows);
	SetIntOption(OPTION_REFLECTIONS, iCurrentCube);
	SetIntOption(OPTION_DECALS, iCurrentDecals);
	SetIntOption(OPTION_GRASS, iCurrentGrass);
	SetNoYesOption(OPTION_HDRL, bCurrentHDRL);
	SetIntOption(OPTION_TEXDETAIL, iCurrentTexDetail);

}

function bool PageOptionsChanged()
{
	local bool result;

	//TODO:  This does not work as it is supposed to
	result = IntOptionChanged(OPTION_SHADOWS, iCurrentShadows) ||
			IntOptionChanged(OPTION_REFLECTIONS, iCurrentCube) ||
			IntOptionChanged(OPTION_DECALS, iCurrentDecals) ||
			IntOptionChanged(OPTION_GRASS, iCurrentGrass) ||
			NoYesOptionChanged(OPTION_HDRL, bCurrentHDRL) ||
			IntOptionChanged(OPTION_TEXDETAIL, iCurrentTexDetail);

	if (result)
		lblTextPrompt.SetCaption(class'gbx_DlgOkRestart'.default.StringAutoTextPrompt);
	else
		lblTextPrompt.SetCaption("");

	return result;
}


//TODO: Finish this function
function PageOptionsSave()
{
	local bool restart;
	local int i;
	local GameInfo gi;
	local ImpactManager im;

	restart=false;

	gi = PlayerOwner().Level.Game;
	im = ImpactManager(PlayerOwner().Level.TheImpactManager);


	if (IntOptionChanged(OPTION_SHADOWS, iCurrentShadows)){
		i = moSpinListControl(MyComponents[OPTION_SHADOWS]).GetIndex();
		ConsoleCommand("SHADOWS" @i);
		switch (i){
			case 0:
				gi.bNoShadows = true;
				gi.bBlobShadowsOnly = false;	
				break;
			case 1:
				gi.bNoShadows = false;
				gi.bBlobShadowsOnly = true;
				break;
			case 2:
				gi.bNoShadows = false;
				gi.bBlobShadowsOnly = false;
				break;
		}
		restart = true;
	}
	if (IntOptionChanged(OPTION_TEXDETAIL, iCurrentTexDetail))
	{
		OptionsMenuPagePC.EditPlayerController.bLowDetailTextures = !bCurrentTexDetail; //Low will be 0, high will be 1

		if (OptionsMenuPagePC.EditPlayerController.bLowDetailTextures)
			ConsoleCommand("LOWDETAILTEX");
		else
			ConsoleCommand("HIGHDETAILTEX");
		restart = true;
	}

	if (IntOptionChanged(OPTION_REFLECTIONS, iCurrentCube)){
		OptionsMenuPagePC.EditPlayerController.bUseCube = !bCurrentCube;  // Cube = false, True = true
		if(OptionsMenuPagePC.EditPlayerController.bUseCube)
			ConsoleCommand("CUBEMAPRENDERTARGET 1");
		else
			ConsoleCommand("CUBEMAPRENDERTARGET 0");
		restart = true;
	}

	if(NoYesOptionChanged(OPTION_HDRL,bCurrentHDRL)){
		OptionsMenuPagePC.EditPlayerController.bFullTimeHDR = GetNoYesOption(OPTION_HDRL);
		restart = true;
	}

	if (IntOptionChanged(OPTION_DECALS, iCurrentDecals)){
		i = moSpinListControl(MyComponents[OPTION_DECALS]).GetIndex();
		ConsoleCommand("DETAILSETTING" @i);
		switch (i){
			case 0:
				im.MaxBulletDecals = 24;
				break;
			case 1:
				im.MaxBulletDecals = 64;
				break;
			case 2:
				im.MaxBulletDecals = 256;
				break;
		}
		restart = true;		
	}

	if (IntOptionChanged(OPTION_GRASS, iCurrentGrass)){
		i = moSpinListControl(MyComponents[OPTION_GRASS]).GetIndex();
		ConsoleCommand("GRASSDETAILSETTING" @i);
		switch (i){
			case 0:
				OptionsMenuPagePC.EditPlayerController.fGrassDetail = 0.0;
				break;
			case 1:
				OptionsMenuPagePC.EditPlayerController.fGrassDetail = 0.5;
				break;
			case 2:
				OptionsMenuPagePC.EditPlayerController.fGrassDetail = 1.0;
				break;
			case 3:
				OptionsMenuPagePC.EditPlayerController.fGrassDetail = 2.0;
				break;
		}
        restart = true;		
	}

	//if we have changed an item that will need the user to restart, replace with the restart dialog menu
	if (restart){
		Controller.ReplaceMenu("GUI.gbx_DlgOkRestart" );	//NAC: Replace this menu with the menu that tells them that effects won't change until user restarts

	}

}

function PageOptionsDefaults()
{
	local string s;

	s = GetConfigString("bNoShadows", "Engine.GameInfo", "Default");
	if (bool(s))
		SetIntOption(OPTION_SHADOWS,0);  //default shadows to off
	else{
		s = GetConfigString("bBlobShadowsOnly", "Engine.GameInfo", "Default");
		if(bool(s))
			SetIntOption(OPTION_SHADOWS,1);  //default shadows to blob
		else
			SetIntOption(OPTION_SHADOWS,2);  //default shadows to projected
	}
	
	s = GetConfigString("bUseCube", "Engine.PlayerController", "DefUser");
	if(bool(s))
		SetIntOption(OPTION_REFLECTIONS, 0);
	else
		SetIntOption(OPTION_REFLECTIONS, 1);

	s = GetConfigString("MaxBulletDecals", "gbxBase.ImpactManager", "Default");
	switch (int(s)){
		case 24:
			SetIntOption(OPTION_DECALS, 0);
			break;
		case 64:
			SetIntOption(OPTION_DECALS,1);
			break;
		case 256:
			SetIntOption(OPTION_DECALS,2);
			break;
	}
	

	s = GetConfigString("fGrassDetail", "Engine.PlayerController", "DefUser");
	switch (float(s)){
		case 0.0:
			SetIntOption(OPTION_GRASS, 0);
			break;
		case 0.5:
			SetIntOption(OPTION_GRASS, 1);
			break;
		case 1.0:
			SetIntOption(OPTION_GRASS, 2);
			break;
		case 2.0:
			SetIntOption(OPTION_GRASS, 3);
			break;
	}
	
	s = GetConfigString("bFullTimeHDR", "Engine.PlayerController", "DefUser");
	SetNoYesOption(OPTION_HDRL, bool(s));
	
	s = GetConfigString("bUseLowDetailTextures", "Engine.PlayerController", "DefUser");
	if (bool(s))
		SetIntOption(OPTION_TEXDETAIL, 0);
	else
		SetIntOption(OPTION_TEXDETAIL, 1);
}

defaultproperties
{
	ScreenTitle="Performance Options"

	MyComponents(0)=cSpinMenuOption
	MyComponents(1)=cSpinMenuOption
	MyComponents(2)=cSpinMenuOption
	MyComponents(3)=cSpinMenuOption
	MyComponents(4)=cSpinMenuOption
	MyComponents(5)=cSpinMenuOption


	MyCaptions(0)="Shadows"
	MyCaptions(1)="Reflections"
	MyCaptions(2)="Decals Limit"
	MyCaptions(3)="Grass Detail"
	MyCaptions(4)="High Dynamic Range/Soft Lighting"
	MyCaptions(5)="Texture Detail"



	StringListShadows=("Projected","Blob","Off");
	StringListReflections=("True","Cube");
	StringListDecalsLimit=("High","Medium","Low");
	StringListTexDetail=("Low","High");
	StringListGrass = ("High","Medium","Low","Off");


}
