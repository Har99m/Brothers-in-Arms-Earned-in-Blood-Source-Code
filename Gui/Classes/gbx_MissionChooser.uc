
class gbx_MissionChooser extends gbx_MenuLayoutScreen;

var moSpinListControl				spnMissionSelect;
var automated gbx_MissionDisplay	MissionDisplay;
var localized string				strMutator;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	spnMissionSelect = moSpinListControl(MyComponents[0]);
	spnMissionSelect.OnChange = MissionChanged;
	FillMissionList(spnMissionSelect, true);

	SetupXButton(strMutator);
    OnXButtonEvent = OpenMutatorMenu;

	// TODO PARIS REMOVEME
	if (PlayerOwner().bIsDemo)
	{
		spnMissionSelect.SetIndex(0);
		spnMissionSelect.EnableControl(false);
	}

	if(Controller.bIsDemoVersion || Controller.bIsPreviewVersion)
		SetupXButton();
}

function OpenMutatorMenu()
{
    Controller.OpenMenu("GUI.gbx_MenuMutator");
}

static function FillMissionList(moSpinListControl spinctrl, optional bool bClear)
{
	local int i, c;
	if (bClear)
		spinctrl.Clear();

	c = class'Gameplay.gbxMPMissionList'.Static.GetMissionCount();
	for (i=0; i<c; i++)
	{
		if (class'Gameplay.gbxMPMissionList'.Static.GetGameType(i) == MGT_MP)
			spinctrl.Add(class'Gameplay.gbxMPMissionList'.Static.GetMissionName(i, true),, class'Gameplay.gbxMPMissionList'.Static.GetMap(i));
	}
}

function MissionChanged(GUIComponent Sender)
{
	MissionDisplay.SetMission( spnMissionSelect.GetIndex() );
}

function ChooseMap(string mapFileName)
{
	local int index;
	index = class'Gameplay.gbxMPMissionList'.Static.FindMapIndex( mapFileName );
	if (index != -1)
		spnMissionSelect.SetIndex(index);
}

static function PreloadMenu(GUIController C)
{
	local int i, count;
	local Texture t;
	Super.PreloadMenu(C);

	count = class'Gameplay.gbxMPMissionList'.Static.GetMissionCount();
	for (i=0; i<count; i++)
	{
		t = Texture(C.DynamicLoadObject(class'Gameplay.gbxMPMissionList'.static.GetMissionImageName(i),class'Texture'));
	}
}

defaultproperties
{
	LayoutPivotPoint=0.18
	LayoutSpacing=0.02
	LayoutPivotStyle=LA_Left_Top

	strMutator="Mutators"

	Begin Object Class=gbx_MissionDisplay Name=cMissionDisplay
		WinWidth=0.450
		WinHeight=0.580000
		WinLeft=0.500000
	End Object
	MissionDisplay=cMissionDisplay

	MyComponents(0)=cSpinMenuOptionV
	MyCaptions(0)="Mission"
}

