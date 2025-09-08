
class gbx_ProfileChooserSubMenu extends GUIPanel;

var Automated GUILabel							lblHeader;

var gbx_ProfileChooserNewBase					MyChooserRoot;
var	float										PanelLeft[2];

var bool										bShowing;	// set in on show, cleared in tick
var bool										bRequireLive;

var localized string							strNotSignedIn;
var localized string							strNoProfile;
var localized string							strSignedInGuest;
var localized string							StringPanelHeader;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	MyChooserRoot = gbx_ProfileChooserNewBase(MyOwner);
	OnShow = SubMenuOnShow;

	WinLeft = PanelLeft[MyChooserRoot.PagePlayerIndex];
	lblHeader.SetCaption(StringPanelHeader);
}

function SetupHelpButtons();
function bool OnCursor(byte Id, eXControllerCodes iCode) {return false;}
function OnAButton()
{
	Controller.PlayClickSound(EClickSound.CS_Click);
	MyChooserRoot.StateNext();
}

function OnBButton()
{
	Controller.PlayClickSound(EClickSound.CS_Back);
	MyChooserRoot.StateBack();
}

function SubMenuOnShow()
{
	bShowing = true;

	Tick();
	SetupHelpButtons();

	bShowing = false;
}

function Tick()
{
}

function bool HandleXControllerEvent(byte Id, eXControllerCodes iCode)
{
	switch(iCode)
	{
	case XC_A:
	case XC_Start:
		OnAButton();
		return true;

	case XC_B:
	case XC_Back:
		OnBButton();
		return true;

	case XC_PadUp:
	case XC_PadDown:
	case XC_PadLeft:
	case XC_PadRight:
		return OnCursor(Id, iCode);
	}

	return false;
}

function bool TestReady()
{
	return MyChooserRoot.bReady;
}

function SetReady(bool bSetReady)
{	
	MyChooserRoot.bReady = bSetReady;
}

function ScreenClosed(bool bCancelled);
function FullUpdate();
function DrawChooserPanel(Canvas C);

defaultproperties
{
	WinWidth=0.925
	WinHeight=0.8
	WinTop=0.1
	WinLeft=0.2

	PanelLeft(0)=0.075
	PanelLeft(1)=0.0

	bScaleToParent=true
	bBoundToParent=true
	PropagateVisibility=false

	strNotSignedIn="Signed Out"
	strSignedInGuest="Guest"
	strNoProfile="No Profile"
	StringPanelHeader=""

	Begin Object Class=GUILabel Name=cAC_Header
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bTabStop=false
		WinWidth=0.900000
		WinHeight=0.070000
		WinLeft=0.0500000
		WinTop=0.070000
	End Object
	lblHeader=cAC_Header
}
