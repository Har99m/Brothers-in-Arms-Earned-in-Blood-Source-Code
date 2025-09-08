//=============================================================================
// Controller, the base class of players or AI.
//
// Controllers are non-physical actors that can be attached to a Pawn to control
// its actions.  PlayerControllers are used by human players to control pawns, while
// AIControFllers implement the artificial intelligence for the pawns they control.
// Controllers take control of a Pawn using their Possess() method, and relinquish
// control of the Pawn by calling UnPossess().
//
// Controllers receive notifications for many of the events occuring for the Pawn they
// are controlling.  This gives the controller the opportunity to implement the behavior
// in response to this event, intercepting the event and superceding the Pawn's default
// behavior.
//
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class Controller extends Actor
	native
	nativereplication
	abstract;



var Pawn Pawn;

var const int		PlayerNum;			// The player number - per-match player number.

var float			WeaponAccuracyModifierSP_Novice;
var float			WeaponAccuracyModifierSP_Interm;
var float			WeaponAccuracyModifierSP_Advanced;
var float			WeaponAccuracyModifierSP_Veteran;

var		float		SightCounter;		// Used to keep track of when to check player visibility
var		float		FovAngle;			// X field of view angle in degrees, usually 90.
var globalconfig float	Handedness;
var		bool        bIsPlayer;			// Pawn is a player or a player-bot.
var		bool		bGodMode;			// cheat - when true, can't be killed or hurt
var		bool		bGodAllies;			// cheat - when true, player's allies can't be killed or hurt
var		bool		bDemigod;			// GEARBOX/jmw:add - pawns in "Demigod" mode take damage but won't go below 0 health.
var		bool		bIsHumanPlayer;		// Pawn is controlled by a human player, not AI


//AI flags
var const bool		bLOSflag;			// used for alternating LineOfSight traces
var		bool		bAdvancedTactics;	// serpentine movement between pathnodes
var		bool		bCanOpenDoors;
var		bool		bCanDoSpecial;
var		bool		bAdjusting;			// adjusting around obstacle
var		bool		bPreparingMove;		// set true while Pawn sets up for a latent move
var		bool		bControlAnimations;	// take control of animations from Pawn (don't let Pawn play animations based on notifications)
var		bool		bEnemyInfoValid;	// false when change enemy, true when LastSeenPos etc updated
var		bool		bNotifyApex;		// event NotifyJumpApex() when at apex of jump
var		bool		bUsePlayerHearing;
var		bool		bJumpOverWall;		// true when jumping to clear obstacle
var		bool		bEnemyAcquired;
var		bool		bSoaking;			// pause and focus on this bot if it encounters a problem
var		bool		bHuntPlayer;		// hunting player
var		bool		bAllowedToTranslocate;
var		bool		bAllowedToImpactJump;

// Input buttons.
var input byte
	bMeleeFire, bRun, bDuck, bFire, bAltFire, bHoldBreath;

var		vector		AdjustLoc;			// location to move to while adjusting around obstacle

var const Controller	nextController; // chained Controller list

var		float 		Stimulus;			// Strength of stimulus - Set when stimulus happens

// Navigation AI
var 	float		MoveTimer;
var 	ActorLite	MoveTarget;		// actor being moved toward
var		vector	 	Destination;	// location being moved toward
var	 	vector		FocalPoint;		// location being looked at
var		ActorLite	Focus;			// actor being looked at
var		Mover		PendingMover;	// mover Pawn is waiting for to complete its move
var		ActorLite	GoalList[4];	// used by navigation AI - list of intermediate goals
var NavigationPoint home;			// set when begin play, used for retreating and attitude checks
var	 	float		MinHitWall;		// Minimum HitNormal dot Velocity.Normal to get a HitWall event from the physics
var		float		RespawnPredictionTime;	// how far ahead to predict respawns when looking for inventory
var		int			AcquisitionYawRate;

// Enemy information
var	 	Pawn    	Enemy;
var		Actor		Target;
var		vector		LastSeenPos; 	// enemy position when I last saw enemy (auto updated if EnemyNotVisible() enabled)
var		vector		LastSeeingPos;	// position where I last saw enemy (auto updated if EnemyNotVisible enabled)
var		float		LastSeenTime;

var string	VoiceType;			// for speech
var float	OldMessageTime;		// to limit frequency of voice messages

// Route Cache for Navigation
var ActorLite	RouteCache[16];
var ReachSpec	CurrentPath;
var vector		CurrentPathDir;
var ReachSpec	NextRoutePath;
var ActorLite	RouteGoal; //final destination for current route
var float		RouteDist;	// total distance for current route
var	float		LastRouteFind;	// time at which last route finding occured

// Replication Info
var() class<PlayerReplicationInfo> PlayerReplicationInfoClass;
var PlayerReplicationInfo PlayerReplicationInfo;

