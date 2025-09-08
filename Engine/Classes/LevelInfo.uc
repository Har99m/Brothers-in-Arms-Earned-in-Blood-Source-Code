//=============================================================================
// LevelInfo contains information about the current level. There should
// be one per level and it should be actor 0. UnrealEd creates each level's
// LevelInfo automatically so you should never have to place one
// manually.
//
// The ZoneInfo properties in the LevelInfo are used to define
// the properties of all zones which don't themselves have ZoneInfo.
//=============================================================================
class LevelInfo extends ZoneInfo
	native
	nativereplication;



// Textures.
#exec Texture Import Name=WhiteSquareTexture File=Textures\White.tga MIPS=OFF COMPRESS=DXT1

var(SplitScreen) transient   CameraEffectManager         CameraEffectManager[2];
var(SplitScreen) transient   int                         CurrentCEM;

//Fade in screen/overlay/map-intro
var byte		m_bFadeScreen;
var float		m_flStartFadeTime;
var float		m_flFadeTime;
var byte		m_bFadeOverlay;
var float		m_flStartFadeOverlayTime;
var float		m_flFadeOverlayTime;
var float		m_flScreenOverlayU;
var float		m_flScreenOverlayV;
var int			m_nJustifyOverlayHorz;
var int			m_nJustifyOverlayVert;
var byte		m_bWideScreen;				// transplanted from wargamehud
var float		m_flStartWideScreenTime;

// CEK: displays date, time, map name for the pre-intro to a map
var byte		m_bFadeMapIntro;
var float		m_flMapIntroTime;
var float		m_flMapIntroStartTime;
var int			m_nMapIntroX;		// left
var int			m_nMapIntroY;		// bottom
var bool		m_bSimpleIntro;		// Display simple, title only, no black background intro text
var bool		m_bStatsAfterFade;	// Display the mission end stats after the fade is complete.
var bool		m_bMPStyleFatigue;	// If true, then use the multiplayer-style fatigue model even on SP games.
var bool		m_bMPStyleWeapons;	// If true, then use the mutlipalyer'style weapon damage, accuracy, etc.
var bool		bSystemPaused;
var bool		bNoAppFocus;		// Set if the game doesn't have focus.  Will be set no matter the game mode.
var bool		m_bInCinematic;		// simple override so mappers can designate non-interactive sequences.
//-----------------------------------------------------------------------------
// Level time.

// Time passage.
var() float TimeDilation;          // Normally 1 - scales real time passage.

// Current time.
var           float	TimeSeconds;   // Time in seconds since level began play.

//// GEARBOX: SJP - Added to keep track of time even when the game is paused
var			  float UniversalTimeSeconds; // Time in seconds since level began play, even if paused.
////

// << GEARBOX/SJP:add - variable: BuildLabel - copy of GBuildLabel from UnCorSc.cpp
var			  bool	 bShowBuildLabel;
var			  String BuildLabel;
// >> GEARBOX

var transient int   Year;          // Year.
var transient int   Month;         // Month.
var transient int   Day;           // Day of month.
var transient int   DayOfWeek;     // Day of week.
var transient int   Hour;          // Hour.
var transient int   Minute;        // Minute.
var transient int   Second;        // Second.
var transient int   Millisecond;   // Millisecond.
var			  float	PauseDelay;		// time at which to start pause

var() bool			bIsAtNight;

//-----------------------------------------------------------------------------
// Level Summary Info

var(LevelSummary) localized String 	Title;
var(LevelSummary)           String 	Author;
var(LevelSummary)			int 	RecommendedNumPlayers;
var(LevelSummary) String			TitleDate;		// constructed by reading "[TitleDay] [TitleDate]" from the map .int file.
var(LevelSummary) String			TitleLocation;	// "St. Come-du-Mont, France" for example

var() config enum EPhysicsDetailLevel
{
	PDL_Low,
	PDL_Medium,
	PDL_High
} PhysicsDetailLevel;

// Karma - jag
// GEARBOX:SJP - Exposed Auto-disable parameters from KarmaSupport.cpp
var(Karma) float KarmaTimeScale;		// Karma physics timestep scaling.
var(Karma) float RagdollTimeScale;		// Ragdoll physics timestep scaling. This is applied on top of KarmaTimeScale.
var(Karma) float KarmaGravScale;		// Allows you to make ragdolls use lower friction than normal.
var(Karma) float KAutoDisableVelocityThreshold;
var(Karma) float KAutoDisableAccelerationThreshold;
var(Karma) float KAutoDisableAngularVelocityThreshold;
var(Karma) float KAutoDisableAngularAccelerationThreshold;
var(Karma) int   MaxRagdolls;			// Maximum number of simultaneous rag-dolls.
var(Karma) bool  bKStaticFriction;		// Better rag-doll/ground friction model, but more CPU.


var()	   bool bKNoInit;				// Start _NO_ Karma for this level. Only really for the Entry level.
// jag

