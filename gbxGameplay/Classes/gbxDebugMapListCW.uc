class gbxDebugMapListCW extends UWindowDialogClientWindow;



var gbxDebugMapListBox MapList;
var	int	m_nSelectedIdx;
var bool bStartListenServer;
var int ScrollPos;

function Created()
{
	WinWidth = Min(400, Root.WinWidth - 50);
	WinHeight = Min(210, Root.WinHeight - 50);

	Super.Created();

	MapList = gbxDebugMapListBox(CreateWindow(class'gbxDebugMapListBox', 0, 0, WinWidth, WinHeight, Self));
	LoadMapList();

	ScrollPos = 0;
}

function Resized()
{
	MapList.WinWidth = WinWidth;
	MapList.WinHeight = WinHeight;
	MapList.VertSB.WinLeft = MapList.WinWidth-MapList.VertSB.WinWidth;
	MapList.VertSB.WinHeight=MapList.WinHeight;
}

function LoadMapList()
{
	local string FirstMap, NextMap, TestMap;
	local UDebugMapList L;
	local bool bFirst;

	if (GetPlayerOwner() != None)
	{
		FirstMap = GetPlayerOwner().GetMapName("", "", 0);
		NextMap = FirstMap;
		bFirst = false;
		MapList.VertSB.Scroll(-200);
		MapList.ClearList();
		while (!(FirstMap ~= TestMap))
		{
			L = UDebugMapList(MapList.Items.Append(class'UDebugMapList'));
			L.MapName = NextMap;
			if(Right(NextMap, 4) ~= ".gbxmap")
				L.DisplayName = Left(NextMap, Len(NextMap) - 4);
			else
				L.DisplayName = NextMap;

			if (!bFirst)
			{
				MapList.SetSelectedItem( L );
				m_nSelectedIdx = 0;
				bFirst = true;
			}

			NextMap = GetPlayerOwner().GetMapName("", NextMap, 1);
			TestMap = NextMap;
		}

		MapList.Sort();

		L = UDebugMapList(MapList.GetItemAtIdx( 0 ));
		MapList.SetSelectedItem( L );
	}
}

function NextListItem()
{
	local	int	nCount;
	local	UWindowListBoxItem	aSelected;

	nCount = MapList.Count();

	m_nSelectedIdx++;
	if (m_nSelectedIdx >= nCount)
		m_nSelectedIdx--;
	else
	{
		aSelected = MapList.GetItemAtIdx( m_nSelectedIdx );
		MapList.SetSelectedItem( aSelected );
		ScrollPos++;
		if ((MapList.ItemHeight * ScrollPos) > (WinHeight - MapList.ItemHeight))
		{
			ScrollPos--;
			MapList.VertSB.Scroll(1);
		}
	}
}

function PrevListItem()
{
	local	int	nCount;
	local UWindowListBoxItem	aSelected;

	nCount = MapList.Count();

	m_nSelectedIdx--;
	if (m_nSelectedIdx < 0)
		m_nSelectedIdx++;
	else
	{
		aSelected = MapList.GetItemAtIdx( m_nSelectedIdx );
		MapList.SetSelectedItem( aSelected );
		ScrollPos--;
		if ((MapList.ItemHeight * ScrollPos) < 0)
		{
			ScrollPos++;
			MapList.VertSB.Scroll(-1);
		}
	}
}

function ExecDebugCommand()
{
	local UDebugMapList	aSelected;
	aSelected = UDebugMapList(MapList.GetItemAtIdx( m_nSelectedIdx ));
	if (!bStartListenServer)
	{
		if( !Root.ConsoleCommand( "open "$aSelected.MapName ) )
			Message( Localize("Errors","Exec","Core"), 6.0 );
	}
	else
	{
		//if( !Root.ConsoleCommand( "open "$aSelected.MapName$"?game=gbxGameplay.WargameMultiplayer?Listen -lanplay=1 -nocheat=0" ) )
		if( !Root.ConsoleCommand( "open "$aSelected.MapName$"?game=gbxGameplay.WargameMultiplayer?Listen" ) )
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
				if (Root.fDelayTime < 0.0f)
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
			MapList.VertSB.Scroll(-1);
		else if (Key==237)
			MapList.VertSB.Scroll(+1);

		return;
	}

	Super.WindowEvent(MSg,C,X,Y,Key);
}

defaultproperties
{
	bStartListenServer=false
}
