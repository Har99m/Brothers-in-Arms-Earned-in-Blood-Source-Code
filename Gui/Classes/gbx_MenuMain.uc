class gbx_MenuMain extends gbx_MenuLayoutScreen;

var string								strOnOpenTarget;	// if set, jump to this screen on open
var string								CreateProfileName;
var bool								bCheckSilentSignin;		// for triggering silent signon
var bool								bFoundCrossTitleInvite;
var bool								bCompletedTraining;

var localized string					VideoFileTraining;

var Automated GUILabel				lblVersion;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

 	OnCanClose = MM_CanClose;
	OnBButtonEvent = OnQuit;
	OnOpen = MM_OnOpen;

	// clear out disconnect class, just in case
	class'GameEngine'.default.DisconnectMenuClass = "";
	class'GameEngine'.default.DisconnectMenuArg = "";
	class'GameEngine'.static.StaticSaveConfig();

	if (!Controller.bIsConsole)
	{	
		SetupBButton(StringQuit);
	}

	// TODO PARIS REMOVEME
	if (!PlayerOwner().bIsDemo)
	{
		if (EnableDebugMenu())
		{
			SetupYButton("Exit GUI");
			OnYButtonEvent = ExitGUI;
		}
	}
	else
	{
		MyComponents[0].EnableControl( false );
		MyComponents[2].EnableControl( false );
		MyComponents[3].EnableControl( false );
		MyComponents[4].EnableControl( false );
	}

	// Remove mulitplayer option in the demo
	if (Controller.bIsDemoVersion)
	{
		MyComponents[2].EnableControl( false );
		MyComponents[6].Hide();
		MyComponents[6].EnableControl( false );
	}

	// ok if we're already signed in, no need to do silent sign in :D
	if( Controller.bIsConsole )
	{
		bCheckSilentSignin = Controller.LiveFunc.IsOffLine() && !Controller.LiveFunc.IsSigningIn();
	}

	class'gbx_ProfileManager'.Static.SetupCameraView(self);

    lblVersion.SetCaption(Controller.GetVersionString());
	
	DisableSelectAButton();
}

function HandleDisconnectArgs()
{
	local string S, S1, S2;
	local int c1, c2;

	// should we launch straight to the MP menu?
	if (Controller.bIsConsole && (LParam1 != ""))
	{
		GUILog("Looking for disconnect args");
		if (RetrieveDisconnectArgs(LParam1, S))
		{
			LParam1 = "";
			
			if(Controller.bIsDemoVersion || Controller.bIsPreviewVersion)
				return;

			Controller.GetUsedControllersFromCmdLine(c1, c2);

			Controller.BindPlayerToController(0, c1);
			Controller.BindPlayerToController(1, c2);

			Controller.GetUsedProfilesFromCmdLine(S1, S2);
//			class'gbx_ProfileManager'.Static.SetProfileForController(self, 0, S1);
			class'gbx_ProfileManager'.Static.SetProfileForController(self, 1, S2);

			if (S2 == "")
				Controller.BindPlayerToController(1, -1);
			
			Controller.OpenMenu("GUI.gbx_ProfileScreenBase", "PROFILE", Caps(S));

			return;
		}
	}
	else if (LParam1 != "")
	{
		if (RetrieveDisconnectArgs(LParam1, S))
		{
			LParam1 = "";

			if(Controller.bIsDemoVersion || Controller.bIsPreviewVersion)
				return;

			if (Left(S,3) == "SK_")
			{
				Controller.BindPlayerToController(0, 0);
				Controller.OpenMenu("GUI.gbx_MenuSkirmish", Right(S,Len(S)-3));
			}
			else if (S ~= "UBICOM")
			{
                Controller.OpenMenu("GUI.gbx_MenuMP");
		        if (!class'GameService.GameService'.Static.IsOnline())
		        {
	                //Commented this, there was a problem where the fields filled only partially when comming back automatically
	                //so just stay in the multiplayer screen
	                //Controller.OpenMenu("GUI.gbx_UbiLoginAccount");
                }
		        else
		        {
			        Controller.OpenMenu("GUI.gbx_UbiWelcome");

			        if (Controller.MenuStack[Controller.MenuStack.Length-1].IsA('gbx_UbiWelcome'))
			            gbx_UbiWelcome(Controller.MenuStack[Controller.MenuStack.Length-1]).SkipMOTD();
			        
        			Controller.OpenMenu("GUI.gbx_InternetQuery");
                }
			}
			else if (S ~= "LANPLAY")
			{
                Controller.OpenMenu("GUI.gbx_MenuMP");
    			Controller.OpenMenu("GUI.gbx_BrowseMatchLanPC");
            }
        }
	}
}

function bool ScreenOnPreDraw(Canvas C)
{
	Super.ScreenOnPreDraw(C);

	HandleDisconnectArgs();
	return false;
}

function bool Work_CreatingProfile()
{
	if (class'gbx_ProfileManager'.Static.CreateNewProfile(self, CreateProfileName, true))
		class'gbx_ProfileManager'.Static.SetProfileForController(self, 0, CreateProfileName);

	CreateProfileName = "";

	return true;
}

