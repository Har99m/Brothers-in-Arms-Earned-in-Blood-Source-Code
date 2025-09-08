class gbx_OptionsControllerConfig extends gbx_OptionsScreen
	config(Presets);


const COMMAND_Count = 20;
const CONTROLS_Count = 20;
const BUTTONS_Count = 16;
const AXIS_Count = 4;
const BUTTONLABEL_Count = 14;
const AXISLABEL_Count = 6;

enum ECommandType
{
	CT_Invalid,
	CT_None,
	CT_Button,
	CT_Axis,
};

struct ControlCommand
{
	var() ECommandType				CommandType;							// type of this command
	var() string					CommandName;							// config-file name of this command
	var() string					CommandExtra;							// extra info that goes along with this command
};

struct ControlBinding
{
	var() ECommandType				ControlType;							// type of this key
	var() string					ControlName;							// config-file name of this key
	var() int						CommandIndex;							// which item in CommandList is this control assigned to?
	var() string					ButtonCommandName;						// commands hard-wired to a particular button
};

struct BindingPreset
{
	var() ECommandType				PresetType;								// type of this preset.
	var() string					PresetName;								// displayed name of this preset
	var() array<string>				PresetCommands;							// one-one mapping to a ControlBinding array
	var() ControlBinding			PresetControlBinding[CONTROLS_Count];
};

struct ControlLabelDef
{
	var() GUIFRect					WinRect;								// position of the on-screen label
	var() int						ControlIndex;							// index of the ControlBinding that's displayed in this label
	var() eTextAlign				TextAlign;
	var() GUILabel					MyLabel;								// ref to an entry in lblControlBindings
};

// controller gfx/overlays
var automated GUIImage				imgController;
var automated GUIImage				imgLTrigger;
var automated GUIImage				imgRTrigger;
var automated GUIImage				imgBackgroundLeft;
var automated GUIImage				imgBackgroundRight;

var localized string				CommandDescNames[COMMAND_Count];
var ControlCommand					CommandList[COMMAND_Count];				// pool of possible commands
var ControlBinding					ControlBindings[CONTROLS_Count];		// current displayed control bindings
var ControlBinding					ActiveBindings[CONTROLS_Count];			// active set of control bindings

// labels
var automated array<GUILabel>		lblControlBindings;
var ControlLabelDef					ButtonBindings[BUTTONLABEL_Count];			// labels viewed in CT_Button mode
var ControlLabelDef					AxisBindings[AXISLABEL_Count];				// labels viewed in CT_Axis mode

// spin controls
var ECommandType					ChangingCommandType;
var moSpinListControl				spnAxisPresets;
var moSpinListControl				spnButtonPresets;


var config array<BindingPreset>		BindingPresets;


