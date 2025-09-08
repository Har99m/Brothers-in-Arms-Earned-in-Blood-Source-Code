class gbx_DlgMPRestartMission extends gbx_MenuLayoutScreen;


var Automated GUILabel				lblHeader;

var bool							bLoadCheckpoint;
var bool							bNeedsHelp;

var localized string 				StringPromptRestart;
var localized string 				StringPromptRestart_ch;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = OnAButton;
	bLoadCheckpoint = class'GameProfile'.static.ProfileHasCheckpoint(PlayerOwner().Level, true);

	if (bLoadCheckpoint)
	{
		bNeedsHelp = PlayerOwner().Level.MissionManager.SkirmishShouldHelpWithCheckpoint();
		lblHeader.SetCaption(StringPromptRestart_ch);
		SetupAButton(StringSelect);
		SetupBButton(StringBack);
	}
	else
	{
		lblHeader.SetCaption(StringPromptRestart @ class'gbx_ScreenQuestion'.default.StringAreYouSure);
		MyComponents[0].Hide();
		MyComponents[1].Hide();
		SetupAButton(StringYes);
		SetupBButton(StringNo);
	}

	// preserve the fade if we're in game-over state
	if (ParentPage.IsA('gbx_SkirmishGameOver'))
	{
		Background = ParentPage.Background;
		BackgroundColor = ParentPage.BackgroundColor;
		BackgroundRStyle = ParentPage.BackgroundRStyle;
		bHideParent = true;
	}
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	if (!bLoadCheckpoint)
		return false;

	switch (button)
	{
		case 0:	//"Load Last Checkpoint"
			if (bNeedsHelp)
				Controller.ReplaceMenu("GUI.gbx_DlgPlayerHelp");
			else
				class'gbx_PopupMenuMPServer'.static.DoEndGame(Controller, true);

			return true;

		case 1:	//"Start from the Beginning"
			class'GameProfile'.static.ClearProfileCheckpoint(PlayerOwner().Level, true);
			class'gbx_PopupMenuMPServer'.static.DoEndGame(Controller, true);
			return true;
	}

	return false;
}

function OnAButton()
{
	if (bLoadCheckpoint)
		return;

	class'gbx_PopupMenuMPServer'.static.DoEndGame(Controller, true);
}

defaultproperties
{
	LayoutSpacing=0.01
	LayoutPivotPoint=0.65

	MyComponents(0)=cBtnOption
	MyComponents(1)=cBtnOption

	ScreenTitle="Restart Mission"
	MyCaptions(0)="Load Last Checkpoint"
	MyCaptions(1)="Start from the Beginning"

	bLoadCheckpoint=false;

	StringPromptRestart="You are about to restart the current mission."
	StringPromptRestart_ch="You are about to restart the current mission, but there is a saved checkpoint.  Would you like to start from the beginning or start from the last checkpoint?"

	Begin Object Class=GUILabel Name=cSMPRestartHeader
		StyleName="LargeButton"
		DrawMenuState=1
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Right
		bMultiline=true
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		WinWidth=0.900000
		WinHeight=0.36000
		WinLeft=0.050000
		WinTop=0.160000
	End Object
	lblHeader=cSMPRestartHeader

	bHideParent=false
	Background=Texture'WhiteTexture'
	BackgroundColor=(R=13,G=5,B=8,A=235)
	BackgroundRStyle=MSTY_Alpha
}
