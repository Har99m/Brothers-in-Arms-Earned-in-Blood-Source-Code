class gbx_GUIProfile extends Actor
	native
	config(GUIProfile);
	
var config  Bool    bRememberPassword;
var config  String  sLoginName;

native static function GetPassword(out string password);  // this just returns a string of '*' for display purposes
native static function bool SetPassword(string password);
native static function bool ModifyAccount(string old_password,string new_password);

native static function string GetLoginName();
native static function bool SetLoginName(string new_name);

native static function bool GetRememberPassword();
native static function SetRememberPassword(bool remeber);

native static function ClearPassword();

defaultproperties
{
}