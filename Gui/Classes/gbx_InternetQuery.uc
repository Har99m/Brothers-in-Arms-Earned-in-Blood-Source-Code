
class gbx_InternetQuery extends gbx_InternetQueryBase;

// param1 = query arg list

var Automated   GUIMultiColumnListBox	        Browser;
var             gbx_BrowserMultiColumnList		BrowserList;
var Automated   GUILabel			            lblStatusLine;

var Automated	moCheckBox						ShowFullServersCheckBox;
var Automated	moCheckBox						ShowEmptyServersCheckBox;

var localized   string                          StringStatus;
var localized	string							StringShowFull;
var localized	string							StringShowEmpty;

var bool		bInitialShowFullServers;
var bool		bInitialShowEmptyServers;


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

	BrowserList.OnListItemDblClick = BrowserListItemOnDblClick;

	// set these first, otherwise the "Change" functions get called when it gets set...
	ShowFullServersCheckBox.Checked(PlayerOwner().bShowFullServers);
	ShowEmptyServersCheckBox.Checked(PlayerOwner().bShowEmptyServers);

	bInitialShowFullServers = PlayerOwner().bShowFullServers;
	bInitialShowEmptyServers = PlayerOwner().bShowEmptyServers;

	ShowFullServersCheckBox.SetCaption(StringShowFull);
	ShowFullServersCheckBox.OnChange = ShowFullServersChange;
	ShowFullServersCheckBox.TabOrder = 0;

	ShowEmptyServersCheckBox.SetCaption(StringShowEmpty);
	ShowEmptyServersCheckBox.OnChange = ShowEmptyServersChange;
	ShowEmptyServersCheckBox.TabOrder = 1;
}

function BrowserListItemOnDblClick(GUIComponent Sender, int Item)
{
	BrowserList.SetIndex(Item);

	if (hbtnA.bVisible)
	{
		OnAButton();
	}
}

function ShowFullServersChange(GUIComponent Sender)
{
	PlayerOwner().bShowFullServers = !PlayerOwner().bShowFullServers;

	// parse the server list
	ParseServerList();

	BeginServerProbes(ServerList);
}

function ShowEmptyServersChange(GUIComponent Sender)
{
	PlayerOwner().bShowEmptyServers = !PlayerOwner().bShowEmptyServers;

	// parse the server list
	ParseServerList();

	BeginServerProbes(ServerList);
}

function InternalOnClose(optional Bool bCancelled)
{
	// have the current bShowFullServers or bShowEmptyServers state changed from when this screen was created?...
	if ((bInitialShowFullServers != PlayerOwner().bShowFullServers) ||
		(bInitialShowEmptyServers != PlayerOwner().bShowEmptyServers))
	{
		// save the current bShowFullServers and bShowEmptyServers state in the .ini file...
		ConsoleCommand("LOADSAVE PROFILE UPDATENAMED NAME=\"" $ class'gbx_ProfileManager'.Static.GetProfileForController(self, 0) $"\"");
	}
}

function OnYButton()
{
	//GotoState('NoResults');//Why were we doing this ?  It causes problem when comming back from the 'create game' sub menu
	Controller.OpenMenu("GUI.gbx_InternetCreateMatch", LParam1);
}

// =======================================================================================================================================================
// Futility functions
// =======================================================================================================================================================
function ServerList_AddItem(out ServerInfo server)
{
	Super.ServerList_AddItem(server);
	BrowserList.AddServer( ServerList[ServerList.Length-1] );
}

function ServerList_Clear()
{
	Super.ServerList_Clear();
	BrowserList.Clear();
}

function ServerList_UpdatedItem(int listIndex)
{
	BrowserList.UpdateServer( ServerList[listIndex] );
}

function ServerList_Updated()
{
	if (ServerList.Length > 0)
		SetupAButton(stringJoin);
	else
		SetupAButton();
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
		SetupYButton(StringCreateMatch);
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
	function OnYButton()
	{
        ConsoleCommand("XLIVE CANCEL_QUERY" );
		global.OnYButton();
	}
}

