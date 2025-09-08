class gbx_SkirmishGameOver extends gbx_MPBase
	abstract;

var() Automated array<moLabel>				lblObjComplete;

var GameReplicationInfo						GRI;
var PlayerReplicationInfo					Players[2];		// 0 = server, 1 = client
var WargameSkirmish.ESkirmishGameType		SkirmishGameType;
var bool									bSavedPlayerScores;
var float									LayoutOffset;
var gbxMPMissionList.EMissionGameType		GameType;

var GUIFRect								MedalIconPosition;
var Canvas.CanvasIcon						MedalUS;
var Canvas.CanvasIcon						MedalDE;

var localized string						ScreenHeader;
var localized string						StringWavesComplete;
var localized string						StringEnemiesDefeated;
var localized string						StringTimeRemaining;
var localized string						StringParTime;
var localized string						StringBestTime;
var localized string						StringObjectiveComplete;
var localized string						StringObjectiveFailed;
var localized string						StringTourComplete;
var localized string						StringMissionAborted;
var localized string						StrSavingScore;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i;

	InitExecution();

	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = OnAButton;
	OnBButtonEvent = OnBButton;
	OnXButtonEvent = OnXButton;

	Controller.LoadPlayerControllerBindings();

	GRI = MyController.ViewportOwner.Actor.GameReplicationInfo;
	SkirmishGameType = ESkirmishGameType(GRI.Skirmish_Mode);
	GUILog("gbx_SkirmishGameOver::SkirmishGameType=" $SkirmishGameType);

	BuildPlayerList();

	lblProfileName[0].bUseTextColorForStyle = true;
	lblProfileName[1].bUseTextColorForStyle = true;

	for (i=0; i<lblObjComplete.Length; i++)
	{
		lblObjComplete[i].MyLabel.bTransparent = true;
		lblObjComplete[i].MyLabel2.bTransparent = true;
		lblObjComplete[i].Hide();
	}

	GameType = class'Gameplay.gbxMPMissionList'.static.GetGameType( class'Gameplay.gbxMPMissionList'.static.FindMapIndex(PlayerOwner().Level.GetLevelFileName()) );

	EnableChat(GRI.MaxPlayers > 1);
	SetupAButton();
	SetupXButton();
	GotoState('WaitingForScores');
}

function BuildPlayerList();

event Free()
{
	// unfade
// GBX:PAD: The skirmish end game fade is a "potential" TCR violation, so lets remove it and not take the chance.
//	PlayerOwner().Level.m_bFadeScreen = 2;
//	PlayerOwner().Level.m_flStartFadeTime = PlayerOwner().Level.TimeSeconds;
//	PlayerOwner().Level.m_flFadeTime = 2.0;
//	PlayerOwner().MyHUD.SetPersistantFadeOverride( true );
	
	Super.Free();
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);
}

function Timer()
{
	Super.Timer();

	SetupPlayerNames();
}

function OnAButton();
function OnXButton();
function OnBButton()
{
	Controller.PlayClickSound(EClickSound.CS_Back);
	Controller.OpenMenu(class'GameEngine'.default.PopupMPMenuClass, "NOCLOSEALL");
}

function SetScreenCaption()
{
	local string S;

	S = ScreenHeader;
	ReplaceText(S, "<MODE>", class'gbx_SkirmishLobby'.default.StringListModes[SkirmishGameType]);
	lblScreenTitle.SetCaption(S);
}

function bool Work_SavePlayerScores() {return false;}

function SavePlayerScores()
{
	local gbx_ScreenExtendedWork dlg;
	GUILog("SavePlayerScores");

	dlg = LaunchWorkDialog(Controller, StrSavingScore,, 3.0);
	dlg.DoWork = Work_SavePlayerScores;

	bSavedPlayerScores = true;
}

function bool NeedSavePlayerScores()
{
	return !bSavedPlayerScores && (GRI.FinalScore != -1);// && DidPlayersWin();
}

