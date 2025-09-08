//=============================================================================
// PlayerController
//
// PlayerControllers are used by human players to control pawns.
//
// This is a built-in Unreal class and it shouldn't be modified.
// for the change in Possess().
//=============================================================================
class PlayerController extends Controller
	config(user)
	native
    nativereplication;



// Player info.
var const player Player;

// player input control
var globalconfig	bool 	bLookUpStairs;	// look up/down stairs (player)
var globalconfig	bool	bSnapToLevel;	// Snap to level eyeheight when not mouselooking
var globalconfig	bool	bAlwaysMouseLook;
var globalconfig	bool	bKeyboardLook;	// no snapping when true
var globalconfig    bool    bAutoAim;
var globalconfig	bool	bUseCrouchToggle; // Toggle crouch state, instead of holding crouch key down
var globalconfig	bool	bDontReloadAfterFire;  // Should we auto reload after firing the gun?
var globalconfig	float	CrouchHoldToStandThreshold;	//In crouch toggle, HOLDING crouch for this amount of time will cause the player to stand immediately upon crouch release
var bool					bCenterView;
//var float					CrouchHoldTime;		// Amount of time crouch key has been held down

// Player control flags
var bool		bBehindView;    // Outside-the-player view.
var bool		bFrozen;		// set when game ends or player dies to temporarily prevent player from restarting (until cleared by timer)
var bool		bInOracleCameraMP;
var bool		bPressedJump;
var	bool		bDoubleJump;
var bool		bUpdatePosition;
var bool		bIsTyping;
var bool		bFixedCamera;	// used to fix camera in position (to view animations)
var bool		bJumpStatus;	// used in net games
var	bool		bUpdating;
var globalconfig bool	bNeverSwitchOnPickup;	// if true, don't automatically switch to picked up weapon

var bool		bZooming;
var bool		bIsInLobby;
var bool		bIsInDebriefing;
var bool		bIsEndingMission;

var globalconfig bool bAlwaysLevel;
var bool		bSetTurnRot;
var bool		bCheatFlying;	// instantly stop in flying mode
var bool		bFreeCamera;	// free camera when in behindview mode (for checking out player models and animations)
var	bool		bZeroRoll;
var	bool		bCameraPositionLocked;
var	bool		bCameraRotationLocked;
var	bool		bViewBot;
var bool		UseFixedVisibility;
var bool	bBlockCloseCamera;
var bool	bValidBehindCamera;
var bool	bForcePrecache;
var bool	bClientDemo;
var const bool bAllActorsRelevant;	// used by UTTV.  DO NOT SET THIS TRUE - it has a huge impact on network performance
var bool	bShortConnectTimeOut;	// when true, reduces connect timeout to 15 seconds
var bool	bPendingDestroy;		// when true, playercontroller is being destroyed
var bool  bSkippedLastUpdate, bLastPressedJump;

var globalconfig bool bNoVoiceMessages;
var globalconfig bool bNoVoiceTaunts;
var globalconfig bool bNoAutoTaunts;
var globalconfig bool bAutoTaunt;
var globalconfig bool bNoMatureLanguage;
var globalconfig bool bDynamicNetSpeed;

var globalconfig byte AnnouncerLevel;  // 0=none, 1=no possession announcements, 2=all
var globalconfig byte AnnouncerVolume; // 1 to 4
var globalconfig float AimingHelp;
var globalconfig float MaxResponseTime;		// how long server will wait for client move update before setting position
var float WaitDelay;			// Delay time until can restart

// >>> SJP
// These guys are only set by WargamePlayerInput, and then read in WargamePlayerController. 
// I needed these values in SA view for the XBox, and the only way I could get to them was to
// expose them somewhere outside of the input class (PlayerInput), which is private.  Here they are.
var float MaxLookYawSpeed;
var float MaxLookPitchSpeed;
// <<< SJP

var input float
	aBaseX, aBaseY, aBaseZ,	aMouseX, aMouseY,
	aForward, aTurn, aStrafe, aUp, aLookUp;

// Vehicle Move Replication
var float aLastForward, aLastStrafe, aLastUp;

var input byte
	bStrafe, bSnapLevel, bLook, bFreeLook, bTurn180, bTurnToNearest, bXAxis, bYAxis;

// GBX:PAD: For other uses, trap the key buttons on an XBox control pad.
var input byte
	bAButton,
	bBButton,
	bXButton,
	bYButton,
	bRButton,
	bLButton,
	bStartButton,
	bBackButton;

struct native KeyBindingStruct  // used to store which keys are bound to which "action" commands
{
	var int		InputKey;
	var string	KeyName;
	var string	Alias;
	var string	IconText;
};

var bool bKeybindingsInitialized;
var bool bInBlockUnblockState;
var array<KeyBindingStruct> PCKeyBindings;
var array<KeyBindingStruct> XboxKeyBindings;
var array<KeyBindingStruct> XboxThumbstickBindings;

struct native ActionKeyBindStruct  // used to associate %action_ keywords with key bind "action" commands and the keyname bound to those commands
{
	var string	Keyword;
	var string	Action;
	var string	KeyName;
};

var array<ActionKeyBindStruct> ActionKeyBindings;
var array<ActionKeyBindStruct> ActionPCMoveLookBindings;
var array<ActionKeyBindStruct> ActionThumbstickBindings;

struct native ActionBindStruct
{
	var int		InputKey;
	var string	Action;
	var string	KeyName;
};

var array<ActionBindStruct> ActionBindings;  // bindings for ALL keys/buttons to Actions (multiple keys can be bound to same Action)


// actions bound to keys that you can block and/or wait for being pressed...
// NOTE: These MUST be exactly the same as in gbxScripted/Classes/TriggeredScript.uc
const KEY_ACTION_JUMP 			= 0x00000001;  // jump
const KEY_ACTION_MELEE 			= 0x00000002;  // melee attack
const KEY_ACTION_USE 			= 0x00000004;  // Use/activate
const KEY_ACTION_THROW_GRENADE	= 0x00000008;  // throw grenade
const KEY_ACTION_CYCLE_WEAPON 	= 0x00000010;  // throw grenade
const KEY_ACTION_TEAMSELECT 	= 0x00000020;  // toggle between fire and assault team
const KEY_ACTION_ORDER 			= 0x00000040;  // command mode
const KEY_ACTION_FIRE 			= 0x00000080;  // weapon fire
const KEY_ACTION_FALL_OUT 		= 0x00000100;  // issue an fall_out command
const KEY_ACTION_FALL_IN 		= 0x00000200;  // issue an fall_in command
const KEY_ACTION_FIRE_TEAM		= 0x00000400;  // select fire team
const KEY_ACTION_ASSAULT_TEAM	= 0x00000800;  // select the assault team
const KEY_ACTION_SHOW_MENU		= 0x00001000;  // show the UI menu (start button on Xbox controller)
const KEY_ACTION_SA_VIEW 		= 0x00002000;  // enter/exit situational awareness view
const KEY_ACTION_CROUCH 		= 0x00004000;  // crouch
const KEY_ACTION_ZOOM 			= 0x00008000;  // weapon zoom
const KEY_ACTION_MOVE			= 0x00010000;  // left thumbstick on Xbox, W,A,S,D keys on PC
const KEY_ACTION_LOOK			= 0x00020000;  // right thumbstick on Xbox, mouse movement on PC
const KEY_ACTION_RELOAD 		= 0x00040000;  // weapon reload
const KEY_ACTION_SA_LEFT 		= 0x00080000;  // select previous SA view item
const KEY_ACTION_SA_RIGHT 		= 0x00100000;  // select next SA view item
const KEY_ACTION_CONTINUE 		= 0x00200000;  // "continue" key (always bound to the same key/button, SPACE on PC, 'A' on Xbox)
const KEY_ACTION_CANCEL 		= 0x00400000;  // "cancel" key (always bound to the same button)
const KEY_ACTION_SA_UP			= 0x00800000;  // select SA view objective
const KEY_ACTION_SA_DOWN 		= 0x01000000;  // select SA view player

// these only apply to the Xbox controller (on the PC they do nothing)...
// NOTE: These MUST be exactly the same as in gbxScripted/Classes/TriggeredScript.uc
const KEY_BUTTON_A 						= 0x00000001;
const KEY_BUTTON_B						= 0x00000002;
const KEY_BUTTON_X						= 0x00000004;
const KEY_BUTTON_Y						= 0x00000008;
const KEY_BUTTON_BLACK					= 0x00000010;
const KEY_BUTTON_WHITE					= 0x00000020;
const KEY_BUTTON_L_TRIGGER				= 0x00000040;
const KEY_BUTTON_R_TRIGGER				= 0x00000080;
const KEY_BUTTON_DPAD_UP				= 0x00000100;
const KEY_BUTTON_DPAD_DOWN				= 0x00000200;
const KEY_BUTTON_DPAD_LEFT				= 0x00000400;
const KEY_BUTTON_DPAD_RIGHT				= 0x00000800;
const KEY_BUTTON_START					= 0x00001000;
const KEY_BUTTON_BACK					= 0x00002000;
const KEY_BUTTON_L_STICK_PRESS			= 0x00004000;
const KEY_BUTTON_R_STICK_PRESS			= 0x00008000;
const KEY_BUTTON_L_STICK_LEFT_RIGHT		= 0x00010000;
const KEY_BUTTON_L_STICK_FORWARD_BACK	= 0x00020000;
const KEY_BUTTON_R_STICK_LEFT_RIGHT		= 0x00040000;
const KEY_BUTTON_R_STICK_FORWARD_BACK	= 0x00080000;


// PC keys that can be blocked by script code (Xbox buttons are IK_Joy1 thru IK_Joy16)
var BYTE	BlockedKeys[256];
var int		PreviousBlockedActionKeyMask;
var int		PreviousBlockedButtonMask;
// key Action name that matches PlayerController ActionKeyBindings (same order as KEY_ACTION_ bitmask above)
var string	KeyActionArray[25];
// intercepts PC keys that have been pressed (sets to 'true' once the key has been pressed) (Xbox uses IK_Joy1 thru IK_Joy16)
var BYTE InterceptedKeys[256];
var float InterceptedKeyHoldTime[256];  // how long this key needs to be held down before being "intercepted"
var float InterceptedKeyHeldTime[256];  // how long this key has been held down since it was first pressed
var bool bWaitingForAnyKeyPress;
var bool bAnyKeyPressed;
	
var EDoubleClickDir DoubleClickDir;		// direction of movement key double click (for special moves)

// Camera info.
var int ShowFlags;
var int ShowFlags2;			// GBX:jlb - added for more "show" flags
var int Misc1,Misc2;
var int RendMap;
var float OrthoZoom;     // Orthogonal/map view zoom factor.
var const actor ViewTarget;
var const Controller RealViewTarget;
var PlayerController DemoViewer;
var float CameraDist;		// multiplier for behindview camera dist
var range CameraDistRange;
var vector OldCameraLoc;		// used in behindview calculations
var rotator OldCameraRot;

var float DesiredFOV;
var globalconfig float DefaultFOV;
var float		ZoomLevel;
var float		FOVRate;

// Fixed visibility.
var vector	FixedLocation;
var rotator	FixedRotation;
var matrix	RenderWorldToCamera;

// Screen flashes
var vector FlashScale, FlashFog;
var float DesiredFlashScale, ConstantGlowScale, InstantFlash;
var vector DesiredFlashFog, ConstantGlowFog, InstantFog;

// Distance fog fading.
var color	LastDistanceFogColor;
var float	LastDistanceFogStart;
var float	LastDistanceFogEnd;
var float	CurrentDistanceFogEnd;
var float	TimeSinceLastFogChange;
var int		LastZone;

// Remote Pawn ViewTargets
var rotator		TargetViewRotation;
var rotator     BlendedTargetViewRotation;
var float		TargetEyeHeight;
var vector		TargetWeaponViewOffset;

var HUD	myHUD;	// heads up display info

// HUD Effect
const MAX_HUD_EFFECTS = 3;
var HudEffect myHudEffects[ MAX_HUD_EFFECTS ];	// a stack of effects that render to the HUD: dirt, mud, etc.
var int BloodEffectIndex; // Index of the blood effect within myHudEffects
var int DirtEffectIndex; // Index of the dirt effect within myHudEffects
var int RainEffectIndex; // Index of the rain effect within myHudEffects

var float LastPlaySound;
var float LastPlaySpeech;

// Music info.
var string				Song;
var EMusicTransition	Transition;

// Move buffering for network games.  Clients save their un-acknowledged moves in order to replay them
// when they get position updates from the server.
var SavedMove SavedMoves;	// buffered moves pending position updates
var SavedMove FreeMoves;	// freed moves, available for buffering
var SavedMove PendingMove;
var float CurrentTimeStamp,LastUpdateTime,ServerTimeStamp,TimeMargin, ClientUpdateTime;
var globalconfig float MaxTimeMargin;
var Weapon OldClientWeapon;
var int WeaponUpdate;

// Progess Indicator - used by the engine to provide status messages (HUD is responsible for displaying these).
var string	ProgressMessage[4];
var color	ProgressColor[4];
var float	ProgressTimeOut;

// Localized strings
var localized string QuickSaveString;
var localized string NoPauseMessage;
var localized string ViewingFrom;
var localized string OwnCamera;

// ReplicationInfo
var GameReplicationInfo GameReplicationInfo;

// Stats Logging
var globalconfig string StatsUsername;
var globalconfig string StatsPassword;

var class<LocalMessage> LocalMessageClass;

// view shaking (affects roll, and offsets camera position)
var float	MaxShakeRoll; // max magnitude to roll camera
var vector	MaxShakeOffset; // max magnitude to offset camera position
var float	ShakeRollRate;	// rate to change roll
var vector	ShakeOffsetRate;
var vector	ShakeOffset; //current magnitude to offset camera from shake
var float	ShakeRollTime; // how long to roll.  if value is < 1.0, then MaxShakeOffset gets damped by this, else if > 1 then its the number of times to repeat undamped
var vector	ShakeOffsetTime;

var Pawn		TurnTarget;
var int			EnemyTurnSpeed;
var int			GroundPitch;
var rotator		TurnRot180;

var vector OldFloor;		// used by PlayerSpider mode - floor for which old rotation was based;

// Components ( inner classes )
var private transient CheatManager    CheatManager;   // Object within playercontroller that manages "cheat" commands
var class<CheatManager>		CheatClass;		// class of my CheatManager
var class<Actor> DebugManagerClass;
var string DebugManagerClassname;
var Actor MyDebugManager;
var private transient PlayerInput	PlayerInput;	// Object within playercontroller that manages player input.
var config class<PlayerInput>       InputClass;     // class of my PlayerInput
var const vector FailedPathStart;

// Demo recording view rotation
var int DemoViewPitch;
var int DemoViewYaw;

var Security PlayerSecurity;	// Used for Cheat Protection
var float ForcePrecacheTime;

var float LastPingUpdate;
var float ExactPing;
var float OldPing;
var float SpectateSpeed;
var globalconfig float DynamicPingThreshold;
var float NextSpeedChange;
var int ClientCap;

var float   VehicleCheckRadius;         // Radius that is checked for nearby vehicles when pressing use

// jij ---
var globalconfig int VoiceMask;
var int VoiceChannel;
var bool ListenToVoiceOnSpeaker; //SDJ 06/15/2004: Bringing voice chat in line with current TRC.
var globalconfig int OnlineStatus;
// --- jij

var globalconfig bool bEnableForceFeedback;  // turns on/off ALL forcefeedback (rumble)
var globalconfig bool bEnablePickupForceFeedback;
var globalconfig bool bEnableWeaponForceFeedback;
var globalconfig bool bEnableDamageForceFeedback;
var globalconfig bool bEnableGUIForceFeedback;
var bool bForceFeedbackSupported;  // true if a device is detected

// gam --- Xbox Live stuff
var String xuid;
var String Gamertag;
var bool bIsGuest;
var bool bHasVoice;
var globalconfig int Skill;

var bool bWasInvited; // If joined current game as a result of a game invite.
var int NetSplitID; // sjs - to map replicated playercontrollers to their correct controller ports

//SDJ 04/13/2004: From UC.
var int NumFriendRequests;
var int NumGameInvites;
// for drawing the live icons where appropriate:
var int LastNumFriendRequests;
var int LastNumGameInvites;
var float FriendRequestTimeout;
var float GameInviteTimeout;
//End SDJ------------------

// PSV: 6/2/2004 Moved here from gbxPlayerController
var bool bLockedMovement;	

var globalconfig bool			bDisableSubtitles;
var globalconfig bool			bDisableHints;
var globalconfig bool			bDisableTraining;
var globalconfig int			iAudioMode;	// PSV: 4/1/2005 Added to toggle audio setting (safe mode, 3d, eax, etc)
var globalconfig bool			bSystemDriver; // PSV: 4/4/2005 Added a couple more audio options
var globalconfig bool			bReverseStereo; // PSV: 4/4/2005 Added a couple more audio options
var globalconfig bool			bStreamingAudio; // PSV: 8/6/2005 Added option to enable/disable streaming audio
var globalconfig byte			iCrossHairIndex;
var globalconfig byte			iScreenBrightness;
var globalconfig byte			iScreenGamma;	//NAC: Added to tweak Gamma settings on PC
var globalconfig byte			iScreenContrast; //NAC: Added to tweak Contrast settings on PC
var globalconfig bool			bLowDetailTextures; //NAC: Added to toggle DetailTexture settings on PC
var globalconfig bool			bUseCube;		//NAC: Added to toggle use of cubemap render target
var globalconfig float			fGrassDetail;	//NAC: Added to tweak grass detail
var globalconfig byte			iAFiltering;	//NAC: Added to tweak Anisotropic Filtering Values
var globalconfig bool			bUseVsync;		//NAC: Added to toggle use of Vsync
var globalconfig byte			iMasterVolume;
var globalconfig byte			iMusicVolume;
var globalconfig byte			iCrossHairZoomed;
var globalconfig bool			bShowFullServers;
var globalconfig bool			bShowEmptyServers;

var transient string ProfileName;

// TODO PARIS REMOVEME
var globalconfig bool bIsDemo;

// --- gam

///// -> GEARBOX: SJP - Types used to control aim assistance
enum AimAssistStyle
{
	LeadTarget,
	StickToTarget,
	NoAssist,
};

struct native AimAssistParameters
{
	// Input variables
	var class<Pawn>		TargetBaseClass;		// Pawn class to start searching in.
	var float			SearchRadius;			// Maximum search radius for targets
	var float			AimAlignmentThreshold;	// Maximum distance from player's aim vector to Pawn considered to be a target
	var AimAssistStyle	AimStyle;				// Indicates which type of aim adjustment should be used
	var float			AimAdjustSpeed;			// A multiplier that effects the speed at which aim is adjusted based on the AimToTargetVector. Used by all AimAssistStyle's
	var float			LeadTargetRate;			// Speed at which to change view to lead target
	var float			LeadTargetRange;		// Target leading strength is attenuated over this distance
	var float			LeadTargetMaxAngle;		// Target leading strength is attenuated between your aimed angle and this angle

	// Output variables
	var Pawn			FoundTarget;			// The target, if any, that was found
	var vector			AimToTargetVector;		// A vector that represents the shortest distance from the player's aim vector to the target.  Z axis will have the actual distance.
	var float			AimToTargetAngle;		// Angle of aim relative to target
	var float			DistanceToTarget;		// Distance from player to target
	var Rotator			TargetAngularVelocity;	// Yaw & Pitch to indicate the relative angular velocity of the target, for LeadTarget style.
};

var AimAssistParameters AimAssistParams;
/////////// <- GEARBOX:SJP

var SceneManager	m_MatineeScript;

var const PlayerController	nextPlayerController; // chained Player Controller list

//DHW + --
const ZoomedShakeScalar = 0.01;
//DHW -

replication
{
	reliable if ( Role<ROLE_Authority)
		ServerThrowSwitch;


	// Things the server should send to the client.
	reliable if( bNetDirty && bNetOwner && Role==ROLE_Authority )
        GameReplicationInfo, NetSplitID;
	unreliable if ( bNetOwner && Role==ROLE_Authority && (ViewTarget != Pawn) && (Pawn(ViewTarget) != None) )
		TargetViewRotation, TargetEyeHeight, TargetWeaponViewOffset;
	reliable if( bDemoRecording && Role==ROLE_Authority )
		DemoViewPitch, DemoViewYaw;

	// Functions server can call.
	reliable if( Role==ROLE_Authority )
		ClientSetHUD,ClientReliablePlaySound, FOV, StartZoom,
		ToggleZoom, StopZoom, EndZoom, ClientSetMusic, ClientRestart,
		ClientAdjustGlow,
		ClientSetBehindView, ClientSetFixedCamera, ClearProgressMessages,
        SetProgressMessage, SetProgressTime,
		GivePawn, ClientGotoState,
		ClientChangeVoiceChatter,
		ClientLeaveVoiceChat,
        ClientChangeChannel,
		ClientValidate,
        ClientSetViewTarget, ClientCapBandwidth,
		ClientOpenMenu, ClientCloseMenu, ClientNetworkMessage, ClientTriggerEvent, ClientMatchStarting,
		ClientLateJoinToDebrefing, ClientFadePlayerScreen;

	reliable if ( (Role == ROLE_Authority) && (!bDemoRecording || (bClientDemoRecording && bClientDemoNetFunc)) )
		ClientMessage, TeamMessage, ReceiveLocalizedMessage, ReceiveObjectiveUpdate;
	unreliable if( Role==ROLE_Authority && !bDemoRecording )
        ClientPlaySound,ClientPlaySoundForPawn,PlayAnnouncement;
	reliable if( Role==ROLE_Authority && !bDemoRecording )
        ClientTravel;
	unreliable if( Role==ROLE_Authority )
        SetFOVAngle, ClientShake, ClientFlash,
		ClientAdjustPosition, ShortClientAdjustPosition, VeryShortClientAdjustPosition, LongClientAdjustPosition;
	unreliable if( (!bDemoRecording || bClientDemoRecording && bClientDemoNetFunc) && Role==ROLE_Authority )
		ClientHearSound;
    // jdf ---
    unreliable if( Role==ROLE_Authority && bForceFeedbackSupported )
        ServerPlayForceFeedback, ServerStopForceFeedback;
    // --- jdf
    reliable if( bClientDemoRecording && ROLE==ROLE_Authority )
		DemoClientSetHUD;

	// Functions client can call.
	unreliable if( Role<ROLE_Authority )
		ServerMoveFrequent, ServerMoveNoDelta,
		ServerUpdatePing, ShortServerMove, ServerMove,
		RocketServerMove, ServerSay, ServerTeamSay, ServerSetHandedness,
		ServerViewNextPlayer, ServerViewPreviousPlayer, ServerViewSelf,ServerUse, ServerDrive, ServerToggleBehindView,
		ServerServer;

	// from UT2k4 2004-10-03 JWS
	reliable if( Role<ROLE_Authority )
		ServerShortTimeout;

	reliable if( Role<ROLE_Authority )
        Speech, Pause, SetPause,Mutate,
		PrevItem, ActivateItem, ServerReStartGame, AskForPawn,
		ChangeName, ChangeTeam, Suicide,
        ServerThrowWeapon, BehindView, Typing,
		ServerChangeChannel, // jij
		ServerSetVoiceBan, ServerSetHasCommunicator,
		ServerValidationResponse, ServerVerifyViewTarget, ServerSpectateSpeed, ServerSetClientDemo;

    // jdf ---
    reliable if( Role<ROLE_Authority )
        UpdateForceFeedbackProperties, UpdateSwitchWeaponOnPickup;
    reliable if( Role==ROLE_Authority )
		RequestForceFeedbackProperties;
    reliable if( bNetDirty && bNetOwner && Role==ROLE_Authority )
        bForceFeedbackSupported, bEnableForceFeedback, bEnableWeaponForceFeedback,
        bEnablePickupForceFeedback, bEnableDamageForceFeedback,
        bEnableGUIForceFeedback;
    // --- jdf
}

native final function SetNetSpeed(int NewSpeed);
native final function string GetPlayerNetworkAddress();
native final function string GetServerNetworkAddress();
native function string ConsoleCommand( string Command );
native final function LevelInfo GetEntryLevel();
native(544) final function ResetKeyboard();
native final function SetViewTarget(Actor NewViewTarget);
native event ClientTravel( string URL, ETravelType TravelType, bool bItems );
native(546) final function UpdateURL(string NewOption, string NewValue, bool bSaveDefault);
native final function string GetDefaultURL(string Option);
// Execute a console command in the context of this player, then forward to Actor.ConsoleCommand.
native function CopyToClipboard( string Text );
native function string PasteFromClipboard();

// Validation.
private native event ClientValidate(string C);
private native event ServerValidationResponse(string R);

/* FindStairRotation()
returns an integer to use as a pitch to orient player view along current ground (flat, up, or down)
*/
native(524) final function int FindStairRotation(float DeltaTime);

native function bool IsSharingScreen(); // gam

native event ClientHearSound (
	actor Actor,
	int Id,
	sound S,
	vector SoundLocation,
	vector Parameters,
	bool Attenuate,
	bool bLipSync,
	int SoundHandle,
	name BoneForLocation
);

native simulated function AddPlayerController();
native simulated function RemovePlayerController();

native final function BlockActionKeys( int blockedkeymask );
native final function UnblockActionKeys( int blockedkeymask );
native final function BlockXboxButtons( int blockedbuttonmask );
native final function UnblockXboxButtons( int blockedbuttonmask );


simulated event PreBeginPlay()
{
	AddPlayerController();
	Super.PreBeginPlay();
}

