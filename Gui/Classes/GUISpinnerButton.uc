// ====================================================================
//  Class:  GUI.UT2SpinnerButton
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUISpinnerButton extends GUIGFXButton
	Native;

var(Menu)	bool	PlusButton;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);

	if (PlusButton)
	{
		U=334;
		V=144;
		UL=23;
		VL=31;
	}
	else
	{
		U=334;
		V=113;
		UL=23;
		VL=31;
	}
}


defaultproperties
{
	Graphic=Material't_interface_mb.hud.chapters_comp'
	StyleName="RoundScaledButton"
	PlusButton=false
	Position=ICP_Normal
	bNeverFocus=true
	bRepeatClick=true
	bCaptureMouse=true
}
