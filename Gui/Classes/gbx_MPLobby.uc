class gbx_MPLobby extends gbx_MPBase
	Abstract;

var Automated array<gbx_MPLobbyPlayer>			PlayerSlots;
var Automated array<gbx_MPLobbyPlayerMarker>	PlayerMarkers;
var automated gbx_MissionDisplay				MissionDisplay;

var int											CurrentMissionIndex;
var Automated GUILabel							lblDescription;
var Automated GUILabel							lblMissionTitle;
var Automated GUIImage							imgMission;

var GUIStyles								styLinePlayerNum;

var localized string						StrUSA;
var localized string						StrGerman;
var localized string						StrSlotEmpty;
var localized string						StrMenu;

var localized string						StrCountdown;

var Canvas.CanvasIcon						IconRole[3];	// in same order as EUnitType
var Canvas.CanvasIcon						IconUSA;
var Canvas.CanvasIcon						IconGerman;
var Canvas.CanvasIcon						IconBackUSA;
var Canvas.CanvasIcon						IconBackGerman;

var int										MyMaxPlayers;
var bool									bAlways4PLobbyStyle;

var string CountdownCaptionA, CountdownCaptionB, CountdownCaptionX, CountdownCaptionY;

var Sound CountdownProgressSound, CountdownFinishedSound;

const TEAM_ICON_SCALE = 1.8;

// Lame countdown management stuff
const COUNTDOWN_TIME = 5;
const COUNTDOWN_ABORTED = -1;
const COUNTDOWN_SUCCESS = -2;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int slot;

    bShowOnlineIcon=class'GameService.GameService'.static.IsInLobby();

    //bShowOnlineIcon=!PlayerOwner().IsLanGame();

	Super.InitComponent(MyController, MyOwner);

//###+ lbouchard : LINKLOSS: Check the connection link for Ubi.com Games
    if (!IsSystemLinkGame())
		bRequireLink=true;
//###-    


	if (!PlayerOwner().Level.IsXbox())
		lblDescription.bForceCaps = false;

	Controller.LoadPlayerControllerBindings();

	OnOpen = LobbyOpen;
	OnClose = LobbyClose;
	OnCanClose = CanClose;
	OnXControllerEvent = LobbyOnXControllerEvent;
	OnKeyEvent = LobbyOnKeyEvent;

	OnAButtonEvent = OnAButton;
	OnBButtonEvent = OnBButton;
	OnXButtonEvent = OnXButton;
	OnYButtonEvent = OnYButton;

	styLinePlayerNum = Controller.GetStyle("TextLabel");

	for (slot=0; slot<PlayerSlots.Length; slot++)
	{
		PlayerSlots[slot].OnClick = PlayerSlotClick;
	}

	PlayerSlots[0].SetPlayerSlot(0);
	PlayerSlots[1].SetPlayerSlot(1);
	PlayerSlots[2].SetPlayerSlot(2);
	PlayerSlots[3].SetPlayerSlot(3);

	lblProfileName[0].bUseTextColorForStyle = true;
	lblProfileName[1].bUseTextColorForStyle = true;
	lblProfileName[2].bUseTextColorForStyle = true;
	lblProfileName[3].bUseTextColorForStyle = true;

	// fill in the text fields
	CurrentMissionIndex = class'Gameplay.gbxMPMissionList'.static.FindMapIndex(PlayerOwner().Level.GetLevelFileName());
//	MissionDisplay.SetMission( MissionDisplay );

	imgMission.Image = Controller.GUITexturePool.AllocRenderMaterial();
	Controller.GUITexturePool.GetTexture(imgMission.Image, class'Gameplay.gbxMPMissionList'.static.GetMissionImageName(CurrentMissionIndex));
	ResetMissionTitle();
	lblDescription.SetCaption(class'Gameplay.gbxMPMissionList'.static.GetBriefing(CurrentMissionIndex));

//	txtChatBox.TabOrder = slot++;

	UpdateDisplayArray();
	RemapComponents();

	hBtnA.SetFocus(None);

	UpdatePlayerMarkerPositions();
	
	class'GameService.GameService'.static.UpdateGameData(class'Gameplay.gbxMPMissionList'.static.GetMap(CurrentMissionIndex));

	InitExecution();

	MakeAmbientSoundHappen();
}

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

