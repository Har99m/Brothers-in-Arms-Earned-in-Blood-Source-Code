class gbxRootWindow extends UDebugRootWindow
	config;



// IK_nnn to Xbox Controller key mapping...
//   IK_Joy1  = 'A'
//   IK_Joy2  = 'B'
//   IK_Joy3  = 'X'
//   IK_Joy4  = 'Y'
//   IK_Joy5  = Black
//   IK_Joy6  = White
//   IK_Joy7  = Left Trigger
//   IK_Joy8  = Right Trigger
//   IK_Joy9  = DPAD Up
//   IK_Joy10 = DPAD Down
//   IK_Joy11 = DPAD Left
//   IK_Joy12 = DPAD Right
//   IK_Joy13 = Start
//   IK_Joy14 = Back
//   IK_Joy15 = Left Joystick Press
//   IK_Joy16 = Right Joystick Press
//

var enum EActiveWindowType
{
	gRW_None,
	gRW_Console,
	gRW_Oracle,
	gRW_Debug,
	gRW_MainMenu
} m_eActiveWindowType;

var config byte OracleKey;
var config byte DebugKey;
var config bool bEnableDebugConsoleAndMenu;

var class<gbxWindowOracleWindow> OracleClass;
var gbxWindowOracleWindow OracleWindow;
var class<gbxWindowDebugWindow> DebugClass;
var gbxWindowDebugWindow DebugWindow;

var bool bIsResizing;

function Created()
{
	Super.Created();

	if (bIsConsole)
		SetScale(2);
	else
		SetScale(1);

	if (OracleClass != None)
	{
		OracleWindow = gbxWindowOracleWindow(CreateWindow(OracleClass, 100, 100, 200, 200));
		OracleWindow.HideWindow();
	}

	if (DebugClass != None)
	{
		DebugWindow = gbxWindowDebugWindow(CreateWindow(DebugClass, 100, 100, 200, 200));
		DebugWindow.HideWindow();
	}

	bIsResizing = false;
	bAutoRepeat = false;
	bFastAutoRepeat = false;
}

function Resized()
{
	if ((!bIsResizing) && (!bIsConsole))
	{
		bIsResizing = true;  // prevent recusion problem

		if (Root.WinWidth > 1023)
			SetScale(2);  // big fonts for higher resolution
		else
			SetScale(1);  // little fonts for lower resolution

		bIsResizing = false;
	}

	Super.Resized();
}

function bool KeyEvent( out EInputKey Key, out EInputAction Action, FLOAT Delta )
{
	if ( bEnableDebugConsoleAndMenu )
	{
		if (Action == IST_Press )
		{
			if (Key == IK_Tilde )
			{
				bAllowConsole = true;
				GotoState('UWindows');
				m_eActiveWindowType = gRW_Console;
				return true;
			}

	//		if ((Key == OracleKey) || (Key == IK_Joy14))
	//		{
	//			GotoState('gbxOracle');
	//			m_eActiveWindowType = gRW_Oracle;
	//			return true;
	//		}

			if (Key == DebugKey)
			{
				GotoState('gbxDebug');
				m_eActiveWindowType = gRW_Debug;
				return true;
			}
		}

		return Super.KeyEvent(Key,Action,Delta);
	}
	else
	{
		return Super(UWindowWindow).KeyEvent(Key,Action,Delta);
	}
}

function Tick(float Delta)
{
	if (fDelayTime > 0.0f)
		fDelayTime -= Delta / GetLevel().Game.GameSpeed;

	if (bAutoRepeat)
	{
		fAutoRepeatTime -= Delta / GetLevel().Game.GameSpeed;

		if (fAutoRepeatTime < 0)
		{
			if (iAutoRepeatCount > 0)
			{
				iAutoRepeatCount--;

				if (iAutoRepeatCount == 0)
					bFastAutoRepeat = true;
			}

			if (bFastAutoRepeat)
				fAutoRepeatTime = 0.04;
			else
				fAutoRepeatTime = 0.1;

			KeyEvent( AutoRepeat_Key, AutoRepeat_Action, 0.1 );
		}
	}

	Super.Tick(Delta);
}

