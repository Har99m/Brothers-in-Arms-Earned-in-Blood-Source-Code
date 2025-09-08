
class gbx_CreateMatchSysLink extends gbx_CreateMatchBase;

var moSpinListControl				spnPlayers;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	OnAButtonEvent = OnAccept;

	spnPlayers = moSpinListControl(MyComponents[1]);
	spnPlayers.AddFromList(PlayersSelectList);

	// default to 4 players
	spnPlayers.SetIndex(1);

	if (Controller.bIsConsole)
	{
		if (class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 1))
			Set4PModeOnly(spnPlayers);
	}

	// TODO PARIS REMOVEME
	if (PlayerOwner().bIsDemo)
	{
		Set4PModeOnly(spnPlayers);
	}
}

function string BuildLaunchString()
{
	return Super.BuildLaunchString() $ "?SystemLink" $ "?maxplayers=" $GetMaxPlayers(spnPlayers.GetIndex());
}

function OnAccept()
{
	// create a split if two controllers set up
	if (Controller.bIsConsole)
	{
		if (class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 1))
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

	MyCaptions(1)="Players"

	ScreenTitle="Create System Link Match"
	bRequireLink=true
	bPortLockedOnly=true
}