var config float	DecalStayScale;		// 0 to 2 - affects decal stay time

var() localized string LevelEnterText;  // Message to tell players when they enter.
var()           string LocalizedPkg;    // Package to look in for localizations.
var				PlayerReplicationInfo Pauser;          // If paused, name of person pausing the game.
var				PlayerReplicationInfo OraclePauser;		// GEARBOX/jmw:add - Oracle cam special semi-pause mode.
var		LevelSummary Summary;
var           string VisibleGroups;			// List of the group names which were checked when the level was last saved
var transient string SelectedGroups;		// A list of selected groups in the group browser (only used in editor)
//-----------------------------------------------------------------------------
// Flags affecting the level.

var(LevelSummary) bool HideFromMenus;
var() bool           bLonePlayer;     // No multiplayer coordination, i.e. for entranceways.
var bool             bBegunPlay;      // Whether gameplay has begun.
var bool             bPlayersOnly;    // Only update players.
var bool			 bFreezeKarma;    // Stop all Karma physics from being evolved.
var const EDetailMode	DetailMode;      // Client detail mode.
var bool			 bDropDetail;	  // frame rate is below DesiredFrameRate, so drop high detail actors
var bool			 bAggressiveLOD;  // frame rate is well below DesiredFrameRate, so make LOD more aggressive
var bool             bStartup;        // Starting gameplay.
var config bool		 bLowSoundDetail;
var	bool			 bPathsRebuilt;	  // True if path network is valid
var bool			 bHasPathNodes;
var globalconfig bool bCapFramerate;		// frame rate capped in net play if true (else limit number of servermove updates)
var	bool			bLevelChange;
var() bool           bNoSuppressionIcons;
var() bool			 bNoGore;
var(UnitSkill) bool			bUseLevelUnitSkillLevel;	// Use the level defined unit skill level, not the skill levels set per unit.
var	globalconfig bool	m_fIsDemo;
var globalconfig bool	m_fDisableCheckpointGC;
var globalconfig bool	m_fCapturePreloadLog;
var globalconfig bool	m_fFriendlyFire;
var() bool			bUrbanCover;	// If this is set, the cover in the map is more "urban" or city based.
var() bool			bHartsockWounded;	// This sucks, but I need to have a flag to tell if this should be the wounded view or hands.

//-----------------------------------------------------------------------------
// GEARBOX: GBX:naj - Using this variable to allow us to change how the Weapon.ReadyToFire() function 
// behaves without recompiling the source (requires a simple .INI file change).
var globalconfig bool	bUseLegacyReadyToFire;

//-----------------------------------------------------------------------------
// Renderer Management.
var config bool bNeverPrecache;

//
// Pawn pool mangement.
var config bool bPoolPawns;

//-----------------------------------------------------------------------------
// Legend - used for saving the viewport camera positions
var() vector  CameraLocationDynamic;
var() vector  CameraLocationTop;
var() vector  CameraLocationFront;
var() vector  CameraLocationSide;
var() rotator CameraRotationDynamic;

//-----------------------------------------------------------------------------
// Audio properties.

var(Audio) string	Song;			// Filename of the streaming song.
var(Audio) float	PlayerDoppler;	// Player doppler shift, 0=none, 1=full.
var(Audio) float	MusicVolumeOverride;
var(Audio) float	SpeedOfSoundModifier;	// GEARBOX: PSV 4/12/2004 1.0f - 10.0f (This is used when calculating the 
											// speed of sound in the level (world units per second).  For example,
											// a modifier of 1 = 340 meters per second and modifier of 10 = 34 meters per second.
											// The higher the number, the slower sound will travel.

//-----------------------------------------------------------------------------
// Miscellaneous information.

var() float Brightness;
var() texture Screenshot;
var texture DefaultTexture;
var texture WhiteSquareTexture;
var texture LargeVertex;
var int HubStackLevel;
var transient enum ELevelAction
{
	LEVACT_None,
	LEVACT_Loading,
	LEVACT_Saving,
	LEVACT_Connecting,
	LEVACT_Precaching
} LevelAction;

var transient GameReplicationInfo GRI;


// << GEARBOX/jmw:add - FEATURE: Messaging System

//-----------------------------------------------------------------------------
// Gearbox Messaging.

var (Messaging) class< gbxMessageManager > MessageManagerClass;
var gbxMessageManager MessageManager;

// GEARBOX >>

// << GEARBOX/SJP:add - FEATURE: Staggered AI thinking

//-----------------------------------------------------------------------------
// Gearbox AI

var (GearboxAI) float	AIMaxThinkInterval;
var				float	AILastThinkStart;
var				float	AIThinkFraction;
var (GearboxAI) config bool bUseAIDebugCam;

//-----------------------------------------------------------------------------
// Gearbox Impact Manager.

var IImpactManager	ImpactMgr;

