// ====================================================================
//  Class:  GUI.GUIStyles
//
//	The GUIStyle is an object that is used to describe common visible
//  components of the interface.
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUIStyles extends GUI
	Native;

cpptext
{
		void Draw(UCanvas* Canvas, BYTE MenuState, FLOAT Left, FLOAT Top, FLOAT Width, FLOAT Height);
		void DrawText(UCanvas* Canvas, BYTE MenuState, FLOAT Left, FLOAT Top, FLOAT Width, FLOAT Height, BYTE Just, const TCHAR* Text, UBOOL bMultiLine=false, BYTE JustV=TXTA_Left, BYTE pulseStyle=CPS_None);
		void DrawTextToFit(UCanvas* Canvas, BYTE MenuState, FLOAT Left, FLOAT Top, FLOAT Width, FLOAT Height, BYTE Just, const TCHAR* Text, BYTE pulseStyle=CPS_None);
		void TextSize(UCanvas* Canvas, BYTE MenuState, const TCHAR* Test, INT& XL, INT& YL);
}

// note with ImageIcons:
// We're hijacking Pivot for the border edge size and Scale for the tile scaling when using ISTY_TileTiled

var		string				KeyName;			// This is the name of the style used for lookup
var		Canvas.CanvasIcon	ImageIcons[5];		// This array holds 1 material for each state (Blurry, Watched, Focused, Pressed, Disabled)
var		EMenuRenderStyle	RStyles[5];			// The render styles for each state
var		eImgStyle			ImgStyle[5];		// How should each image for each state be drawed
var		eImgAlign			ImageAlign[5];		// If ISTY_Justified or ISTY_Normal, how should image be aligned
var		Color				FontColors[5];		// This array holds 1 font color for each state
var		GUIFont				Fonts[5];			// Holds the fonts for each state
var		int					BorderOffsets[4];	// How thick is the border
var		string				FontNames[5];		// Holds the names of the 5 fonts to use

// dropshadow
var		Color				FontShadowColor;
var		EMenuRenderStyle	FontShadowRStyle;

// glowy thingy
var		Color				FontGlowColors[5];
var		EMenuRenderStyle	FontGlowRStyles[5];

// Set by Controller
var	bool					bRegistered;		// Used as Default only. Tells if Controller has this style registered.

// the OnDraw delegate Can be used to draw.  Return true to skip the default draw method

// a color used for the next draw.
var		bool				bUseColorOverride;
var		bool				bUseAlphaOverride;
var		Color				colOverride;
var		float				alphaOverride;

var float					fTextScaleX, fTextScaleY;

delegate bool OnDraw(Canvas Canvas, eMenuState MenuState, float left, float top, float width, float height);
delegate bool OnDrawText(Canvas Canvas, eMenuState MenuState, float left, float top, float width, float height, eTextAlign Align, string Text, optional eTextAlign AlignV);

native function Draw(Canvas Canvas, eMenuState MenuState, float left, float top, float width, float height);
native function DrawText(Canvas Canvas, eMenuState MenuState, float left, float top, float width, float height, eTextAlign Align, string Text, optional bool bMultiLine, optional eTextAlign AlignV, optional EComponentPulseStyle pulseStyle);
native function DrawTextToFit(Canvas Canvas, eMenuState MenuState, float left, float top, float width, float height, eTextAlign Align, string Text, optional EComponentPulseStyle pulseStyle);
native function TextSize(Canvas Canvas, byte MenuState, string Test, out int XL, out int YL);

event Initialize()
{
	local int i;

	// Preset all the data if needed

	for (i=0;i<5;i++)
	{
		Fonts[i] = Controller.GetMenuFont(FontNames[i]);
	}
}

// these provide overrides for drawing text
event SetOverrideColor(Color col)
{
	bUseColorOverride = true;
	colOverride = col;
}
event ClearOverrideColor()
{
	bUseColorOverride = false;
}

event SetOverrideAlpha(float newAlpha)
{
	bUseAlphaOverride = true;
	alphaOverride = newAlpha;
}
event ClearOverrideAlpha()
{
	bUseAlphaOverride = false;
}


defaultproperties
{
	ImageIcons(0)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.0,ScaleY=0.0,PivotU=0.0,PivotV=0.0)
	ImageIcons(1)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.0,ScaleY=0.0,PivotU=0.0,PivotV=0.0)
	ImageIcons(2)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.0,ScaleY=0.0,PivotU=0.0,PivotV=0.0)
	ImageIcons(3)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.0,ScaleY=0.0,PivotU=0.0,PivotV=0.0)
	ImageIcons(4)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.0,ScaleY=0.0,PivotU=0.0,PivotV=0.0)

	RStyles(0)=MSTY_Normal;
	RStyles(1)=MSTY_Normal;
	RStyles(2)=MSTY_Normal;
	RStyles(3)=MSTY_Normal;
	RStyles(4)=MSTY_Normal;

	ImgStyle(0)=ISTY_Stretched
	ImgStyle(1)=ISTY_Stretched
	ImgStyle(2)=ISTY_Stretched
	ImgStyle(3)=ISTY_Stretched
	ImgStyle(4)=ISTY_Stretched

	ImageAlign(0)=IMGA_TopLeft
	ImageAlign(1)=IMGA_TopLeft
	ImageAlign(2)=IMGA_TopLeft
	ImageAlign(3)=IMGA_TopLeft
	ImageAlign(4)=IMGA_TopLeft

	//ImgColors(0)=(R=255,G=255,B=255,A=255)
	//ImgColors(1)=(R=255,G=255,B=255,A=255)
	//ImgColors(2)=(R=255,G=255,B=255,A=255)
	//ImgColors(3)=(R=255,G=255,B=255,A=255)
	//ImgColors(4)=(R=128,G=128,B=128,A=255)

//(Blurry, Watched, Focused, Pressed, Disabled)
	FontColors(0)=(R=181,G=181,B=153,A=255)
	FontColors(1)=(R=181,G=181,B=153,A=255)
	FontColors(2)=(R=181,G=181,B=153,A=255)
	FontColors(3)=(R=181,G=181,B=153,A=255)
	FontColors(4)=(R=100,G=100,B=100,A=255)

	FontNames(0)="MenuFont"
	FontNames(1)="MenuFont"
	FontNames(2)="MenuFont"
	FontNames(3)="MenuFont"
	FontNames(4)="MenuFont"

	BorderOffsets(0)=2
	BorderOffsets(1)=2
	BorderOffsets(2)=2
	BorderOffsets(3)=2

	FontShadowColor=(R=0,G=0,B=0,A=0)
	FontShadowRStyle=MSTY_None

	FontGlowColors(0)=(R=255,G=255,B=255,A=255)
	FontGlowColors(1)=(R=255,G=255,B=255,A=255)
	FontGlowColors(2)=(R=255,G=255,B=255,A=255)
	FontGlowColors(3)=(R=255,G=255,B=255,A=255)
	FontGlowColors(4)=(R=128,G=128,B=128,A=255)
	FontGlowRStyles(0)=MSTY_None
	FontGlowRStyles(1)=MSTY_None
	FontGlowRStyles(2)=MSTY_None
	FontGlowRStyles(3)=MSTY_None
	FontGlowRStyles(4)=MSTY_None

	fTextScaleX=1.0
	fTextScaleY=1.0
}