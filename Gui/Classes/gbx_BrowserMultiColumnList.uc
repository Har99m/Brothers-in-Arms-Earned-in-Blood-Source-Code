class gbx_BrowserMultiColumnList extends gbx_BrowserMultiColumnListBase;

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

		GetCellLeftWidth( 3, CellLeft, CellWidth );
		SelStyle.Draw(Canvas,MSAT_Pressed, X+CellLeft, Y, CellWidth, H );

		GetCellLeftWidth( 4, CellLeft, CellWidth );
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

		GetCellLeftWidth( 3, CellLeft, CellWidth, true );
                //###+ lbouchard : PING : PC Ping Implementation
		Style.DrawTextToFit( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Center, class'gbx_InternetQueryBase'.Static.GetPingString( ServerList[SortData[i].SortItem].Ping ) );
                //###-

		GetCellLeftWidth( 4, CellLeft, CellWidth, true );
		if(ServerList[SortData[i].SortItem].IsPasswordProtected)
			Style.DrawText( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Center, class'gbx_ScreenABXY'.default.stringYes );
		else
			Style.DrawText( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Center, class'gbx_ScreenABXY'.default.stringNo );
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
	case 3:
		return "" $ class'gbx_InternetQueryBase'.Static.GetPingString( ServerList[i].Ping ); break;
		break;
	case 4:
		if(ServerList[i].IsPasswordProtected)
			return class'gbx_ScreenABXY'.default.stringYes;
		else
			return class'gbx_ScreenABXY'.default.stringNo; 
		break;
	}

	return ServerList[SortData[i].SortItem].HostName;
}

function EnableQualityColumn(bool bEnable)
{
	local int i;
	local float extra;

	if (bEnable)
	{
		for (i=0; i<InitColumnPerc.Length; i++)
		{
			InitColumnPerc[i] = default.InitColumnPerc[i];
		}
	}
	else
	{
		extra = default.InitColumnPerc[3] / 3.0;
		InitColumnPerc[3] = 0.0;

		for (i=0; i < 3; i++)
		{
			InitColumnPerc[i] = default.InitColumnPerc[i] + extra;
		}
	}

	bInitialised=false;
}

defaultproperties
{
	ColumnHeadings(0)="Session"
	ColumnHeadings(1)="Mission"
	ColumnHeadings(2)="Size"
	ColumnHeadings(3)="Quality"
	ColumnHeadings(4)="Pass"

	InitColumnPerc(0)=0.37
	InitColumnPerc(1)=0.27
	InitColumnPerc(2)=0.10
	InitColumnPerc(3)=0.15
	InitColumnPerc(4)=0.11

	SortColumn=0
	SortDescending=False
}