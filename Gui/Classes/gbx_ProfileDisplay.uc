
class gbx_ProfileDisplay extends GUIPanel;

var Automated GUILabel						lblProfileName;
var Automated GUILabel						lblControls;
var Automated GUILabel						lblProfileBad;
var Automated GUIImage						imgProfilePic;
var Automated GUIImage						imgProfileBad;
var Automated array<GUIImage>				imgLevelProgression;

var bool									bDisplayNewProfile;
var bool									bDamaged;
var bool									bNoName;

var Manifest								savedGameManifest;
var Manifest.ManifestEntry					profileManifestEntry;

const MEDAL_Count = 5;
var GUIFRect								MedalIconPositions[MEDAL_Count];

var string									styCompletionCaptionName;
var GUIStyles								styCompletionCaption;

var localized string						StringDamagedProfile;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	savedGameManifest = PlayerOwner().Level.SaveGameGetManifest();

	styCompletionCaption = Controller.GetStyle(styCompletionCaptionName);
	
	OnDraw = ProfileOnDraw;
	imgProfilePic.Image = Controller.GUITexturePool.AllocRenderMaterial();

	if (bNoName)
		lblProfileName.Hide();
}

event Free()
{
	Controller.GUITexturePool.FreeRenderMaterial(imgProfilePic.Image);
	Super.Free();
}

function SetFromProfile(string ProfileName, optional bool bIsNewProfile)
{
	lblProfileName.SetCaption( ProfileName );

	bDisplayNewProfile = bIsNewProfile;
	bDamaged = false;

	if (!bDisplayNewProfile)
	{
		bDamaged = !class'Engine.GameProfile'.Static.VerifyProfile(PlayerOwner().Level, ProfileName);
		bDisplayNewProfile = bDamaged || !savedGameManifest.GetManifestEntry(profileManifestEntry, ProfileName);
	}

	if (bDamaged)
	{
		imgProfileBad.ImageColor.A = default.imgProfileBad.ImageColor.A;
		lblProfileBad.SetCaption(StringDamagedProfile);
	}
	else
	{
		imgProfileBad.ImageColor.A = 0;
		lblProfileBad.SetCaption("");
	}

	if (!bDisplayNewProfile)
	{
		Controller.GUITexturePool.GetTexture(imgProfilePic.Image, PlayerOwner().Level.MissionManager.GetMissionImage( PlayerOwner().Level.MissionManager.GetContinueMissionIndex(profileManifestEntry.LastMissionCompleted, true) ));

		// setup the config, invert status
		//lblControls.SetCaption("SomeConfig, Inverted");
		lblControls.Show();
	}
	else
	{
		Controller.GUITexturePool.GetTexture(imgProfilePic.Image, PlayerOwner().Level.MissionManager.GetMissionImage(0));
	}
}

function DrawMedalIcons(Canvas C, GUIFRect rect, Canvas.CanvasIcon medal, Canvas.CanvasIcon back, optional string strCaption)
{
	local int XL, YL;

	C.Style = EMenuRenderStyle.MSTY_Alpha;

	if (back.Icon != None)
	{
		C.DrawColor = back.DrawColor;
		C.SetPos(HorizontalOffset(rect.fL), VerticalOffset(rect.fT));
		C.DrawTile(back.Icon, rect.fW*ActualWidth(), rect.fH*ActualHeight(),
					back.U, back.V, back.UL, back.VL );
	}

	if (medal.Icon != None)
	{
		C.DrawColor = medal.DrawColor;
		C.SetPos(HorizontalOffset(rect.fL), VerticalOffset(rect.fT));
		C.DrawTile(medal.Icon, rect.fW*ActualWidth(), rect.fH*ActualHeight(),
					medal.U, medal.V, medal.UL, medal.VL );
	}

	if (strCaption != "")
	{
		styCompletionCaption.TextSize(C, EMenuState.MSAT_Focused, strCaption, XL, YL);
		styCompletionCaption.DrawText(	C, EMenuState.MSAT_Focused,
										HorizontalOffset(rect.fL), VerticalOffset(rect.fT) - YL, rect.fW*ActualWidth(), YL,
										TXTA_Center, strCaption);
	}
}

