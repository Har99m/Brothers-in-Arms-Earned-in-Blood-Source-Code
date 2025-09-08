// ====================================================================
//  Class:  Engine.GUIController
//
//  The GUIController is a simple FILO menu stack.  You have 3 things
//  you can do.  You can Open a menu which adds the menu to the top of the
//  stack.  You can Replace a menu which replaces the current menu with the
//  new menu.  And you can close a menu, which returns you to the last menu
//  on the stack.
//
//  Written by Joe Wilcox
//  (c) 2002, Epic Games, Inc.  All Rights Reserved
// ====================================================================

class GUIController extends BaseGUIController
		Native;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx

cpptext
{
		void  NativeMessage(const FString Msg, FLOAT MsgLife);
		UBOOL NativeKeyType(BYTE& iKey, TCHAR Unicode );
		UBOOL NativeKeyEvent(BYTE& iKey, BYTE& State, FLOAT Delta );
		void  NativeTick(FLOAT DeltaTime);
		void  NativePreRender(UCanvas* Canvas);
		void  NativePostRender(UCanvas* Canvas);

		UBOOL DoXControllerEvent(int Id, eXControllerCodes iCode);

		virtual void LookUnderCursor(FLOAT dX, FLOAT dY);
		UGUIComponent* UnderCursor(FLOAT MouseX, FLOAT MouseY);

		UBOOL virtual MousePressed(UBOOL IsRepeat);
		UBOOL virtual MouseReleased();

		UBOOL HasMouseMoved();

		void PlayInterfaceSound(USound* sound);
		void PlayClickSound(BYTE SoundNum);
}

var	transient			TexturePool			GUITexturePool;

var	editinline export	array<GUIPage>		MenuStack;			// Holds the stack of menus
var						GUIPage				ActivePage;			// Points to the currently active page
var editinline 			Array<GUIFont>		FontStack;			// Holds all the possible fonts
var 					Array<GUIStyles>	StyleStack;			// Holds all of the possible styles
var						Array<string>		StyleNames;			// Holds the name of all styles to use
var editinline 			Array<Material>		MouseCursors;		// Holds a list of all possible mouse
var editinline			Array<vector>		MouseCursorOffset;  // Only X,Y used, between 0 and 1. 'Hot Spot' of cursor material.
var						Array<GUIPage>		PersistentStack;	// Holds the set of pages which are persistent across close/open
var	editinline export	array<GUIComponent>	DestroyComps;		// Destroy these pages at the end of the next tick

var						byte				ControllerMask;		// Used to mask input for various Controllers
var						byte				ControllerId;		// The current Controller ID #
var						byte				ControllerIdInUse[4];	// has this controller been used for input?
var						int					LastXControllerId;	// The last controller ID to provide actual input
var						float				MouseX,MouseY;		// Where is the mouse currently located

var						float				LastMouseX, LastMouseY;

var						bool				ShiftPressed;		// Shift key is being held
var						bool				AltPressed;			// Alt key is being held
var						bool				CtrlPressed;		// Ctrl key is being held


var						float				DblClickWindow;			// How long do you have for a double click
var						float				LastClickTime;			// When did the last click occur
var						int					LastClickX,LastClickY;	// Who was the active component

var						float				ButtonRepeatDelay;		// The amount of delay for faking button repeats
var						byte				RepeatKey[4];			// Used to determine what should repeat
var						float				RepeatDelta[4];			// Data var
var						float				RepeatTime[4];			// How long until the next repeat;
var						float				CursorFade;				// How visible is the cursor
var	config				float				CursorFadeRate;			// How fast does the cursor flash?
var						int					CursorStep;				// Are we fading in or out

var						float				FastCursorFade;			// How visible is the cursor
var	config				float				FastCursorFadeRate;		// How fast does the cursor flash?
var						int					FastCursorStep;			// Are we fading in or out

var						GUIComponent		FocusedControl;			// Top most Focused control
var						GUIComponent 		ActiveControl;			// Which control is currently active
var						GUIComponent		SkipControl;			// This control should be skipped over and drawn at the end
var						GUIComponent		MoveControl;			// Used for visual design

var						bool				bIgnoreNextRelease;		// Used to make sure discard errant releases.

var config				bool 				bModAuthor;				// Allows bDesign Mode
var 					bool				bDesignMode;			// Are we in design mode;
var						bool				bHighlightCurrent;		// Highlight the current control being edited
var						GUIPage				theEditor;