function ResetMissionTitle()
{
	lblMissionTitle.SetCaption(class'Gameplay.gbxMPMissionList'.static.GetMissionName(CurrentMissionIndex, true));
}

function bool CanClose(optional Bool bCancelled) {return false;}
function LobbyOpen()
{
	SetTimer(0.15, true);
	Timer();
}
function LobbyClose(optional Bool bCancelled)
{
	Controller.GUITexturePool.FreeRenderMaterial(imgMission.Image);
	Controller.GUITexturePool.MarkAsUnneeded(class'Gameplay.gbxMPMissionList'.static.GetMissionImageName(CurrentMissionIndex));

	KillTimer();

	PlayerOwner().PlaySound(CountdownFinishedSound, SLOT_Interact, 1.0, false );
}

function OnChat(PlayerReplicationInfo ChattingPRI, string Message)
{
	local string FormattedMessage;

	FormattedMessage = class'SayMessagePlus'.static.AssembleString(PlayerOwner().myHud, 0, ChattingPRI, Message);
	txtChatBox.AddText(FormattedMessage);
}

function SetupAButtonCaptions(string capBothReady, string capNotReady)
{
	local int marker, marker1;

	marker = FindPlayerMarkerForController(Controller.GetControllerIndexForPlayer(0));
	if (marker != -1)
	{
		if (PlayerMarkers[marker].IsAttached())
		{
			marker1 = FindPlayerMarkerForController(Controller.GetControllerIndexForPlayer(1));
			if (marker1 != -1)
			{
				if (PlayerMarkers[marker1].IsAttached())
				{
					SetupAButton(capBothReady);
				}
				else
				{
					SetupAButton(capNotReady);
				}
			}
			else
			{
				SetupAButton(capBothReady);
			}
		}
		else
		{
			hbtnA.EnableControl(true);
			SetupAButton(capNotReady);
		}
	}
}

function Timer()
{
	local PlayerReplicationInfo pri;
	local int slot, marker;
	local bool bChanged;

	Controller.LoadPlayerControllerBindings();
	bChanged = false;

	if (MyMaxPlayers != PlayerOwner().GameReplicationInfo.MaxPlayers)
	{
		GUILog("Mystery slot would have happened!");
		UpdateDisplayArray();
	}

	// reset the touched state so we can remove players that left
	for (slot=0; slot<PlayerMarkers.Length; slot++)
	{
		PlayerMarkers[slot].bTouched = false;
	}

	// iterate the list of player replication infos and add/update them
	ForEach PlayerOwner().DynamicActors(class'PlayerReplicationInfo', pri)
	{
		slot = FindPlayerMarker(pri);
		if (slot == -1)
		{
			if (AddNewPlayer(pri))
				bChanged = true;
		}
		else
		{
			PlayerMarkers[slot].SetPlayer(pri);
		}
	}

	// remove any untouched players
	for (slot=0; slot<PlayerMarkers.Length; slot++)
	{
		if (!PlayerMarkers[slot].bTouched)
		{
			RemovePlayer(PlayerMarkers[slot].MyPlayer);
			bChanged = true;
		}
	}

	if (bChanged)
	{
		UpdatePlayerMarkerPositions();
	}

	if (hbtnY.Caption == "")
	{
		// if we're in live mode, enable the y button
		if (PlayerOwner().Level.AuthMode == AM_Live)
		{
			SetupYButton(StrPlayers);
		}
	}

	marker = FindPlayerMarkerForController(Controller.GetControllerIndexForPlayer(0));
	if (marker != -1)
	{
		if (PlayerMarkers[marker].IsAttached())
		{
			SetupBButton(StrUnReady);
		}
		else
		{
			// TODO PARIS REMOVEME
			if (PlayerOwner().bIsDemo)
				SetupBButton();
			else
				SetupBButton(StrMenu);
		}
	}
}

function int GetAttachmentSlotForLocalPlayer(int localControllerNum)
{
	local int marker;
	marker = FindPlayerMarkerForController(localControllerNum);

	if (marker == -1)
		return -1;

	return PlayerMarkers[marker].MyPlayerSlot;
}