var localized string				StrCurrentConfig;
var localized string				StrUnknownCommand;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i, c, presetIndex;

	Super.InitComponent(MyController, MyOwner);

	// get the grigger graphics
	class'GUIHelpLButton'.static.GetTexCoords(self, imgLTrigger.X1, imgLTrigger.Y1, imgLTrigger.X2, imgLTrigger.Y2);
	imgLTrigger.X2 += imgLTrigger.X1;
	imgLTrigger.Y2 += imgLTrigger.Y1;

	class'GUIHelpRButton'.static.GetTexCoords(self, imgRTrigger.X1, imgRTrigger.Y1, imgRTrigger.X2, imgRTrigger.Y2);
	imgRTrigger.X2 += imgRTrigger.X1;
	imgRTrigger.Y2 += imgRTrigger.Y1;

	spnAxisPresets = moSpinListControl(MyComponents[0]);
	spnButtonPresets = moSpinListControl(MyComponents[1]);

	InitPresets();

	InitBinding(ActiveBindings, true);
	InitCommandExtras();
	CopyBindings(ControlBindings, ActiveBindings, CT_None);

	// find the current (active) bindings and select the correct spin list item

	// set up the binding labels
	c = 0;
	for (i=0; i<BUTTONLABEL_Count; i++)
	{
		ButtonBindings[i].MyLabel = lblControlBindings[c];
		ButtonBindings[i].MyLabel.SetWinDims(ButtonBindings[i].WinRect);
		ButtonBindings[i].MyLabel.TextAlign = ButtonBindings[i].TextAlign;
		c++;
	}

	for (i=0; i<AXISLABEL_Count; i++)
	{
		AxisBindings[i].MyLabel = lblControlBindings[c];
		AxisBindings[i].MyLabel.SetWinDims(AxisBindings[i].WinRect);
		AxisBindings[i].MyLabel.TextAlign = AxisBindings[i].TextAlign;
		c++;
	}

	spnAxisPresets.LoseFocus(None);
	spnAxisPresets.SetFocus(None);

	// choose a binding set to display by default
	for (i=1; i<spnButtonPresets.ItemCount(); i++)
	{
		presetIndex = int(spnButtonPresets.MySpinListControl.GetExtraAtIndex(i));
		if (presetIndex != -1)
		{
			if (SameBindings(ActiveBindings, BindingPresets[presetIndex].PresetControlBinding, CT_Button))
				break;
		}
	}

	if (i == spnButtonPresets.ItemCount()) i = 0;
	spnButtonPresets.SetIndex(i);

	for (i=1; i<spnAxisPresets.ItemCount(); i++)
	{
		presetIndex = int(spnAxisPresets.MySpinListControl.GetExtraAtIndex(i));
		if (presetIndex != -1)
		{
			if (SameBindings(ActiveBindings, BindingPresets[presetIndex].PresetControlBinding, CT_Axis))
				break;
		}
	}

	if (i == spnAxisPresets.ItemCount()) i = 0;
	spnAxisPresets.SetIndex(i);

}

function InitBinding(out ControlBinding dst[CONTROLS_Count], optional bool bLookupActive)
{
	local int i;
	local string s;

    for (i=0; i<CONTROLS_Count; i++)
	{
		dst[i].ControlType = ControlBindings[i].ControlType;
		dst[i].ControlName = ControlBindings[i].ControlName;

		if (bLookupActive)
		{
			s = GetActiveCommandForKeyName( dst[i].ControlName, dst[i].ButtonCommandName, dst[i].ControlType );
			dst[i].CommandIndex = FindCommandIndex(s);
			GUILog("InitBinding:" @dst[i].ControlName @"=" @GetCommandBindingString(GetCommandName(dst[i].CommandIndex), dst[i].ButtonCommandName, dst[i].ControlType));
		}
	}
}

function InitCommandExtras()
{
	local int i;

    for (i=0; i<CONTROLS_Count; i++)
	{
		if (ActiveBindings[i].ControlType == CT_Axis)
		{
			CommandList[ ActiveBindings[i].CommandIndex ].CommandExtra = ActiveBindings[i].ButtonCommandName;
		}
	}
}

function InitPresets()
{
	local int preset;

	// first, add entries for the current settings
	spnButtonPresets.Add(StrCurrentConfig,,"-1");
	spnAxisPresets.Add(StrCurrentConfig,,"-1");

	for (preset=0; preset<BindingPresets.Length; preset++)
	{
		BindingPresets[preset].PresetName = Localize("Names",BindingPresets[preset].PresetName,"Presets");

		GUILog("Initializing preset " $BindingPresets[preset].PresetName $", type=" $BindingPresets[preset].PresetType );

		if (InitPresetBinding(BindingPresets[preset].PresetControlBinding, BindingPresets[preset].PresetCommands))
		{
			// add the preset to the proper list
			if (BindingPresets[preset].PresetType == CT_Button)
			{
				GUILog("	Preset added to button list.");

				spnButtonPresets.Add(BindingPresets[preset].PresetName,,String(preset));
			}
			else if (BindingPresets[preset].PresetType == CT_Axis)
			{
				GUILog("	Preset added to axis list.");

				spnAxisPresets.Add(BindingPresets[preset].PresetName,,String(preset));
			}
			else if (BindingPresets[preset].PresetType == CT_None)
			{
				GUILog("	Preset added to both lists.");

				spnButtonPresets.Add(BindingPresets[preset].PresetName,,String(preset));
				spnAxisPresets.Add(BindingPresets[preset].PresetName,,String(preset));
			}
			else
			{
				GUILog("	Preset has invalid type.");
			}
		}
		else
		{
			BindingPresets[preset].PresetType = CT_Invalid;
		}
	}
}

