class gbx_MPDebriefingClient extends gbx_MPDebriefing;

var moEditBox edMap;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
/*
	edMap = moEditBox(MyComponents[0]);
	// TODO PARIS REMOVEME
	if (PlayerOwner().bIsDemo)
	{
		edMap.Hide();
	}
*/
}

function string GetNextMapName()
{
	return PlayerOwner().GameReplicationInfo.NextMapName;
}

defaultproperties
{
	lblNextMission=clblNextMission
}