class gbxWindowDebugClient extends UWindowDialogClientWindow;


var gbxWindowListBox			CommandListControl;
var gbxDebugMapListCW			MapListControl;
var gbxDebugServerListCW		ServerListControl;
var gbxDebugBrightnessCW		BrightnessControl;

var int m_nSelectedIdx;
var int ScrollPos;
var bool bIgnoreNextEscape;
var int splitscreen_index;


function Created()
{
	CommandListControl = gbxWindowListBox(CreateWindow(class'gbxWindowListBox', 0, 0, WinWidth, WinHeight));

	MapListControl = gbxDebugMapListCW(CreateWindow(class'gbxDebugMapListCW', 0, 0, WinWidth, WinHeight));
	MapListControl.HideWindow();

	ServerListControl = gbxDebugServerListCW(CreateWindow(class'gbxDebugServerListCW', 0, 0, WinWidth, WinHeight));
	ServerListControl.HideWindow();

	BrightnessControl = gbxDebugBrightnessCW(CreateWindow(class'gbxDebugBrightnessCW', 0, 0, WinWidth, WinHeight));
	BrightnessControl.HideWindow();

	Cursor = Root.NormalCursor;
	bIgnoreNextEscape = false;

	splitscreen_index = -1;  // set to invalid value at first
}

function ShowWindow()
{
	local gbxWindowListBoxItem	aSelected;
	local PlayerController		anOwner;

	Super.ShowWindow();

	anOwner = GetPlayerOwner();

	if (anOwner == None)
		return;

	CommandListControl.ClearList();

	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Select Map"));
	aSelected.HelpText = "Map";
	CommandListControl.SetSelectedItem( aSelected );
	CommandListControl.VertSB.Show(0);
	m_nSelectedIdx = 0;

	ScrollPos = 0;

	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("god"));
	aSelected.HelpText = "god";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("ghost"));
	aSelected.HelpText = "ghost";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("walk"));
	aSelected.HelpText = "walk";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("ver"));
	aSelected.HelpText = "ver";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("slomo 4"));
	aSelected.HelpText = "slomo 4";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("slomo 1"));
	aSelected.HelpText = "slomo 1";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("slomo 0.2"));
	aSelected.HelpText = "slomo 0.2";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("loaded"));
	aSelected.HelpText = "loaded";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Assault Interface"));
	aSelected.HelpText = "ToggleAssaultInterface";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Suppression Icons"));
	aSelected.HelpText = "ToggleSuppressionIcons";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Aim Assist"));
	aSelected.HelpText = "ToggleAimAssist";	
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Crosshair"));
	aSelected.HelpText = "ToggleCrosshair";	
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Show/Hide HUD"));
	aSelected.HelpText = "ToggleShowHUD";	
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Command Ring Style"));
	aSelected.HelpText = "ToggleCommandRing";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Reconnect"));
	aSelected.HelpText = "open "$GetPlayerOwner().GetURLMap();
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Invert YAxis True"));
	aSelected.HelpText = "set input JoyV Axis aLookup SpeedBase=1.0 DeadZone=0.25 MaxSpeedThreshold=1.0 SmoothingExponent=2.5 Invert=-1";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Invert YAxis False"));
	aSelected.HelpText = "set input JoyV Axis aLookup SpeedBase=1.0 DeadZone=0.25 MaxSpeedThreshold=1.0 SmoothingExponent=2.5 Invert=1";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Stat FPS"));
	aSelected.HelpText = "stat fps";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Stat Audio"));
	aSelected.HelpText = "stat audio";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Stat Player"));
	aSelected.HelpText = "stat player";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Stat None"));
	aSelected.HelpText = "stat none";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Toggle Client Msgs"));
	aSelected.HelpText = "ToggleClientMessages";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("ShowPathNodes"));
	aSelected.HelpText = "showpathnodes";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Adjust Brightness/Gamma/Contrast"));
	aSelected.HelpText = "AdjustBrightness";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Toggle Defense Difficulty"));
	aSelected.HelpText = "ToggleDefenseDifficulty";
	if (Root.bIsConsole)
	{
		aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Add Splitscreen"));
		aSelected.HelpText = "addsplit";
	}
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Create ListenServer"));
	aSelected.HelpText = "ListenServerMap";
	aSelected = gbxWindowListBoxItem(CommandListControl.AddItem("Connect to ListenServer"));
	aSelected.HelpText = "ConnectListenServer";
}

function NextListItem()
{
	local	int	nCount;
	local UWindowListBoxItem	aSelected;

	nCount = CommandListControl.Count();

	m_nSelectedIdx++;
	if (m_nSelectedIdx >= nCount)
		m_nSelectedIdx--;
	else
	{
		aSelected = CommandListControl.GetItemAtIdx( m_nSelectedIdx );
		CommandListControl.SetSelectedItem( aSelected );
		ScrollPos++;
		if ((CommandListControl.ItemHeight * ScrollPos) > (WinHeight - CommandListControl.ItemHeight))
		{
			ScrollPos--;
			CommandListControl.VertSB.Scroll(1);
		}
	}
}

function PrevListItem()
{
	local	int	nCount;
	local UWindowListBoxItem	aSelected;

	nCount = CommandListControl.Count();

	m_nSelectedIdx--;
	if (m_nSelectedIdx < 0)
		m_nSelectedIdx++;
	else
	{
		aSelected = CommandListControl.GetItemAtIdx( m_nSelectedIdx );
		CommandListControl.SetSelectedItem( aSelected );
		ScrollPos--;
		if ((CommandListControl.ItemHeight * ScrollPos) < 0)
		{
			ScrollPos++;
			CommandListControl.VertSB.Scroll(-1);
		}
	}
}

