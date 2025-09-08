
class gbx_ProfileChooserNew1P extends gbx_ProfileChooserNewBase;

var automated gbx_ProfileChooserNew1PMenuMP MPViewMenu1P;
var automated gbx_ProfileChooserNew1PMenuLive LiveViewMenu1P;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	MPViewMenu = MPViewMenu1P;
	LiveViewMenu = LiveViewMenu1P;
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
		bAllowSkipStartState = true;
		bReady = false;
		bCancel = false;

		HideAll();

		GotoState('PressStart');

		bAllowSkipStartState = false;
	}
}

state MPView
{
	function StateBack()
	{
		if (CanOtherCancel())
			bCancel = true;
		else
			GotoState('PressStart');
	}
}

defaultproperties
{
	Begin Object Class=gbx_ProfileChooserNew1PMenuMP Name=c1PMPViewMenu
	End Object
	MPViewMenu1P=c1PMPViewMenu

	Begin Object Class=gbx_ProfileChooserNew1PMenuLive Name=c1PLiveViewMenu
	End Object
	LiveViewMenu1P=c1PLiveViewMenu

	StringWaiting="Waiting for P2..."
}
