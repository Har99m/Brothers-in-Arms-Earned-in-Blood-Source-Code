class gbx_OptionsScreen extends gbx_MenuLayoutScreen;

var() Automated GUILabel			lblTextPrompt;

var gbx_MenuOptions					OptionsMenuPage;
var gbx_MenuOptionsPC				OptionsMenuPagePC;	//NAC WORKS FOR NOW

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	SetupXButton(StringDefaults);

	OnAButtonEvent = OnApply;
	OnBButtonEvent = OnCancel;
	OnXButtonEvent = OnDefaults;
	EnableApply(false);

	OptionsMenuPage = gbx_MenuOptions(ParentPage);
	OptionsMenuPagePC = gbx_MenuOptionsPC(ParentPage);  //NAC WORKS FOR NOW
}

event Opened(GUIComponent Sender)
{
	Super.Opened(Sender);

	PageOptionsInit();
}

function PageOptionsInit();
function bool PageOptionsChanged() {return false;}
function PageOptionsSave();
function PageOptionsCancel();
function PageOptionsDefaults();

function OnComponentChanged(int button, GUIComponent Sender)
{
	EnableApply(!PageOptionsChanged());
}

function OnApply()
{

	if (PageOptionsChanged())
	{
		PageOptionsSave();
		OptionsMenuPage.bSettingsChanged = true;
		OptionsMenuPagePC.bSettingsChanged = true; //NAC: WORKS FOR NOW
	}

	BaseOnAButton();
}

function OnCancel()
{
	PageOptionsCancel();
	BaseOnBButton();
}

function OnDefaults()
{
	Controller.PlayClickSound(EClickSound.CS_Click);
	PageOptionsDefaults();
}

function EnableApply(optional bool bDisabled)
{
	if (bDisabled)
		SetupAButton();
	else
		SetupAButton(ACaption);
}

function EnableOption(int iCtrlIndex, bool bEnable)
{
	MyComponents[iCtrlIndex].EnableControl(bEnable);
}

function SetNoYesOption(int iCtrlIndex, bool bSetYes)
{
	if (bSetYes)
		moSpinListControl(MyComponents[iCtrlIndex]).SetIndex(1);
	else
		moSpinListControl(MyComponents[iCtrlIndex]).SetIndex(0);
}
function bool GetNoYesOption(int iCtrlIndex)
{
	return moSpinListControl(MyComponents[iCtrlIndex]).GetIndex() == 1;
}
function bool NoYesOptionChanged(int iCtrlIndex, bool bOldYes)
{
	return GetNoYesOption(iCtrlIndex) != bOldYes;
}

function SetIntOption(int iCtrlIndex, int newIndex)
{
	moSpinListControl(MyComponents[iCtrlIndex]).SetIndex(newIndex);
}
function int GetIntOption(int iCtrlIndex)
{
	return moSpinListControl(MyComponents[iCtrlIndex]).GetIndex();
}
function bool IntOptionChanged(int iCtrlIndex, int oldIndex)
{
	return GetIntOption(iCtrlIndex) != oldIndex;
}

function TrimSpaces(out string s)
{
	while( Left(s,1)==" " || Asc(Left(s,1))==9 )
		s = Mid(s, 1);

	while( Right(s,1)==" " || Asc(Left(s,1))==9 )
		s = Left(s, Len(s)-1);
}

function string ParseKeyBindingToken(out string strIn)
{
	local string s;

	s = ParseTokenDelimited(strIn, "|");
	TrimSpaces(s);

	return s;
}

defaultproperties
{
	PagePlayerIndex=-3
	ACaption="Apply"

	Begin Object Class=GUILabel Name=cChangedPrompt
		StyleName="MenuOptionCaption"
		DrawMenuState=2
		TextAlign=TXTA_Center
		bAcceptsInput=false
		bTabStop=false
		bDrawToFit=true
		WinWidth=0.900000
		WinHeight=0.050000
		WinLeft=0.050000
		WinTop=0.7200000
	End Object
	lblTextPrompt=cChangedPrompt
}