event PostBeginPlay()
{
	local int i;

	Super.PostBeginPlay();
	SpawnDefaultHUD();
	if (Level.LevelEnterText != "" )
		ClientMessage(Level.LevelEnterText);

	DesiredFOV = DefaultFOV;
	SetViewTarget(self);  // MUST have a view target!
	if ( Level.NetMode == NM_Standalone )
		AddCheats();

    bForcePrecache = (Role < ROLE_Authority);
    ForcePrecacheTime = Level.TimeSeconds + 2;

	for (i=0; i < 256; i++)
	{
		BlockedKeys[i] = 0;
		InterceptedKeys[i] = 0;
	}
}

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();

	// Setup HUD effects
	myHudEffects[ BloodEffectIndex ] = new( Level.Outer ) class'HudEffectBlood';

	if( myHudEffects[ BloodEffectIndex ] != None )
	{
		myHudEffects[ BloodEffectIndex ].Owner = self;
		myHudEffects[ BloodEffectIndex ].Initialize();
	}

	myHudEffects[ DirtEffectIndex ] = new( Level.Outer ) class'HudEffectDirt';

	if( myHudEffects[ DirtEffectIndex ] != None )
	{
		myHudEffects[ DirtEffectIndex ].Owner = self;
		myHudEffects[ DirtEffectIndex ].Initialize();
	}

	myHudEffects[ RainEffectIndex ] = new( Level.Outer ) class'HudEffectRain';

	if( myHudEffects[ RainEffectIndex ] != None )
	{
		myHudEffects[ RainEffectIndex ].Owner = self;
		myHudEffects[ RainEffectIndex ].Initialize();
	}
}

// from UT2k4 2004-10-03 JWS
function ServerShortTimeout()
{
	local Actor A;

	bShortConnectTimeOut = true;
    TimeMargin = -0.1;

	// quick update of pickups and gameobjectives since this player is now relevant
	if ( Level.Game.NumPlayers < 8 )
	{
		ForEach AllActors(class'Actor', A)
			if ( (A.NetUpdateFrequency < 1) && !A.bOnlyRelevantToOwner )
				A.NetUpdateTime = FMin(A.NetUpdateTime, Level.TimeSeconds + 0.2 * FRand());
	}
	else
	{
		ForEach AllActors(class'Actor', A)
			if ( (A.NetUpdateFrequency < 1) && !A.bOnlyRelevantToOwner )
				A.NetUpdateTime = FMin(A.NetUpdateTime, Level.TimeSeconds + 0.5 * FRand());
	}
}

exec function SetSpectateSpeed(Float F)
{
	SpectateSpeed = F;
	ServerSpectateSpeed(F);
}

function ServerSpectateSpeed(Float F)
{
	SpectateSpeed = F;
}

function ServerGivePawn()
{
	GivePawn(Pawn);
}

function ClientCapBandwidth(int Cap)
{
	ClientCap = Cap;
	if ( (Player != None) && (Player.CurrentNetSpeed > Cap) )
		SetNetSpeed(Cap);
}

function PendingStasis()
{
	bStasis = true;
	Pawn = None;
	GotoState('Scripting');
}

function AddCheats()
{
	// Assuming that this never gets called for NM_Client
	if (!Level.Game.bCheatsEnabled || Level.NetMode != NM_Standalone)
		return;

	if ( CheatManager == None && CheatClass != None )
		CheatManager = new( Self ) CheatClass;	// GBX:naj - modified 3/22/04 - was new(None)
    
	if ( DebugManagerClass == None && DebugManagerClassname != "" )
	{
        DebugManagerClass = class<Actor>(DynamicLoadObject(DebugManagerClassname, class'Class'));
		MyDebugManager = spawn(DebugManagerClass, self);
		MyDebugManager.Trigger(self, Pawn);  // call to initialize debug manager MyPlayerController
	}
}

function MatchStarting()
{
	AddCheats();

	ClientMatchStarting();
}

function ClientMatchStarting()
{
// stub for derived classes
}

event ClientSetViewTarget( Actor a )
{
	if ( A == None )
		ServerVerifyViewTarget();
    SetViewTarget( a );
}

function ServerVerifyViewTarget()
{
	if ( ViewTarget == self )
		return;

	ClientSetViewTarget(ViewTarget);
}

/* SpawnDefaultHUD()
Spawn a HUD (make sure that PlayerController always has valid HUD, even if \
ClientSetHUD() hasn't been called\
*/
function SpawnDefaultHUD()
{
	myHUD = spawn(class'HUD',self);
}

/* Reset()
reset actor to initial state - used when restarting level without reloading.
*/
function Reset()
{
	local vehicle DrivenVehicle;

    DrivenVehicle = Vehicle(Pawn);
	if( DrivenVehicle != None )
		DrivenVehicle.KDriverLeave(true); // Force the driver out of the car

	if (Pawn != None)
		PawnDied(Pawn);
	Super.Reset();
	SetViewTarget(self);
	bBehindView = false;
	WaitDelay = Level.TimeSeconds + 2;
    FixFOV();
    if ( !PlayerReplicationInfo.bOnlySpectator )
		GotoState('PlayerWaiting');
}

function UpdateSwitchWeaponOnPickup( bool bSwitch ) // RPC from client
{
    bNeverSwitchOnPickup = bSwitch;
}

// jdf ---
function UpdateForceFeedbackProperties( bool bSupported, bool bEnableWeapon, bool bEnablePickup, bool bEnableDamage, bool bEnableGUI )
{
    bForceFeedbackSupported = bSupported && (bEnableWeapon || bEnablePickup || bEnableDamage || bEnableGUI);
    bEnableWeaponForceFeedback = bEnableWeapon;
    bEnablePickupForceFeedback = bEnablePickup;
    bEnableDamageForceFeedback = bEnableDamage;
    bEnableGUIForceFeedback = bEnableGUI;
}
// --- jdf

// jdf ---
simulated function RequestForceFeedbackProperties()
{
	if (Level.NetMode != NM_DedicatedServer)
    {
        // sjs - here I update other prefs on the server... wah
        log("Sending Force/switch/taunt settings to server.");
	    bForceFeedbackSupported = ForceFeedbackSupported();
    }
}
// --- jdf

function CleanOutSavedMoves()
{
    local SavedMove Next;

	// clean out saved moves
	while ( SavedMoves != None )
	{
		Next = SavedMoves.NextMove;
		SavedMoves.Destroy();
		SavedMoves = Next;
	}
	if ( PendingMove != None )
	{
		PendingMove.Destroy();
		PendingMove = None;
	}
}

/* InitInputSystem()
Spawn the appropriate class of PlayerInput
Only called for playercontrollers that belong to local players
*/
event InitInputSystem()
{
	PlayerInput = new( Self ) InputClass;
}

/* ClientGotoState()
server uses this to force client into NewState
*/
function ClientGotoState(name NewState, name NewLabel)
{
	GotoState(NewState,NewLabel);
}

function AskForPawn()
{
	if ( IsInState('GameEnded') )
		ClientGotoState('GameEnded', 'Begin');
	else if ( Pawn != None )
		GivePawn(Pawn);
	else
	{
		bFrozen = false;
		ServerRestartPlayer();
	}
}

function GivePawn(Pawn NewPawn)
{
	if ( NewPawn == None )
		return;
	Pawn = NewPawn;
	NewPawn.Controller = self;
	ClientRestart(Pawn);
}

/* GetFacingDirection()
returns direction faced relative to movement dir
0 = forward
16384 = right
32768 = back
49152 = left
*/
function int GetFacingDirection()
{
	local vector X,Y,Z, Dir;

	GetAxes(Pawn.Rotation, X,Y,Z);
	Dir = Normal(Pawn.Acceleration);
	if ( Y Dot Dir > 0 )
		return ( 49152 + 16384 * (X Dot Dir) );
	else
		return ( 16384 - 16384 * (X Dot Dir) );
}

// Possess a Pawn
function Possess(Pawn aPawn)
{
    if ( PlayerReplicationInfo.bOnlySpectator )
		return;

	SetRotation(aPawn.Rotation);
	aPawn.PossessedBy(self);
	Pawn = aPawn;
	Pawn.bStasis = false;
    CleanOutSavedMoves();  // don't replay moves previous to possession
	PlayerReplicationInfo.bIsFemale = Pawn.bIsFemale;
	ServerSetHandedness(Handedness);
	Restart();
}

// unpossessed a Pawn (not because Pawn was killed)
function UnPossess()
{
	if ( Pawn != None )
	{
		SetLocation(Pawn.Location);
		Pawn.RemoteRole = ROLE_SimulatedProxy;
		Pawn.UnPossessed();
		CleanOutSavedMoves();  // don't replay moves previous to unpossession
		if ( Viewtarget == Pawn )
			SetViewTarget(self);
	}
	Pawn = None;
	if (Level.NetMode == NM_Standalone)
	{
		GotoState('');
	}
	else
	{
		GotoState('Spectating');
	}
}

function ViewNextBot()
{
	if ( CheatManager != None )
		CheatManager.ViewBot();
}

// unpossessed a Pawn (because Pawn was killed)
function PawnDied(Pawn P)
{
	if ( P != Pawn )
		return;
	EndZoom();
	if ( Pawn != None )
		Pawn.RemoteRole = ROLE_SimulatedProxy;
	if ( ViewTarget == Pawn )
		bBehindView = true;

    ServerStopForceFeedback();  // jdf

    Super.PawnDied(P);
}

function ClientSetHUD(class<HUD> newHUDType, class<Scoreboard> newScoringType)
{
	local HUD NewHUD;

	if ( (myHUD == None) || ((newHUDType != None) && (newHUDType != myHUD.Class)) )
	{
		NewHUD = spawn(newHUDType, self);
		if ( NewHUD != None )
		{
			if ( myHUD != None )
				myHUD.Destroy();
			myHUD = NewHUD;
		}
	}
	if ( (myHUD != None) && (newScoringType != None) )
		MyHUD.SpawnScoreBoard(newScoringType);
}

// jdf ---
// Server ignores this call, client plays effect
simulated function ClientPlayForceFeedback( String EffectName )
{
	if (!bEnableForceFeedback)
		return;

    if (bForceFeedbackSupported && Viewport(Player) != None)
        PlayFeedbackEffect( EffectName );
}

simulated function ClientStopForceFeedback( optional String EffectName )
{
	if (!bEnableForceFeedback)
		return;

    if (bForceFeedbackSupported && Viewport(Player) != None)
    {
		if (EffectName != "")
			StopFeedbackEffect( EffectName );
		else
			StopFeedbackEffect();
	}
}

// Server RPCs client, client plays effect
function ServerPlayForceFeedback( String EffectName )
{
	if (!bEnableForceFeedback)
		return;

    if (bForceFeedbackSupported && Viewport(Player) != None)
	    PlayFeedbackEffect( EffectName );
}

function ServerStopForceFeedback( optional String EffectName )
{
	if (!bEnableForceFeedback)
		return;

    if (bForceFeedbackSupported && Viewport(Player) != None)
    {
		if (EffectName != "")
			StopFeedbackEffect( EffectName );
		else
			StopFeedbackEffect();
	}
}
// --- jdf

function HandlePickup(Pickup pick, optional int Amount)
{
    // jdf ---
    if( bEnablePickupForceFeedback )
        ServerPlayForceFeedback( pick.PickupForce );
    // --- jdf

	if (pick.bDisplayPickupMessage)
	{
		ReceiveLocalizedMessage( pick.MessageClass, Amount, None, None, pick.Class );
	}
}

final function float UpdateFlashComponent(float current, float Step, float goal)
{
	if ( goal > current )
		return FMin(current + Step, goal);
	else
		return FMax(current - Step, goal);
}

function ViewFlash(float DeltaTime)
{
    local vector goalFog;
    local float goalscale, delta, Step;

    delta = FMin(0.1, DeltaTime);
    goalScale = 1; // + ConstantGlowScale;
    goalFog = vect(0,0,0); // ConstantGlowFog;

    if ( Pawn != None )
    {
        goalScale += Pawn.HeadVolume.ViewFlash.X;
        goalFog += Pawn.HeadVolume.ViewFog;
    }
	Step = 0.6 * delta;
	FlashScale.X = UpdateFlashComponent(FlashScale.X,step,goalScale);
    FlashScale = FlashScale.X * vect(1,1,1);

	FlashFog.X = UpdateFlashComponent(FlashFog.X,step,goalFog.X);
	FlashFog.Y = UpdateFlashComponent(FlashFog.Y,step,goalFog.Y);
	FlashFog.Z = UpdateFlashComponent(FlashFog.Z,step,goalFog.Z);
}

simulated event ReceiveLocalizedMessage( class<LocalMessage> Message, optional int Switch, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo RelatedPRI_2, optional Object OptionalObject )
{
	Message.Static.ClientReceive( Self, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject );
	if ( Message.default.bIsConsoleMessage && (Player != None) && (Player.Console != None) )
		Player.Console.Message(Message.Static.GetString(Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject),0 );
}

simulated event ReceiveObjectiveUpdate( class<Info> Objective, Name szObjectiveTag, EObjectiveComplete nStatus, int nObjectiveIdx, bool bDisplayMessage, float flLifeTime, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo RelatedPRI_2 )
{
	Objective.Static.ClientReceiveObjective( self, szObjectiveTag, nStatus, nObjectiveIdx, bDisplayMessage, flLifeTime, RelatedPRI_1, RelatedPRI_2 );
}

event ClientMessage( coerce string S, optional Name Type )
{
	if (Type == '')
		Type = 'Event';

	TeamMessage(PlayerReplicationInfo, S, Type);
}

event TeamMessage( PlayerReplicationInfo PRI, coerce string S, name Type  )
{
	if ( myHUD != None )
	myHUD.Message( PRI, S, Type );

    if ( ((Type == 'Say') || (Type == 'TeamSay')) && (PRI != None) )
	{
		// Don't munge the name into the message yet, so that the GUI can do as it sees fit
		GetGUIController().ChatMessageReceived(PRI, S);

		S = PRI.PlayerName$": "$S;
	}

    Player.Console.Message( S, 6.0 );
}

simulated function PlayBeepSound();

simulated function PlayAnnouncement(sound ASound, byte AnnouncementLevel, optional bool bForce)
{
	local float Atten;

	if ( AnnouncementLevel > AnnouncerLevel )
		return;
	if ( !bForce && (Level.TimeSeconds - LastPlaySound < 1) )
		return;
	LastPlaySound = Level.TimeSeconds;	// so voice messages won't overlap
	LastPlaySpeech = Level.TimeSeconds;	// don't want chatter to overlap announcements

	Atten = FClamp(0.1 + float(AnnouncerVolume)*0.225,0.2,1.0);
	ClientPlaySound(ASound,true,Atten,SLOT_Talk);
}

function bool AllowVoiceMessage(name MessageType)
{
	if ( Level.NetMode == NM_Standalone )
		return true;

	if ( Level.TimeSeconds - OldMessageTime < 3 )
	{
		if ( (MessageType == 'TAUNT') || (MessageType == 'AUTOTAUNT') )
			return false;
		if ( Level.TimeSeconds - OldMessageTime < 1 )
			return false;
	}
	if ( Level.TimeSeconds - OldMessageTime < 6 )
		OldMessageTime = Level.TimeSeconds + 3;
	else
		OldMessageTime = Level.TimeSeconds;
	return true;
}

//Play a sound client side (so only client will hear it
simulated function ClientPlaySound(sound ASound, optional bool bVolumeControl, optional float inAtten, optional ESoundSlot slot )
{
    local float atten;

    atten = 0.9;
    if( bVolumeControl )
        atten = FClamp(inAtten,0,1);

	if ( ViewTarget != None )
		ViewTarget.PlaySound(ASound, slot, atten,,,,false);
}

simulated function ClientReliablePlaySound(sound ASound, optional bool bVolumeControl )
{
	ClientPlaySound(ASound, bVolumeControl);
}

simulated function int ClientPlaySoundForPawn(
	Pawn				Pawn,
	sound				Sound,
	optional ESoundSlot Slot,
	optional float		Volume,
	optional bool		bNoOverride,
	optional float		Radius,
	optional float		Pitch,
	optional bool		Attenuate,
	optional bool		bLipSync
)
{
	if (Pawn != None)
	{
		return Pawn.PlaySound(Sound, Slot, Volume, bNoOverride, Radius, Pitch, Attenuate, bLipSync);
	}
}

simulated event Destroyed()
{
	local SavedMove Next;
    local Vehicle DrivenVehicle;
	local Pawn Driver;

	// cheatmanager, adminmanager, and playerinput cleaned up in C++ PostScriptDestroyed()

    ClientStopForceFeedback();  // jdf

	if ( Pawn != None )
	{
		// If its a vehicle, just destroy the driver, otherwise do the normal.
        DrivenVehicle = Vehicle(Pawn);
		if( DrivenVehicle != None )
		{
			Driver = DrivenVehicle.Driver;
			DrivenVehicle.KDriverLeave(true); // Force the driver out of the car
			if ( Driver != None )
			{
				Driver.Health = 0;
				Driver.Died( self, class'Suicided', Driver.Location );
			}
		}
		else
		{
			Pawn.Health = 0;
			Pawn.Died( self, class'Suicided', Pawn.Location );
        }
	}

	myHud.Destroy();

	while ( FreeMoves != None )
	{
		Next = FreeMoves.NextMove;
		FreeMoves.Destroy();
		FreeMoves = Next;
	}
	while ( SavedMoves != None )
	{
		Next = SavedMoves.NextMove;
		SavedMoves.Destroy();
		SavedMoves = Next;
	}

    if( PlayerSecurity != None )
    {
        PlayerSecurity.Destroy();
        PlayerSecurity = None;
    }

	RemovePlayerController();
	
    Super.Destroyed();
}

function ClientSetMusic( string NewSong, EMusicTransition NewTransition )
{
    if( IsSharingScreen() || ( Player.SplitIndex != 0 ) )
        return;

	StopAllMusic( 0.0 );
	PlayMusic( NewSong, 3.0 );
	Song        = NewSong;
	Transition  = NewTransition;
}

// ------------------------------------------------------------------------
// Zooming/FOV change functions

function ToggleZoom()
{
	if ( IsZoomed() )
		EndZoom();
	else
		StartZoom();
}

function StartZoom()
{
	ZoomLevel = 0.0;
	bZooming = true;
}

function StopZoom()
{
	bZooming = false;
}

function EndZoom()
{
	bZooming = false;
	DesiredFOV = DefaultFOV;
}

event bool IsZoomed()
{
	return DesiredFOV < DefaultFOV;
}

// GBX:PAD: I'm putting this here so that some player operations (e.g. command ring mode) can disable the crosshair.
simulated function bool DisableCrosshair()
{
	return false;
}

function FixFOV()
{
	FOVAngle = Default.DefaultFOV;
	DesiredFOV = Default.DefaultFOV;
	DefaultFOV = Default.DefaultFOV;
}

function SetFOV(float NewFOV)
{
	DesiredFOV = NewFOV;
	FOVAngle = NewFOV;
}

function ResetFOV()
{
	DesiredFOV = DefaultFOV;
	FOVAngle = DefaultFOV;
}

exec function FOV(float F)
{
	if( (F >= 80.0) || (Level.Netmode==NM_Standalone) )
	{
		DefaultFOV = FClamp(F, 1, 170);
		DesiredFOV = DefaultFOV;
		SaveConfig();
	}
}

exec function Mutate(string MutateString)
{
	if( Level.NetMode == NM_Client )
		return;
	Level.Game.BaseMutator.Mutate(MutateString, Self);
}

exec function SetSensitivity(float F)
{
	PlayerInput.UpdateSensitivity(F);
}

exec function SetMouseSmoothing( int Mode )
{
    PlayerInput.UpdateSmoothing( Mode );
}

exec function SetMouseAccel(float F)
{
	PlayerInput.UpdateAccel(F);
}

exec function ForceReload()
{
	if ( (Pawn != None) && (Pawn.Weapon != None) )
	{
		Pawn.Weapon.ForceReload();
	}
}

// ------------------------------------------------------------------------
// Messaging functions

// Put all the rules for filtering out messages here (blank messages, etc...)
simulated function bool ShouldFilterOutMessage(string Msg)
{
	local bool FilterOut;

	if (Msg == "")
	{
		FilterOut = true;
	}

	return FilterOut;
}

// Send a message to all players.
function ServerSay( string Msg )
{
	if (PlayerReplicationInfo.bAdmin && left(Msg,1) == "#" )
	{
		Level.Game.AdminSay(right(Msg,len(Msg)-1));
		return;
	}
	Level.Game.Broadcast(self, Msg, 'Say');
}

exec function Say( string Msg )
{
	if (!ShouldFilterOutMessage(Msg))
	{
		ServerSay(Msg);
	}
}

function ServerTeamSay( string Msg )
{
	if( !GameReplicationInfo.bTeamGame )
	{
		ServerSay( Msg );
		return;
	}

    Level.Game.BroadcastTeam( self, Level.Game.ParseMessageString( Level.Game.BaseMutator , self, Msg ) , 'TeamSay');
}

exec function TeamSay( string Msg )
{
	if (!ShouldFilterOutMessage(Msg))
	{
		ServerTeamSay(Msg);
	}
}

// ------------------------------------------------------------------------

function ServerSetHandedness( float hand)
{
	Handedness = hand;
    if ( (Pawn != None) && (Pawn.Weapon != None) )
		Pawn.Weapon.SetHand(Handedness);
}

function SetHand(int IntValue)
{
    class'PlayerController'.default.Handedness = IntValue;
    class'PlayerController'.static.StaticSaveConfig();
    Handedness = IntValue;
    if( (Pawn != None) && (Pawn.Weapon != None) )
	Pawn.Weapon.SetHand(Handedness);

	ServerSetHandedness(Handedness);
}

exec function SetWeaponHand ( string S )
{
	if ( S ~= "Left" )
		Handedness = -1;
	else if ( S~= "Right" )
		Handedness = 1;
	else if ( S ~= "Center" )
		Handedness = 0;
	else if ( S ~= "Hidden" )
		Handedness = 2;
    SetHand(Handedness);
}

function bool IsDead()
{
	return false;
}

exec function ShowGun ()
{
    if( Handedness == 2 )
        Handedness = 1;
    else
        Handedness = 2;

    SetHand(Handedness);
}

exec function ShowPathNodes()
{
	ConsoleCommand( "SHOW PATHNODES" );
}

exec function ShowCoverLines()
{
	ConsoleCommand( "SHOW COVERLINES" );
}

function ServerServer( string Msg )
{
	local class<actor> NewClass;
	local vector SpawnLoc;
	local string ClassName;
	local name EventName;
	local Actor other, first;
	local bool bFound;
	local class<actor> aClass;

	if (Left(Msg, 11) ~= "causeevent ")
	{
		EventName = FindNameFromString(Right(Msg, Len(Msg)-11));
		TriggerEvent( EventName, Pawn, Pawn);
		return;
	}

	if (Left(Msg, 7) ~= "summon ")
	{
		ClassName = Right(Msg, Len(Msg)-7);
		NewClass = class<actor>( DynamicLoadObject( ClassName, class'Class' ) );
		if( NewClass!=None )
		{
			if ( Pawn != None )
				SpawnLoc = Pawn.Location;
			else
				SpawnLoc = Location;
			Spawn( NewClass,,,SpawnLoc + 72 * Vector(Rotation) + vect(0,0,1) * 15 );
		}
		return;
	}

	if (Msg ~= "fly")
	{
		if ( Pawn == None )
			return;
		Pawn.UnderWaterTime = Pawn.Default.UnderWaterTime;
		ClientMessage("You feel much lighter");
		Pawn.SetCollision(true, true , true);
		Pawn.bCollideWorld = true;
		bCheatFlying = true;
		GotoState('PlayerFlying');
		return;
	}

	if (Msg ~= "walk")
	{
		if ( Pawn == None )
			return;
		bCheatFlying = false;
		Pawn.UnderWaterTime = Pawn.Default.UnderWaterTime;
		Pawn.SetCollision(true, true , true);
		if (Pawn.bUseRootMotion)
			Pawn.SetPhysics(PHYS_RootMotion);
		else
			Pawn.SetPhysics(PHYS_Walking);
		Pawn.bCollideWorld = true;
		ClientReStart(Pawn);
		return;
	}

	if (Msg ~= "ghost")
	{
		if( Pawn != None && !Pawn.IsA('Vehicle') )
		{
			Pawn.UnderWaterTime = -1.0;
			ClientMessage("You feel ethereal");
			Pawn.SetCollision(false, false, false);
			Pawn.bCollideWorld = false;
			bCheatFlying = true;
			GotoState('PlayerFlying');
		}
		else
			Log("Can't Ghost In Vehicles");
		return;
	}

	if (Msg ~= "god")
	{
		if ( bGodMode )
		{
			bGodMode = false;
			ClientMessage("God mode off");
			return;
		}

		bGodMode = true;
		ClientMessage("God Mode on");
		return;
	}

	if (Msg ~= "godallies")
	{
		if ( bGodAllies )
		{
			bGodAllies = false;
			ClientMessage("God allies mode off");
			return;
		}

		bGodAllies = true;
		ClientMessage("God allies Mode on");
		return;
	}

	if (Left(Msg, 6) ~= "slomo ")
	{
		Level.Game.SetGameSpeed(float(Right(Msg, Len(Msg)-6)));
		Level.Game.SaveConfig();
		Level.Game.GameReplicationInfo.SaveConfig();
		return;
	}

	if (Msg ~= "playersonly")
	{
		Level.bPlayersOnly = !Level.bPlayersOnly;
		return;
	}

	if (Msg ~= "bfg")
	{
		Level.bWeaponsAreBFG = !Level.bWeaponsAreBFG;
		return;
	}

	if (Msg ~= "viewteam")
	{
		Msg = "ViewClass Pawn";
		// don't return here!!!
	}

	if (Left(Msg, 10) ~= "viewclass ")  // this code doesn't seem to work!  FIXME!!!
	{
		aClass = FindClassFromString(Right(Msg, Len(Msg)-10));

		if (aClass == None)
			return;

		first = None;

		ForEach AllActors( aClass, other )
		{
			if ( bFound || (first == None) )
			{
				first = other;
				if ( bFound )
					break;
			}
			if ( other == ViewTarget )
				bFound = true;
		}

		if ( first != None )
		{
			if ( Pawn(first) != None )
				ClientMessage(ViewingFrom@First.GetHumanReadableName(), 'Event');
			else
				ClientMessage(ViewingFrom@first, 'Event');

			SetViewTarget(first);
			bBehindView = ( ViewTarget != self );

			if ( bBehindView )
				ViewTarget.BecomeViewTarget();

			FixFOV();
		}
		else
		{
			if ( !Pawn.bIsManningTurret )
				bBehindView = false;

			bViewBot = false;
			if ( Pawn != None )
				SetViewTarget(Pawn);
			else
				SetViewTarget(self);

			ClientMessage(OwnCamera, 'Event');
			FixFOV();
		}
	}

	if (Msg ~= "viewself")
	{
		if ( !Pawn.bIsManningTurret )
			bBehindView = false;

		bViewBot = false;
		if ( Pawn != None )
			SetViewTarget(Pawn);
		else
			SetViewtarget(self);

		ClientMessage(OwnCamera, 'Event');
		FixFOV();
	}

	// if all else fails, issue it as a console command...
	ConsoleCommand( Msg );
}

