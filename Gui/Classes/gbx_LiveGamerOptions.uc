
class gbx_LiveGamerOptions extends gbx_LiveGamerScreen
	Abstract;

enum EOptionButton
{
	OB_INVITATION_ACCEPT,
	OB_INVITATION_DECLINE,
	OB_INVITATION_SEND,
	OB_INVITATION_CANCEL,
	OB_FRIEND_JOIN_GAME,
	OB_FRIEND_REMOVE,
	OB_FRIEND_REQUEST_SEND,
	OB_FRIEND_REQUEST_ACCEPT,
	OB_FRIEND_REQUEST_DECLINE,
	OB_FRIEND_REQUEST_BLOCK,
	OB_FRIEND_REQUEST_CANCEL,
	OB_VOICE_MUTE,
	OB_VOICE_UNMTE,
	OB_SEND_FEEDBACK,
	OB_PLAY_VOICE_ATTACHMENT,
};

enum EMessageType
{
	MT_INVITATION,
	MT_FRIEND_REQUEST,
};


var gbx_LiveGamerList			GamerList;

var() localized String 			StringCaptionHeader;
var() localized String 			StringCancelFriendRequest;
var() localized String 			StringBlockFriendRequest;
var() localized String 			StringRemoveFriend;
var() localized String 			StringCancelInvite;
var() localized String 			StringDeclineInvite;
var() localized String 			StringDeclineFriendRequest;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local gbx_LiveGamerList.Gamer G;

	Super.InitComponent(MyController, MyOwner);

	GamerList = gbx_LiveGamerList(ParentPage);
	if (!GamerList.GetCurrentGamer(G))
	{
		GUILog("#### Invalid current gamer ####");
		Controller.CloseMenu();
		return;
	}
	
	SetupAButton(StringSelect);
	PagePlayerIndex = GamerList.PagePlayerIndex;
	Setup(G);

	InitOptions();
    SetTimer( 0.33, true );
}

function OpenInsertDisc(optional bool bReplaceMenu)
{
	local gbx_LiveDlgInsertDisc dlg;

	if (bReplaceMenu)
		Controller.ReplaceMenu("GUI.gbx_LiveDlgInsertDisc", CurrentGamer.GameTitle);
	else
		Controller.OpenMenu("GUI.gbx_LiveDlgInsertDisc", CurrentGamer.GameTitle);

	dlg = gbx_LiveDlgInsertDisc(Controller.ActivePage);
	if (dlg == None)
	{
		GUILog("##### Failed to open the Insert Disc dialog #####");
		return;
	}

	dlg.PagePlayerIndex = PagePlayerIndex;
}

function gbx_LiveDlgTravelConfirm OpenTravelConfirm()
{
	local gbx_LiveDlgTravelConfirm dlg;

	Controller.OpenMenu("GUI.gbx_LiveDlgTravelConfirm");

	dlg = gbx_LiveDlgTravelConfirm(Controller.ActivePage);
	if (dlg == None)
	{
		GUILog("##### Failed to open the Travel Confirm dialog #####");
		return None;
	}

	dlg.PagePlayerIndex = PagePlayerIndex;

	return dlg;
}

function SetupAcceptJoin()
{
	// only do this in the menu.  While in gameplay, all of the players already exist in the game.
	if (Controller.bIsConsole && PlayerOwner().Level.IsMenuMap())
	{
		if (class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 1) && Controller.LiveFunc.IsSignedIn(1))
		{
			class'gbx_ProfileManager'.Static.SetupProfiles(self, true);
		}

		// wire up the controllers
		Controller.ApplyControllersToViewports();
	}
}

function bool DoAcceptInvite(optional bool bReplaceMenu)
{
	// tell Live what we're doing (needs done with same or cross-title join)
	if( "SUCCESS" != ConsoleCommand( "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "INVITE ACCEPT GAMERTAG=\"" $ CurrentGamer.Gamertag $ "\"" ) )
	{
		Controller.LiveFunc.LiveErrorMessage("FRIEND_INVITE_ACCEPT_FAILED", true);
		return true;
	}
	else
	{
		// the accept doesn't happen immediately... we can handle this here
		SetupAcceptJoin();
	}

	// tell the user to insert the disc
	if( CurrentGamer.bIsInDifferentTitle != 0 )
	{
		OpenInsertDisc(bReplaceMenu);
	}
	else
	{
		if (bReplaceMenu)
			Controller.ReplaceMenu("GUI.gbx_LiveDlgJoinConnecting");
		else
			Controller.OpenMenu("GUI.gbx_LiveDlgJoinConnecting");
	}

	return !bReplaceMenu;
}