state GotResults
{
    function BeginState()
    {
		GUILog("gbx_InternetQuery:GotResults::BeginState");
		lblStatusLine.SetCaption("");
		Super.BeginState();

		lblTextPrompt.Hide();
		if (ServerList.Length > 0)
			SetupAButton(stringJoin);
		else
			SetupAButton();
		SetupBButton(StringBack);
		SetupXButton(StringRefresh);
		SetupYButton(StringCreateMatch);

		// parse the server list
		ParseServerList();

		// begin the QOS update
		BeginServerProbes(ServerList);
		//###+ lbouchard : We want more accuracy for ping calculation
		SetTimer(0.001, true);
		//###-
	}

	function InternalOnClose(optional Bool bCancelled)
	{
		Global.InternalOnClose(bCancelled);
		SetTimer(0, false);
		EndServerProbes();
	}

	function Timer()
	{
                //###+ lbouchard : PING : PC Ping Implementation
		RefreshServerProbes();
                //###-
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
		//ConnectToServer(ServerList[BrowserList.Index]);
		if (ServerList[BrowserList.SortData[BrowserList.Index].SortItem].IsPasswordProtected)
		{
			GotoState('WaitingPwd');
		}
		else
		{
			GotoState('JoiningServer');
		}
	}

}

state NoResults
{
	function OnXButton()
	{
        GotoState('WaitingForResults');
	}
	function OnAButton();
}

state WaitingPwd
{
	function BeginState()
    {
		Controller.OpenMenu("GUI.gbx_UbiEnterPwd");
		SetTimer(0.25, true);
	}

	function EndState()
    {
		KillTimer();
    }

	function Timer()
	{
		if 	( class'gbx_UbiEnterPwd'.static.IsPwdMenuClose() )
		{
		    if (class'gbx_UbiEnterPwd'.static.GetPwd() != "")
		    {
		        mPassword = class'gbx_UbiEnterPwd'.static.GetPwd();
			    GotoState('JoiningServer');
			}
			else
			    GotoState('GotResults');
		}
	}
}

state JoiningServer
{
	function BeginState()
    {
		GUILog("gbx_InternetQuery:JoiningServer::BeginState");
		lblStatusLine.SetCaption(StringStatus);

		SetupAButton();
		SetupBButton();
		SetupXButton();
		SetupYButton();

		KillTimer();
		SetTimer(0.2, true);
	}

	function Timer()
	{
		KillTimer();
		if ( !ConnectToServer(ServerList[BrowserList.SortData[BrowserList.Index].SortItem]) )
		    GotoState('GotResults');
	}
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_UbiEnterPwd");
	C.PreloadMenu("GUI.gbx_InternetCreateMatch");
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

	Begin Object Class=GUILabel Name=cStatusLine
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Center
		bAcceptsInput=false;
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.050000
		WinLeft=0.100000
		WinTop=0.7200000
	End Object
	lblStatusLine=cStatusLine

	Begin Object Class=GUICheckBoxButton Name=cFullServerTheBox
		Graphic=Texture't_interface_mb.hud.dead_x'
	End Object

	Begin Object Class=moCheckBox Name=cShowFullServersCheckBox
	    MyCheckBox=cFullServerTheBox
		LabelJustification=TXTA_Right
		CaptionWidth=0.85000
		ComponentWidth=0.0748
		WinWidth=0.40000
		WinHeight=0.045000
		WinLeft=0.0500000
		WinTop=0.78000
		bHeightFromComponent=false
	End Object
	ShowFullServersCheckBox=cShowFullServersCheckBox

	Begin Object Class=GUICheckBoxButton Name=cEmptyServerTheBox
		Graphic=Texture't_interface_mb.hud.dead_x'
	End Object

	Begin Object Class=moCheckBox Name=cShowEmptyServersCheckBox
	    MyCheckBox=cEmptyServerTheBox
		LabelJustification=TXTA_Right
		CaptionWidth=0.85000
		ComponentWidth=0.0748
		WinWidth=0.40000
		WinHeight=0.045000
		WinLeft=0.5500000
		WinTop=0.78000
		bHeightFromComponent=false
	End Object
	ShowEmptyServersCheckBox=cShowEmptyServersCheckBox

	ScreenTitle="Ubi.com"
	StringStatus="Joining game on Ubi.com service.  Please wait..."
	StringQueryCommand="RUN_QUERY_INTERNET"
	bShowProfileLabels=false
    bShowOnlineIcon=true
	StringShowFull="Show Full Servers"
	StringShowEmpty="Show Empty Servers"
}
