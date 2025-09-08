//=============================================================================
// gbxNetworkErrors
// Central location for error definition.
//=============================================================================
class gbxNetworkErrors extends Object;

var public string ErrorCodeServerFull;
var public string ErrorCodeServerFullForYou;
var public string ErrorCodeServerDown;
var public string ErrorCodeMD5Failed;
var public string ErrorCodeAuthFailed;
var public string ErrorCodeServerOutdated;
var public string ErrorCodeUpgradeClient;
var public string ErrorCodeKicked;

var private localized String ErrorMessageAuthFailed;
var private localized String ErrorMessageServerFull;
var private localized String ErrorMessageServerFullForYou;
var private localized String ErrorMessageMD5Failed;
var private localized String ErrorMessageServerOutdated;
var private localized String ErrorMessageUpgradeClient;
var private localized String ErrorMessageUnknownError;

var private localized String ErrorMessageServerDown;
var private localized string ErrorMessageKicked;

static function string GetErrorMessageForErrorCode(string errorCode)
{
	local string errorMessage;
	
	//Translate the error code into a localized error message.
	if (errorCode == default.ErrorCodeServerFull)
	{
		errorMessage = default.ErrorMessageServerFull;
	}
	else if (errorCode == default.ErrorCodeServerFullForYou)
	{
		errorMessage = default.ErrorMessageServerFullForYou;
	}
	else if (errorCOde == default.ErrorCodeServerDown)
	{
		errorMessage = default.ErrorMessageServerDown;
	}
	else if (errorCOde == default.ErrorCodeAuthFailed)
	{
		errorMessage = default.ErrorMessageAuthFailed;
	}
	else if (errorCode == default.ErrorCodeMD5Failed)
	{
		errorMessage = default.ErrorMessageMD5Failed;
	}
	else if (errorCode == default.ErrorCodeServerOutdated)
	{
		errorMessage = default.ErrorMessageServerOutdated;
	}
	else if (errorCode == default.ErrorCodeUpgradeClient)
	{
		errorMessage = default.ErrorMessageUpgradeClient;
	}
	else if (errorCode == default.ErrorCodeKicked)
	{
		errorMessage = default.ErrorMessageKicked;
	}
	else
	{
		errorMessage = default.ErrorMessageUnknownError;
	}
	
	return errorMessage;
}

defaultproperties
{
	ErrorCodeAuthFailed = "AuthFailed"
	ErrorMessageAuthFailed="Failed to authenticate with master server.  Check your CD-Key."

	ErrorCodeServerFull = "ServerFull"
	ErrorMessageServerFull="The server is full."

	ErrorCodeServerFullForYou = "ServerFullForYou"
	ErrorMessageServerFullForYou="The game does not have enough openings. Press ENTER to continue."

	ErrorCodeServerDown = "ServerDown"
	ErrorMessageServerDown="This game session is no longer available. Press ENTER to continue." //from Xbox_Terminology_List.xls

	ErrorCodeMD5Failed = "MD5Failed"
	ErrorMessageMD5Failed = "Incompatible game files."

	ErrorCodeServerOutdated = "ServerOutdated"
	ErrorMessageServerOutdated = "Server's version is outdated."

	ErrorCodeUpgradeClient = "UpgradeClient"
	ErrorMessageUpgradeClient = "You need a newer version to play on this server."

	ErrorCodeKicked = "Kicked"
	ErrorMessageKicked="The game operator has kicked you out of the game session. Press ENTER to continue."

	ErrorMessageUnknownError="Unknown error."
}
