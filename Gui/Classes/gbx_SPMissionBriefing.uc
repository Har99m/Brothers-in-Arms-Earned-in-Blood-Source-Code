
class gbx_SPMissionBriefing extends gbx_SPMissionOver;

var() Automated GUILabel			lblMedalAwarded;
var() Automated GUILabel			lblExtraUnlocked;
var() Automated GUILabel			lblExtraUnlocked2;
var int								iMedalAwarded;
var GUIFRect						MedalIconPosition;

var localized string				StringCompleteCaption;
var localized string				StringMedalAwarded;
var localized string				StringExtraContent;
var localized string				StringViewExtra;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	lblMedalAwarded.Hide();
	lblExtraUnlocked.Hide();
	lblExtraUnlocked2.Hide();

	SetCaptions(StringCompleteCaption);
}

event HandleParameters(string Param1, string Param2)
{
	local int i;

	Super.HandleParameters(Param1, Param2);

	if (ParseCommand(Param1, "MEDALS="))
	{
		if (Param1 != "")
		{
			i = PlayerOwner().Level.MissionManager.FindCurrentMission();
			if (i != -1)
			{
				iMedalAwarded = int(Param1);

				if (class'gbx_MenuExtras'.Static.HasExtra(i, iMedalAwarded))
				{
					lblExtraUnlocked.SetCaption(StringExtraContent $"|" $ StringViewExtra);
					lblExtraUnlocked2.SetCaption(class'gbx_MenuExtras'.Static.GetExtraDesc(i, iMedalAwarded));
					lblExtraUnlocked.Show();
					lblExtraUnlocked2.Show();
				}

				if (PlayerOwner().Level.MissionManager.GetMissionStyle(i) != ECIS_Film)
				{
					lblObjComplete[0].WinTop = 0.18;
					lblObjComplete[1].WinTop = 0.24;
					lblObjComplete[2].WinTop = 0.30;
					lblMedalAwarded.SetCaption(StringMedalAwarded $"|" $ class'gbx_ScreenTimeline'.default.MedalNames[iMedalAwarded]);
					lblMedalAwarded.Show();
				}
				else
				{
					iMedalAwarded = -1;
				}
			}
		}
	}
}

function bool MissionOverOnDraw(Canvas C)
{
	if (iMedalAwarded != -1)
	{
		class'gbx_ScreenTimeline'.static.StaticDrawMedalIcons(C, self, MedalIconPosition, class'gbx_ScreenTimeline'.default.MedalIcons[iMedalAwarded], class'gbx_ScreenTimeline'.default.MedalBracketIcons[0]);
	}

	return Super.MissionOverOnDraw(C);
}

static function DoNextMap(GUIController C)
{
	local string nextMap;

	nextMap = C.ViewportOwner.Actor.Level.MissionManager.GetNextMission();

	C.PlayClickSound(EClickSound.CS_Click);

	if (nextMap == "")
	{
		C.ConsoleCommand("disconnect");
	}
	else
	{
		C.ViewportOwner.Actor.Level.MissionManager.LoadSPMap(nextMap, int(C.ViewportOwner.Actor.Level.DifficultyManager.GetDifficulty()));
	}

	C.CloseAll(false);
}

function bool ContinuesToPlayableChapter()
{
	local int i;

	for (i=PlayerOwner().Level.MissionManager.FindCurrentMission()+1; i<PlayerOwner().Level.MissionManager.Missions.Length; i++)
	{
		if (PlayerOwner().Level.MissionManager.GetMissionStyle(i) == ECIS_Normal)
			return true;
	}

	return false;
}

function bool CurrentLevelIsPlayable()
{
	local int i;

	i = PlayerOwner().Level.MissionManager.FindCurrentMission();
	return (PlayerOwner().Level.MissionManager.GetMissionStyle(i) == ECIS_Normal);
}

function OnAButton()
{
	if (CurrentLevelIsPlayable() && (ContinuesToPlayableChapter() || !PlayerOwner().Level.MissionManager.DidSquadmateDie()))
	{
		Controller.OpenMenu("GUI.gbx_DlgSoldiersDied");
	}
	else
	{
		DoNextMap(Controller);
	}
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_DlgSoldiersDied");
}

//2.4:1
defaultproperties
{
	ACaption="Continue"
	iMedalAwarded=-1

	Begin Object Class=GUILabel Name=clblMedal
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bMultiLine=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.1000
		WinLeft=0.100000
		WinTop=0.370000
	End Object
	lblMedalAwarded=clblMedal
	Begin Object Class=GUILabel Name=clblExtra
		StyleName="MenuOptionLabel"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bMultiLine=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.1000
		WinLeft=0.100000
		WinTop=0.670000
	End Object
	lblExtraUnlocked=clblExtra
	Begin Object Class=GUILabel Name=clblExtra2
		StyleName="MenuOptionLabel"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bMultiLine=false
		bDrawToFit=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.05000
		WinLeft=0.100000
		WinTop=0.770000
	End Object
	lblExtraUnlocked2=clblExtra2
	MedalIconPosition=(fL=0.46875,fT=0.48,fW=0.0625,fH=0.15)

	StringCompleteCaption="Chapter Complete"
	StringMedalAwarded="A medal has been awarded!"
	StringExtraContent="New extra content has been unlocked!"
	StringViewExtra="View this new content in the extras menu."
}
