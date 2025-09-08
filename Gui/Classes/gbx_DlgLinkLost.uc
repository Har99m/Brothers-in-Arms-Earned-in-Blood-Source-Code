class gbx_DlgLinkLost extends gbx_ScreenQuestion;
// Param2: <eScreenQuestionType> <eScreenPromptType>

var bool bCanDismiss;		// controls whether this error can be dismissed without disconnecting if the link returns

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local string S;
	Super.InitComponent(MyController, MyOwner);

	Controller.LoadPlayerControllerBindings();
	Controller.DebouncePlayerControllers();

	if (Controller.bNoLinkLost || ShouldSuppressScreen())
	{
		Controller.CloseMenu(false);
		return;
	}

// lost connection message
//	S = Controller.LiveFunc.LocalizedError("WARNING_LOST_LINK");
	S = class'GameService.GameServiceError'.static.GetErrorMessage(6, 0); 
	bCanDismiss = true;

	if ((PlayerOwner().Level.NetMode == NM_Standalone) && PlayerOwner().Level.IsMenuMap())
		SetupAButton(StringOk);
	else
		SetupAButton(StringQuit);

	SetTextPrompt( S );
    SetTimer(0.1,true);
	OnAnswer = MyAnswer;

	GUILog("gbx_DlgLinkLost: bCanDismiss=" $String(bCanDismiss));
}

function bool ShouldSuppressScreen()
{
	local int i;

	for (i=0; i<Controller.MenuStack.Length; i++)
	{
		if (Controller.MenuStack[i] == self)
			continue;

		if ((gbx_DlgLinkLost(Controller.MenuStack[i]) != None) || (gbx_LiveErrorMessage(Controller.MenuStack[i]) != None))
			return true;
	}

	return false;
}

function bool MyAnswer(string answer)
{

//###+ lbouchard : LINKLOSS : Link loss detection is only enabled on MP menus, so if it happens, we always disconnect
    Disconnect();
    return true;
//###-

/*### lbouchard : LINKLOSS 
    if( (PlayerOwner().Level.NetMode == NM_Standalone) && PlayerOwner().Level.IsMenuMap() )
    {
		// do nothing here; the screens handle closing themselves if they require a link
		return true;
    }
    else
    {
		Disconnect(true);
		return true;
    }
*/
}

event Timer()
{
	if (bCanDismiss && Controller.LiveFunc.IsLinkActive())
	{
		Controller.CloseMenu(false);
	}
}

function TestLinkLiveLoss(optional bool bOpened)
{
//###+ lbouchard: We test link loss even on PC, for Ubi.com menus
if (Controller.ActivePage != self)
    return;

//oldcode	if (!Controller.bIsConsole || (Controller.ActivePage != self))
//oldcode		return;
//###-


	if (TestControllerLoss(bOpened))
		return;
}

defaultproperties
{
    ScreenTitle="Link Lost"

	QuestionType=SQT_CUSTOM
	PromptType=SPT_None

	bTopMost=1
	bAllowedAsLast=true
	bRequireFullScreen=true
}