var						bool				bCurMenuInitialized;	// Has the current Menu Finished initialization

var						string				GameResolution;
var config				float				MenuMouseSens;
var config				float				MenuMouseAccel;

var						bool				MainNotWanted;			// Set to true if you don't want main to appear.

// Sounds
var						sound				MouseOverSound;
var						sound				ClickSound;
var						sound				EditSound;
var						sound				UpSound;
var						sound				DownSound;
var						sound				BackSound;
var						sound				FocusSound;
var						sound				ChangeSound;

// music!
var 					int					iMusicHandle;
var						float				fWantMusicTime;

var config				bool				bNoLinkLost;
var						bool				bForceMouseCheck;		// HACK
var						bool				bIgnoreUntilPress;		// HACK
var						bool				bGotEscapeDown;			// make sure we got an escape down before we send an escape up through the system
var						bool				bHidHUD;
var						int					iRestoreHandedness;

var	config				array<string>		AutoLoad;	// Any menu classes in here will be automatically loaded

var					float					CanvasScaleX, CanvasScaleY;
var					float					CanvasAspectScale;
var					float					ScreenSafeBorderX, ScreenSafeBorderY;	// fractions of the screen determined to be "off-limits"
var					float					fWideScreenCompensateScale;

var string									CurrentProfiles[2];
var int										CurrentControllers[2];
var bool									bHandledInput;


// Joystick/JoyPad/Console Specific

var	config	bool	bEmulatedJoypad;	// Have the cursor keys emulate a XBox controller
var	config	bool	bJoyMouse;			// When true, right control stick acts as a 1 button mouse
var config  bool	bHideMouseCursor;	// When true, the mouse cursor will be hidden
var config  float	JoyDeadZone;		// The DeadZone for joysticks
var config	string	MenuTextEntry;		// virtual keyboard/text entry screen

var		Float	JoyLeftXAxis[4];
var		Float 	JoyLeftYAxis[4];
var		Float	JoyRightXAxis[4];
var		Float	JoyRightYAxis[4];
var		Byte	JoyButtons[64];

var float JoyControlsDelta[16];	// How long since a joystick was converted

var gbx_LiveFunc		LiveFunc;
var class<gbx_LiveFunc>	LiveFuncClass;

// Temporary for Design Mode
var Material WhiteBorder;

var Color									RedLineColor;
var Color									BackgroundBoxColor;

native event GUIFont GetMenuFont(string FontName); 	// Finds a given font in the FontStack
native event GUIStyles GetStyle(string StyleName); 	// Find a style on the stack
native function string GetCurrentRes();				// Returns the current res as a string
native function string GetMainMenuClass();			// Returns GameEngine.MainMenuClass

// Utility functions for the UI

native function GetMapList(string Prefix, GUIList list);

native function ResetKeyboard();
native function MouseEmulation(bool On);
native function Engine GetEngine();

native function string GetVersionString();

delegate bool OnNeedRawKeyPress(byte NewKey);

// ================================================
// sound/music functions

native function PlayClickSound(byte SoundNum);

event StartMusic()
{
	local float trashDuration;
	
	if (iMusicHandle == default.iMusicHandle)
	{
		if ( ViewportOwner.Actor.Level.IsMenuMap() )
			iMusicHandle = ViewportOwner.Actor.PlayMusic( "UI_MUSIC.MUSIC", 0.0, trashDuration, true );
		// PSV: 9/10/2005 - DaveM says music should only play in the main menu
		//else
		//	iMusicHandle = ViewportOwner.Actor.PlayMusic( "MUSIC.UI", 0.0, trashDuration, true );
	}

	Log("GUIController::StartMusic " $iMusicHandle, 'guilog');
}

function StopMusic()
{
	Log("GUIController::StopMusic", 'guilog');

	if( iMusicHandle != default.iMusicHandle )
	{
		ViewportOwner.Actor.StopMusic( iMusicHandle, 0.0 );
		iMusicHandle = default.iMusicHandle;
	}
}

function CacheSounds()
{
	BackSound = Sound( DynamicLoadObject( "UI.BACK", class'Sound' ) );
	ClickSound = Sound( DynamicLoadObject( "UI.CONTINUE", class'Sound' ) );
	FocusSound = Sound( DynamicLoadObject( "UI.HIGHLIGHT", class'Sound' ) );
	ChangeSound = Sound( DynamicLoadObject( "UI.MENU_ADJ", class'Sound' ) );

	// PSV: 2/23/2005 The PC plays the same sound for both
	if ( ViewportOwner.Actor.Level.IsMenuMap() )
		DynamicLoadObject( "UI_MUSIC.MUSIC", class'Sound' );
	else
		DynamicLoadObject( "MUSIC.UI", class'Sound' );			
}


