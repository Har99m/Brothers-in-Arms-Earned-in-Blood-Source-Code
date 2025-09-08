class gbx_DlgFileLimit extends gbx_ScreenQuestion;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	SetTextPrompt( Controller.LiveFunc.LocalizedError("WARNING_MAX_PROFILES") );
	OnAnswer = MyAnswer;
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);
}

function bool MyAnswer(string answer)
{
	return true;
}

static function bool VerifyProfileSpace(GUIcomponent me, optional string strReplaceMenu)
{
    if ( bool(me.ConsoleCommand("LOADSAVE REACHED_PROFILE_LIMIT DEVICE=0")) )
    {
		if (strReplaceMenu != "")
			me.Controller.ReplaceMenu(strReplaceMenu);

		me.Controller.OpenMenu("GUI.gbx_DlgFileLimit");
        return false;
    }

	return true;
}


defaultproperties
{
	ScreenTitle="Attention"

	QuestionType=SQT_OK
	PromptType=SPT_None
}