exec function Server( string Msg )
{
	local int bIsNotShipBuild;

	bIsNotShipBuild = 0;
	IsNotShipBuild(bIsNotShipBuild);

	// if not a ship build OR (if skirmish game and bCheatsEnabled)...
	if ( (bIsNotShipBuild == 1) ||
		((GameReplicationInfo.GameType == GT_SKIRMISH) && Level.Game.bCheatsEnabled))
	{
		ServerServer(Msg);
	}
}

event PreClientTravel()
{
    log("PreClientTravel");
	ConsoleCommand( "FULLSCREENVIEWPORT 0" );
    ServerStopForceFeedback();  // jdf
}

function ClientSetFixedCamera(bool B)
{
	bFixedCamera = B;
}

function ClientSetBehindView(bool B)
{
	bBehindView = B;

    if (Vehicle(Pawn) != None)
    {
    	Vehicle(Pawn).bDesiredBehindView = B;
    	Pawn.SaveConfig();
    }
}

function ClientVoiceMessage(PlayerReplicationInfo Sender, PlayerReplicationInfo Recipient, name messagetype, byte messageID)
{
	local VoicePack V;

	if ( (Sender == None) || (Sender.VoiceType == None) || (Player.Console == None) )
		return;

	V = Spawn(Sender.VoiceType, self);
	if ( V != None )
		V.ClientInitialize(Sender, Recipient, messagetype, messageID);
}

/* ForceDeathUpdate()
Make sure ClientAdjustPosition immediately informs client of Pawn's death
*/
function ForceDeathUpdate()
{
	LastUpdateTime = Level.TimeSeconds - 10;
}

/* RocketServerMove()
compressed version of server move for PlayerRocketing state
*/
function RocketServerMove
(
	float TimeStamp,
	vector InAccel,
	vector ClientLoc,
	byte ClientRoll,
	int View
)
{
	ServerMove(TimeStamp,InAccel,ClientLoc,false,false,false,false, DCLICK_NONE,ClientRoll,View);
}

function ServerMoveFrequent // sjs
(
    float TimeStamp,
    vector InAccel,
    vector ClientLoc,
    byte ClientRoll,
    int View,
    byte OldTimeDelta,
    int OldAccel
)
{
	ServerMove(TimeStamp,InAccel,ClientLoc,false,false,false,false,DCLICK_None,ClientRoll,View,OldTimeDelta,OldAccel);
}

function ServerMoveNoDelta // sjs
(
    float TimeStamp,
    vector InAccel,
    vector ClientLoc,
    byte ClientRoll,
    int View
)
{
	ServerMove(TimeStamp,InAccel,ClientLoc,false,false,true,false,DCLICK_None,ClientRoll,View);
}

/* ShortServerMove()
compressed version of server move for bandwidth saving
*/
function ShortServerMove
(
	float TimeStamp,
	vector ClientLoc,
	bool NewbRun,
	bool NewbDuck,
	bool NewbJumpStatus,
	byte ClientRoll,
	int View
)
{
	ServerMove(TimeStamp,vect(0,0,0),ClientLoc,NewbRun,NewbDuck,NewbJumpStatus,false,DCLICK_None,ClientRoll,View);
}

/* ServerMove()
- replicated function sent by client to server - contains client movement and firing info
Passes acceleration in components so it doesn't get rounded.
*/
function ServerMove
(
	float TimeStamp,
	vector InAccel,
	vector ClientLoc,
	bool NewbRun,
	bool NewbDuck,
	bool NewbJumpStatus,
    bool NewbDoubleJump,
	eDoubleClickDir DoubleClickMove,
	byte ClientRoll,
	int View,
	optional byte OldTimeDelta,
	optional int OldAccel
)
{
	local float DeltaTime, clientErr, OldTimeStamp;
	local rotator DeltaRot, Rot, ViewRot;
	local vector Accel, LocDiff, ClientVel, ClientFloor;
	local int maxPitch, ViewPitch, ViewYaw;
    local bool NewbPressedJump, OldbRun, OldbDoubleJump;
	local eDoubleClickDir OldDoubleClickMove;
	local actor ClientBase;
	local ePhysics ClientPhysics;


	// If this move is outdated, discard it.
	if ( CurrentTimeStamp >= TimeStamp )
		return;

	// if OldTimeDelta corresponds to a lost packet, process it first
	if (  OldTimeDelta != 0 )
	{
		OldTimeStamp = TimeStamp - float(OldTimeDelta)/500 - 0.001;
		if ( CurrentTimeStamp < OldTimeStamp - 0.001 )
		{
			// split out components of lost move (approx)
			Accel.X = OldAccel >>> 23;
			if ( Accel.X > 127 )
				Accel.X = -1 * (Accel.X - 128);
			Accel.Y = (OldAccel >>> 15) & 255;
			if ( Accel.Y > 127 )
				Accel.Y = -1 * (Accel.Y - 128);
			Accel.Z = (OldAccel >>> 7) & 255;
			if ( Accel.Z > 127 )
				Accel.Z = -1 * (Accel.Z - 128);
			Accel *= 20;

			OldbRun = ( (OldAccel & 64) != 0 );
            OldbDoubleJump = ( (OldAccel & 32) != 0 );
			NewbPressedJump = ( (OldAccel & 16) != 0 );
			if ( NewbPressedJump )
				bJumpStatus = NewbJumpStatus;
			switch (OldAccel & 7)
			{
				case 0:
					OldDoubleClickMove = DCLICK_None;
					break;
				case 1:
					OldDoubleClickMove = DCLICK_Left;
					break;
				case 2:
					OldDoubleClickMove = DCLICK_Right;
					break;
				case 3:
					OldDoubleClickMove = DCLICK_Forward;
					break;
				case 4:
					OldDoubleClickMove = DCLICK_Back;
					break;
			}
			//log("Recovered move from "$OldTimeStamp$" acceleration "$Accel$" from "$OldAccel);
            OldTimeStamp = FMin(OldTimeStamp, CurrentTimeStamp + MaxResponseTime);
            MoveAutonomous(OldTimeStamp - CurrentTimeStamp, OldbRun, (bDuck == 1), NewbPressedJump, OldbDoubleJump, OldDoubleClickMove, Accel, rot(0,0,0));
			CurrentTimeStamp = OldTimeStamp;
		}
	}

	// View components
	ViewPitch = View/32768;
	ViewYaw = 2 * (View - 32768 * ViewPitch);
	ViewPitch *= 2;
	// Make acceleration.
	Accel = InAccel/10;

	NewbPressedJump = (bJumpStatus != NewbJumpStatus);
	bJumpStatus = NewbJumpStatus;

	// Save move parameters.
    DeltaTime = FMin(MaxResponseTime,TimeStamp - CurrentTimeStamp);

	if ( ServerTimeStamp > 0 )
	{
		// allow 1% error
        TimeMargin = FMax(0,TimeMargin + DeltaTime - 1.01 * (Level.TimeSeconds - ServerTimeStamp));
		if ( TimeMargin > MaxTimeMargin )
		{
			// player is too far ahead
			TimeMargin -= DeltaTime;
			if ( TimeMargin < 0.5 )
				MaxTimeMargin = Default.MaxTimeMargin;
			else
				MaxTimeMargin = 0.5;
			DeltaTime = 0;
		}
	}

	CurrentTimeStamp = TimeStamp;
	ServerTimeStamp = Level.TimeSeconds;
	ViewRot.Pitch = ViewPitch;
	ViewRot.Yaw = ViewYaw;
	ViewRot.Roll = 0;
	SetRotation(ViewRot);

	if ( Pawn != None )
	{
		Rot.Roll = 256 * ClientRoll;
		Rot.Yaw = ViewYaw;
		if ( (Pawn.Physics == PHYS_Swimming) || (Pawn.Physics == PHYS_Flying) )
			maxPitch = 2;
		else
            maxPitch = 0;
		If ( (ViewPitch > maxPitch * RotationRate.Pitch) && (ViewPitch < 65536 - maxPitch * RotationRate.Pitch) )
		{
			If (ViewPitch < 32768)
				Rot.Pitch = maxPitch * RotationRate.Pitch;
			else
				Rot.Pitch = 65536 - maxPitch * RotationRate.Pitch;
		}
		else
			Rot.Pitch = ViewPitch;
		DeltaRot = (Rotation - Rot);
		Pawn.SetRotation(Rot);
	}

    // Perform actual movement
	if ( (!Level.IsPaused() ) && (DeltaTime > 0) )
		MoveAutonomous(DeltaTime, NewbRun, NewbDuck, NewbPressedJump, NewbDoubleJump, DoubleClickMove, Accel, DeltaRot);

	// Accumulate movement error.
	if ( Level.TimeSeconds - LastUpdateTime > 0.3 )
		ClientErr = 10000;
	else if ( Level.TimeSeconds - LastUpdateTime > 180.0/Player.CurrentNetSpeed )
	{
		if ( Pawn == None )
			LocDiff = Location - ClientLoc;
		else
			LocDiff = Pawn.Location - ClientLoc;
		ClientErr = LocDiff Dot LocDiff;
	}

	// If client has accumulated a noticeable positional error, correct him.
	if ( ClientErr > 3 )
	{
		if ( Pawn == None )
		{
			ClientPhysics = Physics;
			ClientLoc = Location;
			ClientVel = Velocity;
		}
		else
		{
			ClientPhysics = Pawn.Physics;
			ClientVel = Pawn.Velocity;
			ClientBase = Pawn.Base;
            if ( (Mover(Pawn.Base) != None) || (Vehicle(Pawn.Base) != None) )
				ClientLoc = Pawn.Location - Pawn.Base.Location;
			else
				ClientLoc = Pawn.Location;
			ClientFloor = Pawn.Floor;
		}
		//	log(Level.TimeSeconds$" Client Error at "$TimeStamp$" is "$ClientErr$" with acceleration "$Accel$" LocDiff "$LocDiff$" Physics "$Pawn.Physics);
		LastUpdateTime = Level.TimeSeconds;

		if ( (Pawn == None) || (Pawn.Physics != PHYS_Spider) )
		{
			if ( ClientVel == vect(0,0,0) )
			{
					ShortClientAdjustPosition
					(
						TimeStamp,
						GetStateName(),
						ClientPhysics,
						ClientLoc.X,
						ClientLoc.Y,
						ClientLoc.Z,
						ClientBase
					);
			}
			else
				ClientAdjustPosition
				(
					TimeStamp,
					GetStateName(),
					ClientPhysics,
					ClientLoc.X,
					ClientLoc.Y,
					ClientLoc.Z,
					ClientVel.X,
					ClientVel.Y,
					ClientVel.Z,
					ClientBase
				);
		}
		else
			LongClientAdjustPosition
			(
				TimeStamp,
				GetStateName(),
				ClientPhysics,
				ClientLoc.X,
				ClientLoc.Y,
				ClientLoc.Z,
				ClientVel.X,
				ClientVel.Y,
				ClientVel.Z,
				ClientBase,
				ClientFloor.X,
				ClientFloor.Y,
				ClientFloor.Z
			);
	}
	//log("Server moved stamp "$TimeStamp$" location "$Pawn.Location$" Acceleration "$Pawn.Acceleration$" Velocity "$Pawn.Velocity);
}

// Only executed on server
function ServerDrive(float InForward, float InStrafe, float aUp, bool InJump, int View)
{
    local rotator ViewRotation;

    // Added to handle setting of the correct ViewRotation on the server in network games --Dave@Psyonix
    ViewRotation.Pitch = View/32768;
    ViewRotation.Yaw = 2 * (View - 32768 * ViewRotation.Pitch);
    ViewRotation.Pitch *= 2;
    ViewRotation.Roll = 0;
    SetRotation(ViewRotation);

    ProcessDrive(InForward, InStrafe, aUp, InJump);
}

function ProcessDrive(float InForward, float InStrafe, float InUp, bool InJump)
{
	ClientGotoState(GetStateName(), 'Begin');
}

