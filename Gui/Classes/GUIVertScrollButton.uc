// ====================================================================
//  Class:  GUI.GUIVertScrollButton
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUIVertScrollButton extends GUIGFXButton
		Native;

var(Menu)	bool	UpButton;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);

	if (!UpButton)
	{
		U=273;
		V=166;
		UL=31;
		VL=23;
	}
	else
	{
		U=242;
		V=166;
		UL=31;
		VL=23;
	}
}

defaultproperties
{
	Graphic=Material't_interface_mb.hud.chapters_comp'
	StyleName="MenuOptionLabel"
	UpButton=false
	Position=ICP_ScaledClip
	bNeverFocus=true
    bCaptureMouse=True
	bClientBound=true
}