class gbx_GameTimeline extends GUIPanel
		Config(storyline);

const CI_Width = 29;		// width, height of a chapter icon button
const CI_Height = 17;
const CI_Spacing = 27;

const Segment_Height = 12;
const Tick_Width = 2;

enum EndCapStyle
{
	ECS_None,
	ECS_Cap,
	ECS_Tick,
};

struct TimelineSegment
{
	var array<int>					Chapters;					// one of the chapters in gbxMissionMan, index into TimeLineChapters
	var EndCapStyle					capLeft, capRight;
	var int							DayOffset;

	var float						fLeft, fWidth;
	var GUILabel					DayLabel;
};

struct TimelineChapter
{
	var int									MapListIndex;
	var gbxMissionMan.EChapterIconStyle		ChapterIconStyle;
	var int									SegmentIndex;
	var GUIImage							ChapterIcon;
};

var config array<TimelineSegment>	TimeLineSegments;
var array<TimelineChapter>			TimeLineChapters;
var localized string				strDayFormatDDay;
var localized string				strDayFormatDay;

var config int						CI_Padding;			// space between adjacent chapter icons
var config int						Bar_Spacing;		// space between adjacent timeline bars
var int								HighlightedSegment;

	// timeline bar segments ------------------------------------------------------------------------------
var color							SegmentColorNormal;
var color							SegmentColorHi;

	// chapter icons ------------------------------------------------------------------------------
var Canvas.CanvasIcon				ChapterIcons[7];
enum EChapterIcon
{
	CI_Gold,
	CI_Silver,
	CI_Bronze,
	CI_Iron,
	CI_Empty,
	CI_Film,
	CI_Film_Empty,
};

	// selection marker ------------------------------------------------------------------------------
var Canvas.CanvasIcon				SelectionIcon;
var string							stySelectionLabelName;
var GUIStyles						stySelectionLabel;

var bool							bNonInteractive,		// no selection cursor
									bCycleUnplayedChapters;	// can unplayed chapters be selected?
var int								TimelineSelection, WantSelection;
var string							SelectionDate;
var float							fSelectionX,
									fSelectionY, 
									fCurrentX,
									fLerpX;
var float							SelectionLerpStartTime;
const SELECTOR_LERP_TIME = 0.25;


	// background ------------------------------------------------------------------------------
var automated GUIImage				imgBackground[3];
var GUIFRect						imgBackgroundPositions[3];
var Canvas.CanvasIcon				BackgroundIcon[3];


var bool							bDidPreDraw;

	// callbacks ------------------------------------------------------------------------------
delegate OnChapterIconDblClicked(int Index);

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i, j, k;
	local bool bHasDisabledChapters;
	Super.Initcomponent(MyController, MyOwner);

	OnPreDraw = TimeLinePreDraw;
	OnDraw = TimeLineDraw;

	stySelectionLabel = Controller.GetStyle(stySelectionLabelName);

	if (!bNonInteractive)
	{
		OnKeyEvent = TimelineKeyEvent;
		OnXControllerEvent=TimelineXControllerEvent;
	}

	for (i=0; i<3; i++)
	{
		if (imgBackground[i] != None)
		{
			imgBackground[i].SetWinDims(imgBackgroundPositions[i]);
			imgBackground[i].SetFromIcon(BackgroundIcon[i]);
		}
	}

	OnClick = ChapterIconClick;
	OnDblClick = ChapterIconDblClick;

	GUILog("Timeline segments :" @TimeLineSegments.Length);
	for (i=0; i<TimeLineSegments.Length; i++)
	{
		GUILog("--- Segment" @i @":" @TimeLineSegments[i].Chapters.Length @"chapters");
		TimeLineSegments[i].DayLabel = ConstructSegmentLabel();

		for (j=0; j<TimeLineSegments[i].Chapters.Length; j++)
		{
			GUILog("------- Chapter" @j @":" @TimeLineSegments[i].Chapters[j]);
			k = TimeLineChapters.Length;
			TimeLineChapters.Length = k+1;

			TimeLineChapters[k].ChapterIcon = ConstructChapterIcon();
			TimeLineChapters[k].ChapterIcon.Hide();

			TimeLineChapters[k].MapListIndex = TimeLineSegments[i].Chapters[j];
			TimeLineChapters[k].SegmentIndex = i;
			TimeLineChapters[k].ChapterIconStyle = PlayerOwner().Level.MissionManager.Missions[TimeLineChapters[k].MapListIndex].Style;

			if (TimeLineChapters[k].ChapterIconStyle == ECIS_Disabled)
				bHasDisabledChapters = true;
		}
	}

	if (bHasDisabledChapters)
		bCycleUnplayedChapters = false;

	SetProfile(None);
	HiliteTimelineSegment(-1);
	SelectChapter(0, true);
}

