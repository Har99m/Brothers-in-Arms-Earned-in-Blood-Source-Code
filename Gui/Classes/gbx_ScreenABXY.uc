
class gbx_ScreenABXY extends GUIPage
	Abstract;

// these control what gets displayed in the controller display labels
enum EControllerDisplay
{
	CD_None,					// display nothing in the label
	CD_Default,					// use the default of gbx_ScreenABXY (auto-toggle)
	CD_Signin,					// switch between profile and sign-in display
	CD_Profile,					// switch between profile and sign-in display
};

struct ServerInfo
{
    // From Matchmaking server:
	var() String ModName;
    var() String HostName;
    var() String MapFilename;
    var() String GameType;
    var() String Mutators;
    var() int NumPlayers;
    var() int MaxPlayers;
    var() int HaveMutators;
    var() int HaveSpeciesStats;
    var() int AverageSkill;
    var() int BandwidthUsage;

    // Connection info:
    var() String URLAppend;
    var() int URLPort;

    // Sythesized:
    var() String MapName;
    var() String GameName;
    var() String GameAcronym;
    
    // Updated:
    var() int Ping;

	var() int ContextID;	// linked to the xbox matchmaking list index

	//SDJ 09/28/2004: Ubisoft Gameservice data.
	var() int LobbyID;
	var() int RoomID;
	var() bool IsDedicatedServer;
	var() bool IsPasswordProtected;
	var() int ServerExtPingAddress;
	var() int ServerExtPingPort;
	var() int ServerAltPingAddress;
	var() int ServerAltPingPort;

};

struct native PlayerInfoStatus
{
	var int							MyPlayerIndex;
	var string						MyGamerTag;
	var string						MyDisplayName;
};


var	automated	GUILabel			lblScreenTitle;
var automated 	GUIHelpButton		hbtnA;
var automated 	GUIHelpButton		hbtnB;
var automated 	GUIHelpButton		hbtnX;
var automated 	GUIHelpButton		hbtnY;

var automated   GUIImage            onlineIcon;
var bool							bShowOnlineIcon;

var automated 	array<GUILabel>		lblProfileName;
var bool							bShowProfileLabels;

// link, live loss detection
var bool							bRequireLink, bRequireLive, bDeferControllerLoss;
var float							fNextLinkLiveTest;
const LINK_LIVE_TEST_INTERVAL = 0.75;

// sign-in status variables
var PlayerInfoStatus				PlayerStatus[4];
var float							fNextToggleTime;			// accessed through default.
var EControllerDisplay				DefPlayerStatusDisplayStyle;
var EControllerDisplay				PlayerStatusDisplayStyle;
var string							LastAuthState;
const PLAYER_STATUS_TOGGLE_DELAY = 3.0;
const PLAYER_STATUS_ICON_SCALE = 0.9;


var(Menu) localized string			ScreenTitle;
var(Menu) localized string			ACaption;
var(Menu) localized string			BCaption;
var(Menu) localized string			XCaption;
var(Menu) localized string			YCaption;
var(Menu) localized string			AHint;
var(Menu) localized string			BHint;
var(Menu) localized string			XHint;
var(Menu) localized string			YHint;

var() localized String 				StringQuit;
var() localized String 				StringYes;
var() localized String 				StringOk;
var() localized String 				StringNo;
var() localized String 				StringCancel;
var() localized String 				StringContinue;
var() localized String 				StringBack;
var() localized string				StringAny;
var() localized string				StringDefaults;
var() localized string  			StringSelect;
var() localized string  			StringOptions;
var() localized string  			stringJoin;
var() localized string  			stringLeave;
var() localized string				StrUnReady;
var() localized string				StrReady;
var() localized string				StrPlayers;
var() localized string				StringBiA;
var() localized string				StringDone;
var() localized string				StringError;
var() localized string				StringCreateMatch;
var() localized string				StringRefresh;

var() localized string				StringNotSignedIn;
var() localized string				StringNotSignedIn_PC;
var() localized string				StringSigningIn;
var() localized string				StringSignedIn;
var() localized string				StringSignInFailed;
var() localized string				StringIsGuest;
var() localized string				StringProfile;

var() localized array<string>		StringListNoYes;
var() localized array<string>		StringListOffOn;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnKeyEvent = SAB_KeyEvent;
	OnXControllerEvent=SAB_OnXControllerEvent;
	OnCanClose = CanClose;

	OnBButtonEvent = BaseOnBButton;
	OnPreDraw = ScreenOnPreDraw;
	OnDraw = ScreenOnDraw;
	OnDrawPre = ScreenOnDrawPre;

	hbtnA.OnClick = ABScreen_ButtonClick;
	hbtnB.OnClick = ABScreen_ButtonClick;
	hbtnX.OnClick = ABScreen_ButtonClick;
	hbtnY.OnClick = ABScreen_ButtonClick;

	SetupAButton(ACaption, AHint);
	SetupBButton(BCaption, BHint);
	SetupXButton(XCaption, XHint);
	SetupYButton(YCaption, YHint);

	SetCaption(ScreenTitle);

	if (!bShowProfileLabels)
	{
		lblProfileName[0].Hide();
		lblProfileName[1].Hide();
	}
	
	if (!bShowOnlineIcon)
	    onlineIcon.Hide();
}

event Opened(GUIComponent Sender)
{
	Super.Opened(Sender);

	fNextLinkLiveTest = 0.0;
	TestLinkLiveLoss(true);

	// force these to reset without popping
	lblProfileName[0].SetCaption( "" );
	lblProfileName[1].SetCaption( "" );
}

// handle this ourselves
function bool CanClose(optional Bool bCancelled) {return false;}

// override to provide custom functionality
delegate OnAButtonEvent();
delegate OnBButtonEvent();
delegate OnXButtonEvent();
delegate OnYButtonEvent();

final function BaseOnAButton()
{
	Controller.PlayClickSound(EClickSound.CS_Click);
	Controller.CloseMenu(false);
}
final function BaseOnBButton()
{
	Controller.PlayClickSound(EClickSound.CS_Back);
	Controller.CloseMenu(true);
}

function SetCaption(optional string S)
{
	lblScreenTitle.Caption = S;
}

