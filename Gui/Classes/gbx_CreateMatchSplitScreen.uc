
class gbx_CreateMatchSplitScreen extends gbx_CreateMatchBase;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	OnAButtonEvent = OnAccept;
}

function OnAccept()
{
	if (Controller.bIsConsole)
	{
		class'gbx_ProfileManager'.Static.SetupProfiles(self);
	}

	// wire up the controllers
	Controller.ApplyControllersToViewports();

	Launch();
}

function string BuildLaunchString()
{
	return Super.BuildLaunchString() $ "?MaxPlayers=2?SplitScreen";
}

defaultproperties
{
	ScreenTitle="Create Split Screen Match"

}