function DrawPlayerCursor(Canvas C, int localPlayerNum)
{
	local int marker, slot, X, Y, XL, nXL, nYL, localControllerNum;
	local float yOfs;
	local string s;

	localControllerNum = Controller.GetControllerIndexForPlayer(localPlayerNum);
	if (localControllerNum == -1)
	{
//		GUILog("Invalid player->controller");
		return;
	}

	// make sure this controller has a marker
	marker = FindPlayerMarkerForController(localControllerNum);
	if (marker == -1)
	{
//		GUILog("Invalid marker");
		return;
	}

	// if this is P2 or P1 on a client, don't draw if they're attached
	if (((localPlayerNum == 1) || (IsA('gbx_MPLobbyClient'))) && PlayerMarkers[marker].IsAttached())
	{
//		GUILog("2P is attached");
		return;
	}

	slot = GetAttachmentSlotForLocalPlayer(localControllerNum);
	// get the position/size from the slot we're attached to
	X = 0;
	Y = PlayerSlots[slot].VerticalOffset(1.0);
	XL = PlayerSlots[slot].HorizontalOffset(1.0);

	// nudge P1 down if P2 is on the same slot
	if ((localControllerNum == Controller.GetControllerIndexForPlayer(0)) && (slot == GetAttachmentSlotForLocalPlayer(Controller.GetControllerIndexForPlayer(1))))
	{
		yOfs = 2*Controller.CanvasScaleY;
	}

	C.DrawColor = Controller.BackgroundBoxColor;
	C.SetPos(X+1, Y + yOfs - (2*Controller.CanvasScaleY)+1);
	C.DrawTileTiledClip(	Texture't_interface_mb.hud.interface_comp', 
							XL, 5 * Controller.CanvasScaleY, 
							284, 128, 128, 128,
							32, 32);

	C.DrawColor = class'gbxMP.WargameMultiplayerScoreboard'.default.PlayerColors[ PlayerMarkers[marker].GetClientIndex() ];
	C.SetPos(X, Y + yOfs - (2*Controller.CanvasScaleY));
	C.DrawTileTiledClip(	Texture't_interface_mb.hud.interface_comp', 
							XL, 5 * Controller.CanvasScaleY, 
							284, 128, 128, 128,
							32, 32);

	if (!Controller.bIsConsole || PlayerMarkers[marker].IsAttached())
		return;

	s = PlayerMarkers[marker].GetPlayerNumString();
	if (s != "")
	{
		styLinePlayerNum.TextSize(C, eMenuState.MSAT_Focused, s, nXL, nYL);
			X = HorizontalOffset(0.0375);
		if (localPlayerNum == 1)
			X += nXL + 8 * Controller.CanvasAspectScale;

		styLinePlayerNum.SetOverrideColor(C.DrawColor);
		styLinePlayerNum.DrawText(C, MSAT_Focused, X, Y - nYL, nXL, nYL, TXTA_Left, s);
		styLinePlayerNum.ClearOverrideColor();
	}
}


