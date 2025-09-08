class UWindowConsoleWindow extends UWindowFramedWindow;



var float OldParentWidth, OldParentHeight;
var bool bIsResizing;

function Created()
{
	Super.Created();
	bSizable = True;
	bStatusBar = True;
	bLeaveOnScreen = True;

	OldParentWidth = ParentWindow.WinWidth;
	OldParentHeight = ParentWindow.WinHeight;

	SetDimensions();

	SetAcceptsFocus();
}

function ShowWindow()
{
	Super.ShowWindow();

	if(ParentWindow.WinWidth != OldParentWidth || ParentWindow.WinHeight != OldParentHeight)
	{
		SetDimensions();
		OldParentWidth = ParentWindow.WinWidth;
		OldParentHeight = ParentWindow.WinHeight;
	}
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
		SetSize(250, 180);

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
	WindowTitle="Game Console";
	ClientClass=class'UWindowConsoleClientWindow'
}