function NewProfileDone(string currentString, bool bCancelled)
{
	local gbx_ScreenExtendedWork dlg;

	GUILog("NewProfileDone " $currentString);

	if (!bCancelled)
	{
		CreateProfileName = currentString;

		dlg = LaunchWorkDialog(Controller, class'gbx_ProfileManager'.default.StringCreatingProfile,, 1.0);
		dlg.DoWork = Work_CreatingProfile;
	}
	else
	{
		currentString = "";
		class'gbx_ProfileManager'.Static.WarnCreateProfileFailed(self, currentString, bCancelled);
	}
}

function bool CheckForCrossTitleInvite()
{
    if( bFoundCrossTitleInvite )
        return false;
    
	if (class'gbx_LiveDlgAcceptCrossTitle'.static.DoCrossTitleInvite(self))
	{
        bFoundCrossTitleInvite = true;
		return true;
	}

	return false;
}

function bool MM_CanClose(optional Bool bCancelled)
{
	return false;
}

function OnQuit()
{
	if (!Controller.bIsConsole)
	{
		Controller.OpenMenu("GUI.gbx_DlgQuitGame");
	}
}

// TODO REMOVEME
function ExitGUI()
{
	Controller.CloseAll(false);
}

function bool ScreenOnDraw(Canvas C)
{
	// rss: need to clear active mutators when user hits mainmenu!
	class'Gameplay.gbxMutatorList'.static.SetAllDeactive();

	return Super.ScreenOnDraw(C);
}

function HandleSilentSignin()
{
	local string S;

	if (bCheckSilentSignin)
	{
		if (Controller.LiveFunc.IsOffLine() && !Controller.LiveFunc.IsSigningIn())
		{
			GUILog("Beginning silent Live Logon...");
			S = ConsoleCommand("XLIVE SILENT_LOGON");
			GUILog("... LOGON_SILENT returned " $S);
		}

		bCheckSilentSignin = false;
	}
}

function bool SAB_OnXControllerEvent(byte Id, eXControllerCodes iCode)
{
	// TODO PARIS REMOVEME
	if (PlayerOwner().bIsDemo)
		return Super.SAB_OnXControllerEvent(Id, iCode);

	HandleSilentSignin();

	return Super.SAB_OnXControllerEvent(Id, iCode);
}

function MM_OnOpen()
{
	local string S;
	local gbx_ScreenTextEntry dlg;
	local GameProfile gProfile;
	local string ProfileName;

	// if we have no profiles, create our default here
	if (class'Engine.GameProfile'.Static.GetProfileCount(PlayerOwner().Level) == 0)
	{
		dlg = class'gbx_ProfileManager'.Static.PromptNewProfile(self);
		dlg.EntryFinished = NewProfileDone;
		return;
	}

	// if our current profile is damaged, display the notification and jump to the profile manager
	if (!class'gbx_DlgCorruptContent'.Static.VerifyProfile(self, class'gbx_ProfileManager'.Static.GetProfileForController(self, 0), true))
	{
		class'gbx_ProfileManager'.Static.SetProfileForController(self, 0, "");
		return;
	}
	
	// check for a x-title invite now
	if (CheckForCrossTitleInvite())
		return;

	// handle silent sign-in if we skipped it in the PRESS START screen because of a x-title invite
    if( bFoundCrossTitleInvite )
		HandleSilentSignin();

	// disable continue if we can't load the profile
	if (!class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 0))
	{
		Controller.OpenMenu("GUI.gbx_ProfileManager", "0");
		MyComponents[0].EnableControl( false );
		return;
	}
	else
	{
		if (!PlayerOwner().bIsDemo)
		{
			MyComponents[0].EnableControl( true );
		}
	}

	if (strOnOpenTarget != "")
	{
		S = strOnOpenTarget;
		strOnOpenTarget = "";

		if (!ShouldBlockMenuOpen(S, false))
		{
			Controller.OpenMenu(S);
			return;
		}
	}

	// change the caption of the "continue" button if this is a fresh game
	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PlayerOwner().Level );
	if (gProfile == None)
	{
		ProfileName = class'Engine.GameProfile'.Static.GetCurrentGameProfile(PlayerOwner().Level);
		class'Engine.GameProfile'.Static.CreateGameProfile(PlayerOwner().Level, ProfileName);
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( PlayerOwner().Level );
	}

	class'gbx_MenuStory'.static.CacheGameProfileInfo(gProfile);
	default.bCompletedTraining = (gProfile.CompletedMission(1) > 0) || gProfile.CompletedSkirmishMission();
	class'GameProfile'.Static.UnloadProfile( PlayerOwner().Level, gProfile );

	// Prevent the bCompletedTraining menu from ever showing in the demo
	if (Controller.bIsDemoVersion)
	{
		default.bCompletedTraining = true;
	}

	Controller.BindPlayerToController(0, -1);
	Controller.BindPlayerToController(1, -1);
}

