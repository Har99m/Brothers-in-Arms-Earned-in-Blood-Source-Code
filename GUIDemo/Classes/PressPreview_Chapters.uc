class PressPreview_Chapters extends gbx_MenuSP
	Config;

var config array<string>				DemoMaps;
var byte								ChapterEnabled[20];
var color								colImgDisabled;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i, ch;

	Super.InitComponent(MyController, MyOwner);

	Timeline.bCycleUnplayedChapters = true;

	UnlockDemoMaps(self);

	for (i=0; i<DemoMaps.Length; i++)
	{
		ch = MyController.ViewportOwner.Actor.Level.MissionManager.FindMission(DemoMaps[i]);
		if ((ch < 0) || (ch >= 20))
		{
			GUILog("Unknown map " $DemoMaps[i] $", skipping...");
			continue;
		}

		ChapterEnabled[ch] = 1;
	}
}

function bool IsChapterEnabled(int index) { return ChapterEnabled[index] == 1; }

function OnChooseChapter()
{
	if (IsChapterEnabled(CurrentSelection))
		Super.OnChooseChapter();
}

function ChapterListOnChange(GUIComponent Sender)
{
	Super.ChapterListOnChange(Sender);

	if (IsChapterEnabled(CurrentSelection))
	{
		imgChapter.ImageColor = default.imgChapter.ImageColor;
		SetupAButton(ACaption);
	}
	else
	{
		imgChapter.ImageColor = colImgDisabled;
		SetupAButton();
	}
}

function bool ScreenOnDraw(Canvas C)
{
//	if (IsChapterEnabled(CurrentSelection))
//		return Super.ScreenOnDraw(C);	// still do the other stuff
//	else
		return Super(gbx_ScreenABXY).ScreenOnDraw(C);
}

static function UnlockDemoMaps(GUIComponent caller)
{
	local int i, ch;
	local GameProfile gProfile;
	local bool bSave;

	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( caller.PlayerOwner().Level );
	if (gProfile != None)
	{
		for (i=0; i<default.DemoMaps.Length; i++)
		{
			ch = caller.PlayerOwner().Level.MissionManager.FindMission(default.DemoMaps[i]);
			if (ch == -1)
				continue;

			if (!gProfile.CompletedMissionDifficulty(ch, DIFF_Authentic))
				bSave = true;

			gProfile.SetMissionComplete(ch, DIFF_Easy, 1);
			gProfile.SetMissionComplete(ch, DIFF_Normal, 1);
			gProfile.SetMissionComplete(ch, DIFF_Hard, 1);
			gProfile.SetMissionComplete(ch, DIFF_Authentic, 1);
		}

		class'GameProfile'.Static.UnloadProfile( caller.PlayerOwner().Level, gProfile, bSave );
	}
}

static function string GetContinueChapter(string CurrentChapter)
{
	local int i;
	
	for (i=0; i<default.DemoMaps.Length; i++)
	{
		if (CurrentChapter ~= default.DemoMaps[i])
			break;
	}

	i++;
	if (i >= default.DemoMaps.Length)
		return "";

	return default.DemoMaps[i];
}

defaultproperties
{
	DemoMaps(0)="D0_0130_EAGLES"
	DemoMaps(1)="D0_0700_EXIT4"
	DemoMaps(2)="D0_1500_FOUCARVILLE"
	DemoMaps(3)="D1_0900_VIERVILLE"
	DemoMaps(4)="D2_0630_CRACKOFDAWN"
	DemoMaps(5)="D2_1000_FALLOFSTCOMEDUMONT"

	colImgDisabled=(R=80,G=80,B=80,A=255)
}
