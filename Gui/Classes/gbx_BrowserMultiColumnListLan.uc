class gbx_BrowserMultiColumnListLan extends gbx_BrowserMultiColumnListBase;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);
}

function DrawMatchItem(Canvas Canvas, int i, float X, float Y, float W, float H, bool bSelected)
{
	local float CellLeft, CellWidth;
	local eMenuState drawState;

	if (i == -1)
	{
		GetCellLeftWidth( 0, CellLeft, CellWidth );
		SelStyle.Draw(Canvas,MSAT_Pressed, X+CellLeft, Y, CellWidth, H );

		GetCellLeftWidth( 1, CellLeft, CellWidth );
		SelStyle.Draw(Canvas,MSAT_Pressed, X+CellLeft, Y, CellWidth, H );

		GetCellLeftWidth( 2, CellLeft, CellWidth );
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

	//		SelStyle.Draw(Canvas,MSAT_Pressed, X, Y-2, W, H+2 );

		GetCellLeftWidth( 0, CellLeft, CellWidth, true );
		Style.DrawTextToFit( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Center, ServerList[SortData[i].SortItem].HostName );

		GetCellLeftWidth( 1, CellLeft, CellWidth, true );
		Style.DrawTextToFit( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Center, ServerList[SortData[i].SortItem].MapName );

		GetCellLeftWidth( 2, CellLeft, CellWidth, true );
		Style.DrawTextToFit( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Center, "" $ ServerList[SortData[i].SortItem].NumPlayers $ "/" $ ServerList[SortData[i].SortItem].MaxPlayers );
	}
}

function string GetSortString( int i )
{
	switch(SortColumn)
	{
	case 0:
		return ServerList[i].HostName; break;
	case 1:
		return ServerList[i].MapName; break;
	case 2:
		return "" $(ServerList[i].MaxPlayers - ServerList[i].NumPlayers); break;
	}

	return ServerList[SortData[i].SortItem].HostName;
}

defaultproperties
{
	StyleName="MenuOptionLabel"
	ColumnHeadings(0)="Session"
	ColumnHeadings(1)="Mission"
	ColumnHeadings(2)="Size"

	InitColumnPerc(0)=0.4
	InitColumnPerc(1)=0.4
	InitColumnPerc(2)=0.2

	SortColumn=0
	SortDescending=False
}