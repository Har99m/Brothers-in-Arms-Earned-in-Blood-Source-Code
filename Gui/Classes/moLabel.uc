class moLabel extends GUIMenuOption;

var		GUILabel 			MyLabel2;
var		bool				CompTransparent;
var		eTextAlign			CompTextAlign;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);

	MyLabel2 = GUILabel(MyComponent);
	MyLabel2.TextAlign   = CompTextAlign;
	MyLabel2.bTransparent = CompTransparent;
	MyLabel2.bDrawToFit = true;
}	

function SetText(optional string s)
{
	MyLabel2.SetCaption(s);
}

defaultproperties
{
	CompTransparent=false
	CompTextAlign=TXTA_Center
	CompStyle="TextLabel"
	ComponentClassName="GUI.GUILabel"
}
