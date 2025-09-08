
class MontrealDemo_SPMissionBriefing extends gbx_SPMissionOver;

var localized string				StringCompleteCaption;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local string thisMap;
	InitExecution();
	Super.InitComponent(MyController, MyOwner);

	thisMap = PlayerOwner().Level.GetLevelFileName();
	GUILog("thisMap=" $thisMap);


	if (thisMap == "D0_1500_FOUCARVILLE")
	{
		// Last mission complete.
		SetCaptions( "Brothers in Arms demo.", "You have completed the" );
		GotoState('ShowVictory');
	}
	else
	{
		SetCaptions(StringCompleteCaption);
		GotoState('ShowComplete');
	}
}

event Timer();
function OnAButton();

state ShowComplete
{
	function OnAButton()
	{
		local string thisMap;
		thisMap = PlayerOwner().Level.GetLevelFileName();

		if( (thisMap == "D0_0130_EAGLES_DEMO") || (thisMap ~= "D0_0130_EAGLES"))
		{
			PlayerOwner().Level.MissionManager.LoadSPMap("D0_0700_Exit4", int(PlayerOwner().Level.DifficultyManager.GetDifficulty()));
		}
		else
		{
			// From Exit4 to Foucarville...
			PlayerOwner().Level.MissionManager.LoadSPMap("D0_1500_FOUCARVILLE", int(PlayerOwner().Level.DifficultyManager.GetDifficulty()));
		}

		Controller.CloseAll(false);
	}
}

state ShowVictory
{
	function OnAButton()
	{
		ConsoleCommand("disconnect");
	}
}

/*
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
*/
defaultproperties
{
	ACaption="Continue"
	bHideParent=true

	StringCompleteCaption="Chapter Objectives Complete"
}