// ================================================
// CreateMenu - Attempts to Create a menu.  Returns none if it can't

event GUIPage CreateMenu(string NewMenuName)
{
	local class<GUIPage> NewMenuClass;
	local GUIPage NewMenu;
	local int i;

	// Load the menu's package if needed

	NewMenuClass = class<GUIPage>(DynamicLoadObject(NewMenuName,class'class'));
	if (NewMenuClass != None)
	{
		// If it's persistent, try to find an instance in the PersistentStack.
		if( NewMenuClass.default.bPersistent )
		{
			for( i=0;i<PersistentStack.Length;i++ )
            {
				if( PersistentStack[i].Class == NewMenuClass )
				{
					NewMenu = PersistentStack[i];
					break;
				}
            }
		}

		// Not found, spawn a new menu
		if( NewMenu == None )
		{
			NewMenu = new(None) NewMenuClass;

			// Check for errors
			if (NewMenu == None)
			{
				log("Could not create requested menu"@NewMenuName, 'guilog');
				return None;
			}
			else
			if( NewMenuClass.default.bPersistent )
			{
				// Save in PersistentStack if it's persistent.
				i = PersistentStack.Length;
				PersistentStack.Length = i+1;
				PersistentStack[i] = NewMenu;
			}
		}
		return NewMenu;
	}
	else
	{
		log("Could not DLO menu '"$NewMenuName$"'", 'guilog');
		return none;
	}

}

function CloseAllNonTopMost()
{
	local int i;

	for (i=0;i<MenuStack.Length;i++)
	{
		if (MenuStack[i].IsTopMost())
			continue;

		// notify them that they're being closed...
		MenuStack[i].Closed(None,false);

		MenuStack[i].CheckResolution(true);
        MenuStack[i].ParentPage = None;

    	if (!MenuStack[i].bPersistent)
        	MenuStack[i].Free();

		if (MenuStack[i] == ActivePage)
			ActivePage = None;

		MenuStack[i] = None;
	}

	for (i=MenuStack.Length-1; i>=0; i--)
	{
		if (MenuStack[i] == None)
		{
			MenuStack.Remove(i,1);
		}
	}

	if ((ActivePage == None) && (MenuStack.Length > 0))
		ActivePage = MenuStack[MenuStack.Length-1];
}

// ================================================
// OpenMenu - Opens a new menu and places it on top of the stack

function SetupNewMenuController(GUIPage newPage, GUIPage PrevPage)
{
	// new system only support inheriting; ownership must be set manually
	if (newPage.default.PagePlayerIndex < -1)
	{
		if (PrevPage != None)
			newPage.PagePlayerIndex = PrevPage.PagePlayerIndex;
		else
		{
			log("WARNING: page trying to inherit PlayerIndex from PrevPage but no PrevPage exists.", 'guilog');
			newPage.PagePlayerIndex = -1;
		}
	}
/*
	if (newPage.Default.ControllerIndex == -3)
	{
		if (PrevPage != None)
			newPage.ControllerIndex = PrevPage.ControllerIndex;
	}
	else if (newPage.Default.ControllerIndex == -2)
	{
		newPage.ControllerIndex = ControllerId;
	}
*/		
	log("Binding page" @newPage $" to player " $newPage.PagePlayerIndex, 'guilog');
}

