class gbxDebugBrightnessCW extends UWindowDialogClientWindow;


var gbxWindowListBox		CommandListCtrl;

var	int	m_nSelectedIdx;
var int ScrollPos;

function Created()
{
	CommandListCtrl = gbxWindowListBox(CreateWindow(class'gbxWindowListBox', 0, 0, WinWidth, WinHeight));

	Cursor = Root.NormalCursor;
}

function Resized()
{
	Super.Resized();

	CommandListCtrl.SetSize( WinWidth, WinHeight );
}

function ShowWindow()
{
	local gbxWindowListBoxItem	aSelected;
	local PlayerController		anOwner;

	Super.ShowWindow();

	anOwner = GetPlayerOwner();

	if (anOwner == None)
		return;

	CommandListCtrl.ClearList();

	aSelected = gbxWindowListBoxItem(CommandListCtrl.AddItem("Brightness +"));
	aSelected.HelpText = "Brightness +";
	CommandListCtrl.SetSelectedItem( aSelected );
	CommandListCtrl.VertSB.Show(0);
	m_nSelectedIdx = 0;

	ScrollPos = 0;

	aSelected = gbxWindowListBoxItem(CommandListCtrl.AddItem("Gamma +"));
	aSelected.HelpText = "Gamma +";
	aSelected = gbxWindowListBoxItem(CommandListCtrl.AddItem("Contrast +"));
	aSelected.HelpText = "Contrast +";
	aSelected = gbxWindowListBoxItem(CommandListCtrl.AddItem("Default Brightness/Gamma/Contrast"));
	aSelected.HelpText = "DefaultBrightness";
}

function NextListItem()
{
	local	int	nCount;
	local UWindowListBoxItem	aSelected;

	nCount = CommandListCtrl.Count();

	m_nSelectedIdx++;
	if (m_nSelectedIdx >= nCount)
		m_nSelectedIdx--;
	else
	{
		aSelected = CommandListCtrl.GetItemAtIdx( m_nSelectedIdx );
		CommandListCtrl.SetSelectedItem( aSelected );
		ScrollPos++;
		if ((CommandListCtrl.ItemHeight * ScrollPos) > (WinHeight - CommandListCtrl.ItemHeight))
		{
			ScrollPos--;
			CommandListCtrl.VertSB.Scroll(1);
		}
	}
}

function PrevListItem()
{
	local	int	nCount;
	local UWindowListBoxItem	aSelected;

	nCount = CommandListCtrl.Count();

	m_nSelectedIdx--;
	if (m_nSelectedIdx < 0)
		m_nSelectedIdx++;
	else
	{
		aSelected = CommandListCtrl.GetItemAtIdx( m_nSelectedIdx );
		CommandListCtrl.SetSelectedItem( aSelected );
		ScrollPos--;
		if ((CommandListCtrl.ItemHeight * ScrollPos) < 0)
		{
			ScrollPos++;
			CommandListCtrl.VertSB.Scroll(-1);
		}
	}
}

function ExecDebugCommand()
{
	local UWindowListBoxItem aSelected;

	aSelected = CommandListCtrl.GetItemAtIdx( m_nSelectedIdx );

	if (aSelected.HelpText == "DefaultBrightness")
	{
		if( !Root.ConsoleCommand( "Brightness 0.5" ) )
			Message( Localize("Errors","Exec","Core"), 6.0 );
		if( !Root.ConsoleCommand( "Contrast 0.5" ) )
			Message( Localize("Errors","Exec","Core"), 6.0 );
		if( !Root.ConsoleCommand( "Gamma 1.0" ) )
			Message( Localize("Errors","Exec","Core"), 6.0 );
	}
	else
	{
		if( !Root.ConsoleCommand( aSelected.HelpText ) )
			Message( Localize("Errors","Exec","Core"), 6.0 );
	}
}

function bool KeyEvent( out EInputKey Key, out EInputAction Action, FLOAT Delta )
{
	if (!bWindowVisible)
		return false;

	if (Action == IST_Press)
	{
		switch (Key)
		{
			case IK_Joy10:		// Down
			case IK_Down:
				NextListItem();
				break;
			case IK_Joy9:		// Up
			case IK_Up:
				PrevListItem();
				break;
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
				break;
		}
	}
	if (Action == IST_Axis)
	{
	}

	return Super.KeyEvent(Key,Action,Delta);
}

function WindowEvent(WinMessage Msg, Canvas C, float X, float Y, int Key)
{
	if ((Msg == WM_KeyUp) || (Msg == WM_KeyDown))
		return;

	Super.WindowEvent(Msg, C, X, Y, Key);
}

defaultproperties
{
}