//-----------------------------------------------------------------------------
// Gearbox Pawn Cache.

var IGbxPawnList		PawnList;

//-----------------------------------------------------------------------------
// Gearbox Difficulty Manager.

var class<IDifficultyManager>	DifficultyManagerClass;
var IDifficultyManager			DifficultyManager;
var EDifficulty					DifficultyLevel;
var (GearboxAI) bool			AllowLongDistanceAIShots;
var				int				CheckpointID;
var				int				DebugCheckpointID;
var				int				SkirmishCheckpointID;
var				int				SkirmishDebugCheckpointID;
var				float			LongDistanceShotCutoffDist;		// GBX:naj - see bug 10414.
var				float			LongDistanceAccuracyScalar;		// GBX:naj - see bug 10414.

//-----------------------------------------------------------------------------
// Gearbox AI Speech Manager.

var transient IAISpeechManager			TheAISpeechManager;

var transient IImpactManager			TheImpactManager;

//-----------------------------------------------------------------------------
// Gearbox Super-weapon for debugging & testing.
var bool	bWeaponsAreBFG;

//-----------------------------------------------------------------------------
// GBX:RSC - Enables all clients to hear Battle Dialogue in Multiplayer
var globalconfig bool bEnableClientBattleDialogue;
var globalconfig bool bPreloadBattleDialogue;


//-----------------------------------------------------------------------------
// Networking.

var enum ENetMode
{
	NM_Standalone,        // Standalone game.
	NM_DedicatedServer,   // Dedicated server, no local client.
	NM_ListenServer,      // Listen server.
	NM_Client             // Client only, no local server.
} NetMode;

//SDJ 04/09/2004: From UC.
var enum EAuthMode // sjs
{
    AM_None,            // no auth
	AM_SplitScreen,     // Split screen play
	AM_SystemLink,      // System link play
	AM_Live,            // authenticated to 'live'
} AuthMode;

var string ComputerName;  // Machine's name according to the OS.
var string EngineVersion; // Engine version.
var string MinNetVersion; // Min engine version that is net compatible.

//-----------------------------------------------------------------------------
// Gameplay rules

var() string DefaultGameType;
var() string PreCacheGame;
var GameInfo Game;
var float DefaultGravity;

//-----------------------------------------------------------------------------
// Navigation point and Pawn lists (chained using nextNavigationPoint and nextPawn).

var const ActorLite NavigationPointList;
var const Controller ControllerList;
var const PlayerController PlayerControllerList;
var private PlayerController LocalPlayerController;		// player who is client here

//-----------------------------------------------------------------------------
// Server related.

var string NextURL;
var bool bNextItems;
var float NextSwitchCountdown;

//-----------------------------------------------------------------------------
// Global object recycling pool.

var transient ObjectPool	ObjectPool;

//-----------------------------------------------------------------------------
// Additional resources to precache (e.g. Playerskins).

var transient array<material>	PrecacheMaterials;
var transient array<staticmesh> PrecacheStaticMeshes;
var transient array<mesh>		PrecacheMeshes;

//-----------------------------------------------------------------------------
// Replication
var float MoveRepSize;

// these two properties are valid only during replication
var const PlayerController ReplicationViewer;	// during replication, set to the playercontroller to
												// which actors are currently being replicated
var const Actor  ReplicationViewTarget;				// during replication, set to the viewtarget to
												// which actors are currently being replicated

// gam ---
var() bool bMergeGamepadInput;  // Set by attract-mode & live login/logout. !bMergeGamepadInput implies get mad if controller is removed.
// --- gam

// GBX:PAD: Additional value to determine what direction the compass on the HUD should orient toward.
var() Rotator aNorthDirection;

// GBX:PAD: Additional values to control fade in for this level when it's run.
var() bool		m_fStartBlack;			// Start the level faded to black
var() Material	m_aScreenOverlay;		// Start the level with this overlay drawing
var() float		m_flScreenOverlayX;
var() float		m_flScreenOverlayY;
var() Material  m_aKIAOverlay;

// GBX:PAD: Allow the designer to generically limit the visual distance of AI pawns in the map.  Can be used to simulate
// limited visibility in fog or darkness.
var() float		m_flSightRadius;

// GBX:SJP: Allow level designers to limit the orbit theta of oracle cam view per map.  Expressed in degrees from 0.0 to 180.0
var() float		m_flSAViewOrbitTheta;

struct native export PreloadObject
{
	var() string		  ObjectPath;
	var() class<Object>   ObjectClass;
};

var(Preload) editinline array<PreloadObject>	PreloadObjects;

// GBX:CEK: 6/1/2004 - Map list/stats tracker thingy
var() gbxMissionMan MissionManager;

// sjs, amb --- persistant game data management
var() transient GameProfile     CurrentGameProfile;

var(Stats)	int			BestMissionTime;
var(Stats)	int			TotalSquadMembersInMap;