function GUIImage ConstructChapterIcon()
{
	local GUIImage result;

	result = GUIImage(AddComponent("GUI.GUIImage"));

	result.ImageStyle=ISTY_Scaled;
	result.WinLeft=0;
	result.WinTop=0.5;
	result.WinHeight=0.2125;
	result.WinWidth=0.0453125;
	result.bBoundToParent=true;
	result.bScaleToParent=true;

	return result;
}

function GUILabel ConstructSegmentLabel()
{
	local GUILabel result;

	result = GUILabel(AddComponent("GUI.GUILabel"));

	result.SetStyle("TextLabel");
	result.TextAlign=TXTA_Center;
	result.DrawMenuState=2;
	result.bAcceptsInput=false;
	result.bNeverFocus=true;
	result.bTabStop=false;
	result.WinLeft=0;
	result.WinTop=0.7725;
	result.WinHeight=0.21;
	result.WinWidth=0.0421875;
	result.bBoundToParent=true;
	result.bScaleToParent=true;

	return result;
}

// =======================================================================================================================================================
// Drawing
// =======================================================================================================================================================
function bool TimeLinePreDraw(Canvas C)
{
	local int i, j;
	local float barLength, fLeft;
	local float diff;

	if (!bDidPreDraw)
	{
		for (i=1; i<3; i++)
		{
			if (imgBackground[i] != None)
			{
				imgBackground[i].SetLeft(imgBackground[i-1].ActualLeft() + imgBackground[i-1].ActualWidth());
			}
		}

		// calc total bar width (start to end)
		barLength = 0;
		for (i=0; i<TimeLineSegments.Length; i++)
		{
			// spacing between capped bar segments
			if ((i>0) && (TimeLineSegments[i].capLeft == ECS_Cap))
			{
				barLength += Bar_Spacing * Controller.CanvasScaleX;
			}

			barLength += TimeLineSegments[i].Chapters.Length * (CI_Spacing+CI_Padding+1) * Controller.CanvasScaleX;
		}

		fLeft = int(ActualLeft() + 0.5*(ActualWidth() - barLength));
		for (i=0; i<TimeLineSegments.Length; i++)
		{
			if ((i>0) && (TimeLineSegments[i].capLeft == ECS_Cap))
			{
				fLeft = int(fLeft + Bar_Spacing * Controller.CanvasScaleX);
			}

			TimeLineSegments[i].fLeft = fLeft;
			TimeLineSegments[i].fWidth = int(TimeLineSegments[i].Chapters.Length * (CI_Spacing+CI_Padding+1) * Controller.CanvasScaleX);
			fLeft = int(fLeft + TimeLineSegments[i].fWidth);
		}

		for (i=0; i<TimeLineSegments.Length; i++)
		{
			// align the chapter icons
			for (j=0; j<TimeLineSegments[i].Chapters.Length; j++)
			{
				if (j == 0)
				{
					fLeft = TimeLineSegments[i].fLeft + ((0.5*CI_Padding - 1)*Controller.CanvasScaleX);
				}
				else
				{
					fLeft += (CI_Spacing+CI_Padding) * Controller.CanvasScaleX;
				}

				TimeLineChapters[ TimeLineSegments[i].Chapters[j] ].ChapterIcon.SetLeft(fLeft);
			}

			// align the labels
			TimeLineSegments[i].DayLabel.SetLeft(TimeLineSegments[i].fLeft);
			TimeLineSegments[i].DayLabel.SetWidth(TimeLineSegments[i].fWidth);
			TimeLineSegments[i].DayLabel.SetCaption(FormatDayLabel(TimeLineSegments[i].DayOffset));
		}

		bDidPreDraw = true;
		if (WantSelection == -1)
			WantSelection = TimelineSelection;
	}

	if (WantSelection != -1)
	{
		SelectChapter(WantSelection);
	}

	if (!bNonInteractive)
	{
		if (SelectionLerpStartTime != 0.0)
		{
			diff = PlayerOwner().Level.UniversalTimeSeconds - SelectionLerpStartTime;

			if (diff > SELECTOR_LERP_TIME)
			{
				fCurrentX = fSelectionX;
				SelectionLerpStartTime = 0.0;
				SelectionChanged();
			}
			else
			{
				fCurrentX = Lerp( diff / SELECTOR_LERP_TIME, fLerpX, fSelectionX );
			}
		}
	}

	return false;
}

