class gbx_MPLobbyClient extends gbx_MPLobby;

var Mutator M;
var localized string strMutButton;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	GUILog("Opening client lobby....");

	Super.InitComponent(MyController, MyOwner);
	
	// rss: setup the mutator button for Active Mutators List Menu (gbx_PopupMenuMPMut)
        SetupXButton( strMutButton );

	if(Controller.bIsDemoVersion || Controller.bIsPreviewVersion)
		SetupXButton();
}

// rss: clients need a way to display the servers current mutators
function OnXButton()
{
	//added to release player from his attached place if he goes into the mutator description page.

    local int marker;

	marker = FindPlayerMarkerForController(Controller.ControllerId);

	if (marker != -1)
	{
		if (PlayerMarkers[marker].IsAttached())
			PlayerMarkers[marker].AttachToSlot(false);
	}


    Controller.OpenMenu("GUI.gbx_PopupMenuMPMut", String(Controller.FindPlayerForControllerIndex(Controller.ControllerId)));
}

function Timer()
{
	Super.Timer();

	SetupAButtonCaptions("", StrReady);

	if (PlayerOwner().GameReplicationInfo.LobbyCountdownTime > 0)
	{
		GotoState('CountDown');
	}
}

state CountDown extends CountDownBase
{
	function Timer()
	{
		local int time;

		time = PlayerOwner().GameReplicationInfo.LobbyCountdownTime;

		if (time == COUNTDOWN_ABORTED)
		{
			UnHideUnwantedControls();
			SetupAButtonCaptions("", StrReady);
			GotoState('');
		}
		else if (time == COUNTDOWN_SUCCESS)
		{
			// do nothing
		}

		Super.Timer();
	}

	function BeginState()
	{
		HideUnwantedControls();
	}
}

defaultproperties
{
	strMutButton="Mutators"
}
