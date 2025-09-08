class gbx_BrowseMatchLanPC extends gbx_BrowseMatchLan;

var localized string		StringStatus;

var ServerInfo ServerToJoin;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
}

function OnYButton()
{
	Controller.PlayClickSound(EClickSound.CS_Click);

	if (bSkirmishBrowser)
		LaunchSkirmish(Controller,2,"SystemLink");
	else
		Controller.OpenMenu("GUI.gbx_CreateMatchLanPC");
}

function string GetExtraJoinParams()
{
	return "?SystemLink";
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_CreateMatchLanPC");
}

function OnJoinGame(ServerInfo server)
{
	ServerToJoin = server;
	GotoState('JoiningServer');
}

state JoiningServer
{
	function BeginState()
    {
		GUILog("BrowseGameLan:JoiningServer::BeginState");
		lblTextPrompt.SetCaption(StringStatus);

		SetupAButton();
		SetupBButton();
		SetupXButton();
		SetupYButton();

		KillTimer();
		SetTimer(0.5, false);
	}

	function Timer()
	{
		local string serverConnectString;
		local string hostName;
		local string mutList;       //added for mutator support JER

		mutList = class'Gameplay.gbxMutatorList'.static.GetActiveMutatorListString();   //Added for MP mutator support JER

		hostName = ServerToJoin.HostName;
		ReplaceText(hostName, " ", "_");

		serverConnectString = ServerListQuery.GetBeaconAddress(ServerToJoin.ContextID);
	    serverConnectString = serverConnectString $"?HostName=" $ hostName $ "?Game=" $ ServerToJoin.GameType $GetExtraJoinParams();

		GUILog("gbx_BrowseMatchLanPC:JoiningServer:Timer: addr=" $ ServerListQuery.GetBeaconAddress(ServerToJoin.ContextID) $ " game=" $ ServerToJoin.GameType);
	    PlayerOwner().ClientTravel( serverConnectString, TRAVEL_Absolute, false );

		Controller.CloseAll(false);
	}
}


defaultproperties
{
	ScreenTitle="Lan Matches"
	StringBrowsePrompt="Searching for Local Area Network Matches..."
	bShowProfileLabels=false
	StringServerFull="The game does not have enough openings."
	StringStatus="Joining LAN game.  Please wait..."

	Begin Object class=GUIMultiColumnListBox Name=cLanBrowser
		WinWidth=0.9
		WinHeight=0.54
		WinLeft=0.05
		WinTop=0.17
        bVisibleWhenEmpty=true
		DefaultListClass="GUI.gbx_BrowserMultiColumnListLan"
	End Object
    Browser=cLanBrowser
}