function DisableSelectAButton()
{
	if (!Controller.bIsConsole)
		SetupAButton();
}

function SetupAButton(optional string newCap, optional string newHint) { SetupHelpButton(hBtnA, newCap, newHint); }
function SetupBButton(optional string newCap, optional string newHint) { SetupHelpButton(hBtnB, newCap, newHint); }
function SetupXButton(optional string newCap, optional string newHint) { SetupHelpButton(hBtnX, newCap, newHint); }
function SetupYButton(optional string newCap, optional string newHint) { SetupHelpButton(hBtnY, newCap, newHint); }
static function SetupHelpButton(GUIHelpButton button, optional string newCap, optional string newHint)
{
	if (button == None) return;

	if (newCap == "")
	{
		button.SetVisibility(false);
	}
	else
	{
		button.SetCaption(newCap);
		button.Hint = newHint;
		button.SetVisibility(true);
	}
}

function bool ScreenOnPreDraw(Canvas C)
{
	local string authState;
	local int i;

	if (controller.bIsConsole && (PlayerStatusDisplayStyle == CD_Default))
	{
		// trip us over to displaying the signin info
		authState = Controller.LiveFunc.GetAuthState();
		if (!(class'gbx_ScreenABXY'.default.LastAuthState ~= authState))
		{
			if (class'gbx_ScreenABXY'.default.LastAuthState != "")
			{
				class'gbx_ScreenABXY'.default.fNextToggleTime = PlayerOwner().Level.UniversalTimeSeconds + PLAYER_STATUS_TOGGLE_DELAY;
				if (class'gbx_ScreenABXY'.default.DefPlayerStatusDisplayStyle == CD_Profile)
					class'gbx_ScreenABXY'.default.DefPlayerStatusDisplayStyle = CD_Signin;
			}

			class'gbx_ScreenABXY'.default.LastAuthState = authState;
		}

		// handle toggling profile-signin
		if (PlayerOwner().Level.UniversalTimeSeconds > class'gbx_ScreenABXY'.default.fNextToggleTime)
		{
			if (class'gbx_ScreenABXY'.default.DefPlayerStatusDisplayStyle == CD_Signin)
				class'gbx_ScreenABXY'.default.DefPlayerStatusDisplayStyle = CD_Profile;
			else
				class'gbx_ScreenABXY'.default.DefPlayerStatusDisplayStyle = CD_Signin;

			class'gbx_ScreenABXY'.default.fNextToggleTime = PlayerOwner().Level.UniversalTimeSeconds + PLAYER_STATUS_TOGGLE_DELAY;
		}
	}

	if (bShowProfileLabels)
	{
		for (i=0; i<lblProfileName.Length; i++)
		{
			lblProfileName[i].SetCaption( GetPlayerStatusCaption(i) );
		}
//		lblProfileName[0].SetCaption( GetPlayerStatusCaption(0) );
//		lblProfileName[1].SetCaption( GetPlayerStatusCaption(1) );
	}

	return false;	// still do the other stuff
}

function DrawBars(Canvas C, float barHeight)
{
	local float extra;

	barHeight = barHeight * ActualHeight();
	extra = 0.02 * ActualHeight();

	C.DrawColor = Controller.BackgroundBoxColor;
	C.DrawColor.A = 255;

	C.SetPos(-5.0, -extra);
	C.DrawTileTiledClip(	Texture't_interface_mb.hud.interface_comp', 
							C.ClipX + 10, barHeight, 
							284, 128, 128, 128,
							32, 32);

	C.SetPos(-5.0, C.ClipY - barHeight + extra);
	C.DrawTileTiledClip(	Texture't_interface_mb.hud.interface_comp', 
							C.ClipX + 10, barHeight, 
							284, 128, 128, 128,
							32, 32);
}

function bool ScreenOnDrawPre(Canvas C)
{
	if (!bVisible)
		return false;

	DrawBars(C, 0.18);

	return false;	// still do the other stuff
}

function bool ScreenOnDraw(Canvas C)
{
	if (Controller.bIsConsole)
	{
		DrawAttachedPlayerStatusIcon(C, 0, lblProfileName[0], false);
		DrawAttachedPlayerStatusIcon(C, 1, lblProfileName[1], true);
	}

	if (Controller.bDesignMode)
	{
		C.Font = Controller.GetMenuFont("SmallFont").GetFont(C.ClipX);
		C.SetDrawColor(255,255,255,255);
		C.DrawTextJustified(String(PagePlayerIndex+1) $"P : 1P=" $Controller.CurrentControllers[0] $", 2P=" $Controller.CurrentControllers[1], 0, 
							HorizontalOffset(0.05), VerticalOffset(0.05), HorizontalOffset(0.6), VerticalOffset(0.15), 0.7, 0.7);
	}

	TestLinkLiveLoss();

	return false;	// still do the other stuff
}

// drawDirection: -1=from left, 1=from right.  0=Automatic
// drawController: -1=skip, 0=auto (owner if owned or last controller input), #= controller #
function DrawFocusedControl(Canvas C, optional GUIComponent drawControl, optional int drawDirection, optional int drawController)
{
	local float X, Y, XL;
//	local int nXL, nYL;
//	local string S;
//	local GUIStyles tStyle;

	if (drawControl == None)
		drawControl = FocusedControl;

	if ((drawControl == None) || HelpButtonHasFocus(drawControl))
		return;

	if (!drawControl.bVisible)
		return;

	if (drawDirection == 0)
	{
		if (drawControl.IsA('GUIButton'))
		{
			drawDirection = 1;
		}
		else
		{
			drawDirection = -1;
		}
	}

	if (drawDirection > 0)
	{
		X = drawControl.GetCaptionPos(C, true);
		XL = C.ClipX - X + 16;
	}
	else
	{
		X = -16;
		XL = drawControl.GetCaptionPos(C, false) - X;
	}

	Y = drawControl.ActualTop() + drawControl.ActualHeight();
	DrawTheThinRedLine(Controller, C, X, Y, XL);
}

function bool HelpButtonHasFocus(optional GUIComponent testControl)
{
	if (testControl == None)
		testControl = FocusedControl;

	return (testControl == hbtnA) || (testControl == hbtnB) || (testControl == hbtnX) || (testControl == hbtnY);
}

