class gbx_LiveErrorMessage extends gbx_ScreenABXY;

// Args: <OPERATION_NAME>

var() Automated GUILabel lblErrorText;
/*
var() Automated GUILabel lblServiceNumber;
var() Automated GUILabel lblServiceCode;

var() Automated GUILabel lblErrorNumber;
var() Automated GUILabel lblErrorCode;
*/
var() String LiveErrorCode;
var() String LiveErrorNumber;
var() String LiveErrorString;

var() String LiveServiceCode;
var() String LiveServiceNumber;
var() String LiveServiceString;

var string	LastLiveErrorString;
var string	LastAuthErrorCode;

const LivePrefix = "XONLINE_";

var() String LastErrorDash;
var() localized String StringDashMain;
var() localized String StringDashError;
var() localized String StringDashMemory;
var() localized String StringDashSettings;
var() localized String StringDashMusic;
var() localized String StringDashNetwork;
var() localized String StringDashNewAccount;
var() localized String StringDashManageAccount;
var() localized String StringDashOnlineMenu;

var() localized String StringReadMessage;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	// suppress if we're outside of a live match/main menu
	if (!Controller.LiveFunc.IsLiveMode() && !PlayerOwner().Level.IsMenuMap())
	{
		Controller.CloseMenu(false);
		return;
	}

	OnAButtonEvent = OnAccept;
	OnBButtonEvent = OnBack;
}


event HandleParameters(string Param1, string Param2)
{
    local String OperationName;
    local String S;
	local string DashErrorString;

    Super.HandleParameters( Param1, Param2 );

    OperationName = Param1;
        
    LastErrorDash = ConsoleCommand("XLIVE ALLOW_BOOT_TO_DASH");
  
	if (LastErrorDash == "")
		DashErrorString = "";
    if( LastErrorDash == "XLD_LAUNCH_DASHBOARD_MAIN_MENU" )
		DashErrorString = StringDashMain;
    else if( LastErrorDash == "XLD_LAUNCH_DASHBOARD_ERROR" )
		DashErrorString = StringDashError;
    else if( LastErrorDash == "XLD_LAUNCH_DASHBOARD_MEMORY" )
		DashErrorString = StringDashMemory;
    else if( LastErrorDash == "XLD_LAUNCH_DASHBOARD_SETTINGS" )
		DashErrorString = StringDashSettings;
    else if( LastErrorDash == "XLD_LAUNCH_DASHBOARD_MUSIC" )
		DashErrorString = StringDashMusic;
    else if( LastErrorDash == "XLD_LAUNCH_DASHBOARD_NETWORK_CONFIGURATION" )
		DashErrorString = StringDashNetwork;
    else if( LastErrorDash == "XLD_LAUNCH_DASHBOARD_NEW_ACCOUNT_SIGNUP" )
		DashErrorString = StringDashNewAccount;
    else if( LastErrorDash == "XLD_LAUNCH_DASHBOARD_ACCOUNT_MANAGEMENT" )
		DashErrorString = StringDashManageAccount;
    else if( LastErrorDash == "XLD_LAUNCH_DASHBOARD_ONLINE_MENU" )
		DashErrorString = StringDashOnlineMenu;
    else
	{
        GUILog( "Unknown value for ALLOW_BOOT_TO_DASH:" @ LastErrorDash );
	}
    
	SetupBButton(DashErrorString);

    S = ReadLastErrorString(self);
	GUILog("LASTERROR result=" $S);

    LiveErrorCode = ParseToken(S);
    LiveErrorNumber = ParseToken(S);
    LiveErrorString = ParseToken(S);

    LiveServiceCode = ParseToken(S);
    LiveServiceNumber = ParseToken(S);
    LiveServiceString = ParseToken(S);

	if (Param2 != "")
	{
		LiveErrorCode = Param2;
	}

	GUILog("LiveErrorCode=" $LiveErrorCode);
    if( ForceLogoff() )
    {
        GUILog("Forcing logoff:"@ LiveErrorCode);
        ConsoleCommand("XLIVE LOGOFF -1");
    }
/*
    lblErrorCode.Caption = lblErrorCode.Caption @ LiveErrorCode;
    lblErrorNumber.Caption = lblErrorNumber.Caption @ LiveErrorNumber;

    lblServiceCode.Caption = lblServiceCode.Caption @ LiveServiceCode;
    lblServiceNumber.Caption = lblServiceNumber.Caption @ LiveServiceNumber;
*/
	if (LiveErrorCode == "XONLINE_E_NOTIFICATION_USER_ALREADY_EXISTS")
	{
        lblErrorText.Caption = LiveErrorString;
		SetupAButton(StringContinue);
	}
	else if (LiveErrorCode == "XONLINE_E_FRIENDS_LIST_ERROR")
	{
        lblErrorText.Caption = Controller.LiveFunc.LocalizedError(OperationName);
		SetupAButton(StringContinue);
	}
    else if( (OperationName != "") && 
		(LiveErrorCode != "XONLINE_E_LOGON_USER_ACCOUNT_REQUIRES_MANAGEMENT") && 
		(LiveErrorCode != "XONLINE_E_LOGON_INVALID_USER") )
	{
        lblErrorText.Caption = Controller.LiveFunc.LocalizedError(OperationName) @ LiveErrorString;
	}
    else
	{
        lblErrorText.Caption = LiveErrorString;
	}

	if (LiveErrorCode == "BAD_PASSCODE")
	{
        SetupBButton(StringCancel);
	}
	else if( (LiveErrorCode == "XONLINE_E_CANNOT_ACCESS_SERVICE") || 
		(LiveErrorCode == "XONLINE_E_LOGON_CANNOT_ACCESS_SERVICE") || 
		(LiveErrorCode == "XONLINE_E_LOGON_CONNECTION_LOST") || 
		(LiveErrorCode == "XONLINE_E_LOGON_NO_NETWORK_CONNECTION") )
    {
        lblErrorText.Caption = LiveErrorString;
		SetupAButton(DashErrorString);
        SetupBButton(StringCancel);
    }
    else if( LiveErrorCode == "XONLINE_E_ACCOUNT_NOT_FOUND" )
    {
        lblErrorText.Caption = LiveErrorString;
		SetupAButton(StringContinue);
        SetupBButton();
    }
    else if( LiveErrorCode == "XONLINE_E_LOGON_USER_ACCOUNT_REQUIRES_MANAGEMENT" )
    {
        SetupAButton(StringReadMessage);
        SetupBButton(StringCancel);
    }
    else if( LiveErrorCode == "XONLINE_E_LOGON_INVALID_USER" )
    {
        SetupAButton(DashErrorString);
        SetupBButton(StringCancel);
    }

    if( InStr(LiveErrorCode, LivePrefix) >= 0 )
    {
        if( LiveServiceString != "" )
            lblErrorText.Caption = LiveServiceString @ LiveErrorCode;
    }

	GUILog("gbx_LiveErrorMessage : " $ lblErrorText.Caption);
}

