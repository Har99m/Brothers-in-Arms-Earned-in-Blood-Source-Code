
class gbx_InternetQueryBase extends gbx_ScreenABXY
	Abstract;


var() Automated GUILabel			lblTextPrompt;

var array<ServerInfo>				ServerList;

var bool							bFakeServerList;
var bool							bGenFakeServers;
var bool							bSkirmishBrowser;

var() int							PingWarningThreshold; // warn about bad network if server ping >=
var() localized String				PingLabels[5];
var localized string				StringGettingList;
var string							StringQueryCommand;



var string                          mPassword;

var ServerInfo						ConnectServer;


// =======================================================================================================================================================
// Initialization
// =======================================================================================================================================================
function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	InitExecution();

//###+ lbouchard : LINKLOSS: Check the connection link for Ubi.com Games
    if (!IsSystemLinkGame())
		bRequireLink=true;
//###-    


	lblTextPrompt.Caption = StringGettingList;
	lblTextPrompt.Hide();

	OnAButtonEvent = OnAButton;
	OnBButtonEvent = OnBButton;
	OnXButtonEvent = OnXButton;
	OnClose = InternalOnClose;
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);
	bSkirmishBrowser = (Param1 ~= "SKIRMISH");

    GotoState('WaitingToStartQuery');
}

function OnAButton();
function OnXButton();
function OnBButton()
{
	KillTimer();
	BaseOnBButton();
}

function InternalOnClose(optional Bool bCancelled);

// =======================================================================================================================================================
// Futility functions
// =======================================================================================================================================================
// override!
function ServerList_AddItem(out ServerInfo server)
{
	local int i;

	i = ServerList.Length;
	ServerList.Length = i+1;
	ServerList[i] = server;
}

function ServerList_Clear()
{
	ServerList.Length = 0;
}
function ServerList_UpdatedItem(int listIndex);			// called when an entry's ping has been updated
function ServerList_Updated();							// called after the server list has been parsed

// retrieves the list of servers
// uses AddItem, Clear and Sort functions above
final function ParseServerList()
{
    local int Count;
    local int i;
    local string ServerLine, S;
	local ServerInfo server;
	local string sModName;
	local bool bShowFullServers;
	local bool bShowEmptyServers;

	if (bFakeServerList) return;

	sModName = GetConfigString("ModName", "Engine.GameEngine", "GIni");

	if (sModName == "")  // ModName= not found in .ini file?...
		sModName="EarnedInBlood";  // reset to the BiA:EiB default

	bShowFullServers = PlayerOwner().bShowFullServers;
	bShowEmptyServers = PlayerOwner().bShowEmptyServers;

    Count = class'GameService.GameService'.static.ServerQueryGetCount();

	ServerList_Clear();
    for( i = 0; i < Count; i++ )
    {
		class'GameService.GameService'.static.ServerQueryGetResult(i, ServerLine);
		
		server.ContextID = i;
		server.ModName = ParseToken(ServerLine);
		server.GameType = ParseToken(ServerLine);
        server.HostName = ParseToken(ServerLine);
        server.MapFilename = ParseToken(ServerLine);
        server.NumPlayers = int(ParseToken(ServerLine));
        server.MaxPlayers = int(ParseToken(ServerLine));
		server.LobbyID = int(ParseToken(ServerLine));
		server.RoomID = int(ParseToken(ServerLine));        
		server.IsDedicatedServer = bool(ParseToken(ServerLine));
        server.IsPasswordProtected = bool(ParseToken(ServerLine));
        server.ServerExtPingAddress = int(ParseToken(ServerLine));
        server.ServerExtPingPort    = int(ParseToken(ServerLine));
        server.ServerAltPingAddress = int(ParseToken(ServerLine));
        server.ServerAltPingPort    = int(ParseToken(ServerLine));

        S = ParseToken(ServerLine);
        if( S != "###" )
        {
            log("Expected ### got:"@ S, 'Error' );
            break;
        }
              
		// hide servers that are full?...
		if (!bShowFullServers && (server.NumPlayers == server.MaxPlayers))
			continue;  // don't add this one to the list
              
		// hide servers that are empty?...
		if (!bShowEmptyServers && (server.NumPlayers == 0))
			continue;  // don't add this one to the list

		if (bSkirmishBrowser != (server.GameType ~= "gbxGameplay.WargameSkirmish"))
		{
			GUILog("Skipping mismatched skirmish server :" @server.HostName);
			continue;
		}

		// does the mod running on the server match the ModName in the .ini file?...
		if (server.ModName ~= sModName)  // match?
		{
			server.MapName = class'Gameplay.gbxMPMissionList'.Static.FindMissionName(server.MapFilename);
			server.GameName = server.GameType;
			server.GameAcronym = "???";

			server.Ping = -1; // unknown

			ServerList_AddItem(server);
	    }
    }

	ServerList_Updated();
}

