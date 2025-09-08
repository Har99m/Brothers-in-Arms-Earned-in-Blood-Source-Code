// =======================================================================================================================================================
// gbx_MenuLayoutScreen
// Holds an array of components, automatically laid out
// =======================================================================================================================================================

class gbx_MenuLayoutScreen extends gbx_ScreenABXY
	abstract;

var automated array<GUIComponent>	MyComponents;
var localized array<string>			MyCaptions;

var float							LayoutPivotPoint;
var float							LayoutSpacing;
var ELayoutAlign					LayoutPivotStyle;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i;

	Super.InitComponent(MyController, MyOwner);

	if (MyComponents.Length != MyCaptions.Length)
		GUILog("WARNING: Menu " $ScreenTitle $" has different component and caption array lengths.");

	for (i=0; i<MyComponents.Length; i++)
	{
		MyComponents[i].SetCaption(MyCaptions[i]);
		MyComponents[i].OnClick = LayoutScreenButtonClick;
		MyComponents[i].OnChange = LayoutScreenButtonChanged;
		MyComponents[i].TabOrder = i;
	}

	hBtnA.TabOrder = i++;
	hBtnB.TabOrder = i++;
	hBtnX.TabOrder = i++;
	hBtnY.TabOrder = i++;

	DoComponentLayout();
}

function DoComponentLayout()
{
	LayoutControlArray(MyComponents, LayoutPivotPoint, LayoutSpacing, LayoutPivotStyle);
	MapControls();
	FocusFirst(none);
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	return true;
}

function OnComponentChanged(int button, GUIComponent Sender);

function bool LayoutScreenButtonClick(GUIComponent Sender)
{
	local int i;

	for (i=0; i<MyComponents.Length; i++)
	{
		if (MyComponents[i] == Sender)
			return OnComponentActivate(i, Sender);
	}

	return false;
}

function LayoutScreenButtonChanged(GUIComponent Sender)
{
	local int i;

	for (i=0; i<MyComponents.Length; i++)
	{
		if (MyComponents[i] == Sender)
		{
			OnComponentChanged(i, Sender);
			break;
		}
	}
}

function bool ScreenOnDraw(Canvas C)
{
	DrawFocusedControl(C);

	return Super.ScreenOnDraw(C);	// still do the other stuff
}

// TODO REMOVEME
function OpenDebugMenu()
{
	Controller.OpenMenu("GUI.gbx_MenuDebug");
}

function bool EnableDebugMenu()
{
	if (class'GUI.gbx_MenuDebug'.Default.bEnableDebug)
	{
		SetupXButton("Debug Menu");
		OnXButtonEvent = OpenDebugMenu;
		return true;
	}

	return false;
}

// 37=left
// 38=up
// 39=right
// 40=down
// 32=space
function bool SAB_KeyEvent(out byte Key,out byte State,float delta)
{
	local int i;

	if (HelpButtonHasFocus() && (State == 1))
	{
		if (Key == 38)	// up
		{
			for (i=MyComponents.Length-1; i>= 0; i--)
			{
				if (MyComponents[i].bVisible && !MyComponents[i].bDisabled)
				{
					MyComponents[i].SetFocus(None);
					break;
				}
			}

			return true;
		}
		else if (Key == 40)
		{
			for (i=0; i<MyComponents.Length; i++)
			{
				if (MyComponents[i].bVisible && !MyComponents[i].bDisabled)
				{
					MyComponents[i].SetFocus(None);
					break;
				}
			}

			return true;
		}
	}
	else if ((GUIMenuOption(FocusedControl) != None) && (State == 1))
	{
		if (Key == 38)
		{
			PrevControl(FocusedControl);
			return true;
		}
		else if (Key == 40)
		{
			NextControl(FocusedControl);
			return true;
		}
	}

	return Super.SAB_KeyEvent(Key,State,delta);
}

defaultproperties
{
	LayoutPivotPoint=0.46
	LayoutSpacing=0.015
	LayoutPivotStyle=LA_Center

//	MyComponents(0)=
//	MyComponents(1)=
//	MyComponents(2)=
//	MyComponents(3)=
//	MyComponents(4)=
//	MyComponents(5)=

//	MyCaptions(0)=""
//	MyCaptions(1)=""
//	MyCaptions(2)=""
//	MyCaptions(3)=""
//	MyCaptions(4)=""
//	MyCaptions(5)=""

	// widget prototype classes
	Begin Object Class=GUIButton Name=cBlockMenuButton
		bFocusOnWatch=true
		StyleName="MainButton"
		WinWidth=0.800000
		WinHeight=0.08000
		WinLeft=0.100000
		WinTop=0.20000
	End Object

	Begin Object Class=GUIButton Name=cBtnOption
		bFocusOnWatch=true
		StyleName="LargeButton"
		WinWidth=0.800000
		WinHeight=0.05000
		WinLeft=0.100000
		WinTop=0.250000
		TabOrder=0
	End Object

	Begin Object Class=moSpinListControl Name=cSpinMenuOption
		bFocusOnWatch=true
		LabelJustification=TXTA_Right
		CaptionWidth=0.50
		ComponentWidth=0.45
		WinWidth=0.90
		WinHeight=0.052000
		WinLeft=0.050
		WinTop=0.28000
		bHeightFromComponent=false
	End Object
	Begin Object Class=moSpinListControl Name=cSpinMenuOptionV
		bFocusOnWatch=true
		LabelJustification=TXTA_Center
		CaptionWidth=0.50
		ComponentWidth=0.40
		WinWidth=0.42000000
		WinHeight=0.1000
		WinLeft=0.0500000
		WinTop=0.28000
		bHeightFromComponent=false
		bVerticalLayout=true
	End Object


	Begin Object Class=moEditBox Name=cEditMenuOption
		bFocusOnWatch=true
		LabelJustification=TXTA_Right
		CaptionWidth=0.50
		ComponentWidth=0.45
		WinWidth=0.90
		WinHeight=0.052000
		WinLeft=0.050
		WinTop=0.28000
		bHeightFromComponent=false
	End Object
	Begin Object Class=moEditBox Name=cEditMenuOptionV
		bFocusOnWatch=true
		LabelJustification=TXTA_Center
		CaptionWidth=0.50
		ComponentWidth=0.40
		WinWidth=0.42000000
		WinHeight=0.1000
		WinLeft=0.0500000
		WinTop=0.28000
		bHeightFromComponent=false
		bVerticalLayout=true
	End Object


	Begin Object Class=moPasswordBox Name=cEditPasswordMenuOption
		bFocusOnWatch=true
		LabelJustification=TXTA_Right
		CaptionWidth=0.50
		ComponentWidth=0.45
		WinWidth=0.90
		WinHeight=0.052000
		WinLeft=0.050
		WinTop=0.28000
		bHeightFromComponent=false
	End Object
}
