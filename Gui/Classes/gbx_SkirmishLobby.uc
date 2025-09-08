class gbx_SkirmishLobby extends gbx_MPBase
	Abstract;

const NUM_SKILLSETS = 3;	// mirrors value in WargameSkirmish
const TEAM_ICON_SCALE = 1.8;
const TEAM_ICON_SCALE_WAIT = 2.0;
const UNLOCKED_TOUR_COUNT = 3;

// Lame countdown management stuff
const COUNTDOWN_TIME = 5;
const COUNTDOWN_ABORTED = -1;
const COUNTDOWN_SUCCESS = -2;

var Automated moSpinListControl				TeamChooser;
var Automated GUISpinListControl			RoleChooser[2];
var Automated moSpinListControl				ModeChooser;
var Automated moSpinListControl				SkillChooser;
var Automated moSpinListControl				SkillCustomChooser[3];
var Automated moSpinListControl				MissionList;
var automated gbx_MissionDisplay			MissionDisplay;
var automated GUILabel						lblHighScores;
var array<GUIComponent>						ServerControlList;

var GUIStyles								styLinePlayerNum;

var localized string						StringCaptionMission;
var localized string						StringCaptionMissionUnknown;
var localized string						StringModeCaption;
var localized string						StringSkillCaption;
var localized string						StringSkillToDContinue;
var localized array<string>					StringCustomSkillCaption;
var localized array<string>					StringListTeams;
var localized array<string>					StringListRolesUS;
var localized array<string>					StringListRolesDE;
var localized string						StringWaitingForPlayer;
var array<string>							StringListModeId;
var localized array<string>					StringListModes;
var localized array<string>					StringListSkills;
var localized array<string>					StringListCustomSkills;
var localized array<string>					StringListCustomSkills1;
var localized string						StringHSToD;
var localized string						StringHSDefense;
var localized string						StringHSTimed;
var localized string						StringHSNone;


var Canvas.CanvasIcon						IconRole[3];	// in same order as EUnitType
var Canvas.CanvasIcon						IconUSA;
var Canvas.CanvasIcon						IconGerman;
var Canvas.CanvasIcon						IconBackUSA;
var Canvas.CanvasIcon						IconBackGerman;
var Canvas.CanvasIcon						PortraitUS[2];
var Canvas.CanvasIcon						PortraitDE[2];
var Canvas.CanvasIcon						WeaponUS[4];	// assault1,2 fire1,2
var Canvas.CanvasIcon						WeaponDE[4];
var float									fRoleTabMid;

// high score stuff
var float									fNextToggleHSTime;
var int										DisplayedPlayerHS;

var bool									bWaitLobby;		// nonfunctional, simply waiting for players to join up
var bool									bIsToDMode;		// lobby is in Tour of Duty mode
var bool									bLocalPlayersInitialized;	// the local pri/playercontroller and profile are all properly set up
var int										DefaultSkillLevel;
var int										ServerControllerId;
var int										ClientControllerId;
var GameReplicationInfo						GRI;

// use to cache data for client/server so we don't have to hammer the profile system
var Manifest								savedGameManifest;
var Manifest.ManifestEntry					meServer, meClient;

var string CountdownCaptionA, CountdownCaptionB, CountdownCaptionX, CountdownCaptionY;

var Sound CountdownProgressSound, CountdownFinishedSound;

var int skillEasy[NUM_SKILLSETS];
var int skillNormal[NUM_SKILLSETS];
var int skillHard[NUM_SKILLSETS];
var int skillAuthentic[NUM_SKILLSETS];
var int skillCustom[NUM_SKILLSETS];

var array<string>							ToDSkillLevels;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i;

	Super.InitComponent(MyController, MyOwner);

	Controller.LoadPlayerControllerBindings();
	savedGameManifest = PlayerOwner().Level.SaveGameGetManifest();

	OnOpen = LobbyOpen;
	OnClose = LobbyClose;
	OnCanClose = CanClose;
	OnXControllerEvent = LobbyOnXControllerEvent;
	OnKeyEvent = LobbyOnKeyEvent;

	OnAButtonEvent = OnAButton;
	OnBButtonEvent = OnBButton;
//	OnXButtonEvent = OnXButton;
//	OnYButtonEvent = OnYButton;

	styLinePlayerNum = Controller.GetStyle("TextLabel");

	TeamChooser.OnChange = UIOnChangeTeam;
	RoleChooser[0].OnChange = UIOnChangeRole;
	RoleChooser[1].OnChange = UIOnChangeRole;
	ModeChooser.OnChange = UIOnChangeMode;
	SkillChooser.OnChange = UIOnChangeSkill;
	SkillCustomChooser[0].OnChange = UIOnChangeSkillCustom;
	SkillCustomChooser[1].OnChange = UIOnChangeSkillCustom;
	SkillCustomChooser[2].OnChange = UIOnChangeSkillCustom;
	MissionList.OnChange = UIOnChangeMission;

	lblProfileName[0].bUseTextColorForStyle = true;
	lblProfileName[1].bUseTextColorForStyle = true;

	// Remove Tour of duty from the Demo and Preview builds
	if (Controller.bIsPreviewVersion)
	{
		TeamChooser.AddFromList(StringListTeams);
		StringListModes.Remove(3,1);
		StringListModeId.Remove(3,1);
	}
	else if (Controller.bIsDemoVersion)
	{		
		TeamChooser.Add(StringListTeams[0]);
		StringListModes.Remove(3,1);
		StringListModeId.Remove(3,1);
	}
	else
	{
		TeamChooser.AddFromList(StringListTeams);
	}
	

	ModeChooser.AddFromLists(StringListModes,StringListModeId);

	RoleChooser[0].AddFromList(StringListRolesUS);
	RoleChooser[1].AddFromList(StringListRolesUS);

	ModeChooser.SetCaption(StringModeCaption);

	SkillChooser.SetCaption(StringSkillCaption);
	SkillChooser.AddFromList(StringListSkills);

	SkillCustomChooser[0].SetCaption(StringCustomSkillCaption[0]);
	SkillCustomChooser[0].AddFromList(StringListCustomSkills);
	SkillCustomChooser[1].SetCaption(StringCustomSkillCaption[1]);
	SkillCustomChooser[1].AddFromList(StringListCustomSkills1);
	SkillCustomChooser[2].SetCaption(StringCustomSkillCaption[2]);
	SkillCustomChooser[2].AddFromList(StringListCustomSkills);


	i = 0;
	TeamChooser.TabOrder = i++;
	MissionList.TabOrder = i++;
	RoleChooser[0].TabOrder = i++;
	RoleChooser[1].TabOrder = i++;
	ModeChooser.TabOrder = i++;
	SkillChooser.TabOrder = i++;
	SkillCustomChooser[0].TabOrder = i++;
	SkillCustomChooser[1].TabOrder = i++;
	SkillCustomChooser[2].TabOrder = i++;
	hBtnA.TabOrder = i++;
	hBtnB.TabOrder = i++;
	hBtnX.TabOrder = i++;
	hBtnY.TabOrder = i++;
	editText.TabOrder = i++;

	RemapComponents();
	FocusFirst(none);

	InitExecution();

	MakeAmbientSoundHappen();
