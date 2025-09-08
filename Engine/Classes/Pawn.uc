//=============================================================================
// Pawn, the base class of all actors that can be controlled by players or AI.
//
// Pawns are the physical representations of players and creatures in a level.
// Pawns have a mesh, collision, and physics.  Pawns can take damage, make sounds,
// and hold weapons and other inventory.  In short, they are responsible for all
// physical interaction between the player or AI and the world.
//
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class Pawn extends Actor
	native
	placeable
	config(user)
	nativereplication;



//-----------------------------------------------------------------------------
// Pawn variables.

var Controller Controller;

// cache net relevancy test
var float NetRelevancyTime;
var playerController LastRealViewer;
var actor LastViewer;

// Physics related flags.
var bool		bJustLanded;		// used by eyeheight adjustment
var bool		bUpAndOut;			// used by swimming
var bool		bIsWalking;			// currently walking (can't jump, affects animations)
// GBX:PAD: Added a boolean to handle setting the character to a slow walking "creep"
var bool		bIsCreeping;		// currently walking at a very slow speed
var bool		bIsSprinting;		// Player is sprinting (very fast run and they can't shoot while in this state)
var bool		bWarping;			// Set when travelling through warpzone (so shouldn't telefrag)

var bool		bWantsToCrouch;		// if true crouched (physics will automatically reduce collision height to CrouchHeight)
var const bool	bIsCrouched;		// set by physics to specify that Pawn is currently crouched
var const bool	bTryToUncrouch;		// when auto-crouch during movement, continually try to uncrouch
var() bool		bCanCrouch;			// if true, this Pawn is capable of crouching
var bool		bNextCrouchState;	// Remembers the previous tick's crouch state.  Allows crouch toggle.

var bool		bWantsToGoProne;	// if true prone (physics will automatically reduce collision height to ProneHeight)
var const bool	bIsProne;			// set by physics to specify that Pawn is currently prone
var const bool	bTryToGoUnprone;	// when auto-prone during movement, continually try to go unprone
var() bool		bCanGoProne;		// if true, this Pawn is capable of going prone

var bool		bCrawler;			// crawling - pitch and roll based on surface Pawn is on
var const bool	bReducedSpeed;		// used by movement natives
var bool		bJumpCapable;
var	bool		bCanJump;			// movement capabilities - used by AI
var	bool 		bCanWalk;
var	bool		bCanSwim;
var	bool		bCanFly;
var	bool		bCanClimbLadders;
var	bool		bCanStrafe;
var	bool		bCanDoubleJump;
var	bool		bAvoidLedges;		// don't get too close to ledges
var	bool		bStopAtLedges;		// if bAvoidLedges and bStopAtLedges, Pawn doesn't try to walk along the edge at all
var	bool		bNoJumpAdjust;		// set to tell controller not to modify velocity of a jump/fall
var	bool		bCountJumps;		// if true, inventory wants message whenever this Pawn jumps
var const bool	bSimulateGravity;	// simulate gravity for this Pawn on network clients when predicting position (true if Pawn is walking or falling)
var	bool		bUpdateEyeheight;	// if true, UpdateEyeheight will get called every tick
var	bool		bIgnoreForces;		// if true, not affected by external forces
var const bool	bNoVelocityUpdate;	// used by C++ physics
var	bool		bCanWalkOffLedges;	// Can still fall off ledges, even when walking (for Player Controlled pawns)
var bool		bSteadyFiring;		// used for third person weapon anims/effects
var bool		bCanBeBaseForPawns;	// all your 'base', are belong to us
var bool		bClientCollision;	// used on clients when temporarily turning off collision
var const bool	bSimGravityDisabled;	// used on network clients
var bool		bDirectHitWall;		// always call Pawn hitwall directly (no controller notifyhitwall)
var bool		bIsManningTurret;	// GBX:naj - added 8/8/03
var bool		bNoTurnBody;		// GBX:naj - used to prevent Pawn rotation when firing around corners.
var bool		bUseRootMotion;		// GBX:PAD: Set this to enable using root motion for this Pawn.
var bool		bDontDropWeapon;	// GBX:PAD: When this guy dies, do not drop a weapon.
var bool		bHasStartedMountAnim;		// GBX:jlb - Whether the pawn has started his mount/dismount animation.
var bool		bIsManning88;		//GBX:NAC - added 6/15/05

//GBX:jlb added new animation state flags...
//var bool bWeaponDrawn;  // indicates whether the player has the weapon drawn up to fire position
var float	flLastAimedStateChange;	// Time the aimed state was last changed (so we can automatically relax posture after X seconds).
var EWeaponAimedStateTypes	eWeaponAimedState;		// What state is this guy in (0=relaxed, 1=ready, 2=aimed hip, 4=sighted)
var EWeaponAimedStateTypes	eLastWeaponAimedState;  // What was our weapon aimed state last frame?
var bool	bIsStrafing;

// used by dead pawns (for bodies landing and changing collision box)
var		bool	bThumped;
var		bool	bInvulnerableBody;

// AI related flags
var		bool	bIsFemale;
var		bool	bAutoActivate;			// if true, automatically activate Powerups which have their bAutoActivate==true
var		bool	bCanPickupInventory;	// if true, will pickup inventory when touching pickup actors
var		bool	bUpdatingDisplay;		// to avoid infinite recursion through inventory setdisplay
var		bool	bAmbientCreature;		// AIs will ignore me
var(AI) bool	bLOSHearing;			// can hear sounds from line-of-sight sources (which are close enough to hear)
										// bLOSHearing=true is like UT/Unreal hearing
var(AI) bool	bSameZoneHearing;		// can hear any sound in same zone (if close enough to hear)
var(AI) bool	bAdjacentZoneHearing;	// can hear any sound in adjacent zone (if close enough to hear)
var(AI) bool	bMuffledHearing;		// can hear sounds through walls (but muffled - sound distance increased to double plus 4x the distance through walls
var(AI) bool	bAroundCornerHearing;	// Hear sounds around one corner (slightly more expensive, and bLOSHearing must also be true)
var(AI) bool	bDontPossess;			// if true, Pawn won't be possessed at game start
var		bool	bAutoFire;				// used for third person weapon anims/effects
var		bool	bRollToDesired;			// Update roll when turning to desired rotation (normally false)
var		bool	bIgnorePlayFiring;		// if true, ignore the next PlayFiring() call (used by AnimNotify_FireWeapon)

var		bool	bCachedRelevant;		// network relevancy caching flag
var		bool	bUseCompressedPosition;	// use compressed position in networking - true unless want to replicate roll, or very high velocities
var		globalconfig bool bWeaponBob;
var     bool    bHideRegularHUD;
var		bool	bSpecialHUD;
var		bool    bSpecialCalcView;		// If true, the Controller controlling this Pawn will call 'SpecialCalcView' to find camera pos.
var		bool	bNoWeaponFiring;
var		bool	bIsTyping;
// GBX:PAD: I'm putting this bool here to show the weapon has changed, so run the code that indicates animations have
// changed.  I put this in this location in code to optimize bool's
var		bool	bWeaponChange;
var		bool	m_fDispositionAnimPlaying;
var		bool	m_fLerpMoveAnim;
var		bool	m_fFingerMissing;
var()	bool	m_fDontTakeDamage;

var		byte	m_bTeleportAtAnimEnd;

var		byte	FlashCount;				// used for third person weapon anims/effects
// AI basics.
var 	byte	Visibility;			//How visible is the Pawn? 0=invisible, 128=normal, 255=highly visible
var		float	DesiredSpeed;
var		float	MaxDesiredSpeed;
var(AI) name	AIScriptTag;		// tag of AIScript which should be associated with this Pawn
var(AI) float	HearingThreshold;	// max distance at which a makenoise(1.0) loudness sound can be heard
var(AI)	float	Alertness;			// -1 to 1 ->Used within specific states for varying reaction to stimuli
var(AI)	float	SightRadius;		// Maximum seeing distance.
var(AI)	float	PeripheralVision;	// Cosine of limits of peripheral vision.
var()	float	SkillModifier;			// skill modifier (same scale as game difficulty)
var const float	AvgPhysicsTime;		// Physics updating time monitoring (for AI monitoring reaching destinations)
var		float	MeleeRange;			// Max range for melee attack (not including collision radii)
var ActorLite	Anchor;			// current nearest path;
var const ActorLite LastAnchor;		// recent nearest path
var		float	FindAnchorFailedTime;	// last time a FindPath() attempt failed to find an anchor.
var		float	LastValidAnchorTime;	// last time a valid anchor was found
var		float	DestinationOffset;	// used to vary destination over NavigationPoints
var		float	NextPathRadius;		// radius of next path in route
var		vector	SerpentineDir;		// serpentine direction
var		float	SerpentineDist;
var		float	SerpentineTime;		// how long to stay straight before strafing again
var const float	UncrouchTime;		// when auto-crouch during movement, continually try to uncrouch once this decrements to zero
var const float	GoUnproneTime;		// when auto-prone during movement, continually try to gounprone once this decrements to zero
var		float	SpawnTime;
var		bool	bShowDesiredPosition;
var		vector	DesiredPosition;

// Movement.
var float   GroundSpeed;    // The maximum ground speed.
var float   WaterSpeed;     // The maximum swimming speed.
var float   AirSpeed;		// The maximum flying speed.
var float	LadderSpeed;	// Ladder climbing speed
var float	AccelRate;		// max acceleration rate
var float	DecelRate;		// GBX:PAD: max deceleration rate
var float	JumpZ;      	// vertical acceleration w/ jump
var float	MinJumpZ;      	// minimum vertical acceleration w/ jump
var float   AirControl;		// amount of AirControl available to the Pawn
var float	RunningStrafePct;	// pct. of running speed that run strafing is
var float	RunningBackPct;		// pct. of running speed that run backpeddling is
var float	WalkingPct;		// pct. of running speed that walking speed is
var float	WalkingStrafePct;	// pct. of running speed that strafing is
var float	WalkingBackPct;	// pct. of running speed that walk backpeddling is
var float	CrouchedPct;	// pct. of running speed that crouched walking speed is
var float	CrouchedStrafePct;	// pct. of running speed that crouch strafing is
var float	CrouchedBackPct;	// pct. of running speed that crouched backpeddling is
// GBX:PAD: Added the percentage of the regular movement distance that a creep represents per animation cycle
//var float	CreepingPct;	// pct. of running speed that a slow creep walking is
//var float	PronePct;		// pct. of running speed that prone crawling speed is
var float	SprintPct;		// pct. of running speed that sprint running speed is
var float	LimpingPct;		// pct. of running speed that limp speed is
//var float	CreepingThreshold;		// Percent of running speed at which to change from a creep animation to walking
var float	WalkingThreshold;		// Percent of running speed at which to change from a walking animation to running
var float	CrouchedThreshold;		// Maximum crouch walking speed as a percent of running speed
var float	StrafeThreshold;		// Maximum lateral movement speed, assuming zero forward or backward velocity
var float	BackwardThreshold;		// Maximum backward movement speed, assuming zero lateral movement
var float	MaxFallSpeed;	// max speed Pawn can land without taking damage (also limits what paths AI can use)
var vector	ConstantAcceleration;	// acceleration added to Pawn when falling
var int		m_nMovementFacingYaw;	// Yaw in which the pawns movement should be facing them.
var float	MaxMoveDistance;		// maximum movement distance (for APawn::physWalking) to clamp over-shooting the destination at low frame rates
var Vehicle DrivenVehicle;

