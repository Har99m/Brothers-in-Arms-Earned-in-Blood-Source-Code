class gbx_LiveQueryNoResults extends gbx_ScreenQuestion;

// Param2: <eScreenQuestionType> <eScreenPromptType>
// Param1: On-Yes screen to launch

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAnswer = QueryNoResultsAnswer;
}

event HandleParameters(string Param1, string Param2)
{
    Super.HandleParameters( Param1, Param2 );

	bRequireLive = LParam1 ~= "GUI.gbx_LiveCreateMatch";
	bRequireLink = !bRequireLive;

	GUILog("gbx_LiveQueryNoResults: LParam1=" $LParam1 $" bRequireLive=" $bRequireLive $" bRequireLink=" $bRequireLink);
}

function bool QueryNoResultsAnswer(string answer)
{
	if (answer == "YES")
	{
		Controller.PlayClickSound(EClickSound.CS_Click);

		Controller.ReplaceMenu(LParam1);
		return false;
	}

	return true;
}

defaultproperties
{
	ScreenTitle="No Matches Found"
	StringAutoTextPrompt="Would you like to create a new match?"
	QuestionType=SQT_YESNO
	PromptType=SPT_None

	bRequireLink=false
	bRequireLive=false
	bPortLockedOnly=true
}