var			int			SquadMembersKilled;
var			float		MissionStartTime;
var			float		NumShotsFired;
var			float		NumShotsHit;
var			float		NumShotsSuppression;
var			float		NumAIShotsFired;
var			float		NumAIShotsHit;
var			float		NumAIShotsSuppression;
var			float		NumKills;
var			float		NumAIKills;

var(UnitSkill)	ESkillLevel		BaseUnitSkillLevel;

var() string			MapFileName;	// storage for the filename since the map forgets its filename after a loadgame.  
var() string			LocalizationFileName;	// holds the name of the default .int file referenced by S_Localize	

var			Actor		m_aSaveCallbackActor;	// Provide an actor for which a precache event will be called so the
												// mapper can specify a list of new assets to load up after the garbage collection and save.
var			float		m_flDoSaveGame;

var			bool		bDefenseDiffHard;

//TriggeredScript ACTION_MoveToward array...
struct native MoveTowardStruct
{
	var Pawn		MyPawn;
	var	ActorLite	MyDest;
	var Actor		MyViewFocus;
	var ActorLite	MyNextNode;
	var byte		bHasReachedDest;	// can't use bools in Unreal script structs
	var float		fCheckBlockingPawnTime;
	var byte		bSteerAroundPawns;
};

//TriggeredScript ACTION_MoveToward array...
struct native VehicleMoveTowardStruct
{
	var Pawn		MyVehicle;
	var int			MyNextNodeIndex;
	var int			VehiclePathTagsPtr;  // this should REALLY be a pointer type not an 'int'
	var ActorLite	MyNextNode;
	var	ActorLite	MyDest;
	var byte		bHasReachedDest;	// can't use bools in Unreal script structs
};

var array<MoveTowardStruct> MoveTowardArray;
var array<VehicleMoveTowardStruct> VehicleMoveTowardArray;

//-----------------------------------------------------------------------------
// Functions.

native simulated function DetailChange(EDetailMode NewDetailMode);
native simulated function bool IsEntry();

native final function Object    SaveGameCreateObject(class objClass, string gameName);
native final function Manifest  SaveGameGetManifest();
native final function Object    SaveGameLoadPackage(string saveGameName);
native final function bool      SaveGameSavePackage(string saveGameName, bool bCreateNew);
native final function bool      SaveGameUnloadPackage(string saveGameName);
native final function bool      SaveGameDeletePackage(string saveGameName, bool bNewGame);
native final function bool      SaveGameIsDirty(string saveGameName);


simulated function PostBeginPlay()
{
	local int i;

    for (i=0; i<2; ++i)
    {
        if (CameraEffectManager[i] == None)
        {
	        CameraEffectManager[i] = new(Outer)class'CameraEffectManager';
	        CameraEffectManager[i].Initialize(self);
	    }
	}

	Super.PostBeginPlay();
	DecalStayScale = FClamp(DecalStayScale,0,2);

	for( i = 0; i < PreloadObjects.Length; ++i )
	{
		DynamicLoadObject( PreloadObjects[ i ].ObjectPath, PreloadObjects[ i ].ObjectClass );
	}
	PreloadObjects.Length = 0;

	MissionManager = Spawn(class'gbxMissionMan');
	MissionStartTime = TimeSeconds;

	Title = S_Localize( "Title", , "LevelInfo" );
	TitleDate = S_Localize( "TitleDay", , "LevelInfo" ) @ S_Localize( "TitleDate", , "LevelInfo" );
	TitleLocation = S_Localize( "TitleLocation", , "LevelInfo" );
}

simulated function PostLoadGame()
{
	local int i;
	local class<IAISpeechManager> AISpeechManagerClass;
	local class<IImpactManager> ImpactMgrClass;
	local string ProfileName;

	if ( TheAISpeechManager == None )
	{
		AISpeechManagerClass = class<IAISpeechManager>( DynamicLoadObject("gbxBase.AISpeechManager", class'Class' ) );
		TheAISpeechManager = Spawn( AISpeechManagerClass );
	}

	if ( ImpactMgr == None )
	{
		ImpactMgrClass = class<IImpactManager>( DynamicLoadObject("gbxBase.ImpactManager", class'Class' ) );
		ImpactMgr = ImpactMgrClass.static.GetInstance( Outer, self );
	}

	for (i=0; i<2; ++i)
    {
        if (CameraEffectManager[i] == None)
        {
	        CameraEffectManager[i] = new(Outer)class'CameraEffectManager';
	        CameraEffectManager[i].Initialize(self);
	    }
	}

	if (m_fCapturePreloadLog)
	{
		ConsoleCommand("PRELOADLOG ENABLE");
	}
	ProfileName = class'GameProfile'.Static.GetCurrentGameProfile(self);
	ConsoleCommand("LOADSAVE PROFILE LOAD DEVICE=0 NAME="$ProfileName);

	bSystemPaused = false;
}