// Player info.
var	string			OwnerName;		// Name of owning player (for save games, coop)
var travel Weapon	Weapon;			// The Pawn's current weapon.
var Weapon			PendingWeapon;	// Will become weapon once current weapon is put down
var travel Powerups	SelectedItem;	// currently selected inventory item
var float      		BaseEyeHeight; 	// Base eye height above collision center.
var float        	EyeHeight;     	// Current eye height, adjusted for bobbing and stairs.
var	const vector	Floor;			// Normal of floor Pawn is standing on (only used by PHYS_Spider and PHYS_Walking)
var float			SplashTime;		// time of last splash
var float			CrouchHeight;	// CollisionHeight when crouching
var float			CrouchRadius;	// CollisionRadius when crouching
var float			ProneHeight;	// CollisionHeight when prone
var float			ProneRadius;	// CollisionRadius when prone
var float			OldZ;			// Old Z Location - used for eyeheight smoothing
var PhysicsVolume	HeadVolume;		// physics volume of head
var travel int      Health;         // Health: 100 = normal maximum
var	float			BreathTime;		// used for getting BreathTimer() messages (for no air, etc.)
var float			UnderWaterTime; // how much time Pawn can go without air (in seconds)
var	float			LastPainTime;	// last time Pawn played a takehit animation (updated in PlayHit())
var class<DamageType> ReducedDamageType; // which damagetype this creature is protected from (used by AI)
var float			HeadScale;

// Sound and noise management
// remember location and position of last noises propagated
var const 	vector 		noise1spot;
var const 	float 		noise1time;
var const	Pawn		noise1other;
var const	float		noise1loudness;
var const 	vector 		noise2spot;
var const 	float 		noise2time;
var const	Pawn		noise2other;
var const	float		noise2loudness;
var			float		LastPainSound;

// view bob
var				globalconfig float Bob;
var				globalconfig float ZoomBob;
var				float				LandBob, AppliedBob;
var				float bobtime;
var				vector			WalkBob;

// zoom kicking...
var bool kick_zoom_active;
var bool kick_zooming_out;
var float DesiredZoomFOV;
var float PreZoomFOV;

var float SoundDampening;
var float DamageScaling;

var localized  string MenuName; // Name used for this Pawn type in menus (e.g. player selection)
var localized  string MenuNameBaker;
var localized  string MenuNameHans;
var localized  string MenuNameFrans;

// blood effect
var class<Effects> BloodEffect;
var class<Effects> LowGoreBlood;

var(AI) class<AIController> ControllerClass;	// default class to use when Pawn is controlled by AI (can be modified by an AIScript)

var PlayerReplicationInfo PlayerReplicationInfo;

var LadderVolume OnLadder;		// ladder currently being climbed

var name LandMovementState;		// PlayerControllerState to use when moving on land or air
var name WaterMovementState;	// PlayerControllerState to use when moving in water

var PlayerStart LastStartSpot;	// used to avoid spawn camping
var float LastStartTime;

// Animation status
var name AnimAction;			// use for replicating anims

// Animation updating by physics FIXME - this should be handled as an animation object
// Note that animation channels 2 through 11 are used for animation updating
var vector TakeHitLocation;		// location of last hit (for playing hit/death anims)
var class<DamageType> HitDamageType;	// damage type of last hit (for playing hit/death anims)
var vector TearOffMomentum;		// momentum to apply when torn off (bTearOff == true)
var bool bPhysicsAnimUpdate;
var bool bWasCrouched;
var bool bWasProne;
var bool bWasWalking;
var bool bWasSprinting;
var bool bWasOnGround;
var bool bWasStrafing;     // GBX:jlb - added new animation states
var bool bInitializeAnimation;
var bool bPlayedDeath;
var bool m_fCanSprint;		// GBX:PAD: Can this character sprint or not?
var EPhysics OldPhysics;
var float OldRotYaw;			// used for determining if Pawn is turning
var vector OldAcceleration;
var float BaseMovementRate;		// FIXME - temp - used for scaling movement
var name MovementAnimsDown[4];	// GBX:PAD: Forward Aim Up, Back Aim Up, Left Aim Up, Right Aim Up
var name MovementAnims[4];		// Forward, Back, Left, Right
var name MovementAnimsUp[4];	// GBX:PAD: Forward Aim Up, Back Aim Up, Left Aim Up, Right Aim Up
var name TurnLeftAnim;
var name TurnRightAnim;			// turning anims when standing in place (scaled by turn speed)
var(AnimTweaks) float BlendChangeTime;	// time to blend between movement animations
var float MovementBlendStartTime;	// used for delaying the start of run blending
var float ForwardStrafeBias;	// bias of strafe blending in forward direction
var float BackwardStrafeBias;	// bias of strafe blending in backward direction

var transient CompressedPosition PawnPosition;


// sjp --- Slow down crouch toggling
var float CrouchToggleIntervalCounter;				// Keeps track of how long the player has to wait before he can toggle his crouch state again
var globalconfig float MinCrouchToggleInterval;		// Crouch can only be toggled at this rate

var float m_flEncumberance;
var ETeamIdentifier PawnTeam;

var int LatentAction;			// This is used by the triggered script to see if it's waiting on an animation to end.
var int LatentActionChannel;	// What channel did this latent action end on?

const WALK_VELOCITY_COUNT_THRESHOLD = 5;
var byte WalkVelocityCount;		// GBX:PAD: Hackity hack, keep track of how many times this pawn has wanted to drop to a walk animation,
								// and only do so if it looks like it's really serious about walking.
var float WalkVelocityTime;

var		float				m_flLegScale;

var		float				m_flJumpEndurance;	// GBX:PAD: What percent of normal jump ability does the character still have?

const MAX_SECONDARY_BUCKETS	=	4;
var travel Inventory	SecondaryInventory[4];

var		float				m_flLastForwardPct;
var		float				m_flLastLeftPct;
var		float				m_flMinForwardLerpPerSec;
var		float				m_flMinLeftLerpPerSec;
var		float				m_flLastMoveRateAdjustForward;
var		float				m_flLastMoveRateAdjustBack;
var		float				m_flLastMoveRateAdjustLeft;

replication
{
	// Variables the server should send to the client.
	reliable if( bNetDirty && (Role==ROLE_Authority) )
        bSimulateGravity, bIsCrouched, bIsWalking, bIsCreeping, bIsSprinting, bIsTyping, PlayerReplicationInfo, AnimAction, HitDamageType, TakeHitLocation, HeadScale, bInitializeAnimation;
//        bSimulateGravity, bIsCrouched, bIsWalking, bIsCreeping, bIsSprinting, bIsTyping, PlayerReplicationInfo, AnimAction, HitDamageType, TakeHitLocation, HeadScale, bWantsToCrouch, bInitializeAnimation;
	reliable if( bTearOff && bNetDirty && (Role==ROLE_Authority) )
		TearOffMomentum;
	reliable if ( bNetDirty && !bNetOwner && (Role==ROLE_Authority) )
		bSteadyFiring, EyeHeight;
	reliable if( bNetDirty && bNetOwner && Role==ROLE_Authority )
         Controller,SelectedItem, GroundSpeed, WaterSpeed, AirSpeed, AccelRate, JumpZ, MinJumpZ, AirControl;
	reliable if( bNetDirty && Role==ROLE_Authority )
         Health, m_flEncumberance, PawnTeam;
    unreliable if ( !bNetOwner && Role==ROLE_Authority )
		PawnPosition;

	reliable if ( bNetDirty && Role == ROLE_Authority )
		bIsManningTurret;

	//reliable if ( bNetDirty && Role == ROLE_Authority )
	//	bIs88Special;

//	reliable if (ROLE==ROLE_Authority)
//		StartCrouch, EndCrouch, eWeaponAimedState;
	// GBX:PAD: It's possible that these replicated functions caused issues with crouching states between client
	// and server in multiplayer.  Try getting rid of them and see what happens.
	reliable if (ROLE==ROLE_Authority)
		eWeaponAimedState;

	// replicated functions sent to server by owning client
	reliable if( Role<ROLE_Authority )
		ServerChangedWeapon, SetSprinting;
		
	unreliable if ( (!bSkipActorPropertyReplication || bNetInitial) && (Role==ROLE_Authority)
					&& bNetDirty && bNetOwner )
		SecondaryInventory;
}

// << GEARBOX/jmw:add - IsDead() evaluates whether Pawn Health <= 0.
simulated function bool IsDead()
{
	return bDeleteMe || Health <= 0;
}
// GEARBOX >>

simulated event SetHeadScale(float NewScale);

native function bool ReachedDestination(ActorLite Goal);
native function ForceCrouch();
native function ForceGoProne();
native function ForceUnCrouch();  // forces a Pawn to instantly UnCrouch
native function bool CheckEncroachment( Vector InTestLocation, Rotator InTestRotation, out Actor EncroachedActor );	// GBX:naj - added 11/21/03
simulated native function vector CalcDrawOffset(Inventory Inv);

simulated function Weapon GetDemoRecordingWeapon()
{
	local inventory Inv;

	for ( Inv=Inventory; Inv!=None; Inv=Inv.Inventory )
	{
		if ( (Weapon(Inv) != None) && (Inv.ThirdPersonActor != None) )
		{
			Weapon = Weapon(Inv);
			PendingWeapon = Weapon;
			break;
		}
	}
	return Weapon;
}

/* Reset()
reset actor to initial state - used when restarting level without reloading.
*/
function Reset()
{
	if ( (Controller == None) || Controller.bIsPlayer )
		Destroy();
	else
		Super.Reset();
}

function Fire( optional float F )
{
    if( Weapon!=None )
        Weapon.Fire(F);
}

function DrawHUD(Canvas Canvas);

// If returns false, do normal calview anyway
function bool SpecialCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation );

simulated function String GetHumanReadableName()
{
	local String strHumanName;
	
	strHumanName = MenuName;

	if ( Level != None && (Level.NetMode == NM_LISTENSERVER || Level.NetMode == NM_CLIENT) )
	{
		if (PlayerReplicationInfo != None)
		{
			strHumanName = PlayerReplicationInfo.GetHumanReadableName();
		}
	}

	return strHumanName;
}

function PlayTeleportEffect(bool bOut, bool bSound)
{
	MakeNoise(1.0);
}

/* PossessedBy()
 Pawn is possessed by Controller
*/
function PossessedBy(Controller C)
{
	Controller = C;
	NetPriority = 3;
	NetUpdateFrequency = 100;
	NetUpdateTime = Level.TimeSeconds - 1;

	if ( C.PlayerReplicationInfo != None )
	{
		PlayerReplicationInfo = C.PlayerReplicationInfo;
		OwnerName = PlayerReplicationInfo.PlayerName;
	}
	if ( C.IsA('PlayerController') )
	{
		if ( Level.NetMode != NM_Standalone )
			RemoteRole = ROLE_AutonomousProxy;
		BecomeViewTarget();
	}
	else
		RemoteRole = Default.RemoteRole;

	SetOwner(Controller);	// for network replication
	Eyeheight = BaseEyeHeight;
	ChangeAnimation();
}

function UnPossessed()
{
	NetUpdateTime = Level.TimeSeconds - 1;
	if ( DrivenVehicle != None )
		NetUpdateFrequency = 5;

	PlayerReplicationInfo = None;
	SetOwner(None);
	Controller = None;
}

/* PointOfView()
called by controller when possessing this Pawn
false = 1st person, true = 3rd person
*/
simulated function bool PointOfView()
{
	return false;
}

function BecomeViewTarget()
{
	bUpdateEyeHeight = true;
}

