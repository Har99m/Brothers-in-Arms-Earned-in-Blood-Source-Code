
class gbx_ProfileChooserMenuBase extends gbx_ProfileChooserSubMenu;

var automated array<GUIComponent>	MyComponents;
var localized array<string>			MyCaptions;
var array<bool>						IsReadyButton;

var GUIComponent					MyFocusedControl;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local int i;
	Super.InitComponent(MyController, MyOwner);

	for (i=0; i<MyComponents.Length; i++)
	{
		MyComponents[i].SetCaption(MyCaptions[i]);
		MyComponents[i].OnClick = OnButtonClick;
		MyComponents[i].TabOrder = i;
	}

	DoComponentLayout();
}

function DoComponentLayout()
{
	LayoutControlArray(MyComponents, 0.4750, 0.01, LA_Center);
	MapControls();

	MoveFocusToControl(FocusedControl);
}

function SubMenuOnShow()
{
	Super.SubMenuOnShow();

	MoveFocusToControl(MyComponents[0]);
	SetReady(false);
}

function SetReady(bool bSetReady)
{	
	local int i;

	Super.SetReady(bSetReady);
	UpdateMenuButtonStates();

	// reset captions, flashing
	if (!bSetReady)
	{
		for (i=0; i<MyComponents.Length; i++)
		{
			if (IsReadyButton[i])
			{
				MyComponents[i].SetCaption(MyCaptions[i]);
				MyComponents[i].pulseStyle = CPS_None;
			}
		}
	}
}

function UpdateMenuButtonStates()
{
	local int i;

	for (i=0; i<MyComponents.Length; i++)
	{
		if (MyChooserRoot.bReady && (MyComponents[i] != MyFocusedControl))
			SetMenuButtonEnabled(i, false);
		else
			SetMenuButtonEnabled(i, true);
	}

	if (GetFirstControl() != -1)
	{
		if ((MyFocusedControl == None) || MyFocusedControl.bDisabled)
		{
			for (i=0; i<MyComponents.Length; i++)
			{
				if (!MyComponents[i].bDisabled)
					MyComponents[i].MenuStateChange(MSAT_Blurry);
			}

			if (GetComponentIndex(FocusedControl) != -1)
				MoveFocusToControl(FocusedControl);
			else
				MoveFocusToControl(MyComponents[GetFirstControl()]);
		}
	}
}

function SetMenuButtonEnabled(int index, bool bEnable)
{
	MyComponents[index].EnableControl(bEnable);
}

function MoveFocusToControl(GUIComponent comp)
{
	if (MyFocusedControl != None)
		MyFocusedControl.MenuStateChange(MSAT_Blurry);

	comp.MenuStateChange(MSAT_Focused);
	MyFocusedControl = comp;
	FocusedControl = None;
}

event LoseFocus(GUIComponent Sender)
{
	Super.LoseFocus(Sender);
	MoveFocusToControl(MyFocusedControl);
}

function int GetComponentIndex(GUIComponent comp)
{
	local int i;

	if (comp != None)
	{
		for (i=0; i<MyComponents.Length; i++)
		{
			if (MyComponents[i] == comp)
				return i;
		}
	}

	return -1;
}

function int GetFirstControl()
{
	if (!MyComponents[0].bDisabled)
		return 0;

	return GetNextControl(0, false);
}

function int GetNextControl(int start, bool bWrap)
{
	local int i;

	i = start+1;
	while(i != start)
	{
		if (i >= MyComponents.Length)
		{
			if (!bWrap)
				break;
			else
			{
				i = 0;
				continue;
			}
		}

		if (!MyComponents[i].bDisabled)
			return i;

		i++;
	}

	return -1;
}

function int GetPrevControl(int start, bool bWrap)
{
	local int i;

	i = start-1;
	while(i != start)
	{
		if (i < 0)
		{
			if (!bWrap)
				break;
			else
			{
				i = MyComponents.Length - 1;
				continue;
			}
		}

		if (!MyComponents[i].bDisabled)
			return i;

		i--;
	}

	return -1;
}

function bool OnCursor(byte Id, eXControllerCodes iCode)
{
	local int i;

	if (!MyChooserRoot.bReady)
	{
		i = GetComponentIndex(MyFocusedControl);
		
		if (i == -1)
		{
			i = GetFirstControl();
		}
		else if (iCode == XC_PadUp)
		{
			i = GetPrevControl(i, true);
		}
		else if (iCode == XC_PadDown)
		{
			i = GetNextControl(i, true);
		}

		if ((i != -1) && (MyFocusedControl != MyComponents[i]))
		{
			MoveFocusToControl(MyComponents[i]);

			Controller.PlayClickSound(EClickSound.CS_Focus);
		}
	}

	return true;
}

function OnBButton()
{
	if (MyChooserRoot.bReady)
	{
		Controller.PlayClickSound(EClickSound.CS_Back);
		SetReady(false);
	}
	else
		Super.OnBButton();
}

function bool MenuButtonActivated(GUIComponent which, int buttonIndex)
{
	if (buttonIndex == -1) return false;

	if (IsReadyButton[buttonIndex])
	{
		SetReady(true);
		MyComponents[buttonIndex].SetCaption(MyChooserRoot.StringWaiting);
		MyComponents[buttonIndex].pulseStyle = CPS_Slow;
	}

	return true;
}

function OnAButton()
{
	Controller.PlayClickSound(EClickSound.CS_Click);
	OnButtonClick(MyFocusedControl);
}

function bool OnButtonClick(GUIComponent Sender)
{
	local int i;

	i = GetComponentIndex(Sender);
	if (i != -1)
		return MenuButtonActivated(Sender, i);

	return false;
}

function DrawChooserPanel(Canvas C)
{
	if (!MyChooserRoot.bReady)
	{
		if (MyChooserRoot.PagePlayerIndex == 0)
			MyChooserRoot.ChooserBase.DrawFocusedControl(C, MyFocusedControl, -1);
		else
			MyChooserRoot.ChooserBase.DrawFocusedControl(C, MyFocusedControl, 1);
	}
}

function SetupHelpButtons()
{
	MyChooserRoot.SetupAButton(MyChooserRoot.ChooserBase.StringSelect);
	MyChooserRoot.SetupBButton(MyChooserRoot.ChooserBase.StringBack);
}

function Tick()
{
	Super.Tick();
	if (!bVisible) return;

	UpdateMenuButtonStates();
}


defaultproperties
{
	Begin Object Class=GUIButton Name=cChooserMenuButton
		StyleName="LargeButton"
		WinWidth=0.900000
		WinHeight=0.06000
		WinLeft=0.050000
		WinTop=0.250000
		TabOrder=0
	End Object
}
