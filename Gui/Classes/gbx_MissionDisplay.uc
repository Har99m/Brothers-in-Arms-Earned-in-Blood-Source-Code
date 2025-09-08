
class gbx_MissionDisplay extends GUIPanel;

var Automated GUIScrollTextBox		txtDescription;
var Automated GUILabel				lblMissionTitle;
var Automated GUIImage				imgMission;
var int								CurrentMissionIndex;
var int								CurrentGameType;		// -1=MP : other = WargameSkirmish.ESkirmishGameType

var bool							bDisplayMissionName;
var bool							bDisplayMissingInfo;

var localized string				StringDefaultGameTypeBriefings[4];
var localized string				StringMissingMap;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	txtDescription.SetContent("");
	txtDescription.MyScrollText.bTransparent = true;
	txtDescription.MyScrollText.bAcceptsInput = false;
	txtDescription.MyScrollText.bNeverFocus = true;

	imgMission.Image = Controller.GUITexturePool.AllocRenderMaterial();
	SetMission(0);
}

event Free() 			// This control is no longer needed
{
	local int i;

	Controller.GUITexturePool.FreeRenderMaterial(imgMission.Image);
	for (i=-1; i<class'Gameplay.gbxMPMissionList'.static.GetMissionCount(); i++)
	{
		Controller.GUITexturePool.MarkAsUnneeded(class'Gameplay.gbxMPMissionList'.static.GetMissionImageName(i));
	}

	Super.Free();
}

event Show()
{
	Super.Show();

	if (!bDisplayMissionName)
		lblMissionTitle.Hide();
}

function SetGameType(int newGameType)
{
	CurrentGameType = newGametype;
	SetDescription();
}

function SetMissionFromMissionName(string mapName)
{
	SetMission (class'gbxMPMissionList'.static.FindMapIndex(mapName) );
}

function SetMission(int missionIndex)
{
	if (CurrentMissionIndex == missionIndex)
		return;

	CurrentMissionIndex = missionIndex;

	if (CurrentMissionIndex == -1)
	{
		Controller.GUITexturePool.GetTexture(imgMission.Image, class'Gameplay.gbxMPMissionList'.static.GetMissionImageName(-1));

		if (bDisplayMissingInfo)
		{
			txtDescription.SetContent(StringMissingMap);
			txtDescription.Show();
		}
		else
		{
			txtDescription.SetContent("");
			txtDescription.Hide();
		}

		lblMissionTitle.Hide();
	}
	else
	{
		lblMissionTitle.Show();
		imgMission.Show();
		txtDescription.Show();

		lblMissionTitle.SetCaption(class'Gameplay.gbxMPMissionList'.static.GetMissionName(CurrentMissionIndex, true));
		SetDescription();

		Controller.GUITexturePool.GetTexture(imgMission.Image, class'Gameplay.gbxMPMissionList'.static.GetMissionImageName(CurrentMissionIndex));
	}

	if (!bDisplayMissionName)
		lblMissionTitle.Hide();
}

function SetDescription()
{
	local string S;

	switch(CurrentGameType)
	{
	case 0://ESkirmishGameType.SGT_Objective:
		S = class'Gameplay.gbxMPMissionList'.static.GetBriefing(CurrentMissionIndex, "SKR_Objective");
		if (S == "") S = StringDefaultGameTypeBriefings[0];
		break;
	case 1://WargameSkirmish.ESkirmishGameType.SGT_TimeChallenge:
		S = class'Gameplay.gbxMPMissionList'.static.GetBriefing(CurrentMissionIndex, "SKR_Time");
		if (S == "") S = StringDefaultGameTypeBriefings[1];
		break;
	case 2://WargameSkirmish.ESkirmishGameType.SGT_Defense:
		S = class'Gameplay.gbxMPMissionList'.static.GetBriefing(CurrentMissionIndex, "SKR_Defense");
		if (S == "") S = StringDefaultGameTypeBriefings[2];
		break;
	case 3://WargameSkirmish.ESkirmishGameType.SGT_TourOfDuty:
		S = StringDefaultGameTypeBriefings[3];
		break;
	default:
		S = class'Gameplay.gbxMPMissionList'.static.GetBriefing(CurrentMissionIndex, "MP");
		break;
	}

	txtDescription.SetContent(S);
}

defaultproperties
{
	StyleName="SquareBar"
	WinWidth=0.50
	WinHeight=0.540000
	WinLeft=0.100000
	WinTop=0.1800000

	CurrentMissionIndex=-1
	CurrentGameType=-1

	Begin Object Class=GUIScrollTextBox Name=ctxtDescription
		TextAlign=TXTA_Left
		WinWidth=0.96
		WinHeight=0.54
		WinLeft=0.02
		WinTop=0.48
		InitialDelay=0.0
		CharDelay=0.05
		EOLDelay=0.05
		RepeatDelay=5.0
		bNoTeletype=false
		bAcceptsInput=false
		bTabStop=false
		bNoTeletypeCursor=true
		bNeverFocus=true
		bRepeat=true
		bNoScrollbar=true
		bNoRepeatIfUnfilled=true
		bAutoFill=true
	End Object
	txtDescription=ctxtDescription

	// mission pic
	Begin Object Class=GUIImage Name=cimgMission
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		ImageAlign=IMGA_Center
		WinWidth=0.94
		WinHeight=0.48
		WinLeft=0.03
		WinTop=0.02
	End Object
	imgMission=cimgMission

	// mission title
	Begin Object Class=GUILabel Name=clblMissionTitle
		StyleName="MenuOptionCaption"
		DrawMenuState=1
		TextAlign=TXTA_Center
		WinWidth=0.96
		WinHeight=0.16000
		WinLeft=0.02
		WinTop=0.02
		bNeverFocus=true
		bMultiLine=true
	End Object
	lblMissionTitle=clblMissionTitle

	bDisplayMissionName=false

	StringDefaultGameTypeBriefings(0)="Play Objective-based missions without any special combat challenges."
	StringDefaultGameTypeBriefings(1)="Eliminate all enemy forces in a limited amount of time. Time will be awarded for killing enemies; using your squads to do so will award more bonus time. There are no checkpoints."
	StringDefaultGameTypeBriefings(2)="Each wave of enemies is tougher than the last.  How many can you withstand?"
	StringDefaultGameTypeBriefings(3)="This authentic challenge is 5 missions in length, and must be completed without dying. Complete the American or German Tour to unlock the next level of difficulty."

	StringMissingMap="This map is missing or damaged.  You must download it before it can be played."
}
