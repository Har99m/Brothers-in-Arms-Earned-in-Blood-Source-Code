class gbx_LiveDashboardConfirm extends gbx_ScreenQuestion;

// Param1: <XLD_LAUNCH_DASHBOARD_ENUM> [Options]

var() localized String StringDashMain;
var() localized String StringDashError;
var() localized String StringDashMemory;
var() localized String StringDashSettings;
var() localized String StringDashMusic;
var() localized String StringDashNetwork;
var() localized String StringDashNewAccount;
var() localized String StringDashManageAccount;
var() localized String StringDashOnlineMenu;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = OnAccept;	// overriding gbx_ScreenQuestion
}

event HandleParameters(string Param1, string Param2)
{
    local string DashType;

	Super.HandleParameters(Param1, Param2);

    DashType = ParseToken( Param1 );

    if( DashType == "XLD_LAUNCH_DASHBOARD_MAIN_MENU" )
        SetTextPrompt(StringDashMain);
    else if( DashType == "XLD_LAUNCH_DASHBOARD_ERROR" )
        SetTextPrompt(StringDashError);
    else if( DashType == "XLD_LAUNCH_DASHBOARD_MEMORY" )
        SetTextPrompt(StringDashMemory);
    else if( DashType == "XLD_LAUNCH_DASHBOARD_SETTINGS" )
        SetTextPrompt(StringDashSettings);
    else if( DashType == "XLD_LAUNCH_DASHBOARD_MUSIC" )
        SetTextPrompt(StringDashMusic);
    else if( DashType == "XLD_LAUNCH_DASHBOARD_NETWORK_CONFIGURATION" )
        SetTextPrompt(StringDashNetwork);
    else if( DashType == "XLD_LAUNCH_DASHBOARD_NEW_ACCOUNT_SIGNUP" )
        SetTextPrompt(StringDashNewAccount);
    else if( DashType == "XLD_LAUNCH_DASHBOARD_ACCOUNT_MANAGEMENT" )
        SetTextPrompt(StringDashManageAccount);
    else if( DashType == "XLD_LAUNCH_DASHBOARD_ONLINE_MENU" )
        SetTextPrompt(StringDashOnlineMenu);
    else
    {
        GUILog( "Unknown value for ALLOW_BOOT_TO_DASH:" @ DashType );
        Controller.CloseMenu();
    }
}

function OnAccept()
{
	ConsoleCommand( "DASHBOARD" @ LParam1 );
	BaseOnAButton();
}

defaultproperties
{
    StringDashMain="You are about to leave Brothers in Arms to load the Xbox Dashboard main menu."
    StringDashError="You are about to leave Brothers in Arms to load the Xbox Dashboard diagnostic tool."
    StringDashMemory="You are about to leave Brothers in Arms."
    StringDashSettings="You are about to leave Brothers in Arms to load the Xbox Dashboard settings."
    StringDashMusic="You are about to leave Brothers in Arms to load the Xbox Dashboard music manager."
    StringDashNetwork="You are about to leave Brothers in Arms to load the Xbox Network troubleshooter."
    StringDashNewAccount="You are about to leave Brothers in Arms to create a new Xbox Live account."
    StringDashManageAccount="You are about to leave Brothers in Arms to manage your Xbox Live account."
    StringDashOnlineMenu="You are about to leave Brothers in Arms to load the Xbox Live online menu."
    
	ACaption="Yes"
	BCaption="No"

	PromptType=SPT_AREYOUSURE_PROGRESS
	QuestionType=SQT_Custom

	PagePlayerIndex=-2
	bTopMost=1
//    bShowGamertag=true
}