function DropToGround()
{
	bCollideWorld = True;
	bInterpolating = false;
	if ( Health > 0 )
	{
		SetCollision(true,true,true);
		SetPhysics(PHYS_Falling);
		AmbientSound = None;
		if ( IsHumanControlled() )
			Controller.GotoState(LandMovementState);
	}
}

function bool CanGrabLadder()
{
	return ( bCanClimbLadders
			&& (Controller != None)
			&& (Physics != PHYS_Ladder)
			&& ((Physics != Phys_Falling) || (abs(Velocity.Z) <= JumpZ)) );
}

event SetWalking(bool bNewIsWalking)
{
	if ( bNewIsWalking != bIsWalking )
	{
		bIsWalking = bNewIsWalking;
		ChangeAnimation();
	}
}

event SetSprinting(bool bNewIsSprinting)
{
	if( bNewIsSprinting != bIsSprinting )
	{
		if( bIsCrouched )
			bCanCrouch = false;

		bIsSprinting = bNewIsSprinting;
		ChangeAnimation();
	}
}

function bool CanSplash()
{
	if ( (Level.TimeSeconds - SplashTime > 0.25)
		&& ((Physics == PHYS_Falling) || (Physics == PHYS_Flying))
		&& (Abs(Velocity.Z) > 100) )
	{
		SplashTime = Level.TimeSeconds;
		return true;
	}
	return false;
}

function EndClimbLadder(LadderVolume OldLadder)
{
	if ( Controller != None )
		Controller.EndClimbLadder();
	if ( Physics == PHYS_Ladder )
		SetPhysics(PHYS_Falling);
}

function ClimbLadder(LadderVolume L)
{
	OnLadder = L;
	SetRotation(OnLadder.WallDir);
	SetPhysics(PHYS_Ladder);
	if ( IsHumanControlled() )
		Controller.GotoState('PlayerClimbing');
}

/* DisplayDebug()
list important actor variable on canvas.  Also show the Pawn's controller and weapon info
*/
simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	//local string T;
	Super.DisplayDebug(Canvas, YL, YPos);

	/*
	Canvas.SetDrawColor(255,255,255);

	Canvas.DrawText("Animation Action "$AnimAction$" Health "$Health, false, 0.9, 0.9);
	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("Anchor "$Anchor$" Serpentine Dist "$SerpentineDist$" Time "$SerpentineTime, false, 0.9, 0.9);
	YPos += YL;
	Canvas.SetPos(4,YPos);

	T = "Floor "$Floor$" DesiredSpeed "$DesiredSpeed$" Crouched "$bIsCrouched$" Try to uncrouch "$UncrouchTime;
	if ( (OnLadder != None) || (Physics == PHYS_Ladder) )
		T=T$" on ladder "$OnLadder;
	Canvas.DrawText(T, false, 0.9, 0.9);
	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("EyeHeight "$Eyeheight$" BaseEyeHeight "$BaseEyeHeight$" Physics Anim "$bPhysicsAnimUpdate, false, 0.9, 0.9);
	YPos += YL;
	Canvas.SetPos(4,YPos);

	if ( Controller == None )
	{
		Canvas.SetDrawColor(255,0,0);
		Canvas.DrawText("NO CONTROLLER", false, 0.9, 0.9);
		YPos += YL;
		Canvas.SetPos(4,YPos);
	}
	else
		Controller.DisplayDebug(Canvas,YL,YPos);

	if ( Weapon == None )
	{
		Canvas.SetDrawColor(0,255,0);
		Canvas.DrawText("NO WEAPON", false, 0.9, 0.9);
		YPos += YL;
		Canvas.SetPos(4,YPos);
	}
	else
		Weapon.DisplayDebug(Canvas,YL,YPos);
	*/
}

// amb ---
event vector CameraShake()
{
    local vector x, y, z, shakevect;
    local PlayerController pc;

    pc = PlayerController(Controller);

    if (pc == None)
        return shakevect;

    GetAxes(pc.Rotation, x, y, z);

    shakevect = pc.ShakeOffset.X * x +
                pc.ShakeOffset.Y * y +
                pc.ShakeOffset.Z * z;

    return shakevect;
}
// --- amb

event vector ModifiedPlayerViewOffset(inventory Inv)
{
	return Inv.PlayerViewOffset;
}

event vector WeaponBob(float BobDamping)
{
	Local Vector WBob;

	WBob = BobDamping * WalkBob;
	WBob.Z = (0.45 + 0.55 * BobDamping) * WalkBob.Z;
	return WBob;
}

function CheckBob(float DeltaTime, vector Y)
{
	local float Speed2D;

    if( !bWeaponBob )
    {
		BobTime = 0;
		WalkBob = Vect(0,0,0);
        return;
    }

//	Bob = FClamp(Bob, -0.01, 0.01);
	Bob = FClamp(Bob, -0.5, 0.5);

	if (Physics == PHYS_Walking )
	{
		Speed2D = VSize(Velocity);
		if ( Speed2D < 10 )
			BobTime += 0.2 * DeltaTime;
		else
			BobTime += DeltaTime * (0.3 + 0.7 * Speed2D/GroundSpeed);
		WalkBob = Y * Bob * Speed2D * sin(8 * BobTime);
		AppliedBob = AppliedBob * (1 - FMin(1, 16 * deltatime));
		WalkBob.Z = AppliedBob;
		if ( Speed2D > 10 )
			WalkBob.Z = WalkBob.Z + 0.75 * Bob * Speed2D * sin(16 * BobTime);
		if ( LandBob > 0.01 )
		{
			AppliedBob += FMin(1, 16 * deltatime) * LandBob;
			LandBob *= (1 - 8*Deltatime);
		}
	}
	else if ( Physics == PHYS_Swimming )
	{
		Speed2D = Sqrt(Velocity.X * Velocity.X + Velocity.Y * Velocity.Y);
		WalkBob = Y * Bob *  0.5 * Speed2D * sin(4.0 * Level.TimeSeconds);
		WalkBob.Z = Bob * 1.5 * Speed2D * sin(8.0 * Level.TimeSeconds);
	}
	else
	{
		BobTime = 0;
		WalkBob = WalkBob * (1 - FMin(1, 8 * deltatime));
	}
}

//***************************************
// Vehicle driving
// StartDriving() and StopDriving() also called on client
// on transitions of bIsDriving setting

simulated event StartDriving(Vehicle V)
{
	DrivenVehicle = V;
	NetUpdateTime = Level.TimeSeconds - 1;
    AmbientSound = None;
//jlb    StopWeaponFiring();
	if (Weapon != None)
	{
		Weapon.StopFire(0);
		Weapon.StopFire(1);
	}
//jlb	DeactivateSpawnProtection();

	// Move the driver into position, and attach to car.
	ShouldCrouch(false);
	bIgnoreForces = true;
	Velocity = vect(0,0,0);
	Acceleration = vect(0,0,0);
	bCanTeleport = false;

	if ( !V.bRemoteControlled || V.bHideRemoteDriver )
    {
		SetCollision( False, False, False);
		bCollideWorld = false;
		V.AttachDriver( Self );
		if ( V.bDrawDriverinTP )
			CullDistance = 5000;
		else
		   	bHidden = true;
    }

	// set animation
	bPhysicsAnimUpdate = false;
//jlb	bWaitForAnim = false;
	if ( !V.bHideRemoteDriver && V.bDrawDriverinTP )
	{
		if ( HasAnim(DrivenVehicle.DriveAnim) )
			LoopAnim(DrivenVehicle.DriveAnim);
		else
			LoopAnim('Vehicle_Driving');
		SetAnimFrame(0.5);
//jlb		SmoothViewYaw = Rotation.Yaw;
//jlb		SetTwistLook(0,0);
	}
}

simulated event StopDriving(Vehicle V)
{
	if ( (Role == ROLE_Authority) && (PlayerController(Controller) != None) )
		V.PlayerStartTime = Level.TimeSeconds + 12;
	CullDistance = Default.CullDistance;
	NetUpdateTime = Level.TimeSeconds - 1;

	if (V != None && V.Weapon != None )
	{
//jlb    	V.Weapon.ImmediateStopFire();
    	V.Weapon.StopFire(0);
    	V.Weapon.StopFire(1);
	}

	if ( Physics == PHYS_Karma )
		return;

	DrivenVehicle	= None;
	bIgnoreForces	= false;
	bHardAttach	= false;
//jlb	bWaitForAnim	= false;
	bCanTeleport	= true;
	bCollideWorld	= true;
	PlayWaiting();
	//PrePivot = vect(0,0,0);

	if ( V != None )
		V.DetachDriver( Self );

	bPhysicsAnimUpdate = Default.bPhysicsAnimUpdate;
	SetCollision(True, True);

	if ( (Role == ROLE_Authority) && (Health > 0) )
	{
    	if ( !V.bRemoteControlled || V.bHideRemoteDriver )
        {
			Acceleration = vect(0, 0, 24000);
			SetPhysics(PHYS_Falling);
			SetBase(None);
			bHidden = false;
        }
	}

    bOwnerNoSee = default.bOwnerNoSee;

	if ( Weapon != None )
	{
		PendingWeapon = None;
		Weapon.BringUp();
	}
}

//***************************************
// Interface to Pawn's Controller

// return true if controlled by a Player (AI or human)
simulated function bool IsPlayerPawn()
{
	return ( (Controller != None) && Controller.bIsPlayer );
}

// return true if was controlled by a Player (AI or human)
simulated function bool WasPlayerPawn()
{
	return false;
}

// return true if controlled by a real live human
simulated function bool IsHumanControlled()
{
	if ( Controller != None )
		return Controller.bIsHumanPlayer;
	else
		return false;
}

// return true if controlled by local (not network) player
simulated event bool IsLocallyControlled()
{
	if ( Level.NetMode == NM_Standalone )
		return true;
	if ( Controller == None )
		return false;
	if ( PlayerController(Controller) == None )
		return true;

	return ( Viewport(PlayerController(Controller).Player) != None );
}

// return true if viewing this Pawn in first person pov. useful for determining what and where to spawn effects
simulated function bool IsFirstPerson()
{
    local PlayerController PC;

    PC = PlayerController(Controller);
    return ( PC != None && !PC.bBehindView && Viewport(PC.Player) != None );
}

// determine if this Pawn is facing some Actor, dotProduct is the value to compare
// against the dot product of the two vectors (i.e directly in front of the Pawn
// would be dotProduct=1.0, 30 degrees to the left or right of straight ahead
// (which is 60 degrees from left or right) would be 0.8660)
function bool IsPawnFacingActor(Actor Other, float dotProduct)
{
	local vector vRot, vDir;
	local float dotResult;

	vRot = Vector(Rotation);
	vDir = (Other.Location - Location);
	vDir = Normal(vDir);

	dotResult = vRot dot vDir;

	if (dotResult > dotProduct)
		return true;

	return false;
}

// determine if this Pawn is looking at some Actor, dotProduct is the value to compare
// against the dot product of the two vectors (i.e directly in front of the Pawn
// would be dotProduct=1.0, 30 degrees to the left or right of straight ahead
// (which is 60 degrees from left or right) would be 0.8660)
function bool IsPawnLookingAtActor(Actor Other, float dotProduct)
{
	local vector vRot, vDir;
	local float dotResult;

	vRot = Vector(GetViewRotation());
	vDir = (Other.Location - (Location + EyePosition()));
	vDir = Normal(vDir);

	dotResult = vRot dot vDir;

	if (dotResult > dotProduct)
		return true;

	return false;
}

