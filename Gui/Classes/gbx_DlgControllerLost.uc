class gbx_DlgControllerLost extends gbx_ScreenQuestion;

var bool			bPausedGame;
var bool			bForceStart;
var int 			iDeferredControllerLoss;

var int				LostControllerIndex;	// port of controller actually lost
// Param2: <eScreenQuestionType> <eScreenPromptType>

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	Controller.LoadPlayerControllerBindings();
	Controller.DebouncePlayerControllers();

	OnClose = InternalOnClose;
}

function CheckPauseGame()
{
	if (!PlayerOwner().Level.IsMenuMap())
	{
		if (PlayerOwner().Level.Pauser == None)
		{
			bPausedGame = true;
			PlayerOwner().SetPause(true);
		}
	}
}

function bool ShouldSuppressScreen(int index)
{
	local int i;

	for (i=0; i<Controller.MenuStack.Length; i++)
	{
		if (Controller.MenuStack[i] == self)
			continue;

		if ((gbx_DlgControllerLost(Controller.MenuStack[i]) != None) && (gbx_DlgControllerLost(Controller.MenuStack[i]).LostControllerIndex == index))
			return true;
	}

	return false;
}

event HandleParameters(string Param1, string Param2)
{
	Super.HandleParameters(Param1, Param2);

	LostControllerIndex = int(Param1);

	if (ShouldSuppressScreen(LostControllerIndex))
	{
		Controller.CloseMenu(false);
		return;
	}

	if (gbx_ScreenABXY(ParentPage) != None) 
		gbx_ScreenABXY(ParentPage).HandleLossErrors(LostControllerIndex, false, false);

	if (PlayerOwner().Level.NetMode == NM_Standalone)
		CheckPauseGame();

	if (LostControllerIndex == -1)
	{
		SetTextPrompt( Controller.LiveFunc.LocalizedError("WARNING_LOST_CONTROLLER_ANY") );
	}
	else
	{
		SetTextPrompt( Controller.LiveFunc.LocalizedError("WARNING_LOST_CONTROLLER_START") );
		bForceStart=true;
		ReplacePromptText("%d", String(LostControllerIndex+1));
	}

	if (LostControllerIndex != -1)
		SetTimer(0.1,true);
}

event Timer()
{
    if( Controller.LiveFunc.IsControllerConnected(LostControllerIndex) )
    {
        GUILog("Controller was reconnected, pause=" $bPausedGame);
        SetTimer(0, false);
        if( !bForceStart )
        {
            Controller.CloseMenu(false);
        }
    }
}

function InternalOnClose(optional Bool bCancelled)
{
	if (bPausedGame)
		PlayerOwner().SetPause(false);
}

function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if (((LostControllerIndex == -1) || (Id == LostControllerIndex)) && (iCode == XC_Start))
	{
		Controller.CloseMenu(false);
		return true;
	}

	return Super.SAB_OnXControllerEvent(Id, iCode);
}

function bool ShouldShowControllerInfo(int inPlayerIndex)
{
	return false;
}

static function bool TestLostController(gbx_ScreenABXY me, int iControllerId, optional bool bNotBound)
{
	local bool bIsLostNow;

	if (iControllerId == -1)
		return false;

	if (me.Controller.ControllerIdInUse[iControllerId] == 0)
		return false;

	bIsLostNow = false;
	if (me.Controller.ViewportOwner.Actor.Level.IsMenuMap())
	{
		if (!me.Controller.LiveFunc.IsControllerConnected(iControllerId))
			bIsLostNow = true;
	}
	else
	{
		if (me.Controller.LiveFunc.IsControllerLost(iControllerId))
			bIsLostNow = true;
	}
/*
	if (bIsLostNow)
	{
		if (me.Controller.MenuIsOpen("GUI.gbx_DlgControllerLost"))
		{
			me.Controller.ControllerIdInUse[iControllerId] = 0;
			return true;
		}
	}
*/	
	if (me.bDeferControllerLoss)
	{
		if (default.iDeferredControllerLoss == -1)
		{
			if (bIsLostNow)
			{
				me.GUILog( "gbx_DlgControllerLost deferring loss for ControllerIndex=" $iControllerId );
				default.iDeferredControllerLoss = iControllerId;
				return false;
			}
		}

		if (default.iDeferredControllerLoss == iControllerId)
		{
			if (!bIsLostNow)
			{
				me.GUILog( "gbx_DlgControllerLost resetting deferred loss for ControllerIndex=" $iControllerId );
				default.iDeferredControllerLoss = -1;
				return false;
			}
		}

		return false;
	}

	if (default.iDeferredControllerLoss != -1)
	{
		me.GUILog( "gbx_DlgControllerLost invoking deferred loss for ControllerIndex=" $iControllerId );
		iControllerId = default.iDeferredControllerLoss;
		default.iDeferredControllerLoss = -1;
	}
	else if (!bIsLostNow || (me.Controller.ControllerIdInUse[iControllerId] == 0))
	{
		return false;
	}

	me.Controller.ControllerIdInUse[iControllerId] = 0;
	me.GUILog( "gbx_DlgControllerLost invoked for ControllerIndex=" $iControllerId );

	if (bNotBound)
		me.Controller.OpenMenu("GUI.gbx_DlgControllerLost", "-1");
	else
		me.Controller.OpenMenu("GUI.gbx_DlgControllerLost", String(iControllerId));

	return true;
}

//function TestLinkLiveLoss(optional bool bOpened);

defaultproperties
{
    ScreenTitle="Controller Lost"

	QuestionType=SQT_CUSTOM
	PromptType=SPT_None

	bAllowedAsLast=true
	bRequireFullScreen=true
	bMergeAStart=false
	iDeferredControllerLoss=-1

	bTopMost=127
}