function PostLinearize()
{
	local GameProfile	gProfile;

    Super.PostLinearize();

	if (Netmode == NM_StandAlone)
	{
		gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
		if (gProfile != None)
		{
			MissionManager.CacheGameProfile( gProfile );
			class'GameProfile'.Static.UnloadProfile( Level, gProfile, false );
		}
		// GBX:PAD: I'm not quite ready to activate this code yet, but I have to check in other stuff, so lets
		// comment this out.
//		if (DifficultyManager != None)
//		{
//			if (DifficultyManager.IsA('DifficultyManagerMP') || DifficultyManager.IsA('DifficultyManagerSkirmish'))
//			{
//				DifficultyManager.destroy();
//				DifficultyManager = None;
//			}
//		}
	}
	else
	{
		// PSV: 4/7/2005  !NM_StandAlone can mean skirmish or multiplayer
        if ( Game != None )
		{
			if ( !Game.IsA('WargameSkirmish') )
			{
				log("Considering changing Level DifficultyManager for MP.  DifficultyManager = " $ DifficultyManager);

				if (DifficultyManager != None)
				{
					if (!DifficultyManager.IsA('DifficultyManagerMP'))
					{
						DifficultyManager.destroy();
						DifficultyManager = None;
					}
				}

				if (DifficultyManager == None)
				{
					// Multiplayer needs its own difficulty manager   2004-04-28 JWS
					DifficultyManagerClass = class<IDifficultyManager>( DynamicLoadObject("gbxAI.DifficultyManagerMP", class'Class' ) );
					DifficultyLevel = DIFF_Authentic; // Matt wants multiplayer to be hardcoded for the hardest setting for now. 2004-07-01 JWS
				
					DifficultyManager = Spawn( DifficultyManagerClass );
					DifficultyManager.SetDifficulty( DifficultyLevel );

					log("Level DifficultyManager set to: " $ DifficultyManager);
					log("Level Applied difficulty=" $ DifficultyManager.GetDifficulty() );
				}
			}
			else	// Skirmish game
			{
				log(self$"Considering changing Level DifficultyManager for Skirmish.  DifficultyManager = " $ DifficultyManager, 'PSV');

				if (DifficultyManager != None)
				{
					if (!DifficultyManager.IsA('DifficultyManagerSkirmish'))
					{
						DifficultyManager.destroy();
						DifficultyManager = None;
					}
				}

				if (DifficultyManager == None)
				{
					// PSV: 4/7/2005 Skirmish needs its own difficulty manager   
					DifficultyManagerClass = class<IDifficultyManager>( DynamicLoadObject("gbxAI.DifficultyManagerSkirmish", class'Class' ) );
					// Default to easy until told otherwise
					DifficultyLevel = DIFF_EASY; 
				
					DifficultyManager = Spawn( DifficultyManagerClass );
					DifficultyManager.SetDifficulty( DifficultyLevel );

					log(self$"Level DifficultyManager set to: " $ DifficultyManager, 'PSV');
					log(self$"Level Applied difficulty=" $ DifficultyManager.GetDifficulty(), 'PSV');
				}
			}
		}
		else
		{
			log(self$" LevelInfo::PostLinearize() Game == None so we don't know which DifficultyManager to spawn!", 'PSV');
		}
	}
}

simulated event UpdateDistanceFadeScale(bool UseSplitScreenDistanceFade)
{
	local ZoneInfo Zone;

	foreach AllActors(class'ZoneInfo', Zone)
	{
		if (UseSplitScreenDistanceFade)
		{
			Zone.DistanceFadeScale = Zone.SplitScreenDistanceFadeScale;
		}
		else
		{
			Zone.DistanceFadeScale = Zone.default.DistanceFadeScale;
		}
	}
}

simulated function class<GameInfo> GetGameClass()
{
	local class<GameInfo> G;

	if(Level.Game != None)
		return Level.Game.Class;

	if (GRI != None && GRI.GameClass != "")
		G = class<GameInfo>(DynamicLoadObject(GRI.GameClass,class'Class'));
	if(G != None)
		return G;

	if ( DefaultGameType != "" )
		G = class<GameInfo>(DynamicLoadObject(DefaultGameType,class'Class'));

	return G;
}

simulated event FillPrecacheMaterialsArray()
{
	local Actor A;
	local class<GameInfo> G;

	if ( NetMode == NM_DedicatedServer )
		return;
	if ( Level.Game == None )
	{
		if ( (GRI != None) && (GRI.GameClass != "") )
			G = class<GameInfo>(DynamicLoadObject(GRI.GameClass,class'Class'));
		if ( (G == None) && (DefaultGameType != "") )
			G = class<GameInfo>(DynamicLoadObject(DefaultGameType,class'Class'));
		if ( G == None )
			G = class<GameInfo>(DynamicLoadObject(PreCacheGame,class'Class'));
		if ( G != None )
			G.Static.PreCacheGameTextures(self);
	}
	ForEach AllActors(class'Actor',A)
	{
		A.UpdatePrecacheMaterials();
	}
}