simulated event rotator GetViewRotation()
{
	if ( Controller == None )
		return Rotation;
	return Controller.GetViewRotation();
}

simulated function SetViewRotation(rotator NewRotation )
{
	if ( Controller != None )
		Controller.SetRotation(NewRotation);
}

function bool InGodMode()
{
	return ( (Controller != None) && Controller.bGodMode );
}

// << GEARBOX/jmw:add - Demigod mode.
function bool InDemigodMode()
{
	return ( (Controller != None) && Controller.bDemigod );
}
// GEARBOX >>

function bool NearMoveTarget()
{
	if ( (Controller == None) || (Controller.MoveTarget == None) )
		return false;

	return ReachedDestination(Controller.MoveTarget);
}

simulated final function bool PressingFire()
{
	return ( (Controller != None) && (Controller.bFire != 0) );
}

simulated final function bool PressingAltFire()
{
	return ( (Controller != None) && (Controller.bAltFire != 0) );
}

simulated final function bool PressingMelee()
{
	return ( (Controller != None) && (Controller.bMeleeFire != 0) );
}

function ActorLite GetMoveTarget()
{
	if ( Controller == None )
		return None;

	return Controller.MoveTarget;
}

function SetMoveTarget(Actor NewTarget )
{
	if ( Controller != None )
		Controller.MoveTarget = NewTarget;
}

function bool LineOfSightTo(ActorLite Other)
{
	return ( (Controller != None) && Controller.LineOfSightTo(Other) );
}

function bool ApproveShot()
{
	// Override me.
	return true;
}

// << GEARBOX/jmw:add - FEATURE: Line-of-sight and peripheral vision checking for arbitrary point in space.
function bool CanSeeLocation(vector Loc)
{
	return ( (Controller != None) && Controller.CanSeeLocation(Loc) );
}
// GEARBOX >>

// Override me.
simulated function rotator AdjustAimNew(Ammunition FiredAmmunition, vector projStart, optional out int bSkipDoTrace )
{
		return Rotation;
}

function Actor ShootSpecial(Actor A)
{
	if ( !Controller.bCanDoSpecial || (Weapon == None) )
		return None;

	Controller.FireWeaponAt(A);
	Controller.bFire = 0;
	return A;
}

/* return a value (typically 0 to 1) adjusting Pawn's perceived strength if under some special influence (like berserk)
*/
function float AdjustedStrength()
{
	return 0;
}

function HandlePickup(Pickup pick)
{
	MakeNoise(0.2);
	if ( Controller != None )
		Controller.HandlePickup(pick);
}

function ReceiveLocalizedMessage( class<LocalMessage> Message, optional int Switch, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo RelatedPRI_2, optional Object OptionalObject )
{
	if ( PlayerController(Controller) != None )
		PlayerController(Controller).ReceiveLocalizedMessage( Message, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject );
}

event ClientMessage( coerce string S, optional Name Type )
{
	if ( PlayerController(Controller) != None )
		PlayerController(Controller).ClientMessage( S, Type );
}

function Trigger( actor Other, Pawn EventInstigator )
{
	if ( Controller != None )
		Controller.Trigger(Other, EventInstigator);
}

//***************************************

function bool CanTrigger(Trigger T)
{
	return true;
}

function CreateInventory(string InventoryClassName)
{
}

function Inventory CreateInventoryClass(class<Inventory> InventoryClass)
{
	return None;
}

function GiveWeapon(string aClassName )
{
	local class<Weapon> WeaponClass;
	local Weapon NewWeapon;

	WeaponClass = class<Weapon>(DynamicLoadObject(aClassName, class'Class'));

	if( FindInventoryType(WeaponClass) != None )
		return;
	newWeapon = Spawn(WeaponClass);
	if( newWeapon != None )
		newWeapon.GiveTo(self);
}

function SetDisplayProperties(ERenderStyle NewStyle, Material NewTexture, bool bLighting )
{
	Style = NewStyle;
	Texture = NewTexture;
	bUnlit = bLighting;
	if ( Weapon != None )
		Weapon.SetDisplayProperties(Style, Texture, bUnlit);

	if ( !bUpdatingDisplay && (Inventory != None) )
	{
		bUpdatingDisplay = true;
		Inventory.SetOwnerDisplay();
	}
	bUpdatingDisplay = false;
}

function SetDefaultDisplayProperties()
{
	Style = Default.Style;
	texture = Default.Texture;
	bUnlit = Default.bUnlit;
	if ( Weapon != None )
		Weapon.SetDefaultDisplayProperties();

	if ( !bUpdatingDisplay && (Inventory != None) )
	{
		bUpdatingDisplay = true;
		Inventory.SetOwnerDisplay();
	}
	bUpdatingDisplay = false;
}

function FinishedInterpolation()
{
	DropToGround();
}

function JumpOutOfWater(vector jumpDir)
{
	Falling();
	Velocity = jumpDir * WaterSpeed;
	Acceleration = jumpDir * AccelRate;
	velocity.Z = FMax(380,JumpZ); //set here so physics uses this for remainder of tick
	bUpAndOut = true;
}

/*
Modify velocity called by physics before applying new velocity
for this tick.

Velocity,Acceleration, etc. have been updated by the physics, but location hasn't
*/
simulated event ModifyVelocity(float DeltaTime, vector OldVelocity);

event FellOutOfWorld(eKillZType KillType)
{
	if ( Role < ROLE_Authority )
		return;
	if ( (Controller != None) && Controller.AvoidCertainDeath() )
		return;
	Health = -1;

	if( KillType == KILLZ_Lava)
		Died( None, class'FellLava', Location );
	else if(KillType == KILLZ_Suicide)
		Died( None, class'Fell', Location );
	else
	{
	SetPhysics(PHYS_None);
		Died( None, class'Fell', Location );
	}
}

/* ShouldCrouch()
Controller is requesting that Pawn crouch
*/
function ShouldCrouch(bool Crouch)
{
	bWantsToCrouch = Crouch;
}

function bool IsCrouching()
{
	// if not standing and not prone, then is crouching...
// GBX:PAD: Comment this out for now since we are removing prone temporarily and I just want to make absolutely
// sure it doesn't think it's in such a state
//	return ((bIsCrouched) && (nCrouchState != CrouchToProne) && (nCrouchState != StandToProne));
	return bIsCrouched;
}

function bool IsProne()
{
	// if not standing and crouch to prone or stand to prone, then prone...
// GBX:PAD: Comment this out for now since we are removing prone temporarily and I just want to make absolutely
// sure it doesn't think it's in such a state
//	return ((bIsCrouched) && ((nCrouchState == CrouchToProne) || (nCrouchState == StandToProne)));
	return false;
}

// Stub events called when physics actually allows crouch to begin or end
// use these for changing the animation (if script controlled)
event EndCrouch(float HeightAdjust)
{
	EyeHeight += HeightAdjust;
	OldZ -= HeightAdjust;
	BaseEyeHeight = Default.BaseEyeHeight;
}

event StartCrouch(float HeightAdjust)
{
	EyeHeight -= HeightAdjust;
	OldZ += HeightAdjust;
	BaseEyeHeight = FMin(0.8 * CrouchHeight, CrouchHeight - 10);
}

// GBX:PAD: Added to process ending or starting the prone state
// Stub events called when physics actually allows crouch to begin or end
// use these for changing the animation (if script controlled)
event EndProne(float HeightAdjust)
{
	EyeHeight -= HeightAdjust;
	OldZ += HeightAdjust;
	BaseEyeHeight = FMin(0.8 * CrouchHeight, CrouchHeight - 10);
}

event StartProne(float HeightAdjust)
{
	EyeHeight += HeightAdjust;
	OldZ -= HeightAdjust;
	BaseEyeHeight = FMin(0.8 * ProneHeight, ProneHeight - 10);
}

function RestartPlayer();
function AddVelocity( vector NewVelocity)
{
	if ( bIgnoreForces || (NewVelocity == vect(0,0,0)) )
		return;
	if ( (Physics == PHYS_Walking)
		|| (((Physics == PHYS_Ladder) || (Physics == PHYS_Spider)) && (NewVelocity.Z > Default.JumpZ)) )
		SetPhysics(PHYS_Falling);
	if ( (Velocity.Z > 380) && (NewVelocity.Z > 0) )
		NewVelocity.Z *= 0.5;
	Velocity += NewVelocity;
}

function KilledBy( Pawn EventInstigator )
{
	local Controller Killer;

	Health = 0;
	if ( EventInstigator != None )
		Killer = EventInstigator.Controller;
	Died( Killer, class'Suicided', Location );
}

function TakeFallingDamage()
{
	local float Shake, EffectiveSpeed;

	if (Velocity.Z < -0.5 * MaxFallSpeed)
	{
		if ( Role == ROLE_Authority )
		{
		    MakeNoise(1.0);
		    if (Velocity.Z < -1 * MaxFallSpeed)
		    {
			    EffectiveSpeed = Velocity.Z;
			    if ( TouchingWaterVolume() )
					EffectiveSpeed = FMin(0, EffectiveSpeed + 100);
			    if ( EffectiveSpeed < -1 * MaxFallSpeed )
				    TakeDamage(-100 * (EffectiveSpeed + MaxFallSpeed)/MaxFallSpeed, None, Location, vect(0,0,0), class'Fell');
		    }
		}
		if ( Controller != None )
		{
			Shake = FMin(1, -1 * Velocity.Z/MaxFallSpeed);
			Controller.ShakeView(0.175 + 0.1 * Shake, 850 * Shake, Shake * vect(0,0,1.5), 120000, vect(0,0,10), 1);
        }
	}
	else if (Velocity.Z < -1.4 * JumpZ)
		MakeNoise(0.5);
}

function ClientReStart()
{
	Velocity = vect(0,0,0);
	Acceleration = vect(0,0,0);
	BaseEyeHeight = Default.BaseEyeHeight;
	EyeHeight = BaseEyeHeight;
	PlayWaiting();
}

function ClientSetLocation( vector NewLocation, rotator NewRotation )
{
	if ( Controller != None )
		Controller.ClientSetLocation(NewLocation, NewRotation);
}

function ClientSetRotation( rotator NewRotation )
{
	if ( Controller != None )
		Controller.ClientSetRotation(NewRotation);
}

simulated function FaceRotation( rotator NewRotation, float DeltaTime )
{
	if ( Physics == PHYS_Ladder )
		SetRotation(OnLadder.Walldir);
	else
	{
		if ( (Physics == PHYS_Walking) || (Physics == PHYS_Falling) )
			NewRotation.Pitch = 0;
		SetRotation(NewRotation);
	}
}

function ClientDying(class<DamageType> DamageType, vector HitLocation)
{
	if ( Controller != None )
		Controller.ClientDying(DamageType, HitLocation);
}

function bool InCurrentCombo()
{
	return false;
}
//=============================================================================
// Inventory related functions.

// check before throwing
simulated function bool CanThrowWeapon()
{
    return (Weapon != None && Weapon.CanThrow());
}

// toss out a weapon
function TossWeapon(Vector TossVel)
{
	local Name BoneName;

	BoneName = GetWeaponBoneFor( Weapon );
	Weapon.Velocity = TossVel;
	Weapon.RotationRate.Pitch = 0;
	Weapon.RotationRate.Yaw = 16000 - Rand(32000);
	Weapon.RotationRate.Roll = 0;

	if( BoneName != '' )
	{
		Weapon.DropFrom( GetBoneCoords( BoneName ).origin );
	}
	else
	{
		Weapon.DropFrom( Location );
	}
}

