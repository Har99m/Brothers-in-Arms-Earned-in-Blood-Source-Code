class gbx_SkirmishLobbyServer extends gbx_SkirmishLobby
	Abstract;

var GUIComponent							OldServerFocusComp;

var int										DefaultMissionChoice;
var bool									bIsLobbyMap;
var bool									bChangingRole;	// set while the server is toggling the player roles
var bool									bChangingType;	// set while the server is toggling the game type

var WargameSkirmish							MySkirmish;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	MySkirmish = WargameSkirmish(PlayerOwner().Level.Game);
	DefaultSkillLevel = default.DefaultSkillLevel;

	GRI = MyController.ViewportOwner.Actor.GameReplicationInfo;
}

event HandleParameters( string Param1, string Param2 )
{
	local int i;

	Super.HandleParameters(Param1, Param2);

	// set the team chooser
	i = class'gbxMPMissionList'.static.FindMapIndex(PlayerOwner().Level.GetLevelFileName());
	bIsLobbyMap = class'gbxMPMissionList'.static.GetGameType(i) == MGT_Lobby;

	if ((i == -1) || (class'gbxMPMissionList'.static.GetGameType(i) != MGT_Skirmish_DE))
		TeamChooser.SetIndex(0);
	else
		TeamChooser.SetIndex(1);

	// find and pick the mission
	i = MissionList.MySpinListControl.Find(PlayerOwner().Level.GetLevelFileName(), true);
	if (i == -1) i = 0;
	GUILog("gbx_SkirmishLobbyServer found map " $i);
	MissionList.SetIndex(i);

	InitSkillPreset();
}

function InitSkillPreset()
{
	local int diff;
	local int sLevels[NUM_SKILLSETS];
	//Log( " gbx_SkirmishLobbyServer::InitSkillPreset()", 'MP' );

	if ((MySkirmish != None) && !bIsLobbyMap)
	{
		SetUIModeChoice(MySkirmish.GameType);

		if (MySkirmish.PlayerRoleChoice[0] == UnitType_Base)
			RoleChooser[0].SetIndex(1);
		else
			RoleChooser[0].SetIndex(0);

		if (bIsToDMode)
		{
			diff = SkillChooser.ItemCount()-1;
		}
		else
		{
			sLevels[0] = MySkirmish.iSkillSets[0];
			sLevels[1] = MySkirmish.iSkillSets[1];
			sLevels[2] = MySkirmish.iSkillSets[2];

			diff = FindDifficulty(sLevels);
			if (diff == 4)
			{
				skillCustom[0] = sLevels[0];
				skillCustom[1] = sLevels[1];
				skillCustom[2] = sLevels[2];
			}
		}

		SkillChooser.SetIndex(diff);
	}
	else
	{
		SkillChooser.SetIndex(DefaultSkillLevel);
		RoleChooser[0].SetIndex(0);
		SetUIModeChoice(SGT_Objective);
	}
}

function OnTeamChanged(int newTeam)
{
	Super.OnTeamChanged(newTeam);
	DoToDRefresh();
}

//function OnGameTypeChanged(int newGameIndex);

function OnMapChanged(string newMap)
{
	Super.OnMapChanged(newMap);

	if (!bIsToDMode)
	{
		DefaultMissionChoice = MissionList.GetIndex();
		if (DefaultMissionChoice == -1)
			DefaultMissionChoice = 0;
	}
}

function OnGameTypeChanged(int newGameIndex)
{
	//Log( " gbx_SkirmishLobbyServer::OnGameTypeChanged() newGameIndex="$newGameIndex, 'MP' );
	GRI.Skirmish_Mode = newGameIndex;

	Super.OnGameTypeChanged(newGameIndex);
	DoToDRefresh();
}

//function OnSkillChanged(int newSkillIndex, int skillLevels[NUM_SKILLSETS]);

function EnableServerComponents(bool bEnable)
{
	if (IsWaitLobby())
		bEnable = false;

	if (!bEnable)
		OldServerFocusComp = FocusedControl;

	Super.EnableServerComponents(bEnable);

	if (bEnable && (OldServerFocusComp != None))
	{
		Controller.FocusedControl = None;		// coax the focus into actually working

		OldServerFocusComp.SetFocus(None);
		OldServerFocusComp = None;
	}
}

function UIOnChangeRole(GUIComponent Sender)
{
	Super.UIOnChangeRole(Sender);

	if (!bChangingRole)
	{
		bChangingRole = true;
		if (Sender == RoleChooser[0])
		{
			if (RoleChooser[0].GetIndex() != -1)
				RoleChooser[1].SetIndex(1 - RoleChooser[0].GetIndex());
		}
		else if (Sender == RoleChooser[1])
		{
			if (RoleChooser[1].GetIndex() != -1)
				RoleChooser[0].SetIndex(1 - RoleChooser[1].GetIndex());
		}

		bChangingRole = false;
	}
}

function UIOnChangeSkill(GUIComponent Sender)
{
	local int sLevels[NUM_SKILLSETS];
	//Log( " gbx_SkirmishLobbyServer::UIOnChangeSkill()", 'MP' );

	GetSkillLevels(SkillChooser.GetIndex(), sLevels);

	SkillCustomChooser[0].SetIndex(sLevels[0]);
	SkillCustomChooser[1].SetIndex(sLevels[1]);
	SkillCustomChooser[2].SetIndex(sLevels[2]);
	EnableCustomSkills(SkillChooser.GetIndex() == 4);

	if (!bIsToDMode && !bChangingType && (GetUIModeChoice() != SGT_Defense) )
	{
		DefaultSkillLevel = SkillChooser.GetIndex();
	}

	Super.UIOnChangeSkill(Sender);
}

