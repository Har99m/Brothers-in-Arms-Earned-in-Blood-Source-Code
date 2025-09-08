
class gbx_ScreenLRWB extends gbx_ScreenABXY
	Abstract;

var automated 	GUIHelpButton		hbtnL;
var automated 	GUIHelpButton		hbtnR;
var automated 	GUIHelpButton		hbtnWh;
var automated 	GUIHelpButton		hbtnBl;

var(Menu) localized string			LCaption;
var(Menu) localized string			RCaption;
var(Menu) localized string			WhCaption;
var(Menu) localized string			BlCaption;
var(Menu) localized string			LHint;
var(Menu) localized string			RHint;
var(Menu) localized string			WhHint;
var(Menu) localized string			BlHint;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	// The LRWB will propely call the super for these delegates
	OnPreDraw = ScreenOnPreDraw;
	OnDraw = ScreenOnDraw;
	OnDrawPre = ScreenOnDrawPre;

	OnXControllerEvent=SAB_OnXControllerEvent;

	hbtnL.OnClick = LRScreen_ButtonClick;
	hbtnR.OnClick = LRScreen_ButtonClick;
	hbtnWh.OnClick = LRScreen_ButtonClick;
	hbtnBl.OnClick = LRScreen_ButtonClick;
	
	lblProfileName[0].SetTop(0.70);
	lblProfileName[1].SetTop(0.70);
	hbtnA.SetTop(0.75);
	hbtnB.SetTop(0.75);
	hbtnX.SetTop(0.75);
	hbtnY.SetTop(0.75);

	SetupLButton(LCaption, LHint);
	SetupRButton(RCaption, RHint);
	SetupWhButton(WhCaption, WhHint);
	SetupBlButton(BlCaption, BlHint);
}

// override to provide custom functionality
delegate OnLButtonEvent();
delegate OnRButtonEvent();
delegate OnWhButtonEvent();
delegate OnBlButtonEvent();


function SetupLButton(optional string newCap, optional string newHint) { SetupHelpButton(hBtnL, newCap, newHint); }
function SetupRButton(optional string newCap, optional string newHint) { SetupHelpButton(hBtnR, newCap, newHint); }
function SetupWhButton(optional string newCap, optional string newHint) { SetupHelpButton(hBtnWh, newCap, newHint); }
function SetupBlButton(optional string newCap, optional string newHint) { SetupHelpButton(hBtnBl, newCap, newHint); }



function DrawFocusedControl(Canvas C, optional GUIComponent drawControl, optional int drawDirection, optional int drawController)
{
	// These checks copied from gbx_ScreenABXY so we don't focus on the L, R, White, and Black buttons
	if (drawControl == None)
		drawControl = FocusedControl;

	if ((drawControl == None) || (drawControl == hbtnL) || (drawControl == hbtnR) || (drawControl == hbtnWh) || (drawControl == hbtnBl))
		return;

	Super.DrawFocusedControl( C, drawControl, drawDirection, drawController);
}



function bool ScreenOnPreDraw(Canvas C)
{
	return Super.ScreenOnPreDraw(C);
}

function bool ScreenOnDrawPre(Canvas C)
{
	local float topBarHeight, extra, bottomBarHeight;

	if (!bVisible)
		return false;

	topBarHeight = 0.18 * ActualHeight();
	bottomBarHeight = 0.25 * ActualHeight();
	extra = 0.02 * ActualHeight();


	C.DrawColor = Controller.BackgroundBoxColor;
	C.DrawColor.A = 255;

	C.SetPos(-5.0, -extra);
	C.DrawTileTiledClip(	Texture't_interface_mb.hud.interface_comp', 
							C.ClipX + 10, topBarHeight, 
							284, 128, 128, 128,
							32, 32);

	C.SetPos(-5.0, C.ClipY - bottomBarHeight + extra);
	C.DrawTileTiledClip(	Texture't_interface_mb.hud.interface_comp', 
							C.ClipX + 10, bottomBarHeight, 
							284, 128, 128, 128,
							32, 32);

	return false;	// still do the other stuff
}

function bool ScreenOnDraw(Canvas C)
{
	return Super.ScreenOnDraw(C);
}



// =======================================================================================================================================================
// Input handling
// =======================================================================================================================================================
// if overriding OnXControllerEvent, simply call SAB_OnXControllerEvent as a fallback case
function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	Super.SAB_OnXControllerEvent(Id,iCode);
	if (iCode == XC_LeftTrigger)
	{
		if (hbtnL.bVisible && !hbtnL.bDisabled)
		{
			OnLButtonEvent();
			return false;
		}
	}
	else if (iCode == XC_RightTrigger)
	{
		if (hbtnR.bVisible && !hbtnR.bDisabled)
		{
			OnRButtonEvent();
			return true;
		}
	}
	else if (iCode == XC_White)
	{
		if (hbtnWh.bVisible && !hbtnWh.bDisabled)
		{
			OnWhButtonEvent();
			return true;
		}
	}
	else if (iCode == XC_Black)
	{
		if (hbtnBl.bVisible && !hbtnBl.bDisabled)
		{
			OnBlButtonEvent();
			return true;
		}
	}

	return false;
}

function bool LRScreen_ButtonClick(GUIComponent Sender)
{
	local GUIButton Selected;

	Selected = GUIButton(Sender);
	if (Selected == None) return false;

	switch (Selected)
	{
		case hbtnL:
			OnLButtonEvent(); return true; break;
		case hbtnR:
			OnRButtonEvent(); return true; break;
		case hbtnWh:
			OnWhButtonEvent(); return true; break;
		case hbtnBl:
			OnBlButtonEvent(); return true; break;
	}

	return false;
}

defaultproperties
{
	// second-to-bottom row, help buttons
	Begin Object Class=GUIHelpLButton Name=cMP_hbtnL
		WinLeft=0.03750
		WinTop=0.840000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	hbtnL=cMP_hbtnL

	Begin Object Class=GUIHelpRButton Name=cMP_hbtnR
		WinLeft=0.26875
		WinTop=0.840000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	hbtnR=cMP_hbtnR

	Begin Object Class=GUIHelpWhButton Name=cMP_hbtnWh
		WinLeft=0.50000
		WinTop=0.840000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	hbtnWh=cMP_hbtnWh

	Begin Object Class=GUIHelpBlButton Name=cMP_hbtnBl
		WinLeft=0.73125
		WinTop=0.840000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	hbtnBl=cMP_hbtnBl

	LCaption=""
	RCaption=""
	WhCaption=""
	BlCaption=""
	LHint=""
	RHint=""
	WhHint=""
	BlHint=""
}
