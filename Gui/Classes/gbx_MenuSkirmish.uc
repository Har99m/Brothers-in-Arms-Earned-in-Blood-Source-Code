class gbx_MenuSkirmish extends gbx_MenuLayoutScreen;

var bool						bChoosing2PProfile;
var bool						bNaggedPlayer;

var localized string			StringPromtSkirmish;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	
	if(Controller.bIsDemoVersion || Controller.bIsPreviewVersion)
		MyComponents[1].EnableControl( false );
	
	DisableSelectAButton();
}

function bool OpenPromptAnswer(string answer)
{
	local GUIController C;
	if (answer ~= "CONTINUE")
	{
		return true;
	}
	else
	{
		C = Controller;
		C.CloseMenu(false);
		C.CloseMenu(false);
		return false;
	}
}

event HandleParameters(string Param1, string Param2)
{
	local gbx_ScreenQuestion dlg;
	Super.HandleParameters(Param1, Param2);

	if (Param1 != "")
	{
		// if we're here, they've already played skirmish... no sense nagging them again.
		default.bNaggedPlayer = true;

		if (Param1 == "UBICOM")
		{
			if (class'GameService.GameService'.Static.IsOnline())
				Controller.OpenMenu("GUI.gbx_UbiWelcome", "SKIRMISH");
		}
		else if (Param1 == "LANPLAY")
		{
    		Controller.OpenMenu("GUI.gbx_BrowseMatchLanPC", "SKIRMISH");
		}
	}
	else if (!default.bNaggedPlayer)
	{
		if (!class'gbx_MenUMain'.default.bCompletedTraining)
		{
			default.bNaggedPlayer = true;

			dlg = LaunchQuestionDialog(Controller, StringPromtSkirmish, "CONTINUEBACK AREYOUSURE");
			dlg.OnAnswer = OpenPromptAnswer;
		}
	}
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	switch (button)
	{
		case 0:	// solo
			Controller.OpenMenu("GUI.gbx_SkirmishLobbyServerOffline");
			return true;

		case 1:	// Ubi.com
			if (class'GameService.GameService'.Static.IsOnline())
				Controller.OpenMenu("GUI.gbx_UbiWelcome", "SKIRMISH");
			else
			    Controller.OpenMenu("GUI.gbx_UbiPatchScreen", "SKIRMISH");

			return true;

		case 2:	// LAN
			Controller.OpenMenu("GUI.gbx_BrowseMatchLanPC", "SKIRMISH");
			return true;
	}

	return false;
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_SkirmishLobbyServerOffline");
	C.PreloadMenu("GUI.gbx_UbiPatchScreen");
	C.PreloadMenu("GUI.gbx_UbiWelcome");
	C.PreloadMenu("GUI.gbx_BrowseMatchLanPC");
}

defaultproperties
{
	LayoutSpacing=0.01
	MyComponents(0)=cBlockMenuButton
	MyComponents(1)=cBlockMenuButton
	MyComponents(2)=cBlockMenuButton

	MyCaptions(0)="Solo Play"
	MyCaptions(1)="Play It on Ubi.com"
	MyCaptions(2)="LAN Play"

	ScreenTitle="Skirmish"
	ACaption="Select"
	StringPromtSkirmish="You are about to play bonus combat challenges not intended for new players.  You haven't completed the training included in the Story."

	bPortLockedOnly=true
}
