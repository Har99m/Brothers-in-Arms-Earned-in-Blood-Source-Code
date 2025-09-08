class gbx_LiveFunc extends GUI;

/*
var() localized String StringDashMain;
var() localized String StringDashError;
var() localized String StringDashMemory;
var() localized String StringDashSettings;
var() localized String StringDashMusic;
var() localized String StringDashNetwork;
var() localized String StringDashNewAccount;
var() localized String StringDashManageAccount;
var() localized String StringDashOnlineMenu;
*/

function bool IsLinkActive()
{
	//###+ lbouchard: LINKLOSS: We test link loss even on PC, for Ubi.com menus
	return (class'GameService.GameService'.static.IsOnline());
	//oldcode return ConsoleCommand("XLIVE GET_LINK_ACTIVE") == "TRUE";
        //###-
}

function bool IsLiveMode()
{
	return int( ConsoleCommand("XLIVE IS_LIVE_MODE") ) != 0;
}

function bool IsSystemLinkMode()
{
	return int( ConsoleCommand("IS_SYSTEMLINK_MODE") ) != 0;
	//oldcode return int( ConsoleCommand("XLIVE IS_SYSTEMLINK_MODE") ) != 0;
}

function bool IsControllerConnected(int ControllerIndex)
{
	return ConsoleCommand("XCLIENT CONTROLLER_CONNECTED" @ ControllerIndex) == "TRUE";
}

function bool IsControllerLost(int ControllerIndex)
{
	return ConsoleCommand("XCLIENT CONTROLLER_LOST" @ ControllerIndex) == "TRUE";
}

// =======================================================================================================================================================
// Sign In
// =======================================================================================================================================================
function bool IsAccountSignedIn(string accountName)
{
	local int i;

	for (i=0; i<4; i++)
	{
		if (GetGamerTag(i) == accountName)
			return true;
	}

	return false;
}

function bool IsValidControllerIndex(int ControllerIndex)
{
	return (ControllerIndex >= 0) && (ControllerIndex <= 4);
}

function bool IsGuest(int ControllerIndex)
{
	local string s;

	if (!IsValidControllerIndex(ControllerIndex)) return false;

	s = ConsoleCommand( "XLIVE GET_GAMER_XUID " $ControllerIndex );
	if (s != "")
	{
		return ConsoleCommand( "XLIVE IS_GUEST " $s ) == "TRUE";
	}

	return false;
}

function bool IsSignedIn(int ControllerIndex)
{
	if (!IsValidControllerIndex(ControllerIndex)) return false;

	return ConsoleCommand( "XLIVE GET_GAMER_XUID " $ControllerIndex ) != "";
}

function int GetFirstSignedInController()
{
	local int i;
	for (i=0; i<4; i++)
	{
		if (Controller.LiveFunc.IsSignedIn(i))
			return i;
	}

	return -1;
}

function string SignIn(int ControllerIndex, string AccountName, string passcode, string GuestLoginMode)
{
	if (!IsValidControllerIndex(ControllerIndex)) return "";

	class'gbx_LiveErrorMessage'.static.ReadLastErrorString();
	return ConsoleCommand( "XLIVE LOGON " $ControllerIndex $" \"" $AccountName $"\" \"" $passcode $"\" " $GuestLoginMode );
}

function string SignOut(int ControllerIndex)
{
	class'gbx_LiveErrorMessage'.static.ReadLastErrorString();
	return ConsoleCommand("XLIVE LOGOFF " $ControllerIndex);
}

function bool IsOffLine()
{
	local string S;

	S = GetAuthState();
	return ((S ~= "OFFLINE") || (S ~= "ERROR") || (S ~= "FAILED_MUST_UPDATE") || (S ~= "BAD_STATE")) && (GetFirstSignedInController() == -1);
}

function bool IsSigningIn()
{
	local string S;

	S = GetAuthState();
	return (S ~= "SIGNING_ON") || (S ~= "SIGNING_ON_SILENT") || (S ~= "CHANGING_LOGON");
}

function string GetAuthState()
{
	return ConsoleCommand( "XLIVE GETAUTHSTATE" );
}

function string GetUserAuthState(int ControllerIndex)
{
	if (!IsValidControllerIndex(ControllerIndex)) return "";

	return ConsoleCommand( "XLIVE GETUSERAUTHSTATE USER=" $ControllerIndex);
}

function string GetGamerTag(int ControllerIndex)
{
	local string result;

	if (!IsValidControllerIndex(ControllerIndex)) return "";

	result = "";
	if (IsSignedIn(ControllerIndex))
		result = ConsoleCommand( "XLIVE GET_GAMER_TAG " $ControllerIndex );

	return result;
}

function bool AccountNeedsPassword(string AccountName)
{
	return ConsoleCommand( "XLIVE REQUIRE_PASSCODE \"" $ AccountName $ "\"" ) == "TRUE";
}

function gbx_LiveErrorMessage LiveErrorMessage(string msg, optional bool bReplace, optional string strErrorCode)
{
	if (bReplace)
		Controller.ReplaceMenu("GUI.gbx_LiveErrorMessage", msg, strErrorCode);
	else
		Controller.OpenMenu("GUI.gbx_LiveErrorMessage", msg, strErrorCode);

	return gbx_LiveErrorMessage(Controller.ActivePage);
}

// =======================================================================================================================================================
// Gamers (Friends / Players)
// =======================================================================================================================================================

function string LocalizedError(string S)
{
	return Localize( "Errors", S, "XboxLive" );
}

defaultproperties
{
    //StringDashMain="You are about to leave Brothers in Arms to load the Xbox Dashboard main menu."
    //StringDashError="You are about to leave Brothers in Arms to load the Xbox Dashboard diagnostic tool."
    //StringDashMemory="You are about to leave Brothers in Arms."
    //StringDashSettings="You are about to leave Brothers in Arms to load the Xbox Dashboard settings."
    //StringDashMusic="You are about to leave Brothers in Arms to load the Xbox Dashboard music manager."
    //StringDashNetwork="You are about to leave Brothers in Arms to load the Xbox Network troubleshooter."
    //StringDashNewAccount="You are about to leave Brothers in Arms to create a new Xbox Live account."
    //StringDashManageAccount="You are about to leave Brothers in Arms to manage your Xbox Live account."
    //StringDashOnlineMenu="You are about to leave Brothers in Arms to load the Xbox Live online menu."
}