function bool TimeLineDraw(Canvas C)
{
	local float Xc, Yc;
	local int tW, tH;

	if (!bNonInteractive)
	{
		Xc = fCurrentX;
		Yc = fSelectionY;

		C.Style = EMenuRenderStyle.MSTY_Alpha;
		C.DrawCanvasIcon(Xc, Yc, Controller.CanvasAspectScale, Controller.CanvasScaleY, SelectionIcon);

		stySelectionLabel.TextSize(C, eMenuState.MSAT_Focused, SelectionDate, tW, tH);
		
		// clamp at the safe area
		Xc = fCurrentX - 0.5*tW;
		if (Xc < HorizontalOffset(0.0375))
		{
			Xc = HorizontalOffset(0.0375);
		}
		else if (Xc+tW > HorizontalOffset(0.0375, true))
		{
			Xc = HorizontalOffset(0.0375, true) - tW;
		}

		Yc = VerticalOffset(0.08);

		stySelectionLabel.DrawText(C, eMenuState.MSAT_Focused, Xc, Yc, tW, tH, TXTA_Center, SelectionDate);
	}

	DrawTimeline(C);

	return false;
}

// endcap	0,45 * 2,12
// tick		193,45 * 2,12
// segment	2,45 * 27,12
function DrawTick(Canvas C, int capWidth, int segHeight, EndCapStyle capStyle)
{
	if (capStyle == ECS_Cap)
		C.DrawTileClipped(Material't_interface_mb.hud.chapters_comp', capWidth, segHeight, 0, 45, 2, 12);
	else if (capStyle == ECS_Tick)
		C.DrawTileClipped(Material't_interface_mb.hud.chapters_comp', capWidth, segHeight, 194, 45, 2, 12);
}

function DrawSegment(Canvas C, float segLeft, float segWidth, EndCapStyle leftCap, optional EndCapStyle rightCap)
{
	local int capWidth, segHeight, segTop;

	segTop = VerticalOffset(0.6625);
	capWidth = Tick_Width * Controller.CanvasScaleX;
	segHeight = Segment_Height * Controller.CanvasScaleY;

	if (leftCap != ECS_None)
	{
		C.SetPos(segLeft, segTop);
		DrawTick(C, capWidth, segHeight, leftCap);

		segLeft = int(segLeft + capWidth);
		segWidth = int(segWidth - capWidth);
	}

	if (rightCap != ECS_None)
	{
		segWidth = int(segWidth - capWidth);

		C.SetPos(segLeft + segWidth, segTop);
		DrawTick(C, capWidth, segHeight, rightCap);
	}

	C.SetPos(segLeft, segTop);
	C.DrawTileClipped(Material't_interface_mb.hud.chapters_comp', segWidth, segHeight, 3, 45, 25, 12);
}

function DrawTimeline(Canvas C)
{
	local int i;

	for (i=0; i<TimeLineSegments.Length; i++)
	{
		if (HighlightedSegment == i)
			C.DrawColor = SegmentColorHi;
		else
			C.DrawColor = SegmentColorNormal;

		DrawSegment(C, TimeLineSegments[i].fLeft, TimeLineSegments[i].fWidth, TimeLineSegments[i].capLeft, TimeLineSegments[i].capRight);
	}
}

function GetSelectionIconPosition(int whichChapter, out float Xc, out float Yc)
{
	Xc = TimeLineChapters[whichChapter].ChapterIcon.HorizontalOffset(0.5);
	Yc = ActualTop() - 0.05*ActualHeight();
}

