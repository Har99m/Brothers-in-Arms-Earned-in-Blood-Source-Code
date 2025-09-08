class gbx_DlgMissingMap extends gbx_ScreenQuestion;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

//	OnXButtonEvent = OnDownload;
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);

	ReplacePromptText("<MAPNAME>", MakeQuotedString(Param1));

	// put the XButton back
//	SetupXButton(XCaption);
}

static function bool PromptNeedMap(GUIComponent me, string mapFileName)
{
	if (class'Gameplay.gbxMPMissionList'.static.FindMapIndex(mapFileName) == -1)
	{
		me.Controller.OpenMenu("GUI.gbx_DlgMissingMap", mapFileName);
		return true;
	}

	return false;
}
/*
function OnDownload()
{
	Controller.PlayClickSound(EClickSound.CS_Change);
	Controller.OpenMenu("GUI.gbx_LiveDlgContentDownload");
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveDlgContentDownload");
}
*/

defaultproperties
{
	ScreenTitle="ATTENTION"
//	XCaption="Download"

//	StringAutoTextPrompt="You do not have the map <MAPNAME>.  Please select another session to join or download this map from Xbox Live."
	StringAutoTextPrompt="You do not have the map <MAPNAME>."

	QuestionType=SQT_BACK
	PromptType=SPT_None
}