// QOS Update funcs
function BeginServerProbes( out Array<ServerInfo> Servers )
{
	//###+ lbouchard : PING : PC Ping Implementation
    local int i;
	if (bFakeServerList) return;
	
	class'IpDrv.PingManagerInterface'.static.Init();	

	for( i=0; i<Servers.Length; i++ )
    {
		// ping the external address
		class'IpDrv.PingManagerInterface'.static.AddPing(Servers[i].ServerExtPingAddress, Servers[i].ServerExtPingPort);

		// ping the internal address
		class'IpDrv.PingManagerInterface'.static.AddPing(Servers[i].ServerAltPingAddress, Servers[i].ServerAltPingPort);
    }	
	//###-
}

function bool RefreshServerProbes()
{
	
	//###+ lbouchard : PING : PC Ping Implementation    

    local int i;
    local bool Dirty;

	local int ExtPing;
	local int AltPing;

	if (bFakeServerList) return false;

    class'IpDrv.PingManagerInterface'.static.Poll();
	
    for( i=0; i<ServerList.Length; i++ )
    {
	   ExtPing = class'IpDrv.PingManagerInterface'.static.FetchPing(ServerList[i].ServerExtPingAddress, ServerList[i].ServerExtPingPort);
	   AltPing = class'IpDrv.PingManagerInterface'.static.FetchPing(ServerList[i].ServerAltPingAddress, ServerList[i].ServerAltPingPort);
	
	   if (ServerList[i].Ping == -1)
	   {
			// means the Ping hasnt been set yet for this server, we only set it once
		   if ((AltPing == -1) && (ExtPing == -1))
		   {			
			   // We do nothing, no meaning full results yet
		   }
		   else if ((AltPing == -2) && (ExtPing == -2))
		   {
			   // Both ip addresses timed out
				ServerList[i].Ping = -2;
				ServerList_UpdatedItem(i);
				Dirty = true;
		   }
		   else if (AltPing>=0)
		   {
			    // delete the other ping, we don't need it
				class'IpDrv.PingManagerInterface'.static.DeletePing(ServerList[i].ServerExtPingAddress, ServerList[i].ServerExtPingPort);

			    ServerList[i].Ping = AltPing;
				ServerList_UpdatedItem(i);
				Dirty = true;
		   }
		   else 
		   {
			    // delete the other ping, we don't need it
				class'IpDrv.PingManagerInterface'.static.DeletePing(ServerList[i].ServerAltPingAddress, ServerList[i].ServerAltPingPort);

			    ServerList[i].Ping = ExtPing;
				ServerList_UpdatedItem(i);
				Dirty = true;
		   }
	   }
    }        
    return Dirty;
}

function EndServerProbes()
{
	if (bFakeServerList) return;
	
	//###+ lbouchard : PING : PC Ping Implementation
	class'IpDrv.PingManagerInterface'.static.CancelPings();
	class'IpDrv.PingManagerInterface'.static.UnInit();
	//###-


}

static function string GetPingString(int ping)
{
    //###+ lbouchard: PING : PC Ping Implementation
    if( Ping == -2 )
        return "---";  // timed out
    else if( Ping == -1 )
        return "...";  // pending
    else if( Ping < 100 )
        return Default.PingLabels[1];
    else if( Ping < 200 )
        return Default.PingLabels[2];
    else if( Ping < 300 )
        return Default.PingLabels[3];

	return Default.PingLabels[4];
    //###-
   
}

function bool VerifyJoinGame()
{
	if (class'gbx_DlgMissingMap'.Static.PromptNeedMap(self, ConnectServer.MapFilename))
		return false;

	if (ConnectServer.MaxPlayers - ConnectServer.NumPlayers < 1)
	{
		PopErrorMessage(class'gbx_BrowseMatchLanPC'.default.StringServerFull);
		return false;
	}

	return true;
}

function OnJoinGame()
{
	local string URL;
	local string hostName;

	hostName = ConnectServer.HostName;
	ReplaceText(hostName, " ", "_");


	URL = "0.0.0.0" $ ":" $ 0
		$ "/" $ ConnectServer.MapFilename
		$ "?LobbyId=" $ ConnectServer.LobbyID
		$ "?RoomId="  $ ConnectServer.RoomID
		$ "?HostName=" $ hostName;

	if (mPassword != "")
	{
		URL = URL $ "?Password=" $ mPassword;
	}

	GUILog("gbx_InternetQueryBase::ConnectToServer: URL="$URL);

	// launch!
	PlayerOwner().ClientTravel( URL, TRAVEL_Absolute, false );
	Controller.CloseAll(false);
}



function bool ConnectToServer(out ServerInfo server)
{
	if (bFakeServerList) 
	    return false;
	
	ConnectServer = server;

	if (VerifyJoinGame())
	{
		OnJoinGame();
		return true;
    }
    else
        return false;
}


