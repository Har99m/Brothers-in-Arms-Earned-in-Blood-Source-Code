class gbx_DlgLowStorage extends gbx_ScreenQuestion;

var() int       				FreeSpace;
var() int       				SaveGameSpace;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);


	OnAnswer = MyAnswer;
}

event HandleParameters(string Param1, string Param2)
{
    local int neededSpace;

	Super.HandleParameters(Param1, Param2);

	CalcStorage(self, FreeSpace, SaveGameSpace);
    neededSpace = SaveGameSpace - FreeSpace;
    neededSpace = Max( neededSpace, 1 );

	if (Param1 ~= "NOCANCEL")
	{
		SetTextPrompt( Controller.LiveFunc.LocalizedError("WARNING_LOW_STORAGE") @ Controller.LiveFunc.LocalizedError("WARNING_LOW_STORAGE_A"));
		SetupBButton();
	}
	else
	{
		SetTextPrompt( Controller.LiveFunc.LocalizedError("WARNING_LOW_STORAGE") @ Controller.LiveFunc.LocalizedError("WARNING_LOW_STORAGE_AB"));
		SetupBButton(StringCancel);
	}

	ReplacePromptText("%d", string(neededSpace));
}

function bool MyAnswer(string answer)
{
	if (answer ~= "A")
	{
		Controller.OpenMenu("GUI.gbx_LiveDashboardConfirm","XLD_LAUNCH_DASHBOARD_MEMORY DRIVE=" $ConsoleCommand("LOADSAVE DRIVE_LETTER DEVICE=0") $" BLOCKS="$SaveGameSpace);
		return false;
	}

	return true;
}

static function CalcStorage(GUIcomponent me, out int free, out int needed)
{
	free = int(me.ConsoleCommand("LOADSAVE SPACE FREE DEVICE=0"));
	needed = int(me.ConsoleCommand("LOADSAVE SPACE PROFILE DEVICE=0"));
	needed += int(me.ConsoleCommand("LOADSAVE SPACE SAVEGAME DEVICE=0"));
}

static function bool VerifyProfileSpace(GUIcomponent me, optional string strReplaceMenu, optional bool bNoCancel)
{
    local int fSpace;
    local int sGameSpace;
	local GUIController C;

	if (!class'gbx_DlgFileLimit'.static.VerifyProfileSpace(me))
		return false;

	C = me.Controller;
	CalcStorage(me, fSpace, sGameSpace);

	if (fSpace < sGameSpace)
	{
		if (strReplaceMenu != "")
			C.ReplaceMenu(strReplaceMenu);

		if (bNoCancel)
			C.OpenMenu("GUI.gbx_DlgLowStorage","NOCANCEL");
		else
			C.OpenMenu("GUI.gbx_DlgLowStorage");
        return false;
	}

	return true;
}


defaultproperties
{
	ScreenTitle="Attention"
	ACaption="Free Blocks"

	QuestionType=SQT_Custom
	PromptType=SPT_None
}
