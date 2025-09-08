
class gbx_CreateMatchLanPC extends gbx_CreateMatchBase;

var moSpinListControl				spnPlayers;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	OnAButtonEvent = OnAccept;

	spnPlayers = moSpinListControl(MyComponents[1]);
	spnPlayers.AddFromList(PlayersSelectList);
	spnPlayers.SetIndex(1);
}

function string BuildLaunchString()
{
	return Super.BuildLaunchString() $ "?SystemLink" $ "?maxplayers=" $GetMaxPlayers(spnPlayers.GetIndex());
}

function OnAccept()
{
	Launch();
}

defaultproperties
{
	MyComponents(1)=cSpinMenuOptionV
	MyCaptions(1)="Players"

	ScreenTitle="Create Lan Match"
	bShowProfileLabels=false
}
