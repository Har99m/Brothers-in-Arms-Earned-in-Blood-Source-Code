
class gbx_BrowseMatchBase extends gbx_ScreenABXY
	Abstract;


var() Automated GUILabel			lblTextPrompt;
var Automated GUIMultiColumnListBox	Browser;
var gbx_BrowserMultiColumnListBase	BrowserList;

var localized string				StringBrowsePrompt;
var localized string				StringServerFull;

var float							DefaultPingTimeout;
var bool							bSkirmishBrowser;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	InitExecution();

	SetupYButton(StringCreateMatch);
	OnOpen = BrowserOnOpen;
	OnClose = BrowserOnClose;
	OnAButtonEvent = OnJoinGameButton;
	BrowserList = gbx_BrowserMultiColumnListBase(Browser.List);
	BrowserList.OnListItemDblClick = BrowserListItemOnDblClick;

	lblTextPrompt.SetCaption(StringBrowsePrompt);
}

event HandleParameters( string Param1, string Param2 )
{
	Super.HandleParameters(Param1, Param2);

	bSkirmishBrowser = (Param1 ~= "SKIRMISH");
}

function BrowserOnOpen();
function BrowserOnClose(optional Bool bCancelled);

function BrowserListItemOnDblClick(GUIComponent Sender, int Item)
{
	BrowserList.SetIndex(Item);

	if (hbtnA.bVisible)
	{
		OnJoinGameButton();
	}
}

function Clear()
{
	BrowserList.Clear();
}

function bool ShouldFilterServer(ServerInfo server)
{
	if (server.NumPlayers >= server.MaxPlayers)
	{
		GUILog("Skipping full server :" @server.HostName);
		return true;
	}

	if (bSkirmishBrowser != (server.GameType ~= "gbxGameplay.WargameSkirmish"))
	{
		GUILog("Skipping mismatched skirmish server :" @server.HostName);
		return true;
	}

	return false;
}

// =======================================================================================================================================================
// server joining
// =======================================================================================================================================================
function OnJoinGame(ServerInfo server);

//###+ lbouchard : Use the SystemLink argument, even for PC Lan Games
function string GetExtraJoinParams()
{
	return "?SystemLink";
}
//###-


function bool VerifyJoinGame(ServerInfo server)
{
	if (class'gbx_DlgMissingMap'.Static.PromptNeedMap(self, server.MapFilename))
		return false;

	if (server.MaxPlayers - server.NumPlayers < 1)
	{
		PromptServerFull(server);
		return false;
	}

	return true;
}

function OnJoinGameButton()
{
	local ServerInfo server;

	GUILog("gbx_BrowseMatchLan::OnJoinGame Index=" $BrowserList.Index);
	Controller.PlayClickSound(EClickSound.CS_Click);
	if (BrowserList.Index == -1)
		return;

	server = BrowserList.ServerList[BrowserList.SortData[BrowserList.Index].SortItem];
	if (VerifyJoinGame(server))
		OnJoinGame(server);
}

function PromptServerFull(ServerInfo server)
{
	local gbx_ScreenQuestion dlg;

	dlg = LaunchQuestionDialog(Controller, StringServerFull, "CONTINUE NONE");
//	dlg.OnAnswer = ServerFullPromptAnswer;
}

function bool ServerFullPromptAnswer(string answer)
{
	if (answer ~= "OK")
	{
		GUILog("ServerFullPromptAnswer Index=" $BrowserList.Index);
		if (BrowserList.Index != -1)
		{
			OnJoinGame(BrowserList.ServerList[BrowserList.SortData[BrowserList.Index].SortItem]);
			return false;
		}
	}

	return true;
}

function DoRefresh();

function OnXButton()
{
	DoRefresh();
}

defaultproperties
{
	Begin Object Class=GUILabel Name=cTextPrompt
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bTabStop=false
		bDrawToFit=true
		WinWidth=0.900000
		WinHeight=0.050000
		WinLeft=0.050000
		WinTop=0.7200000
	End Object
	lblTextPrompt=cTextPrompt

	Begin Object class=GUIMultiColumnListBox Name=cBrowser
		WinWidth=0.9
		WinHeight=0.54
		WinLeft=0.05
		WinTop=0.17
        bVisibleWhenEmpty=true
        DefaultListClass="GUI.gbx_BrowserMultiColumnList"
	End Object

    Browser=cBrowser

	DefaultPingTimeout=15.0
	bSkirmishBrowser=false

	StringServerFull="The game does not have enough openings for all the players on your console."		// DO NOT MERGE INTO XBOX
}