//	Controller.bDesignMode = true;

	EnableClientComponents(false);
	ServerControlList.Length = 9;
	ServerControlList[0] = TeamChooser;
	ServerControlList[1] = MissionList;
	ServerControlList[2] = RoleChooser[0];
	ServerControlList[3] = RoleChooser[1];
	ServerControlList[4] = ModeChooser;
	ServerControlList[5] = SkillChooser;
	ServerControlList[6] = SkillCustomChooser[0];
	ServerControlList[7] = SkillCustomChooser[1];
	ServerControlList[8] = SkillCustomChooser[2];
}

event Free()
{
	if (IsWaitLobby())
	{
		PlayerOwner().Level.m_bFadeScreen = 1;
		PlayerOwner().Level.m_flStartFadeTime = PlayerOwner().Level.TimeSeconds;
		PlayerOwner().Level.m_flFadeTime = 1.0;
		PlayerOwner().MyHUD.SetPersistantFadeOverride( true );
	}
	
	savedGameManifest = None;
	Super.Free();
}

event HandleParameters( string Param1, string Param2 )
{
	Super.HandleParameters(Param1, Param2);

	bWaitLobby = (Param1 ~= "WAIT");
	GUILog("Skirmish lobby bWaitLobby=" $String(bWaitLobby));

	if (bWaitLobby)
	{
		TeamChooser.Hide();
		MissionList.Hide();
		RoleChooser[0].Hide();
		RoleChooser[1].Hide();
		ModeChooser.Hide();
		SkillChooser.Hide();
		SkillCustomChooser[0].Hide();
		SkillCustomChooser[1].Hide();
		SkillCustomChooser[2].Hide();
		MissionDisplay.SetLeft(0.09);
		lblHighScores.SetLeft(0.09);
	}
}

function EnableServerComponents(bool bEnable)
{
	TeamChooser.EnableControl(bEnable);
	RoleChooser[0].EnableControl(bEnable);
	RoleChooser[1].EnableControl(bEnable);
	ModeChooser.EnableControl(bEnable);
	SkillChooser.EnableControl(bEnable);
	EnableCustomSkills(bEnable && !bIsToDMode && (SkillChooser.GetIndex() == 4));
	MissionList.EnableControl(bEnable && !bIsToDMode);
}

function EnableClientComponents(bool bEnable)
{
}

function EnableCustomSkills(bool bEnable)
{
	SkillCustomChooser[0].EnableControl(bEnable);
	SkillCustomChooser[1].EnableControl(bEnable);
	SkillCustomChooser[2].EnableControl(bEnable);
}

function bool EnableToDMode(bool bEnable)
{
	local string S;
	local bool result;
	local int i;

	result = bEnable != bIsToDMode;
	bIsToDMode = bEnable;

	if (result)
	{
		SkillCustomChooser[0].SetVisibility(!bIsToDMode);
		SkillCustomChooser[1].SetVisibility(!bIsToDMode);
		SkillCustomChooser[2].SetVisibility(!bIsToDMode);

		SkillChooser.Clear();
		if (bEnable)
		{
			// add 3 always-enabled entries
			for (i=0; i<UNLOCKED_TOUR_COUNT; i++)
			{
				S = StringSkillToDContinue;
				ReplaceText(S, "<TOUR>", String(i+1));

				SkillChooser.Add(S,,String(i+1));
			}

			// add higher levels from players
			for (i=0; i<ToDSkillLevels.Length; i++)
			{
				S = StringSkillToDContinue;
				ReplaceText(S, "<TOUR>", ToDSkillLevels[i]);

				SkillChooser.Add(S,,ToDSkillLevels[i]);
			}
		}
		else
		{
			SkillChooser.AddFromList(StringListSkills);
		}
	}

	return result;
}

function EnableDefenseMode(bool bEnable)
{
	//Log( " gbx_SkirmishLobby::EnableDefenseMode() bEnable="$bEnable, 'MP' );
	SkillChooser.SetVisibility(!bEnable && !bWaitLobby);

	if (!bIsToDMode)
	{
		SkillCustomChooser[0].SetVisibility(!bEnable && !bWaitLobby);
		SkillCustomChooser[1].SetVisibility(!bEnable && !bWaitLobby);
		SkillCustomChooser[2].SetVisibility(!bEnable && !bWaitLobby);

		// If defense mode, set sLevels manually
		if ( bEnable )
		{
			SkillChooser.SetIndex(0);
		}
		else
		{
			SkillChooser.SetIndex(DefaultSkillLevel);
		}
	}
}

function string GetSelectedMissionName()
{
	return class'Gameplay.gbxMPMissionList'.Static.FindMissionName(MissionList.GetExtra(), true);
}

function PopulateMissionList(gbxMPMissionList.EMissionGameType gameType)
{
	local int i, c, t;

	MissionList.Clear();
	c = class'Gameplay.gbxMPMissionList'.Static.GetMissionCount();
	for (i=0; i<c; i++)
	{
		if (class'Gameplay.gbxMPMissionList'.Static.GetGameType(i) == gameType)
		{
			t++;
			MissionList.Add(StringCaptionMission @t,, class'Gameplay.gbxMPMissionList'.Static.GetMap(i));
		}
	}
}

function PopulateRoleList(array<string> roleList)
{
	local int index;

	// disable callbacks
	RoleChooser[0].OnChange = None;
	RoleChooser[1].OnChange = None;

	index = RoleChooser[0].GetIndex();
	RoleChooser[0].Clear();
	RoleChooser[0].AddFromList(roleList);
	RoleChooser[0].SetIndex(index);

	index = RoleChooser[1].GetIndex();
	RoleChooser[1].Clear();
	RoleChooser[1].AddFromList(roleList);
	RoleChooser[1].SetIndex(index);

	// re-enable callbacks
	RoleChooser[0].OnChange = UIOnChangeRole;
	RoleChooser[1].OnChange = UIOnChangeRole;
}

function OnMapChanged(string newMap)
{
	if (newMap == "-1")
		MissionDisplay.SetMission(-1);
	else
		MissionDisplay.SetMissionFromMissionName(newMap);

	ForceScoresUpdate();
}

function OnTeamChanged(int newTeam)
{
	if (newTeam == 0)
	{
		PopulateMissionList(MGT_Skirmish_US);
		PopulateRoleList(StringListRolesUS);
	}
	else
	{
		PopulateMissionList(MGT_Skirmish_DE);
		PopulateRoleList(StringListRolesDE);
	}
}

function OnRoleChanged(int playerIndex, int roleIndex)
{
//	GUILog(String(self) @":OnRoleChanged:" $playerIndex @roleIndex);
}

