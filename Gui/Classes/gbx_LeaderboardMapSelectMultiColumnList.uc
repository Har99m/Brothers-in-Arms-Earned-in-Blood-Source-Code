
// This is the list of maps displayed in the map-selection screen for leaderboards
class gbx_LeaderboardMapSelectMultiColumnList extends GUIMultiColumnList;

var()	array<gbx_LiveLeaderboardMapSelect.MapInfo>	MapList;
var		GUIStyles									SelStyle;

var localized string								StringOverallRanking;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local gbx_LiveLeaderboardMapSelect.MapInfo MapInfo; // TEMP_AR
	local int i, TotalMaps;

	OnDrawItem	= DrawMapItem;

	Super.InitComponent(MyController, MyOwner);
	SelStyle = Controller.GetStyle("SquareBar");

	TotalMaps = class'Gameplay.gbxMPMissionList'.Static.GetMissionCount();
	MapList.Length = TotalMaps+1;
	MapInfo.Display = StringOverallRanking;
	MapInfo.LeaderboardID = 0;
	MapList[0] = MapInfo;
	AddedItem();

	for(i = 0; i < TotalMaps; i++)
	{
		MapInfo.Display = class'Gameplay.gbxMPMissionList'.Static.GetMissionName(i, true);
		MapInfo.LeaderboardID = class'Gameplay.gbxMPMissionList'.Static.GetMissionID(i);
		MapList[i+1] = MapInfo;
		AddedItem();
	}
}

function DrawMapItem(Canvas Canvas, int i, float X, float Y, float W, float H, bool bSelected)
{
	local float CellLeft, CellWidth;
	local eMenuState drawState;

	if (i == -1)
	{
		GetCellLeftWidth( 0, CellLeft, CellWidth );
		SelStyle.Draw(Canvas,MSAT_Pressed, X+CellLeft, Y, CellWidth, H );
	}
	else
	{
		drawState = MSAT_Blurry;

		// Draw the selection border
		if( bSelected )
		{
			class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, Canvas, -5, Y+H, X+W+5);
			drawState = MSAT_Focused;
		}

		GetCellLeftWidth( 0, CellLeft, CellWidth, true );
		Style.DrawText( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Left, MapList[SortData[i].SortItem].Display );

	}
}

function string GetSortString( int i )
{
	return "";
}

defaultproperties
{
	StyleName="MenuOptionLabel"
	ColumnHeadings(0)="Select Mission To View Statistics"
	StringOverallRanking="Overall Mission Ranking"

	InitColumnPerc(0)=1.0

	SortColumn=-1
	SortDescending=False
}