function ProcessMove ( float DeltaTime, vector newAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
{
	if ( Pawn != None )
		Pawn.Acceleration = newAccel;
}

final function MoveAutonomous
(
	float DeltaTime,
	bool NewbRun,
	bool NewbDuck,
	bool NewbPressedJump,
    bool NewbDoubleJump,
	eDoubleClickDir DoubleClickMove,
	vector newAccel,
	rotator DeltaRot
)
{
	if ( NewbRun )
		bRun = 1;
	else
		bRun = 0;

	if ( NewbDuck )
		bDuck = 1;
	else
		bDuck = 0;
	bPressedJump = NewbPressedJump;
    bDoubleJump = NewbDoubleJump;
	HandleWalking();
	ProcessMove(DeltaTime, newAccel, DoubleClickMove, DeltaRot);
	if ( Pawn != None )
		Pawn.AutonomousPhysics(DeltaTime);
	else
		AutonomousPhysics(DeltaTime);
    bDoubleJump = false;
	//log("Role "$Role$" moveauto time "$100 * DeltaTime$" ("$Level.TimeDilation$")");
}

/* VeryShortClientAdjustPosition
bandwidth saving version, when velocity is zeroed, and Pawn is walking
*/
function VeryShortClientAdjustPosition
(
	float TimeStamp,
	float NewLocX,
	float NewLocY,
	float NewLocZ,
	Actor NewBase
)
{
	local vector Floor;

	if ( Pawn != None )
		Floor = Pawn.Floor;
	LongClientAdjustPosition(TimeStamp,'PlayerWalking',PHYS_Walking,NewLocX,NewLocY,NewLocZ,0,0,0,NewBase,Floor.X,Floor.Y,Floor.Z);
}

/* ShortClientAdjustPosition
bandwidth saving version, when velocity is zeroed
*/
function ShortClientAdjustPosition
(
	float TimeStamp,
	name newState,
	EPhysics newPhysics,
	float NewLocX,
	float NewLocY,
	float NewLocZ,
	Actor NewBase
)
{
	local vector Floor;

	if ( Pawn != None )
		Floor = Pawn.Floor;
	LongClientAdjustPosition(TimeStamp,newState,newPhysics,NewLocX,NewLocY,NewLocZ,0,0,0,NewBase,Floor.X,Floor.Y,Floor.Z);
}

/* ClientAdjustPosition
- pass newloc and newvel in components so they don't get rounded
*/
function ClientAdjustPosition
(
	float TimeStamp,
	name newState,
	EPhysics newPhysics,
	float NewLocX,
	float NewLocY,
	float NewLocZ,
	float NewVelX,
	float NewVelY,
	float NewVelZ,
	Actor NewBase
)
{
	local vector Floor;

	if ( Pawn != None )
		Floor = Pawn.Floor;
	LongClientAdjustPosition(TimeStamp,newState,newPhysics,NewLocX,NewLocY,NewLocZ,NewVelX,NewVelY,NewVelZ,NewBase,Floor.X,Floor.Y,Floor.Z);
}

/* LongClientAdjustPosition
long version, when care about Pawn's floor normal
*/
function LongClientAdjustPosition
(
	float TimeStamp,
	name newState,
	EPhysics newPhysics,
	float NewLocX,
	float NewLocY,
	float NewLocZ,
	float NewVelX,
	float NewVelY,
	float NewVelZ,
	Actor NewBase,
	float NewFloorX,
	float NewFloorY,
	float NewFloorZ
)
{
    local vector NewLocation, NewVelocity, NewFloor;
	local Actor MoveActor;
    local SavedMove CurrentMove;

	// update ping
	if ( (PlayerReplicationInfo != None) && !bDemoOwner )
	{
		if ( ExactPing < 0.006 )
			ExactPing = Level.TimeSeconds - TimeStamp;
		else
			ExactPing = 0.99 * ExactPing + 0.008 * (Level.TimeSeconds - TimeStamp); // placebo effect
		PlayerReplicationInfo.Ping = 1000 * ExactPing;

		if ( Level.TimeSeconds - LastPingUpdate > 4 )
		{
			if ( bDynamicNetSpeed && (OldPing > DynamicPingThreshold * 0.001) && (ExactPing > DynamicPingThreshold * 0.001) )
			{
				if ( Player.CurrentNetSpeed > 5000 )
					SetNetSpeed(5000);
				else if ( Level.MoveRepSize < 80 )
					Level.MoveRepSize += 8;
				else if ( Player.CurrentNetSpeed > 4000 )
					SetNetSpeed(4000);
				OldPing = 0;
			}
			else
				OldPing = ExactPing;
			LastPingUpdate = Level.TimeSeconds;
			ServerUpdatePing(1000 * ExactPing);
		}
	}
	if ( Pawn != None )
	{
		if ( Pawn.bTearOff )
		{
			Pawn = None;
			if ( !IsInState('GameEnded') && !IsInState('Dead') )
			{
			GotoState('Dead');
            }
			return;
		}
		MoveActor = Pawn;
        if ( (ViewTarget != Pawn)
			&& ((ViewTarget == self) || ((Pawn(ViewTarget) != None) && (Pawn(ViewTarget).Health <= 0))) )
		{
			bBehindView = false;
			SetViewTarget(Pawn);
		}
	}
	else
    {
		MoveActor = self;
 	   	if( GetStateName() != newstate )
		{
		    if ( NewState == 'GameEnded' )
			    GotoState(NewState);
			else if ( IsInState('Dead') )
			{
				if ( (NewState != 'PlayerWalking') && (NewState != 'PlayerSwimming') )
		        {
				    GotoState(NewState);
		        }
		        return;
			}
			else if ( NewState == 'Dead' )
				GotoState(NewState);
		}
	}
    if ( CurrentTimeStamp >= TimeStamp )
		return;
	CurrentTimeStamp = TimeStamp;

	NewLocation.X = NewLocX;
	NewLocation.Y = NewLocY;
	NewLocation.Z = NewLocZ;
    NewVelocity.X = NewVelX;
    NewVelocity.Y = NewVelY;
    NewVelocity.Z = NewVelZ;

	// skip update if no error
    CurrentMove = SavedMoves;
    while ( CurrentMove != None )
    {
        if ( CurrentMove.TimeStamp <= CurrentTimeStamp )
        {
            SavedMoves = CurrentMove.NextMove;
            CurrentMove.NextMove = FreeMoves;
            FreeMoves = CurrentMove;
			if ( CurrentMove.TimeStamp == CurrentTimeStamp )
			{
				FreeMoves.Clear();
				if ( (VSize(CurrentMove.SavedLocation - NewLocation) < 3)
					&& (VSize(CurrentMove.SavedVelocity - NewVelocity) < 3)
					&& (GetStateName() == NewState)
					&& ((MoveActor.Physics != PHYS_Flying) || !IsInState('PlayerWalking')) )
				{
					return;
				}
				CurrentMove = None;
			}
			else
			{
				FreeMoves.Clear();
				CurrentMove = SavedMoves;
			}
        }
        else
			CurrentMove = None;
    }

	NewFloor.X = NewFloorX;
	NewFloor.Y = NewFloorY;
	NewFloor.Z = NewFloorZ;
	MoveActor.SetBase(NewBase, NewFloor);
	if ( (Mover(NewBase) != None) || (Vehicle(NewBase) != None) )
		NewLocation += NewBase.Location;

	if ( !bDemoOwner )
	{
		//log("Client "$Role$" adjust "$self$" stamp "$TimeStamp$" location "$MoveActor.Location);
		MoveActor.bCanTeleport = false;
	    if ( !MoveActor.SetLocation(NewLocation) && (Pawn(MoveActor) != None)
			&& (MoveActor.CollisionHeight > Pawn(MoveActor).CrouchHeight)
			&& !Pawn(MoveActor).bIsCrouched
			&& (newPhysics == PHYS_Walking)
			&& (MoveActor.Physics != PHYS_Karma) && (MoveActor.Physics != PHYS_KarmaRagDoll) )
		{
			MoveActor.SetPhysics(newPhysics);
			Pawn(MoveActor).ForceCrouch();
			MoveActor.SetLocation(NewLocation);
		}
		MoveActor.bCanTeleport = true;
	}
	// Hack. Don't let network change physics mode of karma stuff on the client.
	if( MoveActor.Physics != PHYS_Karma && MoveActor.Physics != PHYS_KarmaRagDoll &&
		newPhysics != PHYS_Karma && newPhysics != PHYS_KarmaRagDoll )
	{
		MoveActor.SetPhysics(newPhysics);
	}

    MoveActor.Velocity = NewVelocity;

	if( GetStateName() != newstate )
		GotoState(newstate);

	bUpdatePosition = true;
}

function ServerUpdatePing(int NewPing)
{
	PlayerReplicationInfo.Ping = NewPing;
	PlayerReplicationInfo.bReceivedPing = true;
}

function ClientUpdatePosition()
{
	local SavedMove CurrentMove;
	local int realbRun, realbDuck;
	local bool realbWantsToCrouch, realbNextCrouchState;
	local bool bRealJump;

	// Dont do any network position updates on things running PHYS_Karma
	if( Pawn != None && (Pawn.Physics == PHYS_Karma || Pawn.Physics == PHYS_KarmaRagDoll) )
		return;

	bUpdatePosition = false;
	realbRun= bRun;
	realbDuck = bDuck;
	realbWantsToCrouch = Pawn.bWantsToCrouch;
	realbNextCrouchState = Pawn.bNextCrouchState;
	bRealJump = bPressedJump;
	CurrentMove = SavedMoves;
	bUpdating = true;
	while ( CurrentMove != None )
	{
		if ( CurrentMove.TimeStamp <= CurrentTimeStamp )
		{
			SavedMoves = CurrentMove.NextMove;
			CurrentMove.NextMove = FreeMoves;
			FreeMoves = CurrentMove;
			FreeMoves.Clear();
			CurrentMove = SavedMoves;
		}
		else
		{
			Pawn.bWantsToCrouch = CurrentMove.bWantsToCrouch;
			Pawn.bNextCrouchState = CurrentMove.bNextCrouchState;
            MoveAutonomous(CurrentMove.Delta, CurrentMove.bRun, CurrentMove.bDuck, CurrentMove.bPressedJump, CurrentMove.bDoubleJump, CurrentMove.DoubleClickMove, CurrentMove.Acceleration, rot(0,0,0));
			CurrentMove = CurrentMove.NextMove;
		}
	}
    if ( PendingMove != None )
    {
		Pawn.bWantsToCrouch = PendingMove.bWantsToCrouch;
		Pawn.bNextCrouchState = PendingMove.bNextCrouchState;
        MoveAutonomous(PendingMove.Delta, PendingMove.bRun, PendingMove.bDuck, PendingMove.bPressedJump, PendingMove.bDoubleJump, PendingMove.DoubleClickMove, PendingMove.Acceleration, rot(0,0,0));
	}

	//log("Client updated position to "$Pawn.Location);
	bUpdating = false;
	bDuck = realbDuck;
	Pawn.bWantsToCrouch = realbWantsToCrouch;
	Pawn.bNextCrouchState = realbNextCrouchState;
	bRun = realbRun;
	bPressedJump = bRealJump;
}

final function SavedMove GetFreeMove()
{
	local SavedMove s, first;
	local int i;

	if ( FreeMoves == None )
	{
        // don't allow more than 100 saved moves
		For ( s=SavedMoves; s!=None; s=s.NextMove )
		{
			i++;
            if ( i > 100 )
			{
				first = SavedMoves;
				SavedMoves = SavedMoves.NextMove;
				first.Clear();
				first.NextMove = None;
				// clear out all the moves
				While ( SavedMoves != None )
				{
					s = SavedMoves;
					SavedMoves = SavedMoves.NextMove;
					s.Clear();
					s.NextMove = FreeMoves;
					FreeMoves = s;
				}
				return first;
			}
		}
		return Spawn(class'SavedMove');
	}
	else
	{
		s = FreeMoves;
		FreeMoves = FreeMoves.NextMove;
		s.NextMove = None;
		return s;
	}
}

function int CompressAccel(int C)
{
	if ( C >= 0 )
		C = Min(C, 127);
	else
		C = Min(abs(C), 127) + 128;
	return C;
}

/*
========================================================================
Here's how player movement prediction, replication and correction works in network games:

Every tick, the PlayerTick() function is called.  It calls the PlayerMove() function (which is implemented
in various states).  PlayerMove() figures out the acceleration and rotation, and then calls ProcessMove()
(for single player or listen servers), or ReplicateMove() (if its a network client).

ReplicateMove() saves the move (in the PendingMove list), calls ProcessMove(), and then replicates the move
to the server by calling the replicated function ServerMove() - passing the movement parameters, the client's
resultant position, and a timestamp.

ServerMove() is executed on the server.  It decodes the movement parameters and causes the appropriate movement
to occur.  It then looks at the resulting position and if enough time has passed since the last response, or the
position error is significant enough, the server calls ClientAdjustPosition(), a replicated function.

ClientAdjustPosition() is executed on the client.  The client sets its position to the servers version of position,
and sets the bUpdatePosition flag to true.

When PlayerTick() is called on the client again, if bUpdatePosition is true, the client will call
ClientUpdatePosition() before calling PlayerMove().  ClientUpdatePosition() replays all the moves in the pending
move list which occured after the timestamp of the move the server was adjusting.
*/

//
// Replicate this client's desired movement to the server.
//
function ReplicateMove
(
	float DeltaTime,
	vector NewAccel,
	eDoubleClickDir DoubleClickMove,
	rotator DeltaRot
)
{
	local SavedMove NewMove, OldMove, LastMove;
	local byte ClientRoll;
	local float OldTimeDelta, NetMoveDelta;
	local int OldAccel;
	local vector BuildAccel, AccelNorm, MoveLoc;

	// find the most recent move, and the most recent interesting move
	if ( SavedMoves != None )
	{
        LastMove = SavedMoves;
		AccelNorm = Normal(NewAccel);
        while ( LastMove.NextMove != None )
		{
			// find most recent interesting move to send redundantly
            if ( LastMove.bPressedJump || LastMove.bDoubleJump || ((LastMove.DoubleClickMove != DCLICK_NONE) && (LastMove.DoubleClickMove < 5))
                || ((LastMove.Acceleration != NewAccel) && ((normal(LastMove.Acceleration) Dot AccelNorm) < 0.95)) )
                OldMove = LastMove;
            LastMove = LastMove.NextMove;
		}
        if ( LastMove.bPressedJump || LastMove.bDoubleJump || ((LastMove.DoubleClickMove != DCLICK_NONE) && (LastMove.DoubleClickMove < 5))
            || ((LastMove.Acceleration != NewAccel) && ((normal(LastMove.Acceleration) Dot AccelNorm) < 0.95)) )
            OldMove = LastMove;
	}
    // Get a SavedMove actor to store the movement in.
    if ( PendingMove != None )
        PendingMove.SetMoveFor(self, DeltaTime, NewAccel, DoubleClickMove);

	NewMove = GetFreeMove();
	if ( NewMove == None )
		return;
	NewMove.SetMoveFor(self, DeltaTime, NewAccel, DoubleClickMove);

	// Simulate the movement locally.
    bDoubleJump = false;
	ProcessMove(NewMove.Delta, NewMove.Acceleration, NewMove.DoubleClickMove, DeltaRot);

	if ( Pawn != None )
		Pawn.AutonomousPhysics(NewMove.Delta);
	else
		AutonomousPhysics(DeltaTime);

	if ( PendingMove == None )
		PendingMove = NewMove;
	else
	{
		NewMove.NextMove = FreeMoves;
		FreeMoves = NewMove;
		FreeMoves.Clear();
		NewMove = PendingMove;
	}
    NewMove.PostUpdate(self);
    NetMoveDelta = FMax(80.0/Player.CurrentNetSpeed, 0.015);

    // Decide whether to hold off on move
    // send if double click move, jump, or fire unless really too soon, or if newmove.delta big enough
    if ( !Level.bCapFramerate && !PendingMove.bPressedJump && !PendingMove.bDoubleJump
		&& ((PendingMove.DoubleClickMove == DCLICK_None) || (PendingMove.DoubleClickMove == DCLICK_Active))
		&& ((PendingMove.Acceleration == NewAccel) || ((Normal(NewAccel) Dot Normal(PendingMove.Acceleration)) > 0.95))
		&& (PendingMove.Delta < NetMoveDelta - ClientUpdateTime) )
	{
		return;
	}
	else
	{
		ClientUpdateTime = PendingMove.Delta - NetMoveDelta;
		if ( SavedMoves == None )
			SavedMoves = PendingMove;
		else
			LastMove.NextMove = PendingMove;
		PendingMove = None;
	}

	// check if need to redundantly send previous move
	if ( OldMove != None )
	{
		// old move important to replicate redundantly
		OldTimeDelta = FMin(255, (Level.TimeSeconds - OldMove.TimeStamp) * 500);
		BuildAccel = 0.05 * OldMove.Acceleration + vect(0.5, 0.5, 0.5);
		OldAccel = (CompressAccel(BuildAccel.X) << 23)
					+ (CompressAccel(BuildAccel.Y) << 15)
					+ (CompressAccel(BuildAccel.Z) << 7);
		if ( OldMove.bRun )
			OldAccel += 64;
        if ( OldMove.bDoubleJump )
			OldAccel += 32;
		if ( OldMove.bPressedJump )
			OldAccel += 16;
		OldAccel += OldMove.DoubleClickMove;
	}

	// Send to the server
	ClientRoll = (Rotation.Roll >> 8) & 255;
	if ( NewMove.bPressedJump )
		bJumpStatus = !bJumpStatus;

	if ( Pawn == None )
		MoveLoc = Location;
	else
		MoveLoc = Pawn.Location;

	if ( IsInState('PlayerRocketing') )
		RocketServerMove
		(
			NewMove.TimeStamp,
			NewMove.Acceleration * 10,
			MoveLoc,
			ClientRoll,
			(32767 & (Rotation.Pitch/2)) * 32768 + (32767 & (Rotation.Yaw/2))
		);
    else if ( (NewMove.Acceleration == vect(0,0,0)) && (NewMove.DoubleClickMove == DCLICK_None) && !NewMove.bDoubleJump )
		ShortServerMove
		(
			NewMove.TimeStamp,
			MoveLoc,
			NewMove.bRun,
			NewMove.bDuck,
			bJumpStatus,
			ClientRoll,
			(32767 & (Rotation.Pitch/2)) * 32768 + (32767 & (Rotation.Yaw/2))
		);
	else
		ServerMove
		(
			NewMove.TimeStamp,
			NewMove.Acceleration * 10,
			MoveLoc,
			NewMove.bRun,
			NewMove.bDuck,
			bJumpStatus,
            NewMove.bDoubleJump,
			NewMove.DoubleClickMove,
			ClientRoll,
			(32767 & (Rotation.Pitch/2)) * 32768 + (32767 & (Rotation.Yaw/2)),
			OldTimeDelta,
			OldAccel
		);
	}

function HandleWalking()
{
	// GBX:PAD: I commented this out for now to accomodate analog movement on the XBox.  On the PC it breaks the use
	// of the walk key.
//	if ( Pawn != None )
//		Pawn.SetWalking( (bRun != 0) && !Region.Zone.IsA('WarpZoneInfo') );
}

function ServerRestartGame()
{
}

function SetFOVAngle(float newFOV)
{
	FOVAngle = newFOV;
}

function ClientFlash( float scale, vector fog )
{
    FlashScale = scale * vect(1,1,1);
    flashfog = 0.001 * fog;
}

function ClientAdjustGlow( float scale, vector fog )
{
	ConstantGlowScale += scale;
	ConstantGlowFog += 0.001 * fog;
}

function ResetShakeView()
{
	MaxShakeRoll = 0.0f;
	ShakeRollTime = 0.0f;
	ShakeRollRate = 0.0f;
	ShakeOffsetTime = vect(0.0f, 0.0f, 0.0f);
	MaxShakeOffset = vect(0.0f, 0.0f, 0.0f);
	ShakeOffsetRate = vect(0.0f, 0.0f, 0.0f);
	
	ShakeOffset = vect(0.0f, 0.0f, 0.0f);

	if (Pawn != None)
	{
		Pawn.bobtime = 0.0f;
		Pawn.WalkBob = vect( 0.0f, 0.0f, 0.0f );
		Pawn.AppliedBob = 0.0f;
		Pawn.LandBob = 0.0f;
	}
}

/* ClientShake()
Function called on client to shake view.
Only ShakeView() should call ClientShake()
*/
private function ClientShake(vector ShakeRoll, vector OffsetMag, vector ShakeRate, float OffsetTime)
{
	if ( (MaxShakeRoll < ShakeRoll.X) || (ShakeRollTime < 0.01 * ShakeRoll.Y) )
{
		MaxShakeRoll = ShakeRoll.X;
		ShakeRollTime = 0.01 * ShakeRoll.Y;
		ShakeRollRate = 0.01 * ShakeRoll.Z;
}
	if ( VSize(OffsetMag) > VSize(MaxShakeOffset) )
	{
		ShakeOffsetTime = OffsetTime * vect(1,1,1);
		MaxShakeOffset = OffsetMag;
		ShakeOffsetRate = ShakeRate;
	}
	}

/* ShakeView()
Call this function to shake the player's view
shaketime = how long to roll view
RollMag = how far to roll view as it shakes
OffsetMag = max view offset
RollRate = how fast to roll view
OffsetRate = how fast to offset view
OffsetTime = how long to offset view (number of shakes)
*/
function ShakeView( float shaketime, float RollMag, vector OffsetMag, float RollRate, vector OffsetRate, float OffsetTime)
{
	local vector ShakeRoll;

	ShakeRoll.X = RollMag;
	ShakeRoll.Y = 100 * shaketime;
	ShakeRoll.Z = 100 * rollrate;
	ClientShake(ShakeRoll, OffsetMag, OffsetRate, OffsetTime);
}

function damageAttitudeTo(Pawn Other, float Damage)
{
	if ( (Other != None) && (Other != Pawn) && (Damage > 0) )
		Enemy = Other;
}

function Typing( bool bTyping )
{
	bIsTyping = bTyping;
 	Pawn.bIsTyping = bIsTyping;
	if ( bTyping && (Pawn != None) && !Pawn.bTearOff )
		Pawn.ChangeAnimation();

}

//*************************************************************************************
// Normal gameplay execs
// Type the name of the exec function at the console to execute it

exec function Jump( optional float F )
{
	if ( Level.Pauser == PlayerReplicationInfo )
	{
		SetPause(False);
	}
	else
	{
		bPressedJump = true;
	}
}

// Send a voice message of a certain type to a certain player.
exec function Speech( name Type, int Index, string Callsign )
{
	if(PlayerReplicationInfo.VoiceType != None)
		PlayerReplicationInfo.VoiceType.static.PlayerSpeech( Type, Index, Callsign, Self );
}

exec function RestartLevel()
{
	if( Level.Netmode==NM_Standalone )
		ClientTravel( "?restart", TRAVEL_Relative, false );
}

exec function LocalTravel( string URL )
{
	if( Level.Netmode==NM_Standalone )
		ClientTravel( URL, TRAVEL_Relative, true );
}

// ------------------------------------------------------------------------
// Loading and saving

/* QuickSave()
Save game to slot 9
*/
exec NotInShip function QuickSave()
{
	if ( (Pawn.Health > 0)
		&& (Level.NetMode == NM_Standalone) )
	{
		ClientMessage(QuickSaveString);
		ConsoleCommand("SaveGame 9");
	}
}

/* QuickLoad()
Load game from slot 9
*/
exec NotInShip function QuickLoad()
{
	if ( Level.NetMode == NM_Standalone )
		ClientTravel( "?load=9", TRAVEL_Absolute, false);
}

/* SetPause()
 Try to pause game; returns success indicator.
 Replicated to server in network games.
 */
function bool SetPause( BOOL bPause )
{
	DebounceFireKeys();
	return Level.Game.SetPause(bPause, self);
}

function DebounceFireKeys()
{
    bFire = 0;
    bAltFire = 0;
    bMeleeFire = 0;
}

// << GEARBOX/jmw:add - Oracle cam special semi-pause mode.
simulated function bool SetOraclePause( BOOL bPause )
{
    local bool ret;
	
	ret = false;
	
	// We don't want the Oracle camera to pause multiplayer
	if( Level.NetMode != NM_ListenServer && Level.NetMode != NM_Client )
	{
		bFire = 0;
		bAltFire = 0;
		bMeleeFire = 0;
		ret = Level.Game.SetOraclePause(bPause, self);
	}
	else
	{
		if ( bPause )
		{
			bInOracleCameraMP = true;
			bFire = 0;
			bAltFire = 0;
			bMeleeFire = 0;
			bLockedMovement = true;
		}
		else
		{
			bInOracleCameraMP = false;
			bLockedMovement = false;
		}

		ret = false;
	}

	return ret;
}
// GEARBOX >>

/* Pause()
Command to try to pause the game.
*/
exec function Pause()
{
	if (Level.Game.bOracleCamActive || Level.TimeSeconds < 1.0f)
	{
		return;
	}
	// Pause if not already
	if(Level.Pauser == None)
		SetPause(true);
	else
		SetPause(false);
}

exec function AbsPause( bool bPause )
{
	// Pause if not already
	SetPause(bPause);
}

exec function ShowMenu()
{
	// Pause if not already
/* GBX:CEK: 6/11/2004 - moved to individual screens
	if(Level.Pauser == None)
		SetPause(true);
*/
	if( Level.Game.bOracleCamActive )
		return;

	if ((Level.GetLevelFileName() ~= "startup") || (Level.GetLevelFileName() ~= "legal"))
		return;

    ClientStopForceFeedback();  // jdf - no way to pause feedback

	// Open menu
	ClientOpenMenu(GetCurrentStartMenu());
}

exec function PreloadGUI()
{
	ConsoleCommand("OBJ MARK");

	PreloadMenu(GetCurrentStartMenu());
	PreloadMenu("");

	if ((Level.NetMode == NM_Standalone) && !Level.IsMenuMap())
	{
		PreloadMenu(class'GameEngine'.default.SuccessMenuClass);
		PreloadMenu(class'GameEngine'.default.FailedMenuClass);
	}

	ConsoleCommand("OBJ LIST MARKCHECK");
}

function string GetCurrentStartMenu()
{
	switch (Level.NetMode)
	{
	case NM_ListenServer:
	case NM_DedicatedServer:
		return class'GameEngine'.default.PopupMPServerMenuClass;
		break;

	case NM_Client:
		return class'GameEngine'.default.PopupMPMenuClass;
		break;

	case NM_Standalone:
		if (Level.IsMenuMap())
		{
			return class'GameEngine'.default.MainMenuClass;
		}
		else
		{
			return class'GameEngine'.default.PopupSPMenuClass;
		}
		break;
	}

	return "";
}

// Activate specific inventory item
exec function ActivateInventoryItem( class InvItem )
{
	local Powerups Inv;

	Inv = Powerups(Pawn.FindInventoryType(InvItem));
	if ( Inv != None )
		Inv.Activate();
}

// ------------------------------------------------------------------------
// Weapon changing functions

//DHW + -- Sets a countdown flag that will signal the touch function in gbxWeaponPickup to 
//      -- throw the pawn's weapon before picking up the new one.  This was added to make the 
//      -- weapon swapping code more atomic to prevent race conditions with other pawns 
//      -- throwing weapons at the same time.
function ServerThrowSwitch( )
{
	//Set the counter flag to a reasonable number
	//Note a bool could be used but this is a back-up to make sure old throw commands don't linger
	AnimPawn(Pawn).bthrowWeapon = 4.0f;
}
//DHW -

/* ThrowWeapon()
Throw out current weapon, and switch to a new weapon
*/

function ThrowWeapon()
{
    if ( (Pawn == None) || (Pawn.Weapon == None) )
		return;

	//DHW +  -- We no longer throw right away but instead wait to throw until the touch and instead set a flag
	ServerThrowSwitch();
    //ServerThrowWeapon();
	//DHW -
}

function ServerThrowWeapon()
{
    local Vector TossVel;

    if (Pawn.CanThrowWeapon())
    {
        TossVel = Vector(GetViewRotation());
        TossVel = TossVel * ((Pawn.Velocity Dot TossVel) + 500) + Vect(0,0,200);
        Pawn.TossWeapon(TossVel);
        ClientSwitchToBestWeapon();
    }
}

/* PrevWeapon()
- switch to previous inventory group weapon
*/
exec function PrevWeapon()
{
	if( Level.IsPaused() || Pawn.bIsManningTurret )
		return;
	if ( Pawn.Weapon == None )
	{
		SwitchToBestWeapon();
		return;
	}
	if ( Pawn.PendingWeapon != None )
		Pawn.PendingWeapon = Pawn.Inventory.PrevWeapon(None, Pawn.PendingWeapon);
	else
		Pawn.PendingWeapon = Pawn.Inventory.PrevWeapon(None, Pawn.Weapon);

	if ( Pawn.PendingWeapon != None )
		Pawn.Weapon.PutDown();
}

/* NextWeapon()
- switch to next inventory group weapon
*/
exec function NextWeapon()
{
	if( Level.IsPaused() || Pawn.bIsManningTurret )
		return;

	if ( Pawn.Weapon == None )
	{
		SwitchToBestWeapon();
		return;
	}
	if ( Pawn.PendingWeapon != None )
		Pawn.PendingWeapon = Pawn.Inventory.NextWeapon(None, Pawn.PendingWeapon);
	else
		Pawn.PendingWeapon = Pawn.Inventory.NextWeapon(None, Pawn.Weapon);

	if ( Pawn.PendingWeapon != None )
		Pawn.Weapon.PutDown();
}

exec function PipedSwitchWeapon(byte F)
{
	if ( (Pawn == None) || (Pawn.PendingWeapon != None) )
		return;

	SwitchWeapon(F);
}

// The player wants to switch to weapon group number F.
exec function SwitchWeapon (byte F )
{
    local weapon newWeapon;

    if ( Level.IsPaused() || Pawn == None || Pawn.Inventory == None || IsZoomed() || Pawn.bIsManningTurret )
        return;

//    if (MyHud != None)
//        MyHud.NotifyWeaponBar(true);

    if ( (Pawn.Weapon != None) && (Pawn.Weapon.Inventory != None) )
        newWeapon = Pawn.Weapon.Inventory.WeaponChange(F, false);
    else
        newWeapon = None;
    if ( newWeapon == None )
        newWeapon = Pawn.Inventory.WeaponChange(F, false, Pawn.Weapon.Inventory);

    if ( newWeapon == None )
        return;

    if ( Pawn.PendingWeapon != None && Pawn.PendingWeapon.bForceSwitch )
        return;

    if ( Pawn.Weapon == None )
    {
        Pawn.PendingWeapon = newWeapon;
        Pawn.ChangedWeapon();
    }
    else if ( Pawn.Weapon != newWeapon || Pawn.PendingWeapon != None )
    {
        Pawn.PendingWeapon = newWeapon;
        Pawn.Weapon.PutDown();
    }
    else if ( Pawn.Weapon == newWeapon )
    {
        Pawn.Weapon.Reselect(); // sjs
    }
}

exec function GetWeapon(class<Weapon> NewWeaponClass )
{
    local Inventory Inv;

    if ( (Pawn.Inventory == None) || (NewWeaponClass == None) )
        return;

//    if (MyHud != None)
//        MyHud.NotifyWeaponBar(true);

    if ( (Pawn.Weapon != None) && (Pawn.Weapon.Class == NewWeaponClass) && (Pawn.PendingWeapon == None) )
    {
        Pawn.Weapon.Reselect();
        return;
    }

    if ( Pawn.PendingWeapon != None && Pawn.PendingWeapon.bForceSwitch )
        return;

    for ( Inv=Pawn.Inventory; Inv!=None; Inv=Inv.Inventory )
    {
        if ( Inv.Class == NewWeaponClass )
        {
            Pawn.PendingWeapon = Weapon(Inv);
            if ( !Pawn.PendingWeapon.HasAmmo() )
            {
                ClientMessage( Pawn.PendingWeapon.ItemName$Pawn.PendingWeapon.MessageNoAmmo );
                Pawn.PendingWeapon = None;
                return;
            }
            Pawn.Weapon.PutDown();
            return;
        }
    }
}

// The player wants to select previous item
exec function PrevItem()
{
	local Inventory Inv;
	local Powerups LastItem;

    if ( (Level.IsPaused() ) || (Pawn == None) )
		return;
	if (Pawn.SelectedItem==None)
	{
		Pawn.SelectedItem = Pawn.Inventory.SelectNext();
		Return;
	}
	if (Pawn.SelectedItem.Inventory!=None)
		for( Inv=Pawn.SelectedItem.Inventory; Inv!=None; Inv=Inv.Inventory )
		{
			if (Inv==None) Break;
			if ( Inv.IsA('Powerups') && Powerups(Inv).bActivatable) LastItem=Powerups(Inv);
		}
	for( Inv=Pawn.Inventory; Inv!=Pawn.SelectedItem; Inv=Inv.Inventory )
	{
		if (Inv==None) Break;
		if ( Inv.IsA('Powerups') && Powerups(Inv).bActivatable) LastItem=Powerups(Inv);
	}
	if (LastItem!=None)
		Pawn.SelectedItem = LastItem;
}

// The player wants to active selected item
exec function ActivateItem()
{
	if( Level.IsPaused() )
		return;
	if ( (Pawn != None) && (Pawn.SelectedItem!=None) )
		Pawn.SelectedItem.Activate();
}

// The player wants to fire.
exec function Fire( optional float F )
{
	local bool bMultiplayer;

	if ( Level.NetMode == NM_LISTENSERVER || Level.NetMode == NM_CLIENT )
		bMultiplayer = true;
	else
		bMultiplayer = false;
	
	if ( bMultiplayer )
	{
		if ( bLockedMovement )
		{
			SetPause(false);
			return;
		}
	}
	
	if ( Level.Pauser == PlayerReplicationInfo )
	{
		SetPause(false);
		return;
	}

	if( Pawn != None && Pawn.Weapon != None )
	{
		if ( bMultiplayer )
		{
			// Check for multiplayer health bonus which is awardwd when a player has reinforced
			if ( Pawn.Health > 100 )
			{
				// Remove health bonus since the player is firing
				Pawn.Health = 100;
				Log( self$ " PlayerController::Fire() Removing health bonus since player is firing!", 'PSV' );
			}
		}

		Pawn.Weapon.Fire(F);

		if (Level.Game.bHoldFire)  // is this game configured to hold fire?
			Level.Game.fHoldFireTime = Level.TimeSeconds;  // set the time the player fired his weapon
	}
}

// The player wants to alternate-fire.
exec function AltFire( optional float F )
{
	local bool bMultiplayer;

	if ( Level.NetMode == NM_LISTENSERVER || Level.NetMode == NM_CLIENT )
		bMultiplayer = true;
	else
		bMultiplayer = false;
	
	if ( bMultiplayer )
	{
		if ( bLockedMovement )
		{
			SetPause(false);
			return;
		}
	}
	
	if ( Level.Pauser == PlayerReplicationInfo )
	{
		SetPause(false);
		return;
	}
    if( Pawn != None && Pawn.Weapon != None )
	{
		if ( bMultiplayer )
		{
			// Check for multiplayer health bonus which is awardwd when a player has reinforced
			if ( Pawn.Health > 100 )
			{
				// Remove health bonus since the player is firing
				Pawn.Health = 100;
				Log( self$ " PlayerController::Fire() Removing health bonus since player is alt-firing!", 'PSV' );
			}
		}
		
		Pawn.Weapon.AltFire(F);
	}
}

// The player wants to alternate-fire.
exec function MeleeFire( optional float F )
{
	if ( Level.NetMode == NM_LISTENSERVER || Level.NetMode == NM_CLIENT )
	{
		if ( bLockedMovement )
		{
			SetPause(false);
			return;
		}
	}
	
	if ( Level.Pauser == PlayerReplicationInfo )
	{
		SetPause(false);
		return;
	}
	
	//if( Pawn != None && Pawn.Weapon != None )
		//Pawn.Weapon.MeleeFire(F);		// GBX:naj - Damage is handled later by a anim notify.
}

// The player wants to use something in the level.
exec function Use()
{
	ServerUse();
}

function ServerUse()
{
	local Actor A;
	local Vehicle DrivenVehicle, EntryVehicle, V;

	if ( Role < ROLE_Authority )
		return;

	if ( Level.Pauser == PlayerReplicationInfo )
	{
		SetPause(false);
		return;
	}

	if (Pawn==None)
		return;

	DrivenVehicle = Vehicle(Pawn);
	if( DrivenVehicle != None )
	{
		DrivenVehicle.KDriverLeave(false);
		return;
	}

    // Check for nearby vehicles
    ForEach Pawn.VisibleCollidingActors(class'Vehicle', V, VehicleCheckRadius)
    {
        // Found a vehicle within radius
        EntryVehicle = V.FindEntryVehicle(Pawn);
        if (EntryVehicle != None && EntryVehicle.TryToDrive(Pawn))
            return;
    }

	// Send the 'DoUse' event to each actor player is touching.
	ForEach Pawn.TouchingActors(class'Actor', A)
	{
		A.UsedBy(Pawn);
	}
}

exec function Suicide()
{
	if ( (Pawn != None) && (Level.TimeSeconds - Pawn.LastStartTime > 1) )
    Pawn.KilledBy( Pawn );
}

function Name( coerce string S )
{
	SetName(S);
}

function SetName( coerce string S)
{
	ChangeName(S);
	UpdateURL("Name", S, true);
	SaveConfig();
}

function ChangeName( coerce string S )
{
    if ( Len(S) > 20 )
        S = left(S,20);
	ReplaceText(S, " ", "_");
    Level.Game.ChangeName( self, S, true );
}

exec function ChangeTeam( int N )
{
	local TeamInfo OldTeam;
    local XBoxAddr EmptyAddr;

	OldTeam = PlayerReplicationInfo.Team;
    Level.Game.ChangeTeam(self, N, true);
	if ( Level.Game.bTeamGame && (PlayerReplicationInfo.Team != OldTeam) )
    {
		if ( Pawn != None )
			Pawn.Died( None, class'DamageType', Pawn.Location );

        // jij ---
        // also, force the client to cycle to the next available voice channel
        ServerChangeChannel(Self, EmptyAddr, 0, -3 );
        // --- jij
	}
}


exec function SwitchLevel( string URL )
{
	if( Level.NetMode==NM_Standalone || Level.netMode==NM_ListenServer )
		Level.ServerTravel( URL, false );
}

exec function ClearProgressMessages()
{
	local int i;

	for (i=0; i<ArrayCount(ProgressMessage); i++)
	{
		ProgressMessage[i] = "";
		ProgressColor[i] = class'Canvas'.Static.MakeColor(255,255,255);
	}
}

exec event SetProgressMessage( int Index, string S, color C )
{
	if ( Index < ArrayCount(ProgressMessage) )
	{
		ProgressMessage[Index] = S;
		ProgressColor[Index] = C;
	}
}

exec event SetProgressTime( float T )
{
	ProgressTimeOut = T + Level.TimeSeconds;
}

function Restart()
{
	Super.Restart();
	ServerTimeStamp = 0;
	TimeMargin = 0;
	EnterStartState();
	bBehindView = Pawn.PointOfView();
	ClientRestart(Pawn);
	SetViewTarget(Pawn);
}

function EnterStartState()
{
	local name NewState;

	if ( Pawn.PhysicsVolume.bWaterVolume )
	{
		if ( Pawn.HeadVolume.bWaterVolume )
			Pawn.BreathTime = Pawn.UnderWaterTime;
		NewState = Pawn.WaterMovementState;
	}
	else
		NewState = Pawn.LandMovementState;

	if ( IsInState(NewState) )
		BeginState();
	else
		GotoState(NewState);
}

function ClientRestart(Pawn NewPawn)
{
	Pawn = NewPawn;
	if ( (Pawn != None) && Pawn.bTearOff )
	{
		Pawn.Controller = None;
		Pawn = None;
	}
	if ( Pawn == None )
	{
		GotoState('WaitingForPawn');
		return;
	}
	Pawn.ClientRestart();
	SetViewTarget(Pawn);
	bBehindView = Pawn.PointOfView();
    BehindView(bBehindView);
    CleanOutSavedMoves();
	EnterStartState();
}

exec function BehindView( Bool B )
{
	if ( (Level.NetMode == NM_Standalone) || Level.Game.bAllowBehindView || Vehicle(Pawn) != None || PlayerReplicationInfo.bOnlySpectator || PlayerReplicationInfo.bAdmin || IsA('Admin') )
	{
		if ( (Vehicle(Pawn)==None) || (Vehicle(Pawn).bAllowViewChange) )	// Allow vehicles to limit view changes
		{
		    bBehindView = B;
		    ClientSetBehindView(bBehindView);
		}
    }
}

exec function ToggleBehindView()
{
	ServerToggleBehindview();
}

function ServerToggleBehindView()
{
	local bool B;

	if ( Level.NetMode == NM_Standalone || Level.Game.bAllowBehindView || Vehicle(Pawn) != None || PlayerReplicationInfo.bOnlySpectator || PlayerReplicationInfo.bAdmin || IsA('Admin') )
	{
		if ( (Vehicle(Pawn)==None) || (Vehicle(Pawn).bAllowViewChange) )	// Allow vehicles to limit view changes
		{
			B = !bBehindView;
			ClientSetBehindView(B);
			bBehindView = B;
		}
	}
}

//=============================================================================
// functions.

// Just changed to pendingWeapon
function ChangedWeapon()
{
    if ( Pawn.PendingWeapon != None )
        Pawn.PendingWeapon.SetHand(Handedness);
}

event TravelPostAccept()
{
	if ( Pawn.Health <= 0 )
		Pawn.Health = Pawn.Default.Health;
}

event ServerPlayerTick( float DeltaTime )
{
}

event PlayerTick( float DeltaTime )
{
	if ( bForcePrecache && (Level.TimeSeconds > ForcePrecacheTime) )
	{
		bForcePrecache = false;
		Level.FillPrecacheMaterialsArray();
		Level.FillPrecacheStaticMeshesArray();
		Level.FillPrecacheMeshesArray();
	}
	else if ( !bShortConnectTimeOut ) // from UT2k4 2004-10-03 JWS
	{
		bShortConnectTimeOut = true;
		ServerShortTimeout();
	}

	PlayerInput.PlayerInput(DeltaTime);
	if ( bUpdatePosition )
		ClientUpdatePosition();
	PlayerMove(DeltaTime);
}

function PlayerMove(float DeltaTime);

function bool NotifyLanded(vector HitNormal)
{
	return bUpdating;
}

//=============================================================================
// Player Control

// Player view.
// Compute the rendering viewpoint for the player.
//

function AdjustView(float DeltaTime )
{
	// teleporters affect your FOV, so adjust it back down
	if ( Pawn.kick_zoom_active )
	{
		if (Pawn.kick_zooming_out == True)
		{
			if (FOVAngle <= Pawn.DesiredZoomFOV)
			{
				FOVAngle = FOVAngle - FMin(-5, 0.2 * DeltaTime * (FOVAngle - Pawn.DesiredZoomFOV));

				if ( FOVAngle > Pawn.DesiredZoomFOV )
				{
					FOVAngle = Pawn.DesiredZoomFOV;
					Pawn.kick_zooming_out = false;
					Pawn.DesiredZoomFOV = Pawn.PreZoomFOV;
				}
			}
		}

		if (Pawn.kick_zooming_out == False)  // zooming back in...
		{
			if (FOVAngle >= Pawn.DesiredZoomFOV)
			{
				FOVAngle = FOVAngle - FMax(2, 0.2 * DeltaTime * (FOVAngle - Pawn.DesiredZoomFOV));

				if ( FOVAngle < Pawn.DesiredZoomFOV )
				{
					FOVAngle = Pawn.DesiredZoomFOV;
					Pawn.kick_zoom_active = false;
				}
			}
		}
	}
	else if ( FOVAngle != DesiredFOV )
	{
		if (FOVRate == 0.0f)
		{
			FOVAngle = DesiredFOV;
		}
		else if ( FOVAngle > DesiredFOV )
		{
			FOVAngle = FOVAngle - FMax(FOVRate, 0.2 * DeltaTime * (FOVAngle - DesiredFOV));
			if ( FOVAngle < DesiredFOV )
				FOVAngle = DesiredFOV;
		}
		else
		{
			FOVAngle = FOVAngle - FMin(-FOVRate, 0.2 * DeltaTime * (FOVAngle - DesiredFOV));
			if ( FOVAngle > DesiredFOV)
				FOVAngle = DesiredFOV;
		}
	}

	// adjust FOV for weapon zooming
	if ( bZooming )
	{
		ZoomLevel += DeltaTime * 1.0;
		if (ZoomLevel > 0.9)
			ZoomLevel = 0.9;
		DesiredFOV = FClamp(90.0 - (ZoomLevel * 88.0), 1, 170);
	}
}

function CalcBehindView(out vector CameraLocation, out rotator CameraRotation, float Dist)
{
	local vector View,HitLocation,HitNormal;
    local float ViewDist,RealDist;

	if ( bCameraRotationLocked )
	{
		CameraRotation = ViewTarget.Rotation;
		CameraRotation.Pitch = Rotation.Pitch;
	}
	else
		CameraRotation = Rotation;

	if ( bBlockCloseCamera )
		CameraLocation.Z += 12;

	View = vect(1,0,0) >> CameraRotation;

    // add view radius offset to camera location and move viewpoint up from origin (amb)
    RealDist = Dist;

    if( Trace( HitLocation, HitNormal, CameraLocation - Dist * vector(CameraRotation), CameraLocation,false,vect(10,10,10) ) != None )
		ViewDist = FMin( (CameraLocation - HitLocation) Dot View, Dist );
	else
		ViewDist = Dist;

    if ( !bBlockCloseCamera || !bValidBehindCamera || (ViewDist > 10 + FMax(ViewTarget.CollisionRadius, ViewTarget.CollisionHeight)) )
	{
		//Log("Update Cam ");
		bValidBehindCamera = true;
		OldCameraLoc = CameraLocation - ViewDist * View;
		OldCameraRot = CameraRotation;
	}
	else
	{
		//Log("Dont Update Cam "$bBlockCloseCamera@bValidBehindCamera@ViewDist);
		SetRotation(OldCameraRot);
	}

    CameraLocation = OldCameraLoc;
    CameraRotation = OldCameraRot;
}

function CalcFirstPersonView( out vector CameraLocation, out rotator CameraRotation )
{
	// First-person view.
	CameraRotation = Rotation;
	CameraLocation = CameraLocation + Pawn.EyePosition() + ShakeOffset;
}

event rotator GetViewRotation()
{
//	if ( bBehindView && (Pawn != None) )
//		return Pawn.Rotation;
	return Rotation;
}

event PlayerCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation )
{
	local Pawn PTarget;

	if (m_MatineeScript != None)
	{
		m_MatineeScript.MatineeCalcView( ViewActor, CameraLocation, CameraRotation );
		return;
	}
	// If desired, call the Pawn's own special callview
	if( Pawn != None && Pawn.bSpecialCalcView )
	{
		// try the 'special' calcview. This may return false if its not applicable, and we do the usual.
		if( Pawn.SpecialCalcView(ViewActor, CameraLocation, CameraRotation) )
		{
			return;
		}
	}

	if ( (ViewTarget == None) || ViewTarget.bDeleteMe )
	{
		if ( bViewBot && (CheatManager != None) )
			CheatManager.ViewBot();
        else if ( (Pawn != None) && !Pawn.bDeleteMe )
			SetViewTarget(Pawn);
        else if ( RealViewTarget != None )
			SetViewTarget(RealViewTarget);
		else
			SetViewTarget(self);
	}

	ViewActor = ViewTarget;
	CameraLocation = ViewTarget.Location;

	if ( ViewTarget == Pawn )
	{
		if( bBehindView ) //up and behind
			CalcBehindView(CameraLocation, CameraRotation, CameraDist * Pawn.Default.CollisionRadius);
		else
			CalcFirstPersonView( CameraLocation, CameraRotation );

		return;
	}
	if ( ViewTarget == self )
	{
		if ( bCameraPositionLocked )
			CameraRotation = CheatManager.LockedRotation;
		else
			CameraRotation = Rotation;

		return;
	}

    if ( ViewTarget.IsA('Projectile') && !bBehindView )
    {
        CameraLocation += (ViewTarget.CollisionHeight) * vect(0,0,1);
        CameraRotation = Rotation;

        return;
    }

	CameraRotation = ViewTarget.Rotation;
	PTarget = Pawn(ViewTarget);
	if ( PTarget != None )
	{
		if ( Level.NetMode == NM_Client )
		{
			PTarget.SetViewRotation(TargetViewRotation);
            CameraRotation = BlendedTargetViewRotation;

			PTarget.EyeHeight = TargetEyeHeight;
			if ( PTarget.Weapon != None )
				PTarget.Weapon.PlayerViewOffset = TargetWeaponViewOffset;
		}
		else if ( PTarget.IsPlayerPawn() )
			CameraRotation = PTarget.GetViewRotation();
		if ( !bBehindView )
			CameraLocation += PTarget.EyePosition();
	}
	if ( bBehindView )
	{
		CameraLocation = CameraLocation + (ViewTarget.Default.CollisionHeight - ViewTarget.CollisionHeight) * vect(0,0,1);
		CalcBehindView(CameraLocation, CameraRotation, CameraDist * ViewTarget.Default.CollisionRadius);
	}
}