function bool InitPresetBinding(out ControlBinding dst[CONTROLS_Count], array<string> commands)
{
	local int i;

	if (commands.Length != CONTROLS_Count)
	{
		GUILog("	Preset has incorrect number of commands in PresetCommands List.");
		return false;
	}

	// seed the values in the preset
    for (i=0; i<CONTROLS_Count; i++)
    {
        dst[i].ControlType = ControlBindings[i].ControlType;
		dst[i].ControlName = ControlBindings[i].ControlName;
		dst[i].CommandIndex = FindCommandIndex(commands[i]);
    }

	return true;
}

function int FindCommandIndex(out string cmd)
{
	local int i;

	for (i=0; i<COMMAND_Count; i++)
	{
		if (cmd ~= CommandList[i].CommandName)
		{
			cmd = CommandList[i].CommandName;	// keep things uniform so return the exact string also
			return i;
		}
	}

	return -1;
}

function string GetActiveCommandForKeyName(string keyname, out string extraCommands, ECommandType cmdType)
{
	local string s, result;
	local bool bFoundBinding;
	local int i;

	extraCommands = "";
	keyname = OptionsMenuPage.EditPlayerController.ConsoleCommand("KEYBINDING "$keyname);

	if (cmdType == CT_Axis)
	{
		for (i=0; i<COMMAND_Count; i++)
		{
			if (CommandList[i].CommandType == CT_Axis)
			{
				if (ParseCommand(keyname, CommandList[i].CommandName))
				{
					result = CommandList[i].CommandName;
					extraCommands = keyname;
					TrimSpaces(extraCommands);
					break;
				}
			}
		}
	}
	else
	{
		s = ParseKeyBindingToken(keyname);
		while (s != "")
		{
			if (!bFoundBinding)
			{
				if (FindCommandIndex(s) != -1)
				{
					result = s;
					bFoundBinding = true;
					s = "";
				}
			}

			if (s != "")
			{
				if (extraCommands != "")
					extraCommands = extraCommands $ " | ";

				extraCommands = extraCommands $ s;
			}

			s = ParseKeyBindingToken(keyname);
		}
	}

	return result;
}

function CopyBindings(out ControlBinding dst[CONTROLS_Count], ControlBinding src[CONTROLS_Count], ECommandType copyType)
{
    local int i;
    for (i=0; i<CONTROLS_Count; i++)
    {
		if ((copyType == CT_None) || (src[i].ControlType == copyType))
		{
			dst[i].CommandIndex = src[i].CommandIndex;
		}
    }
}

function bool SameBindings(ControlBinding cb1[CONTROLS_Count], ControlBinding cb2[CONTROLS_Count], ECommandType compareType)
{
    local int i;
    for (i=0; i<CONTROLS_Count; i++)
    {
		// if comparing including axis type then ignore entries whose types differ
		if (compareType != CT_None)
		{
			if ((cb1[i].ControlType != compareType) || (cb1[i].ControlType != compareType))
				continue;
		}

		// otherwise, all fields must be the same
        if (cb1[i].CommandIndex != cb2[i].CommandIndex)
        {
            return false;
        }
    }

    return true;
}