function SkirmishSaveMapStats(string profileName, int nMaxWaves, float flBestTime)
{
	local GameProfile gProfile;
	local bool bSave;

	if (profileName != "")
	{
		gProfile = class'GameProfile'.Static.LoadGameProfile( PlayerOwner().Level, profileName );
		if (gProfile != None)
		{
			if (SkirmishGameType == 0)	// objective
				bSave = gProfile.SkirmishSetCompleted(PlayerOwner().Level, GRI.Skirmish_Skill+1);
			else
				bSave = gProfile.SkirmishSaveMapStats(PlayerOwner().Level, nMaxWaves, flBestTime, GRI.Skirmish_Skill);

			GUILog("SkirmishSaveMapStats" @PlayerOwner().Level.GetLevelFileName() @profileName @nMaxWaves @flBestTime @bSave);
			class'GameProfile'.Static.UnloadProfile( PlayerOwner().Level, gProfile, bSave );
		}
	}
}

function bool SkirmishGetMapStats(string profileName, out int nMaxWaves, out float flBestTime)
{
	local Manifest savedGameManifest;
	local Manifest.ManifestEntry mePlayer;

	if (profileName != "")
	{
		GUILog("SkirmishGetMapStats" @profileName);
		savedGameManifest = PlayerOwner().Level.SaveGameGetManifest();
		if(savedGameManifest.GetManifestEntry(mePlayer, profileName))
		{
			nMaxWaves = savedGameManifest.GetScore(mePlayer, 2, PlayerOwner().Level.GetLevelFileName(), , GRI.Skirmish_Skill);
			flBestTime = savedGameManifest.GetScore(mePlayer, 1, PlayerOwner().Level.GetLevelFileName(), , GRI.Skirmish_Skill);
			GUILog("SkirmishGetMapStats" @profileName @PlayerOwner().Level.GetLevelFileName() @nMaxWaves @GRI.Skirmish_Skill @flBestTime);
			return true;
		}
	}

	return false;
}

function SetGameOverMessage(string cap)
{
	lblObjComplete[0].SetCaption(cap);
	lblObjComplete[0].Show();
}

function SetGameOverScore(int index, string cap, string score)
{
	lblObjComplete[index].SetCaption(cap);
	lblObjComplete[index].SetText(score);
	lblObjComplete[index].Show();
}

function DoComponentLayout()
{
	LayoutControlArray(lblObjComplete, LayoutOffset, 0.0, LA_Center);
}

// =======================================================================================================================================================
// Scoring
// =======================================================================================================================================================
function string GetEnemiesDefeated()
{
	return String(GRI.TotalKills);
}

function int GetTimeScore()
{
	return GRI.FinalScore;
}

function string GetTimeRemaining()
{
	return class'ScoreBoard'.static.FormatTime( GetTimeScore() );
}

function int SetParTimeMessage(int index)
{
	local string keyBase;
	local int i;
	local string result;

	if (GRI.MaxPlayers == 1)
		keyBase = "SKR_SoloParTime";
	else
		keyBase = "SKR_ParTime";

	// get the par time for the highest skill in the file
	for (i=GRI.Skirmish_Skill; (i>= 0) && (result==""); i--)
	{
		result = class'gbxMPMissionList'.static.GetLocalizedString(PlayerOwner().Level.GetLevelFileName(), keyBase $ i+1);
	}

	// if no par time was found, look for a global par time
	if (result == "")
	{
		result = class'gbxMPMissionList'.static.GetLocalizedString(PlayerOwner().Level.GetLevelFileName(), "SKR_ParTime");
	}

	// if we found a par time, convert it to a string
	if (result != "")
	{
		result = class'ScoreBoard'.static.FormatTime( int(result) );
		SetGameOverScore(index, StringParTime, result);
		index++;
	}

	return index;
}

function int GetBestTimeRemaining() {return 0;}