function OnGameTypeChanged(int newGameIndex)
{
	//Log( " gbx_SkirmishLobby::OnGameTypeChanged() newGameIndex="$newGameIndex, 'MP' );

	MissionDisplay.SetGameType(newGameIndex);
	EnableToDMode(newGameIndex == 3);
	EnableDefenseMode(newGameIndex == 2);

	ForceScoresUpdate();

	SetCaption(ScreenTitle @":" @ModeChooser.Get());
}

function OnSkillChanged(int newSkillIndex, int skillLevels[NUM_SKILLSETS])
{
//	GUILog(String(self) @":OnSkillchanged:" $newSkillIndex @skillLevels[0] @skillLevels[1] @skillLevels[2]);
}

function int GetMaxPlayers();
function bool IsWaitLobby() {return bWaitLobby;}
function bool LobbyHasPlayer(int playerIndex) {return false;}
function bool PlayerIsReady(int playerIndex) {return false;}
function bool LocalPlayersReady() {return false;}
function bool PlayersReady() {return PlayerIsReady(0) && ((GetMaxPlayers() == 1) || PlayerIsReady(1));}
function bool IsUSMode() {return TeamChooser.GetIndex() == 0;}

function int GetPlayerRole(int playerIndex)
{
	if (playerIndex == 0)
	{
		return RoleChooser[0].GetIndex();
	}
	else
	{
		return RoleChooser[1].GetIndex();
	}
}

function SetPlayerReady(int playerIndex, bool bReady)
{
	if (playerIndex == 0)
	{
		EnableServerComponents(!PlayerIsReady(playerIndex));
	}
	else
	{
		EnableClientComponents(!PlayerIsReady(playerIndex));
	}
}

function GetSkillLevels(int difficulty, out int skillLevels[NUM_SKILLSETS])
{
	switch(difficulty)
	{
	case 0:	// easy
		skillLevels[0] = skillEasy[0];
		skillLevels[1] = skillEasy[1];
		skillLevels[2] = skillEasy[2];
		break;

	case 1:	// normal
		skillLevels[0] = skillNormal[0];
		skillLevels[1] = skillNormal[1];
		skillLevels[2] = skillNormal[2];
		break;

	case 2:	// difficult
		skillLevels[0] = skillHard[0];
		skillLevels[1] = skillHard[1];
		skillLevels[2] = skillHard[2];
		break;

	case 3:	// authentic
		skillLevels[0] = skillAuthentic[0];
		skillLevels[1] = skillAuthentic[1];
		skillLevels[2] = skillAuthentic[2];
		break;

	case 4:	// custom
		skillLevels[0] = skillCustom[0];
		skillLevels[1] = skillCustom[1];
		skillLevels[2] = skillCustom[2];
		break;
	}
}

function bool IsDifficultyLevel(int difficulty, int skillLevels[NUM_SKILLSETS])
{
	local int sLevels[NUM_SKILLSETS];

	GetSkillLevels(difficulty, sLevels);
	return (skillLevels[0] == sLevels[0]) && (skillLevels[1] == sLevels[1]) && (skillLevels[2] == sLevels[2]);
}

function int FindDifficulty(int skillLevels[NUM_SKILLSETS])
{
	local int i;

	for (i=0; i<4; i++)
	{
		if (IsDifficultyLevel(i, skillLevels))
			return i;
	}

	return 4;
}

function GetCurrentSkillLevel(out int skillLevels[NUM_SKILLSETS])
{
	skillLevels[0] = SkillCustomChooser[0].GetIndex();
	skillLevels[1] = SkillCustomChooser[1].GetIndex();
	skillLevels[2] = SkillCustomChooser[2].GetIndex();
}

// =======================================================================================================================================================
// UI Input Handling
// =======================================================================================================================================================
function UIOnChangeTeam(GUIComponent Sender)
{
	OnTeamChanged(TeamChooser.GetIndex());
}

function UIOnChangeRole(GUIComponent Sender)
{
	if (Sender == RoleChooser[0])
	{
		OnRoleChanged(0, RoleChooser[0].GetIndex());
	}
	else if (Sender == RoleChooser[1])
	{
		OnRoleChanged(1, RoleChooser[1].GetIndex());
	}
}

function WargameSkirmish.ESkirmishGameType GetUIModeChoice()
{
	local int i;

	i = int(ModeChooser.GetExtra());
	switch(i)
	{
	case 0:
	case 1:
	case 2:
	case 3:
		return ESkirmishGameType(i);
	}

	return SGT_None;
}

function SetUIModeChoice(WargameSkirmish.ESkirmishGameType gameType)
{
	local string S;
	local int i;

	S = string(int(gameType));
	i = ModeChooser.MySpinListControl.Find(S, true);
	if (i != -1)
		SetSpinIndex(ModeChooser.MySpinListControl, i );
}

function UIOnChangeMode(GUIComponent Sender)
{
	OnGameTypeChanged(int(GetUIModeChoice()));
}

function UIOnChangeSkill(GUIComponent Sender)
{
	local int sLevels[NUM_SKILLSETS];

	GetCurrentSkillLevel(sLevels);
	OnSkillChanged(SkillChooser.GetIndex(), sLevels);
}

function UIOnChangeSkillCustom(GUIComponent Sender)
{
	local int sLevels[NUM_SKILLSETS];

	GetCurrentSkillLevel(sLevels);
	OnSkillChanged(SkillChooser.GetIndex(), sLevels);
}

function UIOnChangeMission(GUIComponent Sender)
{
	OnMapChanged(MissionList.GetExtra());
}

// =======================================================================================================================================================
// Basic screen functionality
// =======================================================================================================================================================
function MakeAmbientSoundHappen()
{
	local PhysicsVolume Volume;
	local PhysicsVolume BestVolume;
	local string soundname;

	ForEach PlayerOwner().AllActors(class'PhysicsVolume', Volume)
	{
		if (Volume.AmbientSound != None && (BestVolume == None || Volume.Priority < BestVolume.Priority) )
		{
			BestVolume = Volume;
			soundname = string(BestVolume.AmbientSound);
		}
	}

	if (soundname != "")
	{
		PlayerOwner().PlayMusic(soundname, 0.0);
	}
}

function bool CanClose(optional Bool bCancelled) {return false;}
function LobbyOpen()
{
	SetTimer(0.15, true);
}
function LobbyClose(optional Bool bCancelled)
{
	KillTimer();

	PlayerOwner().PlaySound(CountdownFinishedSound, SLOT_Interact, 1.0, false );
}

function SetupAButtonCaptions(string capBothReady, string capNotReady)
{
	if (LocalPlayersReady())
	{
		SetupAButton(capBothReady);
	}
	else
	{
		SetupAButton(capNotReady);
	}
}

function FindClient(optional bool bForceUpdate);
function bool InitLocalPlayers();
function CheckForToDSkillChange();

function Timer()
{
	FindClient();

	if (!bLocalPlayersInitialized)
		bLocalPlayersInitialized = InitLocalPlayers();

	CheckForToDSkillChange();

	CycleHighScoreInfo();
}