function bool ServerJoinPromptAnswer(string answer)
{
	if ((answer ~= "YES") || (answer ~= "OK"))
	{
		OnJoinGame();
		return false;
	}
	
	mPassword = "";
	return true;
}

function PopErrorMessage(string promptString)
{
	local gbx_ScreenQuestion dlg;

	dlg = LaunchQuestionDialog(Controller, promptString, "BACK NONE");
	dlg.OnAnswer = None;
}

// =======================================================================================================================================================
// debug stuff
// =======================================================================================================================================================
function RandomizeServer( out ServerInfo S )
{
	local int mapindex;

    S.HostName = "TESTING-" $ String( Rand(1000) );

	mapindex = Rand( class'Gameplay.gbxMPMissionList'.Static.GetMissionCount() );
    S.MapFilename = class'Gameplay.gbxMPMissionList'.Static.GetMap(mapindex);
    S.MapName = class'Gameplay.gbxMPMissionList'.Static.GetMissionName(mapindex);

	if (Rand(2) == 1)
		S.IsDedicatedServer = true;
	else
		S.IsDedicatedServer = false;

    S.MaxPlayers = Rand( 3 ) + 2;
    S.NumPlayers = Rand( S.MaxPlayers + 1 );

    S.Ping = Rand(200) + 20;
}

function GenerateRandomServers()
{
	local int i, count;
	local ServerInfo server;

	ServerList_Clear();

	count = Rand(25) + 5;
	for (i=0; i<count; i++)
	{
		RandomizeServer(server);
		ServerList_AddItem(server);
	}

	ServerList_Updated();
}

// =======================================================================================================================================================
// =======================================================================================================================================================
// state logic
// =======================================================================================================================================================
// =======================================================================================================================================================

// =======================================================================================================================================================
// state WaitingToStartQuery
// =======================================================================================================================================================
state WaitingToStartQuery
{
    function BeginState()
    {
//        Timer();
        SetTimer( 1.0, true );

		SetupAButton();
		SetupBButton(StringBack);
		SetupXButton();
		lblTextPrompt.Show();
	}
    
    function Timer()
    {
// GUITODO:        if( Level.TimeSeconds > PlayerController(Owner).NextMatchmakingQueryTime )
            GotoState('WaitingForResults');
    }

    function EndState()
    {
        SetTimer( 0, false );
    }
}

// =======================================================================================================================================================
// state WaitingForResults
// =======================================================================================================================================================
state WaitingForResults
{
    function BeginState()
    {
// GUITODO        PlayerController(Owner).NextMatchmakingQueryTime = Level.TimeSeconds + class'PlayerController'.default.TimeBetweenMatchmakingQueries;    
		SetupAButton();
		SetupBButton(StringBack);
		SetupXButton();
		lblTextPrompt.Show();

		bFakeServerList = false;
        class'GameService.GameService'.static.ServerQuery();
        SetTimer( 0.1, true );
    }

    function EndState()
    {
        SetTimer( 0, false );
    }

    function Timer()
    {
        local bool bQueryCompleted;
        local int ResultCount;
        
		bQueryCompleted = class'GameService.GameService'.static.ServerQueryIsFinished();
        
        if( !bQueryCompleted ) // Still waiting.
            return;

        SetTimer( 0, false );
	
		ResultCount = class'GameService.GameService'.static.ServerQueryGetCount();

		GUILog("Internet Matchmaking query success.  Results=" $ResultCount);
        if( ResultCount == 0 )
		{
			if (bGenFakeServers)
			{
				GUILog("############## Generating fake server list #####################");
				GenerateRandomServers();
				bFakeServerList=true;
				GotoState('GotResults');
			}	
			else
			{
			    ServerList_Clear();
				Controller.OpenMenu("GUI.gbx_InternetQueryNoResults", LParam1);
				GotoState('NoResults');
			}
		}
        else
		{
			GotoState('GotResults');
		}
    }

	function OnBButton()
	{
        ConsoleCommand("XLIVE CANCEL_QUERY" );
		global.OnBButton();
	}
}

state GotResults
{
}

state NoResults
{
    function BeginState()
    {
		SetupAButton();
		SetupBButton(StringBack);
		SetupXButton(StringRefresh);
		SetupYButton(StringCreateMatch);
		lblTextPrompt.Hide();
	}
}

defaultproperties
{
	Begin Object Class=GUILabel Name=cTextPrompt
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
	lblTextPrompt=cTextPrompt

    PingLabels(0)="?"
    PingLabels(1)="****"
    PingLabels(2)="***"
    PingLabels(3)="**"
    PingLabels(4)="*"
	PingWarningThreshold=200


	bGenFakeServers=false
	bFakeServerList=false

	StringGettingList="Getting list of matches.  Please stand by..."
	StringQueryCommand=""
	bShowProfileLabels=false
    bShowOnlineIcon=true
}
