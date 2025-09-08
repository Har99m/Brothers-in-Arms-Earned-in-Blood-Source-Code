
class gbx_ProfileChooserNew2P extends gbx_ProfileChooserNewBase;

var automated gbx_ProfileChooserNew2PMenuMP MPViewMenu2P;
var automated gbx_ProfileChooserNew2PMenuLive LiveViewMenu2P;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	MPViewMenu = MPViewMenu2P;
	LiveViewMenu = LiveViewMenu2P;
}

// =======================================================================================================================================================
// =======================================================================================================================================================
// state logic
// =======================================================================================================================================================
// =======================================================================================================================================================
state Init
{
	function BeginState()
	{
		bAllowSkipStartState = false;
		Super.BeginState();
	}
}


// =======================================================================================================================================================
// state PressStart
// =======================================================================================================================================================
state PressStart
{
	function BeginState()
	{
		// P2 is ready to exit if here
		bReady = true;

		Super.BeginState();
	}

	function ScreenClosed(bool bCancelled)
	{
		// unbind player 2 if we continue through with P2 at the start screen
		if (!bCancelled)
		{
			SetProfile("");
		}

		Super.ScreenClosed(bCancelled);
	}
}

state MPView
{
	function StateBack()
	{
		GotoState('PressStart');
	}
}

defaultproperties
{
	Begin Object Class=gbx_ProfileChooserNew2PMenuMP Name=c2PMPViewMenu
	End Object
	MPViewMenu2P=c2PMPViewMenu

	Begin Object Class=gbx_ProfileChooserNew2PMenuLive Name=c2PLiveViewMenu
	End Object
	LiveViewMenu2P=c2PLiveViewMenu

	StringWaiting="Waiting for P1..."
}
