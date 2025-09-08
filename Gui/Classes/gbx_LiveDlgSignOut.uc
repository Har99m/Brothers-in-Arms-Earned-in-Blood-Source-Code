class gbx_LiveDlgSignOut extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>
// Param1: Change sign-in string to send to gbx_LiveEnterPasscode if non-empty.

var localized string			StringPromptSignOut;
var localized string			StringPromptSignOutGuests;
var localized string			StringPromptChangeSignIn;
var localized string			StringPromptChangeSignInGuests;
var bool						bSignedOut;

static function gbx_LiveDlgSignOut PromptSignOut(GUIController C, int inPlayerIndex, optional string Param1)
{
	default.PagePlayerIndex = inPlayerIndex;
	C.OpenMenu("GUI.gbx_LiveDlgSignOut",Param1);
	default.PagePlayerIndex = -1;

	return gbx_LiveDlgSignOut(C.ActivePage);
}

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAnswer = MyAnswer;
}

event HandleParameters(string Param1, string Param2)
{
	local string S;

	Super.HandleParameters(Param1, Param2);

	if (LParam1 == "")
	{
		S = StringPromptSignOut;
		if (!Controller.LiveFunc.IsGuest(PagePlayerIndex))
			S = S @ StringPromptSignOutGuests;
	}
	else
	{
		if (!Controller.LiveFunc.IsGuest(PagePlayerIndex))
			S = StringPromptChangeSignIn;
		else
			S = StringPromptChangeSignInGuests;
	}

	SetTextPrompt(S);
}

function bool MyAnswer(string answer)
{
	local GUIController C;
	local string S;

	if (answer ~= "YES")
	{
		bSignedOut = true;

		if (LParam1 == "")
		{
			Controller.LiveFunc.SignOut(PagePlayerIndex);
		}
		else
		{
			C = Controller;
			S = LParam1;

			C.PlayClickSound(EClickSound.CS_Click);
			C.CloseMenu(false);

			C.OpenMenu("GUI.gbx_LiveEnterPasscode", S);
		}
	}

	return true;
}

defaultproperties
{
	QuestionType=SQT_YESNO
	PromptType=SPT_AREYOUSURE

	StringPromptSignOut="You are about to sign out of Xbox Live."
	StringPromptSignOutGuests="Any Guests of your account will be signed out as well."
	StringPromptChangeSignIn="You are about to sign in with another Xbox Live account.  If you sign in with another account, the current account and Guests will be signed out."
	StringPromptChangeSignInGuests="You are about to sign in with another Xbox Live account.  If you sign in with another account you will be signed out as a Guest."

	PagePlayerIndex=-1
}
