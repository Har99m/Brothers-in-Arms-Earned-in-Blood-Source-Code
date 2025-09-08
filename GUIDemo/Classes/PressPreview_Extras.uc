class PressPreview_Extras extends gbx_MenuExtras
	Config;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	class'PressPreview_Chapters'.static.UnlockDemoMaps(self);
}

defaultproperties
{
}
