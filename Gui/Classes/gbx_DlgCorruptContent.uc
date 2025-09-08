class gbx_DlgCorruptContent extends gbx_ScreenQuestion;

var bool					bCorruptProfile;

var localized string		StringTextPromptPC;

static function bool VerifyProfile(GUIComponent me, string vProfileName, optional bool bShowProfileMgr)
{
	if (!class'Engine.GameProfile'.Static.VerifyProfile(me.PlayerOwner().Level, vProfileName))
	{
		if (bShowProfileMgr)
		{
			class'gbx_ProfileManager'.Static.SetProfileForController(me, 0, "");
			me.Controller.OpenMenu("GUI.gbx_ProfileManager");

			// the hack of hacks!  If we think "Player" is damaged, just silently go to the profile mgr.
			// this happens if the system\user.ini is out of synch with the real profiles in the user folder.
			if (vProfileName ~= "Player")
				return false;
		}

		me.Controller.OpenMenu("GUI.gbx_DlgCorruptContent","PROFILE=" $vProfileName);

		return false;
	}

	return true;
}

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

//	OnAnswer = MyAnswer;
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);

	GUILog("Warning corrupt content found! (" $Param1 $")");

	if (ParseCommand(Param1, "PROFILE="))
	{
		bCorruptProfile = true;
	}

	if (Controller.bIsConsole)
		SetTextPrompt(Controller.LiveFunc.LocalizedError("ERROR_CORRUPT_CONTENT"));
	else
		SetTextPrompt(StringTextPromptPC);

	ReplacePromptText("%s", Param1);
}

function bool MyAnswer(string answer)
{
	if (bCorruptProfile && (PagePlayerIndex == 0))
	{
		Controller.ReplaceMenu("GUI.gbx_ProfileManager");
		return false;
	}

	return true;
}

defaultproperties
{
	ScreenTitle="ATTENTION"
	StringTextPromptPC="%s appears to be damaged and cannot be used."

	QuestionType=SQT_CONTINUE
	PromptType=SPT_None
}
