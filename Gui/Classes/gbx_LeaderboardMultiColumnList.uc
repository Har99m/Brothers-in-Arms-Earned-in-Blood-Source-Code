
// List of players and their rankings displayed on the leaderboard screen
class gbx_LeaderboardMultiColumnList extends GUIMultiColumnList;

var()	array<gbx_LiveLeaderboard.RankInfo>	PlayerList;
var		GUIStyles							SelStyle;
var gbx_LiveLeaderboard Leaderboard;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	OnDrawItem	= DrawGamerItem;

	Super.InitComponent(MyController, MyOwner);
	SelStyle = Controller.GetStyle("SquareBar");

	Leaderboard = gbx_LiveLeaderboard(MenuOwner.MenuOwner);
}

function AddPlayer(out gbx_LiveLeaderboard.RankInfo player)
{
	if (PlayerList.Length == 1)
		SetIndex(0);

	PlayerList[PlayerList.Length] = player;

	AddedItem();
}

function Clear()
{
	PlayerList.Length = 0;
	ItemCount = 0;
	Super.Clear();
}

function Down()
{
	if (Index==ItemCount-1)
		Leaderboard.OnPageDown();
	else
		Super.Down();
}
function Up()
{
	if (Index==0)
		Leaderboard.OnPageUp();
	else
		Super.Up();
}

function DrawGamerItem(Canvas Canvas, int i, float X, float Y, float W, float H, bool bSelected)
{
	local float CellLeft, CellWidth;
	local int index;
	local eMenuState drawState;
	
	local string Percent;
	local int DotLoc;
	
	local string PlayerName;
	
	if (i == -1)
	{
		// For each column
		for(index = 0; index < InitColumnPerc.Length; index++)
		{
			GetCellLeftWidth( index, CellLeft, CellWidth );
			SelStyle.Draw(Canvas,MSAT_Pressed, X+CellLeft, Y, CellWidth, H );
		}
	}
	else
	{
		drawState = MSAT_Blurry;

		// Draw the selection border
		if( bSelected )
		{
			class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, Canvas, -5, Y+H, X+W+5);
		}

		if( PlayerList[SortData[i].SortItem].LocalPlayer )
		{
			Style.FontColors[0].R = 128;
			Style.FontColors[0].G = 128;
			Style.FontColors[0].B = 255;
		}

		GetCellLeftWidth( 0, CellLeft, CellWidth, true );
		Style.DrawTextToFit( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Left, string(PlayerList[SortData[i].SortItem].Rank) );

		PlayerName = PlayerList[SortData[i].SortItem].Name;
		if(Len(PlayerName) > 16)
			PlayerName = Left(PlayerName,15)$"..."; //ellipsis character

		GetCellLeftWidth( 1, CellLeft, CellWidth, true );
		Style.DrawTextToFit( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Left, PlayerName );

		GetCellLeftWidth( 2, CellLeft, CellWidth, true );
		Style.DrawText( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Left, string(PlayerList[SortData[i].SortItem].XBLRating) );

		GetCellLeftWidth( 3, CellLeft, CellWidth, true );
		Style.DrawText( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Left, string(PlayerList[SortData[i].SortItem].Games) );

		if (PlayerList[SortData[i].SortItem].Games == 0)
			Percent = "0.0";
		else
			Percent = string(100.0*PlayerList[SortData[i].SortItem].Wins/PlayerList[SortData[i].SortItem].Games);

		DotLoc = InStr(Percent,".");
		GetCellLeftWidth( 4, CellLeft, CellWidth, true );
		Style.DrawTextToFit( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Left, Left(Percent,DotLoc+2)$"%" );


		if( PlayerList[SortData[i].SortItem].LocalPlayer )
		{
			Style.FontColors[0] = Style.default.FontColors[0];
		}
	}
}

function string GetSortString( int i )
{
	return "";
}

defaultproperties
{
	StyleName="MenuOptionLabel"
	ColumnHeadings(0)="Rank"
	ColumnHeadings(1)="Name"
	ColumnHeadings(2)="Points"
	ColumnHeadings(3)="Games"
	ColumnHeadings(4)="Win"

	InitColumnPerc(0)=0.13
	InitColumnPerc(1)=0.40
	InitColumnPerc(2)=0.18
	InitColumnPerc(3)=0.15
	InitColumnPerc(4)=0.14

	SortColumn=-1
	SortDescending=False
}