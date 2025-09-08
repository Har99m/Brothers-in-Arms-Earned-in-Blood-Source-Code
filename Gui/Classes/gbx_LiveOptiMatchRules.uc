
class gbx_LiveOptiMatchRules extends gbx_MenuLayoutScreen;

var automated gbx_MissionDisplay	MissionDisplay;

var moSpinListControl			spnMissionSelect;
var moSpinListControl			spnPlayers;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	OnAButtonEvent = OnAccept;

	spnMissionSelect = moSpinListControl(MyComponents[0]);
	spnPlayers = moSpinListControl(MyComponents[1]);

	spnMissionSelect.OnChange = MissionChanged;
	spnMissionSelect.Add(StringAny,,StringAny);
	class'gbx_CreateMatchBase'.Static.FillMissionList(spnMissionSelect);

	spnPlayers.Add(StringAny);
	spnPlayers.AddFromList(class'gbx_CreateMatchBase'.Default.PlayersSelectList);
}

function int GetPlayersFilter()
{
	switch(spnPlayers.GetIndex())
	{
	case 0: return -1; break;
	case 1: return 2; break;
	case 2: return 4; break;
	}
}

function OnAccept()
{
	Controller.PlayClickSound(EClickSound.CS_Click);

	Controller.OpenMenu("GUI.gbx_LiveQueryOptiMatch", String(GetPlayersFilter()) @ String(spnMissionSelect.GetIndex() - 1) );
}

function MissionChanged(GUIComponent Sender)
{
	MissionDisplay.SetMission( spnMissionSelect.GetIndex() - 1 );
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveQueryOptiMatch");
}

defaultproperties
{
	ScreenTitle="OptiMatch"
	ACaption="Find Matches"

	LayoutPivotPoint=0.18
	LayoutSpacing=0.02
	LayoutPivotStyle=LA_Left_Top

	Begin Object Class=gbx_MissionDisplay Name=cMissionDisplay
		WinWidth=0.450
		WinHeight=0.580000
		WinLeft=0.500000
	End Object
	MissionDisplay=cMissionDisplay

	MyComponents(0)=cSpinMenuOptionV
	MyComponents(1)=cSpinMenuOptionV

	MyCaptions(0)="Mission"
	MyCaptions(1)="Players"

	bRequireLink=true
	bRequireLive=true
	bPortLockedOnly=true
}
