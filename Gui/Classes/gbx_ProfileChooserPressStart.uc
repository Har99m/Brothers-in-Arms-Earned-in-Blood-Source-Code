
class gbx_ProfileChooserPressStart extends gbx_ProfileChooserSubMenu;

var Automated GUILabel							lblPressStart;

var localized string							strPressStart;
var localized string							strInsertController;

var bool										bControllerConnected;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnDrawPre = PressStartOnDraw;
}

function bool PressStartOnDraw(Canvas C)
{
//	C.SetDrawColor(13, 5, 8, 200);
//	lblPressStart.DrawComponentBackground(C);
	
	return false;
}

function SubMenuOnShow()
{
	MyChooserRoot.ChooserBase.CountConnectedControllers();
	Super.SubMenuOnShow();
}

function bool ControllerConnected()
{
	// if we're mapped and this controller is plugged in, we're good
	if ((MyChooserRoot.GetControllerIndex() != -1) && (Controller.LiveFunc.IsControllerConnected(MyChooserRoot.GetControllerIndex())))
		return true;

	// otherwise, we're good if we have enough controllers plugged in
	return (MyChooserRoot.ChooserBase.ConnectedControllerCount > MyChooserRoot.ChooserBase.UsedControllerCount);
}

function Tick()
{
	if (bShowing || (ControllerConnected() != bControllerConnected))
	{
		if (Controller.bHandledInput)
			bControllerConnected = ControllerConnected();
		else
			bControllerConnected = false;

		if (bControllerConnected)
			lblPressStart.SetCaption(strPressStart);
		else
			lblPressStart.SetCaption(strInsertController);

		SetupHelpButtons();
	}

	UpdateBackButton();

	Super.Tick();
}

function UpdateBackButton()
{
	if (bControllerConnected && (MyChooserRoot.PagePlayerIndex == 0))
	{
		if (bShowing)
			MyChooserRoot.SetupBButton();

		if (MyChooserRoot.CanOtherCancel() && !MyChooserRoot.hbtnB.bVisible)
			MyChooserRoot.SetupBButton(MyChooserRoot.ChooserBase.StringBack);
		else if (!MyChooserRoot.CanOtherCancel() && MyChooserRoot.hbtnB.bVisible)
			MyChooserRoot.SetupBButton();
	}
}

function SetupHelpButtons()
{
	if (bControllerConnected)
	{
		MyChooserRoot.SetupAButton();

		if (MyChooserRoot.PagePlayerIndex == 1)
		{
/*	TODO: do we want "leave" for P2?
			if (MyChooserRoot.HasProfile())
			{
				MyChooserRoot.SetupBButton(MyChooserRoot.ChooserBase.StringLeave);
			}
			else
*/
				MyChooserRoot.SetupBButton();
		}
		else
			UpdateBackButton();
	}
	else
	{
		MyChooserRoot.SetupAButton();
		MyChooserRoot.SetupBButton();
	}
}

function OnBButton()
{
/*	TODO: do we want "leave" for P2?
	if (MyChooserRoot.PagePlayerIndex == 1)
	{
		if (MyChooserRoot.HasProfile())
		{
			MyChooserRoot.SetProfile("");
			SetupHelpButtons();
			return;
		}
	}
*/
	Super.OnBButton();
}

defaultproperties
{
	strPressStart="Press START to Join"
	strInsertController="Connect Controller to Join"

	Begin Object Class=GUILabel Name=clblPressStart
		StyleName="LargeButton"
		DrawMenuState=2
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Center
		WinWidth=0.8
		WinHeight=0.6
		WinLeft=0.10
		WinTop=0.2
		bNeverFocus=true
		bMultiLine=true
		pulseStyle=CPS_Slow
	End Object
	lblPressStart=clblPressStart
}
