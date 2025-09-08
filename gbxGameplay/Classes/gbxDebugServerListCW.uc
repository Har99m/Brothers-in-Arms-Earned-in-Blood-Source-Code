class gbxDebugServerListCW extends UWindowDialogClientWindow;



var gbxDebugServerListBox ServerList;
var	int	m_nSelectedIdx;
var int ScrollPos;

var gbxDebugServerListQuery DebugServerListQuery;

function Created()
{
	WinWidth = Min(400, Root.WinWidth - 50);
	WinHeight = Min(210, Root.WinHeight - 50);

	Super.Created();

	ServerList = gbxDebugServerListBox(CreateWindow(class'gbxDebugServerListBox', 0, 0, WinWidth, WinHeight, Self));

	ScrollPos = 0;
}

function Resized()
{
	ServerList.WinWidth = WinWidth;
	ServerList.WinHeight = WinHeight;
	ServerList.VertSB.WinLeft = ServerList.WinWidth-ServerList.VertSB.WinWidth;
	ServerList.VertSB.WinHeight=ServerList.WinHeight;
}

function LoadServerList()
{
	local gbxDebugServerEntry L;

	ServerList.VertSB.Scroll(-200);
	ServerList.ClearList();

	L = gbxDebugServerEntry(ServerList.Items.Append(class'gbxDebugServerEntry'));
	L.BeaconIndex = -1;
	L.DisplayName = "Scanning for ListenServers (please wait)...";

	DebugServerListQuery = Root.ViewportOwner.Actor.Spawn(class'gbxDebugServerListQuery');
	DebugServerListQuery.ServerList = ServerList;
	DebugServerListQuery.ServerListCW = self;
}

function NextListItem()
{
	local	int	nCount;
	local	UWindowListBoxItem	aSelected;

	nCount = ServerList.Count();

	m_nSelectedIdx++;
	if (m_nSelectedIdx >= nCount)
		m_nSelectedIdx--;
	else
	{
		aSelected = ServerList.GetItemAtIdx( m_nSelectedIdx );
		ServerList.SetSelectedItem( aSelected );
		ScrollPos++;
		if ((ServerList.ItemHeight * ScrollPos) > (WinHeight - ServerList.ItemHeight))
		{
			ScrollPos--;
			ServerList.VertSB.Scroll(1);
		}
	}
}

function PrevListItem()
{
	local	int	nCount;
	local UWindowListBoxItem	aSelected;

	nCount = ServerList.Count();

	m_nSelectedIdx--;
	if (m_nSelectedIdx < 0)
		m_nSelectedIdx++;
	else
	{
		aSelected = ServerList.GetItemAtIdx( m_nSelectedIdx );
		ServerList.SetSelectedItem( aSelected );
		ScrollPos--;
		if ((ServerList.ItemHeight * ScrollPos) < 0)
		{
			ScrollPos++;
			ServerList.VertSB.Scroll(-1);
		}
	}
}

function HideWindow()
{
	if (DebugServerListQuery != None)
		DebugServerListQuery.Destroy();  // kill the broadcast socket object

	Super.HideWindow();
}

function ExecDebugCommand()
{
	local gbxDebugServerEntry	aSelected;
	local string serverConnectString;
	
	aSelected = gbxDebugServerEntry(ServerList.GetItemAtIdx( m_nSelectedIdx ));
	serverConnectString = DebugServerListQuery.GetBeaconAddress(aSelected.BeaconIndex);

	HideWindow();
	Root.CloseActiveWindow();
	GotoState('');
	
	if (aSelected.BeaconIndex != -1)
	{
		if( !Root.ConsoleCommand( "open "$ serverConnectString) )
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
	if (Msg==WM_KeyDown)
	{
		if (Key==236)
			ServerList.VertSB.Scroll(-1);
		else if (Key==237)
			ServerList.VertSB.Scroll(+1);

		return;
	}

	Super.WindowEvent(MSg,C,X,Y,Key);
}

defaultproperties
{
}
