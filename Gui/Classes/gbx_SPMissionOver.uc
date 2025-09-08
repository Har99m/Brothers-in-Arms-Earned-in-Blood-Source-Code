
class gbx_SPMissionOver extends GUIPage
	Abstract;

var() Automated GUILabel			lblObjComplete[3];
var automated 	GUIHelpButton		hbtnA;
var automated 	GUIHelpButton		hbtnB;

var localized string				ACaption;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	hbtnA.OnClick = MissionOverButtonClick;
	hbtnB.OnClick = BackButtonClick;
	hbtnA.SetCaption(ACaption);
	hbtnB.SetCaption(class'gbx_ScreenABXY'.default.StringBack);

	OnKeyEvent = MissionOverKeyEvent;
	OnXControllerEvent=MissionOverXControllerEvent;
	OnDraw = MissionOverOnDraw;
	OnCanClose = CanClose;
}

function SetCaptions(optional string capBottom, optional string capTop, optional string capTop2)
{
	lblObjComplete[0].SetCaption(capTop2);
	lblObjComplete[1].SetCaption(capTop);
	lblObjComplete[2].SetCaption(capBottom);
}

function bool CanClose(optional Bool bCancelled) {return false;}

function OnAButton();

function OnBButton()
{
	Controller.PlayClickSound(EClickSound.CS_Back);
	Controller.OpenMenu(class'GameEngine'.default.PopupSPMenuClass);
}

function bool MissionOverXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if ((iCode == XC_A))
	{
		OnAButton();
		return true;
	}
	else if ((iCode == XC_Start) || (iCode == XC_Back) || (iCode == XC_B))
	{
		OnBButton();
		return true;
	}

	return false;
}

function bool MissionOverKeyEvent(out byte Key,out byte State,float delta)
{
	if (((key == 37) || (key == 39)) && (State == 1))
	{
		if (FocusedControl == hbtnA)
			hbtnB.SetFocus(None);
		else
			hbtnA.SetFocus(None);
	}
	if ((Key == 13) && (State == 3))	// IK_Enter, IST_Release
	{
		OnAButton();
		return true;
	}
	else if ((Key == 27) && (State == 3))	// IK_Escape, IST_Release
	{
		OnBButton();
		return true;
	}
	return false;
}

function bool MissionOverButtonClick(GUIComponent Sender)
{
	OnAButton();
	return true;
}

function bool BackButtonClick(GUIComponent Sender)
{
	OnBButton();
	return true;
}

function bool MissionOverOnDraw(Canvas C)
{
	local float X, Y, XL, delta;

	delta = HorizontalOffset(0.01);

	X = lblObjComplete[2].GetCaptionPos(C, true) + delta;
	XL = lblObjComplete[2].GetCaptionPos(C, false) - delta - X;
	Y = lblObjComplete[2].VerticalOffset(1.0);

	class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, C, X, Y, XL);

	return false;	// still do the other stuff
}

defaultproperties
{
	Begin Object Class=GUILabel Name=cObjComplete0
		StyleName="LargeButton"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bMultiLine=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.06000
		WinLeft=0.100000
		WinTop=0.280000
	End Object
	lblObjComplete(0)=cObjComplete0
	Begin Object Class=GUILabel Name=cObjComplete1
		StyleName="LargeButton"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bMultiLine=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.06000
		WinLeft=0.100000
		WinTop=0.340000
	End Object
	lblObjComplete(1)=cObjComplete1
	Begin Object Class=GUILabel Name=cObjComplete2
		StyleName="LargeButton"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bMultiLine=true
		bTabStop=false
		WinWidth=0.800000
		WinHeight=0.06000
		WinLeft=0.100000
		WinTop=0.400000
	End Object
	lblObjComplete(2)=cObjComplete2

	// bottom row, help buttons

	Begin Object Class=GUIHelpAButton Name=cMP_hbtnA1
		WinLeft=0.100000
		WinWidth=0.35
		WinTop=0.820000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	Begin Object Class=GUIHelpBButton Name=cMP_hbtnB1
		WinLeft=0.55
		WinWidth=0.35
		WinTop=0.820000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	hbtnA=cMP_hbtnA1
	hbtnB=cMP_hbtnB1

	bAllowedAsLast=true
	bMergeAStart=false
	bCloseNonTopMost=true
}
