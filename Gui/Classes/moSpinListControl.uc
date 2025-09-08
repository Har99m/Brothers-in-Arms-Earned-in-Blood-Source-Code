// ====================================================================
//  Class:  GUI.moSpinListControl
//  Parent: GUI.GUIMenuOption
//
//  <Enter a description here>
// ====================================================================

class moSpinListControl extends GUIMenuOption;

var			GUISpinListControl		MySpinListControl;
var(Menu)	bool					bWrap;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);

	MySpinListControl = GUISpinListControl(MyComponent);
	MySpinListControl.OnChange = InternalOnChange;
	MySpinListControl.bWrap = bWrap;
}

// =======================================================================================================================================================
// List entry management
// =======================================================================================================================================================
function Add(string NewItem, optional Object obj, optional string Str)
{
	MySpinListControl.Add(NewItem, obj, Str);
}
function Clear()
{
	MySpinListControl.Clear();
}
function AddFromList(out array<string> newItems)
{
	MySpinListControl.AddFromList(newItems);
}
function AddFromLists(out array<string> newItems, out array<string> newStrs)
{
	MySpinListControl.AddFromLists(newItems, newStrs);
}

// =======================================================================================================================================================
// Data/value access
// =======================================================================================================================================================
function int ItemCount()
{
	return MySpinListControl.ItemCount();
}
function SetIndex(int newIndex)
{
	MySpinListControl.SetIndex(newIndex);
}
function int GetIndex()
{
	return MySpinListControl.GetIndex();
}
function string Get()
{
	return MySpinListControl.Get();
}
function object GetObject()
{
	return MySpinListControl.GetObject();
}	
function string GetExtra()
{
	return MySpinListControl.GetExtra();
}

function SpinNext()
{
	MySpinListControl.SpinNext();
}
function SpinPrev()
{
	MySpinListControl.SpinPrev();
}


function InternalOnChange(GUIComponent Sender)
{
	OnChange(self);
}


defaultproperties
{
	ComponentClassName="GUI.GUISpinListControl"
	OnClickSound=CS_Click
	bWrap=true
}