function int BlendRot(float DeltaTime, int BlendC, int NewC)
{
	if ( Abs(BlendC - NewC) > 32767 )
	{
		if ( BlendC > NewC )
			NewC += 65536;
		else
			BlendC += 65536;
	}
	if ( Abs(BlendC - NewC) > 4096 )
		BlendC = NewC;
	else
		BlendC = BlendC + (NewC - BlendC) * FMin(1,24 * DeltaTime);

	return (BlendC & 65535);
}

function CheckShake(out float MaxOffset, out float Offset, out float Rate, out float Time)
{
	if ( abs(Offset) < abs(MaxOffset) )
		return;

	Offset = MaxOffset;

	//DHW + -- Comment
	if (IsZoomed())
		Offset *= ZoomedShakeScalar;
	//DHW -

	if ( Time > 1 )
	{
		if ( Time * abs(MaxOffset/Rate) <= 1 )
			MaxOffset = MaxOffset * (1/Time - 1);
		else
			MaxOffset *= -1;
		Time -= 1;
		Rate *= -1;
	}
	else
	{
		MaxOffset = 0;
		Offset = 0;
		Rate = 0;
	}
}

function ViewShake(float DeltaTime)
{
	local Rotator ViewRotation;
	local float FRoll;

	if ( ShakeOffsetRate != vect(0,0,0) )
	{
		// modify shake offset
		ShakeOffset.X += DeltaTime * ShakeOffsetRate.X;
		CheckShake(MaxShakeOffset.X, ShakeOffset.X, ShakeOffsetRate.X, ShakeOffsetTime.X);

		ShakeOffset.Y += DeltaTime * ShakeOffsetRate.Y;
		CheckShake(MaxShakeOffset.Y, ShakeOffset.Y, ShakeOffsetRate.Y, ShakeOffsetTime.Y);

		ShakeOffset.Z += DeltaTime * ShakeOffsetRate.Z;
		CheckShake(MaxShakeOffset.Z, ShakeOffset.Z, ShakeOffsetRate.Z, ShakeOffsetTime.Z);
	}

	ViewRotation = Rotation;

	if ( ShakeRollRate != 0 )
	{
		ViewRotation.Roll = ((ViewRotation.Roll & 65535) + ShakeRollRate * DeltaTime) & 65535;
		if ( ViewRotation.Roll > 32768 )
			ViewRotation.Roll -= 65536;
		FRoll = ViewRotation.Roll;
		CheckShake(MaxShakeRoll, FRoll, ShakeRollRate, ShakeRollTime);
		ViewRotation.Roll = FRoll;
	}
	else if ( bZeroRoll )
		ViewRotation.Roll = 0;
	SetRotation(ViewRotation);
}

function bool TurnTowardNearestEnemy();

function TurnAround()
{
	if ( !bSetTurnRot )
	{
		TurnRot180 = Rotation;
		TurnRot180.Yaw += 32768;
		bSetTurnRot = true;
	}

	DesiredRotation = TurnRot180;
	bRotateToDesired = ( DesiredRotation.Yaw != Rotation.Yaw );
}

function UpdateRotation(float DeltaTime, float maxPitch)
{
	local rotator newRotation, ViewRotation;

	if ( bInterpolating || ((Pawn != None) && Pawn.bInterpolating) )
	{
		ViewShake(deltaTime);
		return;
	}
	ViewRotation = Rotation;
	DesiredRotation = ViewRotation; //save old rotation
	if ( bTurnToNearest != 0 )
		TurnTowardNearestEnemy();
	else if ( bTurn180 != 0 )
		TurnAround();
	else
	{
		TurnTarget = None;
		bRotateToDesired = false;
		bSetTurnRot = false;
		ViewRotation.Yaw += 32.0 * DeltaTime * aTurn;
		ViewRotation.Pitch += 32.0 * DeltaTime * aLookUp;
	}
	ViewRotation.Pitch = ViewRotation.Pitch & 65535;
	If ((ViewRotation.Pitch > 18000) && (ViewRotation.Pitch < 49152))
	{
		If (aLookUp > 0)
			ViewRotation.Pitch = 18000;
		else
			ViewRotation.Pitch = 49152;
	}

	SetRotation(ViewRotation);

	ViewShake(deltaTime);
	ViewFlash(deltaTime);

	NewRotation = ViewRotation;
	NewRotation.Roll = Rotation.Roll;

	if ( !bRotateToDesired && (Pawn != None) && (!bFreeCamera || !bBehindView) )
		Pawn.FaceRotation(NewRotation, deltatime);
}

function ClearDoubleClick()
{
	if (PlayerInput != None)
		PlayerInput.DoubleClickTimer = 0.0;
}

// Player movement.
// Player Standing, walking, running, falling.
state PlayerWalking
{
ignores SeePlayer, HearNoise, Bump;

	function bool NotifyPhysicsVolumeChange( PhysicsVolume NewVolume )
	{
		if ( NewVolume.bWaterVolume )
			GotoState(Pawn.WaterMovementState);
		return false;
	}

	function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
	{
		local vector OldAccel;

		if ( Pawn == None )
			return;
		OldAccel = Pawn.Acceleration;
		Pawn.Acceleration = NewAccel;

//		if (bInOracleCameraMP)
//			return;

		if ( bDoubleJump && (bUpdating || Pawn.CanDoubleJump()) )
			Pawn.DoDoubleJump(bUpdating);
        else if ( bPressedJump )
			Pawn.DoJump(bUpdating);

		if ( Pawn.Physics != PHYS_Falling )
		{
			if (bDuck == 1)
			{
				if( bUseCrouchToggle )
				{
					if( !Pawn.bWantsToCrouch && Pawn.bNextCrouchState )
						Pawn.ShouldCrouch(true);
					else if( Pawn.bWantsToCrouch && !Pawn.bNextCrouchState )
						Pawn.ShouldCrouch(false);

//					CrouchHoldTime = FMin(CrouchHoldToStandThreshold, CrouchHoldTime + DeltaTime);
				}
				else
				{
					if( !Pawn.bIsCrouched && Pawn.bCanCrouch )
						Pawn.ShouldCrouch(true);
				}
			}
			else
			{
				if( bUseCrouchToggle )
				{
//					if( CrouchHoldTime >= CrouchHoldToStandThreshold )
//						Pawn.ShouldCrouch(!Pawn.bWantsToCrouch);
//					else
						Pawn.bNextCrouchState = !Pawn.bWantsToCrouch;

//					CrouchHoldTime = 0.0;
				}
				else
				{
					if( Pawn.bIsCrouched )
						Pawn.ShouldCrouch(false);
				}
			}

//			Pawn.CrouchToggleIntervalCounter = FMin( Pawn.MinCrouchToggleInterval, Pawn.CrouchToggleIntervalCounter + DeltaTime );
		}
	}

	function PlayerMove( float DeltaTime )
	{
		local vector X,Y,Z, NewAccel;
		local eDoubleClickDir DoubleClickMove;
		local rotator OldRotation, ViewRotation;
		local bool	bSaveJump;

		GetAxes(Pawn.Rotation,X,Y,Z);

		// Update acceleration.
		NewAccel = aForward*X + aStrafe*Y;
		NewAccel.Z = 0;
		if ( VSize(NewAccel) < 1.0 )
			NewAccel = vect(0,0,0);
		DoubleClickMove = PlayerInput.CheckForDoubleClickMove(DeltaTime);

		GroundPitch = 0;
		ViewRotation = Rotation;
		if ( Pawn.Physics == PHYS_Walking )
		{
			// tell Pawn about any direction changes to give it a chance to play appropriate animation
			//if walking, look up/down stairs - unless player is rotating view
			if ( (bLook == 0)
                && (((Pawn.Acceleration != Vect(0,0,0)) && bSnapToLevel) || !bKeyboardLook) )
			{
				if ( bLookUpStairs || bSnapToLevel )
				{
					GroundPitch = FindStairRotation(deltaTime);
					ViewRotation.Pitch = GroundPitch;
				}
				else if ( bCenterView )
				{
					ViewRotation.Pitch = ViewRotation.Pitch & 65535;
					if (ViewRotation.Pitch > 32768)
						ViewRotation.Pitch -= 65536;
					ViewRotation.Pitch = ViewRotation.Pitch * (1 - 12 * FMin(0.0833, deltaTime));
                    if ( Abs(ViewRotation.Pitch) < 200 )
						ViewRotation.Pitch = 0;
				}
			}
		}
		else
		{
			if ( !bKeyboardLook && (bLook == 0) && bCenterView )
			{
				ViewRotation.Pitch = ViewRotation.Pitch & 65535;
				if (ViewRotation.Pitch > 32768)
					ViewRotation.Pitch -= 65536;
				ViewRotation.Pitch = ViewRotation.Pitch * (1 - 12 * FMin(0.0833, deltaTime));
                if ( Abs(ViewRotation.Pitch) < 200 )
					ViewRotation.Pitch = 0;
			}
		}
		Pawn.CheckBob(DeltaTime, Y);

		if ( !bLockedMovement && !bInOracleCameraMP )
		{
			// Update rotation.
			SetRotation(ViewRotation);
			OldRotation = Rotation;
			UpdateRotation(DeltaTime, 1);
		}
		bDoubleJump = false;

		if ( bPressedJump && Pawn.CannotJumpNow() )
		{
//			bSaveJump = true;
			bPressedJump = false;
		}
		else
			bSaveJump = false;

		if ( Role < ROLE_Authority ) // then save this move and replicate it
		{
			if ( bLockedMovement )
				ReplicateMove(DeltaTime, vect(0,0,0), DoubleClickMove, OldRotation - Rotation);
			else
				ReplicateMove(DeltaTime, NewAccel, DoubleClickMove, OldRotation - Rotation);
		}
		else
			ProcessMove(DeltaTime, NewAccel, DoubleClickMove, OldRotation - Rotation);
//		bPressedJump = bSaveJump;
		bPressedJump = false;
	}

	function BeginState()
	{
       	DoubleClickDir = DCLICK_None;
       	bPressedJump = false;
       	GroundPitch = 0;
		if ( Pawn != None )
		{
		if ( Pawn.Mesh == None )
			Pawn.SetMesh();
		Pawn.ShouldCrouch(false);
		if (Pawn.Physics != PHYS_Falling && Pawn.Physics != PHYS_Karma) // FIXME HACK!!!
			Pawn.SetPhysics(PHYS_Walking);
		}
	}

	function EndState()
	{

		GroundPitch = 0;
		if ( Pawn != None && bDuck==0 )
		{
			Pawn.ShouldCrouch(false);
		}
	}
}

// player is climbing ladder
state PlayerClimbing
{
ignores SeePlayer, HearNoise, Bump;

	function bool NotifyPhysicsVolumeChange( PhysicsVolume NewVolume )
	{
		if ( NewVolume.bWaterVolume )
			GotoState(Pawn.WaterMovementState);
		else
			GotoState(Pawn.LandMovementState);
		return false;
	}

	function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
	{
		local vector OldAccel;

		OldAccel = Pawn.Acceleration;
		Pawn.Acceleration = NewAccel;

		if ( bPressedJump )
		{
			Pawn.DoJump(bUpdating);
			if ( Pawn.Physics == PHYS_Falling )
				GotoState('PlayerWalking');
		}
	}

	function PlayerMove( float DeltaTime )
	{
		local vector X,Y,Z, NewAccel;
		local eDoubleClickDir DoubleClickMove;
		local rotator OldRotation, ViewRotation;
		local bool	bSaveJump;

		GetAxes(Rotation,X,Y,Z);

		// Update acceleration.
		if ( Pawn.OnLadder != None )
			NewAccel = aForward*Pawn.OnLadder.ClimbDir;
		else
			NewAccel = aForward*X + aStrafe*Y;
		if ( VSize(NewAccel) < 1.0 )
			NewAccel = vect(0,0,0);

		ViewRotation = Rotation;

		// Update rotation.
		SetRotation(ViewRotation);
		OldRotation = Rotation;
		UpdateRotation(DeltaTime, 1);

		if ( Role < ROLE_Authority ) // then save this move and replicate it
			ReplicateMove(DeltaTime, NewAccel, DoubleClickMove, OldRotation - Rotation);
		else
			ProcessMove(DeltaTime, NewAccel, DoubleClickMove, OldRotation - Rotation);
		bPressedJump = bSaveJump;
	}

	function BeginState()
	{
		Pawn.ShouldCrouch(false);
		bPressedJump = false;
	}

	function EndState()
	{
		if ( Pawn != None )
			Pawn.ShouldCrouch(false);
	}
}

// Player movement.
// Player Driving a Karma vehicle.
state PlayerDriving
{
ignores SeePlayer, HearNoise, Bump;

    function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
    {

    }

	// Set the throttle, steering etc. for the vehicle based on the input provided
	function ProcessDrive(float InForward, float InStrafe, float InUp, bool InJump)
	{
		local Vehicle CurrentVehicle;

	    CurrentVehicle = Vehicle(Pawn);

        if(CurrentVehicle == None)
            return;

		//log("Forward:"@InForward@" Strafe:"@InStrafe@" Up:"@InUp);

		CurrentVehicle.Throttle = FClamp( InForward/5000.0, -1.0, 1.0 );
		CurrentVehicle.Steering = FClamp( -InStrafe/5000.0, -1.0, 1.0 );
		CurrentVehicle.Rise = FClamp( InUp/5000.0, -1.0, 1.0 );
	}

    function PlayerMove( float DeltaTime )
    {
		local Vehicle CurrentVehicle;
		local float NewPing;

		CurrentVehicle = Vehicle(Pawn);

		// update 'looking' rotation
        UpdateRotation(DeltaTime, 2);

        // TODO: Don't send things like aForward and aStrafe for gunners who don't need it
		// Only servers can actually do the driving logic.
        if (Role < ROLE_Authority )
        {
			if ( (Level.TimeSeconds - LastPingUpdate > 4) && (PlayerReplicationInfo != None) && !bDemoOwner )
			{
				LastPingUpdate = Level.TimeSeconds;
				NewPing = float(ConsoleCommand("GETPING"));
				if ( ExactPing < 0.006 )
					ExactPing = FMin(0.1,0.001 * NewPing);
				else
					ExactPing = 0.99 * ExactPing + 0.0001 * NewPing;
				PlayerReplicationInfo.Ping = Min(250.0 * ExactPing, 255);
				PlayerReplicationInfo.bReceivedPing = true;
				OldPing = ExactPing;
				ServerUpdatePing(1000 * ExactPing);
			}
            if (!bSkippedLastUpdate &&                              // in order to skip this update we must not have skipped the last one
                (Player.CurrentNetSpeed < 10000) &&                 // and netspeed must be low
                (Level.TimeSeconds - ClientUpdateTime < 0.0222) &&  // and time since last update must be short
                bPressedJump == bLastPressedJump &&                 // and update must not contain major changes
                aUp - aLastUp < 0.01 &&                             // "
                aForward - aLastForward < 0.01 &&                   // "
                aStrafe - aLastStrafe < 0.01                        // "
               )
            {
//                log("!bSkippedLastUpdate: "$!bSkippedLastUpdate);
//                log("(Player.CurrentNetSpeed < 10000): "$(Player.CurrentNetSpeed < 10000));
//                log("(Level.TimeSeconds - ClientUpdateTime < 0.0222): "$(Level.TimeSeconds - ClientUpdateTime < 0.0222)$"  - "$Level.TimeSeconds - ClientUpdateTime);
//                log("bPressedJump == bLastPressedJump: "$bPressedJump == bLastPressedJump);
//                log("aUp - aLastUp < 0.01: "$aUp - aLastUp < 0.01);
//                log("aForward - aLastForward < 0.01: "$aForward - aLastForward < 0.01);
//                log("aStrafe - aLastStrafe < 0.01: "$aStrafe - aLastStrafe < 0.01);

                bSkippedLastUpdate = True;
                return;
            }
            else
            {
                bSkippedLastUpdate = False;
                ClientUpdateTime = Level.TimeSeconds;

                // Save Move
                bLastPressedJump = bPressedJump;
                aLastUp = aUp;
                aLastForward = aForward;
                aLastStrafe = aStrafe;

                if (CurrentVehicle != None)
                {
                    CurrentVehicle.Throttle = FClamp( aForward/5000.0, -1.0, 1.0 );
                    CurrentVehicle.Steering = FClamp( -aStrafe/5000.0, -1.0, 1.0 );
                    CurrentVehicle.Rise = FClamp( aUp/5000.0, -1.0, 1.0 );
                }

                ServerDrive(aForward, aStrafe, aUp, bPressedJump, (32767 & (Rotation.Pitch/2)) * 32768 + (32767 & (Rotation.Yaw/2)));
            }
        }
		else
			ProcessDrive(aForward, aStrafe, aUp, bPressedJump);

		// If the vehicle is being controlled here - set replicated variables.
		if (CurrentVehicle != None)
		{
			if(bFire == 0 && CurrentVehicle.bWeaponIsFiring)
				CurrentVehicle.ClientVehicleCeaseFire(False);

			if(bAltFire == 0 && CurrentVehicle.bWeaponIsAltFiring)
				CurrentVehicle.ClientVehicleCeaseFire(True);
		}
    }

	function BeginState()
	{
		PlayerReplicationInfo.bReceivedPing = false;
		CleanOutSavedMoves();
	}

	function EndState()
	{
		CleanOutSavedMoves();
	}
}