static function DrawTheThinRedLine(GUIController Con, Canvas C, int X, int Y, int XL)
{
	C.DrawColor = con.BackgroundBoxColor;

	C.SetPos(X+1, Y - (2*Con.CanvasAspectScale)+1);
	C.DrawTileTiledClip(	Texture't_interface_mb.hud.interface_comp', 
							XL, 5 * Con.CanvasScaleY, 
							284, 128, 128, 128,
							32, 32);

	C.DrawColor = con.RedLineColor;
	C.SetPos(X, Y - (2*Con.CanvasScaleY));
	C.DrawTileTiledClip(	Texture't_interface_mb.hud.interface_comp', 
							XL, 5 * Con.CanvasScaleY, 
							284, 128, 128, 128,
							32, 32);
}

// =======================================================================================================================================================
// controller and profile/signin display stuff
// =======================================================================================================================================================
function bool ShouldShowControllerInfo(int inPlayerIndex)
{
	if ((Controller.GetControllerIndexForPlayer(inPlayerIndex) != -1) && ((PagePlayerIndex == inPlayerIndex) || (PagePlayerIndex == -1)))
	{
		return true;
	}
	else if (PagePlayerIndex == -1)
	{
		return (inPlayerIndex == 0);
	}

	return false;
}

function int GetControllerInfoIndex(int inPlayerIndex)
{
	local int result;
//	local string authState;

	if (!ShouldShowControllerInfo(inPlayerIndex))
		return -1;

	result = Controller.GetControllerIndexForPlayer(inPlayerIndex);
	if (result == -1)
	{
		result = 0;
/*
		// yikes, find first signed in controller
		if ((inPlayerIndex == 0) && (PagePlayerIndex == -1))
		{
			result = Controller.LiveFunc.GetFirstSignedInController();

			// try to find a silent sign-in
			if (result == -1)
			{
				authState = Controller.LiveFunc.GetAuthState();
				if ((authState ~= "FAILED_MUST_UPDATE") || (authState ~= "SIGNING_ON_SILENT") || (authState ~= "ERROR"))
					result = 0;
			}
		}
*/
	}

	return result;
}

function DrawAdornmentIcons(Canvas C, GUIComponent friendsMenuItem, optional float sX, optional float SY)
{
	local Canvas.CanvasIcon icon;

	GetNotificationIcon(0, icon);
	DrawAttachedPlayerIcon(C, icon, friendsMenuItem, false, sX, sY);

	GetNotificationIcon(1, icon);
	DrawAttachedPlayerIcon(C, icon, friendsMenuItem, true, sX, sY);
}

function DrawPlayerStatusIcon(Canvas C, Canvas.CanvasIcon icon, float X, float Y, optional float sX, optional float SY)
{
	local color oldColor;
	local float xPos, yPos, XL, YL;

	if (icon.Icon == None)
		return;

	if (sX == 0.0) sX = PLAYER_STATUS_ICON_SCALE;
	if (sY == 0.0) sY = PLAYER_STATUS_ICON_SCALE;

	sX *= Controller.CanvasAspectScale;
	sY *= Controller.CanvasScaleY;
	C.CanvasIconSize(icon, XL, YL, sX, sY);

	xPos = X + 0.1 * XL;
	yPos = Y + 0.1 * YL;
	oldColor = icon.DrawColor;
	C.CanvasIconSetColor(icon, 13,5,8,255);
	C.DrawCanvasIcon(xPos, yPos, sX, sY, icon);
	icon.DrawColor = oldColor;

	C.DrawCanvasIcon(X, Y, sX, sY, icon);
}

function DrawPlayerIcon(Canvas C, int inPlayerIndex, float X, float Y, optional float sX, optional float SY)
{
	local Canvas.CanvasIcon icon;

	GetPlayerStatusIcon(inPlayerIndex, icon);
	if (icon.Icon == None)
		return;

	DrawPlayerStatusIcon(C, icon, X, Y, sX, sY);
}

function DrawAttachedPlayerIcon(Canvas C, Canvas.CanvasIcon icon, GUIComponent attach, bool bAttachRight, optional float sX, optional float SY)
{
	local float xPos, yPos, XL, YL;
	if (icon.Icon == None)
		return;

	if (sX == 0.0) sX = PLAYER_STATUS_ICON_SCALE;
	if (sY == 0.0) sY = PLAYER_STATUS_ICON_SCALE;

	C.CanvasIconSize(icon, XL, YL, sX*Controller.CanvasAspectScale, sY*Controller.CanvasScaleY);

	yPos = attach.VerticalOffset(0.5) - 0.5*YL;
	if (bAttachRight)
	{
//		xPos = attach.HorizontalOffset(1.0) + 0.05*XL;
		xPos = attach.GetCaptionPos(C, false) + 0.11*XL;
	}
	else
	{
//		xPos = attach.HorizontalOffset(0.0) - 1.05*XL;
		xPos = attach.GetCaptionPos(C, true) - 1.11*XL;
	}

	DrawPlayerStatusIcon(C, icon, xPos, yPos, sX, sY);
}

function DrawAttachedPlayerStatusIcon(Canvas C, int inPlayerIndex, GUIComponent attach, bool bAttachRight, optional float sX, optional float SY)
{
	local Canvas.CanvasIcon icon;

	GetPlayerStatusIcon(inPlayerIndex, icon);
	if (icon.Icon == None)
		return;

	DrawAttachedPlayerIcon(C, icon, attach, bAttachRight, sX, sY);
}

function bool DisplayRemotePlayerFriendIcon(string GamerTag)
{
	local int inControllerIndex;
	if (PlayerOwner().Level.AuthMode != AM_Live)
		return false;

	inControllerIndex = Controller.GetControllerIndexForPlayer(0);
	if (inControllerIndex != -1)
	{
		if ( bool(ConsoleCommand("XLIVE FRIENDS USER=" $"0" @ "IS_FRIEND GAMERTAG=" $GamerTag)) )
			return true;
	}

	inControllerIndex = Controller.GetControllerIndexForPlayer(1);
	if (inControllerIndex != -1)
	{
		if ( bool(ConsoleCommand("XLIVE FRIENDS USER=" $"1" @ "IS_FRIEND GAMERTAG=" $GamerTag)) )
			return true;
	}

	return false;
}