function ExecDebugCommand()
{
	local UWindowListBoxItem aSelected;
	local string command;

	aSelected = CommandListControl.GetItemAtIdx( m_nSelectedIdx );

	if (aSelected.HelpText == "Map")
	{
		Root.fDelayTime = 0.5f;  // don't allow 'enter' key for a short amount of time (debounce)
		Root.fAutoRepeatTime = 1.0f;
		CommandListControl.HideWindow();
		MapListControl.LoadMapList();
		MapListControl.ShowWindow();
		MapListControl.BringToFront();
	}
	else if (aSelected.HelpText == "ListenServerMap")
	{
		Root.fDelayTime = 0.5f;  // don't allow 'enter' key for a short amount of time (debounce)
		Root.fAutoRepeatTime = 1.0f;
		CommandListControl.HideWindow();
		MapListControl.bStartListenServer = true;
		MapListControl.LoadMapList();
		MapListControl.ShowWindow();
		MapListControl.BringToFront();
	}
	else if (aSelected.HelpText == "ConnectListenServer")
	{
		CommandListControl.HideWindow();
		ServerListControl.LoadServerList();
		ServerListControl.ShowWindow();
		ServerListControl.BringToFront();
	}
	else if (aSelected.HelpText == "AdjustBrightness")
	{
		CommandListControl.HideWindow();
		BrightnessControl.ShowWindow();
		BrightnessControl.BringToFront();
	}
	else if (aSelected.HelpText == "addsplit")
	{
		HideWindow();
		Root.CloseActiveWindow();
		GotoState('');

		if (splitscreen_index < 4)
		{
			command = "addsplit index=" $ splitscreen_index;
			splitscreen_index++;

			if( !Root.ConsoleCommand( command ) )
				Message( Localize("Errors","Exec","Core"), 6.0 );
		}
	}
	else
	{
		HideWindow();
		Root.CloseActiveWindow();
		GotoState('');

		if( !Root.ConsoleCommand( aSelected.HelpText ) )
			Message( Localize("Errors","Exec","Core"), 6.0 );
	}
}

function bool KeyEvent( out EInputKey Key, out EInputAction Action, FLOAT Delta )
{
	local bool	fReturn;

	if (bIgnoreNextEscape)
	{
		bIgnoreNextEscape = false;
		Action = IST_None;
	}

	if (MapListControl.bWindowVisible)
	{
		fReturn = MapListControl.KeyEvent( Key, Action, Delta );

		// check if key is controller 'A' or controller 'Right Trigger' or keyboard Enter key
		if ((Action == IST_Press) && ((Key == IK_Joy1) || (Key == IK_Joy8) || (Key == IK_Enter)))
		{
			MapListControl.HideWindow();
			CommandListControl.ShowWindow();
			CommandListControl.BringToFront();
		}
		else if ((Action == IST_Press) && ((Key == IK_Escape) || (Key == IK_Joy13)))
		{
			MapListControl.HideWindow();
			CommandListControl.ShowWindow();
			CommandListControl.BringToFront();
			Action = IST_None;  // prevent parent window from acting on this key
			bIgnoreNextEscape = true;
		}

		return fReturn;
	}
	else if (ServerListControl.bWindowVisible)
	{
		fReturn = ServerListControl.KeyEvent( Key, Action, Delta );

		// check if key is controller 'A' or controller 'Right Trigger' or keyboard Enter key
		if ((Action == IST_Press) && ((Key == IK_Joy1) || (Key == IK_Joy8) || (Key == IK_Enter)))
		{
			ServerListControl.HideWindow();
			CommandListControl.ShowWindow();
			CommandListControl.BringToFront();
		}
		else if ((Action == IST_Press) && ((Key == IK_Escape) || (Key == IK_Joy13)))
		{
			ServerListControl.HideWindow();
			CommandListControl.ShowWindow();
			CommandListControl.BringToFront();
			Action = IST_None;  // prevent parent window from acting on this key
			bIgnoreNextEscape = true;
		}

		return fReturn;
	}
	else if (BrightnessControl.bWindowVisible)
	{
		fReturn = BrightnessControl.KeyEvent( Key, Action, Delta );

		if ((Action == IST_Press) && ((Key == IK_Escape) || (Key == IK_Joy13)))
		{
			BrightnessControl.HideWindow();
			CommandListControl.ShowWindow();
			CommandListControl.BringToFront();
			Action = IST_None;  // prevent parent window from acting on this key
			bIgnoreNextEscape = true;
		}

		return fReturn;
	}
	else
	{
		if (Action == IST_Press)
		{
			switch (Key)
			{
				case IK_Joy10:		// Down
				case IK_Down:
					NextListItem();
					return true;
				case IK_Joy9:		// Up
				case IK_Up:
					PrevListItem();
					return true;
				case IK_Joy11:		// Left
				case IK_Left:
					break;
				case IK_Joy12:		// Right
				case IK_Right:
					break;
				case IK_Joy8:		// Select
				case IK_Joy1:		// 'A'
				case IK_Enter:
					ExecDebugCommand();
					return true;
			}
		}
		if (Action == IST_Axis)
		{
		}
	}
	return Super.KeyEvent(Key,Action,Delta);
}

function Resized()
{
	Super.Resized();

	CommandListControl.SetSize( WinWidth, WinHeight );

	MapListControl.SetSize( WinWidth, WinHeight );
	MapListControl.Resized();

	ServerListControl.SetSize( WinWidth, WinHeight );
	ServerListControl.Resized();

	BrightnessControl.SetSize( WinWidth, WinHeight );
	BrightnessControl.Resized();
}

defaultproperties
{
}

