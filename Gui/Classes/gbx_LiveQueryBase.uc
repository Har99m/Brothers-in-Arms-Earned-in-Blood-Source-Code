
class gbx_LiveQueryBase extends gbx_ScreenABXY
	Abstract;

// param1 = query arg list


var() Automated GUILabel			lblTextPrompt;

var array<ServerInfo>				ServerList;

var bool							bFakeServerList;
var bool							bGenFakeServers;

var() int							PingWarningThreshold; // warn about bad network if server ping >=
var() localized String				PingLabels[5];
var localized string				StringGettingList;
var string							StringQueryCommand;

var ServerInfo						ConnectServer;
// =======================================================================================================================================================
// Initialization
// =======================================================================================================================================================
function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	InitExecution();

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
function ServerList_Updated();							// called after the server list has been parsed

// retrieves the list of servers from the XLIVE query manager
// uses AddItem, Clear and Sort functions above
final function ParseServerList()
{
    local int Count;
    local int i;
    local String ServerLine, S;
	local ServerInfo server;

	if (bFakeServerList) return;

    Count = int( ConsoleCommand("XLIVE GETQUERYCOUNT") );

	ServerList_Clear();
    for( i = 0; i < Count; i++ )
    {
        ServerLine = ConsoleCommand("XLIVE GETQUERYRESULTS" @ i );

		server.ContextID = i;
        server.HostName = ParseToken(ServerLine);
        server.MapFilename = ParseToken(ServerLine);
        server.NumPlayers = int(ParseToken(ServerLine));
        server.MaxPlayers = int(ParseToken(ServerLine));
        server.URLAppend = ParseToken(ServerLine);
        
//        assert( server.URLAppend != "###" );
        
        S = ParseToken(ServerLine);
        if( S != "###" )
        {
            log("Expected ### got:"@ S, 'Error' );
            break;
        }
        
        server.MapName = class'Gameplay.gbxMPMissionList'.Static.FindMissionName(server.MapFilename);
        server.GameName = server.GameType;
        server.GameAcronym = "???";


        server.Ping = -1; // unknown

		ServerList_AddItem(server);
    }

	ServerList_Updated();
}

// QOS Update funcs
function BeginServerProbes()
{
    local string ProbeString;
    local int i;

	if (bFakeServerList) return;

	for( i=0; i<ServerList.Length; i++ )
    {
        if( ServerList[i].URLAppend != "" )
            ProbeString = ProbeString @ "0.0.0.1" $ ServerList[i].URLAppend;
    }

    ConsoleCommand("XLIVE QOS_LOOKUP"@ProbeString);
}

function bool RefreshServerProbes()
{
    local string ProbeResponse;
    local int i, p;
    local bool Dirty;

	if (bFakeServerList) return false;

    ProbeResponse = ConsoleCommand("XLIVE QOS_REFRESH_RESULTS");

    for( i=0; i<ServerList.Length; i++ )
    {
        p = int(ParseToken(ProbeResponse));
/*
        if( default.FakePings )
        {
            if( ServerList[i].Ping < 0 )
                p = Clamp(Rand(100) - 90, -1, 100);
            else
                p = ServerList[i].Ping;
        }
*/        
        if( ServerList[i].Ping != p )
        {
            ServerList[i].Ping = p;
            Dirty = true;
        }
    }   

	if (Dirty)
		ServerList_Updated();

    return Dirty;
}

function EndServerProbes()
{
	if (bFakeServerList) return;

	ConsoleCommand("XLIVE QOS_RELEASE");
}

static function string GetPingString(int ping)
{
    if( Ping == -1 )
        return Default.PingLabels[0]; // no ping reply
    else if( Ping < 50 )
        return Default.PingLabels[1];
    else if( Ping < 100 )
        return Default.PingLabels[2];
    else if( Ping < 200 )
        return Default.PingLabels[3];

    return Default.PingLabels[4];
}

function bool VerifyJoinGame()
{
	local int needPlayers;

	if (class'gbx_DlgMissingMap'.Static.PromptNeedMap(self, ConnectServer.MapFilename))
		return false;

	if (class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 1) && Controller.LiveFunc.IsSignedIn(1))
		needPlayers = 2;
	else
		needPlayers = 1;

	if (ConnectServer.MaxPlayers - ConnectServer.NumPlayers < needPlayers)
	{
		PromptServerJoin(class'gbx_BrowseMatchBase'.default.StringServerFull, "OK NONE", true);
		return false;
	}

    if( ConnectServer.Ping >= PingWarningThreshold || ConnectServer.Ping==-1 )
	{
		PromptServerJoin(Controller.LiveFunc.LocalizedError("WARNING_BAD_NETWORK"), "OKBACK NONE");
		return false;
	}

	return true;
}

function OnJoinGame()
{
	local string URL;
	local string hostName;

	// add the split if controller 2 is signed in
	if (class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 1) && Controller.LiveFunc.IsSignedIn(1))
	{
		class'gbx_ProfileManager'.Static.SetupProfiles(self);
	}

	// wire up the controllers
	Controller.ApplyControllersToViewports();

	hostName = ConnectServer.HostName;
	ReplaceText(hostName, " ", "_");

	URL = "0.0.0.1" $ ConnectServer.URLAppend;
    URL = URL $ "?HostName=" $ hostName $ "?Game=" $ ConnectServer.GameType $"?Live";
	GUILog("gbx_LiveQueryBase::OnJoinGame: URL="$URL);

	// launch!
	PlayerOwner().ClientTravel( URL, TRAVEL_Absolute, false );
	Controller.CloseAll(false);
}

function ConnectToServer(out ServerInfo server)
{
	if (bFakeServerList) return;

	Controller.PlayClickSound(EClickSound.CS_Click);

	ConnectServer = server;
	if (VerifyJoinGame())
		OnJoinGame();
}

function bool ServerJoinPromptAnswer(string answer)
{
	if ((answer ~= "YES") || (answer ~= "OK"))
	{
		OnJoinGame();
		return false;
	}

	return true;
}

function PromptServerJoin(string promptString, optional string buttons, optional bool bCantJoin)
{
	local gbx_ScreenQuestion dlg;

	if (buttons == "")
		buttons = "YESNO AREYOUSURE";

	dlg = LaunchQuestionDialog(Controller, promptString, buttons);

	if (!bCantJoin)
		dlg.OnAnswer = ServerJoinPromptAnswer;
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
        ConsoleCommand("XLIVE" @StringQueryCommand @LParam1);
        SetTimer( 0.1, true );
    }

    function EndState()
    {
        SetTimer( 0, false );
    }

    function Timer()
    {
        local String QueryState;
        local int ResultCount;
        
        QueryState = ConsoleCommand("XLIVE GETMATCHSTATE");
        
        if( QueryState == "QUERY" ) // Still waiting.
            return;

        SetTimer( 0, false );

        if( QueryState != "QUERYRESULTS" )
        {
			Controller.LiveFunc.LiveErrorMessage("MATCHMAKING_QUERY_FAILED", true);
            return;
        }
        
        ResultCount = int( ConsoleCommand("XLIVE GETQUERYCOUNT") );

		GUILog("XLIVE Matchmaking query success.  Results=" $ResultCount);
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
				Controller.ReplaceMenu("GUI.gbx_LiveQueryNoResults","GUI.gbx_LiveCreateMatch");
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

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveQueryNoResults");
	C.PreloadMenu("GUI.gbx_LiveCreateMatch");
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

	bRequireLink=true
	bRequireLive=true
	bPortLockedOnly=true
}