// =======================================================================================================================================================
// Input handling
// =======================================================================================================================================================
function SelectionChanged()
{
	HiliteTimelineSegment(TimeLineChapters[TimelineSelection].SegmentIndex);
	OnChange(self);
}

function SelectChapter(int chapterIndex, optional bool bNoLerp)
{
	local bool bChanged;
	bChanged = TimelineSelection != chapterIndex;
	TimelineSelection = chapterIndex;

	GetSelectionIconPosition(chapterIndex, fSelectionX, fSelectionY);

	// don't lerp cursor.  it gets too far behind
	fCurrentX = fSelectionX;
	fLerpX = fCurrentX;
	SelectionLerpStartTime = 0;
	SelectionChanged();
	WantSelection = -1;

	SelectionDate = PlayerOwner().Level.MissionManager.GetMissionDate(TimelineSelection);
	if (bChanged)
		Controller.PlayClickSound(EClickSound.CS_Change);
}

function SelectFirstChapter()
{
	TimelineSelection = -1;
	SelectChapter(NextChapter(true));
}

function bool ChapterIconClick(GUIComponent Sender)
{
	local int i;

	if (Controller.bIsConsole)
		return false;

	for (i=0; i<TimeLineChapters.Length; i++)
	{
		if (TimeLineChapters[i].ChapterIcon.IsInBounds() && TimeLineChapters[i].ChapterIcon.bVisible)
		{
			SelectChapter(i, true);
			return true;
		}
	}

	return false;
}

function bool ChapterIconDblClick(GUIComponent Sender)
{
	local int i;

	if (Controller.bIsConsole)
		return false;

	for (i=0; i<TimeLineChapters.Length; i++)
	{
		if (TimeLineChapters[i].ChapterIcon.IsInBounds() && TimeLineChapters[i].ChapterIcon.bVisible)
		{
			OnChapterIconDblClicked(i);
			return true;
		}
	}

	return false;
}

function int PrevChapter(optional bool bWrap)
{
	local int i;

	i = TimelineSelection - 1;
	while(i != TimelineSelection)
	{
		if (i < 0)
		{
			if (!bWrap)
				break;
			else
			{
				i = TimeLineChapters.Length - 1;
				continue;
			}
		}

		if (TimeLineChapters[i].ChapterIcon.bVisible)
			return i;

		i--;
	}


	return TimelineSelection;
}

function int NextChapter(optional bool bWrap)
{
	local int i;

	i = TimelineSelection + 1;
	while(i != TimelineSelection)
	{
		if (i >= TimeLineChapters.Length)
		{
			if (!bWrap)
				break;
			else
			{
				i = 0;
				continue;
			}
		}

		if (TimeLineChapters[i].ChapterIcon.bVisible)
			return i;

		i++;
	}

	return TimelineSelection;
}

function bool TimelineXControllerEvent(byte Id, eXControllerCodes iCode)
{
	switch(iCode)
	{
	case XC_PadLeft:
		SelectChapter(PrevChapter(true));
		return true;
		break;

	case XC_PadRight:
		SelectChapter(NextChapter(true));
		return true;
		break;
	}	

	return false;
}

function bool TimelineKeyEvent(out byte Key,out byte State,float delta)
{
	// 37=left
	// 39=right
	switch(Key)
	{
	case 37:
		if (State == 1)
			SelectChapter(PrevChapter(true));
		return true;
		break;

	case 39:
		if (State == 1)
			SelectChapter(NextChapter(true));
		return true;
		break;
	}	

	return false;
}

// =======================================================================================================================================================
// Utility
// =======================================================================================================================================================
function HiliteTimelineSegment(int index)
{
	local int i;

	HighlightedSegment = index;

	for (i=0; i<TimeLineSegments.Length; i++)
	{
		if ((index == -1) || (i == index))
		{
			TimeLineSegments[i].DayLabel.DrawMenuState=2;
		}
		else
		{
			TimeLineSegments[i].DayLabel.DrawMenuState=4;
		}
	}
}

function GetSelectionCursorPos(out float X, out float Y)
{
	X = fCurrentX;
	Y = fSelectionY;
}