// Player movement.
// Player walking on walls
state PlayerSpidering
{
ignores SeePlayer, HearNoise, Bump;

	event bool NotifyHitWall(vector HitNormal, actor HitActor)
	{
		Pawn.SetPhysics(PHYS_Spider);
		Pawn.SetBase(HitActor, HitNormal);
		return true;
	}

	// if spider mode, update rotation based on floor
	function UpdateRotation(float DeltaTime, float maxPitch)
	{
        local rotator ViewRotation;
		local vector MyFloor, CrossDir, FwdDir, OldFwdDir, OldX, RealFloor;

		if ( bInterpolating || Pawn.bInterpolating )
		{
			ViewShake(deltaTime);
			return;
		}

		TurnTarget = None;
		bRotateToDesired = false;
		bSetTurnRot = false;

		if ( (Pawn.Base == None) || (Pawn.Floor == vect(0,0,0)) )
			MyFloor = vect(0,0,1);
		else
			MyFloor = Pawn.Floor;

		if ( MyFloor != OldFloor )
		{
			// smoothly change floor
			RealFloor = MyFloor;
			MyFloor = Normal(6*DeltaTime * MyFloor + (1 - 6*DeltaTime) * OldFloor);
			if ( (RealFloor Dot MyFloor) > 0.999 )
				MyFloor = RealFloor;

			// translate view direction
			CrossDir = Normal(RealFloor Cross OldFloor);
			FwdDir = CrossDir Cross MyFloor;
			OldFwdDir = CrossDir Cross OldFloor;
			ViewX = MyFloor * (OldFloor Dot ViewX)
						+ CrossDir * (CrossDir Dot ViewX)
						+ FwdDir * (OldFwdDir Dot ViewX);
			ViewX = Normal(ViewX);

			ViewZ = MyFloor * (OldFloor Dot ViewZ)
						+ CrossDir * (CrossDir Dot ViewZ)
						+ FwdDir * (OldFwdDir Dot ViewZ);
			ViewZ = Normal(ViewZ);
			OldFloor = MyFloor;
			ViewY = Normal(MyFloor Cross ViewX);
		}

		if ( (aTurn != 0) || (aLookUp != 0) )
		{
			// adjust Yaw based on aTurn
			if ( aTurn != 0 )
				ViewX = Normal(ViewX + 2 * ViewY * Sin(0.0005*DeltaTime*aTurn));

			// adjust Pitch based on aLookUp
			if ( aLookUp != 0 )
			{
				OldX = ViewX;
				ViewX = Normal(ViewX + 2 * ViewZ * Sin(0.0005*DeltaTime*aLookUp));
				ViewZ = Normal(ViewX Cross ViewY);

				// bound max pitch
				if ( (ViewZ Dot MyFloor) < 0.707   )
				{
					OldX = Normal(OldX - MyFloor * (MyFloor Dot OldX));
					if ( (ViewX Dot MyFloor) > 0)
						ViewX = Normal(OldX + MyFloor);
					else
						ViewX = Normal(OldX - MyFloor);

					ViewZ = Normal(ViewX Cross ViewY);
				}
			}

			// calculate new Y axis
			ViewY = Normal(MyFloor Cross ViewX);
		}
		ViewRotation =  OrthoRotation(ViewX,ViewY,ViewZ);
		SetRotation(ViewRotation);
		ViewShake(deltaTime);
		ViewFlash(deltaTime);
		Pawn.FaceRotation(ViewRotation, deltaTime );
	}

	function bool NotifyLanded(vector HitNormal)
	{
		Pawn.SetPhysics(PHYS_Spider);
		return bUpdating;
	}

	function bool NotifyPhysicsVolumeChange( PhysicsVolume NewVolume )
	{
		if ( NewVolume.bWaterVolume )
			GotoState(Pawn.WaterMovementState);
		return false;
	}

	function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
	{
		local vector OldAccel;

		OldAccel = Pawn.Acceleration;
		Pawn.Acceleration = NewAccel;

		if ( bPressedJump )
			Pawn.DoJump(bUpdating);
	}

	function PlayerMove( float DeltaTime )
	{
		local vector NewAccel;
		local eDoubleClickDir DoubleClickMove;
		local rotator OldRotation, ViewRotation;
		local bool	bSaveJump;

		GroundPitch = 0;
		ViewRotation = Rotation;

		if ( !bKeyboardLook && (bLook == 0) && bCenterView )
		{
			// FIXME - center view rotation based on current floor
		}
		Pawn.CheckBob(DeltaTime,vect(0,0,0));

		// Update rotation.
		SetRotation(ViewRotation);
		OldRotation = Rotation;
		UpdateRotation(DeltaTime, 1);

		// Update acceleration.
		NewAccel = aForward*Normal(ViewX - OldFloor * (OldFloor Dot ViewX)) + aStrafe*ViewY;
		if ( VSize(NewAccel) < 1.0 )
			NewAccel = vect(0,0,0);

		if ( bPressedJump && Pawn.CannotJumpNow() )
		{
			bSaveJump = true;
			bPressedJump = false;
		}
		else
			bSaveJump = false;

		if ( Role < ROLE_Authority ) // then save this move and replicate it
			ReplicateMove(DeltaTime, NewAccel, DoubleClickMove, OldRotation - Rotation);
		else
			ProcessMove(DeltaTime, NewAccel, DoubleClickMove, OldRotation - Rotation);
		bPressedJump = bSaveJump;
	}

	function BeginState()
	{
		if ( Pawn.Mesh == None )
			Pawn.SetMesh();
		OldFloor = vect(0,0,1);
		GetAxes(Rotation,ViewX,ViewY,ViewZ);
		DoubleClickDir = DCLICK_None;
		Pawn.ShouldCrouch(false);
		bPressedJump = false;
		if (Pawn.Physics != PHYS_Falling)
			Pawn.SetPhysics(PHYS_Spider);
		GroundPitch = 0;
		Pawn.bCrawler = true;
		Pawn.SetCollisionSize(Pawn.Default.CollisionHeight,Pawn.Default.CollisionHeight);
	}

	function EndState()
	{
		GroundPitch = 0;
		if ( Pawn != None )
		{
			Pawn.SetCollisionSize(Pawn.Default.CollisionRadius,Pawn.Default.CollisionHeight);
			Pawn.ShouldCrouch(false);
			Pawn.bCrawler = Pawn.Default.bCrawler;
		}
	}
}

// Player movement.
// Player Swimming
state PlayerSwimming
{
ignores SeePlayer, HearNoise, Bump;

	function bool WantsSmoothedView()
	{
		return ( !Pawn.bJustLanded );
	}

	function bool NotifyLanded(vector HitNormal)
	{
		if ( Pawn.PhysicsVolume.bWaterVolume )
			Pawn.SetPhysics(PHYS_Swimming);
		else
			GotoState(Pawn.LandMovementState);
		return bUpdating;
	}

	function bool NotifyPhysicsVolumeChange( PhysicsVolume NewVolume )
	{
		local actor HitActor;
		local vector HitLocation, HitNormal, checkpoint;

		if ( !NewVolume.bWaterVolume )
		{
			Pawn.SetPhysics(PHYS_Falling);
            if ( Pawn.Velocity.Z > 0 )
            {
			    if (Pawn.bUpAndOut && Pawn.CheckWaterJump(HitNormal)) //check for waterjump
			    {
				    Pawn.velocity.Z = FMax(Pawn.JumpZ,420) + 2 * Pawn.CollisionRadius; //set here so physics uses this for remainder of tick
				    GotoState(Pawn.LandMovementState);
			    }
			    else if ( (Pawn.Velocity.Z > 160) || !Pawn.TouchingWaterVolume() )
				    GotoState(Pawn.LandMovementState);
			    else //check if in deep water
			    {
				    checkpoint = Pawn.Location;
				    checkpoint.Z -= (Pawn.CollisionHeight + 6.0);
				    HitActor = Trace(HitLocation, HitNormal, checkpoint, Pawn.Location, false);
				    if (HitActor != None)
					    GotoState(Pawn.LandMovementState);
				    else
				    {
					    Enable('Timer');
					    SetTimer(0.7,false);
				    }
			    }
		    }
        }
		else
		{
			Disable('Timer');
			Pawn.SetPhysics(PHYS_Swimming);
		}
		return false;
	}

	function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
	{
		local vector X,Y,Z, OldAccel;

		GetAxes(Rotation,X,Y,Z);
		OldAccel = Pawn.Acceleration;
		Pawn.Acceleration = NewAccel;
		Pawn.bUpAndOut = ((X Dot Pawn.Acceleration) > 0) && ((Pawn.Acceleration.Z > 0) || (Rotation.Pitch > 2048));
		if ( !Pawn.PhysicsVolume.bWaterVolume ) //check for waterjump
			NotifyPhysicsVolumeChange(Pawn.PhysicsVolume);
	}

	function PlayerMove(float DeltaTime)
	{
		local rotator oldRotation;
		local vector X,Y,Z, NewAccel;

		GetAxes(Rotation,X,Y,Z);

		NewAccel = aForward*X + aStrafe*Y + aUp*vect(0,0,1);
		if ( VSize(NewAccel) < 1.0 )
			NewAccel = vect(0,0,0);

		//add bobbing when swimming
		Pawn.CheckBob(DeltaTime, Y);

		// Update rotation.
		oldRotation = Rotation;
		UpdateRotation(DeltaTime, 2);

		if ( Role < ROLE_Authority ) // then save this move and replicate it
			ReplicateMove(DeltaTime, NewAccel, DCLICK_None, OldRotation - Rotation);
		else
			ProcessMove(DeltaTime, NewAccel, DCLICK_None, OldRotation - Rotation);
		bPressedJump = false;
	}

	function Timer()
	{
		if ( !Pawn.PhysicsVolume.bWaterVolume && (Role == ROLE_Authority) )
			GotoState(Pawn.LandMovementState);

		Disable('Timer');
	}

	function BeginState()
	{
		Disable('Timer');
		Pawn.SetPhysics(PHYS_Swimming);
	}
}

state PlayerFlying
{
ignores SeePlayer, HearNoise, Bump;

	function PlayerMove(float DeltaTime)
	{
		local vector X,Y,Z;

		GetAxes(Rotation,X,Y,Z);

		Pawn.Acceleration = aForward*X + aStrafe*Y;
		if ( VSize(Pawn.Acceleration) < 1.0 )
			Pawn.Acceleration = vect(0,0,0);
		if ( bCheatFlying && (Pawn.Acceleration == vect(0,0,0)) )
			Pawn.Velocity = vect(0,0,0);
		// Update rotation.
		UpdateRotation(DeltaTime, 2);

		if ( Role < ROLE_Authority ) // then save this move and replicate it
			ReplicateMove(DeltaTime, Pawn.Acceleration, DCLICK_None, rot(0,0,0));
		else
			ProcessMove(DeltaTime, Pawn.Acceleration, DCLICK_None, rot(0,0,0));
	}

	function BeginState()
	{
		Pawn.SetPhysics(PHYS_Flying);
	}
}

state PlayerRocketing
{
ignores SeePlayer, HearNoise, Bump;

	/* ServerMove()
	- replicated function sent by client to server - contains client movement and firing info
	Passes acceleration in components so it doesn't get rounded.
	IGNORE VANILLA SERVER MOVES
	*/
	function ServerMove
	(
		float TimeStamp,
		vector InAccel,
		vector ClientLoc,
		bool NewbRun,
		bool NewbDuck,
		bool NewbJumpStatus,
		bool NewbDoubleJump,
		eDoubleClickDir DoubleClickMove,
		byte ClientRoll,
		int View,
		optional byte OldTimeDelta,
		optional int OldAccel
	)
	{
		if ( CurrentTimeStamp < TimeStamp )
	       Pawn.AutonomousPhysics(TimeStamp - CurrentTimeStamp);
		CurrentTimeStamp = TimeStamp;
		ServerTimeStamp = Level.TimeSeconds;
	}

	function RocketServerMove
	(
		float TimeStamp,
		vector InAccel,
		vector ClientLoc,
		byte ClientRoll,
		int View
	)
	{
		//if ( InAccel Dot Pawn.Velocity < 0 )
		//	InAccel = 0.1 * Pawn.AccelRate * Normal(Pawn.Velocity);
		Global.ServerMove(TimeStamp,InAccel,ClientLoc,false,false,false,false, DCLICK_NONE,ClientRoll,View);
	}

    function PlayerMove(float DeltaTime)
    {
		Pawn.UpdateRocketAcceleration(DeltaTime,aTurn,aLookUp);
		SetRotation(Pawn.Rotation);
		if ( Role < ROLE_Authority ) // then save this move and replicate it
			ReplicateMove(DeltaTime, Pawn.Acceleration, DCLICK_None, rot(0,0,0));
		else
			ProcessMove(DeltaTime, Pawn.Acceleration, DCLICK_None, rot(0,0,0));
	}

    function BeginState()
    {
        Pawn.SetPhysics(PHYS_Flying);
    }
}

function bool IsSpectating()
{
	return false;
}

function bool IsFieldPromoting()
{
	return false;
}

function bool IsViewingDeadBody()
{
	return false;
}

state BaseSpectating
{
	function bool IsSpectating()
	{
		return false;
	}

	function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
	{
		Acceleration = NewAccel;
        MoveSmooth(SpectateSpeed * Normal(Acceleration) * DeltaTime);
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X,Y,Z;

		if ( (Pawn(ViewTarget) != None) && (Level.NetMode == NM_Client) )
		{
			if ( Pawn(ViewTarget).bSimulateGravity )
				TargetViewRotation.Roll = 0;
			BlendedTargetViewRotation.Pitch = BlendRot(DeltaTime, BlendedTargetViewRotation.Pitch, TargetViewRotation.Pitch & 65535);
			BlendedTargetViewRotation.Yaw = BlendRot(DeltaTime, BlendedTargetViewRotation.Yaw, TargetViewRotation.Yaw & 65535);
			BlendedTargetViewRotation.Roll = BlendRot(DeltaTime, BlendedTargetViewRotation.Roll, TargetViewRotation.Roll & 65535);
		}
		GetAxes(Rotation,X,Y,Z);

		Acceleration = 0.02 * (aForward*X + aStrafe*Y + aUp*vect(0,0,1));

		UpdateRotation(DeltaTime, 1);

		if ( Role < ROLE_Authority ) // then save this move and replicate it
			ReplicateMove(DeltaTime, Acceleration, DCLICK_None, rot(0,0,0));
		else
			ProcessMove(DeltaTime, Acceleration, DCLICK_None, rot(0,0,0));
	}
}

state Scripting
{
	// FIXME - IF HIT FIRE, AND NOT bInterpolating, Leave script
	exec function Fire( optional float F )
	{
	}

	exec function AltFire( optional float F )
	{
		Fire(F);
	}
}

function ServerViewNextPlayer()
{
    local Controller C, Pick;
    local bool bFound, bRealSpec, bWasSpec;
	local TeamInfo RealTeam;

    bRealSpec = PlayerReplicationInfo.bOnlySpectator;
    bWasSpec = !bBehindView && (ViewTarget != Pawn) && (ViewTarget != self);
    PlayerReplicationInfo.bOnlySpectator = true;
    RealTeam = PlayerReplicationInfo.Team;

	Log( self$ " PlayerController:Spectating::ServerViewNextPlayer()", 'PSV');

	// view next player
	for ( C=Level.ControllerList; C!=None; C=C.NextController )
	{
        if ( Level.Game.CanSpectate(self,true,C) )
		{
			if ( Pick == None )
                Pick = C;
			if ( bFound )
			{
                Pick = C;
				break;
			}
			else
                bFound = ( (RealViewTarget == C) || (ViewTarget == C) );
		}
	}
	
    PlayerReplicationInfo.Team = RealTeam;
	SetViewTarget(Pick);
    //ClientSetViewTarget(Pick); //SDJ 10/17/2004: SetViewTarget() already does this.
    if ( (ViewTarget == self) || bWasSpec )
		bBehindView = false;
	else
		bBehindView = true; //bChaseCam;
    ClientSetBehindView(bBehindView);
    PlayerReplicationInfo.bOnlySpectator = bRealSpec;
}

function ServerViewPreviousPlayer()
{
    local Controller C, Pick, Previous;
    local bool bFound, bRealSpec, bWasSpec;
	local TeamInfo RealTeam;

    bRealSpec = PlayerReplicationInfo.bOnlySpectator;
    bWasSpec = !bBehindView && (ViewTarget != Pawn) && (ViewTarget != self);
    PlayerReplicationInfo.bOnlySpectator = true;
    RealTeam = PlayerReplicationInfo.Team;

	Log( self$ " PlayerController:Spectating::ServerViewNextPlayer()", 'PSV');

	// view previous player
	Previous = None;
	for ( C=Level.ControllerList; C!=None; C=C.NextController )
	{
        if ( Level.Game.CanSpectate(self,true,C) )
		{
			bFound = ( (RealViewTarget == C) || (ViewTarget == C) );
			if (bFound == true)
			{
				if (Previous == None)
				{
					//We need to wrap around and get the last one in the list.
					for ( C=C; C!=None; C=C.NextController )
					{
						if ( Level.Game.CanSpectate(self,true,C) )
						{
							Previous = C;
						}
					}
				}
				
				Pick = Previous;
				break;
			}
			
			Previous = C;
		}
	}
	
    PlayerReplicationInfo.Team = RealTeam;
	SetViewTarget(Pick);
    if ( (ViewTarget == self) || bWasSpec )
		bBehindView = false;
	else
		bBehindView = true; //bChaseCam;
    ClientSetBehindView(bBehindView);
    PlayerReplicationInfo.bOnlySpectator = bRealSpec;
}

function ServerViewSelf()
{
	bBehindView = false;
    SetViewTarget(self);
    ClientSetViewTarget(self);
	ClientMessage(OwnCamera, 'Event');
}

function LoadPlayers()
{
	local int i;

	if ( GameReplicationInfo == None )
		return;

	for ( i=0; i<GameReplicationInfo.PRIArray.Length; i++ )
		GameReplicationInfo.PRIArray[i].UpdatePrecacheMaterials();
}

simulated function OnSpectatingBegin();

state Spectating extends BaseSpectating
{
	ignores SwitchWeapon, RestartLevel, ClientRestart, Suicide,
	 ThrowWeapon, NotifyPhysicsVolumeChange, NotifyHeadVolumeChange;

	function bool IsSpectating()
	{
		return true;
	}

	exec function Fire( optional float F )
	{
		bCameraRotationLocked = !bCameraRotationLocked;
	}

	function PlayerTick( float DeltaTime )
	{
		Global.PlayerTick( DeltaTime );
		
        // Make sure our view target isn't dead
		if ( (ViewTarget == None) || (!ViewTarget.IsA('Pawn')) || (Pawn(ViewTarget).IsDead()) )
		{
			//Log( self$ " PlayerController:state Spectating::PlayerTick() View target is dead, switching to next player", 'MP');
			SpectateNextSoldier( 0.0 );
		}
	}

	event PlayerCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation )
	{
		if (ViewTarget != None)
		{
			ViewActor = ViewTarget;
			CameraLocation = ViewTarget.Location;

			CalcBehindView(CameraLocation, CameraRotation, CameraDist * ViewTarget.Default.CollisionRadius);
		}
	}

	exec function SpectateNextSoldier( optional float F )
	{
		//Log( self$ " PlayerController:state Spectating::PlayerTick() Moving to next player", 'MP');
		ServerViewNextPlayer();
	}

	function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
	{
	}

	function PlayerMove(float DeltaTime)
	{
		UpdateRotation(DeltaTime, 1);
	}

	function BeginState()
	{
		OnSpectatingBegin();

		//log( self$" PlayerController::Spectating::BeginState()", 'MP' );

		if ( Pawn != None )
		{
			SetLocation(Pawn.Location);
			UnPossess();
		}
		bCollideWorld = true;
		bCameraRotationLocked = false;
		ServerViewNextPlayer();
	}

	function EndState()
	{
		PlayerReplicationInfo.bIsSpectator = false;
		bCollideWorld = false;
		bCameraRotationLocked = false;
	}
}

state Lobby
{
	function BeginState()
	{
		//log("PlayerController" @self @"entering Lobby state (MP)", 'MP');

		if ((Viewport(Player) != None) && (Player.SplitIndex == 0))
		{
			if (Role < ROLE_Authority)
			{
				ClientOpenMenu("GUI.gbx_MPLobbyClient");
			}
			else
			{
				ClientOpenMenu("GUI.gbx_MPLobbyServer");
			}
		}

		bIsInLobby = true;
	}

	function EndState()
	{
		bIsInLobby = false;
	}

Begin:
	// if the Pawn has a weapon (possile after reconnecting from a previous map), remove it (otherwise the breathing profile causes the view to sway)
	if (Pawn.Weapon != None)
	{
		Pawn.Weapon.Destroy();
		Pawn.Weapon = None;
	}
}

function bool IsOnline()
{
	return (Level.NetMode != NM_Standalone);
}

state Lobby_Skirmish_Base
{
	function BeginState()
	{
		if ((Viewport(Player) != None) && (Player.SplitIndex == 0))
		{
			// pc version is a bit different since we don't have splitscreen
			if (!CheckOnline())
			{
				log("Unknown client/server state.  Retrying lobby...", 'guilog');
				SetTimer(0.2, true);
			}
		}

		bIsInLobby = true;
	}

	function EndState()
	{
		bIsInLobby = false;
	}

	function OpenLobbyMenu(string lobbyMenu)
	{
		ClientOpenMenu(lobbyMenu,,"WAIT");
	}

	function bool CheckOnline()
	{
		local bool result;

		if ((Level.Game != None) && (Level.Game.MaxPlayers == 1))
		{
			OpenLobbyMenu("GUI.gbx_SkirmishLobbyServerOffline");
			result = true;
		}
		else if (IsOnline())
		{
			if (Role < ROLE_Authority)
			{
				OpenLobbyMenu("GUI.gbx_SkirmishLobbyClientOnline");
			}
			else
			{
				OpenLobbyMenu("GUI.gbx_SkirmishLobbyServerOnline");
			}

			result = true;
		}

		return result;
	}

	function Timer()
	{
		if (CheckOnline())
		{
			SetTimer(0.0, false);
		}
	}

Begin:
	// if the Pawn has a weapon (possile after reconnecting from a previous map), remove it (otherwise the breathing profile causes the view to sway)
	if (Pawn.Weapon != None)
	{
		Pawn.Weapon.Destroy();
		Pawn.Weapon = None;
	}
}

state Lobby_Skirmish extends Lobby_Skirmish_Base
{
	function BeginState()
	{
		log("PlayerController" @self @"entering Lobby state (SKIRMISH)", 'guilog');

		Super.BeginState();

		bIsInLobby = true;
	}

	function EndState()
	{
		bIsInLobby = false;
	}

	function OpenLobbyMenu(string lobbyMenu)
	{
		ClientOpenMenu(lobbyMenu);
	}

Begin:
	// if the Pawn has a weapon (possile after reconnecting from a previous map), remove it (otherwise the breathing profile causes the view to sway)
	if (Pawn.Weapon != None)
	{
		Pawn.Weapon.Destroy();
		Pawn.Weapon = None;
	}
}

state Lobby_Skirmish_Wait extends Lobby_Skirmish_Base
{
	function BeginState()
	{
		log("PlayerController" @self @"entering Lobby state (SKIRMISH WAIT)", 'guilog');

		Super.BeginState();

		bIsInLobby = true;
	}

	function EndState()
	{
		bIsInLobby = false;
	}

	function OpenLobbyMenu(string lobbyMenu)
	{
		ClientOpenMenu(lobbyMenu,,"WAIT");
	}
}

state LateJoinBase
{
	function BeginState()
	{
		log("PlayerController" @self @"entering LateJoinBase state", 'guilog');

		if (Viewport(Player) != None) 
		{
			ViewportReady();
		}
		else
		{
			SetTimer(0.2, true);
		}
	}

	function Timer()
	{
		if (Viewport(Player) != None)
		{
			SetTimer(0.0, false);
			ViewportReady();
		}
	}

	function ViewportReady();
}

state LateJoinToDebrefing extends LateJoinBase
{
	function ViewportReady()
	{
		GotoState('Debriefing');
	}
}

state LateJoinToDebrefing_Skirmish extends LateJoinBase
{
	function ViewportReady()
	{
		GotoState('Debriefing_Skirmish');
	}
}

state LateJoinToDebrefing_SkirmishLobby extends LateJoinBase
{
	function ViewportReady()
	{
		GotoState('Debriefing_SkirmishLobby');
	}
}

state Debriefing
{
	function BeginState()
	{
		//log("PlayerController" @self @"entering Debriefing state", 'MP');

		if ((Viewport(Player) != None) && (Player.SplitIndex == 0))
		{
			if (Role < ROLE_Authority)
			{
				ClientOpenMenu("GUI.gbx_MPDebriefingClient");
			}
			else
			{
				ClientOpenMenu("GUI.gbx_MPDebriefingServer");
			}
		}

		bIsInDebriefing = true;
	}

	function EndState()
	{
		bIsInDebriefing = false;
	}

	function KillAIControllers()
	{
		local Controller C, C_Next;

		for ( C=Level.ControllerList; C!=None; C = C_Next)
		{
			C_Next = C.NextController;

			if (PlayerController(C) == None)  // is this NOT a PlayerController?
			{
				if (C.Pawn != None)
				{
					C.Pawn.UnPossessed();
					C.Pawn = None;
				}

				C.Destroy();
			}
		}
	}

Begin:
	// if the Pawn has a weapon (possile after reconnecting from a previous map), remove it (otherwise the breathing profile causes the view to sway)
	if (Pawn.Weapon != None)
	{
		Pawn.Weapon.Destroy();
		Pawn.Weapon = None;
	}

	// kill off any Controllers that aren't PlayerControllers (we don't want AI doing stuff during the Debriefing screen)...
	KillAIControllers();
}