event bool OpenMenu(string NewMenuName, optional string Param1, optional string Param2, optional bool bAvoidDuplicates)
{
	local GUIPage NewMenu,CurMenu;

	// Sanity Check

	//log("GUIController::OpenMenu - Attempt to open menu ["$NewMenuName$"]");
	//log("GUIController::MenuMouseSens="$MenuMouseSens);

	if (bAvoidDuplicates && MenuIsOpen(NewMenuName))
		return false;

	NewMenu = CreateMenu(NewMenuName);

	if (NewMenu.bCloseNonTopMost)
		CloseAllNonTopMost();

	bCurMenuInitialized=false;
	if (NewMenu!=None)
	{
		CurMenu = ActivePage;

		NewMenu.ParentPage = CurMenu;

		// Add this menu to the stack and give it focus

		MenuStack.Length = MenuStack.Length+1;
		MenuStack[MenuStack.Length-1] = NewMenu;

		SetupNewMenuController(NewMenu, CurMenu);

		ActivePage = NewMenu;

		ResetFocus();

		// If not persistent, Initialize this Menu

        if (NewMenu.Controller == None)
			NewMenu.InitComponent(Self, none);

		if (ActivePage == NewMenu)
		{
			// Remove focus from the last menu

			if (CurMenu!=None)
			{
				CurMenu.MenuState = MSAT_Blurry;
				CurMenu.OnDeActivate();
				CurMenu.OpenedChild(NewMenu);
			}

			NewMenu.CheckResolution(false);
			NewMenu.Opened(None);	// Pass along the event
			NewMenu.MenuState = MSAT_Focused;

			SetControllerStatus(true);
			bCurMenuInitialized=true;

			NewMenu.HandleParameters(Param1, Param2);

			bForceMouseCheck = true;

			if (NewMenu.bDisconnectOnOpen)
			{
        		ConsoleCommand("disconnect");
			}
		}

		return true;
	}
	else
	{
		log("Could not open menu"@NewMenuName, 'guilog');
		return false;
	}
}

event AutoLoadMenus()
{
	local GUIPage NewMenu;
    local int i;

    super.AutoLoadMenus();

    for (i=0;i<AutoLoad.Length;i++)
	{
    	NewMenu = CreateMenu(AutoLoad[i]);
		if (NewMenu==None)
        	log("Could not auto-load"@AutoLoad[i], 'guilog');
	}
}

// ================================================
// Replaces a menu in the stack.  returns true if success

event bool ReplaceMenu(string NewMenuName, optional string Param1, optional string Param2, optional bool bAvoidDuplicates)
{
	local GUIPage NewMenu,CurMenu;

	if (bAvoidDuplicates && MenuIsOpen(NewMenuName))
		return false;

	NewMenu = CreateMenu(NewMenuName);

	if (NewMenu.bCloseNonTopMost)
		CloseAllNonTopMost();

	bCurMenuInitialized=false;
	if (NewMenu!=None)
	{
		CurMenu = ActivePage;

		SetupNewMenuController(NewMenu, CurMenu);

		// Add this menu to the stack and give it focus

		NewMenu.MenuState = MSAT_Focused;

		if (CurMenu==None)
			MenuStack.Length = MenuStack.Length+1;
        else
       		CurMenu.OnClose(false);

		MenuStack[MenuStack.Length-1] = NewMenu;
		ActivePage = NewMenu;
		NewMenu.ParentPage = CurMenu.ParentPage;

		ResetFocus();

        if (NewMenu.Controller == None)
			NewMenu.InitComponent(Self, None);

		NewMenu.CheckResolution(false);
		NewMenu.Opened(None);						// Pass along the event
		NewMenu.MenuState = MSAT_Focused;
		NewMenu.OnActivate();

		SetControllerStatus(true);
		bCurMenuInitialized=true;

		NewMenu.HandleParameters(Param1, Param2);
		bForceMouseCheck = true;

        if (CurMenu!=None) // Close out the current page
        {
		    CurMenu.ParentPage=None;

	        if (!CurMenu.bPersistent)       // keep access to the controller if we are not up
	            CurMenu.Free();
        }

		return true;
	}
	else
		return false;
}
event bool CloseMenu(optional bool bCanceled)	// Close the top menu.  returns true if success.
{

	local GUIPage CurMenu;
	local int 	  CurIndex;

	if (MenuStack.Length <= 0)
	{
		log("Attempting to close a non-existing menu page", 'guilog');
		return false;
	}

	CurIndex = MenuStack.Length-1;
	CurMenu = MenuStack[CurIndex];

	log("GUIController::CloseMenu - "@CurMenu, 'guilog');

	// Remove the menu from the stack
	MenuStack.Remove(MenuStack.Length-1,1);

	// Look for the resolution switch

	if (MenuStack.Length>0)
	{
		MenuStack[MenuStack.Length-1].Show();
	}

	CurMenu.Closed(None,bCanceled);

    CurMenu.ParentPage=None;

	if (!CurMenu.bPersistent)		// keep access to the controller if we are not up
		CurMenu.Free();				// Free up this menu

	MoveControl = None;
	SkipControl = None;

	// Gab the next page on the stack
	bCurMenuInitialized=false;
	if (MenuStack.Length>0)	// Pass control back to the previous menu
	{
		ActivePage = MenuStack[MenuStack.Length-1];
		ActivePage.MenuState = MSAT_Focused;
		ActivePage.CheckResolution(true);

		ActivePage.Opened(none);
		ActivePage.OnActivate();

		ActiveControl = none;

		ActivePage.ResetFocus();
	}
	else
	{

		if (!CurMenu.bAllowedAsLast && ViewportOwner.Actor.Level.IsMenuMap())
		{
			OpenMenu(GetMainMenuClass());
			return true;
		}

		ActivePage = None;
 		SetControllerStatus(false);
	}

	bCurMenuInitialized=true;

	bForceMouseCheck = true;

	return true;
}

