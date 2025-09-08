class gbxWindowOracleWindow extends UWindowFramedWindow;



const WOW_OBJECTIVE_WINDOW	=	0;
const WOW_INVENTORY_WINDOW	=	1;
const WOW_NUM_WINDOWS		=	2;

var float OldParentWidth, OldParentHeight;
var UWindowDialogClientWindow m_aSubWindows[2];
var string m_szWindowTitles[2];
var int		m_nCurWindow;

function Created()
{
	local gbxWindowInventoryWindow anInventoryWindow;

	Super.Created();
	bSizable = True;
	bStatusBar = True;
	bLeaveOnScreen = True;

	OldParentWidth = ParentWindow.WinWidth;
	OldParentHeight = ParentWindow.WinHeight;

	SetDimensions();

	SetAcceptsFocus();

	m_aSubWindows[WOW_OBJECTIVE_WINDOW] = UWindowDialogClientWindow(ClientArea);
	m_szWindowTitles[WOW_OBJECTIVE_WINDOW] = "Objectives";
	m_nCurWindow = WOW_OBJECTIVE_WINDOW;
	anInventoryWindow = gbxWindowInventoryWindow(CreateWindow(class'gbxWindowInventoryWindow', 4, 16, WinWidth - 8, WinHeight - 20, OwnerWindow));
	m_aSubWindows[WOW_INVENTORY_WINDOW] = anInventoryWindow;
	m_szWindowTitles[WOW_INVENTORY_WINDOW] = "Inventory";
	anInventoryWindow.HideWindow();
}

function ShowWindow()
{
	Super.ShowWindow();
	if (ClientArea != None)
		ClientArea.ShowWindow();

	if(ParentWindow.WinWidth != OldParentWidth || ParentWindow.WinHeight != OldParentHeight)
	{
		SetDimensions();
		if (ClientArea != None)
			ClientArea.ResolutionChanged(WinWidth, WinHeight);
		OldParentWidth = ParentWindow.WinWidth;
		OldParentHeight = ParentWindow.WinHeight;
	}
}

function PrevOracleWindow()
{
	m_nCurWindow++;
	if (m_nCurWindow >= WOW_NUM_WINDOWS)
		m_nCurWindow = 0;
	ClientArea.HideWindow();
	ClientArea = m_aSubWindows[m_nCurWindow];
	if (ClientArea != None)
	{
		ClientArea.ShowWindow();
	}
}

function NextOracleWindow()
{
	m_nCurWindow--;
	if (m_nCurWindow < 0)
		m_nCurWindow = WOW_NUM_WINDOWS - 1;
	ClientArea.HideWindow();
	ClientArea = m_aSubWindows[m_nCurWindow];
	if (ClientArea != None)
	{
		ClientArea.ShowWindow();
	}
}

function bool KeyEvent( out EInputKey Key, out EInputAction Action, FLOAT Delta )
{
	if (ClientArea != None)
		ClientArea.KeyEvent( Key, Action, Delta );

	if (Action == IST_Press)
	{
		switch (Key)
		{
			case IK_Joy7:		// Previous oracle page
			case IK_PageUp:
				PrevOracleWindow();
				break;
			case IK_Joy8:		// Next oracle page
			case IK_PageDown:
				NextOracleWindow();
				break;
		}
	}

	return Super.KeyEvent(Key,Action,Delta);
}

function ResolutionChanged(float W, float H)
{
	local	int	i;

	SetDimensions();

	for( i = 0; i < WOW_NUM_WINDOWS; i++ )
		m_aSubWindows[i].ResolutionChanged( W, H );
}

function SetDimensions()
{
	if (ParentWindow.bIsConsole)
		SetSize(250, 180);
	else
		SetSize(410, 310);

	WinLeft = ParentWindow.WinWidth/2 - WinWidth/2;
	WinTop = ParentWindow.WinHeight/2 - WinHeight/2;
}

function Resized()
{
	local Region	R;
	local int		i;

	Super.Resized();

	if (LookAndFeel != None)
	{
		R = LookAndFeel.FW_GetClientArea(Self);

		for( i = 0; i < WOW_NUM_WINDOWS; i++ )
		{
			if (m_aSubWindows[i] != None)
			{
				m_aSubWindows[i].WinLeft = R.X;
				m_aSubWindows[i].WinTop = R.Y;

				if((R.W != m_aSubWindows[i].WinWidth) || (R.H != m_aSubWindows[i].WinHeight))
				{
					m_aSubWindows[i].SetSize(R.W, R.H);
				}
			}
		}
	}
}

function Close(optional bool bByParent)
{
	ClientArea.Close(True);
	Root.GotoState('');
}

defaultproperties
{
	WindowTitle="Oracle";
	ClientClass=class'gbxWindowObjectiveWindow'
}