function UIOnChangeSkillCustom(GUIComponent Sender)
{
	if (SkillChooser.GetIndex() == 4)
	{
		if (Sender == SkillCustomChooser[0])
		{
			skillCustom[0] = SkillCustomChooser[0].GetIndex();
		}
		else if (Sender == SkillCustomChooser[1])
		{
			skillCustom[1] = SkillCustomChooser[1].GetIndex();
		}
		else if (Sender == SkillCustomChooser[2])
		{
			skillCustom[2] = SkillCustomChooser[2].GetIndex();
		}
	}

	Super.UIOnChangeSkillCustom(Sender);
}

function bool LobbyOnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if (Id == ServerControllerId)
	{
		// let through only A,B
		if (PlayerIsReady(0))
		{
			if ((iCode == XC_A) || (iCode == XC_Start) || (iCode == XC_B) || (iCode == XC_Back))
			{
				return Super.LobbyOnXControllerEvent(Id, iCode);
			}

			return true;
		}
	}
	else if (Id == ClientControllerId)
	{
		// let through only B
		if (PlayerIsReady(1))
		{
			if ((iCode == XC_B) || (iCode == XC_Back))
			{
				return Super.LobbyOnXControllerEvent(Id, iCode);
			}

			return true;
		}
	}

	return Super.LobbyOnXControllerEvent(Id, iCode);
}

function string GetRulesString()
{
	local string result;
	local int	 nCheckpointID;

	if (bIsToDMode)
	{
		result = "?SMode=" $int(GetUIModeChoice())
			$ "?SSkill=" $SkillChooser.GetIndex()
			$ "?SDiff1=" $SkillChooser.GetExtra()
			$ "?SRole=" $RoleChooser[0].GetIndex();
	}
	else
	{
		if ( GetUIModeChoice() != SGT_Defense )
		{
			result = "?SMode=" $int(GetUIModeChoice())
				$ "?SSkill=" $SkillChooser.GetIndex()
				$ "?SDiff1=" $SkillCustomChooser[0].GetIndex()
				$ "?SDiff2=" $SkillCustomChooser[1].GetIndex()
				$ "?SDiff3=" $SkillCustomChooser[2].GetIndex()
				$ "?SRole=" $RoleChooser[0].GetIndex();
		}
		else
		{
			result = "?SMode=" $int(GetUIModeChoice())
			$ "?SSkill=0"
			$ "?SDiff1=0"
			$ "?SDiff2=0"
			$ "?SDiff3=0"
			$ "?SRole=" $RoleChooser[0].GetIndex();
		}
	}

	nCheckpointID = PlayerOwner().Level.MissionManager.SkirmishLastSavedCheckpointID();
	if (nCheckpointID > 0)
	{
		result = result $ "?Checkpoint=" $nCheckpointID;
	}
	
	return result;
}

function Timer()
{
	if (ServerControllerId == -1)
	{
		Controller.LoadPlayerControllerBindings();
		ServerControllerId = Controller.GetControllerIndexForPlayer(0);
	}

	if (IsWaitLobby())
	{
		if (PlayersReady() && (PlayerOwner().Level.Game.NumPlayers == PlayerOwner().Level.Game.MaxPlayers))
			SetupAButton(class'gbx_MPLobbyServer'.default.strBeginGame);
		else
			SetupAButton();
	}
	else
	{
		SetupAButtonCaptions(class'gbx_MPLobbyServer'.default.strBeginGame, class'gbx_MPLobby'.default.StrReady);
	}

	Super.Timer();
}

// =======================================================================================================================================================
// tour of duty management
// =======================================================================================================================================================
function DoToDRefresh()
{
	RefreshToDLevels();
	ReEnableToDMode();
}

function RefreshToDLevels()
{
	local int i;

	// sort the list (should only be 2 items in the list)
	if (ToDSkillLevels.Length > 1)
	{
		if (int(ToDSkillLevels[0]) > int(ToDSkillLevels[1]))
		{
			i = int(ToDSkillLevels[1]);
			ToDSkillLevels[1] = ToDSkillLevels[0];
			ToDSkillLevels[0] = String(i);
		}
	}
}

function bool ReEnableToDMode()
{
	local bool result;

	result = Super.ReEnableToDMode();
	if (result)
	{
		if (SkillChooser.ItemCount() > UNLOCKED_TOUR_COUNT)
			SkillChooser.SetIndex(SkillChooser.ItemCount()-1);
		else
			SkillChooser.SetIndex(0);
	}

	return result;
}

function bool EnableToDMode(bool bEnable)
{
	local bool result;

	bChangingType = true;

	result = Super.EnableToDMode(bEnable);
	if (result)
	{
		EnableServerComponents(!TeamChooser.bDisabled);		// team chooser is always enabled unless we're in the wait state.

		if (bEnable)
		{
			if (SkillChooser.ItemCount() > UNLOCKED_TOUR_COUNT)
				SkillChooser.SetIndex(SkillChooser.ItemCount()-1);
			else
				SkillChooser.SetIndex(0);

			if (bWaitLobby)
				MissionList.SetIndex( MissionList.MySpinListControl.Find(PlayerOwner().Level.GetLevelFileName(), true) );		// in wait lobby, use current ToD map
			else
				MissionList.SetIndex( MissionList.MySpinListControl.Find(GetNextToDMap(), true) );		// not in wait lobby, use next ToD map
		}
		else
		{
			SkillChooser.SetIndex(DefaultSkillLevel);
			MissionList.SetIndex(DefaultMissionChoice);
		}
	}

	bChangingType = false;
	return result;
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
	DefaultMissionChoice=0
}