var class<Pawn> PawnClass;			// class of Pawn to spawn (for players)
var class<Pawn> PreviousPawnClass;	// Holds the player's previous class

var float GroundPitchTime;
var vector ViewX, ViewY, ViewZ;	// Viewrotation encoding for PHYS_Spider

var NavigationPoint StartSpot;  // where player started the match

// for monitoring the position of a Pawn
var		vector		MonitorStartLoc;	// used by latent function MonitorPawn()
var		Pawn		MonitoredPawn;		// used by latent function MonitorPawn()
var		float		MonitorMaxDistSq;

var		AvoidMarker	FearSpots[2];	// avoid these spots when moving

var const ActorLite LastFailedReach;	// cache to avoid trying failed actorreachable more than once per frame
var const float FailedReachTime;
var const vector FailedReachLocation;

var class<Weapon> LastPawnWeapon;				// used by game stats

// PSV: 6/10/2004 MP field
var PlayerStart LastStartSpot;	// used for reinforcement spawning

const LATENT_MOVETOWARD = 503; // LatentAction number for Movetoward() latent function

// GBX:PAD: These values are used to apply the concept of fatigue to any AI or player controlled object
var float m_flFatigue;					// Amount of fatigue (e.g. factor of how long they've been running, if crouching, etc) the player has
//var float m_flNextFatigueAddTime;		// Next time we can add to the fatigue value
//var float m_flNextFatigueSubTime;		// Next time we can subtract from the fatigue value

//const FATIGUE_INCREMENT_DELAY=0.1;
//const FATIGUE_DECREMENT_DELAY=0.3;

const ACCURATE_FIRST_SHOT_INTERVAL = 0.5;
var float LastAccurateFirstShotTime;

replication
{
	reliable if( bNetDirty && (Role==ROLE_Authority) )
		PlayerReplicationInfo, Pawn;
	reliable if( bNetDirty && (Role== ROLE_Authority) && bNetOwner )
		PawnClass;

	// Functions the server calls on the client side.
	reliable if( RemoteRole==ROLE_AutonomousProxy )
		ClientGameEnded, ClientDying, ClientSetRotation, ClientSetLocation,
		ClientSwitchToBestWeapon, ClientSetWeapon;
	reliable if ( (!bDemoRecording || (bClientDemoRecording && bClientDemoNetFunc)) && Role == ROLE_Authority )
		ClientVoiceMessage;

	// Functions the client calls on the server.
	unreliable if( Role<ROLE_Authority )
		SendVoiceMessage;
	reliable if ( Role < ROLE_Authority )
		ServerRestartPlayer, SetPawnClass;
}

// Latent Movement.
// Note that MoveTo sets the actor's Destination, and MoveToward sets the
// actor's MoveTarget.  Actor will rotate towards destination unless the optional ViewFocus is specified.

native(500) final latent function MoveTo( vector NewDestination, optional ActorLite ViewFocus, optional bool bShouldWalk);
native(502) final latent function MoveToward(ActorLite NewTarget, optional ActorLite ViewFocus, optional float DestinationOffset, optional bool bUseStrafing, optional bool bShouldWalk);
native(508) final latent function FinishRotation();


// native AI functions
/* LineOfSightTo() returns true if any of several points of Other is visible
  (origin, top, bottom)
*/
native(514) final function bool LineOfSightTo(ActorLite Other);

// << GEARBOX/jmw:add - FEATURE: Line-of-sight and peripheral vision checking for arbitrary point in space.
native final function bool CanSeeLocation(vector Loc);
// GEARBOX >>


/* CanSee() similar to line of sight, but also takes into account Pawn's peripheral vision
*/
native(533) final function bool CanSee(Pawn Other);

//Navigation functions - return the next path toward the goal
native(518) final function ActorLite FindPathTo(vector aPoint);
native(517) final function ActorLite FindPathToward(ActorLite anActor, optional bool bWeightDetours);
native final function ActorLite FindPathToIntercept(Pawn P, ActorLite RouteGoal, optional bool bWeightDetours);
native final function ActorLite FindPathTowardNearest(class<ActorLite> GoalClass, optional bool bWeightDetours);
native(525) final function ActorLite FindRandomDest();

native(523) final function vector EAdjustJump(float BaseZ, float XYSpeed);

//Reachable returns whether direct path from Actor to aPoint is traversable
//using the current locomotion method
native(521) final function bool pointReachable(vector aPoint);
native(520) final function bool actorReachable(ActorLite anActor);

/* PickWallAdjust()
Check if could jump up over obstruction (only if there is a knee height obstruction)
If so, start jump, and return current destination
Else, try to step around - return a destination 90 degrees right or left depending on traces
out and floor checks
*/
native(526) final function bool PickWallAdjust(vector HitNormal);