function bool ShouldBlockMenuOpen(string target, bool bInitialEntry)
{
	// TODO PARIS REMOVEME
	if (PlayerOwner().bIsDemo)
		return false;

	if (target == "GUI.gbx_MenuMP")
	{
		// always reject if no player 1 profile
		if (!class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 0))
			return true;

		// reject initially for player 2
		if (bInitialEntry && Controller.bIsConsole)
			return (Controller.LiveFunc.IsControllerConnected(1) && !class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 1));
	}
	else if (target == "GUI.gbx_MenuStory")
	{
		// always reject if no player 1 profile
		if (!class'gbx_ProfileManager'.Static.ControllerProfileExists(self, 0))
			return true;
	}

	return false;
}

function OpenScreen(string menu)
{
	// prompt profiles if player 2 is connected but has no profile
	// or if player 1 has no profile
	if (ShouldBlockMenuOpen(menu, true))
	{
		strOnOpenTarget = menu;
		Controller.OpenMenu("GUI.gbx_ProfileManager");
	}
	else
	{
		Controller.OpenMenu(menu);
	}
}

function bool OnComponentActivate(int button, GUIComponent Sender)
{
	local PlayerController PC;

	switch (button)
	{
		case 0:	// Story
			OpenScreen("GUI.gbx_MenuStory"); return true; break;

		case 1:	// Skirmish
			Controller.BindPlayerToController(0, Controller.ControllerId);
			OpenScreen("GUI.gbx_MenuSkirmish"); return true; break;

		case 2:	// Multiplayer
			if (Controller.bIsConsole)
			{
				Controller.BindPlayerToController(0, Controller.ControllerId);
				Controller.OpenMenu("GUI.gbx_ProfileScreenBase", "PROFILE");
			}
			else
			{
				OpenScreen("GUI.gbx_MenuMP");
			}
			return true;

		case 3: // Options
			if(Controller.bIsConsole){ //NAC: ADDED for PC Options Menu
				return Controller.OpenMenu("GUI.gbx_MenuOptions"); break;}
			else{return Controller.OpenMenu("GUI.gbx_MenuOptionsPC"); break;}//NAC: ADDED for PC Options Menu
					

		case 4: // Profiles
			return Controller.OpenMenu("GUI.gbx_ProfileManager"); break;

		case 5:	// Extras
			return Controller.OpenMenu("GUI.gbx_MenuExtras"); break;

		case 6:	// Tutorial
				// RSC: force subtitles for languages other than English
				PC = PlayerOwner().Level.GetLocalPlayerController();

				Controller.StopMusic();
				if( PC.bDisableSubtitles && PlayerOwner().GetLanguage() ~= "int" )
					ConsoleCommand("PLAYMOVIE" @VideoFileTraining @"0 1 0 0 0 640 480");
				else
					ConsoleCommand("PLAYMOVIECAPTIONED" @VideoFileTraining @"0 1 0 0 0 640 480");
				Controller.StartMusic();

				return true;
			break;
	}

	return false;
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_MenuStory");
	C.PreloadMenu("GUI.gbx_MenuSkirmish");
	C.PreloadMenu("GUI.gbx_ProfileManager");
	C.PreloadMenu("GUI.gbx_MenuExtras");
	C.PreloadMenu("GUI.gbx_SPChooseDifficulty");

	if (C.bIsConsole)
	{
		C.PreloadMenu("GUI.gbx_DlgMenuPressStart");
		C.PreloadMenu("GUI.gbx_ProfileScreenBase");
		C.PreloadMenu("GUI.gbx_MenuOptions");
	}
	else
	{
		C.PreloadMenu("GUI.gbx_MenuMP");
		C.PreloadMenu("GUI.gbx_MenuOptionsPC");  //NAC Added PC MenuOptions
		C.PreloadMenu("GUI.gbx_DlgQuitGame");
		C.PreloadMenu("GUI.gbx_DlgOkRestart");	//NAC Added for Restart game prompt
		
	}
}

defaultproperties
{
	LayoutSpacing=0.005
	MyComponents(0)=cBlockMenuButton
	MyComponents(1)=cBlockMenuButton
	MyComponents(2)=cBlockMenuButton
	MyComponents(3)=cBlockMenuButton
	MyComponents(4)=cBlockMenuButton
	MyComponents(5)=cBlockMenuButton
	MyComponents(6)=cBlockMenuButton

	MyCaptions(0)="Story"
	MyCaptions(1)="Skirmish"
	MyCaptions(2)="Multiplayer"
	MyCaptions(3)="Options"
	MyCaptions(4)="Profiles"
	MyCaptions(5)="Extras"
	MyCaptions(6)="Tutorial"

	bAllowedAsLast=true
	bCheckSilentSignin=false

	ACaption="Select"
	BCaption=""
	VideoFileTraining="..\\media\\training.bik"

	Begin Object Class=GUILabel Name=cLblVersion
		StyleName="TextLabel"
		TextAlign=TXTA_Left
		TextAlignV=TXTA_Left
		bAcceptsInput=false
		bTabStop=false
		WinWidth=0.500000
		WinHeight=0.05000
		WinLeft=0.010000
		WinTop=0.95000
		TextColor=(R=120,G=120,B=120,A=120)
	End Object
	lblVersion=cLblVersion
}
