class gbx_MenuDebug extends gbx_ScreenABXY
	config(Debug);

var Automated GUIListBox					CommandListBox;

var config bool								bEnableDebug;
var config array<string>					Commands;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	InitExecution();

	OnAButtonEvent = OnChooseCommand;
	OnBButtonEvent = OnBack;
	OnXButtonEvent = OpenCheatsMenu;
	OnYButtonEvent = OnExit;
	CommandListBox.List.OnDrawItem	= DrawListItem;
	CommandListBox.List.SelectedImage = None;

	GotoState('Menu');
}

function ExecuteCommand(string cmd)
{
	GUILog("ExecuteCommand(" $cmd $")");
	ConsoleCommand( cmd );
}

function OnChooseCommand()
{
	if (CommandListBox.List.Index != -1)
	{
		ExecuteCommand( CommandListBox.List.GetExtra() );
	}
}

function OnExit()
{
	Controller.CloseAll(false);
}

function OnBack()
{
	BaseOnBButton();
}

function OpenCheatsMenu()
{
	Controller.OpenMenu("GUI.gbx_MenuCheats" );
}

function DrawListItem(Canvas C, int Item, float X, float Y, float W, float H, bool bSelected)
{
	local eMenuState drawState;

	if (Item == -1)
		return;

	if( bSelected )
		drawState = MSAT_Focused;
	else
		drawState = MSAT_Blurry;

	CommandListBox.List.Style.DrawText( C, drawState, X, Y, W, H, TXTA_Center, CommandListBox.List.GetItemAtIndex(Item) );

	if (bSelected)
	{
		W += X;
		X = 0;
		class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, C, X, Y+H, W);
	}
}

function int MapListCompare(GUIListElem ElemA, GUIListElem ElemB)
{
	if (ElemA.item < ElemB.item)
		return -1;
	else if (ElemA.item > ElemB.item)
		return 1;

	return 0;
}

function AddCommand(string cmd, optional string title)
{
	if (title == "")
		CommandListBox.List.Add(cmd,, cmd);
	else
		CommandListBox.List.Add(title,, cmd);
}

// parse a line of the form cmd;title
function ParseDebugCommand(string rawCmd)
{
	local string cmd;

	if (rawCmd == "") return;

	cmd = ParseTokenDelimited(rawCmd, ";");
	if (rawCmd == "")
		AddCommand(cmd, cmd);
	else
		AddCommand(cmd, rawCmd);
}

function AddCommandsFromList(out array<string> list)
{
	local int i;

	for (i=0; i<list.Length; i++)
	{
		ParseDebugCommand(list[i]);
	}
}

state DebugBase
{
	function BeginState()
	{
		if (CommandListBox.ItemCount() > 0)
		{
			CommandListBox.List.SetIndex(0);
			CommandListBox.List.SetTopItem(0);
			SetupAButton("Execute");
		}
		else
			SetupAButton();
	}
}

state Menu extends DebugBase
{
	function BeginState()
	{
		CommandListBox.List.CompareItem = None;
		CommandListBox.List.Clear();
		AddCommandsFromList(Commands);

		Super.BeginState();
	}

	function ExecuteCommand(string cmd)
	{
		if (cmd == "MAP")
		{
			GotoState('MapList');
			return;
		}
		else if (cmd == "RECONNECT")
		{
			cmd = "open "$PlayerOwner().Level.GetLevelFileName();
		}

		Global.ExecuteCommand(cmd);
	}
}

state MapList extends DebugBase
{
	function BeginState()
	{
		local int i;
		local string S;

		CommandListBox.List.Clear();
		Controller.GetMapList("", CommandListBox.List);

		for (i=0; i<CommandListBox.ItemCount(); i++)
		{
			S = Caps(CommandListBox.List.GetItemAtIndex(i));

			CommandListBox.List.SetItemAtIndex(i, S);
			CommandListBox.List.SetExtraAtIndex(i, "open " $S);
		}

		CommandListBox.List.CompareItem = MapListCompare;
		CommandListBox.List.SortList();

		Super.BeginState();
	}

	function OnBack()
	{
		GotoState('Menu');
	}
}

defaultproperties
{
	ScreenTitle="Debug Menu"

	Begin Object class=GUIListBox Name=cProfileList
		WinWidth=0.6
		WinHeight=0.58
		WinLeft=0.20
		WinTop=0.18
        bVisibleWhenEmpty=true
	End Object
	CommandListBox=cProfileList

	YCaption="Exit Menu"
	XCaption="Cheats"
}
