class gbx_OptionsControlsPC extends gbx_OptionsScreen;

const NUM_COMMAND_GROUPS = 5;
const NUM_COMMANDS = 35;
const NUM_KEYS = 256;
const MAX_BINDS_PER_COMMAND = 2;

struct KeyBindInfo
{
	var int							KeyIndex;
	var string						KeyName;
};

struct KeyInfo
{
	var bool						bManaged;		// we encountered this key so update its bindings when we save
	var string						ExtraBinds;		// extra binds that must be attached to this key
};

struct CommandGroupKeys
{
	var array<KeyBindInfo>			Keys;
};

struct CommandGroup
{
	var array<int>					Commands;		// index into comand manifest
};


var moSpinListControl						spnCategory;
var Automated gbx_LiveLeaderboardProgress	lblPressPrompt;
var Automated GUIMultiColumnListBox			Bindings;
var gbx_ControllerConfigPCList				BindingsList;

var int										SelectedEditBind;

var KeyInfo									AllKeys[NUM_KEYS];
var CommandGroup							CommandGroups[NUM_COMMAND_GROUPS];
var CommandGroupKeys						CommandBinds[NUM_COMMANDS];				// current edit binding table
var CommandGroupKeys						InitialBinds[NUM_COMMANDS];				// currently active binding table 

var int										CommandBank[NUM_COMMANDS];				// keys in different banks won't affect each other
var string									CommandManifest[NUM_COMMANDS];			// List of known button binding commands
var localized string						CommandFormat[NUM_COMMANDS];			// how to display the binding in the list
var localized string						CommandNames[NUM_COMMANDS];
var localized string						CommandGroupNames[NUM_COMMAND_GROUPS];

var localized string						StringPressKeyPrompt;

Delegate bool OldOnClick(GUIComponent Sender);

// =======================================================================================================================================================
// Initialization
// =======================================================================================================================================================
function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i, j, cmd;

	InitExecution();

	Super.InitComponent(MyController, MyOwner);

	spnCategory = moSpinListControl(MyComponents[0]);
	lblPressPrompt.SetCaption();

	// reset the tab order
	for (i=0; i<MyComponents.Length; i++)
	{
		MyComponents[i].TabOrder = i;
	}

	Bindings.TabOrder = i++;
	hBtnA.TabOrder = i++;
	hBtnB.TabOrder = i++;
	hBtnX.TabOrder = i++;
	hBtnY.TabOrder = i++;
	RemapComponents();

	for (i=0; i<NUM_COMMAND_GROUPS; i++)
	{
		spnCategory.Add(CommandGroupNames[i]);

		for (j=0; j<CommandGroups[i].Commands.Length; j++)
		{
			cmd = CommandGroups[i].Commands[j];
			LoadBindingsForCommand(cmd);
		}
	}

	BindingsList = gbx_ControllerConfigPCList(Bindings.List);

	OldOnClick = BindingsList.OnClick;
	BindingsList.OnClick = BindListClick;

	spnCategory.SetFocus(None);
	spnCategory.SetIndex(0);
}

event Free()
{
	OldOnClick = None;
	Controller.OnNeedRawKeyPress = None;
	Super.Free();
}

function LoadBindingsForCommand(int cmdIndex)
{
	local string s, bindings;
	local int count, key;

	if ((cmdIndex < 0) || (cmdIndex >= NUM_COMMANDS))
		return;

	bindings = ConsoleCommand("FUNCTIONBINDING FUNC=" $CommandManifest[cmdIndex] @"EXACT=0");
	
	count = 0;
	s = ParseTokenDelimited(bindings, ",");
	while ((s != "") && (count < MAX_BINDS_PER_COMMAND))
	{
		key = int(s);

		CommandBinds[cmdIndex].Keys.Length = count+1;
		CommandBinds[cmdIndex].Keys[count].KeyIndex = key;
		CommandBinds[cmdIndex].Keys[count].KeyName = GetNameForKey( key, true );

		InitialBinds[cmdIndex].Keys.Length = count+1;
		InitialBinds[cmdIndex].Keys[count].KeyIndex = key;

		AllKeys[key].bManaged = true;

		s = ParseTokenDelimited(bindings, ",");
		count++;
	}
}