/* WaitForLanding()
latent function returns when Pawn is on ground (no longer falling)
*/
native(527) final latent function WaitForLanding();

native(540) final function ActorLite FindBestInventoryPath(out float MinWeight);

native(529) final function AddController();
native(530) final function RemoveController();

// Pick best Pawn target
native(531) final function Pawn PickTarget(out float bestAim, out float bestDist, vector FireDir, vector projStart, float MaxRange);
native(534) final function actor PickAnyTarget(out float bestAim, out float bestDist, vector FireDir, vector projStart);

native final function bool InLatentExecution(int LatentActionNumber); //returns true if controller currently performing latent action specified by LatentActionNumber
// Force end to sleep
native function StopWaiting();
native function EndClimbLadder();
native function bool IsFacingFocus();

event MayFall(); //return true if allowed to fall - called by engine when Pawn is about to fall

function PendingStasis()
{
	bStasis = true;
	Pawn = None;
}

/* DisplayDebug()
list important controller attributes on canvas
*/
function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	if ( Pawn == None )
	{
		Super.DisplayDebug(Canvas,YL,YPos);
		return;
	}

	Canvas.SetDrawColor(255,0,0);
	Canvas.DrawText("CONTROLLER "$GetItemName(string(self))$" Pawn "$GetItemName(string(Pawn)));
	YPos += YL;
	Canvas.SetPos(4,YPos);

	if ( Enemy != None )
		Canvas.DrawText("     STATE: "$GetStateName()$" Timer: "$TimerCounter$" Enemy " $ Enemy $ " (" $ Enemy.GetHumanReadableName() $ ")", false);
	else
		Canvas.DrawText("     STATE: "$GetStateName()$" Timer: "$TimerCounter$" NO Enemy ", false);
	YPos += YL;
	Canvas.SetPos(4,YPos);

	if ( PlayerReplicationInfo == None )
		Canvas.DrawText("     NO PLAYERREPLICATIONINFO", false);
	else
		PlayerReplicationInfo.DisplayDebug(Canvas,YL,YPos);

	YPos += YL;
	Canvas.SetPos(4,YPos);

	if ( Level.TheAISpeechManager != None )
	{
		Level.TheAISpeechManager.DisplayDebug( Canvas, YL, YPos );
	}
}

simulated function String GetHumanReadableName()
{
	if ( PlayerReplicationInfo != None )
		return PlayerReplicationInfo.PlayerName;
	return GetItemName(String(self));
}

event rotator GetViewRotation()
{
	return Rotation;
}

/* Reset()
reset actor to initial state
*/
function Reset()
{
	Super.Reset();
	Enemy = None;
	LastSeenTime = 0;
	StartSpot = None;
}

function bool AvoidCertainDeath()
{
	return false;
}

/* ClientSetLocation()
replicated function to set location and rotation.  Allows server to force new location for
teleports, etc.
*/
function ClientSetLocation( vector NewLocation, rotator NewRotation )
{
	SetRotation(NewRotation);
	If ( (Rotation.Pitch > RotationRate.Pitch)
		&& (Rotation.Pitch < 65536 - RotationRate.Pitch) )
	{
		If (Rotation.Pitch < 32768)
			NewRotation.Pitch = RotationRate.Pitch;
		else
			NewRotation.Pitch = 65536 - RotationRate.Pitch;
	}
	if ( Pawn != None )
	{
		NewRotation.Roll  = 0;
		Pawn.SetRotation( NewRotation );
		Pawn.SetLocation( NewLocation );
	}
}

/* ClientSetRotation()
replicated function to set rotation.  Allows server to force new rotation.
*/
function ClientSetRotation( rotator NewRotation )
{
	SetRotation(NewRotation);
	if ( Pawn != None )
	{
		NewRotation.Pitch = 0;
		NewRotation.Roll  = 0;
		Pawn.SetRotation( NewRotation );
	}
}

function ClientDying(class<DamageType> DamageType, vector HitLocation)
{
	//Log( " Controller::ClientDying()", 'MP' );
	if ( Pawn != None )
	{
		Pawn.PlayDying(DamageType, HitLocation);
		Pawn.GotoState('Dying');
	}
}

/* AIHearSound()
Called when AI controlled Pawn would hear a sound.  Default AI implementation uses MakeNoise()
interface for hearing appropriate sounds instead
*/
event AIHearSound (
	actor Actor,
	int Id,
	sound S,
	vector SoundLocation,
	vector Parameters,
	bool Attenuate
);

event SoakStop(string problem);