function bool AcceptInviteTravelAnswer(string answer)
{
	if (answer == "YES")
	{
		// logic here:
		// if the insert disc screen is shown, since we passed true, we'll get false back so we don't close the screen immediately
		return DoAcceptInvite(true);
	}

	return true;
}

function bool DoJoinFriend(optional bool bReplaceMenu)
{
	// tell Live what we're doing (needs done with same or cross-title join)
	if( "SUCCESS" != ConsoleCommand( "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "FRIEND JOIN GAMERTAG=\"" $ CurrentGamer.Gamertag $ "\"" ) )
	{
		Controller.LiveFunc.LiveErrorMessage("FRIEND_JOIN_FAILED", true);
		return true;
	}
	else
	{
		// the join doesn't happen immediately... we can handle this here
		SetupAcceptJoin();
	}

	// tell the user to insert the disc
	if( CurrentGamer.bIsInDifferentTitle != 0 )
	{
		OpenInsertDisc(bReplaceMenu);
	}
	else
	{
		if (bReplaceMenu)
			Controller.ReplaceMenu("GUI.gbx_LiveDlgJoinConnecting");
		else
			Controller.OpenMenu("GUI.gbx_LiveDlgJoinConnecting");
	}

	return !bReplaceMenu;
}

function bool JoinFriendTravelAnswer(string answer)
{
	if (answer == "YES")
	{
		// logic here:
		// if the insert disc screen is shown, since we passed true, we'll get false back so we don't close the screen immediately
		return DoJoinFriend(true);
	}

	return true;
}

// =======================================================================================================================================================
// voice attachment stuff
// =======================================================================================================================================================
function gbx_LiveGamerPromptAttachVoice PromptAttachVoice(string cmd, string err, EMessageType messageType)
{
	local gbx_LiveGamerPromptAttachVoice dlg;
	local GUIController C;
	local int index;
	local string test;

	if ( (int(ConsoleCommand("VOICE_IS_COMMUNICATOR_CONNECTED " $GetControllerIndex())) == 1) &&
		 (CurrentGamer.bIsMuted == 0) )
	{
		C = Controller;

		index = PagePlayerIndex;
		switch (messageType)
		{
			case MT_INVITATION:
				C.ReplaceMenu("GUI.gbx_LiveGamerPromptAttachVoiceInvitation");
			break;

			case MT_FRIEND_REQUEST:
				C.ReplaceMenu("GUI.gbx_LiveGamerPromptAttachVoiceFriendRequest");
			break;
		}

		dlg = gbx_LiveGamerPromptAttachVoice(C.ActivePage);
		if (dlg == None)
		{
			GUILog("##### Failed to open the voice attach dialog #####");
			return None;
		}

		dlg.PagePlayerIndex = index;
		dlg.FinishedCommand = cmd;
		dlg.FinishedErr = err;
		dlg.SetUp(CurrentGamer);

		return dlg;
	}
	else
	{
		if( "SUCCESS" != ConsoleCommand(cmd) )
		{
			Controller.LiveFunc.LiveErrorMessage(err, true);
		}
		else
		{
			do
			{
				test = ConsoleCommand("XLIVE FRIENDS USER=" $ PagePlayerIndex @ "PUMP_VOICE_UPLOAD");
			} until(test != "SUCCESS");

			if (test != "COMPLETE")
			{
				Controller.LiveFunc.LiveErrorMessage(err, true, "XONLINE_E_FRIENDS_LIST_ERROR");
			}
			else
			{
				Controller.CloseMenu(false);
			}
		}
	}

	return None;
}

function LaunchVoicePlayback(string cmd)
{
	local gbx_LiveGamerVoicePlayback dlg;

	Controller.OpenMenu("GUI.gbx_LiveGamerVoicePlayback", cmd);

	dlg = gbx_LiveGamerVoicePlayback(Controller.ActivePage);
	if (dlg == None)
	{
		GUILog("##### Failed to open the voice feedback dialog #####");
		return;
	}

	dlg.PagePlayerIndex = PagePlayerIndex;
	dlg.SetUp(CurrentGamer);
}