simulated function bool StartsWith( String TestString, String Prefix )
{
    return( Left( TestString, Len( Prefix) ) == Prefix );
}

function OnBack()
{
	local GUIController C;

	if (LiveErrorCode == "BAD_PASSCODE")
	{
		C = Controller;
		if (ParentPage.IsA('gbx_LiveEnterPasscode'))
		{
			BaseOnBButton();
			C.CloseMenu(true);
		}
		else
		{
			BaseOnBButton();
		}
	}
    else if
    (
        (LiveErrorCode == "XONLINE_E_CANNOT_ACCESS_SERVICE") ||
        (LiveErrorCode == "XONLINE_E_LOGON_CANNOT_ACCESS_SERVICE") ||
		(LiveErrorCode == "XONLINE_E_LOGON_CONNECTION_LOST") || 
        (LiveErrorCode == "XONLINE_E_LOGON_USER_ACCOUNT_REQUIRES_MANAGEMENT") ||
        (LiveErrorCode == "XONLINE_E_LOGON_INVALID_USER") ||
        (LiveErrorCode == "XONLINE_E_ACCOUNT_NOT_FOUND") ||
        (LiveErrorCode == "XONLINE_E_LOGON_NO_NETWORK_CONNECTION")
    )
    {
		ForceLogoffPost();
    
		if (Controller.LiveFunc.IsLiveMode())
		{
			Disconnect(true);
		}
		else
		{
			BaseOnBButton();
		}
    }    
    else
    {
		Controller.OpenMenu("GUI.gbx_LiveDashboardConfirm",LastErrorDash);
    }
}

simulated function ForceLogoffPost()
{
    if
    (
        (LiveErrorCode == "XONLINE_E_LOGON_INVALID_USER") ||
        (LiveErrorCode == "XONLINE_E_LOGON_USER_ACCOUNT_REQUIRES_MANAGEMENT")
    )
    {
        GUILog("Post-Forcing logoff:"@ LiveErrorCode);
        ConsoleCommand("XLIVE LOGOFF -1");
	}
}

simulated function bool ForceLogoff()
{
    if
    (
        StartsWith( LiveErrorCode, "PLAYER_" ) ||
        StartsWith( LiveErrorCode, "FRIEND_" ) ||
        StartsWith( LiveErrorCode, "STATS_" ) ||
        StartsWith( LiveErrorCode, "MATCHMAKING_" ) ||
        (LiveErrorCode == "BAD_PASSCODE") ||
        (LiveErrorCode == "XONLINE_E_FRIENDS_LIST_ERROR") ||
        (LiveErrorCode == "XONLINE_E_LOGON_INVALID_USER") ||
        (LiveErrorCode == "XONLINE_E_ACCOUNT_NOT_FOUND") ||
        (LiveErrorCode == "XONLINE_E_LOGON_USER_ACCOUNT_REQUIRES_MANAGEMENT") ||
        (LiveErrorCode == "FRIEND_ACCEPT_CROSS_TITLE_INVITE_FAILED") ||
        (LiveErrorCode == "XONLINE_E_NOTIFICATION_LIST_FULL") ||
        (LiveErrorCode == "XONLINE_E_NOTIFICATION_USER_ALREADY_EXISTS")
    )
    {
        return false;
    }
    else
    {
        return true;
    }
 
}

