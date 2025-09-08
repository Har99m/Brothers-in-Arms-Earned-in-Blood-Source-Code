// ====================================================================
//  Class:  GUI.moPasswordBox
//  Parent: GUI.GUIMenuOption
//
//  <Enter a description here>
// ====================================================================

class moPasswordBox extends GUIMenuOption;

var		GUIPasswordBox MyEditBox;
var		bool	   bReadOnly;		// This Combobox is read only

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);
	MyEditBox = GUIPasswordBox(MyComponent);
	MyEditBox.bReadOnly = bReadOnly;
}

function string GetText()
{
	return MyEditBox.GetPassword();
}

function SetText(string NewText)
{
	MyEditBox.SetPassword(NewText);
}

function ReadOnly(bool b)
{
	MyEditBox.bReadOnly = b;
}

function IntOnly(bool b)
{
	MyEditBox.bIntOnly=b;
}

function FloatOnly(bool b)
{
	MyEditBox.bFloatOnly = b;
}

function MaskText(bool b)
{
	MyEditBox.bMaskText = b;
}

defaultproperties
{
	ComponentClassName="GUI.GUIPasswordBox"
}