// =======================================================================================================================================================
// input handler
// =======================================================================================================================================================
function bool OnComponentActivate(int button, GUIComponent Sender)
{
    local gbx_LiveDlgTravelConfirm dlg;

	switch (button)
	{
	case EOptionButton.OB_INVITATION_ACCEPT:
		if( !PlayerOwner().Level.IsMenuMap() )
		{
			dlg = OpenTravelConfirm();
			dlg.OnAnswer = AcceptInviteTravelAnswer;
		}
		else
		{
			// not in a game, just do the work
			DoAcceptInvite();
		}

		return true;

	case EOptionButton.OB_INVITATION_DECLINE:
		OpenConfirmDialog(StringDeclineInvite, "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "INVITE DECLINE GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag), "FRIEND_INVITE_DECLINE_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		return true;

	case EOptionButton.OB_INVITATION_SEND:
		PromptAttachVoice("XLIVE FRIENDS USER=" $ PagePlayerIndex @ "INVITE SEND GAMERTAG=" $MakeQuotedString(CurrentGamer.Gamertag), "FRIEND_INVITE_SEND_FAILED", MT_INVITATION);
		return true;

	case EOptionButton.OB_INVITATION_CANCEL:
		OpenConfirmDialog(StringCancelInvite, "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "INVITE CANCEL GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag), "INVITE_CANCEL_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		return true;

	case EOptionButton.OB_FRIEND_JOIN_GAME:
		if( !PlayerOwner().Level.IsMenuMap() )
		{
			dlg = OpenTravelConfirm();
			dlg.OnAnswer = JoinFriendTravelAnswer;
		}
		else
		{
			// not in a game, just do the work
			DoJoinFriend();
		}

		return true;

	case EOptionButton.OB_FRIEND_REMOVE:
		OpenConfirmDialog(StringRemoveFriend, "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "FRIEND REMOVE GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag), "FRIEND_REMOVE_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		return true;

	case EOptionButton.OB_FRIEND_REQUEST_SEND:
		PromptAttachVoice("XLIVE FRIENDS USER=" $ PagePlayerIndex @ "PLAYER ADDFRIEND GAMERTAG=" $MakeQuotedString(CurrentGamer.Gamertag), "FRIEND_REQUEST_FAILED", MT_FRIEND_REQUEST );
		return true;

	case EOptionButton.OB_FRIEND_REQUEST_ACCEPT:
		if( "SUCCESS" != ConsoleCommand( "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "REQUEST ACCEPT GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag) ) )
			Controller.LiveFunc.LiveErrorMessage("FRIEND_ACCEPT_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		else
			Controller.CloseMenu(false);
		return true;

	case EOptionButton.OB_FRIEND_REQUEST_DECLINE:
		OpenConfirmDialog(StringDeclineFriendRequest, "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "REQUEST DECLINE GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag), "FRIEND_DECLINE_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		return true;

	case EOptionButton.OB_FRIEND_REQUEST_BLOCK:
		OpenConfirmDialog(StringBlockFriendRequest, "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "REQUEST BLOCK GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag), "FRIEND_BLOCK_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		return true;

	case EOptionButton.OB_FRIEND_REQUEST_CANCEL:
		OpenConfirmDialog(StringCancelFriendRequest, "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "REQUEST CANCEL GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag), "FRIEND_CANCEL_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		return true;

	case EOptionButton.OB_VOICE_MUTE:
		if( "SUCCESS" != ConsoleCommand( "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "PLAYER MUTE GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag) ) )
			Controller.LiveFunc.LiveErrorMessage("PLAYER_MUTE_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		else
			Controller.CloseMenu(false);
		return true;

	case EOptionButton.OB_VOICE_UNMTE:
		if( "SUCCESS" != ConsoleCommand( "XLIVE FRIENDS USER=" $ PagePlayerIndex @ "PLAYER UNMUTE GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag) ) )
			Controller.LiveFunc.LiveErrorMessage("PLAYER_UNMUTE_FAILED", true, "XONLINE_E_FRIENDS_LIST_ERROR");
		else
			Controller.CloseMenu(false);
		return true;

	case EOptionButton.OB_SEND_FEEDBACK:
		OpenFeedbackDialog("GUI.gbx_LiveGamerFeedback");
		return true;

	case EOptionButton.OB_PLAY_VOICE_ATTACHMENT:
		if( "TRUE" == ConsoleCommand( "XLIVE IS_VOICE_BANNED USER=" $ PagePlayerIndex ) )
		{
			LaunchQuestionDialog(Controller, Controller.LiveFunc.LocalizedError("VOICE_BANNED_FEATURE_UNAVAILABLE"), "OK NONE" );
		}
		else
		{
			LaunchVoicePlayback("XLIVE FRIENDS USER=" $ PagePlayerIndex @ "START_VOICE_DOWNLOAD_PROCESS GAMERTAG=" $ MakeQuotedString(CurrentGamer.Gamertag));
		}
		return true;
	}
}

function InitCustomOptions();

function InitOptions(optional bool bResetFocus)
{
	local int i, lastFocus;

	lastFocus = -1;
    for( i = 0; i < MyComponents.Length; i++ )
	{
		if (MyComponents[i].bHasFocus && (lastFocus == -1))
			lastFocus = i;

		MyComponents[i].Hide();
	}

    if( CurrentGamer.bIsFriend == 0 )
    {
		// non-friends
        if( CurrentGamer.bSentRequest != 0 )
        {
			// sent a friend request
			// cancel
			MyComponents[EOptionButton.OB_FRIEND_REQUEST_CANCEL].Show();
        }
        else if( CurrentGamer.bReceivedRequest != 0 )
        {
			// received a friend request
			// accept/decline/block
			MyComponents[EOptionButton.OB_FRIEND_REQUEST_ACCEPT].Show();
			MyComponents[EOptionButton.OB_FRIEND_REQUEST_DECLINE].Show();
			MyComponents[EOptionButton.OB_FRIEND_REQUEST_BLOCK].Show();

			if (CurrentGamer.bReceivedRequestHasVoiceAttachment != 0)
			{
				MyComponents[EOptionButton.OB_PLAY_VOICE_ATTACHMENT].Show();
			}
        }
        else
        {
			// send friend request
			MyComponents[EOptionButton.OB_FRIEND_REQUEST_SEND].Show();
        }
    }

	InitCustomOptions();

	DoComponentLayout();

	if (bResetFocus && (lastFocus != -1) && (MyComponents[lastFocus].bVisible))
		MyComponents[lastFocus].SetFocus(None);
}

function Timer()
{
	local string S;
	local bool bIsGuest;

	S = CurrentGamer.Gamertag;
	bIsGuest = CurrentGamer.bIsGuest != 0;

	GamerList.Update();

	if (GamerList.bListInvalidated)
	{
		GUILog("Gamer list invalidated, reloading options");

		if (GamerList.FindGamer(S, bIsGuest, CurrentGamer) == -1)
		{
			Controller.CloseMenu(true);
			return;
		}

		InitOptions(true);
	}
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveDlgInsertDisc");
	C.PreloadMenu("GUI.gbx_LiveDlgTravelConfirm");
	C.PreloadMenu("GUI.gbx_LiveGamerPromptAttachVoiceInvitation");
	C.PreloadMenu("GUI.gbx_LiveGamerPromptAttachVoiceFriendRequest");
	C.PreloadMenu("GUI.gbx_LiveGamerVoicePlayback");
	C.PreloadMenu("GUI.gbx_LiveGamerFeedback");
}

defaultproperties
{
	PagePlayerIndex=-3
	ScreenTitle=""
	LayoutPivotPoint=0.55
	LayoutSpacing=0.005
	LayoutPivotStyle=LA_Center

	MyComponents(0)=cBtnOption
	MyComponents(1)=cBtnOption
	MyComponents(2)=cBtnOption
	MyComponents(3)=cBtnOption
	MyComponents(4)=cBtnOption
	MyComponents(5)=cBtnOption
	MyComponents(6)=cBtnOption
	MyComponents(7)=cBtnOption
	MyComponents(8)=cBtnOption
	MyComponents(9)=cBtnOption
	MyComponents(10)=cBtnOption
	MyComponents(11)=cBtnOption
	MyComponents(12)=cBtnOption
	MyComponents(13)=cBtnOption
	MyComponents(14)=cBtnOption

	MyCaptions(0)="Accept Game Invitation"
	MyCaptions(1)="Decline Game Invitation"
	MyCaptions(2)="Send Game Invitation"
	MyCaptions(3)="Cancel Game Invitation"
	MyCaptions(4)="Join Friend's Game"
	MyCaptions(5)="Remove From Friends List"
	MyCaptions(6)="Send Friend Request"
	MyCaptions(7)="Accept Friend Request"
	MyCaptions(8)="Decline Friend Request"
	MyCaptions(9)="Block Friend Request"
	MyCaptions(10)="Cancel Friend Request"
	MyCaptions(11)="Mute Player"
	MyCaptions(12)="Unmute Player"
	MyCaptions(13)="Send Feedback"
	MyCaptions(14)="Play Voice Attachment"

	StringInfoHeader="Options for :"
    StringCancelFriendRequest="Really cancel the friend request you sent to <GAMER>?"
    StringBlockFriendRequest="Really block all future friend requests from <GAMER>?"
    StringRemoveFriend="Really remove <GAMER> from your friends list?"
    StringCancelInvite="Really cancel the invitation you sent to <GAMER>?"

    StringDeclineInvite="Really decline the invitation from <GAMER>?"
    StringDeclineFriendRequest="Really decline the friend request from <GAMER>?"
}