state UWindows
{
	function bool KeyEvent( EInputKey Key, EInputAction Action, FLOAT Delta )
	{
		if ((Action == IST_Press) && (Key == EInputKey.IK_Tilde))
		{
			CloseActiveWindow();
			return true;
		}
		else
		{
			return Super.KeyEvent( Key, Action, Delta );
		}
	}
}

state gbxOracle
{
	function BeginState()
	{
		// Add code to initialize the uwindows system

		bVisible 		= true;
		bRequiresTick 	= true;

		bWindowVisible = True;
		bUWindowActive = true;

		ViewportOwner.bShowWindowsMouse = True;
		ViewportOwner.bSuspendPrecaching = True;

		if (GetLevel().NetMode == NM_Standalone)
			ViewportOwner.Actor.SetPause( True );

		OracleWindow.ShowWindow();

		bAutoRepeat = false;
		bFastAutoRepeat = false;
	}

	function EndState()
	{
		// Add code to hide the window

		bVisible		 = false;
		bRequiresTick	 = false;

		bUWindowActive = False;
		bWindowVisible = False;

		ViewportOwner.bShowWindowsMouse = False;
		ViewportOwner.bSuspendPrecaching = False;

		if (GetLevel().NetMode == NM_Standalone)
			ViewportOwner.Actor.SetPause( False );

		OracleWindow.HideWindow();
	}

	function bool KeyType(out EInputKey Key, optional string Unicode )
	{
		WindowEvent(WM_KeyType, None, MouseX, MouseY, Key);
		return true;
	}

	function bool KeyEvent( out EInputKey Key, out EInputAction Action, FLOAT Delta )
	{
		local byte k;
		k = Key;

		if (OracleWindow != None)
			OracleWindow.KeyEvent( Key, Action, Delta );

		switch (Action)
		{
			case IST_Release:
				switch (k)
				{
					case EInputKey.IK_Escape:
						CloseActiveWindow();
						break;
					case EInputKey.IK_LeftMouse:
						WindowEvent(WM_LMouseUp, None, MouseX, MouseY, k);
						break;
					case EInputKey.IK_RightMouse:
						WindowEvent(WM_RMouseUp, None, MouseX, MouseY, k);
						break;
					case EInputKey.IK_MiddleMouse:
						WindowEvent(WM_MMouseUp, None, MouseX, MouseY, k);
						break;
					default:
						WindowEvent(WM_KeyUp, None, MouseX, MouseY, k);
						break;
				}
				break;

			case IST_Press:

				switch (k)
				{
					case EInputKey.IK_Tilde:
//					case OracleKey:
//					case EInputKey.IK_Joy14:
						CloseActiveWindow();
						break;
					case EInputKey.IK_LeftMouse:
						WindowEvent(WM_LMouseDown, None, MouseX, MouseY, k);
						break;
					case EInputKey.IK_RightMouse:
						WindowEvent(WM_RMouseDown, None, MouseX, MouseY, k);
						break;
					case EInputKey.IK_MiddleMouse:
						WindowEvent(WM_MMouseDown, None, MouseX, MouseY, k);
						break;
					default:
						WindowEvent(WM_KeyDown, None, MouseX, MouseY, k);
						break;
				}
				break;
			case IST_Axis:
				switch (Key)
				{
					case IK_MouseX:
						MouseX = MouseX + (MouseScale * Delta);
						break;
					case IK_MouseY:
						MouseY = MouseY - (MouseScale * Delta);
						break;
				}
			default:
				break;
		}
		return true;
	}

}