// GEARBOX - toss out any item - 2004-05-10 JWS
function TossItem(Inventory inv, Vector TossVel)
{
	local Vector X,Y,Z;

	inv.Velocity = TossVel;
	GetAxes(Rotation,X,Y,Z);
//	inv.DropFrom(Location + 0.8 * CollisionRadius * X - 0.5 * CollisionRadius * Y);
	inv.DropFrom(Location);
}
// end GEARBOX - 2004-05-10 JWS

exec function SwitchToLastWeapon()
{
	if ( (Weapon != None) && (Weapon.OldWeapon != None) && Weapon.OldWeapon.HasAmmo() )
	{
		PendingWeapon = Weapon.OldWeapon;
		Weapon.PutDown();
	}
}

// The player/bot wants to select next item
exec function NextItem()
{
	if (SelectedItem==None) {
		SelectedItem = Inventory.SelectNext();
		Return;
	}
	if (SelectedItem.Inventory!=None)
		SelectedItem = SelectedItem.Inventory.SelectNext();
	else
		SelectedItem = Inventory.SelectNext();

	if ( SelectedItem == None )
		SelectedItem = Inventory.SelectNext();
}

// FindInventoryType()
// returns the inventory item of the requested class
// if it exists in this Pawn's inventory
function Inventory FindInventoryType( class DesiredClass )
{
	local Inventory Inv;
	local int Count;

	for( Inv=Inventory; Inv!=None; Inv=Inv.Inventory )
	{
		if ( Inv.class == DesiredClass )
			return Inv;
		Count++;
		if ( Count > 1000 )
			return None;
	}
	return None;
}

// Add Item to this Pawn's inventory.
// Returns true if successfully added, false if not.
function bool AddInventory( inventory NewItem )
{
	// Skip if already in the inventory.
	local inventory Inv;
	local actor Last;

	Last = self;

	// The item should not have been destroyed if we get here.
	if (NewItem ==None )
		log("tried to add none inventory to "$self);

	for( Inv=Inventory; Inv!=None; Inv=Inv.Inventory )
	{
		if( Inv == NewItem )
			return false;
		Last = Inv;
	}

	// Add to back of inventory chain (so minimizes net replication effect).
	NewItem.SetOwner(Self);
	NewItem.NetUpdateTime = Level.TimeSeconds - 1;
	NewItem.Inventory = None;
	Last.Inventory = NewItem;

	if ( Controller != None )
		Controller.NotifyAddInventory(NewItem);
	return true;
}

// Remove Item from this Pawn's inventory, if it exists.
function DeleteInventory( inventory Item )
{
	// If this item is in our inventory chain, unlink it.
	local actor Link;
	local int Count;

	if ( Item == Weapon )
	{
		Weapon.DetachFromPawn(self);
		Weapon = None;
	}
	if ( Item == SelectedItem )
		SelectedItem = None;
	for( Link = Self; Link!=None; Link=Link.Inventory )
	{
		if( Link.Inventory == Item )
		{
			Link.Inventory = Item.Inventory;
			Item.Inventory = None;
			Link.NetUpdateTime = Level.TimeSeconds - 1;
			Item.NetUpdateTime = Level.TimeSeconds - 1;
			break;
		}
		if ( Level.NetMode == NM_Client )
		{
			Count++;
			if ( Count > 1000 )
				break;
		}
	}
	Item.SetOwner(None);
}
// Just changed to pendingWeapon
function ChangedWeapon()
{
    local Weapon OldWeapon;

    ServerChangedWeapon(Weapon, PendingWeapon);

    if (Role < ROLE_Authority)
	{
        OldWeapon = Weapon;
        Weapon = PendingWeapon;
		PendingWeapon = None;

        if (Weapon != None)
        {
		    Weapon.BringUp(OldWeapon);
		}
    }

	bWeaponChange = true;
}

/*
// Just changed to pendingWeapon
function ChangedWeapon()
{
	local Weapon OldWeapon;

	OldWeapon = Weapon;

	if (Weapon == PendingWeapon)
	{
		if ( Weapon == None )
		{
			Controller.SwitchToBestWeapon();
			return;
		}
		else if ( Weapon.IsInState('DownWeapon') )
			Weapon.GotoState('Idle');
		PendingWeapon = None;
		ServerChangedWeapon(OldWeapon, Weapon);
		return;
	}
	if ( PendingWeapon == None )
		PendingWeapon = Weapon;

	Weapon = PendingWeapon;
	if ( (Weapon != None) && (Level.NetMode == NM_Client) )
	{
		Weapon.BringUp(OldWeapon);
	}
	PendingWeapon = None;
	Weapon.Instigator = self;
	ServerChangedWeapon(OldWeapon, Weapon);
	if ( Controller != None )
		Controller.ChangedWeapon();
}
*/


function name GetWeaponBoneFor(Inventory I)
{
	return 'righthand';
}

function name GetHolsterBoneFor(Inventory I)
{
	return 'righthand';
}

function ServerChangedWeapon(Weapon OldWeapon, Weapon NewWeapon)
{
    Weapon = NewWeapon;

    //if (PendingWeapon != None && Level.NetMode == NM_DedicatedServer)
    //    log("Warning: Server somehow got a pending weapon"@PendingWeapon);

    PendingWeapon = None;

	if ( OldWeapon != None )
	{
		OldWeapon.SetDefaultDisplayProperties();
		OldWeapon.DetachFromPawn(self);
        OldWeapon.GotoState('Hidden');
	}

	if ( Weapon != None )
	{
		Weapon.AttachToPawn(self);
		Weapon.BringUp(OldWeapon);
        PlayWeaponSwitch(NewWeapon);
	}
    Inventory.OwnerEvent('ChangedWeapon'); // tell inventory that weapon changed (in case any effect was being applied)
}

//==============
// Encroachment
event bool EncroachingOn( actor Other )
{
	if ( Other.bWorldGeometry )
		return true;

	if ( ((Controller == None) || !Controller.bIsPlayer || bWarping) && (Pawn(Other) != None) )
		return true;

	return false;
}

event EncroachedBy( actor Other )
{
	// Allow encroachment by Vehicles so they can push the Pawn out of the way
	if ( Pawn(Other) != None && Vehicle(Other) == None )
		gibbedBy(Other);
}

function gibbedBy(actor Other)
{
	if ( Role < ROLE_Authority )
		return;
	if ( Pawn(Other) != None )
		Died(Pawn(Other).Controller, class'DamTypeTelefragged', Location);
	else
		Died(None, class'Gibbed', Location);
}

//Base change - if new base is Pawn or decoration, damage based on relative mass and old velocity
// Also, non-players will jump off pawns immediately
function JumpOffPawn()
{
	Velocity += (100 + CollisionRadius) * VRand();
	Velocity.Z = 200 + CollisionHeight;
	SetPhysics(PHYS_Falling);
	bNoJumpAdjust = true;
	Controller.SetFall();
}

singular event BaseChange()
{
	local float decorMass;

	if ( bInterpolating )
		return;
	if ( (base == None) && (Physics == PHYS_None) )
		SetPhysics(PHYS_Falling);
	// Pawns can only set base to non-pawns, or pawns which specifically allow it.
	// Otherwise we do some damage and jump off.
	else if ( Pawn(Base) != None )
	{
		if ( !Pawn(Base).bCanBeBaseForPawns )
		{
			Base.TakeDamage( (1-Velocity.Z/400)* Mass/Base.Mass, Self,Location,0.5 * Velocity , class'Crushed');
			JumpOffPawn();
		}
	}
	else if ( (Decoration(Base) != None) && (Velocity.Z < -400) )
	{
		decorMass = FMax(Decoration(Base).Mass, 1);
		Base.TakeDamage((-2* Mass/decorMass * Velocity.Z/400), Self, Location, 0.5 * Velocity, class'Crushed');
	}
}

event UpdateEyeHeight( float DeltaTime )
{
	local float smooth, MaxEyeHeight;
	local float OldEyeHeight;
	local Actor HitActor;
	local vector HitLocation,HitNormal;

	if (Controller == None )
	{
		EyeHeight = 0;
		return;
	}
	if ( bTearOff )
	{
		EyeHeight = 0;
		bUpdateEyeHeight = false;
		return;
	}
	HitActor = trace(HitLocation,HitNormal,Location + (CollisionHeight + MAXSTEPHEIGHT + 14) * vect(0,0,1),
					Location + CollisionHeight * vect(0,0,1),true);
	if ( HitActor == None )
		MaxEyeHeight = CollisionHeight + MAXSTEPHEIGHT;
	else
		MaxEyeHeight = HitLocation.Z - Location.Z - 14;

	// smooth up/down stairs
	smooth = FMin(1.0, 10.0 * DeltaTime/Level.TimeDilation);
	If( Controller.WantsSmoothedView() )
	{
		OldEyeHeight = EyeHeight;
		EyeHeight = FClamp((EyeHeight - Location.Z + OldZ) * (1 - smooth) + BaseEyeHeight * smooth,
							-0.5 * CollisionHeight, MaxEyeheight);
	}
	else
	{
		bJustLanded = false;
		EyeHeight = FMin(EyeHeight * ( 1 - smooth) + BaseEyeHeight * smooth, MaxEyeHeight);
	}
	Controller.AdjustView(DeltaTime);
}

/* EyePosition()
Called by PlayerController to determine camera position in first person view.  Returns
the offset from the Pawn's location at which to place the camera
*/
simulated function vector EyePosition()
{
	return EyeHeight * vect(0,0,1) + WalkBob;
}

//=============================================================================

simulated event Destroyed()
{
	local Inventory Inv;
	local int i;

	if ( Controller != None )
		Controller.PawnDied(self);
	if ( Role < ROLE_Authority )
		return;

	//SDJ 2/27/2004: The client does not have the authority to destroy a player's inventory even after the player has died and had its role changed to ROLE_Authority.  Attempting to do so results in an infinite loop.
	if ( Level.NetMode != NM_Client )
	{
		while( Inventory != None )
		{
			Inv = Inventory;
			Inv.Destroy();
		}

		// see if this Pawn that we are about to destroy is in the Level.MoveTowardArray...
		for (i=Level.MoveTowardArray.Length-1; i >= 0; i--)
		{
			if (Level.MoveTowardArray[i].MyViewFocus == self)
				Level.MoveTowardArray[i].MyViewFocus = None;  // don't reference destroyed actors

			if (Level.MoveTowardArray[i].MyPawn == self)
				Level.MoveTowardArray.Remove( i, 1 );  // remove actors we are about to destroy
		}

		// see if this Pawn that we are about to destroy is in the Level.VehicleMoveTowardArray...
		for (i=Level.VehicleMoveTowardArray.Length-1; i >= 0; i--)
		{
			if (Level.VehicleMoveTowardArray[i].MyVehicle == self)
				Level.VehicleMoveTowardArray.Remove( i, 1 );  // remove actors we are about to destroy
		}
	}

	Instigator = None;  // prevent references to/in destroyed objects
	Weapon = None;
	Inventory = None;

	Super.Destroyed();
}

//=============================================================================
//
// Called immediately before gameplay begins.
//
event PreBeginPlay()
{
	Super.PreBeginPlay();
	Instigator = self;
	DesiredRotation = Rotation;
	if ( bDeleteMe )
		return;

	if ( BaseEyeHeight == 0 )
		BaseEyeHeight = 0.8 * CollisionHeight;
	EyeHeight = BaseEyeHeight;

	if ( menuname == "" )
		menuname = GetItemName(string(class));
}

