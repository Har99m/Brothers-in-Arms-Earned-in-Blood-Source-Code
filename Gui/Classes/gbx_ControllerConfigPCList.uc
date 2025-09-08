class gbx_ControllerConfigPCList extends GUIMultiColumnList;

struct PCListItem
{
	var string Cmd;
	var string Bind1;
	var string Bind2;
};

var		array<PCListItem>					BindingList;
var		GUIStyles							SelStyle;
var		bool								bInBindMode;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	OnDrawItem	= DrawItem;

	Super.Initcomponent(MyController, MyOwner);
	SelStyle = Controller.GetStyle("SquareBar");
}

function AddBinding(string cmd, string bind1, string bind2)
{
	local int j;

	j = BindingList.Length;
    BindingList.Length = j+1;

	BindingList[j].Cmd = cmd;
	BindingList[j].Bind1 = bind1;
	BindingList[j].Bind2 = bind2;

	AddedItem();
	if (BindingList.Length == 1)
		SetIndex(0);
}

function Clear()
{
	BindingList.Length = 0;
	ItemCount = 0;
	Super.Clear();
}

function DrawItem(Canvas Canvas, int i, float X, float Y, float W, float H, bool bSelected)
{
	local float CellLeft, CellWidth;
	local eMenuState drawState;
	local EComponentPulseStyle pStyle;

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
		pStyle = CPS_None;

		// Draw the selection border
		if( bSelected )
		{
			if (Controller.FocusedControl == self)
				class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, Canvas, -5, Y+H, X+W+5);

			drawState = MSAT_Focused;

			if (bInBindMode)
				pStyle = CPS_Slow;
		}

		GetCellLeftWidth( 0, CellLeft, CellWidth, true );
		Style.DrawTextToFit( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Center, BindingList[SortData[i].SortItem].Cmd, pStyle );

		GetCellLeftWidth( 1, CellLeft, CellWidth, true );
		Style.DrawTextToFit( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Center, BindingList[SortData[i].SortItem].Bind1, pStyle );

		GetCellLeftWidth( 2, CellLeft, CellWidth, true );
		Style.DrawTextToFit( Canvas, drawState, X+CellLeft, Y, CellWidth, H, TXTA_Center, BindingList[SortData[i].SortItem].Bind2, pStyle );
	}
}

function string GetSortString( int i ) { return ""; }

defaultproperties
{
	StyleName="MenuOptionLabel"
	ColumnHeadings(0)="Command"
	ColumnHeadings(1)="Primary"
	ColumnHeadings(2)="Secondary"

	InitColumnPerc(0)=0.4
	InitColumnPerc(1)=0.3
	InitColumnPerc(2)=0.3

	SortColumn=-1
	SortDescending=False
}