// ====================================================================
//  Class:  GUI.GUIHorzScrollButton
//  Parent: GUI.GUIGFXButton
//
//  <Enter a description here>
// ====================================================================

class GUIHorzScrollButton extends GUIGFXButton
		Native;

var(Menu)	bool	LeftButton;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);

	if (!LeftButton)
	{
		U=324;
		V=144;
		UL=23;
		VL=31;
	}
	else
	{
		U=324;
		V=113;
		UL=23;
		VL=31;
	}

	OnPreDraw = InternalOnPreDraw;
}

function bool InternalOnPreDraw(Canvas C)
{
	if (Controller.bIsConsole && (FocusInstead != None))
	{
		if (FocusInstead.MenuState == MSAT_Focused)
			pulseStyle=CPS_Slow;
		else
			pulseStyle=CPS_None;
	}

	return true;
}

defaultproperties
{
	Graphic=Material't_interface_mb.hud.chapters_comp'
	StyleName="MenuOptionLabel"
	LeftButton=false
	Position=ICP_ScaledClip
	bNeverFocus=true
	bCaptureMouse=true
	bClientBound=true
	pulseStyle=CPS_None
}
