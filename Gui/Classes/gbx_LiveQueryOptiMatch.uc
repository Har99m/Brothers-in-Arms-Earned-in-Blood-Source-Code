
class gbx_LiveQueryOptiMatch extends gbx_LiveQueryBase;

// param1 = query arg list

var Automated GUIMultiColumnListBox	Browser;
var gbx_BrowserMultiColumnList		BrowserList;

var float							PingTimeOut;

// =======================================================================================================================================================
// Initialization
// =======================================================================================================================================================
function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnYButtonEvent = OnYButton;
	BrowserList = gbx_BrowserMultiColumnList(Browser.List);

	SetupAButton();
	SetupXButton();
	SetupYButton();
}

function OnYButton()
{
	Controller.PlayClickSound(EClickSound.CS_Click);

	Controller.ReplaceMenu("GUI.gbx_LiveCreateMatch");
}

// =======================================================================================================================================================
// Futility functions
// =======================================================================================================================================================
function ServerList_Clear()
{
	Super.ServerList_Clear();
	BrowserList.Clear();
}

function ServerList_Updated()
{
	local int i;
	BrowserList.Clear();

	for (i=0; i<ServerList.Length; i++)
	{
		if (bFakeServerList || (ServerList[i].Ping != -1))
			BrowserList.AddServer( ServerList[i] );
	}
}

function SetupAButton(optional string newCap, optional string newHint)
{ 
	if (BrowserList.ServerList.Length == 0)
		Super.SetupAButton();
	else
		Super.SetupAButton(newCap, newHint);
}

// =======================================================================================================================================================
// =======================================================================================================================================================
// state logic
// =======================================================================================================================================================
// =======================================================================================================================================================
state WaitingToStartQuery
{
    function BeginState()
    {
		Super.BeginState();
		SetupAButton();
		SetupXButton();
		SetupYButton();
	}
}

state WaitingForResults
{
    function BeginState()
    {
		Super.BeginState();
		SetupAButton();
		SetupXButton();
		SetupYButton(StringCreateMatch);
	}
}

state GotResults
{
    function BeginState()
    {
		GUILog("gbx_LiveQueryOptiMatch:GotResults::BeginState");
		Super.BeginState();

		lblTextPrompt.Hide();
		SetupAButton();
		SetupBButton(StringBack);
		SetupXButton(StringRefresh);
		SetupYButton(StringCreateMatch);

		// parse the server list
		ParseServerList();

		// begin the QOS update
		PingTimeOut = PlayerOwner().Level.UniversalTimeSeconds + class'gbx_BrowseMatchBase'.default.DefaultPingTimeout;
		BeginServerProbes();
		SetTimer(0.5, true);
	}
	function EndState()
	{
		PingTimeOut = 0;
		Super.EndState();
	}

	function InternalOnClose(optional Bool bCancelled)
	{
		SetTimer(0, false);
		EndServerProbes();
	}

	function Timer()
	{
		RefreshServerProbes();

		if (BrowserList.ServerList.Length != 0)
			SetupAButton(stringJoin);

		if (!bFakeServerList && (BrowserList.ServerList.Length == 0) && (PlayerOwner().Level.UniversalTimeSeconds > PingTimeOut))
		{
			Controller.ReplaceMenu("GUI.gbx_LiveQueryNoResults","GUI.gbx_LiveCreateMatch");
		}
	}

	function OnXButton()
	{
        ConsoleCommand("XLIVE CANCEL_QUERY" );
        GotoState('WaitingForResults');
	}
	function OnYButton()
	{
        ConsoleCommand("XLIVE CANCEL_QUERY" );
		global.OnYButton();
	}

	function OnAButton()
	{
		if (BrowserList.Index != -1)
			ConnectToServer(BrowserList.ServerList[BrowserList.Index]);
	}

}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveQueryNoResults");
	C.PreloadMenu("GUI.gbx_LiveCreateMatch");
}

defaultproperties
{
	Begin Object class=GUIMultiColumnListBox Name=cBrowser
		WinWidth=0.9
		WinHeight=0.54
		WinLeft=0.05
		WinTop=0.17
        bVisibleWhenEmpty=true
        DefaultListClass="GUI.gbx_BrowserMultiColumnList"
	End Object
    Browser=cBrowser

	ScreenTitle="OptiMatch"
	StringQueryCommand="RUN_QUERY_OPTI_MATCH"
}
