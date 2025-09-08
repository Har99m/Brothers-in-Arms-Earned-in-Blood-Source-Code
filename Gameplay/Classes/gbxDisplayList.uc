class gbxDisplayList extends object
	Native;

enum EMissionGameType
{
	MGT_MP,
	MGT_Skirmish_US,
	MGT_Skirmish_DE,
	MGT_Lobby,
};

struct native MissionInfo
{
	var string		Map;
	var int			ID;
	var string		Name;
	var string		NameLong;
	var string		Image;
	var string		Briefing;
	var EMissionGameType	GameType;
};

var bool							bLoaded;
var config string					strUnknownMapTexture;

// exposing some parsing functions
static native final function bool Parse(string in, string match, out string value);

// scans the search paths for .int files with [Public] sections that define content
static native function ScanForContent();

event ParseContentFileInfoLine(string key, string line, string fileName);

defaultproperties
{
	strUnknownMapTexture="t_interface_mb.chaper_preview.mp_unknown_prev"
}
