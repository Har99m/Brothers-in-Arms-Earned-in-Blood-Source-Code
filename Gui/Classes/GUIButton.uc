// ====================================================================
//  Class:  GUI.GUIButton
//
//	GUIButton - The basic button class
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUIButton extends GUIComponent
		Native;

cpptext
{
		void Draw(UCanvas* Canvas);
}		
		
var(Menu)		localized	string			Caption;
var(Menu)					bool			bNoArrowNavigation;
var(Menu)					bool			bForceCaps;			// Automatically call Caps() on contents of SetCaption()
var							bool			bTransparent;		// don't draw the style's background

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	OnKeyEvent=InternalOnKeyEvent;
    OnXControllerEvent=InternalOnXControllerEvent;
}

function bool InternalOnKeyEvent(out byte Key, out byte State, float delta)
{
	if (!bVisible || bDisabled)
		return false;

	if (key==0x0D && State==3)	// ENTER Pressed
	{
		Controller.PlayClickSound(OnClickSound);
		OnClick(self);
		return true;
	}
	
	if (!bNoArrowNavigation)
	{
		if (key==0x026 && State==1)
		{
			PrevControl(none);
			return true;
		}
				
		if (key==0x028 && State==1)
		{
			NextControl(none);
			return true;
		}
	}

	return false;
}

function bool InternalOnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if ((iCode==XC_Start) || (iCode==XC_A))	// added in case we're not merging
    {
 		Controller.PlayClickSound(OnClickSound);
   		OnClick(Self);
        return true;
    }
    return false;
}

function int GetCaptionPos(Canvas C, bool bCaptionFront)
{
	local int XL, YL;

	Style.TextSize(C, MenuState, Caption, XL, YL);

	XL = Min(XL, ActualWidth());

	// always centered...
	if (bCaptionFront)
		return ActualLeft() + 0.5 * (ActualWidth() - XL);
	else
		return ActualLeft() + 0.5 * (ActualWidth() + XL);
}

function SetCaption(optional string S)
{
	if (bForceCaps)
		Caption = CapsL(S);
	else
		Caption = S;
}

event ButtonPressed();		// Called when the button is pressed;
event ButtonReleased();		// Called when the button is released;

defaultproperties
{
	StyleName="RoundButton"	
	bAcceptsInput=true
	bCaptureMouse=True
	bNeverFocus=false
	bTabStop=true
	WinHeight=0.06
	WinWidth=0.15000
	bMouseOverSound=true
	OnClickSound=CS_Click
	bNoArrowNavigation=false
	bTransparent=false
}
