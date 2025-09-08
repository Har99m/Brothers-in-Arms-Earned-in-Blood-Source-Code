// ====================================================================
//  Class:  GUI.GUIHorzGripButton
//  Parent: GUI.GUIGFXButton
//
//  <Enter a description here>
// ====================================================================

class GUIHorzGripButton extends GUIGFXButton
		Native;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);
// GBX:CEK: 3/16/2004 - TEMP GUI REINTEGRATION
	Graphic = Texture'WhiteTexture';
//	Graphic = Material'GUIContent.Menu.ButGrip';
}


defaultproperties
{
	StyleName="RoundButton"
	Position=ICP_Bound
	bNeverFocus=true
	bCaptureMouse=true	
}

defaultproperties
{

}