function PlayerReplicationInfo FindRemotePlayer()
{
	local PlayerReplicationInfo pri;
	local PlayerController PC;
	local int i;

	for (i=0; i<GRI.PRIArray.Length; i++)
	{
		pri = GRI.PRIArray[i];
		if ( pri != None && !pri.bBot )
		{
			PC = class'gbx_MPLobbyPlayer'.static.FindPlayerControllerForPRI(PlayerOwner(), pri);
//			GUILog("Testing PRI=" $pri $" PC=" $PC $" Viewport=" $Viewport(PC.Player));
			if ((PC == None) || (Viewport(PC.Player) == None))
			{
				return pri;
			}
		}
	}

	return None;
}

function color GetPlayerColor(int playerIndex)
{
	local color result;
	result = class'gbxMP.WargameMultiplayerScoreboard'.default.PlayerColors[ playerIndex ];
	if (!PlayerIsReady(playerIndex))
		result.A = 70;

	return result;
}

function SetupWeaponGraphics()
{
	local int ofs;
	local gbxMPPlayerStart P;
	local class<WargameWeapon> weapClass[2];

	if ((weaponUS[0].Icon != None) || (WeaponDE[0].Icon != None))
		return;

	ForEach PlayerOwner().AllActors(class'gbxMPPlayerStart', P)
	{
		weapClass[0] = class<WargameWeapon>( DynamicLoadObject(P.RequiredEquipment[0], class'class' ) );
		weapClass[1] = class<WargameWeapon>( DynamicLoadObject(P.RequiredEquipment[1], class'class' ) );

		if (P.TeamMemberID != 0)
			ofs = 2;
		else
			ofs = 0;

		if (IsUSMode())
		{
			if (WeaponUS[ofs].Icon != None)
				continue;

			WeaponUS[ofs].Icon = weapClass[0].default.Icon;
			WeaponUS[ofs].U = weapClass[0].default.nIconX;
			WeaponUS[ofs].V = weapClass[0].default.nIconY;
			WeaponUS[ofs].UL = weapClass[0].default.nIconW;
			WeaponUS[ofs].VL = weapClass[0].default.nIconH;

			WeaponUS[ofs+1].Icon = weapClass[1].default.Icon;
			WeaponUS[ofs+1].U = weapClass[1].default.nIconX;
			WeaponUS[ofs+1].V = weapClass[1].default.nIconY;
			WeaponUS[ofs+1].UL = weapClass[1].default.nIconW;
			WeaponUS[ofs+1].VL = weapClass[1].default.nIconH;
		}
		else
		{
			if (WeaponDE[ofs].Icon != None)
				continue;

			WeaponDE[ofs].Icon = weapClass[0].default.Icon;
			WeaponDE[ofs].U = weapClass[0].default.nIconX;
			WeaponDE[ofs].V = weapClass[0].default.nIconY;
			WeaponDE[ofs].UL = weapClass[0].default.nIconW;
			WeaponDE[ofs].VL = weapClass[0].default.nIconH;

			WeaponDE[ofs+1].Icon = weapClass[1].default.Icon;
			WeaponDE[ofs+1].U = weapClass[1].default.nIconX;
			WeaponDE[ofs+1].V = weapClass[1].default.nIconY;
			WeaponDE[ofs+1].UL = weapClass[1].default.nIconW;
			WeaponDE[ofs+1].VL = weapClass[1].default.nIconH;
		}
	}
}

function DrawPlayerPanel(Canvas C, int index)
{
	local float xRight,xPos,xPos0, yPos,yPos0, XL, YL, wScale;
	local int role;
	local string sName;
	local Canvas.CanvasIcon iconPortrait, iconWeapon1, iconWeapon2;

	if (index >= GetMaxPlayers())
		return;

	SetupWeaponGraphics();
	Controller.CanvasIconSize(IconBackUSA, XL, YL, TEAM_ICON_SCALE_WAIT, TEAM_ICON_SCALE_WAIT);

	xPos0 = HorizontalOffset(0.55) + 0.5*XL;
	xRight = 1.03 * ActualWidth();
	yPos0 = VerticalOffset(0.27) + float(index)*1.75*YL;

	xPos = xPos0;
	yPos = yPos0;

	C.Style = EMenuRenderStyle.MSTY_Alpha;
	C.DrawColor = Controller.BackgroundBoxColor;
	DrawBackground(C, xPos, yPos - 0.5*YL, xRight - xPos, YL);

	role = GetPlayerRole(index);
	if (IsUSMode())
	{
		iconPortrait = PortraitUS[role];
		iconWeapon1 = WeaponUS[role*2];
		iconWeapon2 = WeaponUS[role*2+1];
		sName = StringListRolesUS[role];
	}
	else
	{
		iconPortrait = PortraitDE[role];
		iconWeapon1 = WeaponDE[role*2];
		iconWeapon2 = WeaponDE[role*2+1];
		sName = StringListRolesDE[role];
	}

	if (!LobbyHasPlayer(index))
	{
		C.CanvasIconSetColor(iconPortrait, 150,150,150,255);
		C.CanvasIconSetColor(iconWeapon1, 150,150,150,255);
		C.CanvasIconSetColor(iconWeapon2, 150,150,150,255);
		sName = StringWaitingForPlayer;
	}

	// draw the portrait
	xPos = xPos0 + 0.75*XL;
	yPos = yPos0 + 0.2*YL;
	C.DrawCanvasIcon(xPos, yPos, 1.2*Controller.CanvasAspectScale, 1.2*Controller.CanvasScaleY, iconPortrait);

	// draw the weapons
	wScale = FMin(1.0, 100.0/float(iconWeapon1.VL));
	xPos = xPos0 + 0.75*XL + 90*Controller.CanvasAspectScale;
	yPos = yPos0 + 0.2*YL;
	C.DrawCanvasIcon(xPos, yPos, 1.2*Controller.CanvasAspectScale, wScale*Controller.CanvasScaleY, iconWeapon1);

	wScale = FMin(1.0, 100.0/float(iconWeapon2.VL));
	xPos = xPos0 + 0.75*XL + 130*Controller.CanvasAspectScale;
	yPos = yPos0 + 0.2*YL;
	C.DrawCanvasIcon(xPos, yPos, 1.2*Controller.CanvasAspectScale, wScale*Controller.CanvasScaleY, iconWeapon2);

	// draw slot name
	xPos = xPos0;
	yPos = yPos0 + 0.2*YL;
	YL = 0.3*YL - 4.0*Controller.CanvasScaleY;
	xRight = HorizontalOffset(1.0);

	C.DrawColor = GetPlayerColor(index);
	DrawBackground(C, xPos, yPos, xRight - xPos, YL, 2.0, 2.0);

	C.DrawColor = Controller.BackgroundBoxColor;
	DrawBackground(C, xPos, yPos, xRight - xPos, YL);

	xPos += HorizontalOffset(0.05);
	xRight = HorizontalOffset(0.96);
	RoleChooser[0].MyLabel.Style.DrawTextToFit( C, MSAT_Blurry, xPos, yPos, xRight - xPos, YL, TXTA_Center, sName );

	// draw team icon
	xPos = xPos0;
	yPos = yPos0;

	if (!IsUSMode())
	{
		IconBackGerman.DrawColor.A = 255;
		IconGerman.DrawColor.A = 255;

		C.DrawCanvasIconComposite(	xPos, yPos,
							TEAM_ICON_SCALE_WAIT * Controller.CanvasAspectScale,
							TEAM_ICON_SCALE_WAIT * Controller.CanvasScaleY,
							IconGerman, IconBackGerman );

		IconBackGerman.DrawColor.A = default.IconBackGerman.DrawColor.A;
		IconGerman.DrawColor.A = default.IconGerman.DrawColor.A;
	}
	else
	{
		IconBackUSA.DrawColor.A = 255;
		IconUSA.DrawColor.A = 255;

		C.DrawCanvasIconComposite(	xPos, yPos,
							TEAM_ICON_SCALE_WAIT * Controller.CanvasAspectScale,
							TEAM_ICON_SCALE_WAIT * Controller.CanvasScaleY,
							IconUSA, IconBackUSA );

		IconBackUSA.DrawColor.A = default.IconBackUSA.DrawColor.A;
		IconUSA.DrawColor.A = default.IconUSA.DrawColor.A;
	}
}


