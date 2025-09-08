class gbx_PopupMenuMPMut extends gbx_PopupMenuBase;

var Automated GUIListBox					MutatorListBox;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    super.InitComponent( MyController, MyOwner );

    MutatorListBox.List.OnDrawItem	= DrawListItem;
	MutatorListBox.List.SelectedImage = None;

	BuildActiveList( PlayerOwner().GameReplicationInfo.mutators );
}

function BuildActiveList(string Mutators)
{
    local int pos;
    local string LeftOpt;

    if ( Mutators != "" )
	{
        while ( Mutators != "" )
		{
			pos = InStr(Mutators,",");
			if ( pos > 0 )
			{
				LeftOpt = Left(Mutators, pos);
				Mutators = Right(Mutators, Len(Mutators) - pos - 1);
			}
			else
			{
				LeftOpt = Mutators;
				Mutators = "";
			}
			MutatorListBox.List.Add( LeftOpt );
		}
	}
}

function DrawListItem(Canvas C, int Item, float X, float Y, float W, float H, bool bSelected)
{
	local eMenuState drawState;
	bSelected = false;

	if (Item == -1)
		return;

	if( bSelected )
		drawState = MSAT_Focused;
	else
		drawState = MSAT_Blurry;

	MutatorListBox.List.Style.DrawText( C, drawState, X, Y, W, H, TXTA_Center, MutatorListBox.List.GetItemAtIndex(Item) );

	if (bSelected)
	{
		W += X;
		X = 0;
		//class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, C, X, Y+H, W);
	}
}
// rss: dont allow it to draw the red line
static function DrawTheThinRedLine(GUIController Con, Canvas C, int X, int Y, int XL)
{
}

defaultproperties
{

    ScreenTitle="Active Server Mutators"

	Begin Object class=GUIListBox Name=cMutatorListBox
		WinWidth=0.6
		WinHeight=0.58
		WinLeft=0.20
		WinTop=0.18
        bVisibleWhenEmpty=true
	End Object
	MutatorListBox=cMutatorListBox
}