function GUIPage TopPage()
{
	return ActivePage;
}

function bool MenuIsOpen(string MenuClassName)
{
	local class<GUIPage> NewMenuClass;
	local int i;

	NewMenuClass = class<GUIPage>(DynamicLoadObject(MenuClassName,class'class'));
	if (NewMenuClass != None)
	{
		for (i=0;i<MenuStack.Length;i++)
		{
			if (MenuStack[i].Class == NewMenuClass)
			{
				return true;
			}
		}
	}

	return false;
}

function SetControllerStatus(bool On)
{
	Log("GUIController::SetControllerStatus " $String(bActive) @String(On), 'guilog');
	if (bActive != On)
	{
		if (On)
		{
			// hide the HUD
			bHidHUD = !ViewportOwner.Actor.MyHUD.bHideHUD;
			ViewportOwner.Actor.MyHUD.bHideHUD = true;

			// hide the weapon
//			iRestoreHandedness = ViewportOwner.Actor.Handedness;
//			ViewportOwner.Actor.SetHand(2);

			// automagically start the music if we're in the menu map
			if (ViewportOwner.Actor.Level.IsMenuMap())
				WantMusicNow();
//				StartMusic();

			if (bIsConsole)
			{
				ConsoleCommand("FULLSCREENVIEWPORT 0");	
			}
		}
		else
		{
			// if we hid the hud, show it again
			if (bHidHUD)
			{
				ViewportOwner.Actor.MyHUD.bHideHUD = false;
				bHidHUD = false;
			}

			// show the weapon
//			ViewportOwner.Actor.SetHand(iRestoreHandedness);

			StopMusic();
			GUITexturePool.Flush();

			if (bIsConsole)
			{
				ConsoleCommand("FULLSCREENVIEWPORT -1");
			}
		}
	}

	bActive = On;
	bVisible = On;
	bRequiresTick=On;

	// Attempt to Pause as well as show the windows mouse cursor.

//	ViewportOwner.Actor.Level.Game.SetPause(On, ViewportOwner.Actor);
	ViewportOwner.bShowWindowsMouse=On;

	// Add code to pause/unpause/hide/etc the game here.

	if (On)
		bIgnoreUntilPress = true;
	else
		ViewportOwner.Actor.ConsoleCommand("toggleime 0");
}

function WantMusicNow()
{
	if (fWantMusicTime == 0.0)
		fWantMusicTime = ViewportOwner.Actor.Level.UniversalTimeSeconds + 1.0;
}

event CloseAll(bool bCancel, optional bool bLeaveTopMost)
{
	local int i;

	log("GUIController::CloseAll(" $bCancel $", " $bLeaveTopMost $")", 'guilog');
	if (!bLeaveTopMost)
	{
		// Close the current menu manually before we clean up the stack.
		if( MenuStack.Length >= 0 )
		{
			if ( !CloseMenu(bCancel) )
				return;
		}

		for (i=0;i<MenuStack.Length;i++)
		{
			// notify them that they're being closed...
			MenuStack[i].Closed(None,bCancel);

			MenuStack[i].CheckResolution(true);
			MenuStack[i].ParentPage = None;

    		if (!MenuStack[i].bPersistent)
        		MenuStack[i].Free();

			MenuStack[i] = None;
		}

		MenuStack.Remove(0,MenuStack.Length);
	}
	else
	{
		CloseAllNonTopMost();
	}

	if (MenuStack.Length == 0)
	{
		if (GameResolution!="")
		{
			ViewportOwner.Actor.ConsoleCommand("SETRES"@GameResolution);
			GameResolution="";
		}

		ActivePage=None;
		SetControllerStatus(false);
	}
}