function int SetBestTimeMessage(int index)
{
	local int i;
	local string result;

	i = GetBestTimeRemaining();
	if (i != 0)
	{
		result = class'ScoreBoard'.static.FormatTime( i );
		SetGameOverScore(index, StringBestTime, result);
		index++;
	}

	return index;
}

function int GetWavesScore()
{
	return GRI.FinalScore;
}

function string GetWavesDefeated()
{
	return String( GetWavesScore() );
}

function string GetToursComplete()
{
	local string result;

	result = StringTourComplete;
	ReplaceText(result, "<TOUR>", String(GRI.FinalScore));

	return result;
}

function bool DidPlayersWin()
{
	local bool result;

	switch(GRI.WinningTeam)
	{
	case 1:	// American
		result = GameType == MGT_Skirmish_US;
		break;

	case 2:	// German
		result = GameType == MGT_Skirmish_DE;
		break;
	}

	return result;
}

function string GetGameOverMessage()
{
	local string result;

	switch(GRI.WinningTeam)
	{
	case 0:
		result = StringMissionAborted;
		break;

	case 1:
	case 2:
	default:
		if (DidPlayersWin())
			result = StringObjectiveComplete;
		else
			result = StringObjectiveFailed;

		break;
	}

	return result;
}

function bool ShouldShowControllerInfo(int inPlayerIndex)
{
	return (inPlayerIndex < GRI.MaxPlayers);
}

function bool ScreenOnDraw(Canvas C)
{
	return Super.ScreenOnDraw(C);
}

function bool IsNonCustomSkill()
{
	return (GRI.Skirmish_Skill >= 0) && (GRI.Skirmish_Skill <= 3);
}

// =======================================================================================================================================================
// State management
// =======================================================================================================================================================
state WaitingForScores
{
	function BeginState()
	{
		SetScreenCaption();
		SetTimer(0.1, true);
	}
	function GotFinalScores()
	{
		switch(int(SkirmishGameType))
		{
		case 0://WargameSkirmish.ESkirmishGameType.SGT_Objective:
			GotoState('SKR_Objective');
			break;
		case 1://WargameSkirmish.ESkirmishGameType.SGT_TimeChallenge:
			GotoState('SKR_Time');
			break;
		case 2://WargameSkirmish.ESkirmishGameType.SGT_Defense:
			GotoState('SKR_Defense');
			break;
		case 3://WargameSkirmish.ESkirmishGameType.SGT_TourOfDuty:
			GotoState('SKR_ToD');
			break;
		}
	}
	function Timer()
	{
		Global.Timer();

		if (GRI.FinalScore != -1)
			GotFinalScores();
	}
	function bool NeedSavePlayerScores() {return false;}
}

state GotScores
{
	function BeginState()
	{
		if (NeedSavePlayerScores())
			SavePlayerScores();

		DoComponentLayout();
	}

	function bool NeedSavePlayerScores() {return false;}
}

state SKR_Objective extends GotScores
{
	function BeginState()
	{
		SetGameOverMessage( GetGameOverMessage() );
		Super.BeginState();
	}
	function bool NeedSavePlayerScores() {return Global.NeedSavePlayerScores() && DidPlayersWin() && IsNonCustomSkill();}
}

state SKR_Time extends GotScores
{
	function BeginState()
	{
		local int i;

		SetGameOverMessage( GetGameOverMessage() );

		i = 1;
		SetGameOverScore(i++, StringTimeRemaining, GetTimeRemaining());

		if (IsNonCustomSkill())
		{
			i = SetBestTimeMessage(i);
			i = SetParTimeMessage(i);
		}

		SetGameOverScore(i++, StringEnemiesDefeated, GetEnemiesDefeated());

		Super.BeginState();
	}
	function bool NeedSavePlayerScores() {return Global.NeedSavePlayerScores() && DidPlayersWin() && IsNonCustomSkill();}
}

state SKR_Defense extends GotScores
{
	function BeginState()
	{
		SetGameOverScore(1, StringWavesComplete, GetWavesDefeated());
		Super.BeginState();
	}
	function bool NeedSavePlayerScores() {return Global.NeedSavePlayerScores();}
}