state gbxDebug
{
	function BeginState()
	{
		// Add code to initialize the uwindows system

		bVisible 		= true;
		bRequiresTick 	= true;

		bWindowVisible = True;
		bUWindowActive = true;

		ViewportOwner.bShowWindowsMouse = True;
		ViewportOwner.bSuspendPrecaching = True;

		if (GetLevel().NetMode == NM_Standalone)
			ViewportOwner.Actor.SetPause( True );

		DebugWindow.ShowWindow();

		bAutoRepeat = false;
		bFastAutoRepeat = false;
	}

	function EndState()
	{
		// Add code to hide the window

		bVisible		 = false;
		bRequiresTick	 = false;

		bUWindowActive = False;
		bWindowVisible = False;

		ViewportOwner.bShowWindowsMouse = False;
		ViewportOwner.bSuspendPrecaching = False;

		if (GetLevel().NetMode == NM_Standalone)
			ViewportOwner.Actor.SetPause( False );

		DebugWindow.HideWindow();
	}

	function bool KeyType(out EInputKey Key, optional string Unicode )
	{
		WindowEvent(WM_KeyType, None, MouseX, MouseY, Key);
		return true;
	}

	function bool KeyEvent( out EInputKey Key, out EInputAction Action, FLOAT Delta )
	{
		local byte k;
		k = Key;

		if (Key == DebugKey)
			Key = IK_Joy13;  // reassign since child doesn't know about 'DebugKey'

		if (bIsConsole)
		{
			if (Action == IST_Release)
			{
				bAutoRepeat = false;
				bFastAutoRepeat = false;
			}
			else if ((Action == IST_Press) && (!bAutoRepeat))
			{
				bAutoRepeat = true;
				fAutoRepeatTime = 0.5;
				iAutoRepeatCount = 5;
				AutoRepeat_Key = Key;
				AutoRepeat_Action = Action;
			}
		}

		if (DebugWindow != None)
			DebugWindow.KeyEvent( Key, Action, Delta );

		switch (Action)
		{
			case IST_Release:

				switch (k)
				{
					case EInputKey.IK_Escape:
						CloseActiveWindow();
						break;
					case EInputKey.IK_LeftMouse:
						WindowEvent(WM_LMouseUp, None, MouseX, MouseY, k);
						break;
					case EInputKey.IK_RightMouse:
						WindowEvent(WM_RMouseUp, None, MouseX, MouseY, k);
						break;
					case EInputKey.IK_MiddleMouse:
						WindowEvent(WM_MMouseUp, None, MouseX, MouseY, k);
						break;
					default:
						WindowEvent(WM_KeyUp, None, MouseX, MouseY, k);
						break;
				}
				break;

			case IST_Press:

				switch (k)
				{
					case EInputKey.IK_Tilde:
					case DebugKey:
					case EInputKey.IK_Joy13:
						CloseActiveWindow();
						break;
					case EInputKey.IK_LeftMouse:
						WindowEvent(WM_LMouseDown, None, MouseX, MouseY, k);
						break;
					case EInputKey.IK_RightMouse:
						WindowEvent(WM_RMouseDown, None, MouseX, MouseY, k);
						break;
					case EInputKey.IK_MiddleMouse:
						WindowEvent(WM_MMouseDown, None, MouseX, MouseY, k);
						break;
					default:
						WindowEvent(WM_KeyDown, None, MouseX, MouseY, k);
						break;
				}
				break;
			case IST_Axis:
				switch (Key)
				{
					case IK_MouseX:
						MouseX = MouseX + (MouseScale * Delta);
						break;
					case IK_MouseY:
						MouseY = MouseY - (MouseScale * Delta);
						break;
				}
			default:
				break;
		}
		return true;
	}
}

function Message( coerce string Msg, float MsgLife)
{
	Super.Message( Msg, MsgLife );

	if (ConsoleWindow!=None)
  		ConsoleWindow.PropagateMessage(Msg,MsgLife);

	if (OracleWindow != None)
  		OracleWindow.PropagateMessage(Msg,MsgLife);

	if (DebugWindow != None)
  		DebugWindow.PropagateMessage(Msg,MsgLife);
}

defaultproperties
{
	m_eActiveWindowType=gRW_None
	OracleKey=9
	OracleClass=class'gbxWindowOracleWindow'
	DebugKey=112
	DebugClass=class'gbxWindowDebugWindow'
	bEnableDebugConsoleAndMenu=false
}
