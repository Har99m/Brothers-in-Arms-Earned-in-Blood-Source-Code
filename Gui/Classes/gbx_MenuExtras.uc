class gbx_MenuExtras extends gbx_ScreenTimeline
	config(Extras);

const EAT_Count = 5;
enum eExtraAssetType
{
	EAT_None,
	EAT_Picture,
	EAT_Video,
	EAT_Feature,
	EAT_Misc,
};

enum eExtraUnlockType
{
	EUT_Normal,
	EUT_Unlocked,
};

struct ExtraItem_s
{
	var	eExtraAssetType			AType;
	var eExtraUnlockType		UType;
	var string					Desc;
	var string					Asset;
};

var automated GUILabel						staticBackground;
var automated GUILabel						lblChapterName;

var automated GUILabel						lblExtraInfoText1[4];
var automated GUILabel						lblExtraInfoText2[4];
var GUIFRect								ExtraInfoLabelPositions1[4];
var GUIFRect								ExtraInfoLabelPositions2[4];
var Canvas.CanvasIcon						UnlockedIcon;
var Canvas.CanvasIcon						CheatIcon;
var Canvas.CanvasIcon						BookendIcon;
var config ExtraItem_s						ExtraList[80];
var int										CurrentSelectedExtra;

var localized string						StringCompletePrompt[4];
var localized string						StringUseMessages[EAT_Count];
var localized string						StringUseCaptions[EAT_Count];

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i;
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = OnChooseExtra;

	for (i=0; i<4; i++)
	{
		if (lblExtraInfoText1[i] != None)
		{
			lblExtraInfoText1[i].SetWinDims(ExtraInfoLabelPositions1[i]);
			lblExtraInfoText2[i].SetWinDims(ExtraInfoLabelPositions2[i]);

			if (!Controller.bIsConsole)
			{
				lblExtraInfoText1[i].bAcceptsInput = true;
				lblExtraInfoText1[i].OnClick = ExtraItemClick;
				lblExtraInfoText1[i].OnDblClick = ExtraItemDblClick;
				lblExtraInfoText2[i].bAcceptsInput = true;
				lblExtraInfoText2[i].OnClick = ExtraItemClick;
				lblExtraInfoText2[i].OnDblClick = ExtraItemDblClick;
			}
		}
	}
}

function ScreenOnOpen()
{
	local bool bAlreadyOpen;

	bAlreadyOpen = bOpened;
	Super.ScreenOnOpen();

	if (!bAlreadyOpen)
	{
		Timeline.SelectFirstChapter();
	}
}

function int FindExtra(GUIComponent item)
{
	local int i, result;

	result = -1;
	for (i=0; i<4; i++)
	{
		if ((lblExtraInfoText1[i] == item) || (lblExtraInfoText2[i] == item))
		{
			result = i;
			break;
		}
	}

	return result;
}

function bool ExtraItemClick(GUIComponent Sender)
{
	local int i;

	if (Controller.bIsConsole)
		return false;

	i = FindExtra(Sender);
	if (i != -1)
	{
		SelectExtra(i);
	}

	return true;
}

function bool ExtraItemDblClick(GUIComponent Sender)
{
	local int i;

	if (Controller.bIsConsole)
		return false;

	i = FindExtra(Sender);
	if (i != -1)
	{
		SelectExtra(i);
		if (GotMedal(CurrentSelectedExtra))
		{
			OnChooseExtra();
		}
	}

	return true;
}

//
// RSC: load the caption from a variable
//
static function string LoadDescription( string keyString )
{
	local string s;
	if( keyString == "" )
		return "";

	s = Localize( "Descriptions", keyString, "Extras" );
	//s = GetConfigString( keyString, "Descriptions", "Extras" );
	if( s == "" )
		s = "<" @ keyString @ ">";

	return s;
}

//
// RSC: added to parse description entry in extras menu
//
static function string ParseDescEntry( string strIn )
{
	local string strOut;

	if( ParseCommand( strIn, "TEXT=" ) ) {
		strOut = LoadDescription( strIn );
		return strOut;
	}

	return strIn;	// just return the string we were given if the TEXT= keystring was not in it.
}

