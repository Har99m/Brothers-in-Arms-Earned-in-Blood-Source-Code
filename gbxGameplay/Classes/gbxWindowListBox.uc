//=============================================================================
// gbxWindowListBox - a listbox
//=============================================================================
class gbxWindowListBox extends UWindowListBox;



function Created()
{
	Super.Created();
}


function DrawItem(Canvas C, UWindowList Item, float X, float Y, float W, float H)
{
	local float TX,XL,YL;

// @@Joe - Fixed this to use the TextColor and fonts.  Much nicer :)
//   FIXME: Update to auto-set the item height

	if(UWindowListBoxItem(Item).bSelected)
	{
		if (!bNoSelectionBox)
		{
			C.DrawColor = SelectionBkgColor;
			DrawStretchedTexture(C, X, Y, W, H-1, Texture'WhiteTexture');
		}
		C.DrawColor = SelectionColor;
	}
	else
	{
		C.DrawColor = TextColor;
	}

	C.Font = Root.Fonts[Font];
	C.StrLen(UWindowListBoxItem(Item).Caption,XL,YL);

	switch (gbxWindowListBoxItem(Item).ItemAlign)
	{
		case TA_Left:
			TX = X+2;
			break;
		case TA_Center:
			TX = (W-4 - XL)/2;
			break;
		case TA_Right:
			TX = W-XL - W-2;
			break;
	}

	ClipText(C, TX, Y, UWindowListBoxItem(Item).Caption);
}


defaultproperties
{
	ListClass=class'gbxWindowListBoxItem'
	TextColor=(R=0,G=0,B=0,A=255)
}
