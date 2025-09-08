class gbx_LiveDlgJoinConnecting extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>
var float						fGiveUpTime;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAnswer = MyAnswer;

	SetTimer(0.25, true);
	fGiveUpTime = PlayerOwner().Level.UniversalTimeSeconds + 15.0;
}

function bool CanCancel()
{
	return bool(ConsoleCommand("XLIVE CAN_CANCEL_JOIN"));
}

function bool DoCancelJoin(string reason)
{
	if (CanCancel())		// we can't stop.. it's too dangerous (TM)
	{
		GUILog("gbx_LiveDlgJoinConnecting::DoCancelJoin ABORTING" @reason);

		KillTimer();

		ConsoleCommand("XLIVE REJECT_CROSS_TITLE_INVITE");	// halt any cross-title invites
		ConsoleCommand("XLIVE CANCEL_QUERY");				// halt any session queries
		ConsoleCommand("XLIVE CLEAR_RELAUNCH");				// undo the split madness
		ConsoleCommand("XLIVE CANCEL_JOIN");

		return true;
	}

	return false;
}

function bool MyAnswer(string answer)
{
	if (DoCancelJoin("MANUAL"))
		Controller.CloseMenu(true);

	return false;
}

event Timer()
{
	local string S;
	if (PlayerOwner().Level.UniversalTimeSeconds > fGiveUpTime)
	{
		if (DoCancelJoin("TIMEOUT"))
			Controller.ReplaceMenu("GUI.gbx_DlgConnectError", "ServerDown");
	}
	else
	{
		S = ConsoleCommand("XLIVE GETMATCHSTATE");
		if (S ~= "NONE")
		{
			// if the cancel doesn't let us stop, it means the join is continuing... don't close
			if (DoCancelJoin("GETMATCHSTATE=NONE"))
				Controller.CloseMenu(true);
		}
		else if (S ~= "QUERYRESULTS")
		{
			S = ConsoleCommand("XLIVE GETQUERYCOUNT");

			if (int(S) == 0)
			{
				if (DoCancelJoin("NOMATCHES"))
				{
					Controller.ReplaceMenu("GUI.gbx_DlgConnectError", "ServerDown");
				}
			}
		}
	}
}

defaultproperties
{
	QuestionType=SQT_CANCEL
	PromptType=SPT_None
    ScreenTitle="Xbox Live"
	StringAutoTextPrompt="Connecting to Xbox Live game session.  Please wait."

	PagePlayerIndex=-3
}
