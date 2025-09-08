
class gbx_InternetCreateMatch extends gbx_CreateMatchBase;

var	moSpinListControl			spnPlayers;
var moEditBox					EditServerName;
var moEditBox					EditPassword;
var() Automated GUILabel		lblStatusLine;

var localized string			StringStatusCreate;
var int							ServerNameMaxLen;
var int							PasswordMaxLen;
var bool						bSkirmishBrowser;

var string						strBadCharsServerName;

//###+ lbouchard
function bool RegisterServerOnline (string serverName, string password)
{
	if (bSkirmishBrowser)
	{
		LaunchSkirmish(Controller,2,"ServerName="$serverName$"?Password="$password);
	}
	else
	{
		Launch("?ServerName="$serverName$"?Password="$password);
	}

	return true;
}
//###-

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    local string szUserName;

	Super.InitComponent(MyController, MyOwner);
	InitExecution();
	
//###+ lbouchard : LINKLOSS: Check the connection link for Ubi.com Games
    if (!IsSystemLinkGame())
		bRequireLink=true;
//###- 	

	OnAButtonEvent = OnAccept;

	spnPlayers = moSpinListControl(MyComponents[1]);
	
	EditServerName = moEditBox(MyComponents[2]);
	EditServerName.MyEditBox.MaxWidth = ServerNameMaxLen;
	EditServerName.MyEditBox.VerifyInput = VI_ServerName;

	EditPassword = moEditBox(MyComponents[3]);
	EditPassword.MyEditBox.MaxWidth = PasswordMaxLen;
    
	spnPlayers.AddFromList(PlayersSelectList);
	spnPlayers.SetIndex(1);

    SetPageReadOnly(false);

	class'GameService.GameService'.static.GetUserName(szUserName);
    if (szUserName=="")
        szUserName = class'gbx_ProfileManager'.Static.GetProfileForController(self, 0);

	EditServerName.SetText(szUserName);
}

event HandleParameters( string Param1, string Param2 )
{
	Super.HandleParameters(Param1, Param2);

	bSkirmishBrowser = (Param1 ~= "SKIRMISH");
	if (bSkirmishBrowser)
	{
		MyComponents[0].Hide();
		MyComponents[1].Hide();
		MissionDisplay.Hide();

		DoComponentLayout();
	}
}

static function bool VI_ServerName(string currentString, string newChar)
{
	newChar = Left(newChar,1);

	if (InStr(default.strBadCharsServerName $ "\"", newChar) != -1)
		return false;

	return true;
}

function string BuildLaunchString()
{
	local string launchStr;

	launchStr = Super.BuildLaunchString() $ "?WasInvited=true" $ "?maxplayers=" $GetMaxPlayers(spnPlayers.GetIndex());

	return launchStr;
}

function OnAccept()
{
	GUILog("gbx_InternetCreateMatch::OnAccept()");

	GotoState('RegisterServer');
}

function string GetServerName()
{
    local string szUserName;

	class'GameService.GameService'.static.GetUserName(szUserName);

	if (EditServerName.GetText() != "")
		return EditServerName.GetText();
	else if (szUserName != "")
		return szUserName;
	else if (class'gbx_ProfileManager'.Static.GetProfileForController(self, 0) != "")
		return class'gbx_ProfileManager'.Static.GetProfileForController(self, 0);
	else
		return "EiBServer";
}

state RegisterServer
{
	function BeginState()
    {
		GUILog("gbx_InternetCreateMatch:RegisterServer::BeginState");

        SetPageReadOnly(true);
        
        RegisterServerOnline(GetServerName(), EditPassword.GetText() );		
        
        /*###+ lbouchard : skip directly to the launch of the server
		class'GameService.GameService'.static.SetIsServer(1);
		class'GameService.GameService'.static.EnableServerService();
		class'GameService.GameService'.static.UpdateGameData(spnMissionSelect.GetExtra());
		
		class'GameService.GameService'.static.RegisterServer(
			GetServerName(),
			GetMaxPlayers(spnPlayers.GetIndex()),
			PlayerOwner().Level.Game.GetServerPort(),
			EditPassword.GetText() );
		SetTimer(0.5, true);
		lblStatusLine.SetCaption(StringStatusCreate);
		*/
		
	}

	function EndState()
    {
        SetTimer( 0, false );
		lblStatusLine.SetCaption("");
    }

	function Timer()
	{
		local bool test;
		local int errorType;
		local int error;
		local string errorMessage;

		test = class'GameService.GameService'.static.RegisterServerIsFinished();
		if (test)
		{
			test = class'GameService.GameService'.static.RegisterServerGetResult(errorType, error);
			if (test)
			{
				Launch();
			}
			else
			{
                SetPageReadOnly(false);
				errorMessage = class'GameService.GameServiceError'.static.GetErrorMessage(errorType, error);
				LaunchErrorDialog(Controller, errorMessage, "OK NONE");
				GotoState('');
			}
		}
	}
}

function SetPageReadOnly(bool bValue)
{
    if (bValue)
    {
        SetupAButton();
        SetupBButton();
    }
    else
    {
        SetupAButton(ACaption);
        SetupBButton(BCaption);
    }
    
    MyComponents[1].EnableControl(!bValue);
    spnMissionSelect.EnableControl(!bValue);
    EditPassword.EnableControl(!bValue);
    EditServerName.EnableControl(!bValue);
}

defaultproperties
{
	Begin Object Class=GUILabel Name=cStatusLine
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Center
		bAcceptsInput=false;
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.050000
		WinLeft=0.100000
		WinTop=0.7700000
	End Object
	lblStatusLine=cStatusLine

	ServerNameMaxLen=24
	PasswordMaxLen=8

	MyComponents(1)=cSpinMenuOptionV
	MyComponents(2)=cEditMenuOptionV
	MyComponents(3)=cEditMenuOptionV

	MyCaptions(1)="Players"
	MyCaptions(2)="Server Name"
	MyCaptions(3)="Password"

	ScreenTitle="Create Ubi.com Match"
	StringStatusCreate="Creating match on Ubi.com service.  Please wait..."

	bShowProfileLabels=false
    bShowOnlineIcon=true

	strBadCharsServerName="#?_"
}
