// ====================================================================
//  Class:  GUI.GUIGFXButton
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUICheckBoxButton extends GUIGFXButton
	Native;


function string LoadINI()
{
	local string s;

	s = Super.LoadINI();

	if (S=="")
		return s;

	bChecked = bool(s);
	return s;
}

function SaveINI(string Value)
{
	Super.SaveINI(""$bChecked);
}


defaultproperties
{
	bCheckBox=true
	Position=ICP_Scaled
	bRepeatClick=false
// GBX:CEK: 3/16/2004 - TEMP GUI REINTEGRATION
	//Graphic=Texture'WhiteTexture'
	Graphic=Texture't_interface_mb.hud.dead_x'
//	Graphic=Material'GUIContent.menus.CheckBoxMark'
    bTabStop=true
}