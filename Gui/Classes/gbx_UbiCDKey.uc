class gbx_UbiCDKey extends gbx_MenuLayoutScreen;

var moEditBox						EditCDKEY;
var int								CDKEYLen;
var localized string				StringCDKeyLabel;
var string							StringCDKey;
var bool							bCDKeyValidated;
var bool							bCDKeyClose;

static function string GetCDKey() {return default.StringCDKey;}
static function bool IsCDKeyValidated() {return default.bCDKeyValidated;}
static function bool IsCDKeyMenuClose() {return default.bCDKeyClose;}

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	InitExecution();

	Super.InitComponent(MyController, MyOwner);
	
	EditCDKEY = moEditBox(MyComponents[0]);
	EditCDKEY.MyEditBox.MaxWidth = CDKEYLen;
//	EditCDKEY.MyEditBox.MinWidth = CDKEYLen;

	EditCDKEY.SetCaption(StringCDKeyLabel);
	EditCDKEY.SetText(GetCDKey());
	
	OnAButtonEvent = OnOk;
	OnBButtonEvent = OnCancel;
	OnClose = CDKeyClose;

	default.bCDKeyValidated = false;
	default.bCDKeyClose = false;
	GotoState('Init');
}

function OnOK ()
{
	default.StringCDKey = EditCDKEY.GetText();
	default.bCDKeyValidated = true;
	Controller.CloseMenu();
}

function OnCancel ()
{
	Controller.CloseMenu();
}


function CDKeyClose(optional Bool bCancelled)
{
	default.bCDKeyClose = true;
}

state Init
{
	function BeginState()
    {
		SetupBButton(BCaption);
		SetupAButton(ACaption);

		OnComponentChanged(0,self);
	}
}


defaultproperties
{
	Begin Object Class=moEditBox Name=cEditCDKey
		bFocusOnWatch=true
		LabelJustification=TXTA_Right
		CaptionWidth=0.37
		ComponentWidth=0.58
		WinWidth=0.90
		WinHeight=0.052000
		WinLeft=0.050
		WinTop=0.28000
		bHeightFromComponent=false
	End Object
	
	MyComponents(0)=cEditCDKey
	CDKEYLen=23
	ACaption="OK"
	BCaption="Cancel"

	StringCDKeyLabel="Enter CDKey"
	bShowProfileLabels=false
}