function bool ScreenOnDrawPre(Canvas C)
{
	local float xLeft,xPos, yPos, XL, YL;

	if (!bVisible)
		return false;

	C.Style = EMenuRenderStyle.MSTY_Alpha;
	C.DrawColor = Controller.BackgroundBoxColor;

	lblHighScores.DrawComponentBackground(C);

	if (IsWaitLobby())
	{
		DrawPlayerPanel(C, 0);
		DrawPlayerPanel(C, 1);
	}
	else
	{
		Controller.CanvasIconSize(IconBackUSA, XL, YL, TEAM_ICON_SCALE, TEAM_ICON_SCALE);

		xPos = HorizontalOffset(0.49) - 0.5*XL;
		xLeft = -0.03 * ActualWidth();

		// draw the backdrop
		C.DrawColor = Controller.BackgroundBoxColor;
		yPos = VerticalOffset(fRoleTabMid);
		DrawBackground(C, xLeft, yPos - 0.5*YL, xPos - xLeft, YL);

		yPos = VerticalOffset(fRoleTabMid);
		if (!IsUSMode())
		{
			IconBackGerman.DrawColor.A = 255;
			IconGerman.DrawColor.A = 255;

			C.DrawCanvasIconComposite(	xPos, yPos,
								TEAM_ICON_SCALE * Controller.CanvasAspectScale,
								TEAM_ICON_SCALE * Controller.CanvasScaleY,
								IconGerman, IconBackGerman );

			IconBackGerman.DrawColor.A = default.IconBackGerman.DrawColor.A;
			IconGerman.DrawColor.A = default.IconGerman.DrawColor.A;
		}
		else
		{
			IconBackUSA.DrawColor.A = 255;
			IconUSA.DrawColor.A = 255;

			C.DrawCanvasIconComposite(	xPos, yPos,
								TEAM_ICON_SCALE * Controller.CanvasAspectScale,
								TEAM_ICON_SCALE * Controller.CanvasScaleY,
								IconUSA, IconBackUSA );

			IconBackUSA.DrawColor.A = default.IconBackUSA.DrawColor.A;
			IconUSA.DrawColor.A = default.IconUSA.DrawColor.A;
		}

		C.DrawColor = GetPlayerColor(0);
		RoleChooser[0].DrawComponentBackground(C,2.0,2.0);

		if (LobbyHasPlayer(1))
		{
			C.DrawColor = GetPlayerColor(1);
			RoleChooser[1].DrawComponentBackground(C,2.0,2.0);
		}
	}

	return Super.ScreenOnDrawPre(C);
}

function bool ScreenOnDraw(Canvas C)
{
	local bool result;
	local float xRight, xPos, yPos, XL, YL;
	local Canvas.CanvasIcon iconFront, iconBack;
	local int i, score,score1, mode, skill;
	local Color colBack;

	result = Super.ScreenOnDraw(C);

	mode = int(GetUIModeChoice());
	skill = SkillChooser.GetIndex();

	if (mode == 0)
	{
		i = 0;
		GetHighScoreInfo(score, i, MissionList.GetExtra(), mode, skill);
		i = 1;
		GetHighScoreInfo(score1, i, MissionList.GetExtra(), mode, skill);

		score = Max(score,score1) - 1;
		if (!IsUSMode())
		{
			iconFront = IconGerman;
			iconBack = IconBackGerman;
		}
		else
		{
			iconFront = IconUSA;
			iconBack = IconBackUSA;
		}

		colBack = iconBack.DrawColor;
		Controller.CanvasIconSize(iconBack, XL, YL, 1.2, 1.2);
		XL *= 1.1;
		xRight = MissionDisplay.HorizontalOffset(0.15);

		for (i=0; i<4; i++)
		{
			xPos = xRight + (XL*i);
			yPos = MissionDisplay.imgMission.VerticalOffset(0.95) - 0.5*YL;

			if (score >= i)
			{
				if (i == skill)
				{
					iconFront.DrawColor.A = 255;
					iconBack.DrawColor.A = 255;
				}
				else
				{
					iconFront.DrawColor.A = 192;
					iconBack.DrawColor.A = 192;
				}

				C.DrawCanvasIconComposite(	xPos, yPos,
									1.2 * Controller.CanvasAspectScale,
									1.2 * Controller.CanvasScaleY,
									iconFront, iconBack );
			}
			else
			{
				C.CanvasIconSetColor(iconBack, 50,50,50,255);
				if (i == skill)
				{
					iconFront.DrawColor.A = 255;
					iconBack.DrawColor.A = 255;
				}
				else
				{
					iconBack.DrawColor.A = 90;
					iconFront.DrawColor.A = 90;
				}

				C.DrawCanvasIconComposite(	xPos, yPos,
									1.2 * Controller.CanvasAspectScale,
									1.2 * Controller.CanvasScaleY,
									iconFront, iconBack );

				iconBack.DrawColor = colBack;
			}
		}
	}
	else if (mode == 3)
	{
		i = 0;
		GetHighScoreInfo(score, i, MissionList.GetExtra(), mode, 0);
		i = 1;
		GetHighScoreInfo(score1, i, MissionList.GetExtra(), mode, 0);

		score = Max(score,score1);
		if (score > 0)
		{
			if (!IsUSMode())
				iconFront = class'gbx_SkirmishGameOver'.default.MedalDE;
			else
				iconFront = class'gbx_SkirmishGameOver'.default.MedalUS;

			C.DrawColor = iconFront.DrawColor;
			C.SetPos(MissionDisplay.imgMission.HorizontalOffset(0.05), MissionDisplay.imgMission.VerticalOffset(0.95) - 0.2475*MissionDisplay.ActualHeight());
			C.DrawTile(iconFront.Icon, 0.12*MissionDisplay.ActualWidth(), 0.2475*MissionDisplay.ActualHeight(),
						iconFront.U, iconFront.V, iconFront.UL, iconFront.VL );
		}
	}

	return result;
}