function SetExtraLabelCaptions()
{
	local int i, index;
	local string S;
	local string desc;

	for (i=0; i<4; i++)
	{
		index = GetExtraListIndex(i);
//		if (!((ExtraList[index].AType == EAT_None) || ((i == 3) && !bAuthenticUnlocked)))
		if (ExtraList[index].AType != EAT_None)
		{
			if (GotMedal(i) || (ExtraList[index].UType == EUT_Unlocked))
			{
				desc = ParseDescEntry( ExtraList[index].Desc );
				
				lblExtraInfoText1[i].SetCaption( desc );
				lblExtraInfoText2[i].SetCaption( StringUseMessages[ ExtraList[index].AType ] );
			}
			else
			{
				desc = ParseDescEntry( ExtraList[index].Desc );
				
				lblExtraInfoText1[i].SetCaption( desc );
				lblExtraInfoText2[i].SetCaption( StringCompletePrompt[i] );

				if (CurrentSelection == Timeline.TimeLineChapters.Length-1)
					S = StringBiA;
				else
					S = PlayerOwner().Level.MissionManager.GetMissionTitle(CurrentSelection);

				ReplaceText(lblExtraInfoText2[i].Caption, "<LEVEL>", MakeQuotedString(S));
			}
		}
	}
}

function ChapterListOnChange(GUIComponent Sender)
{
	local int i, index;

	Super.ChapterListOnChange(Sender);
	lblChapterName.SetCaption(PlayerOwner().Level.MissionManager.GetMissionTitle(CurrentSelection));


	for (i=0; i<4; i++)
	{
		index = GetExtraListIndex(i);
		if (ExtraList[index].AType == EAT_None)
		{
			// hide if this extra isn't assigned or if this is authentic but authentic is not unlocked
			lblExtraInfoText1[i].Hide();
			lblExtraInfoText2[i].Hide();
		}
		else
		{
			lblExtraInfoText1[i].Show();
			lblExtraInfoText2[i].Show();
		}
	}

	if ((CurrentSelectedExtra == -1) || !lblExtraInfoText1[CurrentSelectedExtra].bVisible)
	{
		CurrentSelectedExtra = -1;
		for (i=0; i<4; i++)
		{
			if (lblExtraInfoText1[i].bVisible)
			{
				SelectExtra(i);
				break;
			}
		}

		if (CurrentSelectedExtra == -1)
			SelectExtra(-1);
	}
	else
	{
		SelectExtra(CurrentSelectedExtra);
	}
}

function bool ScreenOnDrawPre(Canvas C)
{
	local float sX, sY, X;

	C.DrawColor = Controller.BackgroundBoxColor;
	staticBackground.DrawComponentBackground(C);

	C.DrawColor = Controller.RedLineColor;

	X = staticBackground.ActualLeft();
	if (CurrentSelectedExtra == -1)
	{
		// horizontal span
		class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, C, X, staticBackground.ActualTop(), C.ClipX - X + 10);

		// vertical
		DrawBackground(C, X, staticBackground.ActualTop(), 5*Controller.CanvasScaleY, staticBackground.ActualHeight());
	}
	else
	{
		// horizontal span
		if (CurrentSelectedExtra == 3)
		{
			Timeline.GetSelectionCursorPos(sX, sY);
		}
		else
		{
			sY = VerticalOffset(MedalIconPositions[CurrentSelectedExtra].fT + MedalIconPositions[CurrentSelectedExtra].fH);
		}


		class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, C, X, sY, C.ClipX - X + 10);

		// vertical
		DrawBackground(C, X, sY, 5*Controller.CanvasScaleY, staticBackground.ActualHeight() - (sY - staticBackground.ActualTop()));
	}

	if (CurrentSelectedExtra != 3)
	{
		Timeline.GetSelectionCursorPos(sX, sY);

		class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, C, X, sY + 3*Controller.CanvasScaleY, sX + 3*Controller.CanvasAspectScale - X);
	}

	return Super.ScreenOnDrawPre(C);	// still do the other stuff
}

function byte GetItemDrawAlpha(int index)
{
	if (index == CurrentSelectedExtra)
		return 0;
	else
		return 60;
}

function Canvas.CanvasIcon GetMedalIcon(int medalIndex, int extraIndex)
{
	if (ExtraList[extraIndex].UType == EUT_Unlocked)
	{
		return UnlockedIcon;
	}
	else if (GotMedal(medalIndex))
	{
		if (ExtraList[extraIndex].AType == EAT_Feature)
			return CheatIcon;
		else if (PlayerOwner().Level.MissionManager.GetMissionStyle(CurrentSelection) == ECIS_Film)
			return BookendIcon;
		else
			return MedalIcons[medalIndex];
	}
	
	return nilIcon;
}

