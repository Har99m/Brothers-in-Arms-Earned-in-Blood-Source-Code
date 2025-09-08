//=============================================================================
// GameEngine: The game subsystem.
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class GameEngine extends Engine
	native
	noexport
	transient;



// URL structure.
struct URL
{
	var string			Protocol,	// Protocol, i.e. "unreal" or "http".
						Host;		// Optional hostname, i.e. "204.157.115.40" or "unreal.epicgames.com", blank if local.
	var int				Port;		// Optional host port.
	var string			Map;		// Map name, i.e. "SkyCity", default is "Index".
	var array<string>	Op;			// Options.
	var string			Portal;		// Portal to enter through, default is "".
	var int 			Valid;
};

var Level			GLevel,
					GEntry;
var PendingLevel	GPendingLevel;
var PlayerController LevelLoadingController; // Added by Demiurge (LevelLoading)
var	int					LevelLoadingTotalActorCount; // Added by Demiurge (LevelLoading)
var int					LevelLoadingActorCount; // Added by Demiurge (LevelLoading)
var URL				LastURL;
var config array<string>	ServerActors,
					ServerPackages;

var int	LTEMusicHandle;			// PSV: 3/31/2005 Added for LTE music playback on PC

var array<object> DummyArray;	// Do not modify
var object        DummyObject;  // Do not modify

var bool		  bCheatProtection;

var config String MainMenuClass;			// Menu that appears when you first start
var config String InitialMenuClass;			// The initial menu that should appear
var config String ConnectingMenuClass;		// Menu that appears when you are connecting
var config String DisconnectMenuClass;		// Menu that appears when you are disconnected
var config String DisconnectMenuArg;		// Passed along as MENUARG1 when disconnected
var config String LoadingClass;				// Loading screen that appears
var config String PopupSPMenuClass;			// Single player in-game popup menu
var config String PopupMPMenuClass;			// Multiplayer in-game popup menu
var config String PopupMPServerMenuClass;	// Multiplayer server in-game popup menu
var config String SuccessMenuClass;			// displays when a SP mission is completed successfully
var config String FailedMenuClass;			// displays when a SP mission is failed
var config String ModName;
var config String ConnectErrorMenuClass;	// Menu that appears when connection errors occur
var config String LinkLostMenuClass;


defaultproperties
{
    MainMenuClass=""
    InitialMenuClass=""
    ConnectingMenuClass=""
    DisconnectMenuClass=""
	DisconnectMenuArg=""
    LoadingClass=""

	PopupSPMenuClass=""
	PopupMPMenuClass=""
	PopupMPServerMenuClass=""

	SuccessMenuClass="GUI.gbx_SPMissionBriefing"
	FailedMenuClass="GUI.gbx_SPMissionFailed"

	ConnectErrorMenuClass="GUI.gbx_DlgConnectError"
	LinkLostMenuClass="GUI.gbx_DlgLinkLost"
}