event PostBeginPlay()
{
	local AIScript A;

	Super.PostBeginPlay();
	SplashTime = 0;
	SpawnTime = Level.TimeSeconds;
	EyeHeight = BaseEyeHeight;
	OldRotYaw = Rotation.Yaw;

	// automatically add controller to pawns which were placed in level
	// NOTE: pawns spawned during gameplay are not automatically possessed by a controller
	if ( Level.bStartup && (Health > 0) && !bDontPossess )
	{
		// check if I have an AI Script
		if ( AIScriptTag != '' )
		{
			ForEach AllActors(class'AIScript',A,AIScriptTag)
				break;
			// let the AIScript spawn and init my controller
			if ( A != None )
			{
				A.SpawnControllerFor(self);
				if ( Controller != None )
					return;
			}
		}
		if ( (ControllerClass != None) && (Controller == None) )
			Controller = spawn(ControllerClass);
		if ( Controller != None )
		{
			Controller.Possess(self);
			AIController(Controller).Skill += SkillModifier;
		}
	}
}

// called after PostBeginPlay on net client
simulated event PostNetBeginPlay()
{
	if ( Level.bDropDetail || (Level.DetailMode == DM_Low) )
		MaxLights = Min(4,MaxLights);
	if ( Role == ROLE_Authority )
		return;
	if ( Controller != None )
	{
		Controller.Pawn = self;
		if ( (PlayerController(Controller) != None)
			&& (PlayerController(Controller).ViewTarget == Controller) )
			PlayerController(Controller).SetViewTarget(self);
	}

	if ( Role == ROLE_AutonomousProxy )
		bUpdateEyeHeight = true;

	if ( (PlayerReplicationInfo != None)
		&& (PlayerReplicationInfo.Owner == None) )
		PlayerReplicationInfo.SetOwner(Controller);
	PlayWaiting();
}

simulated function SetMesh()
{
    if (Mesh != None)
        return;

	LinkMesh( default.mesh );
}

function SetMovementPhysics();

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
						Vector momentum, class<DamageType> damageType, optional name HitBoxName)
{
	local int actualDamage;
	local bool bAlreadyDead;
	local Controller Killer;

	if ( m_fDontTakeDamage )
	{
		return;
	}
	
	if ( damagetype == None )
	{
		if ( InstigatedBy != None )
		warn("No damagetype for damage by "$instigatedby$" with weapon "$InstigatedBy.Weapon);
		DamageType = class'DamageType';
	}

	if ( Role < ROLE_Authority )
	{
		return;
	}

	bAlreadyDead = (Health <= 0);

	if (Physics == PHYS_None)
		SetMovementPhysics();
	if (Physics == PHYS_Walking)
		momentum.Z = FMax(momentum.Z, 0.4 * VSize(momentum));
	if ( (instigatedBy == self)
		|| ((Controller != None) && (InstigatedBy != None) && (InstigatedBy.Controller != None) && InstigatedBy.Controller.SameTeamAs(Controller)) )
		momentum *= 0.6;
	momentum = momentum/Mass;

	actualDamage = Level.Game.ReduceDamage(Damage, self, instigatedBy, HitLocation, Momentum, DamageType);

	Health -= actualDamage;
	if ( HitLocation == vect(0,0,0) )
		HitLocation = Location;
	if ( bAlreadyDead )
	{
		Warn(self$" took regular damage "$damagetype$" from "$instigatedby$" while already dead at "$Level.TimeSeconds);
		ChunkUp(Rotation, DamageType);
		return;
	}

	PlayHit(actualDamage,InstigatedBy, hitLocation, damageType, Momentum);
	if ( Health <= 0 )
	{
		// Pawn died
		if ( instigatedBy != None )
			Killer = instigatedBy.GetKillerController();
		if ( bPhysicsAnimUpdate )
			TearOffMomentum = momentum;
		Died(Killer, damageType, HitLocation);
	}
	else
	{
		if ( (InstigatedBy != None) && (InstigatedBy != self) && (Controller != None)
			&& (InstigatedBy.Controller != None) && InstigatedBy.Controller.SameTeamAs(Controller) )
			Momentum *= 0.5;

		// GBX:PAD: Remove adding velocity from bullet hits for now because it doesn't look quite right
//		if (damageType.Name == 'gbxDamageExploded')
		if (damageType.Default.m_bExplosiveDamage && ( !bIsManningTurret || Health <= 0 ) )
			AddVelocity( momentum );
//		else
//		{
//			momentum.Z = 0;
//		}
		if ( Controller != None )
			Controller.NotifyTakeHit(instigatedBy, HitLocation, actualDamage, DamageType, Momentum);
	}
	MakeNoise(1.0);
}

function TeamInfo GetTeam()
{
	if ( PlayerReplicationInfo != None )
		return PlayerReplicationInfo.Team;
	return None;
}

function Controller GetKillerController()
{
	return Controller;
}

function Died(Controller Killer, class<DamageType> damageType, vector HitLocation)
{
    local Inventory Inv; // gam
	local Inventory InvNext; // GEARBOX - added so that multiplayer can drop game-important items on death 2004-05-10 JWS
    local Vector TossVel, VelVectRight, VelVectUp;

	Log(self $ " Pawn::Died() begin", 'JWS');

	if ( bDeleteMe || Level.bLevelChange )
		return; // already destroyed, or level is being cleaned up

	// mutator hook to prevent deaths
	// WARNING - don't prevent bot suicides - they suicide when really needed
	if ( Level.Game.PreventDeath(self, Killer, damageType, HitLocation) )
	{
		Health = max(Health, 1); //mutator should set this higher
		return;
	}
	Health = Min(0, Health);

    if (Weapon != None)
    {
		if ( Controller != None )
			Controller.LastPawnWeapon = Weapon.Class;
        Weapon.HolderDied();
		if (!bDontDropWeapon)
		{
			GetAxes(GetViewRotation(), TossVel, VelVectRight, VelVectUp);
//			VelVectRight = VelVectRight * (200.0 - (400.0 * FRand()));
			VelVectRight.Z = 200.0 + (100.0 * FRand());
//			TossVel = (TossVel * ((Velocity Dot TossVel) + (100 + (FRand() * 50)))) + VelVectRight;
			TossVel = TossVel * (Velocity Dot TossVel) + vect( 0, 0, 200 );
			TossWeapon(TossVel);
		}
    }

	// begin GEARBOX - added so that multiplayer can drop game-important items on death 2004-05-10 JWS
	Log(self $ " Pawn::Died() scanning Inventory", 'JWS');

	for ( Inv=Inventory; Inv!=None; Inv=InvNext )
	{
		InvNext = Inv.Inventory;

		Log(self $ " Pawn::Died() found Inv=" $ Inv $ " Inv.bDropOnPawnDeath=" $ Inv.bDropOnPawnDeath, 'JWS');

		if (Inv.bDropOnPawnDeath)
		{
			TossVel = Vect(0,0,0);
//	        TossVel = (Vector(GetViewRotation());)
//		    TossVel = TossVel * ((Velocity Dot TossVel) + 500) + Vect(0,0,200);

			Log(self $ " Pawn::Died() tossing " $ Inv $ " Inv.Inventory with TossVel= " $ TossVel, 'JWS');

			TossItem(Inv, TossVel);
		}
	}

	Inv = None;
	// end GEARBOX - 2004-05-10 JWS

	if ( Controller != None )
	{
		Controller.WasKilledBy(Killer);
		Level.Game.Killed(Killer, Controller, self, damageType);
	}
	else
		Level.Game.Killed(Killer, Controller(Owner), self, damageType);

	if ( Killer != None )
		TriggerEvent(Event, self, Killer.Pawn);
	else
		TriggerEvent(Event, self, None);

	Velocity.Z *= 1.3;
	if ( IsHumanControlled() )
		PlayerController(Controller).ForceDeathUpdate();

// never GIB!!! - jlb 3/18/2003
//    if ( (DamageType != None) && DamageType.default.bAlwaysGibs )
//		ChunkUp( Rotation, DamageType );
//	else
//	{
		PlayDying(DamageType, HitLocation);
		if ( Level.Game.bGameEnded )
			return;
		if ( !bPhysicsAnimUpdate && !IsLocallyControlled() )
			ClientDying(DamageType, HitLocation);
//	}

    // gam --- Hasten GC
	//SDJ 8/19/2004: The client does not have the authority to destroy a player's inventory even after the player has died and had its role changed to ROLE_Authority.  Attempting to do so results in an infinite loop.
	if ( Level.NetMode != NM_Client )
	{
		while( Inventory != None )
		{
			Inv = Inventory;
			Inv.Destroy();
		}
	}

    // --- gam

	Log(self $ " Pawn::Died() end", 'JWS');
}

function bool Gibbed(class<DamageType> damageType)
{
	if ( damageType.default.GibModifier == 0 )
		return false;
	if ( damageType.default.GibModifier >= 100 )
		return true;
	if ( (Health < -80) || ((Health < -40) && (FRand() < 0.6)) )
		return true;
	return false;
}

event Falling()
{
	//SetPhysics(PHYS_Falling); //Note - physics changes type to PHYS_Falling by default
	if ( Controller != None )
		Controller.SetFall();
}

event HitWall(vector HitLocation, vector HitNormal, actor Wall);

event Landed(vector HitLocation, vector HitNormal)
{
	LandBob = FMin(50, 0.055 * Velocity.Z);
	//TakeFallingDamage();  //NAC: removed these two lines to get rid of falling damage entirely.
	//if ( Health > 0 )

	PlayLanded(Velocity.Z);
	bJustLanded = true;
}

event HeadVolumeChange(PhysicsVolume newHeadVolume)
{
	if ( (Level.NetMode == NM_Client) || (Controller == None) )
		return;
	if ( HeadVolume.bWaterVolume )
	{
		if (!newHeadVolume.bWaterVolume)
		{
			BreathTime = -1.0;
		}
	}
	else if ( newHeadVolume.bWaterVolume )
		BreathTime = UnderWaterTime;
}

function bool TouchingWaterVolume()
{
	local PhysicsVolume V;

	ForEach TouchingActors(class'PhysicsVolume',V)
		if ( V.bWaterVolume )
			return true;

	return false;
}

//Pain timer just expired.
//Check what zone I'm in (and which parts are)
//based on that cause damage, and reset BreathTime

function bool IsInPain()
{
	local PhysicsVolume V;

	ForEach TouchingActors(class'PhysicsVolume',V)
		if ( V.bPainCausing && (V.DamageType != ReducedDamageType)
			&& (V.DamagePerSec > 0) )
			return true;
	return false;
}

event BreathTimer()
{
	if ( (Health < 0) || (Level.NetMode == NM_Client) )
		return;
	TakeDrowningDamage();
	if ( Health > 0 )
		BreathTime = 2.0;
}

function TakeDrowningDamage();

function bool CheckWaterJump(out vector WallNormal)
{
	local actor HitActor;
	local vector HitLocation, HitNormal, checkpoint, start, checkNorm, Extent;

	checkpoint = vector(Rotation);
	checkpoint.Z = 0.0;
	checkNorm = Normal(checkpoint);
	checkPoint = Location + CollisionRadius * checkNorm;
	Extent = CollisionRadius * vect(1,1,0);
	Extent.Z = CollisionHeight;
	HitActor = Trace(HitLocation, HitNormal, checkpoint, Location, true, Extent);
	if ( (HitActor != None) && (Pawn(HitActor) == None) )
	{
		WallNormal = -1 * HitNormal;
		start = Location;
		start.Z += 1.1 * MAXSTEPHEIGHT;
		checkPoint = start + 2 * CollisionRadius * checkNorm;
		HitActor = Trace(HitLocation, HitNormal, checkpoint, start, true);
		if (HitActor == None)
			return true;
	}

	return false;
}

