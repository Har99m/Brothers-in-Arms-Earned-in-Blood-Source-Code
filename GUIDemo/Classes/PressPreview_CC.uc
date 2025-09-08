class PressPreview_CC extends gbx_SPMissionOver;

var localized string				StringCompleteCaption;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	SetCaptions(StringCompleteCaption);
}

function OnAButton()
{
	local string nextMap;
	local GUIController C;

	nextMap = class'PressPreview_Chapters'.static.GetContinueChapter(PlayerOwner().Level.GetLevelFileName());

	C = Controller;
	C.PlayClickSound(EClickSound.CS_Click);

	if (nextMap == "")
	{
		ConsoleCommand("disconnect");
	}
	else
	{
		PlayerOwner().Level.MissionManager.LoadSPMap(nextMap, int(PlayerOwner().Level.DifficultyManager.GetDifficulty()));
	}

	C.CloseAll(false);
}

defaultproperties
{
	StringCompleteCaption="Chapter Complete"
	ACaption="Continue"
}
