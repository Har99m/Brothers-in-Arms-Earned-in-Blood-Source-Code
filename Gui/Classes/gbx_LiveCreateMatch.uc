
class gbx_LiveCreateMatch extends gbx_CreateMatchBase;

var	moSpinListControl			spnPlayers;
var	moSpinListControl			spnPrivate;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	OnAButtonEvent = OnAccept;

	spnPlayers = moSpinListControl(MyComponents[1]);
	spnPrivate = moSpinListControl(MyComponents[2]);

	spnPlayers.AddFromList(PlayersSelectList);
	spnPrivate.AddFromList(StringListNoYes);

	// default to 4 players
	spnPlayers.SetIndex(1);

	if (Controller.bIsConsole)
	{
		if (class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 1) && Controller.LiveFunc.IsSignedIn(1))
			Set4PModeOnly(spnPlayers);
	}
}

function string BuildLaunchString()
{
	local string launchStr;

	launchStr = Super.BuildLaunchString() $ "?WasInvited=true?Live" $ "?maxplayers=" $GetMaxPlayers(spnPlayers.GetIndex());

	if (spnPrivate.GetIndex() != 0)
	{
		launchStr = launchStr $ "?ReservedSlots=" $ GetMaxPlayers(spnPlayers.GetIndex());
	}	

	return launchStr;
}

function OnAccept()
{
	// create a split if two controllers signed in
	if (Controller.bIsConsole)
	{
		if (class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 1) && Controller.LiveFunc.IsSignedIn(1))
		{
			class'gbx_ProfileManager'.Static.SetupProfiles(self);
		}

		// wire up the controllers
		Controller.ApplyControllersToViewports();
	}

	Launch();
}

defaultproperties
{
	MyComponents(1)=cSpinMenuOptionV
	MyComponents(2)=cSpinMenuOptionV

	MyCaptions(1)="Players"
	MyCaptions(2)="Private"


	ScreenTitle="Create Xbox Live Match"

	bRequireLink=true
	bRequireLive=true
	bPortLockedOnly=true
}