function bool ScreenOnDraw(Canvas C)
{
	local bool bResult;
	local int index;
	local byte alpha;
	bResult = Super.ScreenOnDraw(C);	// still do the other stuff

	index = GetExtraListIndex(0);
	alpha = GetItemDrawAlpha(0);
	if (ExtraList[index].AType != EAT_None)
	{
		DrawMedalIcons(C, MedalIconPositions[0], GetMedalIcon(0,index), MedalBracketIcons[0], alpha);
	}

	index = GetExtraListIndex(1);
	alpha = GetItemDrawAlpha(1);
	if (ExtraList[index].AType != EAT_None)
	{
		DrawMedalIcons(C, MedalIconPositions[1], GetMedalIcon(1,index), MedalBracketIcons[0], alpha);
	}

	index = GetExtraListIndex(2);
	alpha = GetItemDrawAlpha(2);
	if (ExtraList[index].AType != EAT_None)
	{
		DrawMedalIcons(C, MedalIconPositions[2], GetMedalIcon(2,index), MedalBracketIcons[0], alpha);
	}

	index = GetExtraListIndex(3);
	alpha = GetItemDrawAlpha(3);
	if (ExtraList[index].AType != EAT_None)
	{
		DrawMedalIcons(C, MedalIconPositions[3], GetMedalIcon(3,index), MedalBracketIcons[0], alpha);
	}

	return bResult;
}

function int GetExtraListIndex(int selectedExtraIndex)
{
	return selectedExtraIndex + CurrentSelection * 4;
}

function SelectExtra(int newExtra)
{
	local int i;

	CurrentSelectedExtra = newExtra;

	for (i=0; i<4; i++)
	{
		if (lblExtraInfoText1[i] != None)
		{
			if (i == CurrentSelectedExtra)
			{
				lblExtraInfoText1[i].DrawMenuState = eMenuState.MSAT_Focused;
				lblExtraInfoText2[i].DrawMenuState = eMenuState.MSAT_Focused;
			}
			else
			{
				lblExtraInfoText1[i].DrawMenuState = eMenuState.MSAT_Blurry;
				lblExtraInfoText2[i].DrawMenuState = eMenuState.MSAT_Blurry;
			}
		}
	}

	SetExtraLabelCaptions();

	if (CurrentSelectedExtra != -1)
	{
		i = GetExtraListIndex(CurrentSelectedExtra);

		if (GotMedal(CurrentSelectedExtra) || (ExtraList[i].UType == EUT_Unlocked))
			SetupAButton(StringUseCaptions[ ExtraList[i].AType ]);
		else
			SetupAButton();
	}
	else
	{
		SetupAButton();
	}
}

function PrevExtra()
{
	local int i;

	i = CurrentSelectedExtra - 1;
	while(i != CurrentSelectedExtra)
	{
		if (i < 0)
			i = 3;

		if (lblExtraInfoText1[i].bVisible)
		{
			if (i != CurrentSelectedExtra)
			{
				Controller.PlayClickSound(EClickSound.CS_Change);
				SelectExtra(i);
			}
			break;
		}
		i--;
	}
}

function NextExtra()
{
	local int i;

	i = CurrentSelectedExtra + 1;
	while(i != CurrentSelectedExtra)
	{
		if (i >= 4)
			i = 0;

		if (lblExtraInfoText1[i].bVisible)
		{
			if (i != CurrentSelectedExtra)
			{
				Controller.PlayClickSound(EClickSound.CS_Change);
				SelectExtra(i);
			}
			break;
		}
		i++;
	}
}

function bool ScreenXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if (CurrentSelectedExtra != -1)
	{
		switch(iCode)
		{
		case XC_PadUp:
			PrevExtra();
			return true;
			break;

		case XC_PadDown:
			NextExtra();
			return true;
			break;
		}	
	}

	return Super.ScreenXControllerEvent(Id, iCode);
}

function bool ScreenKeyEvent(out byte Key,out byte State,float delta)
{
	if (CurrentSelectedExtra != -1)
	{
		// 38=up
		// 40=down
		switch(Key)
		{
		case 38:
			if (State == 1)
				PrevExtra();
			return true;
			break;

		case 40:
			if (State == 1)
				NextExtra();
			return true;
			break;
		}
	}

	return Super.ScreenKeyEvent(Key, State, delta);
}

function OnChooseExtra()
{
	local int index;
	index = GetExtraListIndex(CurrentSelectedExtra);
	if (ExtraList[index].Asset != "")
	{
		switch (ExtraList[index].AType)
		{
		case eExtraAssetType.EAT_Picture:
			Controller.PlayClickSound(EClickSound.CS_Click);
			Controller.OpenMenu("GUI.gbx_ExtrasDisplayPicture",ExtraList[index].Asset);
			break;
		case eExtraAssetType.EAT_Video:
			Controller.PlayClickSound(EClickSound.CS_Click);
			Controller.OpenMenu("GUI.gbx_ExtrasDisplayVideo",ExtraList[index].Asset);
			break;
		}
	}
}

static function bool HasExtra(int chapterIndex, int medal)
{
	if ((chapterIndex < 0) || (medal < 0) || (medal >= MEDAL_Count-1))
		return false;

	medal = chapterIndex*4 + medal;
	return (default.ExtraList[medal].AType != EAT_None) && (default.ExtraList[medal].UType != EUT_Unlocked) && (default.ExtraList[medal].Asset != "");
}