function SetProfile(GameProfile profile)
{
	local int i, j, continueMission, ch;
	local GUIImage img;

	if (profile == None)
	{
		for (i=0; i<TimeLineSegments.Length; i++)
		{
			for (j=0; j<TimeLineSegments[i].Chapters.Length; j++)
			{
				img = TimeLineChapters[ TimeLineSegments[i].Chapters[j] ].ChapterIcon;
				if ((i == 0) && (j == 0))
				{
					if (TimeLineChapters[ TimeLineSegments[i].Chapters[j] ].ChapterIconStyle == ECIS_Film)
						img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Film_Empty] );
					else
						img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Empty] );

					img.Show();
				}
				else
				{
					img.Hide();
				}
			}
		}

		WantSelection = 0;
		if (!bCycleUnplayedChapters && !bNonInteractive)
			HiliteTimelineSegment(0);
	}
	else
	{
		continueMission = PlayerOwner().Level.MissionManager.GetContinueMissionIndex(profile.LastMissionCompleted, true);

		// hilite the segment with the last mission here
		if (!bCycleUnplayedChapters && !bNonInteractive)
			HiliteTimelineSegment(TimeLineChapters[continueMission].SegmentIndex);

		for (i=0; i<TimeLineSegments.Length; i++)
		{
			for (j=0; j<TimeLineSegments[i].Chapters.Length; j++)
			{
				ch = TimeLineSegments[i].Chapters[j];
				img = TimeLineChapters[ch].ChapterIcon;
				img.Show();
/*
				if ((i == 0) && (j == 0))
				{
					if (TimeLineChapters[ TimeLineSegments[i].Chapters[j] ].ChapterIconStyle == ECIS_Film)
					{
						if (profile.CompletedMission(i) == 0)
						{
							img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Film_Empty] );
						}
						else
						{
							img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Film] );
						}
					}
					else if (TimeLineChapters[ TimeLineSegments[i].Chapters[j] ].ChapterIconStyle == ECIS_Disabled)
					{
						if (bCycleUnplayedChapters)
						{
							img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Empty] );
						}
						else
						{
							img.Hide();
						}
					}
					else
					{
						img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Empty] );
					}
				}
				else */
				if (TimeLineChapters[ch].ChapterIconStyle == ECIS_Film)
				{
					if (profile.CompletedMission(ch) == 0)
					{
						if (bCycleUnplayedChapters || (ch == continueMission))
						{
							img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Film_Empty] );
						}
						else
						{
							img.Hide();
						}
					}
					else
					{
						img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Film] );
					}
				}
				else if (TimeLineChapters[ch].ChapterIconStyle == ECIS_Disabled)
				{
					if (bCycleUnplayedChapters)
					{
						img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Empty] );
					}
					else
					{
						img.Hide();
					}
				}
				else 
				{
					switch(profile.HighestCompletedDifficulty(ch))
					{
					case -1:
						if (bCycleUnplayedChapters || (ch == continueMission) || profile.IsMissionUnlocked(ch))
						{
							img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Empty] );
						}
						else
						{
							img.Hide();
						}
						break;

					case 0:
						img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Iron] );
						break;

					case 1:
						img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Bronze] );
						break;

					case 2:
						img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Silver] );
						break;

					case 3:
						img.SetFromIcon( ChapterIcons[EChapterIcon.CI_Gold] );
						break;
					}
				}
			}
		}

		WantSelection = continueMission;
	}
}

function string FormatDayLabel(int dayOffset)
{
	local string s;

	if (dayOffset == 0)
	{
		s = strDayFormatDDay;
	}
	else
	{
		s = strDayFormatDay;

		if (dayOffset > 0)
			ReplaceText(s, "<DAYOFS>", "+"$dayOffset);
		else
			ReplaceText(s, "<DAYOFS>", String(dayOffset));
	}

	return s;
}

// X scales
// 27=0.0421875
// 31=0.0484375
// 54=0.084375
// 29=0.0453125

// Y scales
// 12=0.015
// 17=0.2125
// 380=0.791667