function GetPlayerStatusIcon(int inPlayerIndex, out Canvas.CanvasIcon icon)
{
	local int inControllerIndex;
	local string S;

	icon.Icon = None;

	// this will check for players talking and put an icon for remote players
	if ((PlayerStatus[inPlayerIndex].MyGamerTag != "") && (PlayerOwner().Level.AuthMode != AM_None))
	{
		S = "\"" $PlayerStatus[inPlayerIndex].MyGamerTag $"\"";
		if ( bool(ConsoleCommand("XLIVE IS_TALKING" @S)) )
		{
			icon = class'gbx_LiveGamerList'.Static.GetLiveIcon(LI_COMM_TALKING);
			return;
		}
		else// if (PlayerStatus[inPlayerIndex].MyPlayerIndex == -1)	// remote players have this set...
		{
			if (DisplayRemotePlayerFriendIcon(S))
			{
				icon = class'gbx_LiveGamerList'.Static.GetLiveIcon(LI_ONLINE);
				icon.DrawColor = class'gbx_LiveGamerList'.default.LiveIconColors[2];	// LIC_PLAYING
				return;
			}
		}
	}

	inControllerIndex = GetControllerInfoIndex(inPlayerIndex);
	if (inControllerIndex == -1)
		return;

	if (!Controller.LiveFunc.IsSignedIn(inPlayerIndex) || Controller.LiveFunc.IsGuest(inPlayerIndex))
		return;

	if ( ConsoleCommand("XLIVE FRIENDS USER=" $inPlayerIndex @ "NOTIFICATION INVITE") == "TRUE" )
	{
		icon = class'gbx_LiveGamerList'.Static.GetLiveIcon(LI_INVITE_RECEIVED);
		return;
	}
	else if ( ConsoleCommand("XLIVE FRIENDS USER=" $inPlayerIndex @ "NOTIFICATION FRIEND") == "TRUE" )
	{
		icon = class'gbx_LiveGamerList'.Static.GetLiveIcon(LI_FRIEND_RECEIVED);
		return;
	}
}

function bool GetNotificationIcon(int inPlayerIndex, out Canvas.CanvasIcon icon)
{
	icon.Icon = None;

	if (GetControllerInfoIndex(inPlayerIndex) == -1)
		return false;

	if (!Controller.LiveFunc.IsSignedIn(inPlayerIndex) || Controller.LiveFunc.IsGuest(inPlayerIndex))
		return false;

	if ( ConsoleCommand("XLIVE FRIENDS USER=" $inPlayerIndex @ "NOTIFICATION INVITE") == "TRUE" )
	{
		icon = class'gbx_LiveGamerList'.Static.GetLiveIcon(LI_INVITE_RECEIVED);
		return true;
	}
	else if ( ConsoleCommand("XLIVE FRIENDS USER=" $inPlayerIndex @ "NOTIFICATION FRIEND") == "TRUE" )
	{
		icon = class'gbx_LiveGamerList'.Static.GetLiveIcon(LI_FRIEND_RECEIVED);
		return true;
	}

	return false;
}

function string GetSigninCaption(int inPlayerIndex)
{
	local string authState;
	local int inControllerIndex;

	inControllerIndex = GetControllerInfoIndex(inPlayerIndex);
	if (inControllerIndex != -1)
	{
		if ((PlayerStatus[inPlayerIndex].MyDisplayName != "") && (PlayerStatus[inPlayerIndex].MyPlayerIndex == -1) && (PlayerOwner().Level.AuthMode != AM_None))
		{
			// display the gamertag for a remote player (they set MyGamerTag and MyPlayerIndex)
			return PlayerStatus[inPlayerIndex].MyDisplayName;
		}
		else
		{
			authState = Controller.LiveFunc.GetAuthState();
			if ((authState ~= "SIGNING_ON") || (authState ~= "CHANGING_LOGON") || (authState ~= "SIGNING_ON_SILENT"))
			{
				return StringSigningIn;
			}
			else if (Controller.LiveFunc.IsSignedIn(inPlayerIndex))
			{
				if (Controller.LiveFunc.IsGuest(inPlayerIndex))
				{
					return StringIsGuest @Controller.LiveFunc.GetGamerTag(inPlayerIndex);
				}
				else
				{
					return StringSignedIn @Controller.LiveFunc.GetGamerTag(inPlayerIndex);
				}
			}
			else if (((authState ~= "FAILURE") || (authState ~= "FAILED_MUST_UPDATE") || (authState ~= "BAD_STATE") || (authState ~= "ERROR")) && ( Controller.LiveFunc.GetUserAuthState(inPlayerIndex) == "ERROR" ))
			{
				class'gbx_LiveErrorMessage'.static.ReadLastErrorString(self);

				if (class'gbx_LiveErrorMessage'.default.LastAuthErrorCode ~= "BAD_PASSCODE")
					return StringNotSignedIn_PC;
				else if (class'gbx_LiveErrorMessage'.default.LastAuthErrorCode != "")
					return StringSignInFailed;
			}
		}
	}

	if (class'gbx_LiveErrorMessage'.default.LastAuthErrorCode ~= "BAD_PASSCODE")
		return StringNotSignedIn_PC;
	else
		return StringNotSignedIn;
}

function string GetPlayerStatusCaption(int inPlayerIndex)
{
	if (ShouldShowControllerInfo(inPlayerIndex))
	{	
		if (Controller.bIsConsole &&
			((PlayerStatusDisplayStyle == CD_Signin) ||
			!class'gbx_ProfileManager'.Static.ControllerProfileExists(self, inPlayerIndex) ||
			((PlayerStatusDisplayStyle == CD_Default) && (class'gbx_ScreenABXY'.default.DefPlayerStatusDisplayStyle == CD_Signin))))
		{
			return GetSigninCaption(inPlayerIndex);
		}
		else
		{
			if (class'gbx_ProfileManager'.Static.ControllerProfileExists(self, inPlayerIndex))
				return StringProfile @class'gbx_ProfileManager'.Static.GetProfileForController(self, inPlayerIndex);
		}
	}

	return "";
}

