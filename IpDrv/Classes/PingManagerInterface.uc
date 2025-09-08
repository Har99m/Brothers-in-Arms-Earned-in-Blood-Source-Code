class PingManagerInterface extends Object
	native;

native static function Init();
native static function UnInit();
native static function Poll();
native static function AddPing(int ServerPingAddr, int ServerPingPort);
native static function int DeletePing(int ServerAddr, int ServerPingPort);
native static function CancelPings();
native static function int FetchPing(int ServerAddr, int ServerPingPort);
	