function bool ScreenOnDrawPre(Canvas C)
{
	local float xLeft,xPos, yPos, XL, YL;

	Controller.CanvasIconSize(IconBackUSA, XL, YL, TEAM_ICON_SCALE, TEAM_ICON_SCALE);

	xPos = HorizontalOffset(0.54) - 0.5*XL;
	xLeft = -0.03 * ActualWidth();

	C.Style = EMenuRenderStyle.MSTY_Alpha;
	C.DrawColor = Controller.BackgroundBoxColor;

	// draw the backdrop
	yPos = VerticalOffset(0.20);	// NOMERGE yPos = VerticalOffset(0.28);
	DrawBackground(C, xLeft, yPos - 0.5*YL, xPos - xLeft, YL);

	yPos = VerticalOffset(0.34);	// NOMERGE yPos = VerticalOffset(0.42);
	DrawBackground(C, xLeft, yPos - 0.5*YL, xPos - xLeft, YL);

	lblDescription.DrawComponentBackground(C, 2.0, 2.0);

	// draw the usa/german icons
	IconBackUSA.DrawColor.A = 255;
	IconUSA.DrawColor.A = 255;
	IconBackGerman.DrawColor.A = 255;
	IconGerman.DrawColor.A = 255;

	yPos = VerticalOffset(0.20);	// NOMERGE yPos = VerticalOffset(0.28);
	C.DrawCanvasIconComposite(	xPos, yPos,
						TEAM_ICON_SCALE * Controller.CanvasAspectScale,
						TEAM_ICON_SCALE * Controller.CanvasScaleY,
						IconUSA, IconBackUSA );

	yPos = VerticalOffset(0.34);	// NOMERGE yPos = VerticalOffset(0.42);
	C.DrawCanvasIconComposite(	xPos, yPos,
						TEAM_ICON_SCALE * Controller.CanvasAspectScale,
						TEAM_ICON_SCALE * Controller.CanvasScaleY,
						IconGerman, IconBackGerman );

	IconBackUSA.DrawColor.A = default.IconBackUSA.DrawColor.A;
	IconUSA.DrawColor.A = default.IconUSA.DrawColor.A;
	IconBackGerman.DrawColor.A = default.IconBackGerman.DrawColor.A;
	IconGerman.DrawColor.A = default.IconGerman.DrawColor.A;

	return Super.ScreenOnDrawPre(C);
}

function bool ScreenOnDraw(Canvas C)
{
	DrawPlayerCursor(C, 1);
	DrawPlayerCursor(C, 0);

	if (Controller.bIsConsole)
	{
		DrawAttachedPlayerStatusIcon(C, 2, lblProfileName[2], false);
		DrawAttachedPlayerStatusIcon(C, 3, lblProfileName[3], true);
	}

	return Super.ScreenOnDraw(C);
}

function int GetRoleForPlayerSlot(int slot, int iconNum)
{
	// CEK: the magic numbers below are fine as that's how the maps are designed.
	if (!bAlways4PLobbyStyle && (MyMaxPlayers <= 2))
	{
		if (IconNum == 0)
			return 0;// hax for assault
		else
			return 1;// hax for base
	}
	else
	{
		if ((slot == 0) || (slot == 2))
		{
			return 0;// hax for assault
		}
		else
		{
			return 1;// hax for base
		}
	}
}

function UpdateDisplayArray()
{
	MyMaxPlayers = PlayerOwner().GameReplicationInfo.MaxPlayers;

	if (!bAlways4PLobbyStyle && (MyMaxPlayers <= 2))
	{
		PlayerSlots[1].Hide();
		PlayerSlots[3].Hide();
		lblProfileName[2].Hide();
		lblProfileName[3].Hide();

		PlayerSlots[0].WinTop = 0.26;
		PlayerSlots[2].WinTop = 0.40;
	}
	else
	{
		PlayerSlots[1].Show();
		PlayerSlots[3].Show();
		lblProfileName[2].Show();
		lblProfileName[3].Show();

		PlayerSlots[0].WinTop = default.PlayerSlots[0].WinTop;
		PlayerSlots[2].WinTop = default.PlayerSlots[2].WinTop;
	}

	PlayerSlots[0].SetPlayerSlot(0);
	PlayerSlots[1].SetPlayerSlot(1);
	PlayerSlots[2].SetPlayerSlot(2);
	PlayerSlots[3].SetPlayerSlot(3);

	MapControls();
}

// =======================================================================================================================================================
// Marker focus/attachment
// =======================================================================================================================================================
function BindMarkerToSlot(gbx_MPLobbyPlayerMarker marker)
{
	PlayerSlots[marker.MyPlayerSlot].BindMarker(marker, marker.MyMarkerPos);
}

function AttachMarkerToSlot(gbx_MPLobbyPlayerMarker marker)
{
	local int i;

	if (marker.IsAttached())
	{
		PlayerSlots[marker.MyPlayerSlot].SetPlayer(marker.MyPlayer);
	}
	else
	{
		for (i=0; i<PlayerSlots.Length; i++)
		{
			if (marker.MyPlayer == PlayerSlots[i].MyPlayer)
			{
				PlayerSlots[i].SetPlayer(None);
			}
		}
	}
}

