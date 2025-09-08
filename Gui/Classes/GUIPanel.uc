// ====================================================================
//  Class:  GUI.GUIPanel
//
//  The GUI panel is a visual control that holds components.  All
//  components who are children of the GUIPanel are bound to the panel
//  by default.
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUIPanel extends GUIMultiComponent
	Native;

cpptext
{
		void Draw(UCanvas* Canvas);
		UBOOL PerformHitTest(INT MouseX, INT MouseY);

}

var(Menu)	Material	Background;

var			bool		bForceBindToParent;
var			bool		bForceScaleToParent;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i;

	Super.Initcomponent(MyController, MyOwner);

	for (i=0;i<Controls.length;i++)
	{
		if (bForceBindToParent) Controls[i].bBoundToParent=true;
		if (bForceScaleToParent) Controls[i].bScaleToParent=true;
	}

    MapControls();

}

event MenuStateChange(eMenuState Newstate)
{
	Super(GUIComponent).MenuStateChange(NewState);	// Skip the Multicomp's state change
}


defaultproperties
{
	PropagateVisibility=True
	bTabStop=False
	bForceBindToParent=true
	bForceScaleToParent=true
}