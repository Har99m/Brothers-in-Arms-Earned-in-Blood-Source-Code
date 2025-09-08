//=============================================================================
// Actor: The base class of	all	actors.
// Actor is	the	base class of all gameplay objects.
// A large number of properties, behaviors and interfaces are implemented in Actor,	including:
//
// -	Display
// -	Animation
// -	Physics	and	world interaction
// -	Making sounds
// -	Networking properties
// -	Actor creation and destruction
// -	Triggering and timers
// -	Actor iterator functions
// -	Message	broadcasting
//
// This	is a built-in Unreal class and it shouldn't	be modified.
//=============================================================================
class Actor	extends	ActorLite
	abstract
	native
	nativereplication;

const MAXSTEPHEIGHT	= 35.0;	// Maximum step	height walkable	by pawns
const MINFLOORZ	= 0.7; // minimum z	value for floor	normal (if less, not a walkable	floor) 0.7 ~= 45 degree	angle for floor
					   
enum ELightType
{
	LT_None,
	LT_Steady,
	LT_Pulse,
	LT_Blink,
	LT_Flicker,
	LT_Strobe,
	LT_BackdropLight,
	LT_SubtlePulse,
	LT_TexturePaletteOnce,
	LT_TexturePaletteLoop,
	LT_FadeOut
};

enum ELightEffect
{
	LE_None,
	LE_ObsoleteA,
	LE_ObsoleteB,
	LE_ObsoleteC,
	LE_Searchlight,
	LE_SlowWave,
	LE_FastWave,
	LE_ObsoleteD,
	LE_StaticSpot,
	LE_Shock,
	LE_Disco,
	LE_ObsoleteE,
	LE_Spotlight,
	LE_NonIncidence,
	LE_Shell,
	LE_ObsoleteF,
	LE_Interference,
	LE_Cylinder,
	LE_Rotor,
	LE_Sunlight,
	LE_QuadraticNonIncidence,
};

enum EPhysics
{
	PHYS_None,
	PHYS_Walking,
	PHYS_Falling,
	PHYS_Swimming,
	PHYS_Flying,
	PHYS_Rotating,
	PHYS_Projectile,
	PHYS_Interpolating,
	PHYS_MovingBrush,
	PHYS_Spider,
	PHYS_Trailer,
	PHYS_Ladder,
	PHYS_RootMotion,
	PHYS_Karma,
	PHYS_KarmaRagDoll
};

enum EDrawType
{
	DT_None,
	DT_Sprite,
	DT_Mesh,
	DT_Brush,
	DT_RopeSprite,
	DT_VerticalSprite,
	DT_Terraform,
	DT_SpriteAnimOnce,
	DT_StaticMesh,
	DT_DrawType,
	DT_Particle,
	DT_AntiPortal,
	DT_FluidSurface,
	DT_GbxFluidSurface,
	DT_GbxWires,
	DT_StaticMeshSorted,
};

enum EFilterState
{
	FS_Maybe,
	FS_Yes,
	FS_No
};

enum EDetailMode
{
	DM_Low,
	DM_High,
	DM_SuperHigh
};

enum ENetRole
{
	ROLE_None,				// No role at all.
	ROLE_DumbProxy,			// Dumb	proxy of this actor.
	ROLE_SimulatedProxy,	// Locally simulated proxy of this actor.
	ROLE_AutonomousProxy,	// Locally autonomous proxy	of this	actor.
	ROLE_Authority,			// Authoritative control over the actor.
};

enum ERenderStyle
{
	STY_None,
	STY_Normal,
	STY_Masked,
	STY_Translucent,
	STY_Modulated,
	STY_Alpha,
	STY_Additive,
	STY_Subtractive,
	STY_Particle,
	STY_AlphaZ,
};

enum ESoundOcclusion
{
	OCCLUSION_Default,
	OCCLUSION_None,
	OCCLUSION_BSP,
	OCCLUSION_StaticMeshes,
};

enum ESoundSlot
{
	SLOT_None,
	SLOT_Misc,
	SLOT_Pain,
	SLOT_Interact,
	SLOT_Ambient,
	SLOT_Talk,
	SLOT_Interface,
	SLOT_WeaponFire1,
	SLOT_WeaponFire2
};

enum ESoundCategory
{
    SC_MUSIC,
    SC_AMBIENT,
    SC_CINEMATIC,
    SC_SOUNDFX,
};

enum EMusicTransition
{
	MTRAN_None,
	MTRAN_Instant,
	MTRAN_Segue,
	MTRAN_Fade,
	MTRAN_FastFade,
	MTRAN_SlowFade,
};

enum EForceType
{
	FT_None,
	FT_DragAlong,
};

enum ETravelType
{
	TRAVEL_Absolute,	// Absolute	URL.
	TRAVEL_Partial,		// Partial (carry name,	reset server).
	TRAVEL_Relative,	// Relative	URL.
};

enum EDoubleClickDir
{
	DCLICK_None,
	DCLICK_Left,
	DCLICK_Right,
	DCLICK_Forward,
	DCLICK_Back,
	DCLICK_Active,
	DCLICK_Done
};

enum eKillZType
{
	KILLZ_None,
	KILLZ_Lava,
	KILLZ_Suicide
};

enum EUnitType
{
	UnitType_Assault,
	UnitType_Base,
	UnitType_Vehicle,
	UnitType_None
};

enum ESpecialSort
{
    SS_Default,
    SS_SkyDome,
    SS_SkyTerrainOuter,
    SS_Normal,
    SS_Wires,
    SS_Water,
    SS_SkyTerrainInner,
    SS_SkyDistantObjects,
};

struct ActorRenderDataPtr {	var	int	Ptr; };
struct LightRenderDataPtr {	var	int	Ptr; };
struct ProjectorRenderInfoPtr {	var	int	Ptr; };	// Hack	to to fool C++ header generation...
struct StaticMeshProjectorRenderInfoPtr	{ var int Ptr; };

struct BatchReference
{
	var	int	BatchIndex;
	var	int	ElementIndex;
};

struct PointRegion
{
	var	zoneinfo	Zone;		// Zone.
	var	int			iLeaf;		// Bsp leaf.
	var	byte		ZoneNumber;	// Zone	number.
};

struct native export XboxAddr
{
	var	int		ina;
	var	int		inaOnline;
	var	int		wPortOnline;
	var	int		VoiceChatterHandle;
	var int		VoiceChannel;
	var	byte	abEnet[6];
	var	byte	abOnline[20];
	var	String	Gamertag;
};

struct KRBVec
{
	var	float	X;
	var	float	Y;
	var	float	Z;
};

struct KRigidBodyState
{
	var	KRBVec	Position;
	var	Quat	Quaternion;
	var	KRBVec	LinVel;
	var	KRBVec	AngVel;
};

struct KCarState
{
	var	KRBVec ChassisPosition;
	var	Quat   ChassisQuaternion;
	var	KRBVec ChassisLinVel;
	var	KRBVec ChassisAngVel;
	var	float  WheelHeight[4]; // FL, FR, RL, RR
	var	float  FrontWheelAng[2]; //	FL,	FR
	var	float  WheelVertVel[4];
	var	float  ServerSteering;
	var	float  ServerTorque;
	var	bool   ServerBrake;
	var	bool   ServerHandbrakeOn;
	var	bool   bNewState; // Set to	true whenever a	new	state is received and should be	processed
};

// Scary internal params used by Karma. BE VERY CAREFUL!!
// NB. These take affect until you quit the game! Make sure you reset them to defaults when leaving mod etc.

struct KSimParams
{
	var	float	GammaPerSec; // Relaxation constant. Making it larger pushes things apart harder when they penetrate.
	var	float	Epsilon; // Global constraint compliance. Making it larger makes contacts/joints softer.
	var	float	PenetrationOffset; // Resting penetration. Making this larger can reduce jiggling.
	var	float	PenetrationScale; // Artificially increase penetration - makes contacts 'stiffer'
	var	float	ContactSoftness; // Softness of just contact constraints.
	var	float	MaxPenetration; // Maximum penetration allowed.
	var	float	MaxTimestep; // Maximum timestep ever used to advance rigid body simulation.
};

struct AnimRep
{
	var	name AnimSequence;
	var	bool bAnimLoop;
	var	byte AnimRate;		// note	that with compression, max replicated animrate is 4.0
	var	byte AnimFrame;
	var	byte TweenRate;		// note	that with compression, max replicated tweentime	is 4 seconds
};

// GEARBOX: GBX:naj: Flags are a kind of 'smart bool.'  In addition to maintaining a binary statement,
// they also mark the time that they were set to true or false ('raised' and 'lowered' time, respectively).
// When set to true, they also can be set with an optional time-out value; when the time-out expires, the flag
// is set to false automatically.  The time-out is updated lazily, that is, only when one of the flag's functions 
// are called, so there's no need for an expensive update loop to maintain the flags.
struct native export Flag
{
	var byte Value;
	var byte Raised;
	var byte Lowered;
	var float RaisedTime;
	var float LoweredTime;
	var float Duration;
};

//
//// BEGIN POINTERS
//////
var				const Actor							Owner;				// Owner actor.
var				const Actor							Base;				// Actor we're standing	on.
var				const LevelInfo						Level;				// Level this actor	is on.
var				transient const	Level				XLevel;				// Level object.
var(Display)	mesh								Mesh;				// Mesh	if DrawType=DT_Mesh.
var(Display)	const StaticMesh					StaticMesh;			// StaticMesh if DrawType=DT_StaticMesh
var				transient MeshInstance				MeshInstance;		// Mesh	instance.
var				const native ActorRenderDataPtr		ActorRenderData;
var				const native LightRenderDataPtr		LightRenderData;
var				Pawn								Instigator;			// Pawn	responsible	for	damage caused by this actor.
var(Sound)		sound								AmbientSound;		// Ambient sound effect.
var				Inventory							Inventory;			// Inventory chain.
var(Display)	Material							Texture;			// Sprite texture.if DrawType=DT_Sprite
var				StaticMeshInstance					StaticMeshInstance;	// Contains	per-instance static	mesh data, like	static lighting	data.
var				const export model					Brush;				// Brush if	DrawType=DT_Brush.
var				const PhysicsVolume					PhysicsVolume;		// physics volume this actor is	currently in
var(Display)	ConvexVolume						AntiPortal;			// Convex volume used for DT_AntiPortal
var				Material							RepSkin;			// replicated skin (sets Skins[0] if not none)
var				const actor							Deleted;			// Next	actor in just-deleted chain.
var				Actor								PendingTouch;		// Actor touched during	move which wants to	add	an effect after	the	movement completes
var(Karma)		export editinline KarmaParamsCollision KParams;			// Parameters for Karma	Collision/Dynamics.
var				class<LocalMessage>					MessageClass;
var(Display)	transient mesh						EditorMesh;			// Mesh	if DrawType=DT_Mesh.
var(Display)	string								EditorMeshName;		// mesh name to be loaded in the editor when Mesh == None
var(Display)	transient StaticMesh				EditorStaticMesh;	// Mesh	if DrawType=DT_StaticMesh.
var(Display)	string								EditorStaticMeshName;	// mesh name to be loaded in the editor when StaticMesh == None
//////
//// END POINTERS
//