simulated event FillPrecacheStaticMeshesArray()
{
	local Actor A;
	local class<GameInfo> G;

	if ( NetMode == NM_DedicatedServer )
		return;
	if ( Level.Game == None )
	{
		if ( (GRI != None) && (GRI.GameClass != "") )
			G = class<GameInfo>(DynamicLoadObject(GRI.GameClass,class'Class'));
		if ( (G == None) && (DefaultGameType != "") )
			G = class<GameInfo>(DynamicLoadObject(DefaultGameType,class'Class'));
		if ( G == None )
			G = class<GameInfo>(DynamicLoadObject(PreCacheGame,class'Class'));
		if ( G != None )
			G.Static.PreCacheGameStaticMeshes(self);
	}

	ForEach AllActors(class'Actor',A)
		A.UpdatePrecacheStaticMeshes();
}

simulated event FillPrecacheMeshesArray()
{
	local Actor A;
	local class<GameInfo> G;

	if ( NetMode == NM_DedicatedServer )
		return;
	if ( Level.Game == None )
	{
		if ( (GRI != None) && (GRI.GameClass != "") )
			G = class<GameInfo>(DynamicLoadObject(GRI.GameClass,class'Class'));
		if ( (G == None) && (DefaultGameType != "") )
			G = class<GameInfo>(DynamicLoadObject(DefaultGameType,class'Class'));
		if ( G == None )
			G = class<GameInfo>(DynamicLoadObject(PreCacheGame,class'Class'));
		if ( G != None )
			G.Static.PreCacheGameMeshes(self);
	}

	ForEach AllActors(class'Actor',A)
		A.UpdatePrecacheMeshes();
}

simulated function AddPrecacheMaterial(Material mat)
{
    local int Index;

	if ( NetMode == NM_DedicatedServer )
		return;
    if (mat == None)
        return;

    Index = Level.PrecacheMaterials.Length;
    PrecacheMaterials.Insert(Index, 1);
	PrecacheMaterials[Index] = mat;
}

simulated function AddPrecacheStaticMesh(StaticMesh stat)
{
    local int Index;

	if ( NetMode == NM_DedicatedServer )
		return;
    if (stat == None)
        return;

    Index = Level.PrecacheStaticMeshes.Length;
    PrecacheStaticMeshes.Insert(Index, 1);
	PrecacheStaticMeshes[Index] = stat;
}

simulated function AddPrecacheMesh(Mesh stat)
{
    local int Index;

	if ( NetMode == NM_DedicatedServer )
		return;
    if (stat == None)
        return;

    Index = Level.PrecacheMeshes.Length;
    PrecacheMeshes.Insert(Index, 1);
	PrecacheMeshes[Index] = stat;
}

//
// Return the URL of this level on the local machine.
//
native simulated function string GetLocalURL();

//
// Demo build flag
//
native simulated final function bool IsDemoBuild();  // True if this is a demo build.


//
// XBOX flag
//
native simulated static final function bool IsXbox();		// true if this is running on xbox

//
// Return the URL of this level, which may possibly
// exist on a remote machine.
//
native simulated function string GetAddressURL();

//
// Jump the server to a new level.
//
event ServerTravel( string URL, bool bItems )
{
    local PlayerController P;

	if( NextURL=="" )
	{
		// gam ---
		if( (Game != None) && ((NetMode == NM_DedicatedServer) || (NetMode == NM_ListenServer) ) )
		{
            if( !Game.PreServerTravel(URL) )
            {
                foreach DynamicActors( class'PlayerController', P )
                {
                    if( NetConnection(P.Player)!=None )
                        continue;

                    P.ClientTravel( "?failed", TRAVEL_Relative, false ); // TODO we need this 2004-06-07 JWS
                    return;
                }
                return;
            }
        }
        // --- gam

		bLevelChange = true;
		bNextItems          = bItems;
		NextURL             = URL;
		if( Game!=None )
			Game.ProcessServerTravel( URL, bItems );
		else
			NextSwitchCountdown = 0;
	}
}

//
// ensure the DefaultPhysicsVolume class is loaded.
//
function ThisIsNeverExecuted()
{
	local DefaultPhysicsVolume P;
	P = None;
}

/* Reset()
reset actor to initial state - used when restarting level without reloading.
*/
function Reset()
{
	// perform garbage collection of objects (not done during gameplay)
	ConsoleCommand("OBJ GARBAGE");
	if (m_fCapturePreloadLog)
	{
		ConsoleCommand("PRELOADLOG DISABLE");
	}
	Super.Reset();
}

//-----------------------------------------------------------------------------
// Network replication.