function AddBindingsToList()
{
	local int i, group, cmd, lastIndex;

	if (BindingsList == None)
		return;

	lastIndex = BindingsList.Index;

	BindingsList.Clear();

	group = GetIntOption(0);
	for (i=0; i<CommandGroups[group].Commands.Length; i++)
	{
		cmd = CommandGroups[group].Commands[i];
		BindingsList.AddBinding(CommandNames[cmd], GeneratePrintString(cmd, 0), GeneratePrintString(cmd, 1));
	}

	lastIndex = Min(BindingsList.ItemCount-1, lastIndex);
	BindingsList.SetIndex(lastIndex);
}

// =======================================================================================================================================================
// Page event handlers
// =======================================================================================================================================================
function OnComponentChanged(int button, GUIComponent Sender)
{
	Super.OnComponentChanged(button, Sender);

	AddBindingsToList();
	SelectedEditBind = -1;
}

function bool PageOptionsChanged()
{
	local int i;

	for (i=0; i<NUM_COMMANDS; i++)
	{
		if (BindingChanged(i))
			return true;
	}

	return false;
}

function PageOptionsSave()
{
	local int i;
	local string keyname, binding;

    for (i=0; i<NUM_KEYS; i++)
    {
		if (!AllKeys[i].bManaged)
			continue;

		keyname = GetNameForKey(i);
		binding = GetBindingForKey(i);

		GUILog("Applying keybinding: " $keyname $"=" $binding);
		ConsoleCommand("SETINPUT GAMEPAD_INDEX="$OptionsMenuPagePC.EditPlayerController.Player.GamePadIndex @"KEY="$keyname$" BINDING="$MakeQuotedString(binding));
    }
}

function PageOptionsDefaults()
{
	local int i, cmd;
	local string s, keyname, binding;

	// unbind everything
	for (i=0; i<NUM_COMMANDS; i++)
	{
		CommandBinds[i].Keys.Length = 0;
	}

	// load the default values from defuser
    for (i=NUM_KEYS-1; i>=0; i--)
    {
		keyname = GetNameForKey(i);
		binding = GetConfigString(keyname, "Engine.Input", "DefUser");

		s = ParseKeyBindingToken(binding);
		while (s != "")
		{
			cmd = FindManifestIndex(s);
			if (cmd != -1)
			{
				BindKey(cmd, i);
			}

			s = ParseKeyBindingToken(binding);
		}
	}

	EnableApply(!PageOptionsChanged());
	AddBindingsToList();
}

function bool RawKeyPress(byte NewKey) {return false;}

function OnChangeKey()
{
	Controller.PlayClickSound(EClickSound.CS_Click);

	GotoState('BindingKey');
}

function bool ScreenOnDraw(Canvas C)
{
	if (Bindings.bHasFocus)
	{
		return Super(gbx_ScreenABXY).ScreenOnDraw(C);	// still do the other stuff
	}

	return Super.ScreenOnDraw(C);	// still do the other stuff
}

function bool BindListClick(GUIComponent Sender)
{
	local bool result;

	result = OldOnClick(Sender);

	if (SelectedEditBind == BindingsList.Index)
	{
		GotoState('BindingKey');
	}

	SelectedEditBind = BindingsList.Index;

	return result;
}

function bool SAB_KeyEvent(out byte Key,out byte State,float delta)
{
	if (Bindings.bHasFocus)
	{
		if ((Key == 13) && (State == 3))
		{
			GotoState('BindingKey');
			return true;
		}
		else if ( ((Key == 37) || (Key == 39)) && (State == 1) )
		{
			return spnCategory.MySpinListControl.OnKeyEvent(Key, State, Delta);
		}
	}

	return Super.SAB_KeyEvent( Key, State, delta);
}

// =======================================================================================================================================================
// Binding and unbinding
// =======================================================================================================================================================
function bool KeyIsBound(int cmdIndex, int keyIndex)
{
	local int i;
	local bool result;

	result = false;

	if ((cmdIndex >= 0) && (cmdIndex < NUM_COMMANDS))
	{
		for (i=0; i<CommandBinds[cmdIndex].Keys.Length; i++)
		{
			if (CommandBinds[cmdIndex].Keys[i].KeyIndex == keyIndex)
			{
				result = true;
				break;
			}
		}
	}

	return result;
}