// 80 pixels high
defaultproperties
{
	bNonInteractive=false
	bCycleUnplayedChapters=false

	WinLeft=0
	WinTop=0.59
	WinWidth=1
	WinHeight=0.166667

	HighlightedSegment=-1

	WantSelection=-1
// =======================================================================================================================================================
// Icon and class templates
// =======================================================================================================================================================
	// timeline bar segments ------------------------------------------------------------------------------
	SegmentColorNormal=(R=255,G=255,B=255,A=64)
	SegmentColorHi=(R=255,G=255,B=255,A=255)

	// timeline day labels ------------------------------------------------------------------------------
	Begin Object Class=GUILabel Name=clblDayLabel
		StyleName="TextLabel"
		TextAlign=TXTA_Center
		DrawMenuState=2
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		WinWidth=0
		WinHeight=0
		WinLeft=0
		WinTop=0
	End Object


	// chapter icons ------------------------------------------------------------------------------
	Begin Object Class=GUIImage Name=cChapterIcon
		ImageStyle=ISTY_Scaled
		WinLeft=0
		WinTop=0
		WinHeight=0
		WinWidth=0
		bBoundToParent=true
		bScaleToParent=true
	End Object
	ChapterIcons(0)=(Icon=Material't_interface_mb.hud.chapters_comp',U=0,V=166,UL=29,VL=17,DrawColor=(R=255,G=255,B=255,A=255))
	ChapterIcons(1)=(Icon=Material't_interface_mb.hud.chapters_comp',U=0,V=183,UL=29,VL=17,DrawColor=(R=255,G=255,B=255,A=255))
	ChapterIcons(2)=(Icon=Material't_interface_mb.hud.chapters_comp',U=0,V=200,UL=29,VL=17,DrawColor=(R=255,G=255,B=255,A=255))
	ChapterIcons(3)=(Icon=Material't_interface_mb.hud.chapters_comp',U=0,V=217,UL=29,VL=17,DrawColor=(R=255,G=255,B=255,A=255))
	ChapterIcons(4)=(Icon=Material't_interface_mb.hud.chapters_comp',U=0,V=234,UL=29,VL=17,DrawColor=(R=255,G=255,B=255,A=255))
	ChapterIcons(5)=(Icon=Material't_interface_mb.hud.chapters_comp',U=29,V=183,UL=29,VL=17,DrawColor=(R=255,G=255,B=255,A=255))
	ChapterIcons(6)=(Icon=Material't_interface_mb.hud.chapters_comp',U=29,V=166,UL=29,VL=17,DrawColor=(R=255,G=255,B=255,A=255))

	// selection marker ------------------------------------------------------------------------------
	SelectionIcon=(Icon=Material't_interface_mb.hud.chapters_comp',U=324,V=57,UL=37,VL=56,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.5,PivotV=0.0)
	stySelectionLabelName="MenuOptionLabel"

	// background ------------------------------------------------------------------------------
	Begin Object Class=GUIImage Name=cimgBackground
		ImageStyle=ISTY_Scaled
		WinLeft=0
		WinTop=0
		WinHeight=0
		WinWidth=0
		bBoundToParent=true
		bScaleToParent=true
		RenderWeight=0.05
	End Object
	BackgroundIcon(0)=(Icon=Material't_interface_mb.hud.chapters_comp',U=0,V=0,UL=37,VL=45,DrawColor=(R=13,G=5,B=8,A=200))
	BackgroundIcon(1)=(Icon=Material't_interface_mb.hud.chapters_comp',U=37,V=0,UL=438,VL=45,DrawColor=(R=13,G=5,B=8,A=200))
	BackgroundIcon(2)=(Icon=Material't_interface_mb.hud.chapters_comp',U=475,V=0,UL=37,VL=45,DrawColor=(R=13,G=5,B=8,A=200))

	imgBackground(0)=cimgBackground
	imgBackground(1)=cimgBackground
	imgBackground(2)=cimgBackground
	imgBackgroundPositions(0)=(fL=0.0375,fT=0.4375,fW=0.0578125,fH=0.5625)
	imgBackgroundPositions(1)=(fL=0.0953125,fT=0.4375,fW=0.809375,fH=0.5625)
	imgBackgroundPositions(2)=(fL=0.9046875,fT=0.4375,fW=0.0578125,fH=0.5625)

	bAcceptsInput=true
	bNeverFocus=true
	bHandleMouseRelease=true

	strDayFormatDDay="D-DAY"
	strDayFormatDay="<DAYOFS>"
	CI_Padding=4
	Bar_Spacing=12
}