replication
{
	reliable if( bNetDirty && Role==ROLE_Authority )
		Pauser, OraclePauser, TimeDilation, DefaultGravity, AuthMode;

	reliable if( bNetInitial && Role==ROLE_Authority )
		RagdollTimeScale, KarmaTimeScale, KarmaGravScale;
}

//
//	PreBeginPlay
//

simulated event PreBeginPlay()
{
	local class<IImpactManager> ImpactMgrClass;
	local class<IAISpeechManager> AISpeechManagerClass;
	local String SelfName;

	// Create the object pool.

	ObjectPool = new( Outer ) class'ObjectPool';	// GBX:naj - modified 3/11/04

// << GEARBOX/jmw:add - FEATURE: Messaging System
	SelfName = String(Self);
	if( Role == ROLE_Authority && 
		InStr(SelfName, "Entry") < 0 && 
		InStr(SelfName, "Startup") < 0 && 
		InStr(SelfName, "legal") < 0 && 
		InStr(SelfName, "Menu_map") < 0 )
	{
		MessageManager = Spawn( MessageManagerClass );
	}
// GEARBOX >>

// << GEARBOX/SJP:add - FEATURE: AI think interval
	AILastThinkStart = 0.0;
	AIThinkFraction = AIMaxThinkInterval * 2;
// GEARBOX >>

	// GBX:naj - Create the Impact Manager.
	ImpactMgrClass = class<IImpactManager>( DynamicLoadObject("gbxBase.ImpactManager", class'Class' ) );
	ImpactMgr = ImpactMgrClass.static.GetInstance( Outer, self );

	// GBX:naj - Create the pawn cache.
	ResetPawnList();

	log( self$ " LevelInfo::PreBeginPlay() About to create difficulty manager...", 'PSV' );

	// GBX:naj - Create the Difficulty Manager.
	if (NetMode == NM_Standalone)
	{
		log( self$ " LevelInfo::PreBeginPlay() Creating gbxAI.DifficultyManager", 'PSV' );
		DifficultyManagerClass = class<IDifficultyManager>( DynamicLoadObject("gbxAI.DifficultyManager", class'Class' ) );
	}
	else // Multiplayer needs its own difficulty manager   2004-04-28 JWS
	{
		if ( Game.IsA('WargameSkirmish') )
		{
			log( self$ " LevelInfo::PreBeginPlay() Creating gbxAI.DifficultyManagerSkirmish", 'PSV' );
			DifficultyManagerClass = class<IDifficultyManager>( DynamicLoadObject("gbxAI.DifficultyManagerSkirmish", class'Class' ) );
		}
		else
		{
			log( self$ " LevelInfo::PreBeginPlay() Creating gbxAI.DifficultyManagerMP", 'PSV' );
			DifficultyManagerClass = class<IDifficultyManager>( DynamicLoadObject("gbxAI.DifficultyManagerMP", class'Class' ) );
			DifficultyLevel = DIFF_Authentic; // Matt wants multiplayer to be hardcoded for the hardest setting for now. 2004-07-01 JWS
		}
	}

	log( self$ " LevelInfo::PreBeginPlay() Setting difficultylevel to " $DifficultyLevel, 'PSV' );

	DifficultyManager = Spawn( DifficultyManagerClass );
	DifficultyManager.SetDifficulty( DifficultyLevel );

	log("Level DifficultyManager set to: " $ DifficultyManager, 'PSV');
	log("Level Applied difficulty=" $ DifficultyManager.GetDifficulty(), 'PSV' );

	// GBX:jmw - Create the AI Speech Manager.
	AISpeechManagerClass = class<IAISpeechManager>( DynamicLoadObject("gbxBase.AISpeechManager", class'Class' ) );
	TheAISpeechManager = Spawn( AISpeechManagerClass );

	// GBX:CEK stash away the map file name
	if (MapFileName == "")
	{
		MapFileName = String(self);
		MapFileName = Caps(Left( MapFileName, InStr(MapFileName, ".") ));
	}
}

simulated function Pawn GetLocalPlayerPawn()
{
	local PlayerController PC;

	// get the playerpawn
	PC = GetLocalPlayerController();
	if ( PC != None )
	{
		return PC.Pawn;
	}
	else
	{
		Log( "LevelInfo::GetLocalPlayerPawn(): PlayerController NOT Found", 'RSC' );
		return None;
	}
}

simulated function PlayerController GetLocalPlayerController()
{
	local PlayerController PC;

	if ( Level.NetMode == NM_DedicatedServer )
		return None;
	if ( LocalPlayerController != None )
		return LocalPlayerController;

	ForEach DynamicActors(class'PlayerController', PC)
	{
		if ( Viewport(PC.Player) != None )
		{
			LocalPlayerController = PC;
			break;
		}
	}
	return LocalPlayerController;
}

