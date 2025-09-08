class gbx_MenuCheats extends gbx_MenuLayoutScreen
	config(User);

/*
CheatCommand:
"CON:<cmd>" simply executes a console command.
"INT:<key>" executes an internal action by keyname.
"VAR:<object> <variable> <value>" uses set/get to edit a value.
*/
struct CheatInfo_s
{
	var int									UnlockExtra;	// extra that unlocks this item (0-based index into extras.ini array) -1 is a secret cmd
	var string								CheatCommand;
};

var Automated GUILabel						lblNoCheats;
var array<CheatInfo_s>						CheatCommands;
var int										NumCheatsUnlocked;

var array<eXControllerCodes>				InputMatch;
var array<eXControllerCodes>				Input;
var config bool								bAltLayout;

var localized string						StringNoCheats;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i;
	local GameProfile gProfile;

	Super.InitComponent(MyController, MyOwner);

	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PlayerOwner().Level );
	GUILog("gbx_MenuCheats::InitComponent gProfile = " $gProfile $" name=" $gProfile.GetGameName());

	// seed the captions for the buttons
	NumCheatsUnlocked = 0;
	for (i=0; i<MyComponents.Length; i++)
	{
		MyComponents[i].Hide();
	}

	for (i=0; i<CheatCommands.Length; i++)
	{
		NumCheatsUnlocked += AddCheat(gProfile, i);
	}

	DoComponentLayout();

	class'GameProfile'.Static.UnloadProfile( PlayerOwner().Level, gProfile );

	if (NumCheatsUnlocked == 0)
	{
		lblNoCheats.SetCaption(StringNoCheats);
	}
}

function int AddCheat(GameProfile gProfile, int CheatIndex)
{
	local int chapter, medal, result;

	result = 0;
	if (CheatIndex >= MyComponents.Length)
		return result;

	GUILog("gbx_MenuCheats: Cheat=" $CheatCommands[CheatIndex].CheatCommand);
	if (CheatCommands[CheatIndex].CheatCommand == "")
		return result;

	if (CheatCommands[CheatIndex].UnlockExtra == -1)
	{
		if (bAltLayout)
		{
			result = 1;
		}
		else if( gProfile.GameName == "DuvalMagic" && CheatCommands[CheatIndex].CheatCommand == "CON:refreshhealth" )
		{
			result = 1;
		}
	}
	else if (CheatCommands[CheatIndex].UnlockExtra < 80)
	{
		chapter = CheatCommands[CheatIndex].UnlockExtra / 4;
		medal = CheatCommands[CheatIndex].UnlockExtra % 4;

		if (gProfile.CompletedMissionDifficulty(chapter, EDifficulty(medal)))
			result = 1;
	}

	if (result != 0)
		MyComponents[CheatIndex].Show();

	return result;
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	local string cmd, s;

	if (NumCheatsUnlocked != 0)
	{
	cmd = CheatCommands[button].CheatCommand;
	if (ParseCommand(cmd,"CON:"))
	{
		ConsoleCommand(cmd);
	}
	else if (ParseCommand(cmd,"VARBOOL:"))
	{
		// TODO: gah, doesn't quite work; "get" doesn't return its value properly :/
		s = ConsoleCommand("GET" @cmd);
		GUILog("GET" @cmd @" = " $s);

		if (int(s) == 1)
			ConsoleCommand("SET" @cmd @"0");
		else
			ConsoleCommand("SET" @cmd @"1");
	}
	else if (ParseCommand(cmd,"INT:"))
	{
		if (cmd ~= "Slomo")
		{
			if (PlayerOwner().Level.Game.GameSpeed != 0.2)
				ConsoleCommand("Slomo 0.2");
			else
				ConsoleCommand("Slomo 1.0");
		}
		else if (cmd ~= "Fast")
		{
			if (PlayerOwner().Level.Game.GameSpeed != 4.0)
				ConsoleCommand("Slomo 4.0");
			else
				ConsoleCommand("Slomo 1.0");
		}
		else if (cmd ~= "FPS")
		{
			if (Controller.GetEngine().bShowFramerate == 0)
				Controller.GetEngine().bShowFramerate = 1;
			else
				Controller.GetEngine().bShowFramerate = 0;
		}
	}
	}

	return true;
}

function HandleInput(eXControllerCodes iCode)
{
	local int i;

	if (bAltLayout)
		return;

	i = Input.Length;
	if (i >= InputMatch.Length)
	{
		Input.Remove(0,1);
	}
	else
	{
		Input.Length = i + 1;
	}

	Input[i] = iCode;

	if (Input.Length == InputMatch.Length)
	{
		for (i=0; i<InputMatch.Length; i++)
		{
			if (InputMatch[i] != Input[i])
				return;
		}

		GUILog("HandleInput: Unlocked!");
		bAltLayout = true;
		SaveConfig();
		ConsoleCommand("LOADSAVE PROFILE UPDATENAMED NAME=" $MakeQuotedString(class'gbx_ProfileManager'.Static.GetProfileForController(self, 0)));
	}
}

function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
{
/*
	if (!bAltLayout)
	{
		switch(iCode)
		{
		case XC_PadUp: 
		case XC_PadDown:
		case XC_PadLeft:
		case XC_PadRight:
			HandleInput(iCode);
		}
	}
*/
	return Super.SAB_OnXControllerEvent(Id, iCode);
}

defaultproperties
{
	ScreenTitle="Cheats Menu"
	LayoutSpacing=0.00
	bAltLayout=false

	MyComponents(0)=cBtnOption
	MyComponents(1)=cBtnOption
	MyComponents(2)=cBtnOption
	MyComponents(3)=cBtnOption
	MyComponents(4)=cBtnOption
	MyComponents(5)=cBtnOption
	MyComponents(6)=cBtnOption
	MyComponents(7)=cBtnOption
	MyComponents(8)=cBtnOption
	MyComponents(9)=cBtnOption
	MyComponents(10)=cBtnOption

	MyCaptions(0)="Old Movie"
	MyCaptions(1)="Infinite Ammunition"
	MyCaptions(2)="Super Squad"
	MyCaptions(3)="Refresh Health"

	CheatCommands(0)=(UnlockExtra=64,CheatCommand="CON:oldmovie")
	CheatCommands(1)=(UnlockExtra=65,CheatCommand="CON:unloaded")
	CheatCommands(2)=(UnlockExtra=67,CheatCommand="CON:supersquad")
	CheatCommands(3)=(UnlockExtra=-1,CheatCommand="CON:refreshhealth")

	Begin Object Class=GUILabel Name=clblNoCheats
		StyleName="MenuOptionCaption"
		DrawMenuState=1
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Center
		bAcceptsInput=false
		bMultiLine=true
		bTabStop=false
		bNeverFocus=true
		WinWidth=0.800000
		WinHeight=0.15000
		WinLeft=0.100000
		WinTop=0.4000000
	End Object
	lblNoCheats=clblNoCheats
	StringNoCheats="You have no cheats unlocked.  See the extras menu to see what extras you have unlocked."

	InputMatch=(XC_PadLeft,XC_PadLeft,XC_PadLeft,XC_PadLeft)
}