function bool ProfileOnDraw(Canvas C)
{
	local int missionCount;
	missionCount = PlayerOwner().Level.MissionManager.Missions.Length;

	if (!bDisplayNewProfile)
	{
		if (profileManifestEntry.bCompleted[0] != 0)
			DrawMedalIcons(C, MedalIconPositions[0], class'gbx_ScreenTimeline'.Default.MedalIcons[0], class'gbx_ScreenTimeline'.Default.MedalBracketIcons[0], String(profileManifestEntry.bCompleted[0] - profileManifestEntry.bCompletedFilm[0]));
		else
			DrawMedalIcons(C, MedalIconPositions[0], class'gbx_ScreenTimeline'.Default.nilIcon, class'gbx_ScreenTimeline'.Default.MedalBracketIcons[0]);

		if (profileManifestEntry.bCompleted[1] != 0)
			DrawMedalIcons(C, MedalIconPositions[1], class'gbx_ScreenTimeline'.Default.MedalIcons[1], class'gbx_ScreenTimeline'.Default.MedalBracketIcons[0], String(profileManifestEntry.bCompleted[1] - profileManifestEntry.bCompletedFilm[1]));
		else
			DrawMedalIcons(C, MedalIconPositions[1], class'gbx_ScreenTimeline'.Default.nilIcon, class'gbx_ScreenTimeline'.Default.MedalBracketIcons[0]);

		if (profileManifestEntry.bCompleted[2] != 0)
			DrawMedalIcons(C, MedalIconPositions[2], class'gbx_ScreenTimeline'.Default.MedalIcons[2], class'gbx_ScreenTimeline'.Default.MedalBracketIcons[0], String(profileManifestEntry.bCompleted[2] - profileManifestEntry.bCompletedFilm[2]));
		else
			DrawMedalIcons(C, MedalIconPositions[2], class'gbx_ScreenTimeline'.Default.nilIcon, class'gbx_ScreenTimeline'.Default.MedalBracketIcons[0]);

		if (profileManifestEntry.bCompleted[3] != 0)
			DrawMedalIcons(C, MedalIconPositions[3], class'gbx_ScreenTimeline'.Default.MedalIcons[3], class'gbx_ScreenTimeline'.Default.MedalBracketIcons[0], String(profileManifestEntry.bCompleted[3] - profileManifestEntry.bCompletedFilm[3]));
		else
			DrawMedalIcons(C, MedalIconPositions[3], class'gbx_ScreenTimeline'.Default.nilIcon, class'gbx_ScreenTimeline'.Default.MedalBracketIcons[0]);

		if ((profileManifestEntry.bCompleted[0] == missionCount) && (profileManifestEntry.bCompleted[1] == missionCount) && (profileManifestEntry.bCompleted[2] == missionCount))
		{
			if (profileManifestEntry.bCompleted[3] == missionCount)
				DrawMedalIcons(C, MedalIconPositions[4], class'gbx_ScreenTimeline'.Default.MedalIcons[4], class'gbx_ScreenTimeline'.Default.MedalBracketIcons[1]);
			else
				DrawMedalIcons(C, MedalIconPositions[4], class'gbx_ScreenTimeline'.Default.nilIcon, class'gbx_ScreenTimeline'.Default.MedalBracketIcons[1]);
		}
	}

	return false;
}

defaultproperties
{
	StyleName="SquareBar"
	WinWidth=0.9
	WinLeft=0.05
	WinHeight=0.60

	Begin Object Class=GUILabel Name=cimgProfileName
		StyleName="MenuOptionLabel"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false;
		bTabStop=false
		bDrawToFit=true
		WinWidth=1.00000
		WinHeight=0.1000
		WinLeft=0.00000
		WinTop=0.010000
	End Object
	lblProfileName=cimgProfileName

	Begin Object Class=GUIImage Name=cimgProfilePic
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		WinWidth=0.9500000
		WinHeight=0.65000
		WinLeft=0.025000
		WinTop=0.100000
	End Object
	imgProfilePic=cimgProfilePic

	Begin Object Class=GUIImage Name=cimgProfileBad
		Image=Material't_interface_mb.HUD.dead_x'
		ImageColor=(R=255,G=255,B=255,A=80)
		ImageStyle=ISTY_Scaled
		WinWidth=0.900000
		WinHeight=0.6000
		WinLeft=0.05000
		WinTop=0.1250000
		RenderWeight=0.5
	End Object
	imgProfileBad=cimgProfileBad
	Begin Object Class=GUILabel Name=clblProfileBad
		StyleName="MenuOptionCaption"
		TextAlign=TXTA_Right
		DrawMenuState=0
		TextColor=(R=128,G=20,B=20,A=255)
		bUseTextColorForStyle=true
		bTransparent=true
		bAcceptsInput=false
		bTabStop=false
		WinWidth=0.700000
		WinHeight=0.12000
		WinLeft=0.2250000
		WinTop=0.10000
	End Object
	lblProfileBad=clblProfileBad

	Begin Object Class=GUILabel Name=clblControls
		StyleName="TextLabel"
		DrawMenuState=0
		TextAlign=TXTA_Left
		bAcceptsInput=false;
		bTabStop=false
		WinWidth=0.900000
		WinHeight=0.10000
		WinLeft=0.050000
		WinTop=0.900000
	End Object
	lblControls=clblControls

	// 28x50 - 32, 45x66
	MedalIconPositions(0)=(fL=0.82875,fT=0.5145833,fW=0.095,fH=0.1875)
	MedalIconPositions(1)=(fL=0.72875,fT=0.5145833,fW=0.095,fH=0.1875)
	MedalIconPositions(2)=(fL=0.62875,fT=0.5145833,fW=0.095,fH=0.1875)
	MedalIconPositions(3)=(fL=0.52875,fT=0.5145833,fW=0.095,fH=0.1875)
	MedalIconPositions(4)=(fL=0.085,fT=0.4545833,fW=0.140625,fH=0.2475)

	styCompletionCaptionName="TextLabel"
	StringDamagedProfile="DAMAGED"
	bNoName=false
}
