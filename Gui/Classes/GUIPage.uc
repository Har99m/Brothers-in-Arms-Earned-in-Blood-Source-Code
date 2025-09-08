// ====================================================================
//  Class:  GUI.GUIPage
//
//	GUIPages are the base for a full page menu.  They contain the
//	Control stack for the page.
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUIPage extends GUIMultiComponent
	Native 	Abstract;

cpptext
{
		void Draw(UCanvas* Canvas);
		void PreDraw(UCanvas* Canvas);
		UBOOL NativeKeyEvent(BYTE& iKey, BYTE& State, FLOAT Delta );
		void UpdateTimers(float DeltaTime);
		UBOOL PerformHitTest(INT MouseX, INT MouseY);
		UBOOL MousePressed(UBOOL IsRepeat);					// The Mouse was pressed
		UBOOL MouseReleased();								// The Mouse was released

        UBOOL XControllerEvent(int Id, eXControllerCodes iCode);

}

// Variables

var(Menu)   					Material				Background;			// The background image for the menu
var(Menu)						Color					BackgroundColor;	// The color of the background
var(Menu)						Color					InactiveFadeColor;	// Color Modulation for Inactive Page
var(Menu)						EMenuRenderStyle		BackgroundRStyle;
var(Menu)						bool					bRenderWorld;		// Should this menu hide the world
var(Menu)						bool					bPauseIfPossible;	// Should this menu pause the game if possible
var(Menu)						bool					bCheckResolution;	// If true, the menu will be force to run at least 640x480
var(Menu)						bool					bHandledPreDraw;	// sanity check to make sure predraw was called before draw.

var								bool					bHideParent;		// When shown, hides/shows the topmost page when shown/hidden.
var								bool					bRequireFullScreen;	// toggles FULLSCREENVIEWPORT on entry/exit if bAllowedAsLast is set
var								bool					bRequire640x480;	// Does this menu require at least 640x480
var								bool					bPersistent;		// If set in defprops, page is saved across open/close/reopen.

var								GUIPage					ParentPage;			// The page that exists before this one
var	const						array<GUIComponent>		Timers;				// List of components with Active Timers
var 							bool					bAllowedAsLast;		// If this is true, closing this page will not bring up the main menu
																			// if last on the stack.

var								byte					bTopMost;			// before prerender, if there are non-topmost screens on top, this screen bubbles to the top higher = higher pri
var								bool					bCloseNonTopMost;	// close all non-topmost screens when this screen is opened
var								bool					bDisconnectOnOpen;	// Should this menu for a disconnect when opened.
var								bool					bMergeAStart;		// Should xbox input Start and A both result in Start?
var								bool					bMergeBBack;		// Should xbox input Back and B both result in Back?
var								bool					bMergeAxesToPads;	// Should xbox axial input generate pad messages?
var								bool					bPortLockedOnly;	// Only allow input from port-locked controllers?

// -1 for any controller
// -2 for automatic...once open, only responds to opening controller
// -3 inherit from previous page
// 0 = keyboard/controller0
// 1 = controller1 ...
var								int						PagePlayerIndex;

var								string					LParam1, LParam2;	// launch parameter strings

var								GUIComponent			ReturnComponent;	// component to return to after opening

native function InitExecution();

native function String GetTouLine(bool bReset);

// Delegates

delegate OnOpen()
{
	PageLoadINI();
}

delegate bool OnCanClose(optional Bool bCancelled)
{
	return true;
}

delegate OnClose(optional Bool bCancelled)
{
	if (!bCancelled)
		PageSaveINI();
}

function OnChat(PlayerReplicationInfo ChattingPRI, string Message);

event Opened(GUIComponent Sender)
{
	Super.Opened(Sender);
    OnOpen();
}

// a screen was opened above me!
function OpenedChild(GUIPage child);

event Closed(GUIComponent Sender, bool bCancelled)
{
	Super.Closed(Sender, bCancelled);
    OnClose(bCancelled);
}

function ResetFocus()
{
	bPlayFocusSound = false;

	if (ReturnComponent != None)
		ReturnComponent.SetFocus(None);
	else
		FocusFirst(None);

	bPlayFocusSound = true;
}

function PageLoadINI()
{
	local int i;

	for (i=0;i<Controls.Length;i++)
		Controls[i].LoadINI();

	return;
}