// << GEARBOX/SJP:add - FEATURE: AI think interval
simulated function float AIGetNextThinkStart()
{
	if( AILastThinkStart - AIThinkFraction <= 0.0f )
	{
		AIThinkFraction /= 2;
		AILastThinkStart = AIMaxThinkInterval - (AIThinkFraction / 2);
	}
	else
	{
		AILastThinkStart -= AIThinkFraction;
	}

	return AILastThinkStart;
}
// GEARBOX >>

// GBX:naj - added 11/19/03 - functions for the global pawn cache.
simulated event ResetPawnList()
{
	local class<IGbxPawnList> PawnListClass;

	if ( PawnList != None )
	{
		PawnList.Reset();
	}
	else
	{
		PawnListClass = class<IGbxPawnList>( DynamicLoadObject( "gbxBase.gbxPawnList", class'Class' ) );
		PawnList = Spawn( PawnListClass );
	}
}

simulated event IgbxPawnList GetPawnList()
{
	return PawnList;
}
// GBX:naj - end added 11/19/03

simulated function bool IsPaused()
{
	if (bSystemPaused)
		return true;
	return ( Pauser != None && ( TimeSeconds >= PauseDelay )) || OraclePauser != None;
}

simulated function string GetLevelFileName()
{
	return MapFileName;
}

simulated event bool IsMenuMap()
{
	return Left(GetLevelFileName(), 5) ~= "Menu_";
}

// Moved here from TriggeredScript.uc so that other parts of the code could use it easily 2004-09-28 JWS
simulated function string S_Localize(string KeyString, optional string IntFileName, optional string SectionName)
{
	if (SectionName == "")
	{
		SectionName = "LocalizedStrings";
	}

	if (IntFileName == "")
	{
		if (LocalizationFileName != "")
			IntFileName = LocalizationFileName;
		else
			IntFileName = "S_" $Caps(GetLevelFileName());

		Log( "S_Localize using int file " $IntFileName, 'TriggeredScript' );
	}

	return Localize(SectionName, KeyString, IntFileName);
}

simulated function bool UseMPStyleFatigue()
{
	local bool bUseMPStyle;

	if ( Level.m_bMPStyleFatigue )
		bUseMPStyle = true;
	else
		bUseMPStyle = false;

	return bUseMPStyle;
}

defaultproperties
{
	PreCacheGame="Engine.GameInfo"
    RemoteRole=ROLE_DumbProxy
	 bAlwaysRelevant=true
     TimeDilation=+00001.000000
	 Brightness=1
     bHiddenEd=True
	 DefaultTexture=DefaultTexture
	 WhiteSquareTexture=WhiteSquareTexture
	 LargeVertex=S_Vertex
	 HubStackLevel=0
	 DetailMode=DM_SuperHigh
	 PlayerDoppler=0
	 bWorldGeometry=true
	 VisibleGroups="None"
         KarmaTimeScale=0.9
         RagdollTimeScale=1
         MaxRagdolls=4
         bKStaticFriction=true
         KarmaGravScale=1
	 PhysicsDetailLevel=PDL_High
    DefaultGravity=-1500.0
	bCapFramerate=true

	DifficultyLevel=DIFF_Hard

     Title="Untitled"
    MoveRepSize=+64.0
    MusicVolumeOverride=-1
	SpeedOfSoundModifier=1.5

// << GEARBOX/jmw:add - FEATURE: Messaging System
	MessageManagerClass=class'gbxMessageManager'
// GEARBOX >>

// << GEARBOX/SJP:add - FEATURE: AI think interval
	AIMaxThinkInterval=+00000.500000
	AILastThinkStart=-000001.000000
// GEARBOX >>

// GBX:PAD: default m_flSightRadius to 0 so it won't override the regular sight distance by default.
	m_flSightRadius=0
	
	m_bFadeScreen=3	// Set to FADE_START_BLACK
	m_bFadeOverlay=3
	m_bFadeMapIntro=0

	BaseUnitSkillLevel=SKILL_Novice
	bUseLevelUnitSkillLevel=true

	m_flDoSaveGame=-1.0
	
	bPoolPawns=false
	
	CheckpointID=0
	DebugCheckpointID=-1
	SkirmishCheckpointID=0
	SkirmishDebugCheckpointID=-1

	// Defaults from KarmaSupport.cpp
	KAutoDisableVelocityThreshold=+00000.150000 //+00000.020000
	KAutoDisableAccelerationThreshold=+00000.150000 //+00000.050000
	KAutoDisableAngularVelocityThreshold=+00000.090000 //+00000.001000
	KAutoDisableAngularAccelerationThreshold=+00000.150000 //+00000.050000

	m_nMapIntroX=-1
	m_nMapIntroY=-1
	
	m_flSAViewOrbitTheta=0.0 // 0.0 lets the oracle camera set it's default

	bUseLegacyReadyToFire=false
	bEnableClientBattleDialogue=true
	bPreloadBattleDialogue=false
	bDefenseDiffHard = false;
	bNoGore=false
}
