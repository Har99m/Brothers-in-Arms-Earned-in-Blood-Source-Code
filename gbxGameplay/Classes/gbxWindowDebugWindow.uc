class gbxWindowDebugWindow extends UWindowFramedWindow;



var float OldParentWidth, OldParentHeight;
var bool bIsResizing;


function ShowWindow()
{
	local PlayerController		anOwner;

	Super.ShowWindow();

	if (gbxWindowDebugClient(ClientArea).splitscreen_index == -1)
	{
		anOwner = GetPlayerOwner();
		if (anOwner.Level.Game.IsA('WargameDeathMatch'))
			gbxWindowDebugClient(ClientArea).splitscreen_index = 2;  // start with second controller
		else
			gbxWindowDebugClient(ClientArea).splitscreen_index = 1;  // start with second controller
	}

	if (ClientArea != None)
		ClientArea.ShowWindow();

	if(ParentWindow.WinWidth != OldParentWidth || ParentWindow.WinHeight != OldParentHeight)
	{
		SetDimensions();
		if (ClientArea != None)
			ClientArea.ResolutionChanged(ParentWindow.WinWidth, ParentWindow.WinHeight);
		OldParentWidth = ParentWindow.WinWidth;
		OldParentHeight = ParentWindow.WinHeight;
	}

	bIsResizing = false;
}

function bool KeyEvent( out EInputKey Key, out EInputAction Action, FLOAT Delta )
{
	if (ClientArea != None)
		ClientArea.KeyEvent( Key, Action, Delta );

	return Super.KeyEvent(Key,Action,Delta);
}

function ResolutionChanged(float W, float H)
{
	SetDimensions();
}

function SetDimensions()
{
	if (bIsResizing)
		return;

	bIsResizing = true;  // prevent recursion crashing problem

	if (Root.bIsConsole)
	{
		SetSize(250, 183);

		// switch to smaller fonts if in split screen mode
//		if ((Root.RealWidth < 640) || (Root.RealHeight < 480))
//			Root.SetScale(1);
	}
	else
		SetSize(410, 310);

	WinLeft = ParentWindow.WinWidth/2 - WinWidth/2;
	WinTop = ParentWindow.WinHeight/2 - WinHeight/2;

	bIsResizing = false;
}

function Close(optional bool bByParent)
{
	ClientArea.Close(True);
	Root.GotoState('');
}

defaultproperties
{
	WindowTitle="Debug Menu";
	ClientClass=class'gbxWindowDebugClient'
}