// =======================================================================================================================================================
// Player marker list management
// =======================================================================================================================================================
function bool AddNewPlayer(PlayerReplicationInfo PRI)
{
	local int i;

	for (i=0; i<PlayerMarkers.Length; i++)
	{
		if (None == PlayerMarkers[i].MyPlayer)
		{
			return PlayerMarkers[i].SetPlayer(PRI);
		}
	}

	return false;
}

function RemovePlayer(PlayerReplicationInfo PRI)
{
	local int slot;

	slot = FindPlayerMarker(PRI);
	if (slot != -1)
	{
		// remove from the known players list
		PlayerMarkers[slot].SetPlayer(None);
	}
}

function int FindPlayerMarker(PlayerReplicationInfo PRI)
{
	local int i;
	
	for (i=0; i<PlayerMarkers.Length; i++)
	{
		if (PRI == PlayerMarkers[i].MyPlayer)
			return i;
	}

	return -1;
}

function int FindPlayerMarkerForController(int inControllerIndex)
{
	local int i;
	
	for (i=0; i<PlayerMarkers.Length; i++)
	{
		if (PlayerMarkers[i].IsController(inControllerIndex))
			return i;
	}

	return -1;
}

function int GetPlayerMarkerAttachedToSlot(int slot)
{
	local int marker;
	for (marker=0; marker<PlayerMarkers.Length; marker++)
	{
		if ((PlayerMarkers[marker].MyPlayer != None) && (PlayerMarkers[marker].MyPlayerSlot == slot) && PlayerMarkers[marker].IsAttached())
		{
			return marker;
		}
	}

	return -1;
}

function SetPlayerNameForPlayerMarkerLabel(int labelIndex, int localPlayerIndex, optional int clientIndex, optional string PlayerName, optional string GamerTag)
{
	if (PlayerName == "")
	{
		SetupPlayerStatusInfo(labelIndex, localPlayerIndex, StrSlotEmpty);
		lblProfileName[labelIndex].TextColor = class'gbxMP.WargameMultiplayerScoreboard'.default.PlayerColors[4];
	}
	else
	{
		SetupPlayerStatusInfo(labelIndex, localPlayerIndex, PlayerName, GamerTag);

		lblProfileName[labelIndex].TextColor = class'gbxMP.WargameMultiplayerScoreboard'.default.PlayerColors[clientIndex];
		lblProfileName[labelIndex].TextColor.A = 255;
	}
}

function UpdatePlayerMarkerPositions()
{
	local int i, used;
	
	// reset the markers
	for (i=0; i<PlayerMarkers.Length; i++)
	{
		PlayerMarkers[i].MyMarkerPos = LMP_None;
		SetPlayerNameForPlayerMarkerLabel(i, -1);
	}

	// set the local ones to their controller index
	used = 0;
	for (i=0; i<PlayerMarkers.Length; i++)
	{
		if (PlayerMarkers[i].bIsLocal)
		{
			PlayerMarkers[i].SetMarkerPos(ELobbyMarkerPos(PlayerMarkers[i].GetMarkerController()));

			// update the caption
			if (PlayerMarkers[i].MyPlayer != None)
			{
   				SetPlayerNameForPlayerMarkerLabel(used, used, PlayerMarkers[i].GetClientIndex(), PlayerMarkers[i].MyPlayer.GetHumanReadableName(), PlayerMarkers[i].MyPlayer.GamerTag);
			}
			used++;
		}
	}

	// now set the remotes in order
	for (i=0; i<PlayerMarkers.Length; i++)
	{
		if (PlayerMarkers[i].MyMarkerPos == LMP_None)
		{
			PlayerMarkers[i].SetMarkerPos(ELobbyMarkerPos(used));

			// update the caption
			if (PlayerMarkers[i].MyPlayer != None)
			{
			    SetPlayerNameForPlayerMarkerLabel(used, -1, PlayerMarkers[i].GetClientIndex(), PlayerMarkers[i].MyPlayer.GetHumanReadableName(), PlayerMarkers[i].MyPlayer.GamerTag);
			}

			used++;
		}
	}
}