function SetupPlayerStatusInfo(int labelIndex, int localPlayerIndex, optional string displayName, optional string GamerTag)
{
	PlayerStatus[labelIndex].MyPlayerIndex = localPlayerIndex;
	PlayerStatus[labelIndex].MyGamerTag = GamerTag;
	if ( PlayerStatus[labelIndex].MyDisplayName == class'gbx_MPLobby'.Default.StrSlotEmpty ||
		displayName == class'gbx_MPLobby'.Default.StrSlotEmpty)
	{
		PlayerStatus[labelIndex].MyDisplayName = displayName;
	}
}

// =======================================================================================================================================================
// Input handling
// =======================================================================================================================================================
// if overriding OnXControllerEvent, simply call SAB_OnXControllerEvent as a fallback case
function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	if ((iCode == XC_Start) || (iCode == XC_A))
	{
		if (hbtnA.bVisible && !hbtnA.bDisabled)
		{
			OnAButtonEvent();
			return false;
		}
	}
	else if ((iCode == XC_Back) || (iCode == XC_B))
	{
		if (hbtnB.bVisible && !hbtnB.bDisabled)
		{
			OnBButtonEvent();
			return true;
		}
	}
	else if (iCode == XC_X)
	{
		if (hbtnX.bVisible && !hbtnX.bDisabled)
		{
			OnXButtonEvent();
			return true;
		}
	}
	else if (iCode == XC_Y)
	{
		if (hbtnY.bVisible && !hbtnY.bDisabled)
		{
			OnYButtonEvent();
			return true;
		}
	}

	return false;
}

function CycleHelpButtonFocus(GUIComponent start, bool bForward)
{
	local GUIComponent newFocus;

	newFocus = start;
	if (bForward)
	{
		do
		{
			if (newFocus == hbtnA)
				newFocus = hbtnB;
			else if (newFocus == hbtnB)
				newFocus = hbtnX;
			else if (newFocus == hbtnX)
				newFocus = hbtnY;
			else if (newFocus == hbtnY)
				newFocus = hbtnA;

		}
		until (( newFocus == start ) || (newFocus.bVisible && !newFocus.bDisabled))
	}	
	else
	{
		do
		{
			if (newFocus == hbtnA)
				newFocus = hbtnY;
			else if (newFocus == hbtnB)
				newFocus = hbtnA;
			else if (newFocus == hbtnX)
				newFocus = hbtnB;
			else if (newFocus == hbtnY)
				newFocus = hbtnX;

		}
		until (( newFocus == start ) || (newFocus.bVisible && !newFocus.bDisabled))
	}

	if (newFocus != start)
		newFocus.SetFocus(None);
}

// if overriding OnKeyEvent, simply call SAB_KeyEvent as a fallback case
function bool SAB_KeyEvent(out byte Key,out byte State,float delta)
{
	if (HelpButtonHasFocus() && (State == 1))
	{
		if (Key == 37)
		{
			CycleHelpButtonFocus(FocusedControl, false);
			return true;
		}
		else if (Key == 39)
		{
			CycleHelpButtonFocus(FocusedControl, true);
			return true;
		}
	}
	else if ((Key == 13) && (State == 3))	// IK_Enter, IST_Release
	{
		if (hbtnA.bVisible && !hbtnA.bDisabled)
		{
			OnAButtonEvent();
			return true;
		}
	}
	else if ((Key == 27) && (State == 3))	// IK_Escape, IST_Release
	{
		if (hbtnB.bVisible && !hbtnB.bDisabled)
		{
			OnBButtonEvent();
			return true;
		}
	}
	return false;
}

function bool ABScreen_ButtonClick(GUIComponent Sender)
{
	local GUIButton Selected;

	Selected = GUIButton(Sender);
	if (Selected == None) return false;

	switch (Selected)
	{
		case hbtnA:
			OnAButtonEvent(); return true; break;
		case hbtnB:
			OnBButtonEvent(); return true; break;
		case hbtnX:
			OnXButtonEvent(); return true; break;
		case hbtnY:
			OnYButtonEvent(); return true; break;
	}

	return false;
}

static function gbx_ScreenQuestion LaunchErrorDialog(GUIController con, string prompt, optional string params)
{
	return LaunchQuestionDialog(con, prompt, params, default.StringError);
}

static function gbx_ScreenQuestion LaunchQuestionDialog(GUIController con, string prompt, optional string params, optional string strTitle)
{
	local gbx_ScreenQuestion result;

	con.OpenMenu("GUI.gbx_ScreenQuestion",, params);
	result = gbx_ScreenQuestion(con.ActivePage);
	if (result != None)
	{
		result.SetTextPrompt(prompt);
		if (strTitle != "")
			result.SetCaption(strTitle);
	}

	return result;
}

static function gbx_ScreenExtendedWork LaunchWorkDialog(GUIController con, string prompt, optional string title, optional float fMinDisplayTime, optional bool bPromptOnExit, optional string nextMenuClass)
{
	local gbx_ScreenExtendedWork dlg;
	local string s;

	s = "\"" $prompt $"\" \"" $title $"\"";
	if (bPromptOnExit)
		s = s @ "PromptWhenDone";

	con.OpenMenu("GUI.gbx_ScreenExtendedWork", s, nextMenuClass);
	dlg = gbx_ScreenExtendedWork(con.ActivePage);
	if (dlg != None)
		dlg.MinDisplayTime = fMinDisplayTime;

	return dlg;
}

function LoadSPMap(string mapName, optional int difficulty, optional bool bNoCloseAll)
{
    // rss: added this for mutator support!
    local string mutList;
    mutList = class'Gameplay.gbxMutatorList'.static.GetActiveMutatorListString();

	PlayerOwner().Level.MissionManager.LoadSPMap(mapName, difficulty, mutList);

	if (!bNoCloseAll)
		Controller.CloseAll(false);
}