function string GetCommandName(int index)
{
	if ((index >= 0) && (index < COMMAND_Count))
		return CommandList[index].CommandName;
	else
		return "";
}

function string GetCommandDesc(int index)
{
	if ((index >= 0) && (index < COMMAND_Count))
		return CommandDescNames[index];
	else
		return StrUnknownCommand;
}

function PopulateBindingstoLabels(ControlBinding src[CONTROLS_Count])
{
    local int i,index;

	for (i=0; i<lblControlBindings.Length; i++)
    {
		lblControlBindings[i].Hide();
	}

//	return;
	if (ChangingCommandType == CT_Axis)
	{
		for (i=0; i<AXISLABEL_Count; i++)
		{
			// binding control index -> command -> desc
			index = src[AxisBindings[i].ControlIndex].CommandIndex;
			AxisBindings[i].MyLabel.SetCaption( GetCommandDesc(index) );
			AxisBindings[i].MyLabel.Show();
		}
	}
	else
	{
		for (i=0; i<BUTTONLABEL_Count; i++)
		{
			// binding control index -> command -> desc
			index = src[ButtonBindings[i].ControlIndex].CommandIndex;
			ButtonBindings[i].MyLabel.SetCaption( GetCommandDesc(index) );
			ButtonBindings[i].MyLabel.Show();
		}
	}
}

function SetupControllerPic()
{
	if (ChangingCommandType == CT_Axis)
	{
		imgController.Y1 = 256;
		imgController.Y2 = 511;
	}
	else
	{
		imgController.Y1 = 0;
		imgController.Y2 = 255;
	}
}

event SetFocus(GUIComponent Who)
{
	Super.SetFocus(Who);

	GUILog("ControllerConfig SetFocus " $Who);
	if (Who == spnAxisPresets)
	{
		ChangingCommandType = CT_Axis;
		spnAxisPresets.SetIndex(spnAxisPresets.GetIndex());
		imgRTrigger.Hide();
		imgLTrigger.Hide();
	}
	else if (Who == spnButtonPresets)
	{
		ChangingCommandType = CT_Button;
		spnButtonPresets.SetIndex(spnButtonPresets.GetIndex());
		imgRTrigger.Show();
		imgLTrigger.Show();
	}

	SetupControllerPic();
}

function OnComponentChanged(int button, GUIComponent Sender)
{
	local int presetIndex;

	presetIndex = -1;
	if (button == 0)
	{
		presetIndex = spnAxisPresets.GetIndex();
		if (presetIndex != -1)
			presetIndex = int(spnAxisPresets.GetExtra());
	}
	else if (button == 1)
	{
		presetIndex = spnButtonPresets.GetIndex();
		if (presetIndex != -1)
			presetIndex = int(spnButtonPresets.GetExtra());
	}
	
	if (presetIndex != -1)
	{
		GUILog("Copying bindings from preset #" $presetIndex $BindingPresets[presetIndex].PresetName);
		CopyBindings(ControlBindings, BindingPresets[presetIndex].PresetControlBinding, ChangingCommandType);
	}
	else
	{
		GUILog("Copying bindings from current settings");
		CopyBindings(ControlBindings, ActiveBindings, ChangingCommandType);
	}

	PopulateBindingstoLabels(ControlBindings);

	Super.OnComponentChanged(button, Sender);
}

function bool PageOptionsChanged()
{
	return !SameBindings(ControlBindings, ActiveBindings, CT_None);
}

function string GetCommandBindingString(string keyname, string extraCommands, ECommandType cmdType)
{
	if (extraCommands != "")
	{
		if (cmdType == CT_Button)
			keyname = keyname @"|" @extraCommands;
		else if (cmdType == CT_Axis)
			keyname = keyname @extraCommands;
	}

	return keyname;
}