function PrintBinds(int cmdIndex)
{
	local int i;

	GUILog("Printing binds for" @CommandManifest[cmdIndex]);

	for (i=0; i<CommandBinds[cmdIndex].Keys.Length; i++)
	{
		GUILog("--" @CommandBinds[cmdIndex].Keys[i].KeyName);
	}
}

function BindKey(int cmdIndex, int keyIndex)
{
	local int i;

	if ((cmdIndex < 0) || (cmdIndex >= NUM_COMMANDS) || (CommandManifest[cmdIndex] == "") || KeyIsBound(cmdIndex, keyIndex))
		return;
	
	UnbindKeyInBank(keyIndex, CommandBank[cmdIndex]);

	// trim back to 2 binds
	if (CommandBinds[cmdIndex].Keys.Length >= MAX_BINDS_PER_COMMAND)
	{
		CommandBinds[cmdIndex].Keys.Remove(1, CommandBinds[cmdIndex].Keys.Length - (MAX_BINDS_PER_COMMAND-1) );
	}

	// expand and add the key
	CommandBinds[cmdIndex].Keys.Insert(0,1);

	CommandBinds[cmdIndex].Keys[0].KeyIndex = keyIndex;
	CommandBinds[cmdIndex].Keys[0].KeyName = GetNameForKey( CommandBinds[cmdIndex].Keys[i].KeyIndex, true );

	AllKeys[keyIndex].bManaged = true;
}

function UnbindKeyInBank(int keyIndex, int bankIndex)
{
	local int i, j;

	for (i=0; i<NUM_COMMANDS; i++)
	{
		if ((CommandBank[i] != bankIndex) || (CommandManifest[i] == ""))
			continue;

		for (j=0; j<CommandBinds[i].Keys.Length; j++)
		{
			if (CommandBinds[i].Keys[j].KeyIndex == keyIndex)
			{
				CommandBinds[i].Keys.Remove(j,1);
				break;
			}
		}
	}

	AllKeys[keyIndex].bManaged = true;
}

function AppendBindingCommand(out string current, string add)
{
	if (add == "")
		return;

	if (current != "")
		current = current $ " | ";

	current = current $ add;
}

function string GetBindingForKey(int keyIndex)
{
	local int i, j;
	local string result;

	result = "";
	for (i=0; i<NUM_COMMANDS; i++)
	{
		if (CommandManifest[i] == "")
			continue;

		for (j=0; j<CommandBinds[i].Keys.Length; j++)
		{
			if (CommandBinds[i].Keys[j].KeyIndex == keyIndex)
			{
				AppendBindingCommand(result, CommandManifest[i]);
			}
		}
	}

	AppendBindingCommand(result, AllKeys[keyIndex].ExtraBinds);

	return result;
}

// =======================================================================================================================================================
// Futility functions
// =======================================================================================================================================================
function string GetNameForKey(int keyIndex, optional bool bLocalized)
{
	if (bLocalized)
		return ConsoleCommand("LOCALIZEDKEYNAME" @keyIndex);
	else
		return ConsoleCommand("KEYNAME" @keyIndex);
}

function bool BindingChanged(int cmdIndex)
{
	local int i, j;
	local bool bFound;

	if ((cmdIndex < 0) || (cmdIndex >= NUM_COMMANDS))
		return false;

	for (i=0; i<CommandBinds[cmdIndex].Keys.Length; i++)
	{
		bFound = false;
		for (j=0; j<InitialBinds[cmdIndex].Keys.Length; j++)
		{
			if (CommandBinds[cmdIndex].Keys[i].KeyIndex == InitialBinds[cmdIndex].Keys[j].KeyIndex)
			{
				bFound = true;
				break;
			}
		}

		if (!bFound)
			return true;
	}

	for (i=0; i<InitialBinds[cmdIndex].Keys.Length; i++)
	{
		bFound = false;
		for (j=0; j<CommandBinds[cmdIndex].Keys.Length; j++)
		{
			if (InitialBinds[cmdIndex].Keys[i].KeyIndex == CommandBinds[cmdIndex].Keys[j].KeyIndex)
			{
				bFound = true;
				break;
			}
		}

		if (!bFound)
			return true;
	}

	return false;
}