state SKR_ToD extends GotScores
{
	function BeginState()
	{
		if (CompletedTier() && DidPlayersWin())
		{
			LayoutOffset = 0.4;
		}

		SetGameOverMessage( GetGameOverMessage() );
		Super.BeginState();
	}
	function bool NeedSavePlayerScores()
	{
		return Global.NeedSavePlayerScores() && CompletedTier() && DidPlayersWin();
	}
	function bool CompletedTier()
	{
		return (GRI.NextMapName == "");
	}
	function string GetGameOverMessage()
	{
		local string result;

		if (DidPlayersWin() && CompletedTier())
			result = GetToursComplete();
		else
			result = Global.GetGameOverMessage();

		return result;
	}
	function bool ScreenOnDraw(Canvas C)
	{
		local Canvas.CanvasIcon nilIcon;

		if (CompletedTier() && DidPlayersWin())
		{
			if (GameType == MGT_Skirmish_DE)
				class'gbx_ScreenTimeline'.static.StaticDrawMedalIcons(C, self, MedalIconPosition, MedalDE, nilIcon);
			else
				class'gbx_ScreenTimeline'.static.StaticDrawMedalIcons(C, self, MedalIconPosition, MedalUS, nilIcon);
		}

		return Global.ScreenOnDraw(C);
	}
}

defaultproperties
{
	Background=Texture'WhiteTexture'
	BackgroundColor=(R=13,G=5,B=8,A=185)
	BackgroundRStyle=MSTY_Alpha

	Begin Object Class=moLabel Name=cMissionResult
		LabelStyle="Header"
		LabelJustification=TXTA_Center
		CaptionWidth=1
		ComponentWidth=0
		WinWidth=0.6000000
		WinHeight=0.075
		WinLeft=0.200000
		WinTop=0.28000
		bHeightFromComponent=false
		bVerticalLayout=false
		bNeverFocus=true
		bTabStop=false
		bAcceptsInput=false
		CompTransparent=true
		CompStyle="Header"
	End Object
	Begin Object Class=moLabel Name=cMissionScore
		LabelStyle="LargeButton"
		LabelJustification=TXTA_Left
		CaptionWidth=0.75
		ComponentWidth=0.23
		WinWidth=0.6000000
		WinHeight=0.06
		WinLeft=0.200000
		WinTop=0.28000
		bHeightFromComponent=false
		bVerticalLayout=false
		bNeverFocus=true
		bTabStop=false
		bAcceptsInput=false
		CompTransparent=true
		CompTextAlign=TXTA_Right
		CompStyle="LargeButton"
	End Object

	lblObjComplete(0)=cMissionResult
	lblObjComplete(1)=cMissionScore
	lblObjComplete(2)=cMissionScore
	lblObjComplete(3)=cMissionScore
	lblObjComplete(4)=cMissionScore
	LayoutOffset=0.46

	MedalIconPosition=(fL=0.45,fT=0.5,fW=0.1,fH=0.24)
	MedalUS=(Icon=Material't_interface_mb.hud.chapters_comp_additional',U=3,V=3,UL=48,VL=104,DrawColor=(R=255,G=255,B=255,A=255))
	MedalDE=(Icon=Material't_interface_mb.hud.chapters_comp_additional',U=55,V=1,UL=52,VL=104,DrawColor=(R=255,G=255,B=255,A=255))

	ScreenHeader="Skirmish : <MODE>"
	StringWavesComplete="Waves Completed :"
	StringEnemiesDefeated="Enemies Defeated :"
	StringTimeRemaining="Time Remaining :"
	StringParTime="Par Time Remaining:"
	StringBestTime="Best Time Remaining:"
	StringObjectiveComplete="Objective Complete!"
	StringObjectiveFailed="Mission Failed!"
	StringTourComplete="Tour <TOUR> Complete!"
	StringMissionAborted="Mission Aborted!"
	StrSavingScore="Saving score."
}
