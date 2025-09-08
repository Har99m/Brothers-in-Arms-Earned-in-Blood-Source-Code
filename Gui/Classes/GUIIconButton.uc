// ====================================================================
//  Class:  GUI.GUIIconButton
//
//	GUIIconButton - Combines a text button with an icon.
// ====================================================================

class GUIIconButton extends GUIButton
	Native;

// GBX:CEK: 3/16/2004 - TEMP GUI REINTEGRATION
//#exec OBJ LOAD FILE=GUIContent.utx

cpptext
{
		void Draw(UCanvas* Canvas);
}

enum EIconButtonLayout
{
	IBL_ICON_LEFT,		// icon to left, text to right
	IBL_ICON_RIGHT,		// icon to right, text to left
	IBL_ICON_TOP,		// icon on top, text below, behind
	IBL_ICON_BOTTOM,	// icon on bottom, text above, behind
};

var(Menu)	Material 		Icon;			// The graphic to display
var(Menu)	float			IconSize;		// The Icon W,H are taken from this fraction of the button's height (use 0 for real-size)
var(Menu)	int				U,V,UL,VL;		// subimage coords if non-zero UL,VL
var(Menu)	Color			IconColors[5];	// This array holds 1 image color for each state
var(Menu)	bool			bClientBound;
var(Menu)	bool			bPreserveAspect;

var(Menu)	EIconButtonLayout	Layout;
var(Menu)	eTextAlign			Align;		// specifies horizontal alignment

/*
function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);
}
*/

defaultproperties
{
	IconSize=0.0
    bTabStop=true
    bClientBound=true
	bPreserveAspect=true

	Layout=IBL_ICON_LEFT
	Align=TXTA_Left
	U=0
	V=0
	UL=0
	VL=0
	IconColors(0)=(R=255,G=255,B=255,A=255)
	IconColors(1)=(R=255,G=255,B=255,A=255)
	IconColors(2)=(R=255,G=255,B=255,A=255)
	IconColors(3)=(R=255,G=255,B=255,A=255)
	IconColors(4)=(R=64,G=64,B=64,A=255)
}