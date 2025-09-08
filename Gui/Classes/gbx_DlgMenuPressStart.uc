class gbx_DlgMenuPressStart extends gbx_ScreenABXY;

var() Automated GUILabel				lblTextPrompt;
var() Automated GUIImage				imgLogo;

var bool								bCheckSilentSignin;
var bool								bFoundCrossTitleInvite;
var localized string					StringBegin;
var localized string					AttractModeVideo;
var float								fIdleTime;

const IDLE_TIMEOUT = 115.0;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnXControllerEvent=PressStartOnXController;
	OnCanClose = CanClose;

	// clear out disconnect class, just in case
	class'GameEngine'.default.DisconnectMenuClass = "";
	class'GameEngine'.default.DisconnectMenuArg = "";
	class'GameEngine'.static.StaticSaveConfig();

	class'gbx_ProfileManager'.Static.SetupCameraView(self);

	bCheckSilentSignin = Controller.LiveFunc.IsOffLine() && !Controller.LiveFunc.IsSigningIn();
	lblTextPrompt.SetCaption(StringBegin);

	fIdleTime = 0.0;
	SetTimer(0.25, true);
}

function bool CanClose(optional Bool bCancelled) {return false;}

function Timer()
{
	CheckForAttractMode();
}

function bool PressStartOnXController(byte Id, eXControllerCodes iCode)
{
	local string S;

	ResetIdle();
	if (iCode == XC_Start)
	{
		// verify our space if we have no profile
		if ((class'Engine.GameProfile'.Static.GetProfileCount(PlayerOwner().Level, false) == 0) && !class'gbx_DlgLowStorage'.static.VerifyProfileSpace(self, "GUI.gbx_ProfileManager", true))
			return true;

		// try silent signin if there's no pending x-title invite
		if (bCheckSilentSignin)
		{
			if (!class'gbx_LiveDlgAcceptCrossTitle'.static.CheckForCrossTitleInvite(self) && Controller.LiveFunc.IsOffLine() && !Controller.LiveFunc.IsSigningIn())
			{
				GUILog("Beginning silent Live Logon...");
				S = ConsoleCommand("XLIVE SILENT_LOGON");
				GUILog("... LOGON_SILENT returned " $S);
			}

			bCheckSilentSignin = false;
		}

		// launch the real menu
		Controller.ReplaceMenu(class'GameEngine'.default.MainMenuClass);
		return true;
	}

	return false;
}

function TestLinkLiveLoss(optional bool bOpened);

function bool ShouldShowControllerInfo(int index)
{
	return false;
}

// =======================================================================================================================================================
// Attract mode stuff
// =======================================================================================================================================================
function ResetIdle()
{
	fIdleTime = PlayerOwner().Level.UniversalTimeSeconds + IDLE_TIMEOUT;
}

function CheckForAttractMode()
{
	if (fIdleTime == 0.0)
	{
		ResetIdle();
	}
	else if (PlayerOwner().Level.UniversalTimeSeconds > fIdleTime)
	{
		fIdleTime = 0.0;
		GUILog("CheckForAttactMode: Launching" @AttractModeVideo);

		Controller.StopMusic();
		ConsoleCommand("PLAYMOVIE" @AttractModeVideo @"0 1 0 0 0 640 480");
		Controller.StartMusic();
	}
}

defaultproperties
{
	StringBegin="Please press START to begin"
	BCaption=""
	AttractModeVideo="..\\media\\attract_mode.bik"

	bAllowedAsLast=true
	bMergeAStart=false
	bCheckSilentSignin=false
	bFoundCrossTitleInvite=false

	Begin Object Class=GUILabel Name=cBeginPrompt
		StyleName="LargeButton"
		DrawMenuState=2
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Center
		bAcceptsInput=false;
		bTabStop=false
		bDrawToFit=true
		WinWidth=0.900000
		WinHeight=0.10000
		WinLeft=0.050000
		WinTop=0.69000000
		pulseStyle=CPS_Slow
	End Object
	lblTextPrompt=cBeginPrompt

	Begin Object Class=GUIImage Name=cImgLogo
		Image=Texture't_interface_mb.GUI.biarh30_logo'
		ImageColor=(R=192,G=192,B=192,A=255)
		ImageStyle=ISTY_Scaled
		WinWidth=0.800000
		WinHeight=0.53
		WinLeft=0.1
		WinTop=0.16
	End Object
	imgLogo=cImgLogo
}