function Possess(Pawn aPawn)
{
	aPawn.PossessedBy(self);
	Pawn = aPawn;
	if ( PlayerReplicationInfo != None )
		PlayerReplicationInfo.bIsFemale = Pawn.bIsFemale;
	// preserve Pawn's rotation initially for placed Pawns
	FocalPoint = Pawn.Location + 512*vector(Pawn.Rotation);
	Restart();
}

// unpossessed a Pawn (not because Pawn was killed)
function UnPossess()
{
	//Log( " Controller::UnPossess()", 'MP' );
    if ( Pawn != None )
        Pawn.UnPossessed();
    Pawn = None;
}

function WasKilledBy(Controller Other);

function class<Weapon> GetLastWeapon()
{
	if ( (Pawn == None) || (Pawn.Weapon == None) )
		return LastPawnWeapon;
	return Pawn.Weapon.Class;
}

/* PawnDied()
 unpossess a Pawn (because Pawn was killed)
 */
function PawnDied(Pawn P)
{
	//Log( " Controller::PawnDied()", 'MP' );
	
	if ( Pawn != P )
		return;

	if ( Pawn != None )
	{
		SetLocation(Pawn.Location);
		Pawn.UnPossessed();
	}
	Pawn = None;
	PendingMover = None;
	if ( bIsPlayer )
    {
        if ( !IsInState('GameEnded') )
		GotoState('Dead'); // can respawn
    }
	else
		Destroy();
}

function Restart()
{
	Enemy = None;
}

event LongFall(); // called when latent function WaitForLanding() doesn't return after 4 seconds

// notifications of Pawn events (from C++)
// if return true, then Pawn won't get notified
event bool NotifyPhysicsVolumeChange(PhysicsVolume NewVolume);
event bool NotifyHeadVolumeChange(PhysicsVolume NewVolume);
event bool NotifyLanded(vector HitNormal);
event bool NotifyHitWall(vector HitNormal, actor Wall);
event bool NotifyBump(Actor Other);
event NotifyHitMover(vector HitNormal, mover Wall);
event NotifyJumpApex();
event NotifyMissedJump();

