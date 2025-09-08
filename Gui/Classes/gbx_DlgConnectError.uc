class gbx_DlgConnectError extends gbx_ScreenQuestion;
// Param2: <eScreenQuestionType> <eScreenPromptType>

var string ErrorCode;
var localized string StringLiveError;
var localized string StringSysLinkError;
var           string storedParam2;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	
	SetTextPrompt( "" );
	
	SetupAButton(StringContinue);
	OnAnswer = MyAnswer;
	storedParam2="";
}

event HandleParameters(string Param1, string Param2)
{
	local string ErrorMessage;
	local string UbiComRawTag;
	
	Super.HandleParameters(Param1, Param2);

	storedParam2 = Param2;
	ErrorCode = Param1;
	UbiComRawTag = "UBICOMRAWMESSAGE:";
	
	
	if (Left(Param1,Len(UbiComRawTag)) != UbiComRawTag)
	{
		ErrorMessage = Class'Engine.gbxNetworkErrors'.Static.GetErrorMessageForErrorCode(ErrorCode);
	}
	else
	{
		ErrorMessage = Right(Param1,Len(Param1) - Len(UbiComRawTag));
	}
	
	GUILog("gbx_DlgConnectError::SetErrorMessage(): ErrorCode = " $ ErrorCode);	
	GUILog("gbx_DlgConnectError::SetErrorMessage(): ErrorMessage = " $ ErrorMessage);
	
	SetTextPrompt( ErrorMessage );

	if (Controller.bIsConsole)
	{
		if (Controller.LiveFunc.IsLiveMode())
			SetCaption(StringLiveError);
		else if (Controller.LiveFunc.IsSystemLinkMode())
			SetCaption(StringSysLinkError);
	}

	class'GameService.GameService'.static.LeaveServer();
}

function bool MyAnswer(string answer)
{
	if (!PlayerOwner().Level.IsMenuMap())
	{
		Disconnect(true);
		Controller.CloseAll(false);
	}
	else if (ParentPage==None && Controller.MenuStack.Length == 1)
	{
	    Controller.ReplaceMenu("GUI.gbx_MenuMain", storedParam2);
    }

	return true;
}

defaultproperties
{
    ScreenTitle="Attention"
	StringLiveError="Xbox Live"
	StringSysLinkError="System Link"


	QuestionType=SQT_CUSTOM
	PromptType=SPT_None

	bAllowedAsLast=true
	bRequireFullScreen=true
	bTopMost=1
	
	ErrorCode=""
}
