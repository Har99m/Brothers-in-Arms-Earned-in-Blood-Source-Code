class gbx_MenuSP extends gbx_ScreenTimeline;

var automated GUILabel						staticBackground;
var automated GUILabel						lblChapterName;
var automated GUIImage						imgChapter;
var automated GUIScrollTextBox				txtChapterDescBox;

var color									colImgDisabled;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	txtChapterDescBox.MyScrollText.SetStyle("MenuOptionLabel");
	txtChapterDescBox.SetContent("");
	OnAButtonEvent = OnChooseChapter;
	OnYButtonEvent = OpenScenario;//On button Event Call for new CustomMaps button JER
	OnXButtonEvent = OnMutatorMenu; // rss: added for modification of MutatorList for sp missions
	imgChapter.Image = Controller.GUITexturePool.AllocRenderMaterial();

	Timeline.OnChapterIconDblClicked = ScreenOnChapterIconDblClicked;

	if(Controller.bIsDemoVersion || Controller.bIsPreviewVersion)
	{
		SetupYButton();
		SetupXButton();
	}
}

function OpenScenario()//OnButtonEvent function   JER
{
    Controller.PlayClickSound(EClickSound.CS_Click);
    Controller.OpenMenu("GUI.gbx_CustomMapScreen");
}

function OnMutatorMenu()
{
	Controller.PlayClickSound(EClickSound.CS_Click);
    Controller.OpenMenu("GUI.gbx_MenuMutator");
}

function ScreenOnChapterIconDblClicked(int Index)
{
	if (hbtnA.bVisible)
	{
		OnChooseChapter();
	}
}

function ScreenOnClose(optional Bool bCancelled)
{
	local int i;

	Controller.GUITexturePool.FreeRenderMaterial(imgChapter.Image);
	for (i=0; i<PlayerOwner().Level.MissionManager.Missions.Length; i++)
	{
		Controller.GUITexturePool.MarkAsUnneeded(PlayerOwner().Level.MissionManager.GetMissionImage(i));
	}

	Super.ScreenOnClose(bCancelled);
}

function OnChooseChapter()
{
	if (!IsChapterEnabled(CurrentSelection))
		return;

	Controller.PlayClickSound(EClickSound.CS_Click);

	Controller.OpenMenu("GUI.gbx_SPChooseDifficulty", PlayerOwner().Level.MissionManager.GetMissionName(CurrentSelection));
}

function ChapterListOnChange(GUIComponent Sender)
{
	Super.ChapterListOnChange(Sender);

	GUILog("ChapterListOnChange txtChapterDescBox=" $txtChapterDescBox);
	lblChapterName.SetCaption(PlayerOwner().Level.MissionManager.GetMissionTitle(CurrentSelection));
	if (!Controller.GUITexturePool.GetTexture(imgChapter.Image, PlayerOwner().Level.MissionManager.GetMissionImage(CurrentSelection)))
		Controller.GUITexturePool.GetTexture(imgChapter.Image, "t_interface_mb.eib_chaper_preview.sp_unknown");
	txtChapterDescBox.SetContent( PlayerOwner().Level.MissionManager.GetMissionCaption(CurrentSelection) );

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

function bool ScreenOnDrawPre(Canvas C)
{
	local float sX, sY, X;

	C.DrawColor = Controller.BackgroundBoxColor;
	staticBackground.DrawComponentBackground(C);

	X = staticBackground.ActualLeft();
	C.DrawColor = Controller.RedLineColor;
	DrawBackground(C, X, staticBackground.ActualTop(), C.ClipX - staticBackground.ActualLeft() + 10, 5*Controller.CanvasScaleY);
	DrawBackground(C, X, staticBackground.ActualTop(), 5*Controller.CanvasScaleY, staticBackground.ActualHeight());

	Timeline.GetSelectionCursorPos(sX, sY);

	class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, C, X, sY + 3*Controller.CanvasScaleY, sX + 3*Controller.CanvasAspectScale - X);

	return Super.ScreenOnDrawPre(C);	// still do the other stuff
}