var(Movement)	const vector				Location;			// Actor's location; use Move to set.
var(Movement)	const rotator				Rotation;			// Rotation.
var(Movement)	vector						Velocity;			// Velocity.
var				vector						Acceleration;		// Acceleration.
var				vector						CachedLocation;
var				rotator						CachedRotation;		// Temporarily leaving in for being	able to	test bad coherency of LocalToWorld() and WorldToLocal()
var				transient const	Matrix		CachedLocalToWorld;	// Cached for lookups to LocalToWorld()	calls
var				transient const	Matrix		CachedWorldToLocal;	// Cached for lookups to WorldToLocal()	calls
var				const Matrix				HardRelMatrix;		// Transform of	actor in base's	ref	frame. Doesn't change after	SetBase.

//
//// BEGIN BOOLS
//////
var(Advanced)	bool						bStatic;				// Does	not	move or	change over	time. Don't	let	L.D.s change this -	screws up net play
var(Advanced)	bool						bHidden;				// Is hidden during	gameplay.
var(Advanced)	const bool					bNoDelete;				// Cannot be deleted during	play.
var				const bool					bDeleteMe;				// About to	be deleted.
var				const bool					bKeepOnClient;			// Keep around on the client when spawned during level loading...needed since you can't spawn something with bNoDelete 2005-02-04 JWS
var(Lighting)	bool						bDynamicLight;			// This	light is dynamic.
var				bool						bTimerLoop;				// Timer loops (else is	one-shot).
var				bool						bOnlyOwnerSee;			// Only	owner can see this actor.
var(Advanced)	bool						bHighDetail;			// Only	show up	in high	or super high detail mode.
var(Advanced)	bool						bSuperHighDetail;		// Only	show up	in super high detail mode.
var				bool						bOnlyDrawIfAttached;	// don't draw this actor if	not	attached (useful for net clients where attached	actors and their bases'	replication	may	not	be synched)
var(Advanced)	bool						bStasis;				// In StandAlone games,	turn off if	not	in a recently rendered zone	turned off if  bStasis	and	physics	= PHYS_None	or PHYS_Rotating.
var				bool						bTrailerAllowRotation;	// If PHYS_Trailer and want	independent	rotation control.
var				bool						bTrailerSameRotation;	// If PHYS_Trailer and true, have same rotation	as owner.
var				bool						bTrailerPrePivot;		// If PHYS_Trailer and true, offset	from owner by PrePivot.
var				bool						bWorldGeometry;			// Collision and Physics treats	this actor as world	geometry
var(Display)	bool						bAcceptsProjectors;		// Projectors can project onto this	actor
var				bool						bAcceptsShadowProjectors;   // ZONER: OBSOLETE DUE TO bProjFlag system below (bool kept for conversion with ucc pkgxform tool)
var				bool						bOrientOnSlope;			// when	landing, orient	base on	slope of floor
var				const bool					bOnlyAffectPawns;		// Optimisation	- only test	ovelap against pawns. Used for influences etc.
var(Display)	bool						bDisableSorting;		// Manual override for translucent material	sorting.
var(Movement)	bool						bIgnoreEncroachers;		// Ignore collisions between movers	and
var				bool						bShowOctreeNodes;
var				bool						bWasSNFiltered;				// Mainly for debugging	- the way this actor was inserted into Octree.
var				const bool					bNetTemporary;				// Tear-off	simulation in network play.
var				bool						bOnlyRelevantToOwner;		// this	actor is only relevant to its owner.
var				bool						bAlwaysRelevant;			// Always relevant for network.
var				bool						bReplicateInstigator;		// Replicate instigator	to client (used	by bNetTemporary projectiles).
var				bool						bReplicateMovement;			// if true,	replicate movement/location	related	properties
var				bool						bSkipActorPropertyReplication; // if true, don't replicate actor class variables for this actor
var				bool						bUpdateSimulatedPosition;	// if true,	update velocity/location after initialization for simulated	proxies
var				bool						bTearOff;					// if true,	this actor is no longer	replicated to new clients, and is "torn	off" (becomes a	ROLE_Authority)	on clients to which	it was being replicated.
var				bool						bOnlyDirtyReplication;		// if true,	only replicate actor if	bNetDirty is true -	useful if no C++ changed attributes	(such as physics) bOnlyDirtyReplication	only used with bAlwaysRelevant actors
var				bool						bReplicateAnimations;		// Should replicate	SimAnim
var	const		bool						bNetInitialRotation;		// Should replicate	initial	rotation
var				bool						bCompressedPosition;		// used	by networking code to flag compressed position replication
var				bool						bAlwaysZeroBoneOffset;		// if true,	offset always zero when	attached to	skeletalmesh
var(Display)	bool						bOpaqueForSituationalAwarenessView;	// GBX:PAD:	If set to true,	this can be	seen through in	situational	awareness view
var(Display)	bool						bAlphaFogBlend;			// GBX:ZONER: This actor should	dynamically	turn on	alpha blending and fade	out	(aka alpha fog)
var(Display)	bool						bDontFrustumCull;		// GBX:jlb:	Don't do frustum culling (needed sometimes when	mesh needs to be rendered when location	is outside frustum)
var(Display)	bool						bIgnoreFarPlane;		// GBX:ZONER: Ignore far plane defined by zone fog,	or zone	distance fade (alpha fog)
var(Display)	bool						bDoInverseDistanceFade;	// For (some) skybox actors, they should use the inverse distancefade ranges from their	zoneinfo instead of	the	normal distancefade	for	alpha fog
var(Display)    bool                        bRenderAttachmentsFirst;    // GBX:ZONER: Forces the attachments to render before the actor (only affects emitters since static/skelmesh attachments are batched up via other methods)
var(Display)    bool                        bRenderExtendedFirst;    // GBX:ZONER: Forces the attachments to render before the actor (only affects emitters since static/skelmesh attachments are batched up via other methods)
var(Material)	bool						GetSurfTypeFromTexture;	// GBX:naj - added 5/23/03
var(Lighting)	bool						bSpecialLit;			// Only	affects	special-lit	surfaces.
var(Lighting)	bool						bIgnoreZoneAmbient;		// GBX:ZONER: Actor does not receive zone ambient lighting
var(Lighting)	bool						bActorShadows;			// Light casts actor shadows.
var(Lighting)	bool						bSelfShadowing;			// actor casts shadows on itself
var(Lighting)	bool						bCorona;				// Light uses Skin as a	corona.
var(Lighting)	bool						bBloom;					// Light generates bloom
var(Lighting)	bool						bLightingVisibility;	// Calculate lighting visibility for this actor	with line checks.
var(Lighting)	bool						bUseDynamicLights;
var				bool						bLightChanged;			// Recalculate this	light's	lighting now.
var(Movement)	bool						bHardAttach;			// Uses	'hard' attachment code.	bBlockActor	and	bBlockPlayer must also be false.  This actor cannot	then move relative to base (setlocation	etc.). Dont	set	while currently	based on something!
var(Lighting)	bool						bUnlit;					// Lights don't	affect actor.
var(Lighting)	bool						bUseAmbientForUnlit;	// Actor's AmbientLight/AmbientAlpha is used when bUnlit is true instead of hardcoded (127/127/127/255)
var(Lighting)	bool						bShadowCast;			// Casts static	shadows.
var(Lighting)	bool						bStaticLighting;		// Uses	raytraced lighting.
var(Lighting)	bool						bUseLightingFromBase;	// Use Unlit/AmbientGlow from Base
var(Display)	bool						bAlphaFogable;			// Should calculate	and	set	alphafog/alpharefscale
var				bool						bHurtEntry;				// keep	HurtRadius from	being reentrant
var(Advanced)	bool						bGameRelevant;			// Always relevant for game
var(Advanced)	bool						bCollideWhenPlacing;	// This	actor collides with	the	world when placing.
var				bool						bTravel;				// Actor is	capable	of travelling among	servers.
var(Advanced)	bool						bMovable;				// Actor can be	moved.
var				bool						bDestroyInPainVolume;	// destroy this	actor if it	enters a pain volume
var				bool						bCanBeDamaged;			// can take	damage
var(Advanced)	bool						bShouldBaseAtStartup;	// if true,	find base for this actor at	level startup, if collides with	world and PHYS_None	or PHYS_Rotating
var				bool						bPendingDelete;			// set when	actor is about to be deleted (since	endstate and other functions called	during deletion	process	before bDeleteMe is	set).
var				bool						bAnimByOwner;			// Animation dictated by owner.
var				bool						bOwnerNoSee;			// Everything but the owner	can	see	this actor.
var(Advanced)	bool						bCanTeleport;			// This	actor can be teleported.
var				bool						bClientAnim;			// Don't replicate any animations -	animation done client-side
var				bool						bDisturbFluidSurface;	// Cause ripples when in contact with FluidSurface.
var				const bool					bAlwaysTick;			// Update even when	players-only.
var(Sound)		bool						bFullVolume;			// Whether to apply	ambient	attenuation.
var(Collision)	const bool					bCollideActors;			// Collides	with other actors.
var(Collision)	bool						bCollideWorld;			// Collides	with the world.
var(Collision)	bool						bBlockActors;			// Blocks other	nonplayer actors.
var(Collision)	bool						bBlockPlayers;			// Blocks other	player actors.
var(Collision)	bool						bBlockPlayersUS;		// Blocks other	player actors but only if they are on the US team
var(Collision)	bool						bBlockPlayersGerman;	// Blocks other	player actors but only if they are on the German team
var(Collision)	bool						bBlockPlayersSpecial;	// Uses	a callback to block	players	(only valid	if bBlockPlayersUS or bBlockPlayersGerman is true)
var(Collision)	bool						bProjTarget;			// Projectiles should potentially target this actor.
var(Collision)	bool						bBlockZeroExtentTraces;	// block zero extent actors/traces
var(Collision)	bool						bBlockNonZeroExtentTraces;	  // block non-zero	extent actors/traces
var(Collision)	bool						bAutoAlignToTerrain;	// Auto-align to terrain in	the	editor
var(Collision)	bool						bUseCylinderCollision;	// Force axis aligned cylinder collision (useful for static	mesh pickups, etc.)
var(Collision)	const bool					bBlockKarma;			// Block actors	being simulated	with Karma.
var(Collision)	bool						bCollideSkeletalMesh;	// Collide with	BoneCollisionSphere	or BoneCollisionBoxes of skeletal meshes
var(Collision)	const bool					bTraceListener;			// This	actor would	like to	be notified	(via event TraceTouch) of traces that penetrate	it.	bCollideActors must	also be	true.
var(Collision)	const bool					bVisBlockingVolume;		// This	actor is a VisBlockingVolume (blocks visibility of AI Pawns)
var				bool						bNetNotify;				// actor wishes	to be notified of replication events
var				bool						bIgnoreOutOfWorld;		// Don't destroy if	enters zone	zero
var(Movement)	bool						bBounce;				// Bounces when	hits ground	fast.
var(Movement)	bool						bFixedRotationDir;		// Fixed direction of rotation.
var(Movement)	bool						bRotateToDesired;		// Rotate to DesiredRotation.
var				bool						bInterpolating;			// Performing interpolating.
var				const bool					bJustTeleported;		// Used	by engine physics -	not	valid for scripts.
var				bool						bMessageListener;		//GEARBOX/jmw:add -	FEATURE: Messaging System
var				const bool					bNetInitial;			// Initial network update.
var				const bool					bNetOwner;				// Player owns this	actor.
var				const bool					bNetRelevant;			// Actor is	currently relevant.	Only valid server side,	only when replicating variables.
var				const bool					bDemoRecording;			// True	we are currently demo recording
var				const bool					bClientDemoRecording;	// True	we are currently recording a client-side demo
var				const bool					bRepClientDemo;			// True	if remote client is	recording demo
var				const bool					bClientDemoNetFunc;		// True	if we're client-side demo recording	and	this call originated from the remote.
var				const bool					bDemoOwner;				// Demo	recording driver owns this actor.
var				bool						bNoRepMesh;				// don't replicate mesh
var(Advanced)	bool						bHiddenEd;				// Is hidden during	editing.
var(Advanced)	bool						bHiddenEdGroup;			// Is hidden by	the	group brower.
var(Advanced)	bool						bDirectional;			// Actor shows direction arrow during editing.
var				const bool					bSelected;				// Selected	in UnrealEd.
var(Advanced)	bool						bEdShouldSnap;			// Snap	to grid	in editor.
var				bool						bObsolete;				// actor is	obsolete - warn	level designers	to remove it
var(Collision)	bool						bPathColliding;			// this	actor should collide (if bWorldGeometry	&& bBlockActors	is true) during	path building (ignored if bStatic is true, as actor	will always	collide	during path	building)
var				bool						bScriptInitialized;		// set to prevent re-initializing of actors	spawned	during level startup
var(Advanced)	bool						bLockLocation;			// Prevent the actor from being	moved in the editor.
var				bool						m_bUseRootRotation;		// Is root motion translation turned on	for	this Pawn?
var				bool						m_fNoCalcBones;			// If set, do not calculate	bones in GetFrame.	Just use whatever was last in the cache.
var				bool						m_fAutoSetFrameOffset;	// If set, then	GetFrame will automatically	figure out a good frame	offset to which	to throttle	the	animation rate.
var(Display)    bool                        bPlanarSort;            // Actor is a XY axis aligned sheet (aka water) and should alpha sort based on Z distance to camera 
var(Oracle)		bool						bExcludeFromOracleCam;	// This actor is always excluded from situational awareness view
var				bool						bTraceWater;			// if true, trace() by this actor returns collisions with water volumes -BB
var				bool						bUnloaded;				// RSC: added for unlimited ammo cheat
var(Display)    bool                        bUseSpecialZoneClipPlanes;
var				const bool					bDeleteSimple;			// We know this has no references to it, so go ahead and free up the memory without iterating through all actors to clear properties.
var				const bool					bKillPoolableEarly;		// If this flag is set, we are saying that Spawn can create a new instance using a still active instance of the actor in the pool.