function Disconnect(optional bool bPreserveState)
{
	local string S;

	//log("LAPSUSQ Disconnect bPreserveState=" $ bPreserveState);
	
	if (bPreserveState && Controller.bIsConsole)
	{
		class'GameEngine'.default.DisconnectMenuArg = StoreDisconnectArgs();
		if (class'GameEngine'.default.DisconnectMenuArg != "")
		{
			class'GameEngine'.default.DisconnectMenuClass = class'GameEngine'.default.MainMenuClass;
			class'GameEngine'.static.StaticSaveConfig();
		}

		GUILog("============ Preserving player state [" $class'GameEngine'.default.DisconnectMenuArg $"]");
	}
	else if (bPreserveState)
	{
	    class'GameEngine'.default.DisconnectMenuArg = "";
	    
	    if (PlayerOwner().Level.NetMode != NM_Standalone)
	    {
			S = "MP=";

			if (ConsoleCommand("GAMEMODE IS_SKIRMISH") ~= "TRUE")
			{
				S = S$"SK_";
			}

    	    if (PlayerOwner().Level.AuthMode == AM_SystemLink)
			{
				if (PlayerOwner().Level.Game.MaxPlayers == 1)
					S = S$"SOLO";
				else
    				S = S$"LANPLAY";
			}
	        else
			{
	            S = S$"UBICOM";
			}

	        class'GameEngine'.default.DisconnectMenuArg=MakeQuotedString(S);
	    }
	    
		if (class'GameEngine'.default.DisconnectMenuArg != "")
		{
		    class'GameEngine'.default.DisconnectMenuClass = class'GameEngine'.default.MainMenuClass;
		    class'GameEngine'.static.StaticSaveConfig();
		}
	}

	ConsoleCommand("disconnect");
}

function string StoreDisconnectArgs()
{
	local string S;

	if (Controller.LiveFunc.IsLiveMode())
	{
		S = "MP=LIVE";
	}
	else if (Controller.LiveFunc.IsSystemLinkMode())
	{
		S = "MP=LINK";
	}
	else if (PlayerOwner().Level.NetMode != NM_Standalone)
	{
		S = "MP=SPLIT";
	}
/*
	// spaces in names = fux0r'd
	// GetUsedControllersFromCmdLine for controller
	// similar func to retrieve profiles
	S = S @ "P1=" $ class'gbx_ProfileManager'.Static.GetProfileForController(self, 0);
	S = S @ "C1=" $ String(Controller.GetControllerIndexForPlayer(0));
	S = S @ "P2=" $ class'gbx_ProfileManager'.Static.GetProfileForController(self, 1);
	S = S @ "C2=" $ String(Controller.GetControllerIndexForPlayer(1));
*/
	return MakeQuotedString(S);
}

function bool RetrieveDisconnectArgs(string strIn, out string auth)
{
	local string S;
	if (StrIn == "")
		return false;

	GUILog("============ Retrieving player state [" $strIn $"]");

	s = ParseToken(strIn);
	while(s != "")
	{
		if (ParseCommand(s, "MP="))
			auth = s;
/*
		else if (ParseCommand(s, "P1="))
			prof1 = s;
		else if (ParseCommand(s, "C1="))
			cont1 = int(s);
		else if (ParseCommand(s, "P2="))
			prof2 = s;
		else if (ParseCommand(s, "C2="))
			cont2 = int(s);
		else
		{
			GUILog("-- RetrieveDisconnectArgs Unknown token parsing " $s);
			return false;
		}
*/
		s = ParseToken(strIn);
	}

	return auth != "";
}

static function LaunchSkirmish(GUIController C, int players, optional string serverMode, optional string map)
{
	local GameProfile	gProfile;

	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( C.ViewportOwner.Actor.Level );
	if (gProfile != None)
	{
		C.ViewportOwner.Actor.Level.MissionManager.SkirmishClearCheckpointData( gProfile );
		class'GameProfile'.Static.UnloadProfile( C.ViewportOwner.Actor.Level, gProfile, true );
	}
	if (map == "")
		map = "SKR_Menu_map";


	if (serverMode != "")
		C.ViewportOwner.Actor.ClientTravel( map$"?game=gbxGameplay.WargameSkirmish?" $serverMode $"?Listen?maxplayers=" $players, TRAVEL_Absolute, false );
	else
		C.ViewportOwner.Actor.ClientTravel( map$"?game=gbxGameplay.WargameSkirmish?Listen?maxplayers=" $players, TRAVEL_Absolute, false );



	C.CloseAll(false);
}

static function ServerTravelSkirmish(GUIController C, string mapName, string rules)
{
	local string nextmap;

	nextmap = mapName $ "?NoLobby?wascycle=1" $ GetHostAuthString(C) $"?game=gbxGameplay.WargameSkirmish?" $rules;

	GUILog("ServerTravelSkirmish Proceeding to next map: " $ nextmap);
	C.ViewportOwner.Actor.Level.ServerTravel(nextmap, false);
	C.CloseAll(false);
}

static function string GetHostAuthString(GUIController C)
{
	local PlayerController PC;
	local string hostName;
	local string authMode;

  	PC = C.ViewportOwner.Actor.Level.GetLocalPlayerController();
	if (PC != None)
	{
		hostName = PC.PlayerReplicationInfo.PlayerName;
    }
    else
    {
		hostName = C.ViewportOwner.Actor.Level.ComputerName;
	}	

	if (C.ViewportOwner.Actor.Level.AuthMode == AM_SystemLink)
	{
		authMode = "?SystemLink";
	}
	else if (C.ViewportOwner.Actor.Level.AuthMode == AM_SplitScreen)
	{
		authMode = "?SplitScreen";
	}
	else if (C.ViewportOwner.Actor.Level.AuthMode == AM_Live)
	{
		if (PC != None)
		{
			hostName = PC.PlayerReplicationInfo.GamerTag;
		}
		authMode = "?Live";	
	}
	else
	{
		hostName = class'GameService.GameService'.static.GetServerName();
	}

	ReplaceText(hostName, " ", "_");

	return authMode $ "?HostName=" $hostName;
}

function HandleLossErrors(int iLostController, bool bLostLive, bool bLostLink);

function bool TestControllerLoss(optional bool bOpened)
{
	local int i1, i2;

	i1 = Controller.GetControllerIndexForPlayer(0);
	i2 = Controller.GetControllerIndexForPlayer(1);

	// wait until the controllers have been polled once before we do this
	if (Controller.bHandledInput && (Controller.ActivePage == self))
	{
		if (class'gbx_DlgControllerLost'.static.TestLostController(self, i1))
			return true;
		if (class'gbx_DlgControllerLost'.static.TestLostController(self, i2))
			return true;
	}

	return false;
}