// notifications called by Pawn in script
function NotifyAddInventory(inventory NewItem);
function NotifyTakeHit(Pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
{
	if ( (instigatedBy != None) && (instigatedBy != Pawn) )
		damageAttitudeTo(instigatedBy, Damage);
}

function SetFall();	//about to fall
function PawnIsInPain(PhysicsVolume PainVolume);	// called when Pawn is taking pain volume damage

event PreBeginPlay()
{
	AddController();
	Super.PreBeginPlay();
	if ( bDeleteMe )
		return;

	SightCounter = 0.2 * FRand();  //offset randomly
}

event PostBeginPlay()
{
	Super.PostBeginPlay();
	if ( !bDeleteMe && bIsPlayer && (Role == ROLE_Authority) )
	{
		PlayerReplicationInfo = Spawn(PlayerReplicationInfoClass, Self,,vect(0,0,0),rot(0,0,0));
		InitPlayerReplicationInfo();
	}
}

function InitPlayerReplicationInfo()
{
	if (PlayerReplicationInfo.PlayerName == "")
		PlayerReplicationInfo.SetPlayerName(class'GameInfo'.Default.DefaultPlayerName);
}

function bool SameTeamAs(Controller C)
{
	if ( (PlayerReplicationInfo == None) || (C == None) || (C.PlayerReplicationInfo == None)
		|| (PlayerReplicationInfo.Team == None) )
		return false;
	return Level.Game.IsOnTeam(C,PlayerReplicationInfo.Team.TeamIndex);
}

function HandlePickup(Pickup pick, optional int Amount)
{
	if ( MoveTarget == pick )
	{
		if ( pick.MyMarker != None )
		{
			MoveTarget = pick.MyMarker;
			Pawn.Anchor = pick.MyMarker;
			MoveTimer = 0.5;
		}
		else
		MoveTimer = -1.0;
}
}

simulated event Destroyed()
{
	if ( Role < ROLE_Authority )
    {
    	Super.Destroyed();
		return;
    }

	RemoveController();

	if ( bIsPlayer && (Level.Game != None) )
		Level.Game.logout(self);
	if ( PlayerReplicationInfo != None )
	{
		if ( !PlayerReplicationInfo.bOnlySpectator && (PlayerReplicationInfo.Team != None) )
			PlayerReplicationInfo.Team.RemoveFromTeam(self);
		PlayerReplicationInfo.Destroy();
		PlayerReplicationInfo = None;
	}
	Super.Destroyed();
}

event bool AllowDetourTo(ActorLite N)
{
	return true;
}

simulated function bool AllowFire()
{
	return true;
}

/* AdjustView()
by default, check and see if Pawn still needs to update eye height
(only if some playercontroller still has Pawn as its viewtarget)
Overridden in playercontroller
*/
function AdjustView( float DeltaTime )
{
	local Controller C;

	for ( C=Level.ControllerList; C!=None; C=C.NextController )
		if ( C.IsA('PlayerController') && (PlayerController(C).ViewTarget == Pawn) )
			return;

	Pawn.bUpdateEyeHeight =false;
	Pawn.Eyeheight = Pawn.BaseEyeheight;
}

function bool WantsSmoothedView()
{
	return ( (Pawn != None) && ((Pawn.Physics==PHYS_Walking) || (Pawn.Physics==PHYS_Spider)) && !Pawn.bJustLanded );
}

function GameHasEnded()
{
	if ( Pawn != None )
		Pawn.bNoWeaponFiring = true;
	GotoState('GameEnded');
}

function ClientGameEnded()
{
	GotoState('GameEnded');
}

simulated event RenderOverlays( canvas Canvas );

/* GetFacingDirection()
returns direction faced relative to movement dir

0 = forward
16384 = right
32768 = back
49152 = left
*/
function int GetFacingDirection()
{
	return 0;
}

//------------------------------------------------------------------------------
// Speech related

function byte GetMessageIndex(name PhraseName)
{
	return 0;
}

function SendMessage(PlayerReplicationInfo Recipient, name MessageType, byte MessageID, float Wait, name BroadcastType)
{
	SendVoiceMessage(PlayerReplicationInfo, Recipient, MessageType, MessageID, BroadcastType);
}

function bool AllowVoiceMessage(name MessageType)
{
	if ( Level.TimeSeconds - OldMessageTime < 10 )
		return false;
	else
		OldMessageTime = Level.TimeSeconds;

	return true;
}

function SendVoiceMessage(PlayerReplicationInfo Sender, PlayerReplicationInfo Recipient, name messagetype, byte messageID, name broadcasttype)
{
	local Controller P;

	if ( !AllowVoiceMessage(MessageType) )
		return;

	for ( P=Level.ControllerList; P!=None; P=P.NextController )
	{
		if ( PlayerController(P) != None )
		{
				if ( (broadcasttype == 'GLOBAL') || !Level.Game.bTeamGame )
					P.ClientVoiceMessage(Sender, Recipient, messagetype, messageID);
				else if ( Sender.Team == P.PlayerReplicationInfo.Team )
					P.ClientVoiceMessage(Sender, Recipient, messagetype, messageID);
			}
		else if ( (messagetype == 'ORDER') && ((Recipient == None) || (Recipient == P.PlayerReplicationInfo)) )
			P.BotVoiceMessage(messagetype, messageID, self);
	}
}

function ClientVoiceMessage(PlayerReplicationInfo Sender, PlayerReplicationInfo Recipient, name messagetype, byte messageID);
function BotVoiceMessage(name messagetype, byte MessageID, Controller Sender);

//***************************************************************
// interface used by ScriptedControllers to query pending controllers

function bool WouldReactToNoise( float Loudness, Actor NoiseMaker)
{
	return false;
}

function bool WouldReactToSeeing(Pawn Seen)
{
	return false;
}

//***************************************************************
// AI related

/* AdjustToss()
return adjustment to Z component of aiming vector to compensate for arc given the target
distance
*/
function vector AdjustToss(float TSpeed, vector Start, vector End, bool bNormalize)
{
	local vector Dest2D, Result, Vel2D;
	local float Dist2D;

	if ( Start.Z > End.Z + 64 )
	{
		Dest2D = End;
		Dest2D.Z = Start.Z;
		Dist2D = VSize(Dest2D - Start);
		TSpeed *= Dist2D/VSize(End - Start);
		Result = SuggestFallVelocity(Dest2D,Start,TSpeed,TSpeed);
		Vel2D = result;
		Vel2D.Z = 0;
		Result.Z = Result.Z + (End.Z - Start.Z) * VSize(Vel2D)/Dist2D;
	}
	else
	{
		Result = SuggestFallVelocity(End,Start,TSpeed,TSpeed);
	}
	if ( bNormalize )
		return TSpeed * Normal(Result);
	else
		return Result;
}

event PrepareForMove(ActorLite Goal, ReachSpec Path);
function WaitForMover(Mover M);
function MoverFinished();
function UnderLift(Mover M);

function FearThisSpot(AvoidMarker aSpot)
{
	local int i;

	if ( Pawn == None )
		return;
	if ( !LineOfSightTo(aSpot) )
		return;
	for ( i=0; i<2; i++ )
		if ( FearSpots[i] == None )
		{
			FearSpots[i] = aSpot;
			return;
		}
	for ( i=0; i<2; i++ )
		if ( VSize(Pawn.Location - FearSpots[i].Location) > VSize(Pawn.Location - aSpot.Location) )
		{
			FearSpots[i] = aSpot;
			return;
		}
}

event float Desireability(Pickup P)
{
	return P.BotDesireability(Pawn);
}

/* called before start of navigation network traversal to allow setup of transient navigation flags
*/
event SetupSpecialPathAbilities();

event HearNoise( float Loudness, Actor NoiseMaker);
event SeePlayer( Pawn Seen );	// called when a player (bIsPlayer==true) Pawn is seen
event EnemyNotVisible();

function ShakeView( float shaketime, float RollMag, vector OffsetMag, float RollRate, vector OffsetRate, float OffsetTime);

function NotifyKilled(Controller Killer, Controller Killed, Pawn Other)
{
	if ( Enemy == Other )
		Enemy = None;
}

function damageAttitudeTo(Pawn Other, float Damage);
function float AdjustDesireFor(Pickup P);
function bool FireWeaponAt(Actor A);

function StopFiring()
{
	bFire = 0;
	bAltFire = 0;
	bMeleeFire = 0;
}

simulated function float RateWeapon(Weapon w)
{
    return 0.0;
}

function float WeaponPreference(Weapon W)
{
	return 0.0;
}

// Override this function.
function Rotator AdjustAimNew(Ammunition Ammo, Vector ProjStart, Rotator AimRotator, optional out int bSkipDoTrace)
{
//	return Rotation;
	// GBX:PAD: This is actually a better default since it "should" be a more accurate rotation to fire at.  The
	// old code would cause the scripted pawns to fire straight out, rather than at an angle.
	return AimRotator;
}

// Used by AdjustAimNew() in WargamePlayerController.
function int CalculateHumanWeaponError( bool bIsSighted, Weapon TheWeapon, out int ConeOfFire )
{
	local int MinError, MaxError, FinalError;
	local bool bIsMultiplayer;	
	local float RandVal;

	bIsMultiplayer = ( Level.NetMode != NM_Standalone );

	MaxError = 0;

	// Set the min / max depending on whether this pawn is human- or AI-controlled, what the pawn's posture is, etc.	
	MinError = TheWeapon.FireMode[0].AimErrorMin_Human;
	
	if ( VSize( Pawn.Velocity ) <= 0.01 )
	{
		// stationary (non-moving).
		if( Pawn.bIsCrouched )
			MaxError += TheWeapon.FireMode[0].AimErrorMax_Human_Crouched;
		else
			MaxError += TheWeapon.FireMode[0].AimErrorMax_Human_Standing;
	}
	else
	{
		// moving.
		if ( Pawn.bIsCrouched )
			MaxError += TheWeapon.FireMode[0].AimErrorMax_Human_MovingSlow;
		else
			MaxError += TheWeapon.FireMode[0].AimErrorMax_Human_MovingFast;
	}

	// Human-controlled weapons behave differently when zoomed in.  They have one simple, fixed rating for error.
	// The viewmodel's bob-and-weave accounts for fatigue differences.
	if ( bIsSighted )
	{
		// Some weapons (machine guns) have an accurate first shot
		// MP decided it doesn't want this behavior 2005-02-05 JWS
		if( !Level.m_bMPStyleWeapons && TheWeapon.FireMode[0].bAccurateFirstShot && TheWeapon.FireMode[0].HoldTime > 0.0 && Level.TimeSeconds - LastAccurateFirstShotTime  > ACCURATE_FIRST_SHOT_INTERVAL )
		{
			MinError = TheWeapon.FireMode[0].AimErrorMin_Human_FirstShot;
			MaxError = TheWeapon.FireMode[0].AimErrorMax_Human_FirstShot;
			
			LastAccurateFirstShotTime = Level.TimeSeconds;
		}
		else
		{
			MaxError = TheWeapon.FireMode[0].AimErrorMax_Human_Zoomed;
			MinError = TheWeapon.FireMode[0].AimErrorMin_Human_Zoomed;
			RandVal = FRand();
		}
	}

	// Sanity check.
	if ( MinError > MaxError )
		MaxError = MinError;

	// Apply fatigue to find the Cone of Fire.
	// SJP 9/6/2004: For players, the zoomed view rotation is affected by fatigue now; shouldn't compound the error to the cone
	if( bIsSighted )
	{
		ConeOfFire = MinError;
	}
	else
	{
		ConeOfFire = MinError + m_flFatigue * ( MaxError - MinError );
	}


	// Use a random number to find the Final Error.	
	RandVal = FRand();
	FinalError = RandVal * ConeOfFire;

	return FinalError;
}

// Apply our final error value to the aim-rotator to determine
// where the shot will actually travel.
function ApplyAccuracy( out Rotator AimRotator, int FinalError )
{
	local Vector NewAimVect;
	local Rotator NewAimRot, NewAimRot2;

	// Use "polar coordinates" to determine the new aim rotator:
	// Pitch the input rotator upwards by the FinalError,
	// then roll the resulting rotator around some random amount (0 to 360 degrees).
	// The resulting vector will fall somewhere within a circle centered around the
	// starting rotator and having a radius of FinalError.
	//
	NewAimRot.Pitch = FinalError;
	NewAimRot2.Roll = FRand() * 65535;
	
	NewAimVect = Vector( NewAimRot ) >> NewAimRot2;
	AimRotator = Rotator( NewAimVect >> AimRotator );	
}


/* ReceiveWarning()
 AI controlled creatures may duck
 if not falling, and projectile time is long enough
 often pick opposite to current direction (relative to shooter axis)
*/
function ReceiveWarning(Pawn shooter, float projSpeed, vector FireDir)
{
}

exec function SwitchToBestWeapon()
{
	local float rating;

	if ( Pawn == None || Pawn.Inventory == None )
		return;

    if ( (Pawn.PendingWeapon == None) || (AIController(self) != None) )
    {
		Pawn.PendingWeapon = Pawn.Inventory.RecommendWeapon(rating);
		if ( Pawn.PendingWeapon == Pawn.Weapon )
		{
			Pawn.PendingWeapon = None;
		}
		if ( Pawn.PendingWeapon == None )
		{
			return;
		}
    }

	StopFiring();

	if ( Pawn.Weapon == None )
		Pawn.ChangedWeapon();
	else if ( Pawn.Weapon != Pawn.PendingWeapon )
    {
		Pawn.Weapon.PutDown();
    }
}

// server calls this to force client to switch
function ClientSwitchToBestWeapon()
{
    SwitchToBestWeapon();
}

function ClientSetWeapon( class<Weapon> WeaponClass )
{
    local Inventory Inv;
	local int Count;

    for( Inv = Pawn.Inventory; Inv != None; Inv = Inv.Inventory )
    {
		Count++;
		if ( Count > 1000 )
			return;
        if( !ClassIsChildOf( Inv.Class, WeaponClass ) )
            continue;

	    if( Pawn.Weapon == None )
        {
            Pawn.PendingWeapon = Weapon(Inv);
    		Pawn.ChangedWeapon();
        }
	    else if ( Pawn.Weapon != Weapon(Inv) )
        {
    		Pawn.PendingWeapon = Weapon(Inv);
			Pawn.Weapon.PutDown();
		}

        return;
    }
}

simulated function bool CanFire()
{
    return true;
}

function SetPawnClass(string inClass, string inCharacter)
{
    local class<Pawn> pClass;
    pClass = class<Pawn>(DynamicLoadObject(inClass, class'Class'));
    if ( pClass != None )
        PawnClass = pClass;
}

function bool CheckFutureSight(float DeltaTime)
{
	return true;
}

function ChangedWeapon()
{
	if ( Pawn.Weapon != None )
		LastPawnWeapon = Pawn.Weapon.Class;
}

function ServerReStartPlayer()
{
	if ( Level.NetMode == NM_Client )
		return;
	if ( Pawn != None )
		ServerGivePawn();
}

function ServerGivePawn();

event MonitoredPawnAlert();

function StartMonitoring(Pawn P, float MaxDist)
{
	MonitoredPawn = P;
	MonitorStartLoc = P.Location;
	MonitorMaxDistSq = MaxDist * MaxDist;
}

function bool AutoTaunt()
{
	return false;
}

function bool DontReuseTaunt(int T)
{
	return false;
}

function bool CanSeeOrSuppress( Pawn Other, out Vector SeeLocation, out int bIsHeadShot, out Vector SuppressLocation, out Vector FailLoc, optional int Posture );
function bool CanSeeOrSuppressFromPoint( Pawn Other, Vector FromLocation, out Vector SeeLocation, out int bIsHeadShot, out Vector SuppressLocation, out Vector FailLoc, optional int Posture );
function bool ApproveShot( Rotator AimRotator ) { return true; }	// Override me.

// **********************************************
// Controller States

State Dead
{
ignores SeePlayer, HearNoise, KilledBy;

	function PawnDied(Pawn P)
	{
		if ( Level.NetMode != NM_Client )
			warn(self$" Pawndied while dead");
	}

	function ServerReStartPlayer()
	{
		if ( Level.NetMode == NM_Client )
			return;
		Level.Game.RestartPlayer(self);
	}
}

state GameEnded
{
ignores SeePlayer, HearNoise, KilledBy, NotifyBump, HitWall, NotifyPhysicsVolumeChange, NotifyHeadVolumeChange, Falling, TakeDamage, ReceiveWarning;

	function BeginState()
	{
		if ( Pawn != None )
		{
			if ( Pawn.Weapon != None )
				Pawn.Weapon.HolderDied();
			Pawn.bPhysicsAnimUpdate = false;
			Pawn.StopAnimating();
			Pawn.SimAnim.AnimRate = 0;
			Pawn.SetCollision(true,false,false);
			Pawn.Velocity = vect(0,0,0);
			Pawn.SetPhysics(PHYS_None);
			Pawn.UnPossessed();
			Pawn.bIgnoreForces = true;
		}
		if ( !bIsPlayer )
			Destroy();
	}
}

// GBX:PAD: These functions are used to maintain the fatigue values for this controller
/*
function AddFatigue( float flFatiguePercent )
{
	if (Level.TimeSeconds > m_flNextFatigueAddTime)
	{
		m_flFatigue = m_flFatigue + flFatiguePercent;
		
		m_flFatigue = FClamp( m_flFatigue, 0.0, 1.0 );
		
		m_flNextFatigueAddTime = Level.TimeSeconds + FATIGUE_INCREMENT_DELAY;
		if (Pawn.Weapon != None)
			Pawn.Weapon.SetFatigue( m_flFatigue );
	}
}
*/

// GBX:naj - this function is a wrapper for the IncreaseFatigue function, but with a
// major difference: The fatigue rate is modified in proportion to the direction that 
// the pawn is moving relative to some actor.  If the pawn is moving "in line" with
// the actor (i.e. directly towards or away it), less fatigue is applied than if
// the pawn was moving laterally to the actor.
function IncreaseFatigueMovement( float FatigueRate, float DeltaTime, Actor FocusActor )
{
	local float dotProd;

	dotProd = Normal( FocusActor.Location - Pawn.Location ) dot Normal( Pawn.Velocity );
	
	FatigueRate *= 1.0 - FClamp( dotProd, 0.0, 0.99 );	// Using .99 to ensure that the fatigue rate is always > 0.
	IncreaseFatigue( FatigueRate, DeltaTime );
}

// GBX:naj - this function is used to increase fatigue continuously (e.g. while sprinting)
function IncreaseFatigue( float FatigueRate, float DeltaTime )
{
	m_flFatigue += ( FatigueRate * DeltaTime );
	m_flFatigue = FClamp( m_flFatigue, 0.0, 1.0 );

	// Set the weapon fatigue to match the Controller's.
	if (Pawn.Weapon != None)
	{
		Pawn.Weapon.SetFatigue( m_flFatigue );
	}
}

// GBX:naj - this function is used for one-time fatigue increases (e.g. changing posture or becoming suppressed)
native function JogFatigue( float JogAmount );

/*
function SubtractFatigue( float flFatiguePercent )
{
	if ((m_flFatigue > 0.0) && (Level.TimeSeconds > m_flNextFatigueSubTime))
	{
		m_flFatigue = m_flFatigue - flFatiguePercent;
		
		m_flFatigue = FClamp( m_flFatigue, 0.0, 1.0 );

		m_flNextFatigueSubTime = Level.TimeSeconds + FATIGUE_DECREMENT_DELAY;
		if (Pawn.Weapon != None)
			Pawn.Weapon.SetFatigue( m_flFatigue );
	}
}
*/

function float GetFatigue()
{
	return m_flFatigue;
}

function DoFatigueRecovery( float RecoveryRate, float DeltaTime )
{
	// GBX:PAD: For now, just double the recovery rate on fatigue if the player is holding their breath.
	if (bHoldBreath > 0)
	{
		RecoveryRate = RecoveryRate * 2.0f;
	}
	m_flFatigue -= ( RecoveryRate * DeltaTime );
	//m_flFatigue = FClamp( m_flFatigue, 0.0, 1.0 );
	ClampFatigueSpecial();

	// Set the weapon fatigue to match the Controller's.
	if (Pawn.Weapon != None)
	{
		Pawn.Weapon.SetFatigue( m_flFatigue );
	}
}

function ClampFatigueSpecial()
{
	// Override this function in Mind to provide suppression-specific clamping.
	m_flFatigue = FClamp( m_flFatigue, 0.0, 1.0 );
}

simulated function bool ReloadAfterWeaponFire()
{
	return false;
}

defaultproperties
{
	RotationRate=(Pitch=3072,Yaw=30000,Roll=2048)
	AcquisitionYawRate=20000
	FovAngle=+00090.000000
	bHidden=true
	bHiddenEd=true
	PlayerReplicationInfoClass=Class'Engine.PlayerReplicationInfo'
	MinHitWall=-1.f
	bIsHumanPlayer=false

	WeaponAccuracyModifierSP_Novice=1.0
	WeaponAccuracyModifierSP_Interm=1.0
	WeaponAccuracyModifierSP_Advanced=1.0
	WeaponAccuracyModifierSP_Veteran=1.0
}
