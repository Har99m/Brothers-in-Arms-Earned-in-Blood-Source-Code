class gbx_MPDebriefingChooseMission extends gbx_MissionChooser;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = OnAButton;
	SetupXButton(""); // rss: disable mid-game changes to mutators
}

function OnAButton()
{
	gbx_MPDebriefingServer(ParentPage).SetNextMapName(spnMissionSelect.GetExtra());
	BaseOnAButton();
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);

	if (Param1 != "")
	{
		ChooseMap(Param1);
	}
}

defaultproperties
{
	ACaption="Continue"
	XCaption=""
}