//////
//// END BOOLS
//

var				float						flActorCreateTime;		// At what time was this actor spawned?  Used to grab the most convenient and oldest poolable actor.

//
//// BEGIN ENUMS AND BYTES
//////
var(Lighting)	ELightType					LightType;
var(Lighting)	ELightEffect				LightEffect;
var(Movement)	const EPhysics				Physics;
var(Material)	ESurfaceTypes				SurfaceType;			// GBX:naj - added 5/22/03
var(Display)	const EDrawType				DrawType;
var				const native EFilterState	StaticFilterState;
var				ENetRole					RemoteRole;
var				ENetRole					Role;
var(Display)	ERenderStyle				Style;
var(Sound)		ESoundOcclusion				SoundOcclusion;			// Sound occlusion approach.
var(Force)		EForceType					ForceType;
var(Display)    ESpecialSort                SpecialSort;
var(LightColor)	byte						LightHue;
var(LightColor)	byte						LightSaturation;
var(Lighting)	byte						LightPeriod;
var(Lighting)	byte						LightPhase;
var(Lighting)	byte						LightCone;
var(AmbientColor)	byte					AmbientGlow;		// ZONER: deprecated, favor	using AmbientHue/AmbientSaturation/AmbientBrightness instead
var(AmbientColor)	byte					AmbientHue;
var(AmbientColor)	byte					AmbientSaturation;
var(AmbientColor)	byte					AmbientBrightness;
var(AmbientColor)   byte                    AmbientAlpha;
var(Lighting)	byte						MaxLights;			// Limit to	hardware lights	active on this primitive.
var(Sound)		byte						SoundVolume;			// Volume of ambient sound.
var(Sound)		byte						SoundPitch;				// Sound pitch shift, 64.0=none.
var				byte						m_bBoneCalcFrameOffset;		   // If >0, then wait every set frame before recalculating	bones in GetFrame, otherwise use what was last in the cache.
var				byte						m_bMaxBoneCalcFrameOffset;	   // If >0, then wait every set frame before recalculating	bones in GetFrame, otherwise use what was last in the cache.
var				byte						m_bCurBoneCalcFrameOffset;	   // Countdown	of how many	frames to go before	we calculate bones again.
//////
//// END ENUMS AND BYTES
//

//
////
////// TRANSIENT BOOLS
var				transient const	bool		bTicked;				// Actor has been updated.
var				transient const	bool		bNetDirty;					// set when	any	attribute is assigned a	value in unrealscript, reset when the actor	is replicated
var				transient bool				bLocalToWorldCached;	// Zoner: used for caching LocalToWorld() and WorldToLocal()
var				transient bool				bWorldToLocalCached;	// Zoner: used for caching LocalToWorld() and WorldToLocal()
var				transient bool				bEdSnap;				// Should snap to grid in UnrealEd.
var				transient const	bool		bTempEditor;			// Internal	UnrealEd.
var				transient bool				bPathTemp;				// Internal/path building
var				transient const bool		bShouldStopKarma;		// Internal.
////// END TRANSIENT BOOLS
////
//

var				color						MyLighting;
var(LightColor)	float						LightBrightness;
var(Lighting)	float						LightRadius;
var				const native int			RenderRevision;
var(Display)	const name					ForcedVisibilityZoneTag; //	Makes the visibility code treat	the	actor as if	it was in the zone with	the	given tag.
var				transient const	int			NetTag;
var				float						NetUpdateTime;		// time of last update
var				float						NetUpdateFrequency;	// How many	seconds	between	net	updates.
var				float						NetPriority;		// Higher priorities means update it more frequently.
var				const name					AttachmentBone;		// name	of bone	to which actor is attached (if attached	to center of base, =='')
var(Advanced)	float						LifeSpan;			// How old the object lives	before dying, 0=forever.
var				const PointRegion			Region;			// Region this actor is	in.
var				float						TimerRate;		// Timer event,	0=no timer.
var				transient float				LastRenderTime;	// last	time this actor	was	rendered.
var(Events)		name						Tag;			// Actor's tag name.
var				transient array<int>		Leaves;			// BSP leaves this actor is	in.
var(Events)		name						Event;			// The event this actor	causes.
var				const float					TimerCounter;	// Counts up until it reaches TimerRate.
var(Object)		name						InitialState;
var(Object)		name						Group;
var				const array<Actor>			Touching;		// List	of touching	actors.
var				transient const	array<int>	OctreeNodes;	// Array of	nodes of the octree	Actor is currently in. Internal	use	only.
var				transient const	Box			OctreeBox;		// Actor bounding box cached when added	to Octree. Internal	use	only.
var				transient const	vector		OctreeBoxCenter;
var				transient const	vector		OctreeBoxRadii;
var				const float					LatentFloat;	// Internal	latent function	use.
var				const native int			CollisionTag;
var				transient const	int			JoinedTag;
var(Movement)	name						AttachTag;
var				const array<Actor>			Attached;			// array of	actors attached	to this	actor.
var				const vector				RelativeLocation;	// location	relative to	base/bone (valid if	base exists)
var				const rotator				RelativeRotation;	// rotation	relative to	base/bone (valid if	base exists)
var				const native array<ProjectorRenderInfoPtr>				Projectors;			// Projected textures on this actor
var				const native array<StaticMeshProjectorRenderInfoPtr>	StaticMeshProjectors;
var				Vector						VecLightOffset;		// GBX:PAD:	added this to set an offset	from the actor location	at which dlights should	be applied
var(Display)	const float					DrawScale;			// Scaling factor, 1.0=normal size.
var(Display)	const vector				DrawScale3D;		// Scaling vector, (1.0,1.0,1.0)=normal	size.
var(Display)	vector						PrePivot;			// Offset from box center for drawing.
var(Display)	array<Material>				Skins;				// Multiple	skin support - not replicated.
var(Display)	float						CullDistance;		// 0 ==	no distance	cull, <	0 only drawn at	distance > 0 cull at distance
var(Display)	float						ScaleGlow;
var(Sound)		float						SoundRadius;			// Radius of ambient sound.
var(Sound)		float						TransientSoundVolume;  // default sound	volume for regular sounds (can be overridden in	playsound)
var(Sound)		float						TransientSoundRadius;  // default sound	radius for regular sounds (can be overridden in	playsound)
var(Collision)	const float					CollisionRadius;		// Radius of collision cyllinder.
var(Collision)	const float					CollisionHeight;		// Half-height cyllinder.
var(Movement)	float						Mass;				// Mass	of this	actor.
var(Movement)	float						Buoyancy;			// Water buoyancy.
var(Movement)	rotator						RotationRate;		// Change in rotation per second.
var(Movement)	rotator						DesiredRotation;	// Physics will	smoothly rotate	actor to this rotation if bRotateToDesired.
var				const vector				ColLocation;		// Actor's old location	one	move ago. Only for debugging
var				const native int			KStepTag;
var				float						AccumKarmaAngleError;
var				transient AnimRep			SimAnim;		 //	only replicated	if bReplicateAnimations	is true
var				vector						m_vecRootMotionOffset;	 //	Offset to allow	control	of translation direction of	the	root bone
var				const array<byte>			m_ExcludeSkeletalBranch; //	Array of bones that	are	the	root of	branches to	exclude	from skeletal calculations and blending.
var				float						m_fAmbientSoundFadeInTime;
var				float						m_fAmbientSoundFadeOutTime;
var				float						RagdollStartTime;  // time when KInitSkeletonKarma() was called on this Actor

////
// ZONER: HACK: Projector permission flags, for Projectors this is the kind of projector it is, for other Actors its what kind of projectors can hit it
// ZONER: HACK: Limited to 32 bits, these variables are cast to int and used as a bitmask to determine projector flags
// ZONER: DO NOT TOUCH THIS SECTION WITHHOUT UNDERSTANDING WHATS GOING ON IN C++!
// ZONER: Projectors should set the single-most best flag for the job (multiple are allowable but if any single mask to true it will project!)
// ZONER: If the projector doesn't set ANY FLAGS then bAcceptsProjectors is used at face-value like in original Unreal
//
var(Force)		float						ForceRadius;
var(Force)		float						ForceScale;
//
// Zoner: C++ CODE USES &ForceScale to calculate offset to bitfields (since we dont have a union here which is the normal way of doing things mixing int/bitfield operations)
//
var(ProjectorFlags)	bool    bProjFlag_Shadow;       // Pawn Shadows
var(ProjectorFlags) bool    bProjFlag_VehicleShadow;// Vehicle Shadows
var(ProjectorFlags) bool    bProjFlag_LevelShadow;  // Level Designer Projector
var(ProjectorFlags) bool    bProjFlag_Blood;        // Blood 
var(ProjectorFlags) bool    bProjFlag_Bullet;       // Small arms fire
var(ProjectorFlags) bool    bProjFlag_Blast;        // Grenades, Tank Shells, Panzerfust, Bazooka
var(ProjectorFlags)	bool    bProjFlag_SAVIcon;      // Situational Awareness View icons
var(ProjectorFlags) bool    bProjFlag_ObjectiveIcon;// Possible SAV Objective Icons
var(ProjectorFlags) bool    bProjFlag_CommandRing;  // Possible Command Ring Icons
var                 bool    bProjFlag_Unused_9;     // UNUSED
var                 bool    bProjFlag_Unused10;     // UNUSED
var                 bool    bProjFlag_Unused11;     // UNUSED
var                 bool    bProjFlag_Unused12;     // UNUSED
var                 bool    bProjFlag_Unused13;     // UNUSED
var                 bool    bProjFlag_Unused14;     // UNUSED
var                 bool    bProjFlag_Unused15;     // UNUSED
var                 bool    bProjFlag_Unused16;     // UNUSED
var                 bool    bProjFlag_Unused17;     // UNUSED
var                 bool    bProjFlag_Unused18;     // UNUSED
var                 bool    bProjFlag_Unused19;     // UNUSED
var                 bool    bProjFlag_Unused20;     // UNUSED
var                 bool    bProjFlag_Unused21;     // UNUSED
var                 bool    bProjFlag_Unused22;     // UNUSED
var                 bool    bProjFlag_Unused23;     // UNUSED
var                 bool    bProjFlag_Unused24;     // UNUSED
var                 bool    bProjFlag_Unused25;     // UNUSED
var                 bool    bProjFlag_Unused26;     // UNUSED
var                 bool    bProjFlag_Unused27;     // UNUSED
var                 bool    bProjFlag_Unused28;     // UNUSED
var                 bool    bProjFlag_Unused29;     // UNUSED
var                 bool    bProjFlag_Unused30;     // UNUSED
var                 bool    bProjFlag_Unused31;     // UNUSED
//
// ZONER: HACK: SEE ABOVE COMMENTS
////