event InitializeController()
{
	local int i, c1, c2;
	local class<GUIStyles> NewStyleClass;

	for (i=0;i<StyleNames.Length;i++)
	{
		NewStyleClass = class<GUIStyles>(DynamicLoadObject(StyleNames[i],class'class'));

		if (NewStyleClass != None)
			if (!RegisterStyle(NewStyleClass))
				log("Could not create requested style"@StyleNames[i]);

	}

	GetUsedControllersFromCmdLine(c1, c2);

	LiveFunc = new(None) LiveFuncClass;
	LiveFunc.Controller = self;

	GUITexturePool = new(None)class'Engine.TexturePool';
	GUITexturePool.Init(None, 1024*1024*2);

	CacheSounds();
}

function bool RegisterStyle(class<GUIStyles> StyleClass)
{
local GUIStyles NewStyle;

	if (StyleClass != None && !StyleClass.default.bRegistered)
	{
		NewStyle = new(None) StyleClass;

		// Check for errors

		if (NewStyle != None)
		{
			// Dynamic Array Auto Sizes StyleStack.
			StyleStack[StyleStack.Length] = NewStyle;
			NewStyle.Controller = self;
			NewStyle.Initialize();
			return true;
		}
	}
	return false;
}

event ChangeFocus(GUIComponent Who)
{
	return;
}

function ResetFocus()
{
	local int i;

	if (ActiveControl!=None)
	{
		ActiveControl.MenuStateChange(MSAT_Blurry);
		ActiveControl=None;
	}

    for (i=0;i<4;i++)
    {
		RepeatKey[i]=0;
		RepeatTime[i]=0;
    }
}

event MoveFocused(GUIComponent MoveCtrl, int bmLeft, int bmTop, int bmWidth, int bmHeight, float ClipX, float ClipY)
{
	local float val;


	if (AltPressed)
		val = 5;
	else
		val = 1;

	if (bmLeft!=0)
	{
		if (MoveCtrl.WinLeft<1)
			MoveCtrl.WinLeft = MoveCtrl.WinLeft + ( (Val/ClipX) * bmLeft);
		else
			MoveCtrl.WinLeft += (Val*bmLeft);
	}

	if (bmTop!=0)
	{
		if (MoveCtrl.WinTop<1)
			MoveCtrl.WinTop = MoveCtrl.WinTop + ( (Val/ClipY) * bmTop);
		else
			MoveCtrl.WinTop+= (Val*bmTop);
	}

	if (bmWidth!=0)
	{
		if (MoveCtrl.WinWidth<1)
			MoveCtrl.WinWidth = MoveCtrl.WinWidth + ( (Val/ClipX) * bmWidth);
		else
			MoveCtrl.WinWidth += (Val*bmWidth);
	}

	if (bmHeight!=0)
	{
		if (MoveCtrl.WinHeight<1)
			MoveCtrl.WinHeight = MoveCtrl.WinHeight + ( (Val/ClipX) * bmHeight);
		else
			MoveCtrl.WinHeight += (Val*bmHeight);
	}
}

function bool HasMouseMoved()
{
	if (MouseX==LastMouseX && MouseY==LastMouseY)
		return false;
	else
		return true;
}

event bool NeedsMenuResolution()
{

	if ( (ActivePage!=None) && (ActivePage.bRequire640x480) )
		return true;
	else
		return false;
}

event SetRequiredGameResolution(string GameRes)
{
	GameResolution = GameRes;
}

event NotifyLevelChange()
{
	local int i;

    for (i=0;i<MenuStack.Length;i++)
    	MenuStack[i].NotifyLevelChange();
}

function bool WantsMergedInput()
{
	return bActive && ViewportOwner.Actor.Level.IsMenuMap();
}

function CanvasIconSize(out Canvas.CanvasIcon icon, out float XL, out float YL, float ScaleX, float ScaleY)
{
	class'Engine.Canvas'.Static.CanvasIconSize(icon, XL, YL, ScaleX*CanvasAspectScale, ScaleY*CanvasScaleY);
}

function gbx_ScreenTextEntry LaunchTextEntry(string prompt, optional string defaultText, optional string verify, optional int MaxLen)
{
	local gbx_ScreenTextEntry dlg;

	OpenMenu(MenuTextEntry, "\"" $defaultText $"\"" @ String(MaxLen), verify);
	dlg = gbx_ScreenTextEntry(ActivePage);
	dlg.SetCaption(prompt);

	return dlg;
}

