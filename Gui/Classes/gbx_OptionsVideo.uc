class gbx_OptionsVideo extends gbx_OptionsScreen;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	SetupXButton(StringDefaults);
}

defaultproperties
{
	ScreenTitle="Video Options"
}