function DoDoubleJump( bool bUpdating );
function bool CanDoubleJump();

function UpdateRocketAcceleration(float DeltaTime, float YawChange, float PitchChange);

function bool Dodge(eDoubleClickDir DoubleClickMove)
{
	return false;
}

//Player Jumped
function bool DoJump( bool bUpdating )
{
	if ( ((Physics == PHYS_Walking) || (Physics == PHYS_Ladder) || (Physics == PHYS_Spider)) )
	{
		if ( Role == ROLE_Authority )
		{
			if ( (Level.Game != None) && (Level.Game.GameDifficulty > 2) )
				MakeNoise(0.1 * Level.Game.GameDifficulty);
			if ( bCountJumps && (Inventory != None) )
				Inventory.OwnerEvent('Jumped');
		}

		if ( Physics == PHYS_Spider )
			Velocity = JumpZ * Floor;
		else if ( Physics == PHYS_Ladder )
			Velocity.Z = 0;
		// GBX:PAD: I've added the multiplication of m_flJumpEndurance here to limit now high one can jump if they've
		// already jumped before.
		else if ( bIsWalking )
		{
			Velocity.Z = Default.MinJumpZ + ((Default.JumpZ - Default.MinJumpZ) * m_flJumpEndurance);
			log(self$".DoJump1( "$bUpdating$" ) - "$Default.JumpZ$" - "$m_flJumpEndurance$" - "$Base.Velocity.Z);
		}
		else
		{
			Velocity.Z = MinJumpZ + ((JumpZ - MinJumpZ) * m_flJumpEndurance);
			log(self$".DoJump2( "$bUpdating$" ) - "$JumpZ$" - "$m_flJumpEndurance$" - "$Base.Velocity.Z);
		}
				
		if ( (Base != None) && !Base.bWorldGeometry )
			Velocity.Z += Base.Velocity.Z;
		SetPhysics(PHYS_Falling);

		// GEARBOX: SJP - uncrouch if crouched after a jump
		if( bIsCrouched )
			ShouldCrouch( false );

        return true;
	}
    return false;
}

/* PlayMoverHitSound()
Mover Hit me, play appropriate sound if any
*/
function PlayMoverHitSound();

function PlayDyingSound();

function bool IsHeadshot(vector HitLocation)
{
	return (HitLocation.Z > Location.Z + (0.7 * CollisionHeight));
}

simulated function vector GetLocationAsIfStanding()
{
	// Returns the location of the bottom of the pawn's feet.

	return Location - ( vect(0,0,1) * ( CollisionHeight - default.CollisionHeight ));
}

function PlayHit(float Damage, Pawn InstigatedBy, vector HitLocation, class<DamageType> damageType, vector Momentum)
{
	local vector BloodOffset, Mo, HitNormal;
	local class<Effects> DesiredEffect;
	local class<Emitter> DesiredEmitter;
	local class<Actor> BloodDecalClass;
	local vector WallHit, WallNormal;
	local Actor WallActor;
	local vector v1, v2;
	local vector bloodNormal;
	local Emitter BloodEmitter;
	local BloodEffectEmitter aBloodEffectEmitter;

	//log( self$ " Pawn::PlayHit() InstigatedBy="$InstigatedBy );

	if ( (Damage <= 0) && ((Controller == None) || !Controller.bGodMode) )
		return;

	v1 = HitLocation;
	v2 = Location;
	v2.Z = HitLocation.Z;

	HitNormal = Normal(v1 - v2);

	//DHW+ -- This calculates the vector used by the trace to see what wall the blood splatter should be on.
	//     -- Basically it is just the vector formed by the gun that fired the shot and the point where the shot hit
	bloodNormal = Normal(InstigatedBy.Weapon.GetMuzzleLocationWorld() - HitLocation);
	//DHW-

	if (Damage > DamageType.Default.DamageThreshold) //spawn some/lots of blood
	{
		// Create the server version here, the clients will create their blood decal as part of the emitter effect
		BloodDecalClass = DamageType.static.GetPawnBloodDecal(HitLocation, Damage, Momentum, self, (Level.bDropDetail || Level.DetailMode == DM_Low));

		if (BloodDecalClass != None)
		{
			//DHW+ -- changed the end point of the trace funtion so that it doesn't point straight down
			//     -- Note: the magic number 400 was changed as the distance for blood splatters just didn't feel right.
		    WallActor = Trace(WallHit, WallNormal, Location + bloodNormal*-400, Location, false);
			//DHW -
			if (WallActor != None)
			{
			    //log( self$ " Pawn::PlayHit() spawning BloodDecalClass="$BloodDecalClass$" at "$WallHit );
				spawn(BloodDecalClass,self,,WallHit + 5 * (WallNormal + VRand()), rotator(-WallNormal));
			}
		}

		// Play any set effect
		if ( EffectIsRelevant(Location,true) )
		{
			DesiredEffect = DamageType.static.GetPawnDamageEffect(HitLocation, Damage, Momentum, self, (Level.bDropDetail || Level.DetailMode == DM_Low));

			if ( DesiredEffect != None )
			{
				BloodOffset = 0.2 * CollisionRadius * HitNormal;
				BloodOffset.Z = BloodOffset.Z * 0.5;

				Mo = Momentum;
				if ( Mo.Z > 0 )
					Mo.Z *= 0.5;
				spawn(DesiredEffect,self,,HitLocation + BloodOffset, rotator(Mo));
			}

			// Spawn any preset emitter

			if (IsHeadshot(HitLocation))
			{
				DesiredEmitter = DamageType.Static.GetPawnDamageHeadshotEmitter(HitLocation, Damage, Momentum, self, (Level.bDropDetail || Level.DetailMode == DM_Low));
				if (DesiredEmitter != None)
				{
					//log( self$ " Pawn::PlayHit() spawning headshot emitter="$DesiredEmitter$" at "$HitLocation$ "HitDir="$bloodNormal );
					BloodEmitter = spawn(DesiredEmitter,,,HitLocation, Rotator(bloodNormal));
				}
			}
			else
			{
				DesiredEmitter = DamageType.Static.GetPawnDamageEmitter(HitLocation, Damage, Momentum, self, (Level.bDropDetail || Level.DetailMode == DM_Low));
				if (DesiredEmitter != None)
				{
					//log( self$ " Pawn::PlayHit() spawning non-headshot emitter="$DesiredEmitter$" at "$HitLocation$ "HitDir="$bloodNormal );
					BloodEmitter = spawn(DesiredEmitter,,,HitLocation, Rotator(bloodNormal));
				}
			}

			if ( (BloodEmitter != None) && (BloodEffectEmitter(BloodEmitter) != None) )
			{
				aBloodEffectEmitter = BloodEffectEmitter( BloodEmitter );
				
				//log( self$ " Pawn::PlayHit() setting HitDir to "$bloodNormal );
				aBloodEffectEmitter.HitX = bloodNormal.X;
				aBloodEffectEmitter.HitY = bloodNormal.Y;
				aBloodEffectEmitter.HitZ = bloodNormal.Z;
			}
		}
	}
	else
	{
		// spawn a tiny amount of blood...
		DesiredEmitter = DamageType.Static.GetPawnDamageLittleEmitter(HitLocation, Damage, Momentum, self, (Level.bDropDetail || Level.DetailMode == DM_Low));
		if (DesiredEmitter != None)
			spawn(DesiredEmitter,,,HitLocation+HitNormal, Rotator(HitNormal));
	}

	if ( Health <= 0 )
	{
		if ( PhysicsVolume.bDestructive && (PhysicsVolume.ExitActor != None) )
			Spawn(PhysicsVolume.ExitActor);
		return;
	}

	if ( Level.TimeSeconds - LastPainTime > 0.1 )
	{
		PlayTakeHit(HitLocation,Damage,damageType);
		LastPainTime = Level.TimeSeconds;
	}
}

/*
Pawn was killed - detach any controller, and die
*/

// blow up into little pieces (implemented in subclass)

simulated function ChunkUp( Rotator HitRotation, class<DamageType> D )
{
	if ( (Level.NetMode != NM_Client) && (Controller != None) )
	{
		if ( Controller.bIsPlayer )
			Controller.PawnDied(self);
		else
			Controller.Destroy();
	}
	destroy();
}

State Dying
{
ignores Trigger, Bump, HitWall, HeadVolumeChange, PhysicsVolumeChange, Falling, BreathTimer;

	event ChangeAnimation() {}
	event StopPlayFiring() {}
	function PlayFiring(float Rate, int FiringMode) {}
	function PlayWeaponSwitch(Weapon NewWeapon) {}
	function PlayTakeHit(vector HitLoc, int Damage, class<DamageType> damageType) {}
	simulated function PlayNextAnimation() {}

	function Died(Controller Killer, class<DamageType> damageType, vector HitLocation)
	{
	}

	event FellOutOfWorld(eKillZType KillType)
	{
		if(KillType == KILLZ_Lava || KillType == KILLZ_Suicide )
			return;

		Destroy();
	}

	function Timer()
	{
		if ( !PlayerCanSeeMe() || Level.Game.bDestroyVisibleDeadBodies )
			Destroy();
		else
			SetTimer(2.0, false);
	}

	function Landed(vector HitLocation, vector HitNormal)
	{
		local rotator finalRot;

		LandBob = FMin(50, 0.055 * Velocity.Z);
		if( Velocity.Z < -500 )
			TakeDamage( (1-Velocity.Z/30),Instigator,Location,vect(0,0,0) , class'Crushed');

		finalRot = Rotation;
		finalRot.Roll = 0;
		finalRot.Pitch = 0;
		setRotation(finalRot);
		SetPhysics(PHYS_None);
		SetCollision(true, false, false);

		if ( !IsAnimating(0) )
			LieStill();
	}

	/* ReduceCylinder() made obsolete by ragdoll deaths */
	function ReduceCylinder()
	{
		SetCollision(false, false, false);
	}

	function LandThump()
	{
		// animation notify - play sound if actually landed, and animation also shows it
		if ( Physics == PHYS_None)
			bThumped = true;
	}

	event AnimEnd(int Channel)
	{
		if ( Channel != 0 )
			return;
		if ( Physics == PHYS_None )
			LieStill();
		else if ( PhysicsVolume.bWaterVolume )
		{
			//-BB Fix so that characters won't fall through world while in water
			bThumped = true;
			SetCollision(true, false, false);	
			//LieStill();
		}
	}

	function LieStill()
	{
		if ( !bThumped )
			LandThump();
		SetCollision(false, false, false);
	}

	singular function BaseChange()
	{
		if( base == None )
			SetPhysics(PHYS_Falling);
		else if ( Pawn(base) != None ) // don't let corpse ride around on someone's head
        	ChunkUp( Rotation, class'Fell' );
	}

	function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
							Vector momentum, class<DamageType> damageType, optional name HitBoxName)
	{
		SetPhysics(PHYS_Falling);
		if ( (Physics == PHYS_None) && (Momentum.Z < 0) )
			Momentum.Z *= -1;
		Velocity += 3 * momentum/(Mass + 200);
		if ( bInvulnerableBody )
			return;
		Damage *= DamageType.Default.GibModifier;
		Health -=Damage;
		if ( ((Damage > 30) || !IsAnimating()) && (Health < -80) )
        	ChunkUp( Rotation, DamageType );
	}

	function BeginState()
	{
		if ( (LastStartSpot != None) && (LastStartTime - Level.TimeSeconds < 6) )
			LastStartSpot.LastSpawnCampTime = Level.TimeSeconds;
		if ( bTearOff && (Level.NetMode == NM_DedicatedServer) )
			LifeSpan = 1.0;
		else
			SetTimer(Level.Game.DestroyDeadBodyTimer, false);
		SetPhysics(PHYS_Falling);
		bInvulnerableBody = true;
		if ( Controller != None )
		{
			if ( Controller.bIsPlayer )
				Controller.PawnDied(self);
			else
				Controller.Destroy();
		}
	}

