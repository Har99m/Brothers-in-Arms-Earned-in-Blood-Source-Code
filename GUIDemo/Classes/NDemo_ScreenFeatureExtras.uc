class NDemo_ScreenFeatureExtras extends GUIPage;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	OnXControllerEvent=MyOnXControllerEvent;
}

function bool MyOnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if ((iCode == XC_Start) || (iCode == XC_A))
	{
		Controller.CloseMenu(false);
		return true;
	}

	return false;
}

defaultproperties
{
	Background=Texture't_interface_mb_30.hud.extras_promo_xboxdemo'
}
