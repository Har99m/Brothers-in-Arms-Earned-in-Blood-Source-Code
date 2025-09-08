
class NDemo_SPMissionBriefing extends gbx_SPMissionOver;

var localized string				StringCompleteCaption;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local string thisMap;
	InitExecution();
	Super.InitComponent(MyController, MyOwner);

	SetCaptions(StringCompleteCaption);


	thisMap = PlayerOwner().Level.GetLevelFileName();
	GUILog("thisMap=" $thisMap);

	if ((thisMap ~= "D0_0130_EAGLES_DEMO") || (thisMap ~= "D0_0130_EAGLES"))
	{
		GotoState('ShowComplete');
	}
	else
	{
		GotoState('ShowVictory');
	}
}

event Timer();
function OnAButton();

state ShowComplete
{
	function OnAButton()
	{
		PlayerOwner().Level.MissionManager.LoadSPMap("D2_1000_FALLOFSTCOMEDUMONT_DEMO", int(PlayerOwner().Level.DifficultyManager.GetDifficulty()));
		Controller.CloseAll(false);
	}
}

state ShowVictory
{
	function BeginState()
	{
		SetTimer(5.0, true);
	}
	function EndState()
	{
		KillTimer();
	}

	event Timer()
	{
		GotoState('ShowPromo');
	}

	function OnAButton()
	{
		GotoState('ShowPromo');
	}
}

state ShowPromo
{
	function BeginState()
	{
		SetTimer(0.3, true);
	}

	event Timer()
	{
		KillTimer();
		ConsoleCommand("PLAYMOVIE ..\\media\\d_Promo.bik 0 1 0 0 0 640 480");
		ConsoleCommand("disconnect");
	}
}

defaultproperties
{
	ACaption="Continue"
	bHideParent=true

	StringCompleteCaption="Chapter Complete"
}