function PageSaveINI()
{
	local int i;

	for (i=0;i<Controls.Length;i++)
		Controls[i].SaveINI("");
}

//=================================================
// InitComponent is responsible for initializing all components on the page.

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.Initcomponent(MyController, MyOwner);

	MapControls();		// Figure out links

    FocusFirst(none);

	ReturnComponent = None;
}

//=================================================
// CheckResolution - Tests to see if this menu requires a resoltuion of at least 640x480 and if so, switches

function CheckResolution(bool Closing)
{
	local string CurrentRes;
	local int I,X,Y;

	if (!Closing)
	{
		CurrentRes = PlayerOwner().ConsoleCommand( "GETCURRENTRES" );
	    I = InStr( CurrentRes, "x" );
	    if( i > 0 )
	    {
			X = int( Left ( CurrentRes, i )  );
			Y = int( Mid( CurrentRes, i+1 ) );
	    }
		else
		{
			log("Couldn't parse GetCurrentRes call");
			return;
		}
		if ( ( (x<640) || (y<480) ) && (bRequire640x480) )
		{
			Controller.GameResolution = CurrentRes;
			PlayerOwner().ConsoleCommand("TEMPSETRES 640x480");
		}

		return;

	}

	if ( (bRequire640x480) || (Controller.GameResolution=="") )
		return;

	CurrentRes = PlayerOwner().ConsoleCommand( "GETCURRENTRES" );
	if (CurrentRes != Controller.GameResolution)
	{
		PlayerOwner().Player.Console.ConsoleCommand("SETRES"@Controller.GameResolution);
		Controller.GameResolution = "";
	}

}

event ChangeHint(string NewHint)
{
	Hint = NewHint;
}

event MenuStateChange(eMenuState Newstate)
{
	Super(GUIComponent).MenuStateChange(NewState);	// Skip the Multicomp's state change
}

event SetFocus(GUIComponent Who)
{
	if (Who==None)
	{
		return;
	}
	else
	{
		// don't play the click sound focusing the first control on the page...
		if (bPlayFocusSound && (FocusedControl != Who))
		{
			Controller.PlayClickSound(EClickSound.CS_Focus);
		}
	}

	bPlayFocusSound = true;
	ReturnComponent = Who;
	Super.SetFocus(Who);
}

event HandleParameters(string Param1, string Param2)	// Should be subclassed
{
	LParam1 = Param1;
	LParam2 = Param2;
}

event NotifyLevelChange();

event Free() 			// This control is no longer needed
{
	local int i;
    for (i=0;i<Timers.Length;i++)
    	Timers[i]=None;

// while correct, this is very bad if a screen kills itself while in its timer func...
//	Timers.Length = 0;

    Super.Free();
}

function bool IsTopMost()
{
	return bTopMost > 0;
}

function bool ShouldShowControllerInfo(int inPlayerIndex)
{
	return false;
}

function int GetControllerInfoIndex(int inPlayerIndex)
{
	return -1;
}

event int GetControllerIndex()
{
	if (PagePlayerIndex < 0)
		return -1;

	return Controller.GetControllerIndexForPlayer(PagePlayerIndex);
}

event bool AllowControllerInput(int inControllerIndex)
{
	if (PagePlayerIndex == -1)
	{
		if ( bPortLockedOnly && ((Controller.CurrentControllers[0] != -1) || (Controller.CurrentControllers[1] != -1)) )
			return Controller.FindPlayerForControllerIndex(inControllerIndex) != -1;

		return true;
	}
	else
	{
		return inControllerIndex == GetControllerIndex();
	}
}

static function PreloadMenu(GUIController C);

defaultproperties
{
	ReturnComponent=None
	bAcceptsInput=true
	InactiveFadeColor=(R=128,G=128,B=128,A=255)
	BackgroundColor=(R=255,G=255,B=255,A=255)
	BackgroundRStyle=MSTY_Normal
	bRequire640x480=false
	bPersistent=false
    bTabStop=false

	bRequireFullScreen=false
	PagePlayerIndex=-1
	bHideParent=false
	bHandledPreDraw=false

	bMergeAStart=true
	bMergeBBack=true
	bMergeAxesToPads=true
	bTopMost=0
	bCloseNonTopMost=false
	bPortLockedOnly=false
}