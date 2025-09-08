// ====================================================================
//  Class:  GUI.GUIImage
//
//	GUILabel - A text label that get's displayed.  By default, it
//  uses the default font, however you can override it if you wish.
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUILabel extends GUIComponent
	Native;

cpptext
{
		void Draw(UCanvas* Canvas);
}

var(Menu)	localized 	string				Caption;			// The text to display
var(Menu)				string				TweenCaption;		// Tween to this string if fTweenChangeTime > 0
var(Menu)				eTextAlign			TextAlign;			// How is the text aligned in it's bounding box
var(Menu)				eTextAlign			TextAlignV;			// How is the text aligned in it's bounding box vertically (for multiline)
var(Menu)				color				TweenTextColor;		// This color is applied when the new string is swapped in if .A != 0
var(Menu)				color				TextColor;			// The Color to display this in.
var(Menu)				color				FocusedTextColor;	// The Color to display this in.
var(Menu)				EMenuRenderStyle	TextStyle;			// What canvas style to use
var(Menu)				string 				TextFont;			// The Font to display it in
var(Menu)				bool				bTransparent;		// Draw a Background for this label
var(Menu)				bool				bMultiLine;			// Will cut content to display on multiple lines when too long
var(Menu)				bool				bUseTextColorForStyle;	// override style color with TextColor
var(Menu)				bool				bClientBounded;		// bound text to client rather than the actual window
var(Menu)				bool				bDrawToFit;			// Use style's DrawTextToFit function to draw the text rescaled to fit
var(Menu)				bool				bForceCaps;			// Automatically call Caps() on contents of SetCaption()
var(Menu)				float				fTweenChangeTime;	// time to fade out and fade back in when changing the caption
var(Menu)				float				fTweenChangeFinish;	// The current tween should be done by this time
var(Menu)				color				BackColor;			// Background color for this label

var						int					DrawMenuState;		// override the menu style for drawing this item

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	if (!bMultiLine)
		bDrawToFit = true;
}


function SetCaption(optional string S)
{
	if (bForceCaps)
		S = CapsL(S);

	if ((Caption == "") || (S == ""))
	{
		Caption = S;
	}
	else if (fTweenChangeTime > 0.0)
	{
		if (TweenCaption != "")
		{
			TweenCaption = S;
		}
		else if ((S != Caption) && (S != TweenCaption))
		{
			TweenCaption = S;
			fTweenChangeFinish = PlayerOwner().Level.UniversalTimeSeconds + fTweenChangeTime;
		}
	}
	else
	{
		Caption = S;
	}
}

function int GetCaptionPos(Canvas C, bool bCaptionFront)
{
	local int XL, YL;
	local float fXL, fYL;

	if (Style != None)
	{
		Style.TextSize(C, MenuState, Caption, XL, YL);
	}
	else
	{
		C.TextSize(Caption, fXL, fYL);
		XL = fXL;
		YL = fYL;
	}

	XL = Min(XL, ActualWidth());
	if (bCaptionFront)
	{
		switch(TextAlign)
		{
		case TXTA_Left: return ActualLeft(); break;
		case TXTA_Center: return ActualLeft() + 0.5 * (ActualWidth() - XL); break;
		case TXTA_Right: return ActualLeft() + ActualWidth() - XL; break;
		}
	}
	else
	{
		switch(TextAlign)
		{
		case TXTA_Left: return ActualLeft() + XL; break;
		case TXTA_Center: return ActualLeft() + 0.5 * (ActualWidth() + XL); break;
		case TXTA_Right: return ActualLeft() + ActualWidth(); break;
		}
	}

	return ActualLeft();
}

defaultproperties
{
	TextAlign=TXTA_Left
	TextAlignV=TXTA_Left
	TweenTextColor=(R=0,G=0,B=0,A=0)
	TextColor=(R=255,G=255,B=255,A=255)
	FocusedTextColor=(R=255,G=255,B=0,A=255)
	TextStyle=MSTY_Normal
	TextFont="MenuFont"
	bTransparent=true
	bUseTextColorForStyle=false
	bClientBounded=true
	bDrawToFit=false
	bForceCaps=false
	BackColor=(R=0,G=0,B=0,A=255)
	RenderWeight=0.1
	fTweenChangeTime=0.0
	fTweenChangeFinish=0.0

	DrawMenuState=-1
	WinHeight=0.06
	WinWidth=0.15000
}