//-----------------------------------------------------------------------------
// natives.

// Execute a console command in	the	context	of the current level and game engine.
native function	string ConsoleCommand( string Command );
native function IncRenderRevision();

// GBX:PAD:	Adding in support for extended attachments created by Robert Morgan.
simulated native function ExtendedAttachmentNamedGroup(	Actor anActor, String strGroupName );
simulated native function Mesh GetExtendedAttachment( Name nmSocketName, Name nmPartName );
simulated native function ExtendedAttachment( Actor	anActor, Name nmSocketName,	Name nmPartName	);
simulated native function ExtendedDetachment( Actor	anActor	);

// GBX:PAD:	This function allows one to	define the root	of a branch	in the skeleton	of a skeletal mesh where
// calculations	will not be	performed on that branch (basically	it will	save a few CPU cycles and just use the reference
// pose).
simulated native function SetSkeletalBranchExclusion( name nmBranchRoot	);
simulated native function UnsetSkeletalBranchExclusion(	name nmBranchRoot );

//-----------------------------------------------------------------------------
// Network replication.

replication
{
	// Location
	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& bReplicateMovement
					&& (((RemoteRole ==	ROLE_AutonomousProxy) && bNetInitial)
						|| ((RemoteRole	== ROLE_SimulatedProxy)	&& (bNetInitial	|| bUpdateSimulatedPosition) &&	((Base == None)	|| Base.bWorldGeometry))
						|| ((RemoteRole	== ROLE_DumbProxy) && ((Base ==	None) || Base.bWorldGeometry)))	)
		Location;

	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& bReplicateMovement
					&& ((DrawType == DT_Mesh) || (DrawType == DT_StaticMesh))
					&& (((RemoteRole ==	ROLE_AutonomousProxy) && bNetInitial)
						|| ((RemoteRole	== ROLE_SimulatedProxy)	&& (bNetInitial	|| bUpdateSimulatedPosition) &&	((Base == None)	|| Base.bWorldGeometry))
						|| ((RemoteRole	== ROLE_DumbProxy) && ((Base ==	None) || Base.bWorldGeometry)))	)
		Rotation;

	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& bReplicateMovement
					&& RemoteRole<=ROLE_SimulatedProxy )
		Base,bOnlyDrawIfAttached;

	unreliable if( (!bSkipActorPropertyReplication || bNetInitial) && bReplicateMovement
					&& RemoteRole<=ROLE_SimulatedProxy && (Base	!= None) &&	!Base.bWorldGeometry)
		RelativeRotation, RelativeLocation,	AttachmentBone;

	// Physics
	unreliable if( (!bSkipActorPropertyReplication || bNetInitial) && bReplicateMovement
					&& (((RemoteRole ==	ROLE_SimulatedProxy) &&	(bNetInitial ||	bUpdateSimulatedPosition))
						|| ((RemoteRole	== ROLE_DumbProxy) && (Physics == PHYS_Falling))) )
		Velocity;

	unreliable if( (!bSkipActorPropertyReplication || bNetInitial) && bReplicateMovement
					&& (((RemoteRole ==	ROLE_SimulatedProxy) &&	bNetInitial)
						|| (RemoteRole == ROLE_DumbProxy)) )
		Physics;

	unreliable if( (!bSkipActorPropertyReplication || bNetInitial) && bReplicateMovement
					&& (RemoteRole <= ROLE_SimulatedProxy) && (Physics == PHYS_Rotating) )
		bFixedRotationDir, bRotateToDesired, RotationRate, DesiredRotation;

	// Ambient sound.
	unreliable if( (!bSkipActorPropertyReplication || bNetInitial) && (Role==ROLE_Authority) &&	(!bNetOwner	|| !bClientAnim) )
		AmbientSound;

	unreliable if( (!bSkipActorPropertyReplication || bNetInitial) && (Role==ROLE_Authority) &&	(!bNetOwner	|| !bClientAnim)
					&& (AmbientSound!=None)	)
		SoundRadius, SoundVolume, SoundPitch;

	// Animation.
	unreliable if( (!bSkipActorPropertyReplication || bNetInitial)
				&& (Role==ROLE_Authority) && (DrawType==DT_Mesh) &&	bReplicateAnimations )
		SimAnim;

	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& (Role==ROLE_Authority) )
		bHidden, bOwnerNoSee, bHardAttach;

	// Properties changed using	accessor functions (Owner, rendering, and collision)
	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& (Role==ROLE_Authority) && bNetDirty )
		Owner, DrawScale, DrawType,	bCollideActors,bCollideWorld,bOnlyOwnerSee,Texture,Style, RepSkin;

	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& (Role==ROLE_Authority) && bNetDirty
					&& (bCollideActors || bCollideWorld) )
		bProjTarget, bBlockActors, bBlockPlayers, CollisionRadius, CollisionHeight;

	// Properties changed only when	spawning or	in script (relationships, rendering, lighting)
	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& (Role==ROLE_Authority) )
		Role,RemoteRole,bNetOwner,LightType,bTearOff;

	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& (Role==ROLE_Authority)
					&& bNetDirty &&	bNetOwner )
		Inventory;

	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& (Role==ROLE_Authority)
					&& bNetDirty &&	bReplicateInstigator )
		Instigator;

	// Infrequently	changed	mesh properties
	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& (Role==ROLE_Authority)
					&& bNetDirty &&	(DrawType == DT_Mesh) )
		AmbientGlow,bUnlit,PrePivot;

	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& (Role==ROLE_Authority)
					&& bNetDirty &&	!bNoRepMesh	&& (DrawType ==	DT_Mesh) )
		Mesh;

	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& (Role==ROLE_Authority)
				&& bNetDirty &&	(DrawType == DT_StaticMesh)	)
		StaticMesh;

	// Infrequently	changed	lighting properties.
	unreliable if (	(!bSkipActorPropertyReplication	|| bNetInitial)	&& (Role==ROLE_Authority)
					&& bNetDirty &&	(LightType != LT_None) )
		LightEffect, LightBrightness, LightHue,	LightSaturation,
		LightRadius, LightPeriod, LightPhase, bSpecialLit;

	// replicated functions
	unreliable if( bDemoRecording )
		DemoPlaySound;

	reliable if ( bNetDirty && Role==ROLE_Authority )
		bInterpolating;
}

//=============================================================================
// Actor error handling.

// Handle an error and kill	this one actor.
native(233)	final function Error( coerce string	S );

//=============================================================================
// General functions.

// Latent functions.
native(256)	final latent function Sleep( float Seconds );

// Collision.
native(262)	final function SetCollision( optional bool NewColActors, optional bool NewBlockActors, optional	bool NewBlockPlayers );
native(283)	final function bool	SetCollisionSize( float	NewRadius, float NewHeight );
native final function SetDrawScale(float NewScale);
native final function SetDrawScale3D(vector	NewScale3D);
native final function SetStaticMesh(StaticMesh NewStaticMesh);
native final function SetDrawType(EDrawType	NewDrawType);

// Movement.
native(266)	final function bool	Move( vector Delta );
native(267)	final function bool	SetLocation( vector	NewLocation	);
native(299)	final function bool	SetRotation( rotator NewRotation );

// SetRelativeRotation() sets the rotation relative	to the actor's base
native final function bool SetRelativeRotation(	rotator	NewRotation	);
native final function bool SetRelativeLocation(	vector NewLocation );

native(3969) final function	bool MoveSmooth( vector	Delta );
native(3971) final function	AutonomousPhysics(float	DeltaSeconds);

// Relations.
native(298)	final function SetBase(	actor NewBase, optional	vector NewFloor	);
native(272)	final function SetOwner( actor NewOwner	);

//=============================================================================
// Animation.

native final function string GetMeshName();

// Animation functions.
native(259)	final function PlayAnim( name Sequence,	optional float Rate, optional float	TweenTime, optional	int	Channel, optional bool bRootMotionBlend, optional byte bTeleportRootType );
native(260)	final function LoopAnim( name Sequence,	optional float Rate, optional float	TweenTime, optional	int	Channel, optional bool bRootMotionBlend, optional byte bTeleportRootType );
native(294)	final function TweenAnim( name Sequence, float Time, optional int Channel, optional	bool bRootMotionBlend, optional	byte bTeleportRootType );
native(282)	final function bool	IsAnimating(optional int Channel);
native(261)	final latent function FinishAnim(optional int Channel);
native(263)	final function bool	HasAnim( name Sequence );
native final function StopAnimating( optional bool ClearAllButBase );
native final function FreezeAnimAt(	float Time,	optional int Channel);
native final function SetAnimFrame(	float Time,	optional int Channel, optional int UnitFlag	);
native final function GetNextAnimName( name	Sequence, out name NextSequence	);	// GBX:jlb - add for gbxAnimationCycler
native final function PauseAnim();	// pause the currently playing animation
native final function ResumeAnim();	 //	resume the currently paused	animation

native final function bool IsTweening(int Channel);

// Animation notifications.
event AnimEnd( int Channel );
native final function EnableChannelNotify (	int	Channel, int Switch	);
native final function int GetNotifyChannel();

// Skeletal	animation.
simulated native final function	bool LinkSkelAnim( MeshAnimation Anim, optional	mesh NewMesh );
simulated native final function	Object GetSkelAnimByName( string szAnimName	);
simulated native final function	UnlinkSkelAnim(	MeshAnimation Anim,	bool bUnlinkDefault	);
simulated native final function	Object UnlinkSkelAnimByName( string	szAnimName,	bool bUnlinkDefault	);
simulated native final function	DumpSkelAnim();
simulated native final function	DestroySkelAnimByIndex(	int	nAnimIdx );
simulated native final function	DestroySkelAnimByName( string szAnimName );
simulated native final function	float AnimLength( name Sequence	);
simulated native final function	LinkMesh( mesh NewMesh,	optional bool bKeepAnim	);
native final function BoneRefresh();

native final function AnimBlendParams( int Stage, optional float BlendAlpha, optional float	InTime,	optional float OutTime,	optional name BoneName,	optional bool bGlobalPose);
native final function AnimBlendToAlpha(	int	Stage, float TargetAlpha, float	TimeInterval );

// GEARBOX:	SJP
native final function coords  GetTagCoords(	name TagName );