state Debriefing_Skirmish
{
	function BeginState()
	{
		local BaseGUIController GUIController;
		log("PlayerController" @self @"entering Lobby state (Debriefing_Skirmish)", 'guilog');

		PlayerReplicationInfo.SetLobbyAttached(false);
	
		GUIController = GetGUIController();


		if (GUIController.bIsDemoVersion)// && Level.GetLevelFileName() == "SKR_US_RAILYARD")
		{
			if (GUIController.ViewportOwner.Actor.GameReplicationInfo.WinningTeam == 1)
			{
				ConsoleCommand("DEMO_LEVEL_END_SKR");
			}
		}

		if ((Viewport(Player) != None) && (Player.SplitIndex == 0))
		{
			if ((Level.AuthMode == AM_SystemLink) || (Level.AuthMode == AM_Live))
			{
				if (Role < ROLE_Authority)
				{
					ClientOpenMenu("GUI.gbx_SkirmishGameOverClient");
				}
				else
				{
					ClientOpenMenu("GUI.gbx_SkirmishGameOverServer");
				}
			}
			else if (Player.SplitIndex == 0) // handles (Level.AuthMode == AM_SplitScreen) also
			{
				ClientOpenMenu("GUI.gbx_SkirmishGameOverServer");
			}
		}

		bIsInDebriefing = true;
	}

	function EndState()
	{
		bIsInDebriefing = false;
	}

	function KillAIControllers()
	{
		local Controller C, C_Next;

		for ( C=Level.ControllerList; C!=None; C = C_Next)
		{
			C_Next = C.NextController;

			if (PlayerController(C) == None)  // is this NOT a PlayerController?
			{
				if (C.Pawn != None)
				{
					C.Pawn.UnPossessed();
					C.Pawn = None;
				}

				C.Destroy();
			}
		}
	}

Begin:
	// if the Pawn has a weapon (possile after reconnecting from a previous map), remove it (otherwise the breathing profile causes the view to sway)
	if (Pawn.Weapon != None)
	{
		Pawn.Weapon.Destroy();
		Pawn.Weapon = None;
	}

	// kill off any Controllers that aren't PlayerControllers (we don't want AI doing stuff during the Debriefing screen)...
	KillAIControllers();
}

state Debriefing_SkirmishLobby
{
	function BeginState()
	{
		log("PlayerController" @self @"entering Lobby state (Debriefing_SkirmishLobby)", 'guilog');

		if ((Viewport(Player) != None) && (Player.SplitIndex == 0))
		{
			ClientCloseMenu(true,,true);

			if ((Level.Game != None) && (Level.Game.MaxPlayers == 1))
			{
				ClientOpenMenu("GUI.gbx_SkirmishLobbyServerOffline");
			}
			else if (IsOnline())
			{
				if (Role < ROLE_Authority)
				{
					ClientOpenMenu("GUI.gbx_SkirmishLobbyClientOnline");
				}
				else
				{
					ClientOpenMenu("GUI.gbx_SkirmishLobbyServerOnline");
				}
			}
			else
			{
				ClientOpenMenu("GUI.gbx_SkirmishLobbyServerOffline");
			}
		}

		bIsInDebriefing = true;
	}

	function EndState()
	{
		bIsInDebriefing = false;
	}

	function KillAIControllers()
	{
		local Controller C, C_Next;

		for ( C=Level.ControllerList; C!=None; C = C_Next)
		{
			C_Next = C.NextController;

			if (PlayerController(C) == None)  // is this NOT a PlayerController?
			{
				if (C.Pawn != None)
				{
					C.Pawn.UnPossessed();
					C.Pawn = None;
				}

				C.Destroy();
			}
		}
	}

Begin:
	// if the Pawn has a weapon (possile after reconnecting from a previous map), remove it (otherwise the breathing profile causes the view to sway)
	if (Pawn.Weapon != None)
	{
		Pawn.Weapon.Destroy();
		Pawn.Weapon = None;
	}

	// kill off any Controllers that aren't PlayerControllers (we don't want AI doing stuff during the Debriefing screen)...
	KillAIControllers();
}

auto state PlayerWaiting extends BaseSpectating
{
ignores SeePlayer, HearNoise, NotifyBump, TakeDamage, PhysicsVolumeChange, NextWeapon, PrevWeapon, SwitchToBestWeapon;

	exec function Jump( optional float F )
	{
	}

	exec function Suicide()
	{
	}

	function ChangeTeam( int N )
	{
        Level.Game.ChangeTeam(self, N, true);
	}

    function ServerRestartPlayer()
	{
		if ( Level.TimeSeconds < WaitDelay )
			return;
		if ( Level.NetMode == NM_Client )
			return;
		if ( Level.Game.bWaitingToStartMatch )
			PlayerReplicationInfo.bReadyToPlay = true;
		else
			Level.Game.RestartPlayer(self);
	}

	exec function Fire(optional float F)
	{
	}

	exec function AltFire(optional float F)
	{
	}

	function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
	{
	}

	
	function PlayerMove(float DeltaTime)
	{
		UpdateRotation(DeltaTime, 1);

		if ( Role < ROLE_Authority ) // then save this move and replicate it
			ReplicateMove(DeltaTime, Acceleration, DCLICK_None, rot(0,0,0));
		else
			ProcessMove(DeltaTime, Acceleration, DCLICK_None, rot(0,0,0));
	}
	

	function EndState()
	{
		if ( Pawn != None )
			Pawn.SetMesh();
        if ( PlayerReplicationInfo != None )
			PlayerReplicationInfo.SetWaitingPlayer(false);
		bCollideWorld = false;
	}

	function BeginState()
	{
		if ( PlayerReplicationInfo != None )
			PlayerReplicationInfo.SetWaitingPlayer(true);
		bCollideWorld = true;
	}
}

state WaitingForPawn extends BaseSpectating
{
ignores SeePlayer, HearNoise, KilledBy, SwitchWeapon;

	exec function Fire( optional float F )
	{
		AskForPawn();
	}

	exec function AltFire( optional float F )
	{
	}

	function LongClientAdjustPosition
	(
		float TimeStamp,
		name newState,
		EPhysics newPhysics,
		float NewLocX,
		float NewLocY,
		float NewLocZ,
		float NewVelX,
		float NewVelY,
		float NewVelZ,
		Actor NewBase,
		float NewFloorX,
		float NewFloorY,
		float NewFloorZ
	)
	{
		if ( newState == 'GameEnded' )
			GotoState(newState);
	}

	function PlayerTick(float DeltaTime)
	{
		Global.PlayerTick(DeltaTime);

		if ( Pawn != None )
		{
			Pawn.Controller = self;
            Pawn.bUpdateEyeHeight = true;
			ClientRestart(Pawn);
		}
        else if ( (TimerRate <= 0.0) || (TimerRate > 1.0) )
		{
			SetTimer(0.2,true);
			AskForPawn();
		}
	}

	function Timer()
	{
		AskForPawn();
	}

	function BeginState()
	{
		SetTimer(0.2, true);
        AskForPawn();
	}

	function EndState()
	{
		bBehindView = false;
		SetTimer(0.0, false);
	}
}

function ClientGameEnded()
{
	Super.ClientGameEnded();

	Log(self $ " PlayerController::ClientGameEnded() called", 'JWS');
}

function ClientLateJoinToDebrefing(name debriefingState)
{
	GotoState(debriefingState);
}

state GameEnded
{
ignores SeePlayer, HearNoise, KilledBy, NotifyBump, HitWall, NotifyHeadVolumeChange, NotifyPhysicsVolumeChange, Falling, TakeDamage, Suicide;

	function ServerReStartPlayer()
	{
	}

	function bool IsSpectating()
	{
		return false;
	}

	function ThrowWeapon()
	{
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X,Y,Z;
		local Rotator ViewRotation;

		GetAxes(Rotation,X,Y,Z);
		// Update view rotation.

		if ( !bFixedCamera )
		{
			ViewRotation = Rotation;
			ViewRotation.Yaw += 32.0 * DeltaTime * aTurn;
			ViewRotation.Pitch += 32.0 * DeltaTime * aLookUp;
			ViewRotation.Pitch = ViewRotation.Pitch & 65535;
			If ((ViewRotation.Pitch > 18000) && (ViewRotation.Pitch < 49152))
			{
				If (aLookUp > 0)
					ViewRotation.Pitch = 18000;
				else
					ViewRotation.Pitch = 49152;
			}
			SetRotation(ViewRotation);
		}
		else if ( ViewTarget != None )
			SetRotation(ViewTarget.Rotation);

		ViewShake(DeltaTime);
		ViewFlash(DeltaTime);

		if ( Role < ROLE_Authority ) // then save this move and replicate it
			ReplicateMove(DeltaTime, vect(0,0,0), DCLICK_None, rot(0,0,0));
		else
			ProcessMove(DeltaTime, vect(0,0,0), DCLICK_None, rot(0,0,0));
		bPressedJump = false;
	}

	function ServerMove
	(
		float TimeStamp,
		vector InAccel,
		vector ClientLoc,
		bool NewbRun,
		bool NewbDuck,
		bool NewbJumpStatus,
        bool NewbDoubleJump,
		eDoubleClickDir DoubleClickMove,
		byte ClientRoll,
		int View,
		optional byte OldTimeDelta,
		optional int OldAccel
	)
	{
        Global.ServerMove(TimeStamp, InAccel, ClientLoc, NewbRun, NewbDuck, NewbJumpStatus,NewbDoubleJump,
							DoubleClickMove, ClientRoll, (32767 & (Rotation.Pitch/2)) * 32768 + (32767 & (Rotation.Yaw/2)) );

	}

	function FindGoodView()
	{
		local vector cameraLoc;
		local rotator cameraRot, ViewRotation;
		local int tries, besttry;
		local float bestdist, newdist;
		local int startYaw;
		local actor ViewActor;

		ViewRotation = Rotation;
		ViewRotation.Pitch = 56000;
		tries = 0;
		besttry = 0;
		bestdist = 0.0;
		startYaw = ViewRotation.Yaw;

		for (tries=0; tries<16; tries++)
		{
			cameraLoc = ViewTarget.Location;
			SetRotation(ViewRotation);
			PlayerCalcView(ViewActor, cameraLoc, cameraRot);
			newdist = VSize(cameraLoc - ViewTarget.Location);
			if (newdist > bestdist)
			{
				bestdist = newdist;
				besttry = tries;
			}
			ViewRotation.Yaw += 4096;
		}

		ViewRotation.Yaw = startYaw + besttry * 4096;
		SetRotation(ViewRotation);
	}

	function Timer()
	{
		if (!bIsEndingMission)
		{
			if (Level.NetMode == NM_Client || Level.NetMode == NM_ListenServer)
			{
				if ( GameReplicationInfo.GameType == GT_SKIRMISH )
					GotoState('Debriefing_Skirmish');
				else
					GotoState('Debriefing');
			}
		}
	}

	function LongClientAdjustPosition
	(
		float TimeStamp,
		name newState,
		EPhysics newPhysics,
		float NewLocX,
		float NewLocY,
		float NewLocZ,
		float NewVelX,
		float NewVelY,
		float NewVelZ,
		Actor NewBase,
		float NewFloorX,
		float NewFloorY,
		float NewFloorZ
	)
	{
	}

	function BeginState()
	{
		local Pawn P;

		EndZoom();
		if (Level.NetMode != NM_Standalone)
		{
			bFixedCamera = true;
		}

        FOVAngle = DesiredFOV;
		bFire = 0;
		bAltFire = 0;
		bMeleeFire = 0;
		if ( Pawn != None )
		{
			Pawn.Velocity = vect(0,0,0);
			Pawn.SetPhysics(PHYS_None);
			Pawn.AmbientSound = None;
			Pawn.bSpecialHUD = false;
 			Pawn.bNoWeaponFiring = true;
			Pawn.SimAnim.AnimRate = 0;
			Pawn.bPhysicsAnimUpdate = false;
			Pawn.StopAnimating();
            Pawn.SetCollision(true,false,false);
            StopFiring();
 			Pawn.bIgnoreForces = true;
		}
		
		bFrozen = true;
		if ( !bFixedCamera )
		{
			FindGoodView();
			bBehindView = true;
		}
		if (!bIsEndingMission)
		{
			SetTimer(5, false);
		}
		ForEach DynamicActors(class'Pawn', P)
		{
			if ( P.Role == ROLE_Authority )
				P.RemoteRole = ROLE_DumbProxy;
			P.SetCollision(true,false,false);
			P.AmbientSound = None;
 			P.bNoWeaponFiring = true;
			P.Velocity = vect(0,0,0);
			P.SetPhysics(PHYS_None);
            P.bPhysicsAnimUpdate = false;
            P.StopAnimating();
            P.bIgnoreForces = true;
		}
	}

Begin:
}

state Dead
{
ignores SeePlayer, HearNoise, KilledBy, SwitchWeapon, NextWeapon, PrevWeapon;

	function bool IsDead()
	{
		return true;
	}

	function ServerReStartPlayer()
	{
		Super.ServerRestartPlayer();
	}

	exec function Fire( optional float F )
	{
		if ( bFrozen )
		{
			if ( (TimerRate <= 0.0) || (TimerRate > 1.0) )
				bFrozen = false;
			return;
		}
        LoadPlayers();
		ServerReStartPlayer();
	}

	exec function AltFire( optional float F )
	{
		Fire(F);
	}

	function ServerMove
	(
		float TimeStamp,
		vector Accel,
		vector ClientLoc,
		bool NewbRun,
		bool NewbDuck,
		bool NewbJumpStatus,
        bool NewbDoubleJump,
		eDoubleClickDir DoubleClickMove,
		byte ClientRoll,
		int View,
		optional byte OldTimeDelta,
		optional int OldAccel
	)
	{
		Global.ServerMove(
					TimeStamp,
					Accel,
					ClientLoc,
					false,
					false,
					false,
                    false,
					DoubleClickMove,
					ClientRoll,
					View);
	}

	function PlayerMove(float DeltaTime)
	{
		local vector X,Y,Z;
		local rotator ViewRotation;

		if ( !bFrozen )
		{
			if ( bPressedJump )
			{
				Fire(0);
				bPressedJump = false;
			}
			GetAxes(Rotation,X,Y,Z);
			// Update view rotation.
			ViewRotation = Rotation;
			ViewRotation.Yaw += 32.0 * DeltaTime * aTurn;
			ViewRotation.Pitch += 32.0 * DeltaTime * aLookUp;
			ViewRotation.Pitch = ViewRotation.Pitch & 65535;
			If ((ViewRotation.Pitch > 18000) && (ViewRotation.Pitch < 49152))
			{
				If (aLookUp > 0)
					ViewRotation.Pitch = 18000;
				else
					ViewRotation.Pitch = 49152;
			}
			SetRotation(ViewRotation);
			if ( Role < ROLE_Authority ) // then save this move and replicate it
				ReplicateMove(DeltaTime, vect(0,0,0), DCLICK_None, rot(0,0,0));
		}
        else if ( (TimerRate <= 0.0) || (TimerRate > 1.0) )
			bFrozen = false;

		ViewShake(DeltaTime);
		ViewFlash(DeltaTime);
	}

	function FindGoodView()
	{
		local vector cameraLoc;
		local rotator cameraRot, ViewRotation;
		local int tries, besttry;
		local float bestdist, newdist;
		local int startYaw;
		local actor ViewActor;

		////log("Find good death scene view");
		ViewRotation = Rotation;
		ViewRotation.Pitch = 56000;
		tries = 0;
		besttry = 0;
		bestdist = 0.0;
		startYaw = ViewRotation.Yaw;

		for (tries=0; tries<16; tries++)
		{
			cameraLoc = ViewTarget.Location;
			SetRotation(ViewRotation);
			PlayerCalcView(ViewActor, cameraLoc, cameraRot);
			newdist = VSize(cameraLoc - ViewTarget.Location);
			if (newdist > bestdist)
			{
				bestdist = newdist;
				besttry = tries;
			}
			ViewRotation.Yaw += 4096;
		}

		ViewRotation.Yaw = startYaw + besttry * 4096;
		SetRotation(ViewRotation);
	}

	function Timer()
	{
		if (!bFrozen)
			return;

		bFrozen = false;
		bPressedJump = false;
	}

	function BeginState()
	{
		if ( (Pawn != None) && (Pawn.Controller == self) )
			Pawn.Controller = None;
		EndZoom();
		FOVAngle = DesiredFOV;
		Pawn = None;
		Enemy = None;
		bBehindView = true;
		bFrozen = true;
		bJumpStatus = false;
		bPressedJump = false;
        bBlockCloseCamera = true;
		bValidBehindCamera = false;
		FindGoodView();
        SetTimer(1.0, false);
		CleanOutSavedMoves();
	}

	function EndState()
	{
		bBlockCloseCamera = false;
		CleanOutSavedMoves();
		Velocity = vect(0,0,0);
		Acceleration = vect(0,0,0);
        if ( !PlayerReplicationInfo.bOutOfLives )
			bBehindView = false;
		bPressedJump = false;
}
Begin:
    Sleep(3.0);
}

//------------------------------------------------------------------------------
// Control options
function ChangeStairLook( bool B )
{
	bLookUpStairs = B;
	if ( bLookUpStairs )
		bAlwaysMouseLook = false;
}

function ChangeAlwaysMouseLook(Bool B)
{
	bAlwaysMouseLook = B;
	if ( bAlwaysMouseLook )
		bLookUpStairs = false;
}

// Replace with good code

function BaseGUIController GetGUIController()
{
	local PlayerController PC;

	for( PC = Level.PlayerControllerList; PC != None; PC = PC.nextPlayerController )
	{
		if (( Viewport(PC.Player) != None ) && (PC.Player.GUIController != None))
		{
			return PC.Player.GUIController;
		}
	}

	log("Warning: Could not find GUIController.", 'guilog');
	return None;
}

simulated function PreloadMenu(string Menu)
{
	local BaseGUIController GUIController;
	GUIController = GetGUIController();
	if (GUIController == None) return;

	GUIController.PreloadMenu(Menu);
}

event ClientOpenMenu (string Menu, optional bool bDisconnect, optional string Msg1, optional string Msg2, optional bool bAvoidDuplicates)
{
	OpenMenu(Menu, bDisconnect, Msg1, Msg2, bAvoidDuplicates);
}

event ClientCloseMenu(optional bool bCloseAll, optional bool bCancel, optional bool bLeaveTopMost)
{
	CloseMenu(bCloseAll, bCancel, bLeaveTopMost);
}

// From UT2k4 2005-03-23 JWS
function ClientNetworkMessage(string ParamA, string ParamB)
{
	ClientOpenMenu(class'GameEngine'.default.ConnectErrorMenuClass, true, ParamA, ParamB);
}

simulated function ClientTriggerEvent(Name EventName, Actor Other, Pawn EventInstigator)
{
	TriggerEvent(EventName, Other, EventInstigator);
}

// non-replicated versions of the menu open/close functions
event OpenMenu (string Menu, optional bool bDisconnect, optional string Msg1, optional string Msg2, optional bool bAvoidDuplicates)
{
	local BaseGUIController GUIController;
	GUIController = GetGUIController();

	log("PlayerController(" $self $") OpenMenu" @menu @"using GUIController" @GUIController, 'guilog');
	if (GUIController == None) return;

	GUIController.OpenMenu(Menu, Msg1, Msg2, bAvoidDuplicates);

	if (bDisconnect)
		ConsoleCommand("Disconnect");
}

event CloseMenu(optional bool bCloseAll, optional bool bCancel, optional bool bLeaveTopMost)
{
	local BaseGUIController GUIController;
	GUIController = GetGUIController();

	log("PlayerController(" $self $") ClientCloseMenu using GUIController" @GUIController, 'guilog');
	if (GUIController == None) return;

	if (bCloseAll)
		GUIController.CloseAll(bCancel, bLeaveTopMost);
	else
		GUIController.CloseMenu(bCancel);
}

event bool MenuIsOpen(string MenuClassName)
{
	local bool result;
	local BaseGUIController GUIController;
	GUIController = GetGUIController();

	if (GUIController != None)
	{
		result = GUIController.MenuIsOpen(MenuClassName);
	}
	
	return result;
}

event bool MenuIsActive()
{
	local BaseGUIController GUIController;

	GUIController = GetGUIController();
	if (GUIController != None)
		return GUIController.bActive;
	
	return false;
}

function DisplayMissionFinished(bool bSuccess, optional string params)
{
	local BaseGUIController GUIController;
	GUIController = GetGUIController();
	
	if ((Level.NetMode != NM_Standalone) || Level.IsMenuMap())
		return;

	if (bSuccess)
	{
		// DEMO UBI STATS UPDATE
		if (GUIController.bIsDemoVersion && Level.GetLevelFileName() == "D08_1030_CLOSEQUARTERS")
		{
			log("CLOSE QUARTERS IS WON!",'CRG');
			ConsoleCommand("DEMO_LEVEL_END_CQ");
			ConsoleCommand("DEMO_COMPLETED");
		}
	
		ClientOpenMenu(class'GameEngine'.default.SuccessMenuClass,, params);
	}
	else
		ClientOpenMenu(class'GameEngine'.default.FailedMenuClass,, params);
}

function bool CanRestartPlayer()
{
    return !PlayerReplicationInfo.bOnlySpectator;
}

event ServerSetVoiceBan( bool voiceBanned )
{
	PlayerReplicationInfo.bVoiceBanned = voiceBanned;
}

event ServerSetHasCommunicator( bool hasCommunicator )
{
	PlayerReplicationInfo.bHasCommunicator = hasCommunicator;
}

// jij ---
event ServerChangeChannel( PlayerController Player, XboxAddr XbAddr, int PortNo, int Channel )
{
	if ( (Player.PlayerReplicationInfo != None) && (Player.PlayerReplicationInfo.VoiceChatterHandle == 0) )
	{
		Player.PlayerReplicationInfo.VoiceChatterHandle = GetNextVoiceChatterHandle();
		log("Assigned voice chatter handle " $ Player.PlayerReplicationInfo.VoiceChatterHandle, 'MP');
	}

	XbAddr.GamerTag = Player.GamerTag;
	XbAddr.VoiceChatterHandle = Player.PlayerReplicationInfo.VoiceChatterHandle;

    if( (Level.NetMode == NM_DedicatedServer) || (Level.NetMode == NM_ListenServer) )
    {
        if (Channel == -1)
        {
            // select the best channel for this client to be in
            Level.Game.JoinBestVoiceChannel(Player, xbAddr, PortNo, true);
        }
        else if (Channel == -2)
        {
            // client wants to leave the channel, notify everyone
            Level.Game.LeaveVoiceChannel(Player, xbAddr, PortNo, Channel, true);
        }
        else if (Channel == -3)
        {
            // client wants to join best channel, but from script (so no XboxAddr/PortNo)
            Level.Game.JoinBestVoiceChannel(Player, xbAddr, PortNo, false);
        }
        else if (Channel <= -4)
        {
            // client wants to join a specific channel, but from script (so no XboxAddr/PortNo)
            Channel = -Channel;
            Channel -= 4;
            Level.Game.JoinVoiceChannel(Player, xbAddr, PortNo, Channel, false);
        }
        else
        {
            // try to join the specified channel, if it is not already full
            Level.Game.JoinVoiceChannel(Player, xbAddr, PortNo, Channel, true);
        }
    }
}

simulated function ClientChangeVoiceChatter( XboxAddr xbAddr, int PortNo, bool Add, optional bool isLocalChatter )
{
	ChangeVoiceChatter( xbAddr, PortNo, Add, isLocalChatter );
}

simulated function ClientLeaveVoiceChat()
{
	LeaveVoiceChat();
}

simulated function ClientChangeChannel(int Channel)
{
    VoiceChannel = Channel;
    if (PlayerReplicationInfo != None)
        PlayerReplicationInfo.VoiceChannel = Channel;
}

native final function LeaveVoiceChat();
native final function ChangeVoiceChatter( XboxAddr xbAddr, int PortNo, bool Add, bool isLocalChatter );
native final function int GetNextVoiceChatterHandle();
// --- jij

//--------------------- Demo recording stuff

// Called on the client during client-side demo recording
simulated event StartClientDemoRec()
{
	// Here we replicate functions which the demo never saw.
	DemoClientSetHUD( MyHud.Class, MyHud.ScoreBoard.Class );

	// tell server to replicate more stuff to me
	bClientDemo = true;
	ServerSetClientDemo();
}

function ServerSetClientDemo()
{
	bClientDemo = true;
}

// Called on the playback client during client-side demo playback
simulated function DemoClientSetHUD(class<HUD> newHUDClass, class<Scoreboard> newScoringClass )
{
	if( MyHUD == None )
	{
		ClientSetHUD( newHUDClass, newScoringClass );
	}
}

function CalculateTargetAngularVelocity( out AimAssistParameters Params )
{
	local vector p, v;
	local float r, rr;

	// Calculate target lead direction/rate
	p = Pawn.Location - Params.FoundTarget.Location;	// vector from target to player
	v = Pawn.Velocity - Params.FoundTarget.Velocity;  // relative velocity of target to player
	rr = p.X*p.X + p.Y*p.Y;
	r  = sqrt(rr);

	// Returns radians, convert to rotational units
	Params.TargetAngularVelocity.yaw = FClamp( (((p.X*v.Y - p.Y*v.X)/rr) * 32768)/Pi, -32768, 32768 );  // Max yaw adjustment is +/- 180 deg.
	Params.TargetAngularVelocity.pitch = FClamp( ((r*v.Z - p.Z/r*(p.X*v.X + p.Y*v.Y))/(rr + p.Z*p.Z) * 32768)/Pi, -16384, 16384 ); // Max pitch adjustment is +/- 90 deg.
}