event int GetControllerIndexForPlayer(int inPlayerIndex)
{
	if ((inPlayerIndex < 0) || (inPlayerIndex > 1))
	{
		return -1;
	}

	return CurrentControllers[inPlayerIndex];
}

function int FindPlayerForControllerIndex(int inControllerID)
{
	if (CurrentControllers[0] == inControllerID)
		return 0;
	if (CurrentControllers[1] == inControllerID)
		return 1;

	return -1;
}

function BindPlayerToController(int inPlayerIndex, int inControllerID)
{
	if ((inPlayerIndex < 0) || (inPlayerIndex > 1))
	{
		log("WARNING: invalid player index to BindPlayerToController", 'guilog');
		return;
	}

	log("BINDING player=" $inPlayerIndex $ " to controller=" $inControllerID, 'guilog');
	CurrentControllers[inPlayerIndex] = inControllerID;
}

native function LoadPlayerControllerBindings(optional bool bLoadInMainMenu);
native function ApplyControllersToViewports();
native function PlayerController GetPlayerControllerForPlayer(int inPlayerIndex);
native function GetUsedControllersFromCmdLine(out int c1, out int c2);
native function GetUsedProfilesFromCmdLine(out string prof1, out string prof2);	// controllers must be port-locked before calling

simulated function PreloadMenu(string Menu)
{
	local class<GUIPage> MenuClass;

	if (Menu != "")
	{
		MenuClass = class<GUIPage>(DynamicLoadObject(Menu,class'class'));
		if (MenuClass != None)
			MenuClass.static.PreloadMenu(self);
	}
	else
	{
		PreloadMenu(default.MenuTextEntry);
		PreloadMenu("GUI.gbx_DlgCorruptContent");
		PreloadMenu("GUI.gbx_DlgMissingMap");
		PreloadMenu("GUI.gbx_DlgLowStorage");
		PreloadMenu("GUI.gbx_DlgFileLimit");

		PreloadMenu("GUI.gbx_MenuDebug");
		PreloadMenu("GUI.gbx_ScreenExtendedWork");
		PreloadMenu("GUI.gbx_ScreenQuestion");

		if (bIsConsole)
		{
			PreloadMenu("GUI.gbx_LiveDlgUserHasMessage");
			PreloadMenu("GUI.gbx_LiveErrorMessage");
			PreloadMenu("GUI.gbx_LiveDlgAcceptCrossTitle");
			PreloadMenu("GUI.gbx_LiveDlgJoinServerFull");
			PreloadMenu("GUI.gbx_DlgLinkLost");
			PreloadMenu("GUI.gbx_DlgControllerLost");
			PreloadMenu("GUI.gbx_DlgConnectError");
			PreloadMenu("GUI.gbx_LiveDlgJoinConnecting");
		}
	}
}

function DebouncePlayerControllers()
{
	local PlayerController PC;
	
	PC = GetPlayerControllerForPlayer(0);
	if (PC != None)
		PC.DebounceFireKeys();

	PC = GetPlayerControllerForPlayer(1);
	if (PC != None)
		PC.DebounceFireKeys();
}

native function int GetGamers(array<Gamer> GamerList, int User, bool bGetPlayers);
native function SortGamers(array<Gamer> GamerList);

function MarkForDestruction(GUIComponent comp)
{
	DestroyComps.Length = DestroyComps.Length + 1;
	DestroyComps[DestroyComps.Length-1] = comp;

	if (FocusedControl == comp) FocusedControl = None;
	if (ActiveControl == comp) ActiveControl = None;
	if (SkipControl == comp) SkipControl = None;
	if (MoveControl == comp) MoveControl = None;
}

function ChatMessageReceived(PlayerReplicationInfo ChattingPRI, string Message)
{
	local int i;

	for (i=0;i<MenuStack.Length;i++)
	{
		MenuStack[i].OnChat(ChattingPRI, Message);
	}
}

