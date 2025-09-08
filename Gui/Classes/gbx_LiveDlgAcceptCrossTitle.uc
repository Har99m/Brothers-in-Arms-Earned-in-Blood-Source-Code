class gbx_LiveDlgAcceptCrossTitle extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>
var String Inviter, Invited;
var bool Invitation;
var bool bAccepted;
var bool bContinueJoin;

var localized String InviteTitle, JoinTitle;
var localized String InviteQuestion, JoinQuestion;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    local String S;
    
	Super.InitComponent(MyController, MyOwner);

	OnAnswer = MyAnswer;
	OnOpen = InternalOnOpen;

    S = ConsoleCommand( "XLIVE GET_CROSS_TITLE_INVITE_INFO" );

    Inviter = ParseToken( S );
    Invited = ParseToken( S );
    Invitation = bool(ParseToken( S ));
    
	if (Invited != "")
	{
		if( Invitation )
		{
			SetCaption(InviteTitle);
			SetTextPrompt(InviteQuestion);
		}
		else
		{
			SetCaption(JoinTitle);
			SetTextPrompt(JoinQuestion);
		}

		ReplacePromptText( "<INVITED>", CapsL(Invited) );
		ReplacePromptText( "<INVITER>", CapsL(Inviter) );
	}
	else
	{
		if( Invitation )
			SetCaption(InviteTitle);
		else
			SetCaption(JoinTitle);

		SetTextPrompt(Controller.LiveFunc.LocalizedError("XONLINE_E_ACCOUNT_NOT_FOUND"));
		SetQuestionType(SQT_OK);
	}
}


function bool MyAnswer(string answer)
{
	if (answer ~= "OK")
	{
		ConsoleCommand( "XLIVE REJECT_CROSS_TITLE_INVITE" );
	}
	else if (answer ~= "YES")
	{
		bAccepted = true;
		Controller.BindPlayerToController(0, Controller.ControllerId);
		Controller.OpenMenu("GUI.gbx_ProfileScreenBase", "SIGNIN", Invited);
		return false;
	}
	else
	{
		return RejectJoin(self);
	}

	return true;
}

function InternalOnOpen()
{
	if (bAccepted)
	{
		bAccepted = false;
		
		if (bContinueJoin)
		{
			bContinueJoin = false;
			if (CommenceJoin(self))
			{
				Controller.ReplaceMenu("GUI.gbx_LiveDlgJoinConnecting");
			}
		}
	}
}

static function bool RejectJoin(GUIComponent me)
{
	if( "SUCCESS" != me.ConsoleCommand( "XLIVE REJECT_CROSS_TITLE_INVITE" ) )
	{
		me.Controller.LiveFunc.LiveErrorMessage("REJECT_CROSS_TITLE_INVITE_FAILED", true);
		return false;
	}

	return true;
}

static function bool CommenceJoin(GUIComponent me)
{
	local bool bResult;

	// proceed with the join if we're signed in
	if (me.Controller.LiveFunc.IsSignedIn(0))
	{
		me.GUILog("Successful authentication... Cross title join commencing...");
		if( "SUCCESS" != me.ConsoleCommand( "XLIVE ACCEPT_CROSS_TITLE_INVITE " ) )
		{
			me.Controller.LiveFunc.LiveErrorMessage("FRIEND_ACCEPT_CROSS_TITLE_INVITE_FAILED", true);

			bResult = false;
		}
		else
		{
			// add the split if controller 2 is signed in
			if (me.Controller.LiveFunc.IsSignedIn(1))
			{
				class'gbx_ProfileManager'.Static.SetupProfiles(me);
			}

			// wire up the controllers
			me.Controller.ApplyControllersToViewports();

			bResult =  true;
		}
	}

	if (!bResult)
	{
		me.Controller.BindPlayerToController(0, -1);
		me.Controller.BindPlayerToController(1, -1);
	}

	return bResult;
}

static function bool CheckForCrossTitleInvite(GUIComponent me)
{
    return "TRUE" == me.ConsoleCommand("XLIVE IS_CROSS_TITLE_INVITE");
}

static function bool DoCrossTitleInvite(GUIComponent me, optional bool bReplace)
{
    if(CheckForCrossTitleInvite(me))
    {
		if (bReplace)
			me.Controller.ReplaceMenu("GUI.gbx_LiveDlgAcceptCrossTitle");
		else
			me.Controller.OpenMenu("GUI.gbx_LiveDlgAcceptCrossTitle");
		return true;
    }

	return false;
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_ProfileScreenBase");
}

defaultproperties
{
	QuestionType=SQT_YESNO
	PromptType=SPT_NONE

    InviteTitle="Game Invitation"
    JoinTitle="Join Game"
    
    InviteQuestion="<INVITED> has a pending game invitation from <INVITER>. Would you like to accept this invitation?"
    JoinQuestion="<INVITED> wants to join <INVITER> in a game.  Would you like to join this session?"
}
