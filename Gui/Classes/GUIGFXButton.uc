// ====================================================================
//  Class:  GUI.GUIButton
//
//	GUIGFXButton - The basic button class.  It can be used for icon buttons
//  or Checkboxes
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUIGFXButton extends GUIButton
	Native;

// GBX:CEK: 3/16/2004 - TEMP GUI REINTEGRATION
//#exec OBJ LOAD FILE=GUIContent.utx

cpptext
{
		void Draw(UCanvas* Canvas);
}

var(Menu)	Material 		Graphic;		// The graphic to display
var(Menu)	int				U,V,UL,VL;		// texture coords
var(Menu)	eIconPosition	Position;		// How do we draw the Icon
var(Menu)	Color			StateColors[5];
var(Menu)	bool			bCheckBox;		// Is this a check box button (ie: supports 2 states)
var(Menu)	bool			bClientBound;	// Graphic is drawn using clientbounds if true

var(Menu)	bool			bChecked;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);

	if (bCheckBox)
		OnCLick = InternalOnClick;
}

function SetChecked(bool bNewChecked)
{
	if (bCheckBox)
	{
		bChecked = bNewChecked;
		OnChange(Self);
	}
}

function bool InternalOnClick(GUIComponent Sender)
{
	if (bCheckBox)
		bChecked = !bChecked;

	OnChange(Self);
	return true;
}

defaultproperties
{
	Position=ICP_Normal
	bCheckBox=false
	bRepeatClick=true
	bChecked=false
    bTabStop=false
	U=0
	V=0
	UL=0
	VL=0
	StateColors(0)=(R=111,G=111,B=83,A=255)
	StateColors(1)=(R=221,G=221,B=193,A=255)
	StateColors(2)=(R=221,G=221,B=193,A=255)
	StateColors(3)=(R=241,G=241,B=213,A=255)
	StateColors(4)=(R=70,G=70,B=53,A=255)
}