function bool GetPlayerCounts(out int plUSA, out int plGerman)
{
	local int i;
	local bool bAllReady;

	bAllReady = true;
	plUSA = 0;
	plGerman = 0;

	for (i=0; i<PlayerMarkers.Length; i++)
	{
		if (!PlayerMarkers[i].InUse())
			continue;

		if (PlayerMarkers[i].IsTeamGerman())
			plGerman++;
		else if (PlayerMarkers[i].IsTeamUSA())
			plUSA++;

		if (!PlayerMarkers[i].IsAttached())
			bAllReady = false;
	}

	return bAllReady;
}

function bool ShouldShowControllerInfo(int inPlayerIndex)
{
	return (inPlayerIndex < MyMaxPlayers);
}

// =======================================================================================================================================================
// Slot cycling
// =======================================================================================================================================================
function OnChooseSlot(int marker, int slot)
{
	Controller.PlayClickSound(EClickSound.CS_Change);
}

function int GetPrevSlot(int start)
{
	local int slot;

	slot = start;
	while(true)
	{
		slot--;
		if (slot < 0)
			slot = PlayerMarkers.Length-1;

		if (PlayerSlots[slot].InUse())
			break;
		if (slot == start)
			break;
	}

	return slot;
}
function int GetNextSlot(int start)
{
	local int slot;

	slot = start;
	while(true)
	{
		slot++;
		if (slot > PlayerMarkers.Length-1)
			slot = 0;

		if (PlayerSlots[slot].InUse())
			break;
		if (slot == start)
			break;
	}

	return slot;
}
function int GetTeamChangeSlot(int start)
{
	switch(start)
	{
	case 0:
	case 1:
		start += 2;
		break;

	case 2:
	case 3:
		start -= 2;
		break;
	}

	return start;
}

function int PrevSlot(int marker)
{
	local int slot;

	if (!PlayerMarkers[marker].IsAttached())
	{
		slot = GetPrevSlot( PlayerMarkers[marker].MyPlayerSlot );

		PlayerMarkers[marker].SetPlayerSlot(slot);

		OnChooseSlot(marker, slot);
	}

	return slot;
}

function int NextSlot(int marker)
{
	local int slot;

	if (!PlayerMarkers[marker].IsAttached())
	{
		slot = GetNextSlot( PlayerMarkers[marker].MyPlayerSlot );

		PlayerMarkers[marker].SetPlayerSlot(slot);

		OnChooseSlot(marker, slot);
	}
	return slot;
}

function int ChangeTeam(int marker)
{
	local int slot;

	if (!PlayerMarkers[marker].IsAttached())
	{
		slot = GetTeamChangeSlot(PlayerMarkers[marker].MyPlayerSlot);

		PlayerMarkers[marker].SetPlayerSlot( slot );
		OnChooseSlot(marker, slot);
	}

	return slot;
}

// =======================================================================================================================================================
// Input Handling
// =======================================================================================================================================================
function bool LobbyOnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	local int marker;

	marker = FindPlayerMarkerForController(Controller.ControllerId);
	GUILog("LobbyOnXControllerEvent marker=" $marker $" controller=" $Controller.ControllerId);

	if (marker != -1)
	{
		if ((iCode == XC_PadUp) || (iCode == XC_PadDown))
		{
			if (iCode == XC_PadUp)
				PrevSlot(marker);
			else
				NextSlot(marker);

			return true;
		}
/*
		else if ((iCode == XC_PadLeft) || (iCode == XC_PadRight))
		{
			ChangeTeam(marker);
			return true;
		}
*/
	}

	return SAB_OnXControllerEvent(Id, iCode);
}

// 37=left
// 38=up
// 39=right
// 40=down
// 32=space
function bool LobbyOnKeyEvent(out byte Key,out byte State,float delta)
{
	local int marker;

	if (!editText.bHasfocus && (State == 1))
	{
		marker = FindPlayerMarkerForController(Controller.ControllerId);
		GUILog("LobbyOnKeyEvent marker=" $marker $" controller=" $Controller.ControllerId);

		if (marker != -1)
		{
			if (Key == 38)
			{
				PrevSlot(marker);
				return true;
			}
			else if (Key == 40)
			{
				NextSlot(marker);
				return true;
			}
/*
			else if ((Key == 37) || (Key == 39))
			{
				ChangeTeam(marker);
				return true;
			}
*/
			else if (Key == 32)
			{
				if (!PlayerMarkers[marker].IsAttached())
					PlayerMarkers[marker].AttachToSlot(true);
				else
					PlayerMarkers[marker].AttachToSlot(false);

				return true;
			}
		}
	}

	return SAB_KeyEvent(Key, State, delta);
}

