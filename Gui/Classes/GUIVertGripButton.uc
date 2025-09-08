// ====================================================================
//  Class:  GUI.GUIVertGripButton
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUIVertGripButton extends GUIGFXButton
		Native;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);
	OnDrawPre = VertGripDrawPre;
}

function bool VertGripDrawPre(Canvas C)
{
	C.Style = 5;
	C.DrawColor = Controller.BackgroundBoxColor;
	DrawComponentBackground(C, 1.0, 2.0);

	C.SetDrawColor(120,120,100,220);
	DrawComponentBackground(C);

	return true;
}

defaultproperties
{
	StyleName="NoBackground"
	Position=ICP_Bound
	bNeverFocus=true
	bCaptureMouse=true	
	OnClickSound=CS_None
}