function OnAccept()
{
    if( 
		(LiveErrorCode == "XONLINE_E_CANNOT_ACCESS_SERVICE") || 
		(LiveErrorCode == "XONLINE_E_LOGON_CANNOT_ACCESS_SERVICE") || 
		(LiveErrorCode == "XONLINE_E_LOGON_USER_ACCOUNT_REQUIRES_MANAGEMENT") || 
		(LiveErrorCode == "XONLINE_E_LOGON_CONNECTION_LOST") || 
        (LiveErrorCode == "XONLINE_E_LOGON_INVALID_USER") ||
		(LiveErrorCode == "XONLINE_E_LOGON_NO_NETWORK_CONNECTION") )
    {
		Controller.OpenMenu("GUI.gbx_LiveDashboardConfirm",LastErrorDash);
    }
    else if
    (
        StartsWith( LiveErrorCode, "PLAYER_" ) ||
        StartsWith( LiveErrorCode, "FRIEND_" ) ||
        StartsWith( LiveErrorCode, "STATS_" ) ||
        StartsWith( LiveErrorCode, "MATCHMAKING_" ) ||
        (LiveErrorCode == "BAD_PASSCODE") ||
        (LiveErrorCode == "XONLINE_E_FRIENDS_LIST_ERROR") ||
        (LiveErrorCode == "XONLINE_E_NOTIFICATION_USER_ALREADY_EXISTS") ||
        (LiveErrorCode == "XONLINE_E_ACCOUNT_NOT_FOUND") ||
        (LiveErrorCode == "XONLINE_E_NOTIFICATION_LIST_FULL")
    )
    {
        // Let them go back to the last menu they were at.
		BaseOnAButton();
    }
    else if( LiveErrorCode == "FRIEND_ACCEPT_CROSS_TITLE_INVITE_FAILED" )
    {
		// GUITODO: back to the main menu or something...
//        GotoMenuClass("XInterfaceLive.MenuLiveMain");
		BaseOnAButton();
    }
    else
    {
		if (Controller.LiveFunc.IsLiveMode())
		{
			Disconnect(true);
		}
		else
		{
			BaseOnAButton();
		}
    }
}

static function string ReadLastErrorString(optional GUIComponent me)
{
	local string S;
	if (me == None)
	{
		default.LastLiveErrorString = "";
		default.LastAuthErrorCode = "";
	}
	else if (default.LastLiveErrorString == "")
	{
		default.LastLiveErrorString = me.ConsoleCommand("XLIVE LASTERROR");

		S = default.LastLiveErrorString;
		default.LastAuthErrorCode = ParseToken(S);
	}

	return default.LastLiveErrorString;
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveDashboardConfirm");
}

function TestLinkLiveLoss(optional bool bOpened)
{
	if (!Controller.bIsConsole || (Controller.ActivePage != self))
		return;

	if (TestControllerLoss(bOpened))
		return;
}

defaultproperties
{
	ScreenTitle="Xbox Live"
	Background=Texture'WhiteTexture'
	BackgroundColor=(R=13,G=5,B=8,A=235)
	BackgroundRStyle=MSTY_Alpha

	Begin Object Class=GUILabel Name=cErrorText
		StyleName="LargeButton"
		DrawMenuState=1
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Center
		bAcceptsInput=false;
		bMultiLine=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.50000
		WinLeft=0.100000
		WinTop=0.200000
	End Object
	lblErrorText=cErrorText

//    ServiceNumber=(bHidden=1,Text="SERVICE NUMBER:",PosX=0.90,PosY=0.68,DrawPivot=DP_MiddleRight,Style=LabelText,MaxSizeX=0.80)
//    ServiceCode=(bHidden=1,Text="",PosX=0.90,PosY=72,DrawPivot=DP_MiddleRight,Style=LabelText,MaxSizeX=0.80)

//    ErrorNumber=(bHidden=1,Text="ERROR NUMBER:",PosX=0.90,PosY=0.76,DrawPivot=DP_MiddleRight,Style=LabelText,MaxSizeX=0.80)
//    ErrorCode=(bHidden=1,Text="",PosX=0.90,PosY=0.80,DrawPivot=DP_MiddleRight,Style=LabelText,MaxSizeX=0.80)

	ACaption="Continue"
    BCaption=""

    StringDashMain="Dashboard"
    StringDashError="Diagnostics"
    StringDashMemory="Memory Manager"
    StringDashSettings="Settings"
    StringDashMusic="Music Browser"
    StringDashNetwork="Troubleshooter"
    StringDashNewAccount="Create Account"
    StringDashManageAccount="Manage Account"
    StringDashOnlineMenu="Online Menu"
    
    StringReadMessage="Read Message"

	PagePlayerIndex=-3
	bAllowedAsLast=true
	bTopMost=1
//    bShowGamertag=true
//    bFullscreenOnly=true
}
