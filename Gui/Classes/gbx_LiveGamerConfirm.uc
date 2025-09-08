class gbx_LiveGamerConfirm extends gbx_ScreenQuestion
	dependson(gbx_LiveGamerList);

var gbx_LiveGamerList.Gamer		CurrentGamer;

var() String 					CommandText;
var() String 					FailedOperation;
var() String 					FailedErrorCode;
var() bool						bAcceptToList;	// accepting goes to friends list (pops twice)


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = InternalOnAButton;
}

function SetUp( string prompt, string cmd, string failed )
{
	lblTextPrompt.Caption = prompt;
	CommandText = cmd;
	FailedOperation = failed;

    ReplaceText( lblTextPrompt.Caption, "<GAMER>", class'gbx_LiveGamerList'.Static.FormatGamerName(CurrentGamer) );
}

function InternalOnAButton()
{
	local GUIController c;

	Controller.PlayClickSound(EClickSound.CS_Click);

	if( "SUCCESS" != ConsoleCommand( CommandText ) )
	{
		Controller.LiveFunc.LiveErrorMessage(FailedOperation, true, FailedErrorCode);
	}
    else
    {
		c = Controller;
		SQ_OnAButton();

		if (bAcceptToList)
			class'gbx_LiveGamerList'.static.CloseToGamerList(c);
    }
}

defaultproperties
{
	PagePlayerIndex=-3

	ScreenTitle="Please Confirm"
	CommandText=""
	FailedOperation=""
	FailedErrorCode=""
	bAcceptToList=false;
	QuestionType=SQT_YESNO
	PromptType=SPT_None

	bRequireLink=true
	bRequireLive=true
	PlayerStatusDisplayStyle=CD_Signin
}