// Extracts the actual key format string a format string token <[command]>
function string KeyFormatStringToManifestString(string mStr, int cmdIndex)
{
	if ((mStr == "") || (Left(mStr,1) != "<") || (cmdIndex < 0) || (cmdIndex >= NUM_COMMANDS))
		return "";

	if (mStr ~= "<KEY>")
	{
		mStr = CommandManifest[cmdIndex];
	}
	else
	{
		mStr = Mid(mStr, 1, Len(mStr)-2);
	}

	return mStr;
}

// finds a format string token <*******> in a string
function string GetKeyFormatString(out string strIn)
{
	local int i1, i2;
	local string result;

	i1 = InStr(strIn, "<");
	i2 = InStr(strIn, ">");
	
	if ((i1 != -1) && (i2 != -1))
	{
		result = Mid(strIn, i1, i2-i1+1);
		strIn = Right(strIn, Len(strIn)-i2-1);
	}

	if (result == "")
		strIn = "";

	return result;
}

// convert a CommandFormat to a printable string for the given command manifest index and slot
function string GeneratePrintString(int cmdIndex, int slot)
{
	local string s, result, keystr, replace;

	if ((cmdIndex < 0) || (cmdIndex >= NUM_COMMANDS))
		return "";

	result = CommandFormat[cmdIndex];
	s = result;

	while (true)
	{
		// parse out a replacement string
		keystr = GetKeyFormatString(s);
		if (keystr == "")
			break;

		// get the manifest name (function name)
		replace = KeyFormatStringToManifestString(keystr, cmdIndex);
		if (replace == "")
		{
			GUILog("WARNING : Empty command manifest for cmdIndex=" $cmdIndex $", keyStr=" $keystr);
			continue;
		}

		// resolve the manifest name to the key bound to this function in the given slot
		replace = GetKeyForFunction(replace, slot);
		if (replace == "")
		{
			// key is unbound... this binding is incomplete
			return "---";
		}

		ReplaceText(result, keystr, replace);
	}

	return result;
}

// locate a function binding in the manifest
function int FindManifestIndex(string strManifestName)
{
	local int i;

	for (i=0; i<NUM_COMMANDS; i++)
	{
		if (CommandManifest[i] ~= strManifestName)
		{
			return i;
		}
	}

	return -1;
}

// returns the key bound to function in strIn in a particular slot
function string GetKeyForFunction(string strIn, int slot)
{
	local int i;

	i = FindManifestIndex(strIn);
	if (i == -1)
		return "";

	if (slot >= CommandBinds[i].Keys.Length)
		return "";

	return CommandBinds[i].Keys[slot].KeyName;
}

function int GetSelectedManifestIndex()
{
	local int group;

	group = GetIntOption(0);
	return CommandGroups[group].Commands[BindingsList.Index];
}

// =======================================================================================================================================================
// =======================================================================================================================================================
// state logic
// =======================================================================================================================================================
// =======================================================================================================================================================
state BindingKey
{
	function BeginState()
	{
		local string s;

		GUILog("BindingKey::BeginState");

		s = StringPressKeyPrompt;
		ReplaceText( s, "<COMMAND>", MakeQuotedString(CommandNames[GetSelectedManifestIndex()]) );

		lblPressPrompt.SetCaption(s);
		lblPressPrompt.Show();
		SetFocus( lblPressPrompt );

		Controller.OnNeedRawKeyPress = RawKeyPress;
		BindingsList.bInBindMode = true;
	}

	function EndState()
	{
		GUILog("BindingKey::EndState");
		Controller.OnNeedRawKeyPress = None;
		BindingsList.bInBindMode = false;

		lblPressPrompt.Hide();
		ResetFocusToBindList();
	}

	function ResetFocusToBindList()
	{
		FocusFirst(None);
		NextControl(FocusedControl);
	}

	function bool RawKeyPress(byte NewKey)
	{
		GUILog("BindingKey::RawKeyPress " @NewKey);
		if (newKey == 27)	// IK_Escape
		{
			GotoState('');
			return true;
		}
		else if ( ((NewKey==236) || (NewKey==237)) && ((GetSelectedManifestIndex()==16) || (GetSelectedManifestIndex()==11)) )
		{
			return true;
		}
		else
		{
			BindKey(GetSelectedManifestIndex(), NewKey);
			EnableApply(!PageOptionsChanged());
			AddBindingsToList();
		}

		GotoState('');
		return true;
	}

	function bool ScreenOnDraw(Canvas C)
	{
		return Super(gbx_ScreenABXY).ScreenOnDraw(C);	// still do the other stuff
	}
}