static function string GetExtraDesc(int chapterIndex, int medal)
{
	if (!HasExtra(chapterIndex, medal))
		return "";

	medal = chapterIndex*4 + medal;
	return ParseDescEntry( default.ExtraList[medal].Desc );
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_ExtrasDisplayVideo");
	C.PreloadMenu("GUI.gbx_ExtrasDisplayPicture");
}

defaultproperties
{
	ScreenTitle="Extras"

	CurrentSelectedExtra=-1
	UnlockedIcon=(Icon=Material't_interface_mb.hud.chapters_comp',U=361,V=166,UL=63,VL=89,DrawColor=(R=255,G=255,B=255,A=255))
	BookendIcon=(Icon=Material't_interface_mb.hud.chapters_comp',U=303,V=175,UL=57,VL=80,DrawColor=(R=255,G=255,B=255,A=255))
	CheatIcon=(Icon=Material't_interface_mb.hud.chapters_comp',U=426,V=166,UL=63,VL=89,DrawColor=(R=255,G=255,B=255,A=255))

	Begin Object Class=gbx_GameTimeline Name=cgametimeline
		bNonInteractive=false
		bCycleUnplayedChapters=true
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

	// chapter name
	Begin Object Class=GUILabel Name=clblChapter
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Left
		bAcceptsInput=false
		bTabStop=false
		bDrawToFit=true
		WinWidth=0.7775
		WinHeight=0.0475
		WinLeft=0.04375
		WinTop=0.16
	End Object
	lblChapterName=clblChapter

	// extra info text
	Begin Object Class=GUILabel Name=clblExtraInfo
		StyleName="TextLabel"
		DrawMenuState=1
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Center
		bMultiline=false
		bAcceptsInput=false
		bTabStop=false
		bForceCaps=false
		bDrawToFit=true
		WinWidth=0
		WinHeight=0
		WinLeft=0
		WinTop=0
	End Object
	lblExtraInfoText1(0)=clblExtraInfo
	lblExtraInfoText1(1)=clblExtraInfo
	lblExtraInfoText1(2)=clblExtraInfo
	lblExtraInfoText1(3)=clblExtraInfo
	lblExtraInfoText2(0)=clblExtraInfo
	lblExtraInfoText2(1)=clblExtraInfo
	lblExtraInfoText2(2)=clblExtraInfo
	lblExtraInfoText2(3)=clblExtraInfo

	ExtraInfoLabelPositions1(0)=(fL=0.085,fT=0.22,fW=0.855,fH=0.04125)
	ExtraInfoLabelPositions1(1)=(fL=0.085,fT=0.3125,fW=0.855,fH=0.04125)
	ExtraInfoLabelPositions1(2)=(fL=0.085,fT=0.405,fW=0.855,fH=0.04125)
	ExtraInfoLabelPositions1(3)=(fL=0.085,fT=0.4975,fW=0.855,fH=0.04125)

	ExtraInfoLabelPositions2(0)=(fL=0.085,fT=0.26125,fW=0.855,fH=0.04125)
	ExtraInfoLabelPositions2(1)=(fL=0.085,fT=0.35375,fW=0.855,fH=0.04125)
	ExtraInfoLabelPositions2(2)=(fL=0.085,fT=0.44625,fW=0.855,fH=0.04125)
	ExtraInfoLabelPositions2(3)=(fL=0.085,fT=0.53875,fW=0.855,fH=0.04125)
	
	MedalIconPositions(0)=(fL=0.05,fT=0.22,fW=0.034375,fH=0.0825)
	MedalIconPositions(1)=(fL=0.05,fT=0.3125,fW=0.034375,fH=0.0825)
	MedalIconPositions(2)=(fL=0.05,fT=0.405,fW=0.034375,fH=0.0825)
	MedalIconPositions(3)=(fL=0.05,fT=0.4975,fW=0.034375,fH=0.08)

	StringCompletePrompt(0)="Complete <LEVEL> on Easy"
	StringCompletePrompt(1)="Complete <LEVEL> on Normal"
	StringCompletePrompt(2)="Complete <LEVEL> on Difficult"
	StringCompletePrompt(3)="Complete <LEVEL> on Authentic"

	StringUseMessages(0)=""
	StringUseMessages(1)="Select to view this image set."
	StringUseMessages(2)="Select to play this video clip."
	StringUseMessages(3)="Activate from in-game Cheats Menu."
	StringUseMessages(4)=""

	StringUseCaptions(0)=""
	StringUseCaptions(1)="View Images"
	StringUseCaptions(2)="Play Video"
	StringUseCaptions(3)=""
	StringUseCaptions(4)=""
//	ExtraList(0)=(AType=EAT_None,Desc="",Asset="")
}