function bool GetAutoAimTarget( out AimAssistParameters Params )
{
	local Actor A, HitActor;
	local Pawn TestPawn;
	local vector RotationVector, TargetVector, AimToTarget, StartTrace, EndTrace, HitNormal, HitLocation;
	local float AimAngle;

	if( Pawn == None )
	{
		return false;
	}

	//Perf_Begin("SJP+++ GetAutoAimTarget");

	// Clear the output variables in case they were already set
	Params.FoundTarget = None;
	Params.AimToTargetVector = vect(0,0,0);

	if( Params.TargetBaseClass == None )
		return false;

	// My view rotation vector
	RotationVector = Vector( Pawn.GetViewRotation() );

	foreach DynamicActors( Params.TargetBaseClass, A )
	{
		TestPawn = Pawn(A);

		// Don't worry about myself or dead things or friends
		if( TestPawn == None || TestPawn == Pawn || TestPawn.IsDead() || TestPawn.Controller == None || TestPawn.Controller.SameTeamAs( Self ))
			continue;

		// Vector from player to target
		TargetVector = TestPawn.Location - Pawn.Location;

		// Skip pawns that are out of range, if specified
		if( Params.SearchRadius != 0.0 && VSizeSquared(TargetVector) > Params.SearchRadius * Params.SearchRadius )
			continue;

		AimAngle = ACos(Normal(TargetVector) Dot RotationVector) * 57.2957795; // 180/Pi ~= 57.2957795

		// Only worry about pawns in our view
		if( AimAngle < DesiredFOV / 2 )
		{
			// Shortest distance perpendicular from player's aim vector to target Pawn
			AimToTarget = RotationVector Cross TargetVector;

			if( (Params.AimStyle == AimAssistStyle.LeadTarget && AimAngle <= Params.LeadTargetMaxAngle) ||
				(Params.AimStyle == AimAssistStyle.StickToTarget && VSize(AimToTarget) <= Params.AimAlignmentThreshold) )
			{
				// Finally, make sure the selected target is visible

				StartTrace = Pawn.Location + Pawn.EyePosition();
				EndTrace = TestPawn.Location + TestPawn.EyePosition();

				HitActor = Trace( HitLocation, HitNormal, EndTrace, StartTrace, true );

				// The best target will be the closest target to the player
				if( HitActor == TestPawn && (Params.FoundTarget == None || VSize(TargetVector) < Params.DistanceToTarget) )
				{
					Params.FoundTarget = TestPawn;
					Params.AimToTargetVector = AimToTarget;
					Params.DistanceToTarget = VSize(TargetVector);
					Params.AimToTargetAngle = AimAngle;
				}
			}
		}
	}

	//Perf_End();

	return Params.FoundTarget != None;
}

function float ComputeCompositeAttenuation( float angle, float maxAngle, float distance, float maxDistance )
{
	return ComputeAttenuation(0.5, angle, maxAngle) * ComputeAttenuation(0.5, distance, maxDistance);
}

simulated event UpdatePlayer(string newName)
{
    ProfileName = newName;

    if (GetCurrentGameProfile() != None)
    {
        return;
    }
    ChangeName(newName);
	if (Level.NetMode != NM_DedicatedServer)
    {
        log("Sending Force/switch/taunt settings to server.");
        UpdateForceFeedbackProperties( ForceFeedbackSupported(), bEnableWeaponForceFeedback, bEnablePickupForceFeedback, bEnableDamageForceFeedback, bEnableGUIForceFeedback );  // jdf
//        UpdateSwitchWeaponOnPickup(bNeverSwitchOnPickup);
//        ServerSetAutotaunt(bAutoTaunt);
    }
}

// Need a stub for this in gbxEffects
function CreateHudDirtEffect( int numParticles );
function CreateHudRainEffect( int numParticles );

exec function Unlock(optional string mode)
{
	if (mode ~= "RANDOM")
	{
		class'Engine.GameProfile'.Static.UnlockProfile(Level, ProfileName, true);
	}
	else
	{
		class'Engine.GameProfile'.Static.UnlockProfile(Level, ProfileName, false);
	}
}

simulated function bool ReloadAfterWeaponFire()
{
	return (bDontReloadAfterFire == false);
}

simulated function PlayerInput GetPlayerInput()
{
	return PlayerInput;
}

static function string ParseTokenDelimited(out string str, optional string delimiter)
{
	local string result;
	local int index;

	result = "";
	if (delimiter == "")
		delimiter = ",";

    index = InStr(str, delimiter);
    if (index < 0)
    {
        result = str;
		str = "";
    }
	else
	{
		result = Left(str, index);
		str = Right(str, Len(str) - index - 1);
	}

	return result;
}

function TrimSpaces(out string s)
{
	while( Left(s,1)==" " || Asc(Left(s,1))==9 )
		s = Mid(s, 1);

	while( Right(s,1)==" " || Asc(Left(s,1))==9 )
		s = Left(s, Len(s)-1);
}

function bool KeyBindingMatchesToken(string KeyBinding, string Token)
{
	local string s, InStr;

	InStr = KeyBinding;
	TrimSpaces(InStr);

	while (true)
	{
		s = ParseTokenDelimited(InStr, "|");
		TrimSpaces(s);

		if (s == "")
		{
			break;  // done, no match
		}

		if ((Len(Token) == Len(s)) && (Token ~= s))
		{
			return true;
		}

		if ((Token ~= Left(s, Len(Token))) && (Mid(s, Len(Token), 1) == " "))
		{
			return true;
		}
	}

	return false;
}

event InitKeyBindings()
{
	local int i, j;
	local bool found;
	local string KeyName, Alias;
	local int blockedkeymask, blockedbuttonmask;  //save the current blocked key/button state

	if (bKeybindingsInitialized)
		return;

	bKeybindingsInitialized = true;

	if (!bInBlockUnblockState)  // did we call this function from within Block/UnBlock native code, if so, don't cause infinite recursion
	{
		// if keyboard/controller bindings have changed, we need to unblock keys/buttons, load the new aliases,
		// then block the keys/buttons again...

		// save any previously blocked keys/buttons so that we can unblock them, then block them again below
		blockedkeymask = PreviousBlockedActionKeyMask;
		blockedbuttonmask = PreviousBlockedButtonMask;

		if (blockedkeymask != 0)
			UnblockActionKeys( blockedkeymask );
		if (blockedbuttonmask != 0)
			UnblockXboxButtons( blockedbuttonmask );
	}

	if (Level.IsXbox())
	{
		for (i=0; i < XboxKeyBindings.Length; i++)
		{
			XboxKeyBindings[i].Alias = ConsoleCommand("KEYBINDING"@XboxKeyBindings[i].KeyName);
		}

		for (i=0; i < XboxThumbstickBindings.Length; i++)
		{
			XboxThumbstickBindings[i].Alias = ConsoleCommand("KEYBINDING"@XboxThumbstickBindings[i].KeyName);
		}

		// find the Alias that matches each Action Key Binding...
		for (j=0; j < ActionKeyBindings.Length; j++)
		{
			found = false;

			for (i=0; i < XboxKeyBindings.Length; i++)
			{
				if (KeyBindingMatchesToken(XboxKeyBindings[i].Alias, ActionKeyBindings[j].Action))
				{
					ActionKeyBindings[j].KeyName = XboxKeyBindings[i].KeyName;
					found = true;
					break;
				}
			}

			if (!found)
				Log("ActionKeyBindings["$j$"].Action="$ActionKeyBindings[j].Action$" not found in any Alias!!!");
		}

		// find the Alias that matches each Action Thumbstick Binding...
		for (j=0; j < ActionThumbstickBindings.Length; j++)
		{
			found = false;

			for (i=0; i < XboxThumbstickBindings.Length; i++)
			{
				if (InStr(XboxThumbstickBindings[i].Alias, ActionThumbstickBindings[j].Action) >= 0)
				{
					ActionThumbstickBindings[j].KeyName = XboxThumbstickBindings[i].KeyName;
					found = true;
					break;
				}
			}

			if (!found)
				Log("ActionThumbstickBindings["$j$"].Action="$ActionThumbstickBindings[j].Action$" not found in any Alias!!!");
		}
	}
	else
	{
		// remove all existing PCKeyBindings first (in case we've changed some keybindings and running this multiple times...
		if (PCKeyBindings.Length > 0)
			PCKeyBindings.Remove(0, PCKeyBindings.Length);

		for (i=0; i < 255; i++)
		{
			KeyName = ConsoleCommand("KEYNAME"@i);
//			LocalizedKeyName = ConsoleCommand("LOCALIZEDKEYNAME"@i);
			if (KeyName != "")
			{
				Alias = ConsoleCommand("KEYBINDING"@KeyName);
				if (Alias != "")
				{
					PCKeyBindings.Length = PCKeyBindings.Length + 1;
					PCKeyBindings[PCKeyBindings.Length-1].InputKey = i;
					PCKeyBindings[PCKeyBindings.Length-1].KeyName = KeyName;
					PCKeyBindings[PCKeyBindings.Length-1].Alias = Alias;
				}
			}
		}

		// find the Alias that matches each Action Key Binding...
		for (j=0; j < ActionKeyBindings.Length; j++)
		{
			found = false;

			for (i=0; i < PCKeyBindings.Length; i++)
			{
				if (KeyBindingMatchesToken(PCKeyBindings[i].Alias, ActionKeyBindings[j].Action))
				{
					ActionKeyBindings[j].KeyName = PCKeyBindings[i].KeyName;
					found = true;
					break;
				}
			}

			if (!found)
				Log("ActionKeyBindings["$j$"].Action="$ActionKeyBindings[j].Action$" not found in any Alias!!!");
		}

		// find the Alias that matches each Action Movement/Look Binding...
		for (j=0; j < ActionPCMoveLookBindings.Length; j++)
		{
			found = false;

			for (i=0; i < PCKeyBindings.Length; i++)
			{
				if (InStr(PCKeyBindings[i].Alias, ActionPCMoveLookBindings[j].Action) >= 0)
				{
					ActionPCMoveLookBindings[j].KeyName = PCKeyBindings[i].KeyName;
					found = true;
					break;
				}
			}

			if (!found)
				Log("ActionPCMoveLookBindings["$j$"].Action="$ActionPCMoveLookBindings[j].Action$" not found in any Alias!!!");
		}

	}

	if (ActionBindings.Length > 0)
		ActionBindings.Remove(0, ActionBindings.Length);

	if (Level.IsXbox())
	{
		// for each Action, add ActionKeyBindings and ActionThumbstickBindings to the ActionBindings array
		for (i=0; i < ActionKeyBindings.Length; i++)
		{
			for (j=0; j < XboxKeyBindings.Length; j++)
			{
				if (KeyBindingMatchesToken(XboxKeyBindings[j].Alias, ActionKeyBindings[i].Action))
				{
					ActionBindings.Length = ActionBindings.Length + 1;
					ActionBindings[ActionBindings.Length - 1].InputKey = XboxKeyBindings[j].InputKey;
					ActionBindings[ActionBindings.Length - 1].Action = ActionKeyBindings[i].Action;
					ActionBindings[ActionBindings.Length - 1].KeyName = XboxKeyBindings[j].KeyName;
				}
			}
			for (j=0; j < XboxThumbstickBindings.Length; j++)
			{
				if (KeyBindingMatchesToken(XboxThumbstickBindings[j].Alias, ActionKeyBindings[i].Action))
				{
					ActionBindings.Length = ActionBindings.Length + 1;
					ActionBindings[ActionBindings.Length - 1].InputKey = XboxThumbstickBindings[j].InputKey;
					ActionBindings[ActionBindings.Length - 1].Action = ActionKeyBindings[i].Action;
					ActionBindings[ActionBindings.Length - 1].KeyName = XboxThumbstickBindings[j].KeyName;
				}
			}
		}

		for (i=0; i < ActionThumbstickBindings.Length; i++)
		{
			for (j=0; j < XboxKeyBindings.Length; j++)
			{
				if (KeyBindingMatchesToken(XboxKeyBindings[j].Alias, ActionThumbstickBindings[i].Action))
				{
					ActionBindings.Length = ActionBindings.Length + 1;
					ActionBindings[ActionBindings.Length - 1].InputKey = XboxKeyBindings[j].InputKey;
					ActionBindings[ActionBindings.Length - 1].Action = ActionThumbstickBindings[i].Action;
					ActionBindings[ActionBindings.Length - 1].KeyName = XboxKeyBindings[j].KeyName;
				}
			}
			for (j=0; j < XboxThumbstickBindings.Length; j++)
			{
				if (KeyBindingMatchesToken(XboxThumbstickBindings[j].Alias, ActionThumbstickBindings[i].Action))
				{
					ActionBindings.Length = ActionBindings.Length + 1;
					ActionBindings[ActionBindings.Length - 1].InputKey = XboxThumbstickBindings[j].InputKey;
					ActionBindings[ActionBindings.Length - 1].Action = ActionThumbstickBindings[i].Action;
					ActionBindings[ActionBindings.Length - 1].KeyName = XboxThumbstickBindings[j].KeyName;
				}
			}
		}
	}
	else
	{
		// for each Action, check KeyBindingMatchesToken for all PCKeyBindings and add to ActionBindings array
		for (i=0; i < ActionKeyBindings.Length; i++)
		{
			for (j=0; j < PCKeyBindings.Length; j++)
			{
				if (KeyBindingMatchesToken(PCKeyBindings[j].Alias, ActionKeyBindings[i].Action))
				{
					ActionBindings.Length = ActionBindings.Length + 1;
					ActionBindings[ActionBindings.Length - 1].InputKey = PCKeyBindings[j].InputKey;
					ActionBindings[ActionBindings.Length - 1].Action = ActionKeyBindings[i].Action;
					ActionBindings[ActionBindings.Length - 1].KeyName = PCKeyBindings[j].KeyName;
				}
			}
		}

		for (i=0; i < ActionPCMoveLookBindings.Length; i++)
		{
			for (j=0; j < PCKeyBindings.Length; j++)
			{
				if (KeyBindingMatchesToken(PCKeyBindings[j].Alias, ActionPCMoveLookBindings[i].Action))
				{
					ActionBindings.Length = ActionBindings.Length + 1;
					ActionBindings[ActionBindings.Length - 1].InputKey = PCKeyBindings[j].InputKey;
					ActionBindings[ActionBindings.Length - 1].Action = ActionPCMoveLookBindings[i].Action;
					ActionBindings[ActionBindings.Length - 1].KeyName = PCKeyBindings[j].KeyName;
				}
			}
		}
	}

	if (!bInBlockUnblockState)  // did we call this function from within Block/UnBlock native code, if so, don't cause infinite recursion
	{
		// now block any keys/buttons that were previously blocked...
		if (blockedkeymask != 0)
			BlockActionKeys( blockedkeymask );
		if (blockedbuttonmask != 0)
			BlockXboxButtons( blockedbuttonmask );
	}
}

function DeactivateOracleImmediately();

function FadePlayerScreen( byte bFadeType, float flFadeTime, bool bFadePersistant )
{
	if (Viewport(Player) != None)
	{
		Level.m_bFadeScreen = bFadeType;
		Level.m_flStartFadeTime = Level.TimeSeconds;
		Level.m_flFadeTime = flFadeTime;
		if (bFadePersistant)
		{
			MyHUD.SetPersistantFadeOverride( true );
		}
		else
		{
			MyHUD.SetPersistantFadeOverride( false );
			MyHUD.SetFadeOverride( true );
		}
	}
	else
	{
		ClientFadePlayerScreen( bFadeType, flFadeTime, bFadePersistant );
	}
}

function ClientFadePlayerScreen( byte bFadeType, float flFadeTime, bool bFadePersistant )
{
	Level.m_bFadeScreen = bFadeType;
	Level.m_flStartFadeTime = Level.TimeSeconds;
	Level.m_flFadeTime = flFadeTime;
	if (bFadePersistant)
	{
		MyHUD.SetPersistantFadeOverride( true );
	}
	else
	{
		MyHUD.SetPersistantFadeOverride( false );
		MyHUD.SetFadeOverride( true );
	}
}

defaultproperties
{
	bHidden=true
	 AimingHelp=0.0
     OrthoZoom=+40000.000000
     FlashScale=(X=1.000000,Y=1.000000,Z=1.000000)
	 AnnouncerVolume=4
	 FOVAngle=85.000
     DesiredFOV=70.000000
	 DefaultFOV=70.000000
	 FOVRate=20.000000
     Handedness=1.000000
     bAlwaysMouseLook=True
	 ViewingFrom="Now viewing from"
	 OwnCamera="Now viewing from own camera"
     QuickSaveString="Quick Saving"
     NoPauseMessage="Game is not pauseable"
     bTravel=True
     bStasis=False
	 NetPriority=3
    MaxTimeMargin=+0.35
	 LocalMessageClass=class'LocalMessage'
	 bIsPlayer=true
	 bCanOpenDoors=true
	 bCanDoSpecial=true
	 Physics=PHYS_None
	 EnemyTurnSpeed=45000
	 CheatClass=class'Engine.CheatManager'
	 InputClass=class'Engine.PlayerInput'
	 CameraDist=+9.0	// PSV: 6/16/2004 Changed from 9 units for MP field promotion...doesn't seem to affect anything in SP
	CameraDistRange=(Min=3.0,Max=40.0)
	 bZeroRoll=true
    bDynamicNetSpeed=true
    // jdf ---
	bEnableForceFeedback=True
    bEnableWeaponForceFeedback=True
    bEnablePickupForceFeedback=True
    bEnableDamageForceFeedback=True
    bEnableGUIForceFeedback=False
    bForceFeedbackSupported=False
    // --- jdf
    ProgressTimeOut=0.0

    // jij ---
	ListenToVoiceOnSpeaker=True
    VoiceMask=0
    OnlineStatus=1
    // --- jij

    bIsGuest=true

    MaxResponseTime=0.7
    SpectateSpeed=+600.0
    DynamicPingThreshold=+400.0
    ClientCap=0

    NetSplitID=-1
    Skill=0

	bUseCrouchToggle = true
	CrouchHoldToStandThreshold = 0.5

	// By default, aim assist will do nothing
	AimAssistParams=(TargetBaseClass=None);

	bInOracleCameraMP = false
	bCameraRotationLocked = false

	BloodEffectIndex = 0
	DirtEffectIndex = 1
	RainEffectIndex = 2

	bIsHumanPlayer=true
	bKeybindingsInitialized=false

	bDisableSubtitles=true
	bDisableHints=false
	bDisableTraining=false
	iAudioMode=2			// PSV: 4/1/2005 add audio option (defaults to software 3D)
	bSystemDriver=true// PSV: 4/4/2005 added more audio options
	bReverseStereo = false	// PSV: 4/4/2005 added more audio options
	bStreamingAudio = true	// PSV: 8/6/2005 added option to enable/disable streaming audio
	bLowDetailTextures = false //NAC: Added to toggle DetailTexture settings on PC
	bUseCube = true;		//NAC: Added to toggle use of cubemap render target
	fGrassDetail = 1.0;	//NAC: Added to tweak grass detail
	iCrossHairIndex=0
	iScreenBrightness=5
	iScreenGamma=5;		//NAC: added to tweak gamma settings on PC
	iScreenContrast=5;	//NAC: added to tweak contrast settings on PC
	iAFiltering=1;	//NAC: Added to tweak Anisotropic Filtering Values
	bUseVsync=false;		//NAC: Added to toggle use of Vsync
	iMasterVolume=10
	iMusicVolume=10
	bShowFullServers=false
	bShowEmptyServers=false

	XboxKeyBindings(0)=(InputKey=200,KeyName="Joy1",Alias="",IconText="%button_a%")
	XboxKeyBindings(1)=(InputKey=201,KeyName="Joy2",Alias="",IconText="%button_b%")
	XboxKeyBindings(2)=(InputKey=202,KeyName="Joy3",Alias="",IconText="%button_x%")
	XboxKeyBindings(3)=(InputKey=203,KeyName="Joy4",Alias="",IconText="%button_y%")
	XboxKeyBindings(4)=(InputKey=204,KeyName="Joy5",Alias="",IconText="%button_black%")
	XboxKeyBindings(5)=(InputKey=205,KeyName="Joy6",Alias="",IconText="%button_white%")
	XboxKeyBindings(6)=(InputKey=206,KeyName="Joy7",Alias="",IconText="%button_L_trigger%")
	XboxKeyBindings(7)=(InputKey=207,KeyName="Joy8",Alias="",IconText="%button_R_trigger%")
	XboxKeyBindings(8)=(InputKey=208,KeyName="Joy9",Alias="",IconText="%button_dpad%%button_U_arrow%")
	XboxKeyBindings(9)=(InputKey=209,KeyName="Joy10",Alias="",IconText="%button_dpad%%button_D_arrow%")
	XboxKeyBindings(10)=(InputKey=210,KeyName="Joy11",Alias="",IconText="%button_dpad%%button_L_arrow%")
	XboxKeyBindings(11)=(InputKey=211,KeyName="Joy12",Alias="",IconText="%button_dpad%%button_R_arrow%")
	XboxKeyBindings(12)=(InputKey=212,KeyName="Joy13",Alias="",IconText="%button_START%")
	XboxKeyBindings(13)=(InputKey=213,KeyName="Joy14",Alias="",IconText="%button_BACK%")
	XboxKeyBindings(14)=(InputKey=214,KeyName="Joy15",Alias="",IconText="%button_L_thumbstick%")
	XboxKeyBindings(15)=(InputKey=215,KeyName="Joy16",Alias="",IconText="%button_R_thumbstick%")

	XboxThumbstickBindings(0)=(InputKey=224,KeyName="JoyX",Alias="",IconText="%button_L_thumbstick%")
	XboxThumbstickBindings(1)=(InputKey=225,KeyName="JoyY",Alias="",IconText="%button_L_thumbstick%")
	XboxThumbstickBindings(2)=(InputKey=232,KeyName="JoyU",Alias="",IconText="%button_R_thumbstick%")
	XboxThumbstickBindings(3)=(InputKey=233,KeyName="JoyV",Alias="",IconText="%button_R_thumbstick%")

	// these will have "%action" or "%icon" added in front of the Keyword...
	ActionKeyBindings(0)=(Keyword="_jump%",Action="Jump",KeyName="")
	ActionKeyBindings(1)=(Keyword="_melee%",Action="MeleeAttack",KeyName="")
	ActionKeyBindings(2)=(Keyword="_use%",Action="AUse",KeyName="")
	ActionKeyBindings(3)=(Keyword="_throw_grenade%",Action="AltFire",KeyName="")
	ActionKeyBindings(4)=(Keyword="_cycle_weapon%",Action="ASelectWeapon",KeyName="")
	ActionKeyBindings(5)=(Keyword="_team_select%",Action="UnitSelect",KeyName="")
	ActionKeyBindings(6)=(Keyword="_order%",Action="ACommand",KeyName="")
	ActionKeyBindings(7)=(Keyword="_fire%",Action="Fire",KeyName="")
	ActionKeyBindings(8)=(Keyword="_fall_out",Action="FallOutInput",KeyName="")
	ActionKeyBindings(9)=(Keyword="_fall_in%",Action="FallInInput",KeyName="")
	ActionKeyBindings(10)=(Keyword="_sa_left%",Action="PrevOracleCamTarget",KeyName="")
	ActionKeyBindings(11)=(Keyword="_sa_right%",Action="NextOracleCamTarget",KeyName="")
	ActionKeyBindings(12)=(Keyword="",Action="ShowMenu",KeyName="")
	ActionKeyBindings(13)=(Keyword="_sa_view%",Action="ActivateOracleKey",KeyName="")
	ActionKeyBindings(14)=(Keyword="_crouch%",Action="Duck",KeyName="")
	ActionKeyBindings(15)=(Keyword="_zoom%",Action="AZoom",KeyName="")
	ActionKeyBindings(16)=(Keyword="_continue%",Action="Continue",KeyName="")
	ActionKeyBindings(17)=(Keyword="_cancel%",Action="Cancel",KeyName="")
	ActionKeyBindings(18)=(Keyword="_sa_up%",Action="OracleCamTargetObjective",KeyName="")
	ActionKeyBindings(19)=(Keyword="_sa_down%",Action="OracleCamTargetSelf",KeyName="")
	ActionKeyBindings(20)=(Keyword="_reload%",Action="ReloadKey",KeyName="")

	ActionPCMoveLookBindings(0)=(Keyword="_move%",Action="StrafeLeft",KeyName="")
	ActionPCMoveLookBindings(1)=(Keyword="_move%",Action="StrafeRight",KeyName="")
	ActionPCMoveLookBindings(2)=(Keyword="_move%",Action="MoveForward",KeyName="")
	ActionPCMoveLookBindings(3)=(Keyword="_move%",Action="MoveBackward",KeyName="")
	ActionPCMoveLookBindings(4)=(Keyword="",Action="Axis aMouseX",KeyName="")
	ActionPCMoveLookBindings(5)=(Keyword="_look%",Action="Axis aMouseY",KeyName="")

	ActionThumbstickBindings(0)=(Keyword="_move%",Action="Axis aStrafe",KeyName="")
	ActionThumbstickBindings(1)=(Keyword="",Action="Axis aBaseY",KeyName="")
	ActionThumbstickBindings(2)=(Keyword="",Action="Axis aBaseX",KeyName="")
	ActionThumbstickBindings(3)=(Keyword="_look%",Action="Axis aLookup",KeyName="")

	KeyActionArray(0)="Jump"
	KeyActionArray(1)="MeleeAttack"
	KeyActionArray(2)="AUse"
	KeyActionArray(3)="AltFire"
	KeyActionArray(4)="ASelectWeapon"
	KeyActionArray(5)="UnitSelect"
	KeyActionArray(6)="ACommand"
	KeyActionArray(7)="Fire"
	KeyActionArray(8)="FallOutInput"
	KeyActionArray(9)="FallInInput"
	KeyActionArray(10)="ASelectUnitFire"
	KeyActionArray(11)="ASelectUnitAssault"
	KeyActionArray(12)="ShowMenu"
	KeyActionArray(13)="ActivateOracleKey"
	KeyActionArray(14)="Duck"
	KeyActionArray(15)="AZoom"
	KeyActionArray(16)="Axis aStrafe"
	KeyActionArray(17)="Axis aLookup"
	KeyActionArray(18)="ReloadKey"
	KeyActionArray(19)="PrevOracleCamTarget"
	KeyActionArray(20)="NextOracleCamTarget"
	KeyActionArray(21)="Continue"
	KeyActionArray(22)="Cancel"
	KeyActionArray(23)="OracleCamTargetObjective"
	KeyActionArray(24)="OracleCamTargetSelf"

    VehicleCheckRadius=700.0
}