defaultproperties
{
	Begin Object Class=fntMenuFont Name=GUIMenuFont
		bFixedSize=false
	End Object
	FontStack(0)=GUIMenuFont

	Begin Object Class=fntDefaultFont Name=GUIDefaultFont
		bFixedSize=true
	End Object
	FontStack(1)=GUIDefaultFont

	Begin Object Class=fntLargeFont Name=GUILargeFont
		bFixedSize=false
	End Object
	FontStack(2)=GUILargeFont

	Begin Object Class=fntHeaderFont Name=GUIHeaderFont
		bFixedSize=false
	End Object
	FontStack(3)=GUIHeaderFont

	Begin Object Class=fntSmallFont Name=GUISmallFont
		bFixedSize=false
	End Object
	FontStack(4)=GUISmallFont

	Begin Object Class=fntSmallHeaderFont Name=GUISmallHeaderFont
		bFixedSize=false
	End Object
	FontStack(5)=GUISmallHeaderFont

	Begin Object Class=gbx_fntMainButton Name=GUIGBXFontMainButton
	End Object
	FontStack(6)=GUIGBXFontMainButton

	Begin Object Class=gbx_fntHelpButton Name=GUIGBXFontHelpButton
	End Object
	FontStack(7)=GUIGBXFontHelpButton

	Begin Object Class=gbx_fntCaption Name=GUIGBXFontCaption
	End Object
	FontStack(8)=GUIGBXFontCaption

	StyleNames(0)="GUI.STY_RoundButton"
	StyleNames(1)="GUI.STY_RoundScaledButton"
	StyleNames(2)="GUI.STY_SquareButton"
	StyleNames(3)="GUI.STY_ListBox"
	StyleNames(4)="GUI.STY_ScrollZone"
	StyleNames(5)="GUI.STY_TextButton"
	StyleNames(6)="GUI.STY_Header"
	StyleNames(7)="GUI.STY_Footer"
	StyleNames(8)="GUI.STY_TabButton"
	StyleNames(9)="GUI.STY_NoBackground"
	StyleNames(10)="GUI.STY_SliderCaption"
	StyleNames(11)="GUI.STY_SquareBar"
	StyleNames(12)="GUI.STY_TextLabel"
	StyleNames(13)="GUI.STY_ComboListBox"
	StyleNames(14)="GUI.STY_DefButton"
	StyleNames(15)="GUI.STY_MainButton"
	StyleNames(16)="GUI.STY_HelpButton"
	StyleNames(17)="GUI.STY_MenuOptionLabel"
	StyleNames(18)="GUI.STY_MenuOptionCaption"
	StyleNames(19)="GUI.STY_LargeButton"

	// See Player.uc IDC_ definitions
	MouseCursors(0)=Texture't_interface_mb.hud.cursor'
	MouseCursors(1)=Texture't_interface_mb.hud.cursor'
	MouseCursors(2)=Texture't_interface_mb.hud.cursor'
	MouseCursors(3)=Texture't_interface_mb.hud.cursor'
	MouseCursors(4)=Texture't_interface_mb.hud.cursor'
	MouseCursors(5)=Texture't_interface_mb.hud.cursor'
	MouseCursors(6)=Texture't_interface_mb.hud.cursor'

	MouseCursorOffset(0)=(X=0,Y=0,Z=0)
	MouseCursorOffset(1)=(X=0,Y=0,Z=0)
	MouseCursorOffset(2)=(X=0,Y=0,Z=0)
	MouseCursorOffset(3)=(X=0,Y=0,Z=0)
	MouseCursorOffset(4)=(X=0,Y=0,Z=0)
	MouseCursorOffset(5)=(X=0,Y=0,Z=0)
	MouseCursorOffset(6)=(X=0,Y=0,Z=0)

	ButtonRepeatDelay=0.15
	CursorStep=1
	CursorFadeRate=384
	FastCursorStep=1
	FastCursorFadeRate=8192
	// Design Mode stuff
	WhiteBorder=Texture't_interface_mb.gui.small_white_border'

 	DblClickWindow=0.5

	MenuMouseSens=1.0
	MenuMouseAccel=8
	bHighlightCurrent=true

    ControllerMask=255
	bEmulatedJoypad=false
	bJoyMouse=false
    bHideMouseCursor=false
    JoyDeadZone=0.3
	bGotEscapeDown=false

	LiveFuncClass=class'GUI.gbx_LiveFunc'

	CurrentProfiles(0)=""
	CurrentProfiles(1)=""
	CurrentControllers(0)=-1
	CurrentControllers(1)=-1

	ScreenSafeBorderX=0.035
	ScreenSafeBorderY=0.075
	fWideScreenCompensateScale=1.0

	RedLineColor=(R=160,G=23,B=23,A=255)
	BackgroundBoxColor=(R=13,G=5,B=8,A=220)

	MenuTextEntry="GUI.gbx_ScreenTextEntryXbox"
	iMusicHandle=-1

	LastXControllerId=-1
	ControllerIdInUse=(0,0,0,0)
}