function bool PlayerSlotClick(GUIComponent Sender)
{
	local gbx_MPLobbyPlayer selPlayer;
	local int marker;
	
	if (Controller.bIsConsole) return false;

	selPlayer = gbx_MPLobbyPlayer(Sender);
	if (selPlayer != None)
	{
		marker = FindPlayerMarkerForController(Controller.ControllerId);
		GUILog("PlayerSlotClick marker=" $marker $" controller=" $Controller.ControllerId);
		if (marker != -1)
		{
			if (PlayerMarkers[marker].MyPlayerSlot == selPlayer.MyPlayerSlot)
			{
				// toggle the attach state if we clicked the focused slot
				if (!PlayerMarkers[marker].IsAttached())
					PlayerMarkers[marker].AttachToSlot(true);
				else
					PlayerMarkers[marker].AttachToSlot(false);
			}
			else if (!PlayerMarkers[marker].IsAttached())
			{
				// move the slot if we aren't attached
				PlayerMarkers[marker].SetPlayerSlot(selPlayer.MyPlayerSlot);
			}

			OnChooseSlot(marker, selPlayer.MyPlayerSlot);
		}

		return true;
	}

	return false;
}


// X button is for removing a player from a slot, server only
function OnXButton();

// A button attaches a player to a slot, will begin game on server.
function OnAButton()
{
	local int marker;

	marker = FindPlayerMarkerForController(Controller.ControllerId);
	if (marker != -1)
	{
		PlayerMarkers[marker].AttachToSlot(true);
	}
}

// B button pulls a player back out of their slot, quits if they're already out of their slot
function OnBButton()
{
	local int marker;

	marker = FindPlayerMarkerForController(Controller.ControllerId);
	if (marker != -1)
	{
		if (PlayerMarkers[marker].IsAttached())
			PlayerMarkers[marker].AttachToSlot(false);
		else
		{
			Controller.PlayClickSound(EClickSound.CS_Back);
			Controller.OpenMenu(class'GameEngine'.default.PopupMPMenuClass, "NOCLOSEALL");
		}
	}
}

// Y button will open the players list if in a Live game.
function OnYButton()
{
	local int marker;

	// unready this player
	marker = FindPlayerMarkerForController(Controller.ControllerId);
	if (marker != -1)
	{
		if (PlayerMarkers[marker].IsAttached())
			PlayerMarkers[marker].AttachToSlot(false);
	}

	class'gbx_LivePlayersList'.static.LaunchPlayersList(Controller, Controller.FindPlayerForControllerIndex(Controller.ControllerId));
}


// =======================================================================================================================================================
// Countdown stuff
// =======================================================================================================================================================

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

