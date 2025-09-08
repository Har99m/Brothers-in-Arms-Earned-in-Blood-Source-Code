class gbx_ScreenTimeline extends gbx_ScreenABXY;

var automated gbx_GameTimeline				Timeline;

var int										CurrentSelection;
var byte									CurrentMedals[80];
var bool									bAuthenticUnlocked;
var bool									bOpened;

	// medals ------------------------------------------------------------------------------
const MEDAL_Count = 5;
var localized string						MedalNames[MEDAL_Count];
var GUIFRect								MedalIconPositions[MEDAL_Count];
var Canvas.CanvasIcon						MedalIcons[MEDAL_Count];
var Canvas.CanvasIcon						MedalBracketIcons[2];
var Canvas.CanvasIcon						nilIcon;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnClose = ScreenOnClose;
	OnOpen = ScreenOnOpen;
	OnKeyEvent = ScreenKeyEvent;
	OnXControllerEvent = ScreenXControllerEvent;

}

function ScreenOnClose(optional Bool bCancelled)
{
	Timeline.OnChange = None;
	Timeline.SetProfile(None);
	bOpened = false;
}

function ScreenOnOpen()
{
	local int i, c, ch;
	local GameProfile gProfile;

	if (!bOpened)
	{
		Timeline.OnChange = ChapterListOnChange;

		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PlayerOwner().Level );

		bAuthenticUnlocked = gProfile.IsAuthenticUnlocked();
		Timeline.SetProfile(gProfile);

		// get the medals
		c = 0;
		for (ch=0; ch<Timeline.TimeLineChapters.Length; ch++)
		{
			for (i=EDifficulty.DIFF_Easy; i<=EDifficulty.DIFF_Authentic; i++)
			{
				if ((gProfile != None) && gProfile.CompletedMissionDifficulty(ch, EDifficulty(i)))
				{
					// the last chapter represents completing the entire game on that difficulty
					if ((ch != (Timeline.TimeLineChapters.Length-1)) || (gProfile.CompletedDifficulty(EDifficulty(i)) == (Timeline.TimeLineChapters.Length)))
						CurrentMedals[c] = 1;
					else
						CurrentMedals[c] = 0;
				}
				else
					CurrentMedals[c] = 0;

				c++;
			}
		}

		class'GameProfile'.Static.UnloadProfile( PlayerOwner().Level, gProfile );

		bOpened = true;
	}
}

function ChapterListOnChange(GUIComponent Sender)
{
	CurrentSelection = Timeline.TimelineSelection;
}

function bool ScreenXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if (Timeline.OnXControllerEvent(Id, iCode))
		return true;

	return Super.SAB_OnXControllerEvent(Id, iCode);
}

function bool ScreenKeyEvent(out byte Key,out byte State,float delta)
{
	if (Timeline.OnKeyEvent(Key, State, delta))
		return true;


	return Super.SAB_KeyEvent(Key, State, delta);
}

static function StaticDrawMedalIcons(Canvas C, GUIComponent me, GUIFRect rect, Canvas.CanvasIcon medal, Canvas.CanvasIcon back, optional byte backAlpha)
{
	C.Style = EMenuRenderStyle.MSTY_Alpha;

	if (back.Icon != None)
	{
		C.DrawColor = back.DrawColor;
		if (backAlpha != 0)
			C.DrawColor.A = backAlpha;

		C.SetPos(me.HorizontalOffset(rect.fL), me.VerticalOffset(rect.fT));
		C.DrawTile(back.Icon, rect.fW*me.ActualWidth(), rect.fH*me.ActualHeight(),
					back.U, back.V, back.UL, back.VL );
	}

	if (medal.Icon != None)
	{
		C.DrawColor = medal.DrawColor;
		C.SetPos(me.HorizontalOffset(rect.fL), me.VerticalOffset(rect.fT));
		C.DrawTile(medal.Icon, rect.fW*me.ActualWidth(), rect.fH*me.ActualHeight(),
					medal.U, medal.V, medal.UL, medal.VL );
	}
}

function DrawMedalIcons(Canvas C, GUIFRect rect, Canvas.CanvasIcon medal, Canvas.CanvasIcon back, optional byte backAlpha)
{
	StaticDrawMedalIcons(C, self, rect, medal, back, backAlpha);
}

function bool GotMedal(int medalIndex)
{
	return CurrentMedals[CurrentSelection*4 + medalIndex] != 0;
}

function bool IsChapterEnabled(int index)
{ 
	return PlayerOwner().Level.MissionManager.MissionEnabled(CurrentSelection); 
}

defaultproperties
{
	ScreenTitle="Extras"

	MedalIcons(0)=(Icon=Material't_interface_mb.hud.chapters_comp',U=63,V=57,UL=63,VL=109,DrawColor=(R=255,G=255,B=255,A=255))
	MedalIcons(1)=(Icon=Material't_interface_mb.hud.chapters_comp',U=127,V=57,UL=63,VL=109,DrawColor=(R=255,G=255,B=255,A=255))
	MedalIcons(2)=(Icon=Material't_interface_mb.hud.chapters_comp',U=189,V=57,UL=63,VL=109,DrawColor=(R=255,G=255,B=255,A=255))
	MedalIcons(3)=(Icon=Material't_interface_mb.hud.chapters_comp',U=0,V=57,UL=63,VL=109,DrawColor=(R=255,G=255,B=255,A=255))
	MedalIcons(4)=(Icon=Material't_interface_mb.hud.chapters_comp',U=252,V=57,UL=72,VL=109,DrawColor=(R=255,G=255,B=255,A=255))

	MedalNames(0)="WW2 Service Medal"
	MedalNames(1)="Bronze Star"
	MedalNames(2)="Silver Star"
	MedalNames(3)="Distinguished Service Cross"
	MedalNames(4)="Medal of Honor"

	MedalBracketIcons(0)=(Icon=Material't_interface_mb.hud.chapters_comp',U=361,V=57,UL=66,VL=109,DrawColor=(R=255,G=255,B=255,A=200))
	MedalBracketIcons(1)=(Icon=Material't_interface_mb.hud.chapters_comp',U=427,V=57,UL=75,VL=109,DrawColor=(R=255,G=255,B=255,A=200))
}
