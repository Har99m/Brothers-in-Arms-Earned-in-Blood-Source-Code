class gbx_LiveGamerPromptAttachVoice extends gbx_ScreenQuestion;

var string 						FinishedCommand;
var string 						FinishedErr;
var gbx_LiveGamerList.Gamer		CurrentGamer;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAnswer = MyAnswer;
}

function SetUp(out Gamer G)
{
	CurrentGamer = G;
    ReplaceText( lblTextPrompt.Caption, "<GAMER>", class'gbx_LiveGamerList'.Static.FormatGamerName(CurrentGamer) );
}

function OpenVoiceRecordMenu()
{
	local gbx_LiveGamerVoiceRecord dlg;
	local GUIController C;
	local string MyCmd, MyErr;
	local Gamer MyGamer;

	MyCmd = FinishedCommand;
	MyErr = FinishedErr;
	MyGamer = CurrentGamer;

	C = Controller;
	C.ReplaceMenu("GUI.gbx_LiveGamerVoiceRecord");
	dlg = gbx_LiveGamerVoiceRecord(C.ActivePage);
	if (dlg != None)
	{
		dlg.FinishedCommand = MyCmd;
		dlg.FinishedErr = MyErr;
		dlg.SetUp(MyGamer);
	}
}

function bool MyAnswer(string answer)
{
	local string test;

	if (answer ~= "YES")
	{
		OpenVoiceRecordMenu();
	}
	else
	{
		if( "SUCCESS" != ConsoleCommand(FinishedCommand) )
		{
			Controller.LiveFunc.LiveErrorMessage(FinishedErr, true, "XONLINE_E_FRIENDS_LIST_ERROR");
		}
		else
		{
			do
			{
				test = ConsoleCommand("XLIVE FRIENDS USER=" $ PagePlayerIndex @ "PUMP_VOICE_UPLOAD");
			} until(test != "SUCCESS");

			if (test != "COMPLETE")
			{
				Controller.LiveFunc.LiveErrorMessage(FinishedErr, true, "XONLINE_E_FRIENDS_LIST_ERROR");
			}
			else
			{
				Controller.CloseMenu(false);
			}
		}
	}

	return false;
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveGamerVoiceRecord");
}

defaultproperties
{
	PagePlayerIndex=-3
	ScreenTitle="Please Confirm"
	StringAutoTextPrompt=""

	QuestionType=SQT_YESNO
	PromptType=SPT_None

	bRequireLink=true
	bRequireLive=true
}
