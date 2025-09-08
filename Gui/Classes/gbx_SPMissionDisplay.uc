class gbx_SPMissionDisplay extends gbx_MissionDisplay;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	imgMission.Image = Controller.GUITexturePool.AllocRenderMaterial();
	SetMission(0);
}

event Show()
{
	Super.Show();

	if (!bDisplayMissionName)
		lblMissionTitle.Hide();
}

function SetMissionFromMissionName(string mapName)
{
	SetMission (class'gbxSPMissionList'.static.FindMapIndex(mapName) );
}

function SetMission(int missionIndex)
{
	if (CurrentMissionIndex == missionIndex)
		return;

	CurrentMissionIndex = missionIndex;

	if (CurrentMissionIndex == -1)
	{
		Controller.GUITexturePool.GetTexture(imgMission.Image, class'Gameplay.gbxSPMissionList'.static.GetMissionImageName(-1));

		lblMissionTitle.Hide();
		txtDescription.Hide();
	}
	else
	{
		lblMissionTitle.Show();
		imgMission.Show();
		txtDescription.Show();

		lblMissionTitle.SetCaption(class'Gameplay.gbxSPMissionList'.static.GetMissionName(CurrentMissionIndex, true));
		txtDescription.SetContent(class'Gameplay.gbxSPMissionList'.static.GetBriefing(CurrentMissionIndex));

		Controller.GUITexturePool.GetTexture(imgMission.Image, class'Gameplay.gbxSPMissionList'.static.GetMissionImageName(CurrentMissionIndex));
	}

	if (!bDisplayMissionName)
		lblMissionTitle.Hide();
}
