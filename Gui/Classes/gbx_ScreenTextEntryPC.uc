class gbx_ScreenTextEntryPC extends gbx_ScreenTextEntry;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = BaseOnAButton;
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);
	
	if (strInputMode != "")
	{
		editText.VerifyInput = VerifyInput;
	}
}

defaultproperties
{
	ACaption="Done"
}