function SetPlayerNameForPlayerMarkerLabel(int labelIndex, int localPlayerIndex, optional int clientIndex, optional string PlayerName, optional string GamerTag)
{
	if (PlayerName == "")
	{
		SetupPlayerStatusInfo(labelIndex, localPlayerIndex, class'gbx_MPLobby'.default.StrSlotEmpty);
		lblProfileName[labelIndex].TextColor = class'gbxMP.WargameMultiplayerScoreboard'.default.PlayerColors[4];
	}
	else
	{
		SetupPlayerStatusInfo(labelIndex, localPlayerIndex, PlayerName, GamerTag);

		lblProfileName[labelIndex].TextColor = class'gbxMP.WargameMultiplayerScoreboard'.default.PlayerColors[clientIndex];
		lblProfileName[labelIndex].TextColor.A = 255;
	}
}


// =======================================================================================================================================================
// Input Handling
// =======================================================================================================================================================
function CycleServerFocus(bool bPrev, optional int startPos)
{
	local int i, start;

	if (startPos < 0)
	{
		if (bPrev)
			start = 0;
		else
			start = ServerControlList.Length-1;
	}
	else if (startPos > 0)
	{
		if (bPrev)
			start = ServerControlList.Length-1;
		else
			start = 0;
	}
	else
	{
		for (i=0; i<ServerControlList.Length; i++)
		{
			if (ServerControlList[i] == FocusedControl)
			{
				start = i;
				break;
			}
		}

		if (i == ServerControlList.Length)
		{
			ServerControlList[0].SetFocus(None);
			return;
		}
	}

	if (bPrev)
	{
		i = start;
		do
		{
			i--;
			if (i < 0)
				i = ServerControlList.Length-1;

			if (!ServerControlList[i].bDisabled && ServerControlList[i].bVisible)
			{
				ServerControlList[i].SetFocus(None);
				return;
			}
		}
		until (i == start)
	}
	else
	{
		i = start;
		do
		{
			i++;
			if (i >= ServerControlList.Length)
				i = 0;

			if (!ServerControlList[i].bDisabled && ServerControlList[i].bVisible)
			{
				ServerControlList[i].SetFocus(None);
				return;
			}
		}
		until (i == start)
	}
}

function bool LobbyOnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if (Id == ServerControllerId)
	{
		switch(iCode)
		{
			case XC_PadUp:
				CycleServerFocus(true);
				return true;

			case XC_PadDown:
				CycleServerFocus(false);
				return true;

		}

		return SAB_OnXControllerEvent(Id, iCode);
	}
	else if (Id == ClientControllerId)
	{
		return SAB_OnXControllerEvent(Id, iCode);
	}

	return true;
}

function bool LobbyOnKeyEvent(out byte Key,out byte State,float delta)
{
	if (!editText.bHasfocus && (State == 1))
	{
		if (Key == 38)
		{
			if (hBtnA.bHasFocus || hBtnB.bHasFocus)
				CycleServerFocus(true, 1);
			else
				CycleServerFocus(true);

			return true;
		}
		else if (Key == 40)
		{
			if (hBtnA.bHasFocus || hBtnB.bHasFocus)
				CycleServerFocus(false, -1);
			else
				CycleServerFocus(false);

			return true;
		}
	}

	return SAB_KeyEvent(Key, State, delta);
}

function OnAButton()
{
	if (Controller.ControllerId == ServerControllerId)
	{
		SetPlayerReady(0, true);
	}
	else if (Controller.ControllerId == ClientControllerId)
	{
		SetPlayerReady(1, true);
	}
}

function OnBButton()
{
	if (Controller.ControllerId == ServerControllerId)
	{
		SetPlayerReady(0, false);
	}
	else if (Controller.ControllerId == ClientControllerId)
	{
		SetPlayerReady(1, false);
	}
}

function SetSpinIndex(GUISpinListControl spn, int index)
{
	if (spn.GetIndex() != index)
		spn.SetIndex(index);
}

// =======================================================================================================================================================
// tour of duty management
// =======================================================================================================================================================
function string GetNextToDMap(optional string currentMap)
{
	return class'WargameSkirmish'.static.GetNextToDMap(IsUSMode(), currentMap);
}

function bool ReEnableToDMode()
{
	if (bIsToDMode)
	{
		EnableToDMode(false);
		EnableToDMode(true);
	}

	return bIsToDMode;
}

function string GetProfileNameForPlayer(PlayerReplicationInfo PRI)
{
	local string result;
	local PlayerController PC;

	PC = class'gbx_MPLobbyPlayer'.static.FindPlayerControllerForPRI(PlayerOwner(), PRI);
	if ((PC != None) && (Viewport(PC.Player) != None))
	{
		result = PC.ProfileName;
	}
	GUILog("GetProfileNameForPlayer for" @PRI @PC @result);

	return result;
}

function bool SkillLevelMissingFromList(int newSkill)
{
	local string S;
	local int i;

	if (newSkill <= UNLOCKED_TOUR_COUNT)
		return false;

	S = String(newSkill);
	for (i=0; i<ToDSkillLevels.Length; i++)
	{
		if (S ~= ToDSkillLevels[i])
			return false;
	}

	return true;
}

function TryAddToDLevel(int newSkill)
{
	local int i;
	local string S;

	// exclude first 3 levels
	if (newSkill <= UNLOCKED_TOUR_COUNT)
		return;

	S = String(newSkill);
	for (i=0; i<ToDSkillLevels.Length; i++)
	{
		if (S ~= ToDSkillLevels[i])
			return;
	}

	GUILog("Adding" @newSkill @" to ToD skill list");
	i = ToDSkillLevels.Length;
	ToDSkillLevels.Length = i+1;
	ToDSkillLevels[i] = S;
}

// =======================================================================================================================================================
// High score display
// =======================================================================================================================================================
function GetHighScoreInfo(out int Score, out int playerIndex, string mapName, int modechoice, int skillChoice)
{
	playerIndex = -1;
	Score = 0;
}

function bool ShouldDisplayPlayerNum() { return false; }

