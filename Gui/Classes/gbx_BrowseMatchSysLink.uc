class gbx_BrowseMatchSysLink extends gbx_BrowseMatchLan;

var float							PingTimeOut;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	BrowserList.EnableQualityColumn(false);
}

function BrowserOnOpen()
{
	Super.BrowserOnOpen();

	PingTimeOut = PlayerOwner().Level.UniversalTimeSeconds + class'gbx_BrowseMatchBase'.default.DefaultPingTimeout;
	SetTimer(1.0, true);
}

function BrowserOnClose(optional Bool bCancelled)
{
	Super.BrowserOnClose(bCancelled);

	PingTimeOut = 0.0;
	KillTimer();
}

function Timer()
{
	if (PlayerOwner().Level.UniversalTimeSeconds > PingTimeOut)
	{
		PingTimeOut = 0.0;
		KillTimer();

		if (BrowserList.ServerList.Length == 0)
		{
			Controller.ReplaceMenu("GUI.gbx_LiveQueryNoResults","GUI.gbx_CreateMatchSysLink");
		}
	}
}

function OnYButton()
{
	Controller.PlayClickSound(EClickSound.CS_Click);
	Controller.OpenMenu("GUI.gbx_CreateMatchSysLink");
}

function bool VerifyJoinGame(ServerInfo server)
{
	if (!Super.VerifyJoinGame(server))
		return false;

	// check for the split-client case
	if (class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 1))
	{
		if (server.MaxPlayers - server.NumPlayers < 2)
		{
			PromptServerFull(server);
			return false;
		}
	}

	return true;
}


function OnJoinGame(ServerInfo server)
{
	// add the split if controller 2 has a profile
	if (class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 1))
	{
		class'gbx_ProfileManager'.Static.SetupProfiles(self);
	}

	// wire up the controllers
	Controller.ApplyControllersToViewports();

	Super.OnJoinGame(server);
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveQueryNoResults");
	C.PreloadMenu("GUI.gbx_CreateMatchSysLink");
}

defaultproperties
{
	ScreenTitle="System Link Matches"
	StringBrowsePrompt="Searching for System Link Matches..."
	bRequireLink=true
	bPortLockedOnly=true
	PingTimeOut=0.0
}
