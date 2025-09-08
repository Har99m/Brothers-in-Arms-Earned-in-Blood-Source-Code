class GameService extends Info
	native;
  
//-----------------------------------------------------------------------------------------
// For player validation on server
//-----------------------------------------------------------------------------------------
enum PLAYER_STATUS
{
	E_GS_PLAYER_UNKNOWN,
	E_GS_PLAYER_INVALID,
	E_GS_PLAYER_VALID
};
     
//-----------------------------------------------------------------------------------------
// Client part
//-----------------------------------------------------------------------------------------
native static function int EnableClientService  ();
native static function int DisableClientService  ();

native static function bool SetIsServer(int IsServer);

native static function bool NeedCDKey();
//native static function bool Login  (string userName, string password, string CDKey);
native static function bool EiBLogin  (string userName, string password, string CDKey);
native static function bool LoginIsFinished  ();
native static function bool LoginGetResult  (out int errorType, out int errorNumber);
native static function bool LogOut  ();

native static function bool RequestMOTD  (string language);
native static function bool RequestMOTDIsFinished  ();
native static function bool RequestMOTDGetResult  (out string ubiMOTD, out string biaMOTD);

//native static function bool CreateAccount  (
//	string nickName, 
//	string password, 
//	string firstName,
//	string lastName, 
//	string email, 
//	string country);
native static function bool EiBCreateAccount  (
	string nickName, 
	string password, 
	string firstName,
	string lastName, 
	string email, 
	string country);
native static function bool CreateAccountIsFinished  ();
native static function bool CreateAccountGetResult  (out int errorType, out int errorNumber);

native static function bool ModifyAccount  (
	string password);
native static function bool ModifyAccountIsFinished  ();
native static function bool ModifyAccountGetResult  (out int errorType, out int errorNumber);

native static function bool JoinServer  (int lobbyId, int roomId, string password);
native static function bool JoinServerIsFinished  ();
native static function bool JoinServerGetResult  (out string IpAddress, out int Port, out string AltIpAddress, out int AltPort, out int errorType, out int errorNumber);
native static function bool LeaveServer  ();

native static function bool ServerQuery ();
native static function int ServerQueryGetCount  ();
native static function bool ServerQueryIsFinished  ();
native static function bool ServerQueryGetResult  (int index, out string resultStr);

native static function bool GetUserName(out string userName);
native static function bool GetPassword(out string password);

native static function bool IsOnline();
native static function bool IsInLobby();
//-----------------------------------------------------------------------------------------
// Server part
//-----------------------------------------------------------------------------------------
native static function int EnableServerService  ();
native static function int DisableServerService  ();

native static function bool UpdateGameData  (string mapName);

native static function bool RegisterServer  (
	string serverName, 
	int maxPlayers, 
	int port,
	string password);
native static function bool RegisterServerIsFinished  ();
native static function bool RegisterServerGetResult  (out int errorType, out int errorNumber);
native static function bool UnRegisterServer  (); 

native static function bool MemberJoinServer  (string player, byte autorizationID[20]);
native static function bool MemberJoinServerIsFinished  (byte autorizationID[20]);
native static function bool MemberJoinServerGetResult  (byte autorizationID[20], out PLAYER_STATUS status, out int errorType, out int errorNumber);
native static function bool MemberLeaveServer  (string player, byte autorizationID[20]);

native static function bool StartMatch  ();
native static function bool FinishMatch  ();

native static function string GetServerName  ();

//-----------------------------------------------------------------------------------------
// CDKey
//-----------------------------------------------------------------------------------------
native static function bool GetAuthorizationID(out byte autorizationID[20]);



//-----------------------------------------------------------------------------------------
// Patch ft
//-----------------------------------------------------------------------------------------
native static function bool StartPatchService  ();
native static function bool AbortPatchUpdate  ();
native static function bool	PatchUpdateIsFinished(out float totalBytes, out float totalRecvdBytes, out float fileBytes, out float fileRecvdBytes) ;
native static function bool	PatchUpdateGetResult(out int errorType, out int errorNumber);
native static function bool	ApplyPatch(bool apply);
native static function bool EndPatchService();