defaultproperties
{
	ScreenTitle="Controls"
	LayoutPivotPoint=0.17
	LayoutSpacing=0.01
	LayoutPivotStyle=LA_Left_Top

	SelectedEditBind=-1

	Begin Object Class=moSpinListControl Name=cSpinMenuOption2
		bFocusOnWatch=true
		LabelJustification=TXTA_Right
		CaptionWidth=0.45
		ComponentWidth=0.5
		WinWidth=0.90
		WinHeight=0.052000
		WinLeft=0.050
		WinTop=0.28000
		bHeightFromComponent=false
	End Object

	MyComponents(0)=cSpinMenuOption
	MyCaptions(0)="Category"

	CommandGroupNames(0)="Movement"
	CommandGroupNames(1)="Action"
	CommandGroupNames(2)="Squad/Tank Commands"
	CommandGroupNames(3)="Situational Awareness"
	CommandGroupNames(4)="Multiplayer/Menu"

	CommandGroups(0)=(Commands=(0,1,2,3,4,5))
	CommandGroups(1)=(Commands=(6,7,8,9,10,11,12,34))
//	CommandGroups(2)=(Commands=(13,14,15,16,17,18,19,20))
	CommandGroups(2)=(Commands=(13,16,17,18,19,20))
//	CommandGroups(3)=(Commands=(21,22,23,24,25,26,27,28,29,30))
	CommandGroups(3)=(Commands=(26,27,28,29))
//	CommandGroups(4)=(Commands=(31,32,33,34))
	CommandGroups(4)=(Commands=(31,32,33))

// ==================== COMMAND BINDING NAMES ============================
	// movement
	CommandNames(0)="Move Forward"
	CommandNames(1)="Move Backward"
	CommandNames(2)="Strafe Left"
	CommandNames(3)="Strafe Right"
	CommandNames(4)="Jump"
	CommandNames(5)="Crouch Toggle"

	// action
	CommandNames(6)="Fire Weapon"
	CommandNames(7)="Throw Grenade"
	CommandNames(8)="Switch Weapon"
	CommandNames(9)="Melee Attack"
	CommandNames(10)="Zoom Toggle"
	CommandNames(11)="Context Action"
	CommandNames(12)="Toggle Situational Awareness View"

	// squad/tank
	CommandNames(13)="Command Team"
	CommandNames(14)="Move/Fire Command"
	CommandNames(15)="Rush/Assault Command"
	CommandNames(16)="Switch Team/Fall In (hold)"
	CommandNames(17)="Fall In"
	CommandNames(18)="Fall Out"
	CommandNames(19)="Select Assault Team"
	CommandNames(20)="Select Fire Team"

	// situational awareness
	CommandNames(21)="Tilt Camera Up"
	CommandNames(22)="Rotate Camera Left"
	CommandNames(23)="Tilt Camera Down"
	CommandNames(24)="Rotate Camera Right"
	CommandNames(25)="Zoom Toggle"
	CommandNames(26)="Select Next"
	CommandNames(27)="Select Previous"
	CommandNames(28)="Select Objective"
	CommandNames(29)="Select Hartsock"
	CommandNames(30)="Select Team/Switch Team"

	// MP/Menu
	CommandNames(31)="Chat"
	CommandNames(32)="Team Chat"
	CommandNames(33)="Pause"
	CommandNames(34)="Reload"

// ==================== COMMAND BINDING FUNCTIONS ============================
	// movement
	CommandManifest(0)="MoveForward"
	CommandManifest(1)="MoveBackward"
	CommandManifest(2)="StrafeLeft"
	CommandManifest(3)="StrafeRight"
	CommandManifest(4)="Jump"
	CommandManifest(5)="Duck"

	// action
	CommandManifest(6)="Fire"
	CommandManifest(7)="AltFire"
	CommandManifest(8)="ASelectWeapon"
	CommandManifest(9)="MeleeAttack"
	CommandManifest(10)="AZoom"
	CommandManifest(11)="AUse"
	CommandManifest(12)="ActivateOracleKey"

	// squad/tank
	CommandManifest(13)="ACommand"
	CommandManifest(14)=""
	CommandManifest(15)=""
	CommandManifest(16)="UnitSelect"
	CommandManifest(17)="FallInInput"
	CommandManifest(18)="FallOutInput"
	CommandManifest(19)="ASelectUnitAssault"
	CommandManifest(20)="ASelectUnitFire"

	// situational awareness
	CommandManifest(21)=""
	CommandManifest(22)=""
	CommandManifest(23)=""
	CommandManifest(24)=""
	CommandManifest(25)=""
	CommandManifest(26)="NextOracleCamTarget"
	CommandManifest(27)="PrevOracleCamTarget"
	CommandManifest(28)="OracleCamTargetObjective"
	CommandManifest(29)="OracleCamTargetSelf"
	CommandManifest(30)=""

	// MP/Menu
	CommandManifest(31)="Talk"
	CommandManifest(32)="TeamTalk"
	CommandManifest(33)="Pause"
	CommandManifest(34)="ReloadKey"

	CommandBank(26)=1
	CommandBank(27)=1
	CommandBank(28)=1
	CommandBank(29)=1

// ==================== COMMAND BINDING FORMATTING ============================
	// movement
	CommandFormat(0)="<KEY>"
	CommandFormat(1)="<KEY>"
	CommandFormat(2)="<KEY>"
	CommandFormat(3)="<KEY>"
	CommandFormat(4)="<KEY>"
	CommandFormat(5)="<KEY>"

	// action
	CommandFormat(6)="<KEY>"
	CommandFormat(7)="<KEY>"
	CommandFormat(8)="<KEY>"
	CommandFormat(9)="<KEY>"
	CommandFormat(10)="<KEY>"
	CommandFormat(11)="<KEY>"
	CommandFormat(12)="<KEY>"

	// squad/tank
	CommandFormat(13)="Hold <KEY>"
	CommandFormat(14)="Release <ACommand>"
	CommandFormat(15)="Hold <ACommand>, Press <Fire>"
	CommandFormat(16)="<KEY>"
	CommandFormat(17)="<KEY>"
	CommandFormat(18)="<KEY>"
	CommandFormat(19)="<KEY>"
	CommandFormat(20)="<KEY>"

	// situational awareness
	CommandFormat(21)="Hold <MoveForward>"
	CommandFormat(22)="Hold <MoveBackward>"
	CommandFormat(23)="Hold <StrafeLeft>"
	CommandFormat(24)="Hold <StrafeRight>"
	CommandFormat(25)="<AZoom>"
	CommandFormat(26)="<KEY>"
	CommandFormat(27)="<KEY>"
	CommandFormat(28)="<KEY>"
	CommandFormat(29)="<KEY>"
	CommandFormat(30)="<UnitSelect>"

	// MP/Menu
	CommandFormat(31)="<KEY>"
	CommandFormat(32)="<KEY>"
	CommandFormat(33)="<KEY>"
	CommandFormat(34)="<KEY>"

	AllKeys(32)=(bManaged=true,ExtraBinds="Continue")		// IK_Space

	Begin Object class=GUIMultiColumnListBox Name=cBindings
		WinWidth=0.9
		WinHeight=0.54
		WinLeft=0.05
		WinTop=0.22
        bVisibleWhenEmpty=true
        DefaultListClass="GUI.gbx_ControllerConfigPCList"
	End Object
    Bindings=cBindings

	StringPressKeyPrompt="Press a key to bind to <COMMAND> or press ESCAPE to cancel."
	Begin Object Class=gbx_LiveLeaderboardProgress Name=clblPressPrompt
		bVisible=false
		bAcceptsInput=false
		bTabStop=false
		WinWidth=0.500000
		WinHeight=0.40000
		WinLeft=0.250000
		WinTop=0.300000
	End Object
	lblPressPrompt=clblPressPrompt
}
