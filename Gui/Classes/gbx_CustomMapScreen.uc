//gbxCustomMapScreen.uc
//This Class builds the Custom Map menu used to load custom single player maps JER

class gbx_CustomMapScreen extends gbx_MenuLayoutScreen;

var moSpinListControl				spnMissionSelectSP;
var automated gbx_SPMissionDisplay	SPMissionDisplay;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	spnMissionSelectSP = moSpinListControl(MyComponents[0]);
	spnMissionSelectSP.OnChange = MissionChanged;
	FillMissionList(spnMissionSelectSP, true);
	onAButtonEvent = Launch;
	onXButtonEvent = OpenMutatorMenu;

}

function OpenMutatorMenu()
{
    Controller.OpenMenu("GUI.gbx_MenuMutator");
}


function Launch()
{
    if(class'Gameplay.gbxSPMissionList'.Static.GetMissionCount() != 0)
    {
        Controller.PlayClickSound(EClickSound.CS_Click);
        Controller.OpenMenu("GUI.gbx_SPChooseDifficulty", class'Gameplay.gbxSPMissionList'.Static.GetMap(spnMissionSelectSP.GetIndex()));
    }
}

static function FillMissionList(moSpinListControl spinctrl, optional bool bClear)
{
	local int i, c;
	if (bClear)
		spinctrl.Clear();

	c = class'Gameplay.gbxSPMissionList'.Static.GetMissionCount();
	for (i=0; i<c; i++)
	{
		spinctrl.Add(class'Gameplay.gbxSPMissionList'.Static.GetMissionName(i, true),, class'Gameplay.gbxSPMissionList'.Static.GetMap(i));
	}
}

function MissionChanged(GUIComponent Sender)
{
	SPMissionDisplay.SetMission( spnMissionSelectSP.GetIndex() );
}

function ChooseMap(string mapFileName)
{
	local int index;
	index = class'Gameplay.gbxSPMissionList'.Static.FindMapIndex( mapFileName );
	if (index != -1)
		spnMissionSelectSP.SetIndex(index);
}

static function PreloadMenu(GUIController C)
{
	local int i, count;
	local Texture t;
	Super.PreloadMenu(C);

	count = class'Gameplay.gbxSPMissionList'.Static.GetMissionCount();
	for (i=0; i<count; i++)
	{
		t = Texture(C.DynamicLoadObject(class'Gameplay.gbxSPMissionList'.static.GetMissionImageName(i),class'Texture'));
	}
}

defaultproperties
{
	LayoutPivotPoint=0.18
	LayoutSpacing=0.02
	LayoutPivotStyle=LA_Left_Top
	ACaption = "Select Map"
	XCaption = "Mutators"

	Begin Object Class=gbx_SPMissionDisplay Name=cSPMissionDisplay
		WinWidth=0.450
		WinHeight=0.580000
		WinLeft=0.500000
	End Object
	SPMissionDisplay=cSPMissionDisplay

	MyComponents(0)=cSpinMenuOptionV
	MyCaptions(0)="Mission"
}