native final function bool    BoneTagExists( name BoneName );
native final function coords  GetBoneCoords(   name	BoneName );
native final function rotator GetBoneRotation( name	BoneName, optional int Space );

native final function vector  GetRootLocation();
native final function rotator GetRootRotation();
native final function vector  GetRootLocationDelta();
native final function rotator GetRootRotationDelta();

native final function bool	AttachToBone( actor	Attachment,	name BoneName );
native final function bool	DetachFromBone(	actor Attachment );

native final function LockRootMotion( int Lock );
native final function SetBoneScale(	int	Slot, optional vector BoneScale, optional name BoneName	);

native final function SetBoneDirection(	name BoneName, rotator BoneTurn, optional vector BoneTrans,	optional float Alpha, optional int Space );
native final function SetBoneLocation( name	BoneName, optional vector BoneTrans, optional float	Alpha );
native final function SetBoneRotation( name	BoneName, optional rotator BoneTurn, optional int Space, optional float	Alpha );
native final function GetAnimParams( int Channel, out name OutSeqName, out float OutAnimFrame, out float OutAnimRate );
native final function bool AnimIsInGroup( int Channel, name	GroupName );

//=========================================================================
// Rendering.

native final function plane	GetRenderBoundingSphere();
native final function DrawDebugLine( vector	LineStart, vector LineEnd, byte	R, byte	G, byte	B);	// SLOW! Use for debugging only!

//=========================================================================
// Physics.

native final function DebugClock();
native final function DebugUnclock();

// Physics control.
native(301)	final latent function FinishInterpolation();
native(3970) final function	SetPhysics(	EPhysics newPhysics	);

native final function OnlyAffectPawns(bool B);

// ifdef WITH_KARMA

// NB. These take affect until you quit the game! Make sure you reset them to defaults when leaving mod etc.
native final function KGetSimParams(out KSimParams SimParams);
native final function KSetSimParams(KSimParams SimParams);

native final function quat KGetRBQuaternion();

native final function KGetRigidBodyState(out KRigidBodyState RBstate);
native final function KDrawRigidBodyState(KRigidBodyState RBState, bool	AltColour);	// SLOW! Use for debugging only!
native final function vector KRBVecToVector(KRBVec RBvec);
native final function KRBVec KRBVecFromVector(vector v);

native final function KSetMass(	float mass );
native final function float	KGetMass();

// Set inertia tensor assuming a mass of 1.	Scaled by mass internally to calculate actual inertia tensor.
native final function KSetInertiaTensor( vector	it1, vector	it2	);
native final function KGetInertiaTensor( out vector	it1, out vector	it2	);

native final function KSetDampingProps(	float lindamp, float angdamp );
native final function KGetDampingProps(	out	float lindamp, out float angdamp );

native final function KSetFriction(	float friction );
native final function float	KGetFriction();

native final function KSetRestitution( float rest );
native final function float	KGetRestitution();

native final function KSetCOMOffset( vector	offset );
native final function KGetCOMOffset( out vector	offset );
native final function KGetCOMPosition( out vector pos ); //	get	actual position	of actors COM in world space

native final function KSetImpactThreshold( float thresh	);
native final function float	KGetImpactThreshold();

native final function KWake();
native final function bool KIsAwake();
native final function KAddImpulse( vector Impulse, vector Position, optional name BoneName ); // A position of (0,0,0) applies impulse at COM (ie no angular component)
native final function KAddAngularImpulse( vector AngImpulse );

native final function KSetStayUpright( bool	stayUpright, bool allowRotate );
native final function KSetStayUprightParams( float stiffness, float	damping	);

native final function KSetBlockKarma( bool newBlock	);

native final function KSetActorGravScale( float	ActorGravScale );
native final function float	KGetActorGravScale();

// Disable/Enable Karma	contact	generation between this	actor, and another actor.
// Collision is	on by default.
native final function KDisableCollision( actor Other );
native final function KEnableCollision(	actor Other	);

// Ragdoll-specific	functions
native final function KSetSkelVel( vector Velocity,	optional vector	AngVelocity, optional bool AddToCurrent	);
native final function float	KGetSkelMass();
native final function KFreezeRagdoll();
native final function KScaleJointLimits(float scale, float stiffness);

// You MUST	turn collision off (KSetBlockKarma)	before using bone lifters!
native final function KAddBoneLifter( name BoneName, InterpCurve LiftVel, float	LateralFriction, InterpCurve Softness );
native final function KRemoveLifterFromBone( name BoneName );
native final function KRemoveAllBoneLifters();

// Used	for	only allowing a	fixed maximum number of	ragdolls in	action.
native final function KMakeRagdollAvailable();
native final function bool KIsRagdollAvailable();

// event called	when Karmic	actor hits with	impact velocity	over KImpactThreshold
event KImpact(actor	other, vector pos, vector impactVel, vector	impactNorm);

// event called	when karma actor's velocity	drops below	KVelDropBelowThreshold;
event KVelDropBelow();

// event called	when a ragdoll convulses (see KarmaParamsSkel)
event KSkelConvulse();

// event called	just before	sim	to allow user to
// NOTE: you should	ONLY put numbers into Force	and	Torque during this event!!!!
event KApplyForce(out vector Force,	out	vector Torque);

// This	is called from inside C++ physKarma	at the appropriate time	to update state	of Karma rigid body.
// If you return true, newState	will be	set	into the rigid body. Return	false and it will do nothing.
event bool KUpdateState(out	KRigidBodyState	newState);

// endif

native final function string GetLanguage();

// Timing
native final function Clock(out	float time);
native final function UnClock(out float	time);

native final function Perf_Begin(string	PerfMessage);
native final function Perf_End();
native final function Perf_End_us();
native final function Perf_Start();
native final function float Perf_Stop();  // returns the time in ms since Perf_Start() was called

//=========================================================================
// Music

native final function int PlayMusic( string	Song, float	FadeInTime, optional out float duration, optional bool bLooping );
native final function StopMusic( int SongHandle, float FadeOutTime );
native final function StopAllMusic(	float FadeOutTime );


//=========================================================================
// Engine notification functions.

//
// Major notifications.
//
simulated event Destroyed()
{
	local int i;

	if ( Level.NetMode != NM_Client )
	{
		// see if this Actor that we are about to destroy is in the Level.MoveTowardArray...
		for (i=0; i < Level.MoveTowardArray.Length; i++)
		{
			if (Level.MoveTowardArray[i].MyViewFocus == self)
				Level.MoveTowardArray[i].MyViewFocus = None;  // don't reference destroyed actors
		}
	}
}
event GainedChild( Actor Other );
event LostChild( Actor Other );
simulated event	Tick( float	DeltaTime );
simulated event	PostNetReceive();

//
// Triggers.
//
event Trigger( Actor Other,	Pawn EventInstigator );
event UnTrigger( Actor Other, Pawn EventInstigator );
event BeginEvent();
event EndEvent();

//
// Physics & world interaction.
//
event Timer();
event HitWall( vector HitLocation, vector HitNormal, actor HitWall );
event Falling();
event Landed( vector HitLocation, vector HitNormal );
event ZoneChange( ZoneInfo NewZone );
event PhysicsVolumeChange( PhysicsVolume NewVolume );
event Touch( Actor Other );
event PostTouch( Actor Other );	// called for PendingTouch actor after physics completes
event UnTouch( Actor Other );
event Bump(	Actor Other	);
event BaseChange();
event Attach( Actor	Other );
event Detach( Actor	Other );
event Actor	SpecialHandling(Pawn Other);
event bool EncroachingOn( actor	Other );
event EncroachedBy(	actor Other	);
event RanInto( Actor Other );	// called for encroaching actors which successfully	moved the other	actor out of the way
event FinishedInterpolation()
{
	bInterpolating = false;
}
// << GEARBOX/jmw:add -	FEATURE: Trace Listeners
event TraceTouch( Actor	Other, vector TouchLocation, vector	TouchNormal, vector	End, vector	Start, vector Extent, int TraceFlags );
// GEARBOX >>

event EndedRotation();			// called when rotation	completes
event bool UsedBy( Pawn	user )	// called if this Actor	was	touching a Pawn	who	pressed	Use
{
	return false;
}

simulated event	FellOutOfWorld(eKillZType KillType)
{
	SetPhysics(PHYS_None);
	Destroy();
}

//
// Damage and kills.
//
event KilledBy(	Pawn EventInstigator );
event TakeDamage( int Damage, Pawn EventInstigator,	vector HitLocation,	vector Momentum, class<DamageType> DamageType, optional	name HitBoxName);

//
// Trace a line	and	see	what it	collides with first.
// Takes this actor's collision	properties into	account.
// Returns first hit actor,	Level if hit level,	or None	if hit nothing.
//
native(277)	final function Actor Trace
(
	out	vector		HitLocation,
	out	vector		HitNormal,
	vector			TraceEnd,
	optional vector	TraceStart,
	optional bool	bTraceActors,
	optional vector	Extent,
	optional out material Material,
	optional bool	bTraceCollisionBoxes,
	optional bool	bNotifyListeners,		// GEARBOX/jmw:add - FEATURE: Trace	Listeners
	optional out name HitBoxName,
	optional actor	TraceActor,
	optional bool	bVisBlockingTest
);

// returns true	if did not hit world geometry
native(548)	final function bool	FastTrace
(
	vector			TraceEnd,
	optional vector	TraceStart,
	optional bool	bVisBlockingTest
);

// Line check just against this actor.
// Returns true if did not hit this actor.
native final function bool TraceThisActor
(
 out vector      HitLocation,
 out vector      HitNormal,
 vector          TraceEnd,
 vector          TraceStart,
 optional vector Extent
);

native final function bool TraceHitBackDrop(vector TraceEnd, vector TraceStart);  // did this trace hit a PF_FakeBackdrop surface?


//
// Spawn an	actor. Returns an actor	of the specified class,	not
// of class	Actor (this	is hardcoded in	the	compiler). Returns None
// if the actor	could not be spawned (either the actor wouldn't	fit	in
// the specified location, or the actor	list is	full).
// Defaults	to spawning	at the spawner's location.
//
native(278)	final function actor Spawn
(
	class<actor>	  SpawnClass,
	optional actor	  SpawnOwner,
	optional name	  SpawnTag,
	optional vector	  SpawnLocation,
	optional rotator  SpawnRotation
);

//
// Respawn an actor. Returns an	actor of the specified class, not
// of class	Actor (this	is hardcoded in	the	compiler). Returns None
// if the actor	could not be spawned (either the actor wouldn't	fit	in
// the specified location, or the actor	list is	full).
// Defaults	to spawning	at the spawner's location.
//
native(666)	final function actor Respawn
(
	actor			  SpawnActor,
	optional actor	  SpawnOwner,
	optional name	  SpawnTag,
	optional vector	  SpawnLocation,
	optional rotator  SpawnRotation
);

//
// Destroy this	actor. Returns true	if destroyed, false	if indestructable.
// Destruction is latent. It occurs	at the end of the tick.
//
native(279)	final function bool	Destroy();

// Networking -	called on client when actor	is torn	off	(bTearOff==true)
event TornOff();

//=============================================================================
// Timing.

// Causes Timer() events every NewTimerRate	seconds.
native(280)	final function SetTimer( float NewTimerRate, bool bLoop	);

//=============================================================================
// Sound functions.

// GEARBOX:	PSV: 4/6/2004 Added	to support Cues	
native function	Cue	LoadSound( String soundName	);