function CycleHighScoreInfo()
{
	local int Score, modeChoice, skillChoice;
	local string out, strScore;

	modeChoice = int(GetUIModeChoice());

	if (modeChoice == 3)
		skillChoice = 0;
	else
		skillChoice = SkillChooser.GetIndex();

	Score = -1;
	if (fNextToggleHSTime <= 0.0)
	{
		DisplayedPlayerHS = -1;
		GetHighScoreInfo(Score, DisplayedPlayerHS, MissionList.GetExtra(), modeChoice, skillChoice);
	}
	else if (PlayerOwner().Level.UniversalTimeSeconds >= fNextToggleHSTime)
	{
		DisplayedPlayerHS++;
		GetHighScoreInfo(Score, DisplayedPlayerHS, MissionList.GetExtra(), modeChoice, skillChoice);
	}

	if (Score != -1)
	{
		if (DisplayedPlayerHS != -1)
		{
			switch(modeChoice)
			{
				case 1:	// SGT_TimeChallenge
					if ((skillChoice >= 0) && (skillChoice <= 3))
					{
						out = StringHSTimed;
						if (Score == 0)
							strScore = StringHSNone;
						else
							strScore = class'Scoreboard'.static.FormatTime( Score );
					}
					break;
				case 2:	// SGT_Defense
					out = StringHSDefense;
					if (Score == 0)
						strScore = StringHSNone;
					else
						strScore = String(Score);
					break;
				case 3:	// SGT_TourOfDuty
					out = StringHSToD;
					if (Score == 0)
						strScore = StringHSNone;
					else
						strScore = String(Score-1);	// completed up to "last" tour
					break;

				case 0:	// SGT_Objective
				default:
					break;
			}

			if (out != "")
			{
				ReplaceText(out, "<SCORE>", strScore);
				lblHighScores.TextColor = lblProfileName[DisplayedPlayerHS].TextColor;

				if (ShouldDisplayPlayerNum())
				{
					out = "("$String(DisplayedPlayerHS+1) $ class'gbx_MPLobbyPlayerMarker'.default.StrPlayerNum $")" @out;
				}
			}
		}
		else
		{
			out = GetSelectedMissionName() $ strScore;
			lblHighScores.TextColor = default.lblHighScores.TextColor;
		}

		if (out != "")
		{
			lblHighScores.SetCaption(out);
			ForceScoresUpdate(2.0);
		}
	}
}

function ForceScoresUpdate(optional float fDelay)
{
	if (fDelay == 0.0)
		fNextToggleHSTime = -1.0;
	else
		fNextToggleHSTime = PlayerOwner().Level.UniversalTimeSeconds + fDelay;
}

function int GetScoreFromManifest(Manifest.ManifestEntry mEntry, int modeChoice, string mapName, optional bool bCoop, optional int ToDIndex)
{
	if (modeChoice == -1)
		modeChoice = int(GetUIModeChoice());

	return savedGameManifest.GetScore(mEntry, modeChoice, mapName, bCoop, ToDIndex);
}

