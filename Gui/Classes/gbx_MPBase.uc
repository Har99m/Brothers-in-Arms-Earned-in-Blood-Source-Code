class gbx_MPBase extends gbx_ScreenABXY
	abstract;

var Automated GUIEditBox						editText;
var automated GUIScrollTextBox					txtChatBox;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i;

	Super.InitComponent(MyController, MyOwner);

	txtChatBox.MyScrollText.SetStyle("TextLabel");
	txtChatBox.SetContent("");

	i = 0;
	hBtnA.TabOrder = i++;
	hBtnB.TabOrder = i++;
	hBtnX.TabOrder = i++;
	hBtnY.TabOrder = i++;
	editText.TabOrder = i++;
	editText.MaxWidth = 399;

	SetupChat();

	if (!PlayerOwner().Level.IsMenuMap())
		Controller.WantMusicNow();
}

static function GetPlayerList(PlayerController MyPC, out array<PlayerReplicationInfo> players, optional bool bWantRemotePlayers, optional bool bNoClear)
{
	local PlayerReplicationInfo pri;
	local GameReplicationInfo GRI;
	local PlayerController PC;
	local int i,used;
	local bool bPlayerIsLocal;

	if (!bNoClear)
		players.Length = 0;

	GRI = MyPC.GameReplicationInfo;

	for (i=0; i<GRI.PRIArray.Length; i++)
	{
		pri = GRI.PRIArray[i];
		if ( pri != None && !pri.bBot )
		{
			PC = class'gbx_MPLobbyPlayer'.static.FindPlayerControllerForPRI(MyPC, pri);
			bPlayerIsLocal = (PC != None) && (Viewport(PC.Player) != None);

			if (bWantRemotePlayers == !bPlayerIsLocal)
			{
				used = players.Length;
				players.Length = used + 1;
				players[used] = pri;
			}
		}
	}
}

function SetupPlayerNames()
{
	local array<PlayerReplicationInfo> players;
	local int i,used,iClientNum;
	local bool bIsSkirmish;

	bIsSkirmish = PlayerOwner().GameReplicationInfo.GameType == GT_Skirmish;

	used = 0;
	for (i=0; i<lblProfileName.Length; i++)
	{
		SetPlayerNameForPlayerMarkerLabel(i, -1);
	}

	GetPlayerList(PlayerOwner(), players);
	for (i=0; i<players.Length; i++)
	{
		if (!bIsSkirmish && (players[i].bIsSpectator || players[i].bWaitingPlayer || players[i].bOnlySpectator))
			iClientNum = 4;	// "4" is the "no-player/dimmed" color
		else
			iClientNum = players[i].LobbyClientNum - 1;

		SetPlayerNameForPlayerMarkerLabel(used, used, iClientNum, players[i].GetHumanReadableName(), players[i].GamerTag);
		used++;
	}


	GetPlayerList(PlayerOwner(), players, true);
	for (i=0; i<players.Length; i++)
	{
		if (!bIsSkirmish && (players[i].bIsSpectator || players[i].bWaitingPlayer || players[i].bOnlySpectator))
			iClientNum = 4;	// "4" is the "no-player/dimmed" color
		else
			iClientNum = players[i].LobbyClientNum - 1;

		SetPlayerNameForPlayerMarkerLabel(used, -1, iClientNum, players[i].GetHumanReadableName(), players[i].GamerTag);
		used++;
	}
}

function SetPlayerNameForPlayerMarkerLabel(int labelIndex, int localPlayerIndex, optional int clientIndex, optional string PlayerName, optional string GamerTag)
{
//	GUILog("SetPlayerNameForPlayerMarkerLabel label=" $labelIndex $",player=" $localPlayerIndex $",client=" $clientIndex $",name=" $PlayerName $",gamertag=" $GamerTag);
	if (PlayerName == "")
	{
		SetupPlayerStatusInfo(labelIndex, localPlayerIndex, class'gbx_MPLobby'.Default.StrSlotEmpty);
		lblProfileName[labelIndex].TextColor = class'gbxMP.WargameMultiplayerScoreboard'.default.PlayerColors[4];
	}
	else
	{
		SetupPlayerStatusInfo(labelIndex, localPlayerIndex, PlayerName, GamerTag);

		lblProfileName[labelIndex].TextColor = class'gbxMP.WargameMultiplayerScoreboard'.default.PlayerColors[clientIndex];
		lblProfileName[labelIndex].TextColor.A = 255;
	}
}