defaultproperties
{
	// usa = 1,2
	Begin Object Class=gbx_MPLobbyPlayer Name=cPlayerSlot1
		WinTop=0.15// NOMERGE 0.23
		RenderWeight=0.4
	End Object
	Begin Object Class=gbx_MPLobbyPlayer Name=cPlayerSlot2
		WinTop=0.21// NOMERGE 0.29
		RenderWeight=0.4
	End Object

	// german = 3,4
	Begin Object Class=gbx_MPLobbyPlayer Name=cPlayerSlot3
		WinTop=0.29// NOMERGE 0.37
		RenderWeight=0.4
	End Object
	Begin Object Class=gbx_MPLobbyPlayer Name=cPlayerSlot4
		WinTop=0.35// NOMERGE 0.43
		RenderWeight=0.4
	End Object


	PlayerSlots(0)=cPlayerSlot1
	PlayerSlots(1)=cPlayerSlot2
	PlayerSlots(2)=cPlayerSlot3
	PlayerSlots(3)=cPlayerSlot4

	// player markers
	Begin Object Class=gbx_MPLobbyPlayerMarker Name=cPlayerMarker
	End Object
	PlayerMarkers(0)=cPlayerMarker
	PlayerMarkers(1)=cPlayerMarker
	PlayerMarkers(2)=cPlayerMarker
	PlayerMarkers(3)=cPlayerMarker

	// mission display
	// mission pic
	Begin Object Class=GUIImage Name=cLobbyimgMission
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		ImageAlign=IMGA_Center
		WinWidth=0.40
		WinHeight=0.27
		WinLeft=0.55
		WinTop=0.135// NOMERGE 0.215
	End Object
	imgMission=cLobbyimgMission
	Begin Object Class=GUILabel Name=clblLobbyHeaderMission
		StyleName="MenuOptionCaption"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bTabStop=false
		WinWidth=0.900000
		WinHeight=0.050000
		WinLeft=0.05
		WinTop=0.080000// NOMERGE 0.160000
	End Object
	lblMissionTitle=clblLobbyHeaderMission

	Begin Object Class=GUILabel Name=cLobbyDescMission
		StyleName="TextLabel"
		TextAlign=TXTA_Left
		DrawMenuState=1
		WinWidth=0.70
		WinHeight=0.22000
		WinLeft=0.15
		WinTop=0.42// NOMERGE 0.50
		bNeverFocus=true
		bMultiLine=true
		bTransparent=true
		bForceCaps=true
	End Object
	lblDescription=cLobbyDescMission

	// player name labels
	lblProfileName(2)=clblPlayerName3_Alt// NOMERGE
	lblProfileName(3)=clblPlayerName4_Alt// NOMERGE

	bAllowedAsLast=true
	bRequireFullScreen=true

	StrUSA="USA"
	StrGerman="German"
	StrSlotEmpty="< No Player >"
	StrMenu="Back"

	StrCountdown="Mission Begins in: %time%"

	ScreenTitle="Choose Team"
    StringProfile="Player:"

	MyMaxPlayers=4

	IconUSA=(Icon=Texture't_interface_mb.hud.interface_comp',U=276,V=99,UL=29,VL=29,DrawColor=(R=128,G=128,B=128,A=200),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)
	IconGerman=(Icon=Texture't_interface_mb.hud.interface_comp',U=305,V=99,UL=29,VL=29,DrawColor=(R=0,G=0,B=0,A=200),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)

//	IconBackUSA=(Icon=Texture't_interface_mb.hud.interface_comp',U=192,V=131,UL=46,VL=46,DrawColor=(R=53,G=73,B=14,A=200),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)
//	IconBackGerman=(Icon=Texture't_interface_mb.hud.interface_comp',U=192,V=131,UL=46,VL=46,DrawColor=(R=128,G=0,B=0,A=200),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)
	IconBackUSA=(Icon=Texture't_interface_mb.hud.interface_comp',U=192,V=131,UL=46,VL=46,DrawColor=(R=44,G=52,B=24,A=255),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)
	IconBackGerman=(Icon=Texture't_interface_mb.hud.interface_comp',U=192,V=131,UL=46,VL=46,DrawColor=(R=90,G=28,B=21,A=255),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)

	IconRole(0)=(Icon=Texture't_interface_mb.hud.interface_comp',U=132,V=93,UL=40,VL=36,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.7,ScaleY=0.7,PivotU=0.5,PivotV=0.5)	// SIT_UNIT_MOVE (icon_team_move)
	IconRole(1)=(Icon=Texture't_interface_mb.hud.interface_comp',U=214,V=105,UL=40,VL=24,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.6,ScaleY=0.6,PivotU=0.5,PivotV=0.5)	// SIT_UNIT_FIRE (icon_team_fire)
	IconRole(2)=(Icon=Texture't_interface_mb.hud.interface_comp',U=176,V=106,UL=40,VL=23,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.7,ScaleY=0.7,PivotU=0.5,PivotV=0.5)	// SIT_UNIT_TANK (icon_team_tank)

	CountdownProgressSound=Sound'MP_MISC.COUNTDOWN'
	CountdownFinishedSound=Sound'MP_MISC.COUNTDOWN_END'

	bAlways4PLobbyStyle=true
}