function DoLiveLoss(bool bOpened)
{
	if (!Controller.MenuIsOpen("GUI.gbx_DlgLinkLost") && !Controller.MenuIsOpen("GUI.gbx_LiveErrorMessage"))
	{
		HandleLossErrors(-2, true, false);
		if (!bOpened)
		{
			Controller.OpenMenu("GUI.gbx_LiveErrorMessage");
		}
		else
		{
			Controller.CloseMenu(false);
		}
	}
}

function DoLinkLoss(bool bOpened)
{
	if (!Controller.MenuIsOpen("GUI.gbx_DlgLinkLost") && !Controller.MenuIsOpen("GUI.gbx_LiveErrorMessage"))
	{
		HandleLossErrors(-2, false, true);
		if (!bOpened)
		{
			Controller.OpenMenu("GUI.gbx_DlgLinkLost");
		}
		else
		{
			Controller.CloseMenu(false);
		}
		return;
	}
}

function TestLinkLiveLoss(optional bool bOpened)
{
	local int i1, i2;
	
//###+ lbouchard : LINKLOSS: We test this even if we are not on a console, the live stuff has been replaced by Ubi.com
	if ((Controller.ActivePage != self) && !Controller.ActivePage.IsTopMost())
		return;
//oldcode	if (!Controller.bIsConsole || ((Controller.ActivePage != self) && !Controller.ActivePage.IsTopMost()))
//oldcode		return;
//###-

	i1 = Controller.GetControllerIndexForPlayer(0);
	i2 = Controller.GetControllerIndexForPlayer(1);

	if (TestControllerLoss(bOpened))
		return;
		
	if (!(bRequireLink || bRequireLive))
		return;

	if (PlayerOwner().Level.UniversalTimeSeconds > fNextLinkLiveTest)
	{
		fNextLinkLiveTest = PlayerOwner().Level.UniversalTimeSeconds + LINK_LIVE_TEST_INTERVAL;

		if (bRequireLive)
		{
			if (((PagePlayerIndex == -1) || (PagePlayerIndex == 0)) && (i1 != -1) && !Controller.LiveFunc.IsSignedIn(0))
			{
				DoLiveLoss(bOpened);
				return;
			}
			if (((PagePlayerIndex == -1) || (PagePlayerIndex == 1)) && (i2 != -1) && !Controller.LiveFunc.IsSignedIn(1))
			{
				DoLiveLoss(bOpened);
				return;
			}
		}

		if (bRequireLink)
		{
			if (!Controller.LiveFunc.IsLinkActive())
			{
				DoLinkLoss(bOpened);
				return;
			}
		}
	}
}

//###+ lbouchard : LINKLOSS: Helper to tell us if it's a systemlink (LAN) game
function bool IsSystemLinkGame()
{
	// because of timing, this check may fail if executed during a map load
//	return (PlayerOwner().Level.AuthMode == AM_SystemLink);

	return Controller.LiveFunc.IsSystemLinkMode();
}
//###-


