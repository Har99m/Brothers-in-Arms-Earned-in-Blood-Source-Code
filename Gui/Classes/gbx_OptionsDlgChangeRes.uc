class gbx_OptionsDlgChangeRes extends gbx_ScreenQuestion;

const DELAY_PRECHANGE = 3.0;
const DELAY_POSTCHANGE = 10.0;

var float						EventTimer;
var string						Oldres;

var localized string			StringPreChangePrompt;
var localized string			StringPostChangePrompt;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	InitExecution();

	Super.InitComponent(MyController, MyOwner);

	GUILog("InitComponent");
	OnAnswer = MyAnswer;

	Oldres = ConsoleCommand("GetCurrentRes");
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);

	GotoState('PreChange');
}

event Timer();

function bool MyAnswer(string answer)
{
	return true;
}

state PreChange
{
	function BeginState()
	{
		GUILog("PreChange");
		SetTextPrompt(StringPreChangePrompt);
		EventTimer = PlayerOwner().Level.UniversalTimeSeconds + DELAY_PRECHANGE;	// change res when this timeout is over
		SetTimer(0.2, true);
	}
	event Timer()
	{
		if ((EventTimer > 0) && (PlayerOwner().Level.UniversalTimeSeconds >= EventTimer))
		{
			GotoState('ChangeRes');
		}
	}
	function bool MyAnswer(string answer)
	{
		if (answer ~= "OK")
		{
			GotoState('ChangeRes');
		}
		else
		{
			return true;
		}
	}
}

function AbortChange()
{
	GUILog("AbortChange");
	KillTimer();
	ConsoleCommand("SETRES" @Oldres);
}

function SetPostChangeMessage()
{
	local string s;
	local int time;

	time = Clamp(EventTimer-PlayerOwner().Level.UniversalTimeSeconds, 1, DELAY_POSTCHANGE);
	s = StringPostChangePrompt;
	ReplaceText(s, "<TIME>", String(time));
	SetTextPrompt(s);
}

state ChangeRes
{
	function BeginState()
	{
		GUILog("ChangeRes");

		EventTimer = 0;
		ConsoleCommand("SETRES" @LParam1);

		EventTimer = PlayerOwner().Level.UniversalTimeSeconds + DELAY_POSTCHANGE;	// revert changes when this timeout is over
		SetPostChangeMessage();
	}
	event Timer()
	{
		SetPostChangeMessage();
		if ((EventTimer > 0) && (PlayerOwner().Level.UniversalTimeSeconds >= EventTimer))
		{
			AbortChange();
			Controller.CloseMenu(true);
		}
	}
	function bool MyAnswer(string answer)
	{
		if (!(answer ~= "OK"))
		{
			AbortChange();
		}

		return true;
	}
}

defaultproperties
{
	ScreenTitle="Attention"
	StringPreChangePrompt="Your video resolution is about to be changed."
	StringPostChangePrompt="Your video resolution has been changed.  Do you want to keep this setting? | |Setting will revert in <TIME>s."

	QuestionType=SQT_OKCANCEL
	PromptType=SPT_None
}
