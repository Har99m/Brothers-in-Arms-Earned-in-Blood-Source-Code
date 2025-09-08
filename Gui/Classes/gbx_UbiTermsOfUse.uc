class gbx_UbiTermsOfUse extends gbx_ScreenABXY;

var Automated GUIScrollTextBox			TouListBox;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	local string TouLine;

	InitExecution();
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = OnAccept;
	OnBButtonEvent = OnDecline;
	
	SetupAButton(ACaption);
	SetupBButton(BCaption);

	TouLine = GetTouLine(true);
	ReplaceText(TouLine, Chr(13)$Chr(10), "|");

	TouListBox.SetContent(TouLine);
}

function OnAccept()
{
	Controller.PlayClickSound(EClickSound.CS_Click);
	Controller.ReplaceMenu("GUI.gbx_UbiCreateAccount");
}

function OnDecline()
{
	Controller.CloseMenu(true);
}

defaultproperties
{
	Begin Object Class=GUIScrollText Name=cTouList
		StyleName="NoBackground"
	End Object
	Begin Object Class=GUIScrollTextBox Name=cTouListBox
		StyleName="NoBackground"
		WinWidth=0.75
		WinHeight=0.55
		WinLeft=0.125
		WinTop=0.2
		RenderWeight=0.45
		InitialDelay=0.0
		CharDelay=0
		EOLDelay=0.075
		bNoTeletype=true
		bNoTeletypeCursor=true
		bNeverFocus=false
		bAcceptsInput=true
		bTabStop=true
		TextAlign=TXTA_Center
		MyScrollText=cTouList
	End Object

	TouListBox=cTouListBox
	
	ACaption="I Accept"
	BCaption="Decline"
	bShowProfileLabels=false
}
