
class gbx_CreateMatchBase extends gbx_MissionChooser
	Abstract;

var localized array<string>			PlayersSelectList;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
}

function Set4PModeOnly(out moSpinListControl spn)
{
	spn.SetIndex(1);
	spn.EnableControl(false);
}

function int GetMaxPlayers(int index)
{
	switch(index)
	{
	case 0: return 2; break;
	case 1: return 4; break;
	}
}

function string BuildLaunchString()
{
	return spnMissionSelect.GetExtra() $"?game=gbxGameplay.WargameMultiplayer?Listen";
}
//###+ lbouchard : Added extra argument
function Launch(optional string LaunchStringExtra)
{
	local string URL;
	local string mutList;  //adding MP mutator support JER

	mutList = class'Gameplay.gbxMutatorList'.static.GetActiveMutatorListString();

	URL = BuildLaunchString()$LaunchStringExtra$mutList;

	GUILog("Launching MP Game : " $URL);
	PlayerOwner().ClientTravel( URL, TRAVEL_Absolute, false );

	Controller.CloseAll(false);
}
//###-

defaultproperties
{
	PlayersSelectList=("2 Players","4 Players");

	ACaption="Begin Match"
}