Begin:
	Sleep(0.15);
	bInvulnerableBody = false;
	PlayDyingSound();
}

//=============================================================================
// Animation interface for controllers

simulated event SetAnimAction(name NewAction);

/* PlayXXX() function called by controller to play transient animation actions
*/
simulated event PlayDying(class<DamageType> DamageType, vector HitLoc)
{
	AmbientSound = None;
	GotoState('Dying');
	if ( bPhysicsAnimUpdate )
	{
		bReplicateMovement = false;
		bTearOff = true;
		Velocity += TearOffMomentum;
		SetPhysics(PHYS_Falling);
	}
	bPlayedDeath = true;
}

simulated function PlayFiring(float Rate, int FiringMode);
simulated function PlayMelee(int MeleeMode);
simulated function PlayReload(int ReloadMode);
simulated function PlayThrow(int ReloadMode);
simulated function PlayDeploy(int ReloadMode);
simulated function PlayHolster(int ReloadMode);

function PlayWeaponSwitch(Weapon NewWeapon);
simulated event StopPlayFiring()
{
	bSteadyFiring = false;
}

function PlayTakeHit(vector HitLoc, int Damage, class<DamageType> damageType)
{
	local Sound DesiredSound;

	if (Damage==0)
		return;
	//
	// Play a hit sound according to the DamageType

 	DesiredSound = DamageType.Static.GetPawnDamageSound();
	if (DesiredSound != None)
		PlayOwnedSound(DesiredSound,SLOT_Pain,0.5,false,500.0);
}

//=============================================================================
// Pawn internal animation functions

simulated event ChangeAnimation()
{
	if ( (Controller != None) && Controller.bControlAnimations )
		return;
	// player animation - set up new idle and moving animations
	PlayWaiting();
	PlayMoving();
}

simulated event AnimEnd(int Channel)
{
	if ( Channel == 0 )
		PlayWaiting();
}

// Animation group checks (usually implemented in subclass)

function bool CannotJumpNow()
{
	return false;
}

simulated event PlayJump();
simulated event PlayFalling();
simulated function PlayMoving();
simulated function PlayWaiting( optional bool bSkipTween );

function PlayLanded(float impactVel)
{
	if ( !bPhysicsAnimUpdate )
		PlayLandingAnimation(impactvel);
}

simulated event PlayLandingAnimation(float ImpactVel);

function PlayVictoryAnimation();

function Vehicle GetVehicleBase()
{
	return Vehicle(Base);
}

function HoldCarriedObject(CarriedObject O, name AttachmentBone);

// amb ---
simulated function float RateWeapon(Weapon w)
{
    if (Controller != None)
        return Controller.RateWeapon(w);
    else
        return 0.0;
}

simulated function bool IsControlled()
{
    return Controller != None;
}
// --- amb

event RotateTurret( Rotator Rot )
{
	// Engine calls this event when a turret weapon manned by this Pawn
	// needs to be rotated.
	//
	// Subclasses should override this if using turret weapons.
}

event Vector GetTurretViewOrigin()
{
	// Engine calls this event to determine a turret weapon's
	// "barrel origin" point is so that the rotator that it passes to RotateTurret()
	// will be offset from the proper spot.
	//
	// For most turrets, the Pawn's Location will suffice.
	//
	return Location;
}

// GBX:PAD: Put in here to provide a generic call to set the movement array elements.
simulated function SetMovementAnims( name nmForward, name nmBack, name nmLeft, name nmRight, name nmTurnLeft, name nmTurnRight )
{
	TurnLeftAnim = nmTurnLeft;
	TurnRightAnim = nmTurnRight;

	MovementAnims[0] = nmForward;
	MovementAnims[2] = nmLeft;
	MovementAnims[1] = nmBack;
	MovementAnims[3] = nmRight;
}

// GBX:PAD: Put this here to provide a simple test for if a character is walking or running.
simulated function bool IsMoving()
{
	return ((Acceleration.X != 0) || (Acceleration.Y != 0) || (Velocity.X != 0) || (Velocity.Y != 0) || (Velocity.Z != 0));
}
/*
simulated event VelocitySetToCreeping( float flVelocity )
{
	log(self$".VelocitySetToCreeping( "$flVelocity$" )", 'pad');
	bIsCreeping = true;
	bIsWalking = false;
}
*/
simulated event VelocitySetToWalking( float flVelocity )
{
//	if (WalkVelocityCount <= WALK_VELOCITY_COUNT_THRESHOLD)
//	{
//		WalkVelocityCount++;
//		return;
//	}

	if (WalkVelocityTime == 0.0f)
	{
		WalkVelocityTime = Level.TimeSeconds;
		return;
	}
	else if ((Level.TimeSeconds - WalkVelocityTime) < 1.0f)
	{
		return;
	}
	
//	bIsCreeping = false;
	if (!bIsWalking && (flVelocity > 0.0))
	{
		bIsWalking = true;
		// GBX:PAD: This should hopefully not cause any side effects.  Essentially what this fixes is that the changeanimation
		// event checks to see if the controller controls animations, and if so it blows off calling PlayWaiting and PlayMoving.
		// Unfortunately, this means a scripted guy will never automatically switch its movement animations.  So putting this here
		// forces the switch.
		PlayMoving();
		WalkVelocityTime = 0.0f;
	}
}

simulated event VelocitySetToRunning( float flVelocity )
{
//	bIsCreeping = false;
	if (bIsWalking)
	{
		bIsWalking = false;
		// GBX:PAD: This should hopefully not cause any side effects.  Essentially what this fixes is that the changeanimation
		// event checks to see if the controller controls animations, and if so it blows off calling PlayWaiting and PlayMoving.
		// Unfortunately, this means a scripted guy will never automatically switch its movement animations.  So putting this here
		// forces the switch.
		PlayMoving();
		WalkVelocityCount = 0;
	}
}

// SJP: Return the velocity of the Pawn as a percentage of max speed
function float GetRelativeVelocity()
{
	return VSize(Velocity) / GroundSpeed;
}

simulated function Rotator TorsoViewRotation();

simulated event bool SameTeamAs(Pawn other)
{
	if (PawnTeam == TEAM_None)
		return true;

	if (other == None)
		return true;

	if ((other.PawnTeam == TEAM_None) || (other.PawnTeam == PawnTeam))
		return true;

	return false;
}

// Returns an angle, in degress, of the current view rotation yaw to the location of a given location.  0 - 360, clockwise.
function float GetFacingAngleToLocation( Vector otherLoc )
{
	local Vector RotationVector, fVector;
	local float fAngle;

	RotationVector = Vector( GetViewRotation() );
	fVector = Normal( otherLoc - Location );

	fAngle = ACos(fVector Dot RotationVector) * 57.2957795; // 180/Pi ~= 57.2957795

	if( (RotationVector Cross fVector).Z < 0.0 )
		fAngle = 360.0 - fAngle;

	return fAngle;
}

simulated function bool DisarmWeapon( name BoneName )
{
	return false;
}

simulated function bool RearmWeapon( name BoneName )
{
	return false;
}

simulated event PostRespawnPlay()
{
	Super.PostRespawnPlay();

	bHidden = false;	
	bCanBeDamaged = true;
	bShouldBaseAtStartup = true;
	bInitializeAnimation = false;
	m_fDispositionAnimPlaying = false;
}

simulated function bool CanToggleWeapon();

simulated function Pawn GetPlayerLeader()
{
	return None;
}

simulated function int GetFireTeamType()
{
	return 3;
}

defaultproperties
{
	bCanBeDamaged=true
	 bNoRepMesh=true
	 bJumpCapable=true
 	 bCanJump=true
	 bCanWalk=true
	 bCanSwim=false
	 bCanFly=false
	 bUpdateSimulatedPosition=true
	 BaseEyeHeight=+00064.000000
     EyeHeight=+00054.000000
     CollisionRadius=+00034.000000
     CollisionHeight=+00078.000000
     GroundSpeed=+00600.000000
     AirSpeed=+00600.000000
     WaterSpeed=+00300.000000
     AccelRate=+02048.000000
	 DecelRate=+00256.000000
     JumpZ=+00420.000000
     MinJumpZ=+00200.000000
	 MaxFallSpeed=+1200.0
	 DrawType=DT_Mesh
	 bLOSHearing=true
	 HearingThreshold=+2800.0
     Health=100
     Visibility=128
	 LadderSpeed=+200.0
     noise1time=-00010.000000
     noise2time=-00010.000000
     AvgPhysicsTime=+00000.100000
     SoundDampening=+00001.000000
     DamageScaling=+00001.000000
     bDirectional=True
     bCanTeleport=True
	 bStasis=True
     SoundRadius=60
	 SoundVolume=255
     bCollideActors=True
     bCollideWorld=True
     bBlockActors=True
     bBlockPlayers=True
     bProjTarget=True
     bRotateToDesired=True
	 bCanCrouch=False
     RotationRate=(Pitch=4096,Yaw=20000,Roll=3072)
	 Texture=Texture'Engine.S_Pawn'
     RemoteRole=ROLE_SimulatedProxy
     NetPriority=+00002.000000
	 AirControl=+0.05
	 ControllerClass=class'AIController'
	 CrouchHeight=+40.0
	 CrouchRadius=+28.0
	 ProneHeight=+24.0
	 ProneRadius=+28.0
     MaxDesiredSpeed=+00001.000000
     DesiredSpeed=+00001.000000
 	 LandMovementState=PlayerWalking
	 WaterMovementState=PlayerSwimming
	 SightRadius=+05000.000000
	 bOwnerNoSee=true
	 bAcceptsProjectors=True
	 BlendChangeTime=0.25
	 WalkingPct=+0.5
	 CrouchedPct=+0.4
	 SprintPct=+2.0
	 LimpingPct=0.7
//	 CreepingThreshold=+0.25
	 WalkingThreshold=+0.5
	 CrouchedThreshold=+0.75
	 StrafeThreshold=+0.6
	 BackwardThreshold=+0.6
	 bTravel=true
	 BaseMovementRate=+525.0
	 ForwardStrafeBias=+0.0
	 BackwardStrafeBias=+0.0
	 bShouldBaseAtStartup=true
     Bob=0.0080
	ZoomBob=0.1
	 bDisturbFluidSurface=true
	 bBlockKarma=False
	 bWeaponBob=true
	 bUseCompressedPosition=true
	 HeadScale=+1.0
	kick_zoom_active=False
	kick_zooming_out=False
	 bNextCrouchState=true

	MinCrouchToggleInterval=0.0

	m_flEncumberance=1.0
	m_fCanSprint=true
	PawnTeam=TEAM_None

	m_flLegScale=1.0

	m_flJumpEndurance=1.0
	
	bOpaqueForSituationalAwarenessView=true

	bAlphaFogable=True
    bAlphaFogBlend=true
    
    bProjFlag_LevelShadow=False

	m_flMinForwardLerpPerSec=2.0
	m_flMinLeftLerpPerSec=2.0

	m_fLerpMoveAnim=False
}
