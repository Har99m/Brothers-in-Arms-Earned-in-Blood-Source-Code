
class gbx_LiveQueryQuickMatch extends gbx_LiveQueryBase;

// param1 = query arg list

var automated gbx_MissionDisplay	MissionDisplay;
var automated array<moLabel>		MissionInfo;
var localized array<string>			MissionInfoCaptions;

var localized string				StringNextMatch;
var int								nCurrentServer;

// =======================================================================================================================================================
// Initialization
// =======================================================================================================================================================
function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
//	local float wTop;
	local int i;

	Super.InitComponent(MyController, MyOwner);

	for (i=0; i<MissionInfo.Length; i++)
	{
		MissionInfo[i].SetCaption(MissionInfoCaptions[i]);
	}

	LayoutControlArray(MissionInfo, 0.18, 0.02, LA_Left_Top);
	MapControls();
	FocusFirst(none);
}

// =======================================================================================================================================================
// Futility functions
// =======================================================================================================================================================
/*
// GBX:CEK: 4/24/2004 - yuck, need something way better than this...
function bool InOrder( out ServerInfo A, out ServerInfo B )
{
    if( A.IsDedicatedServer && !B.IsDedicatedServer )  // a > b
        return true;

    if( !A.IsDedicatedServer && B.IsDedicatedServer )  // a < b
        return false;

    if( (A.NumPlayers != 0) && (B.NumPlayers == 0) )
        return true;

    if( (A.NumPlayers == 0) && (B.NumPlayers != 0) )
        return false;

    if( (A.NumPlayers == 0) && (B.NumPlayers == 0) )
        return true;

	return true;
}
function ServerList_Updated()
{
    local int i, j;
    local ServerInfo tmp;

    for (i=0; i<ServerList.Length-1; i++)
    {
        for (j=i+1; j<ServerList.Length; j++)
        {
           if( !InOrder( ServerList[i], ServerList[j] ) )
            {
                tmp = ServerList[i];
                ServerList[i] = ServerList[j];
                ServerList[j] = tmp;
            }
        }
    }
}
*/

function ShowServer(out ServerInfo server)
{
	MissionDisplay.SetMissionFromMissionName(Server.MapFilename);
	MissionInfo[0].SetText(Server.HostName);
	MissionInfo[1].SetText(class'Gameplay.gbxMPMissionList'.Static.FindMissionName(Server.MapFilename, true));
	MissionInfo[2].SetText("" $ server.NumPlayers $ " / " $ server.MaxPlayers);
	MissionInfo[3].SetText(GetPingString(server.Ping));
}

function ShowNextServer()
{
    if( ServerList.Length == 0 )
        return;
    
    nCurrentServer = (nCurrentServer + 1) % ServerList.Length;
    ShowServer( ServerList[nCurrentServer] );
}

function DimServerResults(bool bDim)
{
	local int i;

	for (i=0; i<MissionInfo.Length; i++)
	{
		MissionInfo[i].EnableControl(!bDim);
	}

	if (bDim)
	{
		MissionDisplay.Hide();
	}
	else
	{
		MissionDisplay.Show();
	}
}

function bool ScreenOnDrawPre(Canvas C)
{
    local int i;

	C.DrawColor = Controller.BackgroundBoxColor;

	for (i=0; i<MissionInfo.Length; i++)
	{
		MissionInfo[i].MyComponent.DrawComponentBackground(C, 2.0, 2.0);
	}

	return Super.ScreenOnDrawPre(C);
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
		DimServerResults(true);
	}
}

state GotResults
{
    function BeginState()
    {
		GUILog("gbx_LiveQueryQuickMatch:GotResults::BeginState");
		Super.BeginState();
		lblTextPrompt.Hide();
		SetupAButton(stringJoin);
		SetupBButton(StringBack);

		// parse the server list
		ParseServerList();

		// begin the QOS update
		BeginServerProbes();
		SetTimer(1.0, true);

		// show the first server
		DimServerResults(false);
		ShowNextServer();

		// enable the X button if there is more than one server to cycle though
		if (ServerList.Length > 1)
			SetupXButton(StringNextMatch);
	}

	function InternalOnClose(optional Bool bCancelled)
	{
		SetTimer(0, false);
		EndServerProbes();
	}

	simulated function Timer()
	{
		RefreshServerProbes();
		if( ServerList.Length == 0 )
			return;

		ShowServer( ServerList[nCurrentServer] );
	}

	function OnXButton()
	{
		ShowNextServer();
	}

	function OnAButton()
	{
		ConnectToServer(ServerList[nCurrentServer]);
	}
}

defaultproperties
{
	ScreenTitle="Quick Match"
	StringQueryCommand="RUN_QUERY_QUICK_MATCH"
	StringNextMatch="Next Match"
	nCurrentServer=-1

	Begin Object Class=gbx_MissionDisplay Name=cMissionDisplay
		WinWidth=0.450
		WinHeight=0.580000
		WinLeft=0.500000
	End Object
	MissionDisplay=cMissionDisplay

	Begin Object Class=moLabel Name=cMissionInfo
		CompStyle="MenuOptionLabel"
		LabelJustification=TXTA_Center
		CaptionWidth=0.50
		ComponentWidth=0.40
		WinWidth=0.42000000
		WinHeight=0.1000
		WinLeft=0.0500000
		WinTop=0.28000
		bHeightFromComponent=false
		bVerticalLayout=true
		bNeverFocus=true
		bTabStop=false
	End Object

	MissionInfo(0)=cMissionInfo
	MissionInfo(1)=cMissionInfo
	MissionInfo(2)=cMissionInfo
	MissionInfo(3)=cMissionInfo

	MissionInfoCaptions(0)="Host Name"
	MissionInfoCaptions(1)="Mission"
	MissionInfoCaptions(2)="Players"
	MissionInfoCaptions(3)="Quality"
}