function PageOptionsSave()
{
	local int i;
	local string keyname, binding;

    for (i=0; i<CONTROLS_Count; i++)
    {
        keyname = ControlBindings[i].ControlName;
		if (ControlBindings[i].ControlType == CT_Axis)
			binding = GetCommandBindingString(GetCommandName(ControlBindings[i].CommandIndex), CommandList[ControlBindings[i].CommandIndex].CommandExtra, ControlBindings[i].ControlType);
		else
			binding = GetCommandBindingString(GetCommandName(ControlBindings[i].CommandIndex), ActiveBindings[i].ButtonCommandName, ControlBindings[i].ControlType);

		GUILog("Applying keybinding: " $keyname $"=" $binding);
		OptionsMenuPage.EditPlayerController.ConsoleCommand("SETINPUT GAMEPAD_INDEX="$OptionsMenuPage.EditPlayerController.Player.GamePadIndex @"KEY="$keyname$" BINDING="$MakeQuotedString(binding));
    }
}

function PageOptionsDefaults()
{
	local ECommandType oldCmdType;

	oldCmdType = ChangingCommandType;

	ChangingCommandType = CT_Axis;
	spnAxisPresets.SetIndex(1);

	ChangingCommandType = CT_Button;
	spnButtonPresets.SetIndex(1);

	ChangingCommandType = oldCmdType;
	PopulateBindingstoLabels(ControlBindings);
}