/* Play	a sound	effect.
*/
native(264)	final function int PlaySound  // modified to return	Sound ID that can be used to stop this sound
(
	sound				Sound,
	optional ESoundSlot	Slot,
	optional float		Volume,
	optional bool		bNoOverride,
	optional float		Radius,
	optional float		Pitch,
	optional bool		Attenuate,
	optional bool		bLipSync,
	optional name		BoneForLocation
);

/* Play	a sound	effect.
*/
native final function int PlaySoundCue	// modified	to return Sound	ID that	can	be used	to stop	this sound
(
	Cue					SoundCue,
	optional ESoundSlot	Slot,
	optional float		Volume,
	optional bool		bNoOverride,
	optional float		Radius,
	optional float		Pitch,
	optional bool		Attenuate,
	optional bool		bLipSync,
	optional name		BoneForLocation
);

native final function StopSound(int	SoundID, optional float	fadeOutDuration);  // added	to stop	sounds using Sound ID returned by PlaySound
native final function StopAllSounds(optional float fadeOutDuration);
native final function PauseAllSounds(optional bool IncludeAmbients,	optional bool IncludeMusic, optional bool Ingame);
native final function UnpauseAllSounds(optional bool Ingame);
native final function StopCurrentStereoAmbientSound();

native final function EnableSoundCategory( int category, bool bEnable, float fadeTime );	// Function to enable sounds of a certain type from playing

/* Control cinematic playback
*/
native final function SetCinematicFadeInTime( FLOAT	fadeInTime );
native final function SetCinematicFadeOutTime( FLOAT fadeOutTime );
native final function SetSoundGainDuringCinematic( FLOAT gain );

/* play	a sound	effect,	but	don't propagate	to a remote	owner
 (he is	playing	the	sound clientside)
 */
native simulated final function	int	PlayOwnedSound	// modified	to return Sound	ID that	can	be used	to stop	this sound
(
	sound				Sound,
	optional ESoundSlot	Slot,
	optional float		Volume,
	optional bool		bNoOverride,
	optional float		Radius,
	optional float		Pitch,
	optional bool		Attenuate,
	optional bool		bLipSync,
	optional name		BoneForLocation
);

native simulated final function	int	PlayOwnedSoundCue  // modified to return Sound ID that can be used to stop this	sound
(
	Cue					SoundCue,
	optional ESoundSlot	Slot,
	optional float		Volume,
	optional bool		bNoOverride,
	optional float		Radius,
	optional float		Pitch,
	optional bool		Attenuate,
	optional bool		bLipSync,
	optional name		BoneForLocation
);

native simulated final function int PlayLocalSoundCue  
(
	Cue					SoundCue,
	optional ESoundSlot Slot,
	optional bool		Attenuate
);

native simulated final function int PlayLocalSound
(
	sound				Sound,
	optional ESoundSlot Slot,
	optional bool		Attenuate
);

native simulated final function int PlayRemoteSoundCue  
(
	Cue					SoundCue,
	optional ESoundSlot Slot,
	optional bool		Attenuate,
	optional bool		bLipSync,
	optional name		BoneForLocation
);

native simulated final function int PlayRemoteSound
(
	Sound				Sound,
	optional ESoundSlot Slot,
	optional bool		Attenuate,
	optional bool		bLipSync,
	optional name		BoneForLocation
);

native simulated event DemoPlaySound
(
	sound				Sound,
	optional ESoundSlot	Slot,
	optional float		Volume,
	optional bool		bNoOverride,
	optional float		Radius,
	optional float		Pitch,
	optional bool		Attenuate,
	optional bool		bLipSync,
	optional int		SoundHandle,
	optional name		BoneForLocation
);

native simulated final function	bool IsSplitscreen();

/* Get a sound duration.
*/
native final function float	GetSoundDuration( sound	Sound );

/* Get a music clip duration.
*/
native final function float	GetMusicDuration( String Song, INT SongHandle );

/* Set an I3DL2	sound effect.
*/
native final function SetScriptedAudioEffect
(
	string					EffectClassName,
	optional float			EffectDurationSeconds,
	optional float			EffectFadeInSeconds,
	optional float			EffectFadeOutSeconds
);

/* Clear an	I3DL2 sound	effect.
*/
native final function ClearScriptedAudioEffect();

native final function Sound GetCueVariationFromSound( Sound SoundObject );

//=============================================================================
// Force Feedback.
// jdf ---
native(566)	final function PlayFeedbackEffect( String EffectName );
native(567)	final function StopFeedbackEffect( optional	String EffectName ); //	Pass no	parameter or ""	to stop	all
native(568)	final function bool	ForceFeedbackSupported();
// --- jdf

//=============================================================================
// AI functions.

/* Inform other	creatures that you've made a noise
 they might	hear (they are sent	a HearNoise	message)
 Senders of	MakeNoise should have an instigator	if they	are	not	pawns.
*/
native(512)	final function MakeNoise( float	Loudness );

/* PlayerCanSeeMe returns true if any player (server) or the local player (standalone
or client) has a line of sight to actor's location.
*/
native(532)	final function bool	PlayerCanSeeMe();

native final function vector SuggestFallVelocity(vector	Destination, vector	Start, float MaxZ, float MaxXYSpeed);

native final function ActorLite	GetNearestNavpoint(	vector Loc,	optional float radius, optional	bool bIgnoreZ, optional	bool bEnsureVisible, optional bool bOnlyClaimableNavpoints,	optional bool bOnlyUnclaimedNavpoints, optional	Pawn SomePawn );

//=============================================================================
// Regular engine functions.

// Teleportation.
event bool PreTeleport(	Teleporter InTeleporter	);
event PostTeleport(	Teleporter OutTeleporter );

// Level state.
event BeginPlay();

// rss: used for adding new packages to ServerPackages (only call between GameInfo::InitGame and GameInfo::SetInitialState
native final function AddToPackageMap(optional string PackageName);

//========================================================================
// Disk	access.

// Find	files.
native(539)	final function string GetMapName( string NameEnding, string	MapName, int Dir );
native(545)	final function GetNextSkin(	string Prefix, string CurrentSkin, int Dir,	out	string SkinName, out string	SkinDesc );
native(547)	final function string GetURLMap();
native final function string GetNextInt( string	ClassName, int Num );
native final function GetNextIntDesc( string ClassName,	int	Num, out string	Entry, out string Description );
native final function bool GetCacheEntry( int Num, out string GUID,	out	string Filename	);
native final function bool MoveCacheEntry( string GUID,	optional string	NewFilename	);

//=============================================================================
// Iterator	functions.

// Iterator	functions for dealing with sets	of actors.

/* AllActors() - avoid using AllActors() too often as it iterates through the whole	actor list and is therefore	slow
*/
native(304)	final iterator function	AllActors	  (	class<actor> BaseClass,	out	actor Actor, optional name MatchTag	);

/* DynamicActors() only	iterates through the non-static	actors on the list (still relatively slow, bu
 much better than AllActors).  This	should be used in most cases and replaces AllActors	in most	of
 Epic's	game code.
*/
native(313)	final iterator function	DynamicActors	  (	class<actor> BaseClass,	out	actor Actor, optional name MatchTag	);

/* ChildActors() returns all actors	owned by this actor.  Slow like	AllActors()
*/
native(305)	final iterator function	ChildActors	  (	class<actor> BaseClass,	out	actor Actor	);

/* BasedActors() returns all actors	based on the current actor (slow, like AllActors)
*/
native(306)	final iterator function	BasedActors	  (	class<actor> BaseClass,	out	actor Actor	);

/* TouchingActors()	returns	all	actors touching	the	current	actor (fast)
*/
native(307)	final iterator function	TouchingActors(	class<actor> BaseClass,	out	actor Actor	);

/* TraceActors() return	all	actors along a traced line.	 Reasonably	fast (like any trace)
*/
native(309)	final iterator function	TraceActors	  (	class<actor> BaseClass,	out	actor Actor, out vector	HitLoc,	out	vector HitNorm,	vector End,	optional vector	Start, optional	vector Extent );

/* RadiusActors() returns all actors within	a give radius.	Slow like AllActors().	Use	CollidingActors() or VisibleCollidingActors() instead if desired actor types are visible
(not bHidden) and in the collision hash	(bCollideActors	is true)
*/
native(310)	final iterator function	RadiusActors  (	class<actor> BaseClass,	out	actor Actor, float Radius, optional	vector Loc );

/* VisibleActors() returns all visible actors within a radius.	Slow like AllActors().	Use	VisibleCollidingActors() instead if	desired	actor types	are
in the collision hash (bCollideActors is true)
*/
native(311)	final iterator function	VisibleActors (	class<actor> BaseClass,	out	actor Actor, optional float	Radius,	optional vector	Loc	);

/* VisibleCollidingActors()	returns	visible	(not bHidden) colliding	(bCollideActors==true) actors within a certain radius.
Much faster	than AllActors() since it uses the collision hash
*/
native(312)	final iterator function	VisibleCollidingActors ( class<actor> BaseClass, out actor Actor, float	Radius,	optional vector	Loc, optional bool bIgnoreHidden );

/* CollidingActors() returns colliding (bCollideActors==true) actors within	a certain radius.
Much faster	than AllActors() for reasonably	small radii	since it uses the collision	hash
*/
native(321)	final iterator function	CollidingActors	( class<actor> BaseClass, out actor	Actor, float Radius, optional vector Loc );

//=============================================================================
// Color functions
native(549)	static final operator(20) color	-	  (	color A, color B );
native(550)	static final operator(16) color	*	  (	float A, color B );
native(551)	static final operator(20) color	+	  (	color A, color B );
native(552)	static final operator(16) color	*	  (	color A, float B );
//=============================================================================
// Scripted	Actor functions.

native final function float LuminosityFromColor( color InColor );

native final function class<Actor> FindClassFromString( string ClassString );

/* RenderOverlays()
called by player's hud to request drawing of actor specific	overlays onto canvas
*/
function RenderOverlays(Canvas Canvas);

//
// Called immediately before gameplay begins.
//
event PreBeginPlay()
{
	// Handle autodestruction if desired.
	if(	!bGameRelevant && (Level.NetMode !=	NM_Client) && !Level.Game.BaseMutator.CheckRelevance(Self) )
		Destroy();
}

//
// Broadcast a localized message to	all	players.
// Most	message	deal with 0	to 2 related PRIs.
// The LocalMessage	class defines how the PRI's	and	optional actor are used.
//
event BroadcastLocalizedMessage( class<LocalMessage> MessageClass, optional	int	Switch,	optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo	RelatedPRI_2, optional Object OptionalObject )
{
	Level.Game.BroadcastLocalized( self, MessageClass, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject );
}


//
// Broadcast an objective update to all players.
// Most	message	deal with 0	to 2 related PRIs.
// The LocalMessage	class defines how the PRI's	and	optional actor are used.
//
event BroadcastObjectiveUpdate( class<Info> Objective, Name szObjectiveTag, EObjectiveComplete nStatus, int nObjectiveIdx, bool bDisplayMessage, float flLifeTime, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo	RelatedPRI_2 )
{
	Level.Game.BroadcastObjective( self, Objective, szObjectiveTag, nStatus, nObjectiveIdx, bDisplayMessage, flLifeTime, RelatedPRI_1, RelatedPRI_2 );
}


// << GEARBOX/jmw:add -	FEATURE: Messaging System
//-----------------------------------------------------------------------------
// Gearbox Messaging system

event PostGBXMessage( gbxMessage	msg	)
{
	// Posted messages are queued by the message manager and will be distributed at	the	next
	// distribution	phase.

	if (Level.MessageManager ==	None)
		return;
	msg.Sender = self;
	msg.TimeSent = Level.TimeSeconds;
	Level.MessageManager.PostMessage( msg );
}

