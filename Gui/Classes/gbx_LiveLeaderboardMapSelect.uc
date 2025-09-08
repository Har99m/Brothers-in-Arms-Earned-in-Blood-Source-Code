// The leaderboard map selection screen.
// Players select a map from the list displayed on this screen and then are
// sent to the leaderboard (gbx_LiveLeaderboard)

class gbx_LiveLeaderboardMapSelect extends gbx_ScreenABXY;

struct MapInfo
{
	var string Display;
	var int LeaderboardID;
};

var Automated GUIMultiColumnListBox	MapListBox;
var gbx_LeaderboardMapSelectMultiColumnList		MapList;

static function LaunchLeaderboard(GUIController C, int inPlayerIndex)
{
	class'gbx_LiveLeaderboardMapSelect'.default.PagePlayerIndex = inPlayerIndex;
	C.OpenMenu("GUI.gbx_LiveLeaderboardMapSelect");
	class'gbx_LiveLeaderboardMapSelect'.default.PagePlayerIndex = -1;
}

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = OnSelectMap;
	OnBButtonEvent = OnBack;
	MapList = gbx_LeaderboardMapSelectMultiColumnList(MapListBox.List);
}

function OnBack()
{
	BaseOnBButton();
}

function OnSelectMap()
{
	Controller.PlayClickSound(EClickSound.CS_Click);

	Controller.OpenMenu("GUI.gbx_LiveLeaderboard", string(MapList.MapList[MapList.Index].LeaderboardID), string(MapList.Index));
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveLeaderboard");
}

defaultproperties
{
	ScreenTitle="Leaderboard"
	PlayerStatusDisplayStyle=CD_Signin
	bRequireLive=true

	Begin Object class=GUIMultiColumnListBox Name=cMapListBox
		WinWidth=0.8
		WinHeight=0.54
		WinLeft=0.1
		WinTop=0.18
		bVisibleWhenEmpty=true
		DefaultListClass="GUI.gbx_LeaderboardMapSelectMultiColumnList"
	End Object
	MapListBox=cMapListBox

	ACaption="Select Mission"
}