function bool ScreenOnDraw(Canvas C)
{
	Super.ScreenOnDraw(C);	// still do the other stuff

	
	switch(PlayerOwner().Level.MissionManager.GetMissionStyle(CurrentSelection))
	{
	case ECIS_Disabled:
	case ECIS_Film:
		return false;
	}

	// regular icons draw the back all the time.  the medal shows when you win it
	if (GotMedal(0))
		DrawMedalIcons(C, MedalIconPositions[0], MedalIcons[0], MedalBracketIcons[0]);
	else
		DrawMedalIcons(C, MedalIconPositions[0], nilIcon, MedalBracketIcons[0]);

	if (GotMedal(1))
		DrawMedalIcons(C, MedalIconPositions[1], MedalIcons[1], MedalBracketIcons[0]);
	else
		DrawMedalIcons(C, MedalIconPositions[1], nilIcon, MedalBracketIcons[0]);

	if (GotMedal(2))
		DrawMedalIcons(C, MedalIconPositions[2], MedalIcons[2], MedalBracketIcons[0]);
	else
		DrawMedalIcons(C, MedalIconPositions[2], nilIcon, MedalBracketIcons[0]);

	if (GotMedal(3))
		DrawMedalIcons(C, MedalIconPositions[3], MedalIcons[3], MedalBracketIcons[0]);
	else
		DrawMedalIcons(C, MedalIconPositions[3], nilIcon, MedalBracketIcons[0]);

	// authentic, medal of honor only show when you can achieve them
	if (bAuthenticUnlocked)
	{
		// medal of honor shows up when you win them all.  show background if you win the first 3
		if (GotMedal(0) && GotMedal(1) && GotMedal(2) && GotMedal(3))
			DrawMedalIcons(C, MedalIconPositions[4], MedalIcons[4], MedalBracketIcons[1]);
		else
			DrawMedalIcons(C, MedalIconPositions[4], nilIcon, MedalBracketIcons[1]);
	}

	return false;
}


static function PreloadMenu(GUIController C)
{
	local int i;
	local Texture t;
	Super.PreloadMenu(C);

	for (i=0; i<C.ViewportOwner.Actor.Level.MissionManager.Missions.Length; i++)
	{
		t = Texture(C.DynamicLoadObject(C.ViewportOwner.Actor.Level.MissionManager.GetMissionImage(i),class'Texture'));
	}

}

defaultproperties
{
	PagePlayerIndex=0
	ScreenTitle="Chapters"
	ACaption="Play Chapter"
	YCaption="Custom Map"  //Button Caption for Custom Map Screen  JER
	XCaption="Mutators" // rss: added for mutator support

	Begin Object Class=gbx_GameTimeline Name=cgametimeline
		bNonInteractive=false
		bCycleUnplayedChapters=false
	End Object
	Timeline=cgametimeline

	// static background box thingy
	Begin Object Class=GUILabel Name=cStaticBackground
		StyleName="TextLabel"
		TextAlign=TXTA_Left
		DrawMenuState=1
		WinWidth=0.925
		WinHeight=0.38
		WinLeft=0.0375
		WinTop=0.21
		bNeverFocus=true
		bMultiLine=true
		bTransparent=true
	End Object
	staticBackground=cStaticBackground

	// map image
	Begin Object Class=GUIImage Name=cimgChapter
//		Image=Texture't_interface_mb.chaper_preview.sp_hill30_intro'
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		WinLeft=0.48
		WinTop=0.17
		WinHeight=0.41
		WinWidth=0.46875
		bBoundToParent=true
		bScaleToParent=true
		RenderWeight=0.05
	End Object
	imgChapter=cimgChapter

	// chapter name
	Begin Object Class=GUILabel Name=clblChapter
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Left
		bAcceptsInput=false
		bTabStop=false
		bDrawToFit=true
		WinWidth=0.43625
		WinHeight=0.0475
		WinLeft=0.04375
		WinTop=0.16
	End Object
	lblChapterName=clblChapter

	// chapter description
	Begin Object Class=GUIScrollTextBox Name=ctxtChapterDescBox
		WinWidth=0.428
		WinHeight=0.36
		WinLeft=0.06
		WinTop=0.22
		RenderWeight=0.45
		InitialDelay=0.0
		CharDelay=0.075
		EOLDelay=0.075
		bNoTeletype=true
		bNoTeletypeCursor=true
	End Object
	txtChapterDescBox=ctxtChapterDescBox


	// medals ------------------------------------------------------------------------------
	// 28x50 - 32, 45x66
	MedalIconPositions(0)=(fL=0.875,fT=0.4395833,fW=0.04375,fH=0.104167)
	MedalIconPositions(1)=(fL=0.825,fT=0.4395833,fW=0.04375,fH=0.104167)
	MedalIconPositions(2)=(fL=0.775,fT=0.4395833,fW=0.04375,fH=0.104167)
	MedalIconPositions(3)=(fL=0.725,fT=0.4395833,fW=0.04375,fH=0.104167)
	MedalIconPositions(4)=(fL=0.505,fT=0.40875,fW=0.0703125,fH=0.1375)

	colImgDisabled=(R=80,G=80,B=80,A=255)
}