function SendGBXMessage( gbxMessage	msg	)
{
	// Sent	messages are sent by the message manager to	their recipients immediately.
	// No duplication checking is performed	for	sent messages.

	msg.Sender = self;
	msg.TimeSent = Level.TimeSeconds;
	Level.MessageManager.SendMessage( msg );
}

// True	== Message has been	stored away	for	later use; caller should not delete	it after calling this function.
// False ==	Message	has	*not* been stored away;	caller may delete msg if necessary after calling this function.
function bool ReceiveGBXMessage( gbxMessage	msg	)
{
	// Override	me.
	return false;
}

// GEARBOX >>


// << GEARBOX/sjp:add
// Overridable functions to	interface bone/tag native functions
simulated function Coords GetAttachmentTagWorldCoords( Name	TagName	)
{
	return GetTagCoords( TagName );
}

function Coords	GetBoneTagWorldCoords( Name	TagName	)
{
	return GetBoneCoords( TagName );
}
// GEARBOX >>

// Called immediately after	gameplay begins.
//
event PostBeginPlay();

event PreSaveGame();
event PostSaveGame();
event PreLoadGame();
event PostLoadGame();

// GBX:PAD:	Called at the same time	as PostBeginPlay, but only for actors that are being reused
event PostRespawnPlay();

// Called after	PostBeginPlay.
//
simulated event	SetInitialState()
{
	bScriptInitialized = true;
	if(	InitialState!='' )
		GotoState( InitialState	);
	else
		GotoState( 'Auto' );
}

event PostLinearize(); // sjs -- after lin //SDJ 12/28/2004: From UC.

// called after	PostBeginPlay.	On a net client, PostNetBeginPlay()	is spawned after replicated	variables have been	initialized	to
// their replicated	values
event PostNetBeginPlay();

simulated function UpdatePrecacheMaterials()
{
	local int i;

	for	( i=0; i<Skins.Length; i++ )
		Level.AddPrecacheMaterial(Skins[i]);
}

simulated function UpdatePrecacheStaticMeshes()
{
	if ( (DrawType == DT_StaticMesh) &&	!bStatic &&	!bNoDelete )
		Level.AddPrecacheStaticMesh(StaticMesh);
}

simulated function UpdatePrecacheMeshes()
{
	if ( (DrawType == DT_Mesh) && !bStatic && !bNoDelete )
		Level.AddPrecacheMesh(Mesh);
}

/* HurtRadius()
 Hurt locally authoritative	actors within the radius.
*/
simulated function HurtRadius( float DamageAmount, float DamageRadius, class<DamageType> DamageType, float Momentum, vector	HitLocation	)
{
	local actor	Victims;
	local float	damageScale, dist;
	local vector dir;
	local Vector HitLoc, HitNormal;
	local name HitBoxName;

	if(	bHurtEntry )
		return;

	bHurtEntry = true;
	foreach	VisibleCollidingActors(	class 'Actor', Victims,	DamageRadius, HitLocation )
	{
		if(	(Victims !=	self) && (Victims.Role == ROLE_Authority))
		{
			dir	= Victims.Location - HitLocation;
			dist = FMax(1,VSize(dir));
			dir	= dir/dist;
			damageScale	= 1	- FMax(0,(dist - Victims.CollisionRadius)/DamageRadius);

			Trace( HitLoc, HitNormal, Victims.Location,	HitLocation, true,,,true,, HitBoxName );

			Victims.TakeDamage
			(
				damageScale	* DamageAmount,
				Instigator,
				Victims.Location - 0.5 * (Victims.CollisionHeight +	Victims.CollisionRadius) * dir,
				(damageScale * Momentum	* dir),
				DamageType,
				HitBoxName
			);
		}
	}
	bHurtEntry = false;
}

// Called when carried onto	a new level, before	AcceptInventory.
//
event TravelPreAccept();

// Called when carried into	a new level, after AcceptInventory.
//
event TravelPostAccept();

// Called by PlayerController when this	actor becomes its ViewTarget.
//
function BecomeViewTarget();

// Returns the string representation of	the	name of	an object without the package
// prefixes.
//
function String	GetItemName( string	FullName )
{
	local int pos;

	pos	= InStr(FullName, ".");
	While (	pos	!= -1 )
	{
		FullName = Right(FullName, Len(FullName) - pos - 1);
		pos	= InStr(FullName, ".");
	}

	return FullName;
}

// Returns the human readable string representation	of an object.
//
simulated event String GetHumanReadableName()
{
	return GetItemName(string(class));
}

final function ReplaceText(out string Text,	string Replace,	string With)
{
	local int i;
	local string Input;

	Input =	Text;
	Text = "";
	i =	InStr(Input, Replace);
	while(i	!= -1)
	{
		Text = Text	$ Left(Input, i) $ With;
		Input =	Mid(Input, i + Len(Replace));
		i =	InStr(Input, Replace);
	}
	Text = Text	$ Input;
}

// Set the display properties of an	actor.	By setting them	through	this function, it allows
// the actor to	modify other components	(such as a Pawn's weapon) or to	adjust the result
// based on	other factors (such	as a Pawn's	other inventory	wanting	to affect the result)
function SetDisplayProperties(ERenderStyle NewStyle, Material NewTexture, bool bLighting )
{
	Style =	NewStyle;
	texture	= NewTexture;
	bUnlit = bLighting;
}

function SetDefaultDisplayProperties()
{
	Style =	Default.Style;
	texture	= Default.Texture;
	bUnlit = Default.bUnlit;
}

// Get localized message string	associated with	this actor
static function	string GetLocalString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1,
	optional PlayerReplicationInfo RelatedPRI_2
	)
{
	return "";
}

function MatchStarting(); // called	when gameplay actually starts
function SetGRI(GameReplicationInfo	GRI);

function String	GetDebugName()
{
	return GetItemName(string(self));
}

/* DisplayDebug()
list important actor variable on canvas.  HUD will call	DisplayDebug() on the current ViewTarget when
the	ShowDebug exec is used
*/
simulated NotInShip	function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	//local	string T;
	local float	XL;
	//local	int	i;
	//local	Actor A;
	//local	name anim;
	//local	float frame,rate;

	Canvas.Style = ERenderStyle.STY_Normal;
	Canvas.StrLen("TEST", XL, YL);

	// GBX:naj - added 9/18/03
	YL *= 0.7;

	/*
	YPos = YPos	+ YL;
	Canvas.SetPos(4,YPos);
	Canvas.SetDrawColor(255,0,0);
	T =	GetDebugName();
	if ( bDeleteMe )
		T =	T$"	DELETED	(bDeleteMe == true)";

	Canvas.DrawText(T, false, 0.9, 0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);
	Canvas.SetDrawColor(255,255,255);

	if ( Level.NetMode != NM_Standalone	)
	{
		// networking attributes
		T =	"ROLE ";
		Switch(Role)
		{
			case ROLE_None:	T=T$"None";	break;
			case ROLE_DumbProxy: T=T$"DumbProxy"; break;
			case ROLE_SimulatedProxy: T=T$"SimulatedProxy";	break;
			case ROLE_AutonomousProxy: T=T$"AutonomousProxy"; break;
			case ROLE_Authority: T=T$"Authority"; break;
		}
		T =	T$"	REMOTE ROLE	";
		Switch(RemoteRole)
		{
			case ROLE_None:	T=T$"None";	break;
			case ROLE_DumbProxy: T=T$"DumbProxy"; break;
			case ROLE_SimulatedProxy: T=T$"SimulatedProxy";	break;
			case ROLE_AutonomousProxy: T=T$"AutonomousProxy"; break;
			case ROLE_Authority: T=T$"Authority"; break;
		}
		if ( bTearOff )
			T =	T$"	Tear Off";
		Canvas.DrawText(T, false, 0.9, 0.9);
		YPos +=	YL;
		Canvas.SetPos(4,YPos);
	}
	T =	"Physics ";
	Switch(PHYSICS)
	{
		case PHYS_None:	T=T$"None";	break;
		case PHYS_Walking: T=T$"Walking"; break;
		case PHYS_Falling: T=T$"Falling"; break;
		case PHYS_Swimming:	T=T$"Swimming";	break;
		case PHYS_Flying: T=T$"Flying";	break;
		case PHYS_Rotating:	T=T$"Rotating";	break;
		case PHYS_Projectile: T=T$"Projectile";	break;
		case PHYS_Interpolating: T=T$"Interpolating"; break;
		case PHYS_MovingBrush: T=T$"MovingBrush"; break;
		case PHYS_Spider: T=T$"Spider";	break;
		case PHYS_Trailer: T=T$"Trailer"; break;
		case PHYS_Ladder: T=T$"Ladder";	break;
	}
	T =	T$"	in physicsvolume "$GetItemName(string(PhysicsVolume))$"	on base	"$GetItemName(string(Base));
	if ( bBounce )
		T =	T$"	- will bounce";
	Canvas.DrawText(T, false, 0.9, 0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);

	Canvas.DrawText("Location: "$Location$"	Rotation "$Rotation, false,	0.9, 0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("Velocity: "$Velocity$"	Speed "$VSize(Velocity), false,	0.9, 0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("Acceleration: "$Acceleration, false, 0.9, 0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);

	Canvas.DrawColor.B = 0;
	Canvas.DrawText("Collision Radius "$CollisionRadius$" Height "$CollisionHeight,	false, 0.9,	0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);

	Canvas.DrawText("Collides with Actors "$bCollideActors$", world	"$bCollideWorld$", proj. target	"$bProjTarget, false, 0.9, 0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("Blocks	Actors "$bBlockActors$", players "$bBlockPlayers, false, 0.9, 0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);

	T =	"Touching ";
	ForEach	TouchingActors(class'Actor', A)
		T =	T$GetItemName(string(A))$" ";
	if ( T == "Touching	")
		T =	"Touching nothing";
	Canvas.DrawText(T, false, 0.9, 0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);

	Canvas.DrawColor.R = 0;
	T =	"Rendered: ";
	Switch(Style)
	{
		case STY_None: T=T;	break;
		case STY_Normal: T=T$"Normal"; break;
		case STY_Masked: T=T$"Masked"; break;
		case STY_Translucent: T=T$"Translucent"; break;
		case STY_Modulated:	T=T$"Modulated"; break;
		case STY_Alpha:	T=T$"Alpha"; break;
	}

	Switch(DrawType)
	{
		case DT_None: T=T$"	None"; break;
		case DT_Sprite:	T=T$" Sprite ";	break;
		case DT_Mesh: T=T$"	Mesh ";	break;
		case DT_Brush: T=T$" Brush "; break;
		case DT_RopeSprite:	T=T$" RopeSprite ";	break;
		case DT_VerticalSprite:	T=T$" VerticalSprite ";	break;
		case DT_Terraform: T=T$" Terraform "; break;
		case DT_SpriteAnimOnce:	T=T$" SpriteAnimOnce ";	break;
		case DT_StaticMesh:	T=T$" StaticMesh ";	break;
	}

	if ( DrawType == DT_Mesh )
	{
		T =	T$GetItemName(string(Mesh));
		if ( Skins.length >	0 )
		{
			T =	T$"	skins: ";
			for	( i=0; i<Skins.length; i++ )
			{
				if ( skins[i] == None )
					break;
				else
					T =T$GetItemName(string(skins[i]))$", ";
			}
		}

		Canvas.DrawText(T, false, 0.9, 0.9);
		YPos +=	YL;
		Canvas.SetPos(4,YPos);

		// mesh	animation
		GetAnimParams(0,Anim,frame,rate);
		T =	"AnimSequence "$Anim$" Frame "$frame$" Rate	"$rate;
		if ( bAnimByOwner )
			T= T$" Anim	by Owner";
	}
	else if	( (DrawType	== DT_Sprite) || (DrawType == DT_SpriteAnimOnce) )
		T =	T$Texture;
	else if	( DrawType == DT_Brush )
		T =	T$Brush;

	Canvas.DrawText(T, false, 0.9, 0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);

	Canvas.DrawColor.B = 255;
	Canvas.DrawText("Tag: "$Tag$" Event: "$Event$" STATE: "$GetStateName(),	false, 0.9,	0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);

	Canvas.DrawText("Instigator	"$GetItemName(string(Instigator))$"	Owner "$GetItemName(string(Owner)),	false, 0.9,	0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);

	Canvas.DrawText("Timer:	"$TimerCounter$" LifeSpan "$LifeSpan$" AmbientSound	"$AmbientSound,	false, 0.9,	0.9);
	YPos +=	YL;
	Canvas.SetPos(4,YPos);
	*/
}