defaultproperties
{
	ScreenTitle="Controls"
	LayoutPivotPoint=0.17
	LayoutSpacing=0.01
	LayoutPivotStyle=LA_Left_Top

	ChangingCommandType=CT_Axis
	MyComponents(0)=cSpinMenuOption
	MyComponents(1)=cSpinMenuOption

	MyCaptions(0)="Thumbstick Controls"
	MyCaptions(1)="Button Controls"

	CommandList(0)=(CommandType=CT_Button,CommandName="Jump")
	CommandList(1)=(CommandType=CT_Button,CommandName="MeleeAttack")
	CommandList(2)=(CommandType=CT_Button,CommandName="AUse")
	CommandList(3)=(CommandType=CT_Button,CommandName="AltFire")
	CommandList(4)=(CommandType=CT_Button,CommandName="ASelectWeapon")
	CommandList(5)=(CommandType=CT_Button,CommandName="UnitSelect")
	CommandList(6)=(CommandType=CT_Button,CommandName="ACommand")
	CommandList(7)=(CommandType=CT_Button,CommandName="Fire")
	CommandList(8)=(CommandType=CT_Button,CommandName="FallOutInput")
	CommandList(9)=(CommandType=CT_Button,CommandName="FallInInput")
	CommandList(10)=(CommandType=CT_Button,CommandName="ASelectUnitFire")
	CommandList(11)=(CommandType=CT_Button,CommandName="ASelectUnitAssault")
	CommandList(12)=(CommandType=CT_Button,CommandName="ShowMenu")
	CommandList(13)=(CommandType=CT_Button,CommandName="ActivateOracle")
	CommandList(14)=(CommandType=CT_Button,CommandName="Duck")
	CommandList(15)=(CommandType=CT_Button,CommandName="AZoom")
	CommandList(16)=(CommandType=CT_Axis,CommandName="Axis aStrafe")
	CommandList(17)=(CommandType=CT_Axis,CommandName="Axis aBaseY")
	CommandList(18)=(CommandType=CT_Axis,CommandName="Axis aBaseX")
	CommandList(19)=(CommandType=CT_Axis,CommandName="Axis aLookup")

	CommandDescNames(0)="Jump"
	CommandDescNames(1)="Melee"
	CommandDescNames(2)="Reload / Context Use"
	CommandDescNames(3)="Throw Grenade"
	CommandDescNames(4)="Select Weapon"
	CommandDescNames(5)="Select Unit"
	CommandDescNames(6)="Command Unit"
	CommandDescNames(7)="Fire"
	CommandDescNames(8)="Fall Out"
	CommandDescNames(9)="Fall In"
	CommandDescNames(10)="Select Fire Team"
	CommandDescNames(11)="Select Assault / Tank Team"
	CommandDescNames(12)="Pause Menu"
	CommandDescNames(13)="Situational Awareness"
	CommandDescNames(14)="Crouch"
	CommandDescNames(15)="Zoom"
	CommandDescNames(16)="Strafe"
	CommandDescNames(17)="Move Foward / Back"
	CommandDescNames(18)="Turn"
	CommandDescNames(19)="Look Up / Down"

	ControlBindings(0)=(ControlType=CT_Button,ControlName="Joy1",CommandIndex=0)	// A
	ControlBindings(1)=(ControlType=CT_Button,ControlName="Joy2",CommandIndex=0)	// B
	ControlBindings(2)=(ControlType=CT_Button,ControlName="Joy3",CommandIndex=0)	// X
	ControlBindings(3)=(ControlType=CT_Button,ControlName="Joy4",CommandIndex=0)	// Y
	ControlBindings(4)=(ControlType=CT_Button,ControlName="Joy5",CommandIndex=0)	// Black
	ControlBindings(5)=(ControlType=CT_Button,ControlName="Joy6",CommandIndex=0)	// white
	ControlBindings(6)=(ControlType=CT_Button,ControlName="Joy7",CommandIndex=0)	// L-Trigger
	ControlBindings(7)=(ControlType=CT_Button,ControlName="Joy8",CommandIndex=0)	// R-Trigger
	ControlBindings(8)=(ControlType=CT_Button,ControlName="Joy9",CommandIndex=0)	// D-Up
	ControlBindings(9)=(ControlType=CT_Button,ControlName="Joy10",CommandIndex=0)	// D-Down
	ControlBindings(10)=(ControlType=CT_Button,ControlName="Joy11",CommandIndex=0)	// D-Left
	ControlBindings(11)=(ControlType=CT_Button,ControlName="Joy12",CommandIndex=0)	// D-Right
	ControlBindings(12)=(ControlType=CT_Button,ControlName="Joy13",CommandIndex=0)	// start
	ControlBindings(13)=(ControlType=CT_Button,ControlName="Joy14",CommandIndex=0)	// back
	ControlBindings(14)=(ControlType=CT_Button,ControlName="Joy15",CommandIndex=0)	// L-Thumb Click
	ControlBindings(15)=(ControlType=CT_Button,ControlName="Joy16",CommandIndex=0)	// R-Thumb Click
	ControlBindings(16)=(ControlType=CT_Axis,ControlName="JoyX",CommandIndex=0)
	ControlBindings(17)=(ControlType=CT_Axis,ControlName="JoyY",CommandIndex=0)
	ControlBindings(18)=(ControlType=CT_Axis,ControlName="JoyU",CommandIndex=0)
	ControlBindings(19)=(ControlType=CT_Axis,ControlName="JoyV",CommandIndex=0)

	Begin Object Class=GUILabel Name=clblControllerButton
		StyleName="TextLabel"
		TextAlign=TXTA_Left
		TextAlignV=TXTA_Center
		DrawMenuState=1
		bAcceptsInput=false
		bMultiline=true
		bNeverFocus=true
		bTabStop=false
		WinWidth=0.400000
		WinHeight=0.0350000
		WinLeft=0.0875000
		WinTop=0.7700000
		RenderWeight=0.5
		bClientBounded=false
		bForceCaps=true
	End Object
	lblControlBindings(0)=clblControllerButton
	lblControlBindings(1)=clblControllerButton
	lblControlBindings(2)=clblControllerButton
	lblControlBindings(3)=clblControllerButton
	lblControlBindings(4)=clblControllerButton
	lblControlBindings(5)=clblControllerButton
	lblControlBindings(6)=clblControllerButton
	lblControlBindings(7)=clblControllerButton
	lblControlBindings(8)=clblControllerButton
	lblControlBindings(9)=clblControllerButton
	lblControlBindings(10)=clblControllerButton
	lblControlBindings(11)=clblControllerButton
	lblControlBindings(12)=clblControllerButton
	lblControlBindings(13)=clblControllerButton
	lblControlBindings(14)=clblControllerButton
	lblControlBindings(15)=clblControllerButton
	lblControlBindings(16)=clblControllerButton
	lblControlBindings(17)=clblControllerButton
	lblControlBindings(18)=clblControllerButton
	lblControlBindings(19)=clblControllerButton

	Begin Object Class=GUIImage Name=cimgController
		Image=Material't_interface_mb.HUD.xbox_controller_b'
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		ImageRenderStyle=MSTY_Alpha
		X1=0
		Y1=0
		X2=389
		Y2=256
		WinLeft=0.19609375
//		WinTop=0.27
//		WinHeight=0.53333
		WinTop=0.295
		WinHeight=0.48
		WinWidth=0.6078125
		RenderWeight=0.4
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
	End Object
	imgController=cimgController

	Begin Object Class=GUIImage Name=cimgBackgroundLeft
		Image=Material't_interface_mb.HUD.controller_bg'
		ImageColor=(R=13,G=5,B=8,A=220)
		ImageStyle=ISTY_Scaled
		ImageRenderStyle=MSTY_Alpha
		X1=0
		Y1=0
		X2=275
		Y2=256
		WinLeft=-0.03
		WinTop=0.295
		WinHeight=0.48
		WinWidth=0.43
		RenderWeight=0.3
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
	End Object
	imgBackgroundLeft=cimgBackgroundLeft

	Begin Object Class=GUIImage Name=cimgBackgroundRight
		Image=Material't_interface_mb.HUD.controller_bg'
		ImageColor=(R=13,G=5,B=8,A=220)
		ImageStyle=ISTY_Scaled
		ImageRenderStyle=MSTY_Alpha
		X1=275
		Y1=0
		X2=0
		Y2=256
		WinLeft=0.6
		WinTop=0.295
		WinHeight=0.48
		WinWidth=0.43
		RenderWeight=0.3
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
	End Object
	imgBackgroundRight=cimgBackgroundRight

	Begin Object Class=GUIImage Name=cimgLTrigger
		Image=Material't_interface_mb.hud.xbox_button_art'
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		ImageRenderStyle=MSTY_Alpha
		X1=0
		Y1=0
		X2=0
		Y2=0
		WinLeft=0.41
		WinTop=0.31
		WinHeight=0.048
		WinWidth=0.05
		RenderWeight=0.5
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
	End Object
	imgLTrigger=cimgLTrigger

	Begin Object Class=GUIImage Name=cimgRTrigger
		Image=Material't_interface_mb.hud.xbox_button_art'
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		ImageRenderStyle=MSTY_Alpha
		X1=0
		Y1=0
		X2=0
		Y2=0
		WinLeft=0.54
		WinTop=0.31
		WinHeight=0.048
		WinWidth=0.05
		RenderWeight=0.5
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
	End Object
	imgRTrigger=cimgRTrigger

//	ButtonBindings(0)=(WinRect=(fL=0.0375,fT=0.6625,fW=0.046875,fH=0.035), )
//	ButtonBindings(0)=(WinRect=(fL=0.0375,fT=0.6625,fW=0.046875,fH=0.035), )

	// left side: left trigger, back, start, dpad (up, down, left, right)
	ButtonBindings(0)=(WinRect=(fL=0.0375,fT=0.305,fW=0.24,fH=0.067),ControlIndex=6,TextAlign=TXTA_Right)
	ButtonBindings(1)=(WinRect=(fL=0.0375,fT=0.372,fW=0.24,fH=0.067),ControlIndex=13,TextAlign=TXTA_Right)
	ButtonBindings(2)=(WinRect=(fL=0.0375,fT=0.439,fW=0.24,fH=0.067),ControlIndex=12,TextAlign=TXTA_Right)
	ButtonBindings(3)=(WinRect=(fL=0.0375,fT=0.506,fW=0.24,fH=0.067),ControlIndex=8,TextAlign=TXTA_Right)
	ButtonBindings(4)=(WinRect=(fL=0.0375,fT=0.573,fW=0.24,fH=0.067),ControlIndex=9,TextAlign=TXTA_Right)
	ButtonBindings(5)=(WinRect=(fL=0.0375,fT=0.64,fW=0.24,fH=0.067),ControlIndex=10,TextAlign=TXTA_Right)
	ButtonBindings(6)=(WinRect=(fL=0.0375,fT=0.707,fW=0.24,fH=0.067),ControlIndex=11,TextAlign=TXTA_Right)

	// right side: right trigger, x, y, b, a, black, white
	ButtonBindings(7)=(WinRect=(fL=0.7225,fT=0.305,fW=0.24,fH=0.067),ControlIndex=7,TextAlign=TXTA_Left)
	ButtonBindings(8)=(WinRect=(fL=0.7225,fT=0.372,fW=0.24,fH=0.067),ControlIndex=2,TextAlign=TXTA_Left)
	ButtonBindings(9)=(WinRect=(fL=0.7225,fT=0.439,fW=0.24,fH=0.067),ControlIndex=3,TextAlign=TXTA_Left)
	ButtonBindings(10)=(WinRect=(fL=0.7225,fT=0.506,fW=0.24,fH=0.067),ControlIndex=1,TextAlign=TXTA_Left)
	ButtonBindings(11)=(WinRect=(fL=0.7225,fT=0.573,fW=0.24,fH=0.067),ControlIndex=0,TextAlign=TXTA_Left)
	ButtonBindings(12)=(WinRect=(fL=0.7225,fT=0.64,fW=0.24,fH=0.067),ControlIndex=4,TextAlign=TXTA_Left)
	ButtonBindings(13)=(WinRect=(fL=0.7225,fT=0.707,fW=0.24,fH=0.067),ControlIndex=5,TextAlign=TXTA_Left)

	// left side: X, Y, click
	AxisBindings(0)=(WinRect=(fL=0.0375,fT=0.305,fW=0.24,fH=0.067),ControlIndex=17,TextAlign=TXTA_Right)
	AxisBindings(1)=(WinRect=(fL=0.0375,fT=0.372,fW=0.24,fH=0.067),ControlIndex=16,TextAlign=TXTA_Right)
	AxisBindings(2)=(WinRect=(fL=0.0375,fT=0.439,fW=0.24,fH=0.067),ControlIndex=14,TextAlign=TXTA_Right)

	// right side: click, X, Y
	AxisBindings(3)=(WinRect=(fL=0.7225,fT=0.305,fW=0.24,fH=0.067),ControlIndex=19,TextAlign=TXTA_Left)
	AxisBindings(4)=(WinRect=(fL=0.7225,fT=0.372,fW=0.24,fH=0.067),ControlIndex=18,TextAlign=TXTA_Left)
	AxisBindings(5)=(WinRect=(fL=0.7225,fT=0.439,fW=0.24,fH=0.067),ControlIndex=15,TextAlign=TXTA_Left)

//	BindingPresets(0)=(PresetName="Default Button",PresetCommands=("AJump","AMelee","AUse","AGrenade","ASelectWeapon","ASelectUnit","ACommand","AFire","AFallOut","AFallIn","ASelectUnitFire","ASelectUnitAssault","ShowMenu","AActivateOracle","Duck","AZoom","AStickStrafe","AStickMove","AStickTurn","AStickLook"))

	StrCurrentConfig="Current"
	StrUnknownCommand="Unrecognized"
}