// =======================================================================================================================================================
// Countdown stuff
// =======================================================================================================================================================
/*
state CountDownBase
{
	// No cursors in the countdown
	function DrawPlayerCursor(Canvas C, int localPlayerNum)
	{
	}

	function Timer()
	{
		local string text;
		local int i;
		local int time;

		time = PlayerOwner().GameReplicationInfo.LobbyCountdownTime;

		if (time > 0)
		{
			i = InStr(StrCountdown, "%time%", true);

			if (i != -1)
			{
				text = Left(StrCountdown, i) $ time $ Mid(StrCountdown, i + 6);
			}
			else
			{
				text = StrCountdown;
			}

			if (text != lblMissionTitle.Caption)
			{
				PlayerOwner().PlaySound(CountdownProgressSound, SLOT_Interact, 1.0, false );
			}

			lblMissionTitle.SetCaption(text);
		}
	}

	// Eat all the input
	function bool LobbyOnXControllerEvent(byte Id, eXControllerCodes iCode)
	{
		return true;
	}

	function bool LobbyOnKeyEvent(out byte Key,out byte State,float delta)
	{
		return true;
	}

	function HideUnwantedControls()
	{
		CountdownCaptionA = hbtnA.Caption;
		SetupAButton("");

		CountdownCaptionB = hbtnB.Caption;
		SetupBButton("");

		CountdownCaptionX = hbtnX.Caption;
		SetupXButton("");

		CountdownCaptionY = hbtnY.Caption;
		SetupYButton("");
	}

	function UnHideUnwantedControls()
	{
		SetupAButton(CountdownCaptionA);
		SetupBButton(CountdownCaptionB);
		SetupXButton(CountdownCaptionX);
		SetupYButton(CountdownCaptionY);

		ResetMissionTitle();
	}
}
*/
defaultproperties
{
	bAllowedAsLast=true
	bRequireFullScreen=true

	ScreenTitle="Skirmish"

	IconUSA=(Icon=Texture't_interface_mb.hud.interface_comp',U=276,V=99,UL=29,VL=29,DrawColor=(R=128,G=128,B=128,A=200),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)
	IconGerman=(Icon=Texture't_interface_mb.hud.interface_comp',U=305,V=99,UL=29,VL=29,DrawColor=(R=0,G=0,B=0,A=200),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)

	IconBackUSA=(Icon=Texture't_interface_mb.hud.interface_comp',U=192,V=131,UL=46,VL=46,DrawColor=(R=44,G=52,B=24,A=255),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)
	IconBackGerman=(Icon=Texture't_interface_mb.hud.interface_comp',U=192,V=131,UL=46,VL=46,DrawColor=(R=90,G=28,B=21,A=255),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)

	IconRole(0)=(Icon=Texture't_interface_mb.hud.interface_comp',U=132,V=93,UL=40,VL=36,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.7,ScaleY=0.7,PivotU=0.5,PivotV=0.5)	// SIT_UNIT_MOVE (icon_team_move)
	IconRole(1)=(Icon=Texture't_interface_mb.hud.interface_comp',U=214,V=105,UL=40,VL=24,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.6,ScaleY=0.6,PivotU=0.5,PivotV=0.5)	// SIT_UNIT_FIRE (icon_team_fire)
	IconRole(2)=(Icon=Texture't_interface_mb.hud.interface_comp',U=176,V=106,UL=40,VL=23,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.7,ScaleY=0.7,PivotU=0.5,PivotV=0.5)	// SIT_UNIT_TANK (icon_team_tank)

	PortraitUS(0)=(Icon=Texture't_interface_mb.baker_side',U=0,V=0,UL=64,VL=64,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=1.0)
	PortraitUS(1)=(Icon=Texture't_interface_mb.hartsock_side',U=0,V=0,UL=64,VL=64,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=1.0)
	PortraitDE(0)=(Icon=Texture't_interface_mb.infantry_hans',U=0,V=0,UL=64,VL=64,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=1.0)
	PortraitDE(1)=(Icon=Texture't_interface_mb.infantry_lars',U=0,V=0,UL=64,VL=64,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=1.0)

	// assault
	WeaponUS(0)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=1.0) // WeapUSThompson
	WeaponUS(1)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=1.0)	// WeapUSM1Carbine
	// fire
	WeaponUS(2)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=1.0) // WeapUSBar
	WeaponUS(3)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=1.0) // WeapUSM1_

	// assault
	WeaponDE(0)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=1.0) // WeapDEMP40_
	WeaponDE(1)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=1.0) // WeapDEK98_
	// fire
	WeaponDE(2)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=1.0) // WeapDEFG42_
	WeaponDE(3)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=1.0) // WeapDEK98_

	CountdownProgressSound=Sound'MP_MISC.COUNTDOWN'
	CountdownFinishedSound=Sound'MP_MISC.COUNTDOWN_END'

	ServerControllerId=-1
	ClientControllerId=-1

	// high scores display
	Begin Object Class=GUILabel name=cHighScores
		StyleName="MenuOptionLabel"
		TextColor=(R=161,G=161,B=133,A=255)
		TextAlign=TXTA_Center
		bUseTextColorForStyle=true
		DrawMenuState=1
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bDrawToFit=true
		bTransparent=false
		bForceCaps=false
		WinTop=0.08// NOMERGE 0.1525
		WinWidth=0.450
		WinLeft=0.500000
		WinHeight=0.05
	End Object
	lblHighScores=cHighScores
	StringHSToD="Highest Tour Completed : <SCORE>"
	StringHSDefense="Most Waves Completed : <SCORE>"
	StringHSTimed="Best Time Remaining : <SCORE>"
	StringHSNone="None"
	fNextToggleHSTime=-1.0

	// team chooser
	StringListTeams=("Team : American","Team : German")
	Begin Object Class=moSpinListControl name=cTeamChooser
		bFocusOnWatch=true
		LabelJustification=TXTA_Right
		CaptionWidth=0
		ComponentWidth=1
		WinTop=0.08// NOMERGE 0.1525
		WinWidth=0.45
		WinLeft=0.04
		WinHeight=0.05
		bHeightFromComponent=false
	End Object
	TeamChooser=cTeamChooser

	// mission chooser
	StringCaptionMission="Mission"
	StringCaptionMissionUnknown="(Missing)"
	Begin Object Class=gbx_MissionDisplay Name=cLobbyMissionDisplay
		WinTop=0.125// NOMERGE 0.1975000
		WinWidth=0.450
		WinHeight=0.580000
		WinLeft=0.500000
		bDisplayMissingInfo=true
	End Object
	MissionDisplay=cLobbyMissionDisplay
	Begin Object Class=moSpinListControl name=cMissionList
		bFocusOnWatch=true
		LabelJustification=TXTA_Right
		CaptionWidth=0
		ComponentWidth=1
		WinTop=0.14// NOMERGE 0.21
		WinWidth=0.45
		WinLeft=0.04
		WinHeight=0.05
		bHeightFromComponent=false
	End Object
	MissionList=cMissionList

	// role chooser
	fRoleTabMid=0.26
	StringListRolesUS=("Matt Baker","Joe Hartsock")
	StringListRolesDE=("Theodor Luether","Lukas Wilhelm")
	StringWaitingForPlayer="Waiting for Player..."
	Begin Object Class=GUISpinListControl name=cRoleChooser1
		bFocusOnWatch=true
		WinTop=0.21// NOMERGE
		WinWidth=0.34
		WinLeft=0.04
		WinHeight=0.045
	End Object
	RoleChooser(0)=cRoleChooser1
	Begin Object Class=GUISpinListControl name=cRoleChooser2
		bFocusOnWatch=true
		WinTop=0.27// NOMERGE
		WinWidth=0.34
		WinLeft=0.04
		WinHeight=0.045
	End Object
	RoleChooser(1)=cRoleChooser2

	// game type
	StringModeCaption="Skirmish Type"
	StringListModes=("Objective","Timed Assault","Defense","Tour of Duty")
	StringListModeId=("0","1","2","3")
	Begin Object Class=moSpinListControl Name=cModeChooser
		bFocusOnWatch=true
		LabelJustification=TXTA_Center
		CaptionWidth=0.50
		ComponentWidth=0.40
		WinWidth=0.45
		WinHeight=0.1000
		WinLeft=0.04
		WinTop=0.33// NOMERGE
		bHeightFromComponent=false
		bVerticalLayout=true
	End Object
	ModeChooser=cModeChooser

	// skill
	StringSkillCaption="Enemy Skill Level"
	StringSkillToDContinue="Tour <TOUR>"
	StringListSkills=("Novice","Intermediate","Advanced","Veteran","Custom")
	Begin Object Class=moSpinListControl Name=cSkillChooser
		bFocusOnWatch=true
		LabelJustification=TXTA_Center
		CaptionWidth=0.50
		ComponentWidth=0.40
		WinWidth=0.45
		WinHeight=0.1000
		WinLeft=0.04
		WinTop=0.43// NOMERGE
		bHeightFromComponent=false
		bVerticalLayout=true
	End Object
	SkillChooser=cSkillChooser

	// custom skill
	StringCustomSkillCaption=("Accuracy","Tactics","Suppression")
	StringListCustomSkills=("1","2","3","4","5","6","7","8","9","10")
	StringListCustomSkills1=("1","2","3","4")
	Begin Object Class=moSpinListControl Name=cSkillCustom1
		bFocusOnWatch=true
		LabelJustification=TXTA_Right
		CaptionWidth=0.65
		ComponentWidth=0.30
		WinWidth=0.45
		WinHeight=0.052000
		WinLeft=0.04
		WinTop=0.53// NOMERGE
		bHeightFromComponent=false
	End Object
	SkillCustomChooser(0)=cSkillCustom1
	Begin Object Class=moSpinListControl Name=cSkillCustom2
		bFocusOnWatch=true
		LabelJustification=TXTA_Right
		CaptionWidth=0.65
		ComponentWidth=0.30
		WinWidth=0.45
		WinHeight=0.052000
		WinLeft=0.04
		WinTop=0.58// NOMERGE
		bHeightFromComponent=false
	End Object
	SkillCustomChooser(1)=cSkillCustom2
	Begin Object Class=moSpinListControl Name=cSkillCustom3
		bFocusOnWatch=true
		LabelJustification=TXTA_Right
		CaptionWidth=0.65
		ComponentWidth=0.30
		WinWidth=0.45
		WinHeight=0.052000
		WinLeft=0.04
		WinTop=0.63// NOMERGE
		bHeightFromComponent=false
	End Object
	SkillCustomChooser(2)=cSkillCustom3

	DefaultSkillLevel=1
	skillEasy(0)=0
	skillEasy(1)=0
	skillEasy(2)=0

	skillNormal(0)=2
	skillNormal(1)=1
	skillNormal(2)=2

	skillHard(0)=4
	skillHard(1)=2
	skillHard(2)=4

	skillAuthentic(0)=6
	skillAuthentic(1)=3
	skillAuthentic(2)=6

	skillCustom(0)=5
	skillCustom(1)=2
	skillCustom(2)=5

	Begin Object Class=GUIScrollTextBox Name=ctxtChatBox_SK
		WinWidth=0.9
		WinHeight=0.17
		WinLeft=0.05
		WinTop=0.71
		RenderWeight=0.45
		InitialDelay=0.0
		CharDelay=0.075
		EOLDelay=0.075
		bNoTeletype=true
		bNoTeletypeCursor=true
		bVisibleWhenEmpty=true
		bTabStop=false
	End Object
	txtChatBox=ctxtChatBox_SK
}