NotInShip function LogSelective( String	msg	)
{
	// do nothing by default
}

// NearSpot() returns true is spot is within collision cylinder
simulated final	function bool NearSpot(vector Spot)
{
	local vector Dir;

	Dir	= Location - Spot;

	if ( abs(Dir.Z)	> CollisionHeight )
		return false;

	Dir.Z =	0;
	return ( VSize(Dir)	<= CollisionRadius );
}

simulated final	function bool TouchingActor(Actor A)
{
	local vector Dir;

	Dir	= Location - A.Location;

	if ( abs(Dir.Z)	> CollisionHeight +	A.CollisionHeight )
		return false;

	Dir.Z =	0;
	return ( VSize(Dir)	<= CollisionRadius + A.CollisionRadius );
}

/* StartInterpolation()
when this function is called, the actor	will start moving along	an interpolation path
beginning at Dest
*/
simulated function StartInterpolation()
{
	GotoState('');
	SetCollision(True,false,false);
	bCollideWorld =	False;
	bInterpolating = true;
	SetPhysics(PHYS_None);
}

/* Reset()
reset actor	to initial state - used	when restarting	level without reloading.
*/
function Reset();

/*
Trigger	an event
*/
event TriggerEvent(	Name EventName,	Actor Other, Pawn EventInstigator )
{
	local Actor	A;

	if ( EventName == '' )
		return;

	ForEach	DynamicActors( class 'Actor', A, EventName )
	{
		A.Trigger(Other, EventInstigator);
	}
}

/*
Untrigger an event
*/
function UntriggerEvent( Name EventName, Actor Other, Pawn EventInstigator )
{
	local Actor	A;

	if ( EventName == '' )
		return;

	ForEach	DynamicActors( class 'Actor', A, EventName )
		A.Untrigger(Other, EventInstigator);
}

function Signal(Actor Sender, int command, Actor ActorData, int IntegerData, float FloatData)
{
	// allows for more sophisticated signalling mechanism than the Trigger() function
	// command value is arbitrary and is agreed upon by the sender and receiver of the signal
}

function bool IsInVolume(Volume	aVolume)
{
	local Volume V;

	ForEach	TouchingActors(class'Volume',V)
		if ( V == aVolume )
			return true;
	return false;
}

function bool IsInPain()
{
	local PhysicsVolume	V;

	ForEach	TouchingActors(class'PhysicsVolume',V)
		if ( V.bPainCausing	&& (V.DamagePerSec > 0)	)
			return true;
	return false;
}

function PlayTeleportEffect(bool bOut, bool	bSound);

function bool CanSplash()
{
	return false;
}

function vector	GetCollisionExtent()
{
	local vector Extent;

	Extent = CollisionRadius * vect(1,1,0);
	Extent.Z = CollisionHeight;
	return Extent;
}

simulated function bool	EffectIsRelevant(vector	SpawnLocation, bool	bForceDedicated	)
{
	local PlayerController P;
	local bool bResult;

	if ( Level.NetMode == NM_DedicatedServer )
		bResult	= bForceDedicated;
	else if	( Level.NetMode	== NM_Client )
		bResult	= true;
	else if	( (Instigator != None) && Instigator.IsHumanControlled() )
		bResult	=  true;
	else if	( SpawnLocation	== Location	)
		bResult	= (	Level.TimeSeconds -	LastRenderTime < 3 );
	else if	( (Instigator != None) && (Level.TimeSeconds - Instigator.LastRenderTime < 3) )
		bResult	= true;
	else
	{
		P =	Level.GetLocalPlayerController();
		if ( P == None )
			bResult	= false;
		else
			bResult	= (	(Vector(P.Rotation)	Dot	(SpawnLocation - P.ViewTarget.Location)) > 0.0 );
	}
	return bResult;
}

///	GEARBOX: SJP - Useful function for computing a floating	point attenuation.
function float ComputeAttenuation( float threshold,	float variable,	float maximum, optional	bool invert	)
{
	local float	minimum;

	if(	invert )
	{
		minimum	= threshold	* maximum;

		if (variable>=minimum) return 1.0f;
		if (variable<0.0) return 0.0f;

		return variable/minimum;
	}
	else
	{
		minimum	= threshold	* maximum;

		if (variable>=maximum) return 0.0f;
		if (variable<=minimum) return 1.0f;

		return (maximum	- variable)/(maximum - minimum);
	}
}

event PreRenderActor();

function GameProfile GetCurrentGameProfile()
{
	if (Level.Game == None)
		return None;
	return Level.CurrentGameProfile;
}

function PlayerController FindPlayer(bool bNeedsPawn)
{
	local Controller c;
	local PlayerController pc;
	for	( c=Level.ControllerList; c!=None; c=c.NextController )
	{
		pc = PlayerController(c);
		if (pc != None && (!bNeedsPawn || pc.Pawn != None))
			return pc;
	}
	return None;
}

// Convenience function.
function Vector	GetLocation( ActorLite NavPoint	)
{
	if ( NavPoint == None )
		return Vect(0,0,0);
	else if	( NavPoint.bIsNavigationPoint )
		return NavigationPoint(	NavPoint ).Location;
	else if	( NavPoint.bIsNavigationPointLite )
		return NavigationPointLite(	NavPoint ).Location;
}

// Convenience function.
function Rotator GetRotation( ActorLite	NavPoint )
{
	local Rotator Dummy;
	
	if ( NavPoint == None )
		return Dummy;
	else if	( NavPoint.bIsNavigationPoint )
		return NavigationPoint(	NavPoint ).Rotation;
	else if	( NavPoint.bIsNavigationPointLite )
		return NavigationPointLite(	NavPoint ).Rotation;
}

simulated event	PreSaveCallback();
simulated event	PostSaveCallback();

//////////////////////////////////////////////////////////
// GBX:naj - GEARBOX Flag helper functions
//
function bool IsTrue( out Flag theFlag )
{
	CheckFlagForDuration( theFlag );
	return theFlag.Value > 0;
}

function bool IsFalse( out Flag theFlag )
{
	CheckFlagForDuration( theFlag );
	return theFlag.Value == 0;
}

function SetFlagValue( out Flag theFlag, bool bNewValue )
{
	local byte OldValue;

	OldValue = theFlag.Value;
	if ( bNewValue )
		theFlag.Value = 1;
	else
		theFlag.Value = 0;

	if ( theFlag.Value > OldValue )
	{
		theFlag.Raised = 1;
		theFlag.Lowered = 0;
		theFlag.RaisedTime = Level.TimeSeconds;
		theFlag.LoweredTime = 0.0f;
	}
	else if ( theFlag.Value < OldValue )
	{
		theFlag.Raised = 0;
		theFlag.Lowered = 1;
		theFlag.LoweredTime = Level.TimeSeconds;
		theFlag.RaisedTime = 0.0f;
	}
	
	theFlag.Duration = 0.0f;
}

function SetFlagTrueTimed( out Flag theFlag, float Duration )
{
	SetFlagValue( theFlag, true );
	theFlag.Duration = Duration;
}

function SetInitialFlagValue( out Flag theFlag, bool bNewValue )
{
	if ( bNewValue )
		theFlag.Value = 1;
	else
		theFlag.Value = 0;
	theFlag.Raised = 0;
	theFlag.Lowered = 0;
	theFlag.LoweredTime = 0.0f;
	theFlag.RaisedTime = 0.0f;
	theFlag.Duration = 0.0f;
}

function bool IsRaised( out Flag theFlag )
{
	local byte Result;
	CheckFlagForDuration( theFlag );
	
	Result = theFlag.Raised;
	theFlag.Raised = 0;

	return ( Result > 0 );
}

function bool IsLowered( out Flag theFlag )
{
	local byte Result;
	CheckFlagForDuration( theFlag );
	
	Result = theFlag.Lowered;
	theFlag.Lowered = 0;

	return ( Result > 0 );
}

function float TimeSinceRaised( out Flag theFlag )
{
	CheckFlagForDuration( theFlag );
	if ( theFlag.Value > 0 && Level.TimeSeconds > theFlag.RaisedTime )
	{
		return ( Level.TimeSeconds - theFlag.RaisedTime );
	}
	else
		return 0.0f;
}

function float TimeSinceLowered( out Flag theFlag )
{
	CheckFlagForDuration( theFlag );
	if ( theFlag.Value == 0 && Level.TimeSeconds > theFlag.LoweredTime )
	{
		return ( Level.TimeSeconds - theFlag.LoweredTime );
	}
	else
		return 0.0f;
}

function CheckFlagForDuration( out Flag theFlag )
{
	if ( theFlag.Value > 0 && theFlag.Duration > 0.00001f )
	{
		if ( ( Level.TimeSeconds - theFlag.RaisedTime ) > theFlag.Duration )
		{
			SetFlagValue( theFlag, false );
		}
	}
}
//////////////////////////////////////////////////////////

defaultproperties
{
	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Actor'
	SurfaceType=EST_Default
	GetSurfTypeFromTexture=true
	DrawScale=+00001.000000
	MaxLights=4
	DrawScale3D=(X=1,Y=1,Z=1)
	ScaleGlow=1.0
	TransientSoundVolume=0.3
	TransientSoundRadius=300.0
	CollisionRadius=+00022.000000
	CollisionHeight=+00022.000000
	bJustTeleported=True
	Mass=+00100.000000
	Role=ROLE_Authority
	RemoteRole=ROLE_DumbProxy
	NetPriority=+00001.000000
	Style=STY_Normal
	bMovable=True
	bHighDetail=False
	bSuperHighDetail=False
	InitialState=None
	NetUpdateFrequency=100
	MessageClass=class'LocalMessage'
	bHiddenEdGroup=False
	bBlockZeroExtentTraces=true
	bBlockNonZeroExtentTraces=true
	bReplicateMovement=true
	CullDistance=0.0
	bAcceptsProjectors=True
	bLightingVisibility=True
	StaticFilterState=FS_Maybe
	bUseDynamicLights=True
	m_vecRootMotionOffset=(X=1,Y=1,Z=0)
	bMessageListener=false

	SoundRadius=1000
	SoundVolume=255
	SoundPitch=64.0
	SoundOcclusion=OCCLUSION_None

	MyLighting=(R=255,G=255,B=255,A=255)

	bOpaqueForSituationalAwarenessView=false
	
	AmbientAlpha=255

	bUnloaded=false

	m_fAmbientSoundFadeInTime=0.0f
	m_fAmbientSoundFadeOutTime=0.0f
}