function string GetPlayerStatusCaption(int inPlayerIndex)
{
	local string StoredUbiComUserName;

	if (ShouldShowControllerInfo(inPlayerIndex))
	{	
		if (PlayerStatus[inPlayerIndex].MyPlayerIndex == -1)
		{
			return StringProfile @ PlayerStatus[inPlayerIndex].MyDisplayName;
		}

		if (Controller.bIsConsole)
		{
		    if ( (PlayerStatusDisplayStyle == CD_Signin) || ((PlayerStatusDisplayStyle == CD_Default) 
		            && (class'gbx_ScreenABXY'.default.DefPlayerStatusDisplayStyle == CD_Signin))           )
		    {
			    return GetSigninCaption(inPlayerIndex);
		    }
        }

		//PlayerMarkers[i].MyPlayer)

        if (class'GameService.GameService'.static.IsInLobby())
        {
            class'GameService.GameService'.static.GetUserName(StoredUbiComUserName);
            return StringProfile @ StoredUbiComUserName;
        }
        else
    		return StringProfile @ class'gbx_ProfileManager'.Static.GetProfileForController(self, inPlayerIndex);
	}

	return "";
}


function bool ScreenOnDrawPre(Canvas C)
{
	if (!Controller.bIsConsole)
	{
		if (bVisible)
		{
			DrawBars(C, 0.10);

			if (editText.bVisible)
			{
				if (editText.bHasFocus)
					C.SetDrawColor(180,180,160,255);
				else
					C.SetDrawColor(100,100,80,255);

				editText.DrawComponentBackground(C);
			}
		}

		return false;
	}
	else
	{
		return Super.ScreenOnDrawPre(C);
	}
}

function EnableChat(bool bEnable)
{
	editText.EnableControl(bEnable);
	editText.SetVisibility(bEnable);
	txtChatBox.EnableControl(bEnable);
	txtChatBox.SetVisibility(bEnable);
}

function ProcessChatCommand(string text)
{
	GUILog("ProcessChatCommand: " $text);
	PlayerOwner().ConsoleCommand("say " $ text);
}

function SetupChat()
{
	local array<string> Messages;
	local int i;

	// Pre-populate the chat box with any messages still in the HUD chat queue. This allows users to continue conversations in debriefing.
	PlayerOwner().myHud.GetConsoleMessagesOldestFirst(Messages);

	for (i = 0; i < Messages.Length; i++)
	{
		// The HUD messages are pre-formatted to include player names (and possibly teams) so there is no need to re-format them here.
		// Instead just add them manually to the list box.
		txtChatBox.AddText(Messages[i]);
	}
}

function OnChat(PlayerReplicationInfo ChattingPRI, string Message)
{
	local string FormattedMessage;

	FormattedMessage = class'SayMessagePlus'.static.AssembleString(PlayerOwner().myHud, 0, ChattingPRI, Message);
	txtChatBox.AddText(FormattedMessage);
}

function bool SAB_KeyEvent(out byte Key,out byte State,float delta)
{
	if (editText.bHasfocus)
	{
		if ((Key == 13) && (State == 1))
		{
			ProcessChatCommand(editText.GetText());
			editText.SetText("");
		}
		else if ((Key == 27) && (State == 3))	// IK_Escape, IST_Release
		{
			if (editText.GetText() == "")
				return Super.SAB_KeyEvent(Key, State, delta);
			else
				editText.SetText("");
		}

		return false;
	}

	return Super.SAB_KeyEvent(Key, State, delta);
}

defaultproperties
{
	// LAYOUT OVERRIDES NOMERGE
	lblScreenTitle=cCMB_ScreenTitle_Alt
	hbtnA=cMP_hbtnA_Alt
	hbtnB=cMP_hbtnB_Alt
	hbtnX=cMP_hbtnX_Alt
	hbtnY=cMP_hbtnY_Alt

	lblProfileName(0)=clblProfile1_Alt
	lblProfileName(1)=clblProfile2_Alt
	editText=cChatTextEntryEditBox

	Begin Object Class=GUIScrollTextBox Name=ctxtChatBox
		WinWidth=0.9
		WinHeight=0.205
		WinLeft=0.05
		WinTop=0.645
		RenderWeight=0.45
		InitialDelay=0.0
		CharDelay=0.075
		EOLDelay=0.075
		bNoTeletype=true
		bNoTeletypeCursor=true
		bVisibleWhenEmpty=true
		bTabStop=false
	End Object
	txtChatBox=ctxtChatBox
}
