//=============================================================================
// SetupDefinition: Definition of the current installation.
//=============================================================================
class SetupDefinition extends SetupProduct
	native
	perobjectconfig;



var localized string DefaultFolder;
var localized string	DefaultLanguage;
var localized string	License;
var localized string	ReadMe;
var localized string	Manual;
var localized string	Logo;
var localized string	Registration;
var localized string	RegistrationParams;
var localized string	SDKInstall;
var localized string	XFire;
var localized string	XFireImage;
var localized string	UbisoftID;
var localized string	SetupWindowTitle, AutoplayWindowTitle;
var array<string> Requires;

defaultproperties
{
	Product="Earned In Blood"
	DefaultFolder="C:\Program Files\Ubisoft\Gearbox Software\BrothersInArms"
	DefaultLanguage="int"
	License="..\\System\\License.int"
	ReadMe="..\\Help\\ReadMe.txt"
	Manual="..\\Help\\Manual.pdf"
	Registration="..\\Register\\RegisterReminder.exe"
	Logo="..\\Help\\InstallerLogo.bmp"
	SetupWindowTitle="Earned In Blood Setup"
	AutoplayWindowTitle="Earned In Blood"
	SDKInstall=""
	XFireImage="..\\help\\xfire.bmp"
	XFire=""
	UbisoftID="PL-BIA_F-BIA_SF-BIAEIBPC_R-BIAEIBPCUS"
}