defaultproperties
{
	Begin Object Class=GUILabel Name=cCMB_ScreenTitle
		StyleName="Header"
		TextAlign=TXTA_Center
		Caption=""
		TextColor=(R=255,G=255,B=255,A=255)
		TextStyle=MSTY_Normal
		bUseTextColorForStyle=true
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		WinWidth=0.9250000
		WinHeight=0.060000
		WinLeft=0.0375000
		WinTop=0.07500000
	End Object
	lblScreenTitle=cCMB_ScreenTitle

	// live notification icons, profile label
	Begin Object Class=GUILabel Name=clblProfile1
		StyleName="TextLabel"
		TextColor=(R=161,G=161,B=133,A=255)
		TextAlign=TXTA_Left
		DrawMenuState=1
		bUseTextColorForStyle=true
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bDrawToFit=true
		bTransparent=true
		bForceCaps=true
		WinWidth=0.425000
		WinHeight=0.050000
		WinLeft=0.0700
		WinTop=0.7700000
		fTweenChangeTime=0.2
	End Object

	Begin Object Class=GUILabel Name=clblProfile2
		StyleName="TextLabel"
		TextColor=(R=161,G=161,B=133,A=255)
		TextAlign=TXTA_Left
		DrawMenuState=1
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bDrawToFit=true
		bTransparent=true
		bForceCaps=true
		WinWidth=0.425000
		WinHeight=0.050000
		WinLeft=0.505000
		WinTop=0.7700000
		fTweenChangeTime=0.2
	End Object

	Begin Object Class=GUILabel Name=clblPlayerName3
		StyleName="TextLabel"
		TextColor=(R=161,G=161,B=133,A=255)
		TextAlign=TXTA_Left
		bUseTextColorForStyle=true
		DrawMenuState=1
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bDrawToFit=true
		bTransparent=true
		bForceCaps=true
		WinWidth=0.425000
		WinHeight=0.050000
		WinLeft=0.0700
		WinTop=0.7200000
	End Object

	// top-right (4P)
	Begin Object Class=GUILabel Name=clblPlayerName4
		StyleName="TextLabel"
		TextColor=(R=161,G=161,B=133,A=255)
		TextAlign=TXTA_Left
		bUseTextColorForStyle=true
		DrawMenuState=1
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bDrawToFit=true
		bTransparent=true
		bForceCaps=true
		WinWidth=0.425000
		WinHeight=0.050000
		WinLeft=0.505000
		WinTop=0.7200000
	End Object

	bShowProfileLabels=true
	bShowOnlineIcon=false
	lblProfileName(0)=clblProfile1
	lblProfileName(1)=clblProfile2

	// bottom row, help buttons
	Begin Object Class=GUIHelpAButton Name=cMP_hbtnA
		WinLeft=0.500000
		WinTop=0.820000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	hbtnA=cMP_hbtnA

	Begin Object Class=GUIHelpBButton Name=cMP_hbtnB
		WinLeft=0.73125
		WinTop=0.820000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	hbtnB=cMP_hbtnB

	Begin Object Class=GUIHelpXButton Name=cMP_hbtnX
		WinLeft=0.0375
		WinTop=0.820000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	hbtnX=cMP_hbtnX

	Begin Object Class=GUIHelpYButton Name=cMP_hbtnY
		WinLeft=0.26875
		WinTop=0.820000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	hbtnY=cMP_hbtnY
	
	Begin Object Class=GUIImage Name=cOnlineIcon
		Image=Texture't_interface_mb.hud.ubi_internet'
		ImageColor=(R=255,G=255,B=255,A=255)
		ImageStyle=ISTY_Scaled
		WinWidth=0.048
		WinHeight=0.064
		WinLeft=0.925
		WinTop=0.9
		RenderWeight=0.4
		pulseStyle=CPS_Slow
	End Object
	onlineIcon=cOnlineIcon

	WinWidth=1.0
	WinHeight=1.0
	WinTop=0.0
	WinLeft=0.0
	bHideParent=true

	ScreenTitle=""
	ACaption=""
	BCaption="Back"
	XCaption=""
	YCaption=""
	AHint=""
	BHint=""
	XHint=""
	YHint=""

	StringQuit="Quit"
	StringYes="Yes"
	StringOk="Ok"
	StringNo="No"
	StringCancel="Cancel"
	StringContinue="Continue"
	StringBack="Back"
	StringAny="Any"
	StringDefaults="Defaults"
	StringSelect="Select"
	StringOptions="Options"
	stringJoin="Join Match"
	stringLeave="Leave"
	StrUnReady="UnReady"
	StrReady="Ready"
	StrPlayers="Players List"
	StringBiA="Brothers in Arms Earned in Blood"
	StringDone="Done"
	StringError="Error"
	StringCreateMatch="Create Match"
	StringRefresh="Refresh"

	StringNotSignedIn="Not Signed In"
	StringNotSignedIn_PC="Not Signed In : Pass Code Needed"
	StringSigningIn="Signing In..."
	StringSignedIn="Signed In:"
	StringSignInFailed="Sign-In Failed"
	StringIsGuest="Guest:"
	StringProfile="Profile:"

	StringListNoYes=("No","Yes")
	StringListOffOn=("Off","On")

	bRequireLink=false
	bRequireLive=false
	bDeferControllerLoss=false
	fNextLinkLiveTest=0.0

	PlayerStatus(0)=(MyPlayerIndex=0,MyGamerTag="")
	PlayerStatus(1)=(MyPlayerIndex=1,MyGamerTag="")
	PlayerStatus(2)=(MyPlayerIndex=-1,MyGamerTag="")
	PlayerStatus(3)=(MyPlayerIndex=-1,MyGamerTag="")
	PlayerStatusDisplayStyle=CD_Default
	DefPlayerStatusDisplayStyle=CD_Profile

	// LAYOUT OVERRIDES NOMERGE
	Begin Object Class=GUILabel Name=cCMB_ScreenTitle_Alt
		StyleName="Header"
		TextAlign=TXTA_Center
		Caption=""
		TextColor=(R=255,G=255,B=255,A=255)
		TextStyle=MSTY_Normal
		bUseTextColorForStyle=true
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		WinWidth=0.9250000
		WinHeight=0.060000
		WinLeft=0.0375000
		WinTop=0.01500000
	End Object

	Begin Object Class=GUIHelpAButton Name=cMP_hbtnA_Alt
		WinLeft=0.500000
		WinTop=0.92500
		WinHeight=0.03000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	Begin Object Class=GUIHelpBButton Name=cMP_hbtnB_Alt
		WinLeft=0.73125
		WinTop=0.92500
		WinHeight=0.03000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	Begin Object Class=GUIHelpXButton Name=cMP_hbtnX_Alt
		WinLeft=0.0375
		WinTop=0.92500
		WinHeight=0.03000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object
	Begin Object Class=GUIHelpYButton Name=cMP_hbtnY_Alt
		WinLeft=0.26875
		WinTop=0.92500
		WinHeight=0.03000
		Layout=IBL_ICON_TOP
		Align=TXTA_Center
	End Object

	Begin Object Class=GUILabel Name=clblProfile1_Alt
		StyleName="TextLabel"
		TextColor=(R=161,G=161,B=133,A=255)
		TextAlign=TXTA_Left
		DrawMenuState=1
		bUseTextColorForStyle=true
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bDrawToFit=true
		bTransparent=true
		bForceCaps=true
		WinWidth=0.425000
		WinHeight=0.050000
		WinLeft=0.0700
		WinTop=0.8700000
		fTweenChangeTime=0.2
	End Object
	Begin Object Class=GUILabel Name=clblProfile2_Alt
		StyleName="TextLabel"
		TextColor=(R=161,G=161,B=133,A=255)
		TextAlign=TXTA_Left
		DrawMenuState=1
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bDrawToFit=true
		bTransparent=true
		bForceCaps=true
		WinWidth=0.425000
		WinHeight=0.050000
		WinLeft=0.505000
		WinTop=0.8700000
		fTweenChangeTime=0.2
	End Object
	Begin Object Class=GUILabel Name=clblPlayerName3_Alt
		StyleName="TextLabel"
		TextColor=(R=161,G=161,B=133,A=255)
		TextAlign=TXTA_Left
		bUseTextColorForStyle=true
		DrawMenuState=1
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bDrawToFit=true
		bTransparent=true
		bForceCaps=true
		WinWidth=0.425000
		WinHeight=0.050000
		WinLeft=0.0700
		WinTop=0.8400000
	End Object
	Begin Object Class=GUILabel Name=clblPlayerName4_Alt
		StyleName="TextLabel"
		TextColor=(R=161,G=161,B=133,A=255)
		TextAlign=TXTA_Left
		bUseTextColorForStyle=true
		DrawMenuState=1
		bAcceptsInput=false
		bNeverFocus=true
		bTabStop=false
		bDrawToFit=true
		bTransparent=true
		bForceCaps=true
		WinWidth=0.425000
		WinHeight=0.050000
		WinLeft=0.505000
		WinTop=0.8400000
	End Object

	Begin Object Class=GUIEditBox Name=cChatTextEntryEditBox
		StyleName="TextLabel"
		TextStr=""
		WinWidth=1.0
		WinHeight=0.04
		WinLeft=0.0
		WinTop=0.96
		bAlwaysShowCursor=true
	End Object
}
