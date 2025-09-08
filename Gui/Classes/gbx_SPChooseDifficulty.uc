class gbx_SPChooseDifficulty extends gbx_MenuLayoutScreen;

// target map is in LParam1
var Automated GUILabel							lblDescription;

var int											SelectedDifficulty;		// if we have to prompt
var localized string							StringPromptCheckpoint;
var localized string							StringDescDifficulty[4];

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local GameProfile gProfile;

	Super.InitComponent(MyController, MyOwner);

	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PlayerOwner().Level );
	GUILog("gbx_SPChooseDifficulty::InitComponent gProfile = " $gProfile $" name=" $gProfile.GetGameName());

	// handle the authentic button
	if ((gProfile == None) || (!gProfile.IsAuthenticUnlocked()))
	{
		MyComponents[3].EnableControl(false);
		DoComponentLayout();
	}

	class'GameProfile'.Static.UnloadProfile( PlayerOwner().Level, gProfile );
	SetupAButton(StringSelect);

	MyComponents[1].SetFocus(None);

	DisableSelectAButton();
}

function LaunchChosenChapter()
{
	local GameProfile	gProfile;
	local string nextMap;
	
	nextMap = LParam1;
	if (nextMap == "")
	{
		nextMap = PlayerOwner().Level.MissionManager.GetFirstMission(SelectedDifficulty);
	}

	// apply the controllers
	Controller.ApplyControllersToViewports();

	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PlayerOwner().Level );
	if (gProfile != None)
	{
		PlayerOwner().Level.MissionManager.ClearCheckpointData( gProfile );
		class'GameProfile'.Static.UnloadProfile( PlayerOwner().Level, gProfile, true );
	}
	
	if (nextMap == "D08_1030_CLOSEQUARTERS")
		ConsoleCommand("DEMO_LEVEL_START_CQ");
	else if (nextMap == "D15_1130_BOOKENDS")
		ConsoleCommand("DEMO_LEVEL_START_INTRO");
		
	LoadSPMap(nextMap, SelectedDifficulty);
}

function bool LoadWarningAnswer(string answer)
{
	if (answer ~= "YES")
	{
		LaunchChosenChapter();
		return false;
	}

	return true;
}

function StartGame(int difficulty)
{
	local gbx_ScreenQuestion dlg;
	local GameProfile gProfile;
	local string SaveMissionName;

	SelectedDifficulty = difficulty;

	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PlayerOwner().Level );
	if (gProfile != None)
	{
		SaveMissionName = gProfile.SaveMissionName;
		class'GameProfile'.Static.UnloadProfile( PlayerOwner().Level, gProfile );
	}

	if ( bool(ConsoleCommand("SAVEGAMEEXISTS 1")) || (SaveMissionName != "") )	// do we have a saved checkpoint?
	{
		dlg = LaunchQuestionDialog(Controller, StringPromptCheckpoint, "YESNO AREYOUSURE_PROGRESS");
		dlg.OnAnswer = LoadWarningAnswer;
	}
	else
	{
		LaunchChosenChapter();
	}
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// Easy
		case 1:	// Normal
		case 2: // Difficult
		case 3: // Authentic
			StartGame(button);
			return true;
	}

	return false;
}

event SetFocus(GUIComponent Who)
{
	local int i;
	local string prompt;

	Super.SetFocus(Who);

	for (i=0; i<MyComponents.Length; i++)
	{
		if (Who == MyComponents[i])
		{
			prompt = StringDescDifficulty[i];
			break;
		}
	}

	lblDescription.SetCaption(prompt);
}

function bool ScreenOnDrawPre(Canvas C)
{
	if (!bVisible)
		return false;

	if (lblDescription.Caption != "")
	{
		C.DrawColor = Controller.BackgroundBoxColor;
		lblDescription.DrawComponentBackground(C, 3.0, 3.0);
	}

	return Super.ScreenOnDrawPre(C);
}

defaultproperties
{
	LayoutPivotPoint=0.33
	LayoutSpacing=0.01

	MyComponents(0)=cBlockMenuButton
	MyComponents(1)=cBlockMenuButton
	MyComponents(2)=cBlockMenuButton
	MyComponents(3)=cBlockMenuButton

	MyCaptions(0)="Easy"
	MyCaptions(1)="Normal"
	MyCaptions(2)="Difficult"
	MyCaptions(3)="Authentic"

	Begin Object Class=GUILabel Name=cDiffDesc
		StyleName="MenuOptionLabel"
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Center
		DrawMenuState=1
		WinWidth=0.90
		WinHeight=0.25000
		WinLeft=0.05
		WinTop=0.52
		bNeverFocus=true
		bMultiLine=true
		bTransparent=false
	End Object
	lblDescription=cDiffDesc

	ScreenTitle="Choose Difficulty"
	ACaption="Select"

	StringPromptCheckpoint="You are about to begin playing a new chapter but a previously saved checkpoint exists."
	StringDescDifficulty(0)="A soldier can't earn his stripes here, but we're not all meant to be soldiers.  Tactical combat is not required to beat this enemy."
	StringDescDifficulty(1)="New recruits for Earned in Blood apply here.  The Germans keep you occupied in challenging engagements.  This is the minimum difficulty that offers a tactical experience."
	StringDescDifficulty(2)="For seasoned squad leaders.   The Germans are tough-as-nails with deadly accuracy.  Tactical excellence is required."
	StringDescDifficulty(3)="The closest you can get to strapping on a parachute and jumping into France.  Checkpoints and suppression icons are disabled.  For your safety and well-being, the game must be completed on Difficult before attempting this challenge."

}
