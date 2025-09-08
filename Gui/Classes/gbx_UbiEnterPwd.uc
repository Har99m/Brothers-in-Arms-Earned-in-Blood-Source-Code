class gbx_UbiEnterPwd extends gbx_MenuLayoutScreen;

var moEditBox						EditPwd;
var localized string				StringPwdLabel;
var string							StringPwd;
var bool							bPwdClose;
var int							PasswordMaxLen;

static function string GetPwd() {return default.StringPwd;}
static function bool IsPwdMenuClose() {return default.bPwdClose;}

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	InitExecution();

	Super.InitComponent(MyController, MyOwner);
	
	EditPwd = moEditBox(MyComponents[0]);

	EditPwd.SetCaption(StringPwdLabel);
	if (GetPwd() != "P_9wZh3_d")
	    EditPwd.SetText(GetPwd());
	else
	    EditPwd.SetText("");
	EditPwd.MyEditBox.MaxWidth = PasswordMaxLen;
	
	OnAButtonEvent = OnOk;
	OnBButtonEvent = OnCancel;
	OnClose = PwdClose;

	default.bPwdClose = false;
	GotoState('Init');
}

function OnOK ()
{
	default.StringPwd = EditPwd.GetText();
	if (default.StringPwd=="")
	    default.StringPwd="P_9wZh3_d"; //Just so the login is attempted if no password is supplied but OK is pressed.
	Controller.CloseMenu();
}

function OnCancel ()
{
	default.StringPwd = "";
	Controller.CloseMenu();
}


function PwdClose(optional Bool bCancelled)
{
	default.bPwdClose = true;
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
	Begin Object Class=moEditBox Name=cEditJoinServerPwd
		bFocusOnWatch=true
		LabelJustification=TXTA_Center
		CaptionWidth=0.50
		ComponentWidth=0.40
		WinWidth=0.42000000
		WinHeight=0.1000
		WinLeft=0.30
		WinTop=0.28000
		bHeightFromComponent=false
		bVerticalLayout=true
	End Object
	
	MyCaptions(0)="Password"
	MyComponents(0)=cEditJoinServerPwd
	ACaption="OK"
	BCaption="Cancel"
	PasswordMaxLen=8

	StringPwdLabel="Enter Password"
	bShowProfileLabels=false
    bShowOnlineIcon=true
}
