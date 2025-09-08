class gbxPawn extends AnimPawn
	abstract
	native
	config(User);

var byte		LoadOut;
var	() bool		bNoDefaultInventory;	// don't spawn default inventory for this guy
var bool		bAcceptAllInventory;	// can pick up anything
var bool		bSoakDebug;				// use less verbose version of debug display
var bool		bKeepTaunting;
var	bool		m_fWeaponRightHand;
var bool		m_fPrimaryWeaponSelect;
var bool		m_fTrophySelect;
var bool		m_fRunningTorsoAnim;
var bool		m_fNoInterruptTorso;
var bool		m_fBodyFaceTarget;
var bool		m_fCanTalk;
var bool		m_bIsCowering;
var bool		bPawnLooksAtTargets;
var bool		m_bTransitioningToRelaxed;

//----------------------------------------------------------
// Cover-firing variables.
//
var bool			m_bCornerFiring;			// For knowing whether to play corner-fire idle.
var bool			m_bCornerHunkered;
var bool			m_bUsingCrouchedCover;		// For knowing whether to play facing-wall crouch idle.
var bool			m_bStandingBackToWall;		// For standing cover, when the pawn has his back to the wall.
var bool			m_bCornerPeeking;			// For knowing whether to play corner-peek idle.
var bool			m_bStandingOverCorner;		// For knowing whether to play standing-fire-over-corner idle.
var bool			m_bStandPeeking;			// For knowing whether to play standing-peek idle.
var bool			bInBodyDeathCam;
var bool			bAttachCamToHead;
var bool			m_bFreezeCurPointOfInterest;	// Keep the current point of interest until set to false

var bool			m_bFlinching;
var bool			m_bReloadingThirdPerson;
var bool bUseSmirkFacialExpressions;
var bool bUseScowlFacialExpressions;

var bool			m_bCoweringOnGround;		// I just dived to the ground, and I'm cowering.  in fear.
var bool			m_bCookingGrenade;			// I'm holding a grenade, letting it cook off

var bool			bNavigateUsingCover;  // build navigation path using cover points and cover paths
var bool			m_bUseAimErrorOverride;
var bool			bEnableProtectionTimers;
var bool			bRepelBullets;
var bool			bPrioritizeVehicles; // If I'm holding an anti-vehicle weapon, prioritize them as targets.  Only works for the panzerfaust, currently.
var bool			bIsHalftrackRider;  // set to true if this pawn is riding in a Halftrack so that we can handle bullet damage differently

var bool			bDontTransitionToCombat; // This is a hack, but if this is set when a pawn is possessed, don't run the idle to combat transition
var bool			bPlayHeavyTraumaSound;  //NAC: added here for access in inventory classes
var bool			bIsVehicle;				// is this gbxPawn a vehicle?

var() bool            bNoShadow;
var config bool bPlayOwnFootsteps;
var globalconfig bool bBlobShadow;

var	Unit	MyUnit;

var(Sounds)					string VoiceTypeName;
var transient VoiceType				VoiceType;

var config byte SelectedEquipment[16];	// what player has selected (replicate using function)
var()	string	RequiredEquipment[16];	// allow L.D. to modify for single player
var		string	OptionalEquipment[16];	// player can optionally incorporate into loadout

var		float	RepelBulletsCutoffDist;
var		float	AttackSuitability;		// range 0 to 1, 0 = pure defender, 1 = pure attacker
var		float	LastFootStepTime;
var		float	LastFootTurnTime;
var		float	EyeHeightDiff;				// The difference between where the pawn's eyes are when crouched vs. when standing.
var		float	EyeToShoulderHeightDiff;	// The difference between where the pawn's eyes are and where his shoulder (and rifle) are.
var		float	FlinchStartTime;
var		float	ThirdPersonReloadStartTime;
var		float	LastTakeDamageNotifyTime;
var		float	flHeavyTraumaSoundTime;  //NAC: added here for access in inventory classes
var		float	LastKAddImpulseTime;

const			MIN_TAKEDAMAGE_NOTIFY_TIME = 0.5;

var eDoubleClickDir CurrentDir;
var vector			GameObjOffset;
var rotator			GameObjRot;

// Protection Timer variables.
var float LongTimerStart, ShortTimerStart;
var float LongTimerDur, ShortTimerDur, VulnerableDur, TimerTotalDur;

var(Karma) float RagdollLifeSpan; // MAXIMUM time the ragdoll will be around. De-res's early if it comes to rest.
var(Karma) float RagInvInertia; // Use to work out how much 'spin' ragdoll gets on death.
var(Karma) float RagDeathVel; // How fast ragdoll moves upon death
var(Karma) float RagShootStrength; // How much effect shooting ragdolls has. Be careful!
var(Karma) float RagSpinScale; // Increase propensity to spin around Z (up).
var(Karma) float RagDeathUpKick; // Amount of upwards kick ragdolls get when they die

var(Karma) material RagConvulseMaterial;

// Ragdoll impact sounds.
var(Karma) string			RagImpactCueName;
var(Karma) Cue				RagImpactCue;
var(Karma) float			RagImpactSoundInterval;
var(Karma) float			RagImpactVolume;
var transient float			RagLastSoundTime;

var string RagdollOverride;
var bool bUseCustomDeathAnim;
var array<name> CustomDeathAnims;

var gbxVehicle gbxDrivenVehicle;

var int spree;

var array<name> TauntAnims; // Array of names of taunt anim that can be played by this character. First 4 assumed to be orders.
var localized string TauntAnimNames[8]; // Text description

var travel Inventory	SecondaryWeapon;	// The pawn's current secondary weapon.
var travel Inventory	PendingSecondaryWeapon;	// The pawn's pending secondary weapon.
var float				flSecondaryUIFadeTime;
var float				flSecondaryUILastFadeTime;

// Supress the talk to other soldiers message
var bool SupressTalkToMessage;

var float m_flLastBobSpeed;

//---------------------------------------------------------
// Turret weapon-related variables.
//
var TurretWeapon	Turret;					// A turret which is being used by this pawn.
var Vector			TurretMountPoint;		// The location to maneuver to when mounting a turret.
var Rotator			TurretFaceDir;			// Direction to face before mounting a turret.
var Name			TurretMountAnim;		// The mount animation to use.
var Name			TurretDismountAnim;		// The dismount animation to use.
var Weapon			LastWeapon;				// Remember what the pawn was carrying before mounting.

//----------------------------------------------------------
// Grenade variables
//
var float			HitGroundGrenadeFuseMod;	// Time added to grenades thrown by me when they hit the ground
var float			G_MaxTargetRange;			// Maximum distance grenade can be thrown
var range			G_RangeAccuracyMod;			// Minimum and maximum modifiers applied to accuracy based on target range
var range			G_LobAccuracyMod;			// Accuracy range, attenuated by suppression level
var float			G_MaxLobHeight;				// Maximum height allowed to apply to grenade toss
var float			G_OverthrowFactor;			// How far past the target the pawn will throw, given perfect accuracy
var float			G_FrustrationFactor;		// Multiple applied to frustration adjustment to target score
var float			G_MinLobYaw;				// Keeps grenades landing within a certain 'pie' area in front pf (and if very close, behind) the target.  Set very low to allow grenades to land anywhere around target.

var float			m_flLastWalkBobSpeed;		// Last "velocity" we calculated walk bob at.

var ECornerDir		m_MyLeanDirection;			// Will be opposite of the cornerpoint's direction (e.g. pawns lean left at a right corner, etc.)

var() name			m_szUsedByTrigger;			// Fire this trigger when this guy is used by the player

var EJobType		Job;

//----------------------------------------------------------
// Fatigue rates and variables
//
// recovery rates, based on unit skill level
var float FatigueRecovery_Novice;
var float FatigueRecovery_Interm;
var float FatigueRecovery_Advanced;
var float FatigueRecovery_Veteran;
var const float FatigueRecovery_Player;

// Fatigue movement rates
var const float FatigueRate_Sprinting;
var const float FatigueRate_Running;
var const float FatigueRate_Walking;

// One-time fatigue "jog" values
var const float FatigueJog_Rotation;
var const float FatigueJog_Suppression;
var const float FatigueJog_PostureChange_AI;
var const float FatigueJog_PostureChange_Player;

// Player-only "jog" values (put here instead of gbxPlayerPawn for convenience).
var const float FatigueJog_PlayerFiredShot;
var const float FatigueJog_PlayerJump;
var float FatigueJog_PlayerWarningShot;

// Jog interval (time that must pass before allowing another jog)
var const float FatigueJogInterval;
var float NextFatigueJog;

// NavigationController flocking stuff (has to be here because Unit is in gbxBase instead of gbxAI)
var int FormationPosition;
var ActorLite MyClaimedNavPoint;  // NavigationPoint that was last claimed by this Pawn
var ActorLite MyRecentlyTouchedNavPoint;  // NavigationPoint that was most recently touched by this Pawn

var	class<ItemPawnAnimInfo> PawnAnimInfoClass;
var class<GorePackSetup> PawnPackGoreClass;

// ViewKickAdjustment and ViewKickRate - Used to kick the view around for weapons and damage
var vector ViewKickAdjustment, ViewKickRate, ViewKickMax;
var float  ViewKickReturnLagMax;
var float  ViewKickReturnLag;

// PSV: 6/17/2004 MP unit icon scale modifier for compass
var float		m_fUnitReinforcementsIconMultiplier;
var float		m_fReinforcementEffectTimeRemaining;

var int				LimpState;

var BulletListener MyBulletListener;

//----------------------------------------------------------
// Suppression Variables.
//
var int				gbxPawnIndex;

var float		fPlayerLookAtInterval;
var float		fNextPlayerLookAtTime;
var bool		bIsLookingAtPlayer;
var Actor		LookingAtPlayerActor;
var float		m_flPlayerInterestDistance;
var float		m_flPlayerLookAtDotProduct;
var bool		bDontLookAtPlayers;			// temporary override for scripted sequences

var vector		BreathOffset;
var rotator		BreathAngle;
var rotator		LastAimRotator;

var byte		m_bCurIdleAnim;				// Index of the current idle that is playing
var byte		m_bNumIdlePlays;			// Number of times the current idle has played.

var bool karma_need_to_wakeup;

var bool		bUseFaceCam;

var int			m_nAimErrorOverride;
var string		m_szWeaponName;


var	class<gbxInspectorPanel> myInspectorClass;	// HUD inspector class (static)

var Texture	Portrait;
var string CharacterName;

// shadow decal
var ShadowProjector Shadow;
var ShadowProjector TeamLogoShadow;

var class<Weapon> CurrentPawnWeaponClass;

simulated native function vector CalcDrawOffset(Inventory Inv);


replication
{
	reliable if (ROLE==ROLE_Authority)
		ClientKickZoom, ClientKickView, ClientChangedWeapon;

	// Variables the server should send to the client.
	reliable if( bNetDirty && (Role==ROLE_Authority) )
        m_fPrimaryWeaponSelect, m_fTrophySelect, PawnAnimInfoClass, m_fWeaponRightHand, LastAimRotator, Portrait, CharacterName;

	reliable if( bNetDirty && (Role==ROLE_Authority) )
		MyUnit, CurrentPawnWeaponClass;

//	reliable if( Role<ROLE_Authority )
//		ServerSetWeaponAnims;
}

simulated function EnteringTacticalView();
simulated function LeavingTacticalView();

simulated function Destroyed()
{
	local PlayerController PC;
	local gbxHUD myHUD;
	local IGbxPawnList PawnList;

	UnClaimNavPoint();
	
	// remove this inspector from all HUDs (could be split screen on Xbox)...
	for ( PC=Level.PlayerControllerList; PC!=None; PC=PC.nextPlayerController )
	{
		myHUD = gbxHUD(PC.myHUD);

		if (myHUD != None)
		{
			MyHUD.RemoveInspector(self);
		}
	}

	if ( Shadow != None )
	{
		Shadow.Destroy();
		Shadow = None;
	}

	if ( TeamLogoShadow != None )
	{
		TeamLogoShadow.Destroy();
		TeamLogoShadow = None;
	}

	// pawns can be destroyed by level designers at any time and they don't call the IAmDying() function...
	PawnList = Level.GetPawnList();
	gbxPawnList( PawnList ).UnregisterGbxPawn( Self );

	NotSimulatedDestroyed();
	
	super.Destroyed();
}

function NotSimulatedDestroyed()
{
	if ( MyUnit != None )
	{
		MyUnit.RemoveMember( Self );
	}

	if (MyBulletListener != None)
	{
		MyBulletListener.Destroy();
		MyBulletListener = None;
	}
		
	UnClaimNavPoint();
}

simulated event bool SameTeamAs( Pawn other )
{
	local MultiplayerUnit mpUnit, mpUnitOther;

	if (other == None)
	{
		return true;  // not an enemy (yes, on same team)
	}

	// hacky fix for teams on Multiplayer JWS 2004-03-22
	mpUnit = MultiplayerUnit(MyUnit);
	if (gbxPawn(other) != None)
		mpUnitOther = MultiplayerUnit(gbxPawn(other).MyUnit);

	if (mpUnit != None && mpUnitOther != None)
	{
		return mpUnit.SameTeamAsUnit(mpUnitOther);
	}

	return Super.SameTeamAs( other );
}

simulated function ClientKickView( vector Kick, float RecoverDampener, optional float ZoomKick )
{
	local vector deltaKick;
	local vector OldKick;
	local rotator VR;
	local int OverKick;

	ViewKickRate= Kick * RecoverDampener;

	OldKick = ViewKickAdjustment;

	ViewKickAdjustment.Z = Clamp(ViewKickAdjustment.Z + Kick.Z, ViewKickMax.Z*-1, ViewKickMax.Z);		// Pitch
	
	if( Controller.Rotation.pitch < 18000 )
	{
		OverKick = Max( 0, ViewKickAdjustment.Z + Controller.Rotation.pitch - 18000 );
		ViewKickAdjustment.Z -= OverKick;
	}

	// If we've reached the max (or min) vertical (pitch) kick, randomize the horizontal (Yaw) kick left or right
	if( Abs( ViewKickAdjustment.Z / ViewKickMax.Z ) == 1 )
	{
			if( frand() > 0.5 )
			Kick.X *= -1;
	}

	ViewKickAdjustment.X = Clamp(ViewKickAdjustment.X + Kick.X, ViewKickMax.X*-1, ViewKickMax.X);		// Yaw

	// Always randomize roll kick angle left or right
	if (Kick.Y!=0)
	{
		if (frand()>0.5)
			Kick.Y *= -1;
	}

	ViewKickAdjustment.Y = Clamp(ViewKickAdjustment.Y + Kick.Y, ViewKickMax.Z*-1, ViewKickMax.Z);		// Roll


	DeltaKick = ViewKickAdjustment - OldKick;

	if ((Controller != None) && (Controller.bIsHumanPlayer))
	{
		vr = Controller.Rotation;
		vr.yaw += DeltaKick.x;
		vr.roll += DeltaKick.y;

		// Sanity check for adding kick
		if( ( vr.pitch <= 18000 && vr.pitch + DeltaKick.z <= 18000 ) || 
			( vr.pitch >= 49152 && vr.pitch + DeltaKick.z >= 49152 ) )
		{
			vr.pitch += DeltaKick.z;
		}

		Controller.SetRotation(vr);
	}

	if( ViewKickReturnLag > ViewKickReturnLagMax )
	{
		ViewKickAdjustment = DeltaKick;
	}

	// Kick the FOV as well, if specified
	if( ZoomKick > 0.0f )
		ClientKickZoom( ZoomKick );
}

simulated function ClientKickZoom(float ZoomKick)
{
	kick_zoom_active = true;
	kick_zooming_out = true;
	PreZoomFOV = Controller.FOVAngle;
	DesiredZoomFOV = Controller.FOVAngle + ZoomKick;
}

function RestoreViews(float Delta)
{
	local vector OldKick, DeltaKick;
	local rotator VR;
	
	if ( ViewKickAdjustment == vect(0,0,0) )
	{
		ViewKickReturnLag = 0;
		return;
	}

	ViewKickReturnLag += Delta;

	OldKick = ViewKickAdjustment;

	ViewKickAdjustment.X = MoveToZero(ViewKickRate.X * Delta, ViewKickAdjustment.X);
	ViewKickAdjustment.Y = MoveToZero(ViewKickRate.Y * Delta, ViewKickAdjustment.Y);
	ViewKickAdjustment.Z = MoveToZero(ViewKickRate.Z * Delta, ViewKickAdjustment.Z);

	DeltaKick = OldKick - ViewKickAdjustment;

	if ((Controller != None) && (Controller.bIsHumanPlayer))
	{
		vr = Controller.Rotation;
		vr.yaw -= DeltaKick.x;
		vr.roll -= DeltaKick.y;

		if( ( vr.pitch <= 18000 && vr.pitch - DeltaKick.z <= 18000 ) || 
			( vr.pitch >= 49152 && vr.pitch - DeltaKick.z >= 49152 ) )
		{
			vr.pitch -= DeltaKick.z;
		}
		
		Controller.SetRotation(vr);
	}
}

function float MoveToZero(float step, float Value)
{
	// Make step positive
	step = Abs( step );

	if (Value < 0)
	{
		Value += Step;
		return FMin(Value, 0);
	}
	else if(Value > 0)
	{
		Value -= Step;
		return FMax(Value,0);
	}

	return Value;
}

simulated function bool CheckTauntValid( name Sequence )
{
	local int i;

	for(i=0; i<TauntAnims.Length; i++)
	{
		if(Sequence == TauntAnims[i])
			return true;
	}
	return false;
}

/* DisplayDebug()
list important actor variable on canvas.  Also show the pawn's controller and weapon info
*/
simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	//local string T;
	//local float XL;

	if ( !bSoakDebug )
	{
		Super.DisplayDebug(Canvas, YL, YPos);
	}

	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.SetDrawColor(255,255,0);

	if ( Controller == None )
	{
		Canvas.SetDrawColor(255,0,0);
		Canvas.DrawText("NO CONTROLLER", false, 0.9, 0.9);
		YPos += YL;
		Canvas.SetPos(4,YPos);
	}
	else
	{
		Controller.DisplayDebug(Canvas,YL,YPos);
	}

	// DEBUG
	//Canvas.DrawTile3d( Texture't_interface_mb.debug.FC_Bullseye', GetEyePointAtPosture( 2,, true ), 32,32, 0,0, 32,32 );
}

/* BotDodge()
returns appropriate vector for dodge in direction Dir (which should be normalized)
*/
function vector BotDodge(Vector Dir)
{
	local vector Vel;

	Vel = GroundSpeed*Dir;
	Vel.Z = JumpZ;
	return Vel;
}

function HoldCarriedObject(CarriedObject O, name AttachmentBone)
{
	if ( AttachmentBone == 'None' )
	{
		O.SetPhysics(PHYS_Rotating);
		O.SetLocation(Location);
		O.SetBase(self);
		O.SetRelativeLocation(vect(0,0,0));
	}
	else
	{
		AttachToBone(O,AttachmentBone);
		O.SetRelativeRotation(GameObjRot);
		O.SetRelativeLocation(GameObjOffset);
	}
}

function EndJump();	// Called when stop jumping

simulated function ShouldUnCrouch();

simulated event SetAnimAction(name NewAction)
{
// GBX:PAD: This shouldn't be called, but just to be on the safe side, make sure it isn't.
//	AnimAction = NewAction;
//	PlayAnim(AnimAction);
}

function String GetDebugName()
{
	if ( PlayerReplicationInfo != None )
		return PlayerReplicationInfo.PlayerName;
	return GetItemName(string(self));
}

simulated function FootStepping(int side, optional bool bAllowFirstPerson);
simulated function FootTurnImpact(int side);

function bool CheckReflect( Vector HitLocation, out Vector RefNormal, int Damage )
{
    if (Weapon != None)
        return Weapon.CheckReflect( HitLocation, RefNormal, Damage );
    else
        return false;
}

function name GetWeaponBoneFor(Inventory I)
{
	if( I.IsA('gbxWeapon') )
		return gbxWeapon(I).GetWeaponBone();

	return 'rifle_hold';
}

function vector WeaponBob(float BobDamping)
{
	Local Vector WBob;

	WBob = BobDamping * WalkBob;
	WBob.Z = (0.45 + 0.55 * BobDamping) * WalkBob.Z;
	return WBob;
}

function CheckBob(float DeltaTime, vector Y)
{
	local float OldBobTime;
//	local int m,n;
	//local float Speed2D;

	if ((Controller != None) && (Controller.bIsHumanPlayer))
	{
		if (((gbxPlayerController(Controller) != None) && gbxPlayerController(Controller).bLockedMovement) || (accelRate == 0.0) || !bWeaponBob )
    	{
			BobTime = 0;
			WalkBob = Vect(0,0,0);
    	    return;
	    }
	}

	OldBobTime = BobTime;

	Bob = FClamp(Bob, -0.5, 0.5);

	if (Physics == PHYS_Walking )
	{
		CalculateWalkingWalkBob( DeltaTime, Y );
/*
		Speed2D = VSize(Velocity);
		if ( Speed2D < 10 )
			BobTime += 0.2 * DeltaTime;
		else
			BobTime += DeltaTime * (Speed2D / GroundSpeed);
		WalkBob = Y * Bob * Speed2D * sin(8.0 * BobTime);
		AppliedBob = AppliedBob * (1.0 - FMin(1.0, 16.0 * deltatime));
		WalkBob.Z = AppliedBob;
		if ( Speed2D > 10 )
			WalkBob.Z = WalkBob.Z + 0.75 * Bob * Speed2D * sin(16.0 * BobTime);
		if ( LandBob > 0.01 )
		{
			AppliedBob += FMin(1.0, 16.0 * deltatime) * LandBob;
			LandBob *= (1.0 - 8.0 * Deltatime);
		}
*/
	}
	else
	{
		Super.CheckBob(DeltaTime,Y);
	}

//	if ( (Physics != PHYS_Walking) || (VSize(Velocity) < 10)
//		|| ((PlayerController(Controller) != None) && PlayerController(Controller).bBehindView) )
	if ( (Physics != PHYS_Walking) || (m_flLastWalkBobSpeed < 10)
		|| ((PlayerController(Controller) != None) && PlayerController(Controller).bBehindView))
	{
		BobTime = 0;
		WalkBob = Vect(0,0,0);
		return;
	}

//	m = int(0.5 * Pi + 9.0 * OldBobTime/Pi);
//	n = int(0.5 * Pi + 9.0 * BobTime/Pi);

//	if ( (m != n) && !bIsCrouched )
//		FootStepping(0);
//	else if ( !bWeaponBob && bPlayOwnFootSteps && !bIsCrouched && (Level.TimeSeconds - LastFootStepTime > 0.35) )
//	{
//		LastFootStepTime = Level.TimeSeconds;
//		FootStepping(0);
//	}
}

//***************************************
// Vehicle driving
// StartDriving() and StopDriving() also called on client
// on transitions of bIsDriving setting

simulated event gbxStartDriving(gbxVehicle V)
{
	gbxDrivenVehicle = V;
	NetUpdateTime = Level.TimeSeconds - 1;
    AmbientSound = None;
//jlb    StopWeaponFiring();
	if (Weapon != None)
	{
		Weapon.StopFire(0);
		Weapon.StopFire(1);
	}
//jlb	DeactivateSpawnProtection();

	// Move the driver into position, and attach to vehicle.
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
		if ( HasAnim(gbxDrivenVehicle.DriveAnim) )
			LoopAnim(gbxDrivenVehicle.DriveAnim);
		else
			LoopAnim('Vehicle_Driving');
		SetAnimFrame(0.5);
//jlb		SmoothViewYaw = Rotation.Yaw;
//jlb		SetTwistLook(0,0);
	}
}

simulated event gbxStopDriving(gbxVehicle V)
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

	gbxDrivenVehicle	= None;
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

/* IsInLoadout()
return true if InventoryClass is part of required or optional equipment
*/
function bool IsInLoadout(class<Inventory> InventoryClass)
{
	local int i;
	local string invstring;

	if ( bAcceptAllInventory )
		return true;

	invstring = string(InventoryClass);

	for ( i=0; i<16; i++ )
	{
		if ( RequiredEquipment[i] ~= invstring )
			return true;
		else if ( RequiredEquipment[i] == "" )
			break;
	}

	for ( i=0; i<16; i++ )
	{
		if ( OptionalEquipment[i] ~= invstring )
			return true;
		else if ( OptionalEquipment[i] == "" )
			break;
	}
	return false;
}

function AddDefaultInventory()
{
	local int i, nNumWeapons;

	// GBX:PAD: This is a hack to clear out the grenade count before adding the inventory, since this code is called
	// multiple times in character setup.
	ClearInventory();
	
	if (bNoDefaultInventory)
	{
		PawnAnimInfoClass = Default.PawnAnimInfoClass;
		SetWeaponAnims( PawnAnimInfoClass, false );
		return;
	}
	
	nNumWeapons = 0;
	if ( IsLocallyControlled() )
	{
		for ( i=0; i<16; i++ )
		{
			if ( RequiredEquipment[i] != "" )
			{
				CreateInventory(RequiredEquipment[i]);
			}
		}

		for ( i=0; i<16; i++ )
		{
			if ( (SelectedEquipment[i] == 1) && (OptionalEquipment[i] != "") )
			{
				CreateInventory(OptionalEquipment[i]);
			}
		}

	    Level.Game.AddGameSpecificInventory(self);
	}
	else
	{
	    Level.Game.AddGameSpecificInventory(self);

		for ( i=15; i>=0; i-- )
			if ( (SelectedEquipment[i] == 1) && (OptionalEquipment[i] != "") )
			{
				CreateInventory(OptionalEquipment[i]);
			}

		for ( i=15; i>=0; i-- )
			if ( RequiredEquipment[i] != "" )
			{
				CreateInventory(RequiredEquipment[i]);
			}
	}

	// HACK FIXME
	if ( inventory != None )
		inventory.OwnerEvent('LoadOut');

	if( Controller != None )
	{
		Controller.ClientSwitchToBestWeapon();
	}

	if (Weapon == None)
	{
		PawnAnimInfoClass = Default.PawnAnimInfoClass;
		SetWeaponAnims( PawnAnimInfoClass, false );
	}
	// rss: added so ModifyPlayers will affect MP games aswell
	if( Controller != none && Controller.bIsHumanPlayer )
		Level.Game.SetPlayerDefaults(self);
}

function ClearInventory()
{
	local int		nBucket;
	local Inventory	Inv;
	
	for( nBucket = 0; nBucket < MAX_SECONDARY_BUCKETS; nBucket++ )
	{
		for( Inv=SecondaryInventory[nBucket]; Inv!=None; Inv=Inv.Inventory )
		{
			if (Inv.bCanHaveMultipleCopies && (Powerups(Inv) != None))
			{
				Powerups(Inv).NumCopies = 0;
			}
		}
	}
}

function CreateInventory(string InventoryClassName)
{
	local class<Inventory> InventoryClass;

	InventoryClass = Level.Game.BaseMutator.GetInventoryClass(InventoryClassName);
	CreateInventoryClass( InventoryClass );
}

function Inventory CreateInventoryClass(class<Inventory> InventoryClass)
{
	local Inventory Inv;

	if( (InventoryClass!=None) && (InventoryClass.Default.bCanHaveMultipleCopies || (FindInventoryType(InventoryClass)==None)) )
	{
		Inv = Spawn(InventoryClass);
		if( Inv != None )
		{
			if (Inv.GiveTo(self))
			{
				Inv.PickupFunction(self);
			}
		}
		// GBX:naj - test
		Inv.Instigator = Self;
		return Inv;
	}
	else
	{
		log("WARNING: Could not find inventory item "$InventoryClass.Name, 'gbxPawn');
	}
	return None;
}

function bool Dodge(eDoubleClickDir DoubleClickMove)
{
/* // GBX:PAD
	local vector X,Y,Z;

	if ( bIsCrouched || bWantsToCrouch || (Physics != PHYS_Walking) )
		return false;

    GetAxes(Rotation,X,Y,Z);
	if (DoubleClickMove == DCLICK_Forward)
		Velocity = 1.5*GroundSpeed*X + (Velocity Dot Y)*Y;
	else if (DoubleClickMove == DCLICK_Back)
		Velocity = -1.5*GroundSpeed*X + (Velocity Dot Y)*Y;
	else if (DoubleClickMove == DCLICK_Left)
		Velocity = 1.5*GroundSpeed*Y + (Velocity Dot X)*X;
	else if (DoubleClickMove == DCLICK_Right)
		Velocity = -1.5*GroundSpeed*Y + (Velocity Dot X)*X;

	Velocity.Z = 210;
	CurrentDir = DoubleClickMove;
	SetPhysics(PHYS_Falling);
	return true;
*/  // GBX:PAD
	return false;
}

function PostBeginPlay()
{
	local IGbxPawnList PawnList;

	Super.PostBeginPlay();

	if( VoiceType == None )
	{
		SetVoiceType( VoiceTypeName );
	}

	// Find our hash index.
	gbxPawnIndex = class'gbxPawn'.Default.gbxPawnIndex;
	class'gbxPawn'.Default.gbxPawnIndex++;

	if ( Role == ROLE_Authority )
	{
		PawnList = Level.GetPawnList();
		gbxPawnList( PawnList ).RegisterGbxPawnByTeam( Self, PawnTeam );
	}
}

simulated function PostNetBeginPlay()
{
	local IGbxPawnList PawnList;

	Super.PostNetBeginPlay();

	if ( Role == ROLE_Authority )
	{
		CreateBulletListener(); // Only the server needs bullet listeners now, since the client hears about whizzes from the server	
	}

	PawnList = Level.GetPawnList();

	if (PawnList != None)
	{
		gbxPawnList( PawnList ).RegisterGbxPawnByTeam( Self, PawnTeam );
	}
}

simulated function PostLoadGame()
{
	SetVoiceType( GetCharacterVoiceType( Level.IsDemoBuild() ) );	
}

simulated function CreateBulletListener()
{
	if (MyBulletListener == None)
	{	
		MyBulletListener = Spawn( class'BulletListener' );
		MyBulletListener.SetLocation(Location);
		MyBulletListener.SetBase(self);
		MyBulletListener.SetRelativeLocation(vect(0,0,0));
		MyBulletListener.NotifyPawn = self;
	}
}

simulated function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
{
	if( Other == None || !Other.IsA( 'InstantFire' ) && !Other.IsA( 'gbxGrenade' ) && !(Other.IsA( 'InstantFireWeaponAttachment' ) && Other.Role < ROLE_Authority) )
	{
		// This is no bullet! Only InstantFire's do bullet traces. (So I claim.)
		// 2004-08-17 JWS: And InstantFireWeaponAttachment on the client can do traces also to get bullet whiz...
		return;
	}

	if ((Controller != None) && (Controller.bIsHumanPlayer))
	{
		if( gbxPlayerController( Controller ) != None )
			gbxPlayerController( Controller ).NotifyNearbyTrace( Other, TouchLocation, TouchNormal, End, Start, Extent, TraceFlags );
	}
	else if( gbxAIController( Controller ) != None )
	{
		gbxAIController( Controller ).NotifyNearbyTrace( Other, TouchLocation, TouchNormal, End, Start, Extent, TraceFlags );
	}
}

function SetVoiceType( string strVoiceTypeName )
{
	VoiceTypeName = strVoiceTypeName;

	// Try to set the voice type to a global voice first
	if( AISpeechManager( Level.TheAISpeechManager ) != None )
	{
		VoiceType = AISpeechManager( Level.TheAISpeechManager ).GetGlobalVoiceType( strVoiceTypeName );

		if( VoiceType != None )
			return;
	}
}

function SetMovementPhysics()
{
	if (Physics == PHYS_Falling)
		return;
	if ( PhysicsVolume.bWaterVolume )
		SetPhysics(PHYS_Swimming);
	else
		SetPhysics(PHYS_Walking);
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
							Vector momentum, class<DamageType> damageType, optional name HitBoxName )
{
	Super.TakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType, HitBoxName );

	if ( Level.Game.GameReplicationInfo.GameType != GT_MULTIPLAYER )
	{
		// Don't notify too often.
		if( Level.TimeSeconds - LastTakeDamageNotifyTime > MIN_TAKEDAMAGE_NOTIFY_TIME )
		{
			NotifyPlayersImTakingDamage();
		}
	}
}


simulated function PlayFootStep()
{
	if ( (Role==ROLE_SimulatedProxy) || (PlayerController(Controller) == None) || PlayerController(Controller).bBehindView )
	{
		FootStepping(0);
		return;
	}
}

//-----------------------------------------------------------------------------

/*
Pawn was killed - detach any controller, and die
*/
simulated function ChunkUp( Rotator HitRotation, class<DamageType> D )
{

	// TODO This is a 2ND LOOK HACK 11/22/2003
	// TODO reinstate, perhaps, unless our gore system works a complete different way.

	// Ignore chunking up, otherwise Karma crashes for us.
	return;


	if ( (Level.NetMode != NM_Client))
	{
		IAmDying();
	}

	bTearOff = true;
	HitDamageType = class'Gibbed'; // make sure clients gib also
	if ( (Level.NetMode == NM_DedicatedServer) || (Level.NetMode == NM_ListenServer) )
		GotoState('TimingOut');
	if ( Level.NetMode == NM_DedicatedServer )
		return;
	if ( class'GameInfo'.static.UseLowGore() )
	{
		Destroy();
		return;
	}
	SpawnGibs(HitRotation,D);

	if ( Level.NetMode != NM_ListenServer )
		Destroy();
}

event EncroachedBy( actor Other )
{
	// do nothing, vehicles will push and/or damage Pawns appropriately.
}

// spawn gibs (local, not replicated)
simulated function SpawnGibs(Rotator HitRotation, class<DamageType> D);

simulated function PlayDying(class<DamageType> DamageType, vector HitLoc)
{
	local vector shotDir, hitLocRel, deathAngVel, shotStrength;
	local float maxDim;
	local string RagSkelName;
	local KarmaParamsSkel skelParams;

	AmbientSound = None;
    bCanTeleport = false;
    bReplicateMovement = false;
    bTearOff = true;
    bPlayedDeath = true;
	RagLastSoundTime=Level.TimeSeconds;

	HitDamageType = DamageType; // these are replicated to other clients
    TakeHitLocation = HitLoc;

    // stop shooting
    AnimBlendParams(1, 0.0);
	LifeSpan = RagdollLifeSpan;

    GotoState('Dying');

	if ( Level.NetMode != NM_DedicatedServer )
	{
		// In low physics detail, if we were not just controlling this pawn,
		// and it has not been rendered in 3 seconds, just destroy it.
		if(Level.PhysicsDetailLevel == PDL_Low && (Level.TimeSeconds - LastRenderTime > 3) )
		{
			Destroy();
			return;
		}

		// Try and obtain a rag-doll setup.
		if( RagdollOverride != "")
			RagSkelName = RagdollOverride;
		else
			Log("gbxPawn.PlayDying: No RagdollOverride",'Pawn');

		// If we managed to find a name, try and make a rag-doll slot availbale.
		if( RagSkelName != "" )
		{
			KMakeRagdollAvailable();
		}

		if( KIsRagdollAvailable() && RagSkelName != "" )
		{
			skelParams = KarmaParamsSkel(KParams);
			skelParams.KSkeleton = RagSkelName;
			//KParams = skelParams;

			//Log("RAGDOLL");

			// Stop animation playing.
			StopAnimating(true);

			// DEBUG
			//TearOffMomentum = vect(0, 0, 0);
			//if(VSize(TearOffMomentum) < 0.01)
			//	Log("TearOffMomentum magnitude of Zero");
			// END DEBUG

			if(DamageType != None && DamageType.default.bKUseOwnDeathVel)
			{
				RagDeathVel = DamageType.default.KDeathVel;
				RagDeathUpKick = DamageType.default.KDeathUpKick;
			}

			// Set the dude moving in direction he was shot in general
			shotDir = Normal(TearOffMomentum);
			shotStrength = RagDeathVel * shotDir;

		    // Calculate angular velocity to impart, based on shot location.
		    hitLocRel = TakeHitLocation - Location;

		    // We scale the hit location out sideways a bit, to get more spin around Z.
		    hitLocRel.X *= RagSpinScale;
		    hitLocRel.Y *= RagSpinScale;

			// If the tear off momentum was very small for some reason, make up some angular velocity for the pawn
			if( VSize(TearOffMomentum) < 0.01 )
			{
				//Log("TearOffMomentum magnitude of Zero");
				deathAngVel = VRand() * 18000.0;
			}
			else
			{
				deathAngVel = RagInvInertia * (hitLocRel Cross shotStrength);
			}

    		// Set initial angular and linear velocity for ragdoll.
			// Scale horizontal velocity for characters - they run really fast!
			skelParams.KStartLinVel.X = 0.6 * Velocity.X;
			skelParams.KStartLinVel.Y = 0.6 * Velocity.Y;
			skelParams.KStartLinVel.Z = 1.0 * Velocity.Z;
    		skelParams.KStartLinVel += shotStrength;

			// If not moving downwards - give extra upward kick
			if(Velocity.Z > -10)
				skelParams.KStartLinVel.Z += RagDeathUpKick;

    		skelParams.KStartAngVel = deathAngVel;

    		// Set up deferred shot-bone impulse
			maxDim = Max(CollisionRadius, CollisionHeight);

    		skelParams.KShotStart = TakeHitLocation - (1 * shotDir);
    		skelParams.KShotEnd = TakeHitLocation + (2*maxDim*shotDir);
    		skelParams.KShotStrength = RagShootStrength;

    		// Turn on Karma collision for ragdoll.
			KSetBlockKarma(true);

			// Set physics mode to ragdoll.
			// This doesn't actaully start it straight away, it's deferred to the first tick.
			SetPhysics(PHYS_KarmaRagdoll);

			return;
		}
		// jag
	}

	// non-ragdoll death fallback
	Velocity += TearOffMomentum;
    BaseEyeHeight = Default.BaseEyeHeight;
	//PlayDyingAnim(DamageType, HitLoc);
    //PlayDirectionalDeath(HitLoc);
    SetPhysics(PHYS_Falling);

    if (gbxWeapon(Weapon) != None)
    {
		gbxWeapon(Weapon).InvalidateBurst();
    }
}

event KVelDropBelow()
{
	Super.KVelDropBelow();

// GBX:PAD: I have to remove all of this for now since it's possible a guy will have 0 velocity when they go to ragdoll, so this
// causes them to lock up in their initial pose.

//	KFreezeRagdoll();
//	SetPhysics( PHYS_None );
//	karma_need_to_wakeup = true;
}

// Called when in Ragdoll when we hit something over a certain threshold velocity
// Used to play impact sounds.
event KImpact(actor other, vector pos, vector impactVel, vector impactNorm)
{
	if( RagImpactCueName != "" && Level.TimeSeconds > RagLastSoundTime + RagImpactSoundInterval )
	{
		RagImpactCue = LoadSound( RagImpactCueName );

		if( RagImpactCue != None )
		{
			PlaySoundCue( RagImpactCue, SLOT_None,,,,, );
		}

		RagLastSoundTime = Level.TimeSeconds;
	}
}

/* TimingOut - where gibbed pawns go to die (delay so they can get replicated)
*/
State TimingOut
{
ignores BaseChange, Landed, AnimEnd, Trigger, Bump, HitWall, HeadVolumeChange, PhysicsVolumeChange, Falling, BreathTimer;

	function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
							Vector momentum, class<DamageType> damageType, optional name HitBoxName)
	{
	}

	function BeginState()
	{
		SetPhysics(PHYS_None);
		SetCollision(false,false,false);
		LifeSpan = 1.0;

		IAmDying();
	}
}

State Dying
{
ignores AnimEnd, Trigger, Bump, HitWall, HeadVolumeChange, PhysicsVolumeChange, Falling, BreathTimer;

	function Landed(vector HitLocation, vector HitNormal)
	{
		LandBob = FMin(50, 0.055 * Velocity.Z);
		if ( Level.NetMode == NM_DedicatedServer )
			return;
	}

	singular function BaseChange()
	{
		Super.BaseChange();
		// fixme - wake up karma
	}

	// If a ragdoll, add an impulse when shot
    simulated function TakeDamage( int Damage, Pawn InstigatedBy, Vector Hitlocation, Vector Momentum, class<DamageType> damageType, optional name HitBoxName)
    {
        local Vector PushLinVel;

		//log("Take Damage");

		if(bPlayedDeath && Physics == PHYS_KarmaRagdoll)
		{
			//log("HIT RAGDOLL. M:"$Momentum);

			if (LastKAddImpulseTime + 3.0f < Level.TimeSeconds)
			{
				LastKAddImpulseTime = Level.TimeSeconds;
				PushLinVel = RagShootStrength*Normal(Momentum);
				KAddImpulse(PushLinVel, HitLocation);
			}

			return;
		}

		Super.TakeDamage(Damage, InstigatedBy, Hitlocation, Momentum, damageType);
	}

	function BeginState()
	{
		if ( (LastStartSpot != None) && (Level.TimeSeconds - LastStartTime < 7) )
			LastStartSpot.LastSpawnCampTime = Level.TimeSeconds;

		SetCollision(true,false,false);

        if ( bTearOff && (Level.NetMode == NM_DedicatedServer) )
			LifeSpan = 1.0;
		else
			SetTimer(2.0, false);
        SetPhysics(PHYS_Falling);
		bInvulnerableBody = true;

		IAmDying();
	}
}

function Died(Controller Killer, class<DamageType> damageType, vector HitLocation)
{
	if ( Level.Game.GameReplicationInfo.GameType != GT_MULTIPLAYER )
	{
		NotifyPlayersIDied();
	}

	Super.Died( Killer, damageType, HitLocation );

	Level.TheAISpeechManager.RemoveSpeechesForSpeaker( Self,, true );
}

function NotifyPlayersImTakingDamage()
{
	local PlayerController PC;

	for ( PC=Level.PlayerControllerList; PC!=None; PC=PC.nextPlayerController )
	{
		gbxPlayerController(PC).ClientNotifyPawnTakingDamage( Self );
	}

	LastTakeDamageNotifyTime = Level.TimeSeconds;
}

function NotifyPlayersIDied()
{
	local PlayerController PC;

	for ( PC=Level.PlayerControllerList; PC!=None; PC=PC.nextPlayerController )
	{
		gbxPlayerController(PC).ClientNotifyPawnDied( Self );
	}
}

function IAmDying()
{
	// NOTE TO ALL: This function apparently does not get called in all circumstances.
	// If you have code that must be called when a Pawn dies, check Died() instead.

	local IGbxPawnList PawnList;

	if ( Controller != None )
	{
		if ( Controller.bIsPlayer )
			Controller.PawnDied(self);
		else
			Controller.Destroy();
	}

	if (MyClaimedNavPoint != None)
		UnClaimNavPoint();

	if ( bIsManningTurret )
	{
		Turret.NotifyCrewMemberDied( Self );
	}

// GBX:PAD: I'm working on a pawn caching system that ties into this pawn list, so don't unregister it until it's really
// destroyed.
	if ( !Level.bPoolPawns && (Role == ROLE_Authority) )
	{
		PawnList = Level.GetPawnList();
		gbxPawnList( PawnList ).UnregisterGbxPawn( Self );
	}
}

function FireSecondary( optional float F )
{
}

// Just changed to pendingSecondaryWeapon
function ChangedSecondaryWeapon()
{
}

function MountTurretPlayer( TurretWeapon aTurret, bool bUseRootMotion );
function DismountTurretPlayer(bool bUseRootMotion);

function CompleteTurretMount( bool bAnimQueueFailed );
function PrepareTurretDismount();
function CompleteTurretDismount();

function PrepareToMount();
function StartMount();
function CompleteMount();
function LoadMountAnimations( EMountAction Action );
function SetTurretAnims( Name MountAnim, Name DismountAnim );
function SetNinePointAnimations( Name ForDown, Name ForLev, Name ForUp,
								 Name LeftDown, Name LeftLev, Name LeftUp,
								 Name RightDown, Name RightLev, Name RightUp );
function DoNinePointBlending( NinePointDir Dir1, float BlendAlpha1, NinePointDir Dir2, float BlendAlpha2, optional bool fTorsoOnly );
function StopNinePointBlending();
function StartFeedingAmmo();
function StopFeedingAmmo();

function int WeaponCount()
{
	local int		nCount;
	local Inventory	anItem, anLastItem;

	nCount = 0;
	anItem = Inventory;
	while( (anItem != None) && (anLastItem != anItem) )
	{
		if (gbxWeapon(anItem) != None)
			nCount++;
		anLastItem = anItem;
		anItem = Inventory.Inventory;
	}

	return nCount;
}

function JoinUnit( name UnitTag, optional bool bForceBecomingLeader )
{
	local Unit U;
	//Log( " gbxPawn::JoinUnit()", 'MP' );

	foreach DynamicActors( class'Unit', U, UnitTag ) break;

	if( UnitTag != '' && UnitTag != 'None' && U == None )
	{
		// Couldn't find the unit, so create it.
		U = Spawn( class'Unit' );
		U.Tag = UnitTag;
		U.UnitType = UnitType_None;
	}

	//Log( self$" gbxPawn::JoinUnit() U="$U, 'MP' );

	LeaveCurrentUnit();

	if( U != None )
	{
		U.AddMember( Self );

		if( bForceBecomingLeader )
		{
			U.SetLeader( Self );
		}
	}
}

function LeaveCurrentUnit()
{
	if( MyUnit != None )
	{
		MyUnit.RemoveMember( Self );
	}

	MyUnit = None;
}

function bool IsInUnit( Unit aUnit )
{
	return aUnit == MyUnit && aUnit != None;
}

function BecomingLeader( Unit ledUnit )
{
	// This is called to notify the pawn that it is becoming the leader of
	// the ledUnit.

	if( gbxPlayerController( Controller ) != None )
	{
		gbxPlayerController( Controller ).BecomingLeader( ledUnit );
	}
	if( gbxAIController( Controller ) != None )
	{
		gbxAIController( Controller ).BecomingLeader( ledUnit );
	}
}

function SetFormationPosition(int position)
{
	FormationPosition = position;
}

function int GetFormationPosition()
{
	return FormationPosition;
}

//------------------------------------------------------------------
// Play All Speeches - Debug Mechanism
//------------------------------------------------------------------
function PlayAllSpeeches()
{
	local int sndIdx;
	local name speechName;

	for( sndIdx=0; sndIdx<VoiceType.MAX_SPEECH_SOUND_INFOS; ++sndIdx )
	{
		speechName = VoiceType.GetKeyName( sndIdx );

		if( speechName != '' )
		{
			PlaySound(
				VoiceType.GetSound( speechName ),
				SLOT_Talk,
				VoiceType.GetVolume( speechName ),
				false,
				VoiceType.GetRadius( speechName ),
				VoiceType.GetPitch( speechName ),
				,
				true
			);
		}
	}
}

//------------------------------------------------------------------
// Play Battle Dialogue
//------------------------------------------------------------------
function float PlayBattleDialogue( Name nameSpeech, Pawn Speaker, Pawn Listener, optional Name nameKey, optional out int iSoundHandle )
{
	local vector SpeakerPos, ListenerPos, SpeakerToListener;
	local float flDist, flDuration;
	local string strSound, strSoundName, strType, strOrigType;
	local name keyName;
	local sound sndDialogue;

	if( nameSpeech == '' )
	{
		Log( "gbxPawn::PlayBattleDialogue(): nameSpeech Invalid!", 'RSC' );
		return 0.0;
	}

	flDuration = 0;
	iSoundHandle=-1;

	if( Speaker == None || Listener == None || Speaker==Listener )
	{
		//Log( "gbxPawn::PlayBattleDialogue(): Speaker/Listener invalid ==> Speaker=" $ Speaker $ ", Listener=" $ Listener $ ", nameSpeech=" $ nameSpeech, 'RSC' );
		
		// figure out which sound to play
		keyName = VoiceType.GetGroupMember( nameSpeech );
		//log( "gbxPawn::PlayBattleDialogue() - " $ VoiceType $ ".GetGroupMember( " $ nameSpeech $ " ) returned " $ keyName, 'RSC' );
		if( keyName == '' )
		{
			log( "gbxPawn::PlayBattleDialogue() - keyName Invalid for " $ nameSpeech, 'RSC' );
			return 0.0;
		}
		
		strSoundName = VoiceType.GetSoundName( keyName );
		//log( "gbxPawn::PlayBattleDialogue() - " $ VoiceType $ ".GetSoundName( " $ keyName $ " ) returned " $ strSoundName, 'RSC' );
		if( strSoundName == "" )
		{
			log( "gbxPawn::PlayBattleDialogue() - strSoundName Invalid for " $ keyName, 'RSC' );
			return 0.0;
		}
		
		strSound = VoiceType.GetPackage() $ "." $ strSoundName;
		//log( "gbxPawn::PlayBattleDialogue() - strSound=" $ strSound, 'RSC' );
		if( strSound == "" )
		{
			log( "gbxPawn::PlayBattleDialogue() - strSound Invalid for " $ strSoundName, 'RSC' );
			return 0.0;
		}

	}
	else if( nameKey != '' )	// check if the optional key was provided
	{
		strSoundName = VoiceType.GetSoundName( nameKey );
		//log( "gbxPawn::PlayBattleDialogue() - " $ VoiceType $ ".GetSoundName( " $ nameKey $ " ) returned " $ strSoundName, 'RSC' );
		if( strSoundName == "" )
		{
			log( "gbxPawn::PlayBattleDialogue() - strSoundName Invalid for " $ nameKey, 'RSC' );
			return 0.0;
	}

		strSound = VoiceType.GetPackage() $ "." $ strSoundName;
		//log( "gbxPawn::PlayBattleDialogue() - strSound=" $ strSound, 'RSC' );
		if( strSound == "" )
		{
			log( "gbxPawn::PlayBattleDialogue() - strSound Invalid for " $ strSoundName, 'RSC' );
			return 0.0;
		}
	}
	else // if we get here we should have everything we need, i.e. Speaker, Listener
	{
		// get the distance between the two pawns
		SpeakerPos = Speaker.Location;
		ListenerPos = Listener.Location;
		//log( "gbxPawn::PlayBattleDialogue() - Pawn Locations: SpeakerPos=" $ SpeakerPos $ ", ListenerPos=" $ ListenerPos, 'RSC' );

		SpeakerToListener = ListenerPos - SpeakerPos;
		flDist = VSize( SpeakerToListener );
		log( "gbxPawn::PlayBattleDialogue() - SpeakerToListener=" $ SpeakerToListener $ ", dist=" $ flDist, 'RSC' );

		// figure out which sound to play
		keyName = VoiceType.GetGroupMember( nameSpeech );
		//log( "gbxPawn::PlayBattleDialogue() - " $ VoiceType $ ".GetGroupMember( " $ nameSpeech $ " ) returned " $ keyName, 'RSC' );
		if( keyName == '' )
		{
			//log( "gbxPawn::PlayBattleDialogue() - keyName Invalid for " $ nameSpeech, 'RSC' );
			return 0.0;
		}		
		
		strSoundName = VoiceType.GetSoundName( keyName );
		//log( "gbxPawn::PlayBattleDialogue() - " $ VoiceType $ ".GetSoundName( " $ keyName $ " ) returned " $ strSoundName, 'RSC' );
		if( strSoundName == "" )
		{
			//log( "gbxPawn::PlayBattleDialogue() - strSoundName Invalid for " $ keyName, 'RSC' );
			return 0.0;
		}

		strOrigType = Left( strSoundName, 1 );
		// if we are far away, and this is the player and we are not trying to speak softly, play LOUD
		if( flDist > 1250 && Speaker.IsHumanControlled() && strOrigType != "S" )
		{
			strType = "L";
		}
		else if( flDist > 250 && strOrigType != "S" )	// if we are closer and not trying to speak softly, play MEDIUM
		{
			strType = "M";
		}
		else	// otherwise try SOFT
		{
			strType = "S";
		}

		//
		// GBX:RSC 9/7/05 - this was changed to curb log spam from the sound engine trying to load missing sounds too often
		//

		//if( flDist < 3000 || strOrigType == "S" )	// play the soft version at 3 meter
		//{
		//	strType = "S";
		//}
		//else if( flDist < 6000 )	// play the medium version at 6 meters
		//{
		//	strType = "M";
		//}
		//else // must be farther than the medium range so use the loud version
		//{
		//	strType = "L";
		//}
		strSound = VoiceType.GetPackage() $ "." $ strType $ Right( strSoundName, Len(strSoundName)-1 );
		//log( "gbxPawn::PlayBattleDialogue() - strSound=" $ strSound, 'RSC' );
	}

	// load the sound
	//log( "gbxPawn::PlayBattleDialogue() - Loading " $ strSound, 'RSC' );
	sndDialogue = sound( DynamicLoadObject( strSound, class'Sound' ) );
	
	// if we couldn't load the sound for some reason try the medium one just in case
	if( sndDialogue == None )
	{
		if( strType != "M" ) // try to load the medium version for fallback if we haven't already
		{
			strType = "M";
			strSound = VoiceType.GetPackage() $ "." $ strType $ Right( strSoundName, Len(strSoundName)-1 );

			// load the sound
			//log( "gbxPawn::PlayBattleDialogue() - Loading " $ strSound $ " (2nd attempt)", 'RSC' );
			sndDialogue = sound( DynamicLoadObject( strSound, class'Sound' ) );

			if( sndDialogue == None )
			{
				//log( "gbxPawn::PlayBattleDialogue() - DynamicLoadObject (2nd attempt) Failed for sound " $ strSound, 'RSC' );
				return 0.0;
			}
		}
		else
		{
			//log( "gbxPawn::PlayBattleDialogue() - DynamicLoadObject Failed for sound " $ strSound, 'RSC' );
			return 0.0;
		}
	}

	// we should have a valid sound at this point, let's try to play it
	//log( "gbxPawn::PlayBattleDialogue() - PlaySpeechDirect( " $ strSound $ ", " $ nameSpeech $ " )", 'RSC' );
	if( !PlaySpeechDirect( sndDialogue, nameSpeech, iSoundHandle ) )
	{
		//log( "gbxPawn::PlayBattleDialogue() - PlaySpeechDirect Failed for sound " $ strSound, 'RSC' );
		return 0.0;
	}

	flDuration = GetSoundDuration( sndDialogue );
	//log( "gbxPawn::PlayBattleDialogue() - flDuration=" $ flDuration, 'RSC' );

	return flDuration;
}

//------------------------------------------------------------------
// Play Speech
//------------------------------------------------------------------
function float PlaySpeech(Name nameSpeech, optional Name nameKey, optional out int iSoundHandle )
{
	local name		nameGroup;
	local Sound		sndSpeech;
	local String	strSpeech, strPackage, strSound;
	local float flDuration;

	if ( VoiceType == None )
	{
		return 0.0f;
	}

	iSoundHandle = -1;

	// if nameKey is specified, then the caller wants a specific sound played
	if( nameKey != '' )
		nameGroup = nameKey;
	else
		nameGroup = VoiceType.GetGroupMember( nameSpeech );

	if( nameGroup != '' )
	{
		nameSpeech = nameGroup;
	}
	else 
	{
		log( "gbxPawn::PlaySpeech() - Invalid GroupName: " $ nameGroup, 'RSC' );
		return 0.0;
	}

	strSpeech = VoiceType.GetSoundName( nameSpeech );
	strPackage = VoiceType.GetPackage();
	strSound = strPackage $ "." $ strSpeech;

	//log( "gbxPawn::PlaySpeech() - strSound=" $ StrSound, 'RSC' );
	sndSpeech = sound( DynamicLoadObject( strSound, class'Sound' ) );

	if( sndSpeech == None )
	{
		//log( "gbxPawn::PlaySpeech() - DynamicLoadObjectFailed on " $ strSound, 'RSC' );
		return 0.0;
	}

	if( !PlaySpeechDirect( sndSpeech, nameSpeech, iSoundHandle ) )
	{
		//log( "gbxPawn::PlaySpeech() - PlaySpeechDirect Failed for sound " $ strSound, 'RSC' );
		return 0.0;
	}

	flDuration = GetSoundDuration( sndSpeech );
	//log( "gbxPawn::PlaySpeech() - flDuration=" $ flDuration, 'RSC' );

	return flDuration;
}


//------------------------------------------------------------------
// Play Speech Direct
//------------------------------------------------------------------
function bool PlaySpeechDirect( sound snd, name nameSpeech, optional out int iSoundHandle )
{
	local bool bLipSync;
	local Controller C;
	local gbxPlayerController PC;

	if( snd == None )
	{
		log( "ERROR: gbxPawn::PlaySpeechDirect() - snd is None for speech " $ nameSpeech, 'RSC' );
		return false;
	}
	//log( "gbxPawn::PlaySpeechDirect() - snd= " $ snd $ ", nameSpeech=" $ nameSpeech, 'RSC' );

	bLipSync = false;
	if ((Level.NetMode == NM_Standalone) )
	{
		PC = gbxPlayerController(Level.GetLocalPlayerController());

		// is this Pawn close enough to the player to see lipsynching?
		if ( (PC != None) && (PC.Pawn != None) && (VSize(PC.Pawn.Location - Location) < 1500.0) )
		{
			bLipSync = true;
		}
	}
	//log( "gbxPawn::PlaySpeechDirect() - bLipSync=" $ bLipSync, 'RSC' );

	if (Level.NetMode == NM_Standalone)
	{
		if( VoiceType.GetPackage() == "BD_HARTSOCK" || VoiceType.GetPackage() == "BD_BAKER" )
		{
			//log( "gbxPawn::PlaySpeechDirect() - PlayOwnedSoundSP(" $ snd $ ")", 'RSC' );
			PlayOwnedSound( snd, SLOT_Talk );
		}
		else
		{
			//log( "gbxPawn::PlaySpeechDirect() - PlaySoundSP(" $ snd $ ")", 'RSC' );
			iSoundHandle = PlaySound(
				snd,
				SLOT_Talk,
				VoiceType.GetVolume( nameSpeech ),
				false,
				VoiceType.GetRadius( nameSpeech ),
				VoiceType.GetPitch( nameSpeech ),
				,
				bLipSync
			);
		}

	}
	else
	{
		// if Level.ControllerList is populated, we are the server
		if( Level.ControllerList != None )
		{
				// if the package is command dialogue, this is a squad command
			if( VoiceType.GetPackage() == "BD_HARTSOCK" || VoiceType.GetPackage() == "BD_BAKER" ||
				VoiceType.GetPackage() == "BD_CMD_GER_A" || VoiceType.GetPackage() == "BD_CMD_GER_B" ||
				VoiceType.GetPackage() == "BD_CMD_EGA_A" || VoiceType.GetPackage() == "BD_CMD_EGA_B" ||
				VoiceType.GetPackage() == "BD_CMD_ENG_A" || VoiceType.GetPackage() == "BD_CMD_ENG_B" )
			{
				//log( "gbxPawn::PlaySpeechDirect() - PlayOwnedSoundMPA(" $ snd $ ")", 'RSC' );
				iSoundHandle = PlayLocalSound( snd, SLOT_Talk );
				//PlayRemoteSound( snd, SLOT_Talk );	// play command for other clients
			}
			else
			{
				if( /*PC.GameReplicationInfo.GameType == GT_SKIRMISH ||*/ Level.bEnableClientBattleDialogue )
				{
					//log( "gbxPawn::PlaySpeechDirect() - PlaySoundMP(" $ snd $ ")", 'RSC' );
					iSoundHandle = PlaySound(
						snd,
						SLOT_Talk,
							VoiceType.GetVolume( nameSpeech ),
						false,
							VoiceType.GetRadius( nameSpeech ),
							VoiceType.GetPitch( nameSpeech ),
						,
						bLipSync
					);
				}
				else
				{
					// FROM BIA 1.0 - Multiplayer
					//if we get here we are the server trying to play battle dialogue
					//Look through units this way so that we can always find the player, even if he is dead
					for (C = Level.ControllerList; C != None; C=C.NextController)
					{
						PC = gbxPlayerController(C);

						//log( "gbxPawn::PlaySpeechDirect() - PC=" $ PC $ ", MyUnit=" $ MyUnit $ ", MyUnit.SuperUnit=" $ MyUnit.SuperUnit $ ", PC.LastPlayerUnit=" $ PC.LastPlayerUnit, 'RSC' );
						if (PC != None && MyUnit != None && MyUnit.SuperUnit != None && PC.LastPlayerUnit == MyUnit.SuperUnit)
						{
							//log( "gbxPawn::PlaySpeechDirect() - " $ PC $ ".PlaySoundMPA(" $ self $ ", " $ snd $ ")", 'RSC' );
							iSoundHandle = PC.ClientPlaySoundForPawn(
								self,
								snd,
								SLOT_Talk,
								VoiceType.GetVolume( nameSpeech ),
								false,
								VoiceType.GetRadius( nameSpeech ),
								VoiceType.GetPitch( nameSpeech ),
								,
								bLipSync
							);

							break;	// take out the break in order to play battle dialogue for all clients
						}
					}
				}
			}
		}
		else	// if we get here, we are on the client in mutliplayer/skirmish trying to play a squad command 
		{
			//log( "gbxPawn::PlaySpeechDirect() - Level.ControllerList=None", 'RSC' );
			if( VoiceType.GetPackage() == "BD_HARTSOCK" || VoiceType.GetPackage() == "BD_BAKER" ||
				VoiceType.GetPackage() == "BD_CMD_GER_A" || VoiceType.GetPackage() == "BD_CMD_GER_B" ||
				VoiceType.GetPackage() == "BD_CMD_EGA_A" || VoiceType.GetPackage() == "BD_CMD_EGA_B" ||
				VoiceType.GetPackage() == "BD_CMD_ENG_A" || VoiceType.GetPackage() == "BD_CMD_ENG_B" )
			{
				//log( "gbxPawn::PlaySpeechDirect() - PlayOwnedSoundMPB(" $ snd $ ")", 'RSC' );
				iSoundHandle = PlayLocalSound( snd, SLOT_Talk );
				//PlayRemoteSound( snd, SLOT_Talk );	// play command for other clients
			}
		}
	}

	if( iSoundHandle < 0 )
	{
		//log( "WARNING: gbxPawn::PlaySpeechDirect() - iSoundHandle=" $ iSoundHandle, 'RSC' );
		return false;
	}

	//log( "gbxPawn::PlaySpeechDirect() returned true (iSoundHandle=" $ iSoundHandle $ ")", 'RSC' );
	return true;
}

event StopSpeech( int SoundHandle )
{
	if ( SoundHandle > -1 )
	{
		if (Level.NetMode == NM_Standalone)
		{		
			StopSound( SoundHandle );
		}
		else
		{
			// TODO: stop speech in MP
		}
	}
}

function Cue GetCuePlayerSayingMyName()
{
	if ( VoiceType != None )
		return VoiceType.GetCuePlayerSayingMyName();
	else
		return None;
}

// GBX:PAD: These are accessor functions for outside code (e.g. the mind) to call when trying to set up the weapon related
// functions.

//-------------------------------------
// GBX:PAD: Weapon switching functions
//-------------------------------------

simulated function bool CanToggleWeapon()
{
	local	Inventory	anItem, aNewItem;

	if( Level.IsPaused() )
		return false;

	anItem = Inventory;
	while (anItem != None)
	{
		if ((gbxWeapon(anItem) != None) && (anItem != Weapon))
			if (gbxWeapon(anItem).m_eWeaponType == WeaponPrimary)
			{
				aNewItem = Weapon(anItem);
				break;
			}
		anItem = anItem.Inventory;
	}
	if (anItem != None)
		return true;
		
	return false;
}

// Toggle between the two character held weapons
simulated function ToggleWeapon()
{
	local	Inventory	anItem;

	if( Level.IsPaused() )
		return;

	if (Weapon.ClientState != Weapon.EWeaponClientState.WS_ReadyToFire)
		return;
		
	if ( Weapon == None )
	{
		anItem = Inventory;
		while (anItem != None)
		{
			if (gbxWeapon(anItem) != None)
				if (gbxWeapon(anItem).m_eWeaponType == WeaponPrimary)
				{
					PendingWeapon = Weapon(anItem);
					break;
				}
			anItem = anItem.NextWeapon(None, None);
		}
		if (anItem != None)
			ChangedWeapon();

		return;
	}

	if ((gbxWeapon(Weapon) != None) && !gbxWeapon(Weapon).m_fCanZoom)
	{
		return;
	}
	
	if ( PendingWeapon != None )
		PendingWeapon = Inventory.NextWeapon(None, PendingWeapon);
	else
		PendingWeapon = Inventory.NextWeapon(None, Weapon);

	if ( PendingWeapon != None )
		Weapon.PutDown();
}

// Set the characters weapon to a specific one (mostly used for setting mounted weapons).
function SetWeapon( Weapon aWeapon )
{
	PendingWeapon = aWeapon;

	//if (PendingWeapon != None)
	if ( Weapon != None )
	{
		Weapon.PutDown();
	}
	else
	{
		ChangedWeapon();
	}
}

//----------------------------------------------------------------------
// GBX:PAD: Weapon interaction functions (e.g. fire, reload, check ammo)
//----------------------------------------------------------------------

function SetWeaponAimedState( EWeaponAimedStateTypes eNewState )
{
	if (eWeaponAimedState != eNewState)
	{
		log(self$".SetWeaponAimedState( "$eNewState$" )", 'pad' );
		eWeaponAimedState = eNewState;
		PlayWaiting();
		if (eWeaponAimedState == WAS_Relaxed)
		{
			bDoTorsoTwist = false;
		}
		else
		{
			bDoTorsoTwist = true;
		}
	}
}

function bool TestWeaponAimedState( EWeaponAimedStateTypes eState )
{
	return (eWeaponAimedState == eState);
}

function bool IsWeaponFiring()
{
	if (gbxWeapon(Weapon) != None)
	{
		return gbxWeapon(Weapon).IsWeaponFiring();
	}
	else
		return false;
}

// Start the character firing their weapon
function StartFiringWeapon()
{
	if (gbxWeapon(Weapon) != None)
	{
		gbxWeapon(Weapon).StartFiringWeapon();
	}
}

// Stop the character's firing their weapon
function StopFiringWeapon()
{
	if (gbxWeapon(Weapon) != None)
	{
		gbxWeapon(Weapon).StopFiringWeapon();
	}
}

// Start the character firing a burst from their weapon
event FireWeaponBurst( int nNumShots )
{
	if (gbxWeapon(Weapon) != None)
	{
		gbxWeapon(Weapon).FireWeaponBurst( nNumShots );
	}
}

// Cause the character to manually reload their weapon
simulated function ReloadWeapon()
{
	if (gbxWeapon(Weapon) != None)
		gbxWeapon(Weapon).ReloadWeapon();
}

// Check to see if the character is in a state where they can fire
function bool CanFireWeapon()
{
	if (gbxWeapon(Weapon) != None)
		return gbxWeapon(Weapon).CanFireWeapon();
	return false;
}

// Check to see if the character has adequete ammo
function bool IsWeaponAmmo()
{
	return true;
}

// Check to see if the character is low on ammo
function bool IsWeaponAmmoLow()
{
	return true;
}

//--------------------------------------------------------------------
// GBX:PAD: Disposition altering functions (e.g. stand, crouch, prone)
//--------------------------------------------------------------------

function bool IsCrouchedOrGoingToCrouch()
{
	return bIsCrouched || bWantsToCrouch;
}

// Transition the character to a crouching position
function StartGoingToCrouch( optional bool bSkipAnim )
{
	if (bIsCrouched)
		return;

	log(self$".StartGoingToCrouch() - "$bIsCrouched$" - "$m_fDispositionAnimPlaying, 'pad');
	bWantsToCrouch = true;
	bWantsToGoProne = false;
//	m_fStartDispositionChange = true;
}

// Transition the character to a prone position
function StartGoingToProne()
{
	if (bIsProne)
		return;

//	bWantsToGoProne = true;
//	bWantsToCrouch = false;
//	m_fStartDispositionChange = true;
}

// Transition the character to a standing position
function StartGoingToStand( optional bool bSkipAnim )
{
	if (!bIsCrouched && !bIsProne)
		return;

	log(self$".StartGoingToCrouch() - "$bIsCrouched$" - "$m_fDispositionAnimPlaying, 'pad');
	bWantsToCrouch = false;
	bWantsToGoProne = false;

//	m_fStartDispositionChange = true;
}

function StartThirdPersonReload()
{	
	// AI-controlled NPCs only: 1st person reload animation has to wait for the 3rd person reload anim to finish.
	if ( !IsHumanControlled() )
	{
		m_bReloadingThirdPerson = true;
		ThirdPersonReloadStartTime = Level.TimeSeconds;
	}
}

function StopThirdPersonReload()
{
	// AI-controlled NPCs only: 1st person reload animation has to wait for the 3rd person reload anim to finish.
	if ( !IsHumanControlled() )
	{
		m_bReloadingThirdPerson = false;
		ThirdPersonReloadStartTime = 0.0f;
		
		if ( Weapon != None )
			Weapon.NotifyThirdPersonReloadFinished();
	}
}

function bool IsReloadingThirdPerson()
{
	// AI-controlled NPCs only: 1st person reload animation has to wait for the 3rd person reload anim to finish.
	if ( !IsHumanControlled() )
	{
		if ( m_bReloadingThirdPerson && Level.TimeSeconds > (ThirdPersonReloadStartTime + 4.0f ) )
		{
			StopThirdPersonReload();
		}

		return m_bReloadingThirdPerson;
	}
	else
	{
		return false;
	}
}

function StartFlinching() 
{
	m_bFlinching = true;
	FlinchStartTime = Level.TimeSeconds;
	m_fWeaponRightHand = true;
	Weapon.AttachToPawn( self );
}

function StopFlinching() 
{
	m_bFlinching = false;
	FlinchStartTime = 0.0f;
}

function bool IsFlinching()
{
	if ( m_bFlinching && Level.TimeSeconds > (FlinchStartTime + 4.0f ) )
	{
		StopFlinching();
	}

	return m_bFlinching;
}

//-------------------------------------------------------------------------------------
// GBX:PAD: Visual behavior altering functions (e.g. facial expression, gestures, etc).
//-------------------------------------------------------------------------------------

// Set the facial animation that will be blended in above the neck bone
// The actual code for this function is defined elsewhere, but I put the comment here so that it would be with all the
// other pawn access functions.
function AnimFacialExpression( name szFacialAnim, optional float Rate, optional float Tween, optional float Blend )
{
}

// allow periodic and/or situational updated of Pawn's facial expression
function SetFacialExpression( name szFacialAnim )
{
}

// Play a gesture animation.  If bTorsoOnly is set, the gesture will only be played above the hip bone, and it can be
// played while in motion.  If bNoInterrupt is set, then the animation will have to fully play out before other animations
// such as firing or reloading can be run.
//
// True == Queued up an animation.  False == Couldn't play an anim.
function bool PlayGestureAnim( name szGestureAnim, bool bNoInterrupt )
{
	return false;
}

// GBX:naj - added 9/23/03
function bool ApproveShot()
{
	// Override me.
	return true;
}

//--------------------------------------
// GBX:naj: Teammate/Enemy iterator functions.
//--------------------------------------
native function int GetNextTeammate( int index, out gbxPawn gbxP );
native function int GetNextTeammateByTeam( int team, int index, out gbxPawn gbxP );
native function int GetNextEnemy( int index, out gbxPawn gbxP );
native function int GetNextEnemyByTeam( int team, int index, out gbxPawn gbxP );

//--------------------------------------
// GBX:pad: Weapon bob functions.
//--------------------------------------
native function CalculateWalkingWalkBob( float DeltaTime, Vector Y );

//--------------------------------------
// GBX:PAD: Focus/aim related functions.  NOTE: Facing indicates the orientation of the body, LookingAt indicates
// the orientation of the head and eyes.
//--------------------------------------

// Is the body facing the target actor?
function bool IsFacingTarget()
{
	return Controller.IsFacingFocus();
}

// Is the body facing a given rotator?
function bool IsFacingRotator( rotator testRot, int Threshold )
{
	local int diff;

	diff = testRot.Yaw - Rotation.Yaw;
	diff = abs(diff);

	if ( diff > 32768)
		diff = 65536 - diff;
	
	if( diff > Threshold )
		return false;

	return true;
}

// Is the weapon aiming toward the target actor?
function bool IsAimingAtTarget()
{
	if (DrawType == DT_StaticMesh)
		return true;
		
	return (bIsAtAiming && TorsoLookAt);
}

// Is the eyes and/or head facing the target actor?
function bool IsLookingAtTarget()
{
	if (DrawType == DT_StaticMesh)
		return true;

	return bIsAtLooking;
}

// Set a target for the body to face.  If bOverrideHead is set, then also focus the head to look at this target.
function SetFacingTarget( Actor aTarget, bool bOverrideHead, bool bOverrideTorso )
{
	if (bOverrideHead)
	{
		StopLookAt( true, true, false );
	}

	if (bOverrideTorso)
	{
		StopLookAt( false, false, true );
	}

	log(self$".SetFacingTarget( "$aTarget$", "$bOverrideHead$", "$bOverrideTorso$" )", 'pad');
	Controller.Focus = aTarget;		// TODO Set mind focus here?
}

// This is mostly for internal use.  Basically, reset the nine point blend when we aren't aiming at anything
function ResetNinePointBlend()
{
}

// GBX:naj - added 9/14/03 - Set an aiming target by vector.  Mostly for use with turret weapons.
function SetAimingAtVector( Vector TargetVect )
{
	// TBD
}

// Set a target for the weapon to aim toward.
function SetAimingAtTarget( Actor aTarget )
{
	if (aTarget == None)
	{
		StopLookAt( false, false, true );
		ResetNinePointBlend();
		ResetLookAtImmediate( false, false, true );
	}
	else
	{
		log(self$".SetAimAtTarget( "$aTarget$" )", 'pad');
		SetAimAtTarget( aTarget, true );
	}
}

// Set a target for the head to look at.
function SetLookingAtTarget( Actor aTarget, optional name szLookBoneName )
{
	if (!bPawnLooksAtTargets)
		return;

	if (aTarget == None)
	{
		ResetLookAt( true, true, false );
	}
	else
	{
		log(self$".SetLookAtTarget( "$aTarget$" )", 'pad');
		SetLookAtTarget( aTarget, true, true );
		if (aTarget.IsA('gbxPawn'))
		{
			gbxPawn(aTarget).m_szLookBoneName = szLookBoneName;
		}
	}
}

event bool ClaimNavPoint(ActorLite NavPointToClaim)
{
	local Pawn NavPointClaimant;
	local Pawn MyNavPointClaimant;

	if (NavPointToClaim == None)
	{
		Log(name $ " - ClaimNavPoint: ERROR - NavPointToClaim is NULL!!!");
		return false;  // can't claim null points
	}

	// I can only claim points that aren't already claimed (or are already claimed by me)
	NavPointClaimant = None;
	if (NavPointToClaim.bIsNavigationPoint)
		NavPointClaimant = NavigationPoint(NavPointToClaim).Claimant;
	else if (NavPointToClaim.bIsNavigationPointLite)
		NavPointClaimant = NavigationPointLite(NavPointToClaim).Claimant;

	if ((NavPointClaimant == None) || (NavPointClaimant == self))
	{
		// Unclaim my prior navpoint
		if (MyClaimedNavPoint != None)
		{
			MyNavPointClaimant = None;
			if (MyClaimedNavPoint.bIsNavigationPoint)
				MyNavPointClaimant = NavigationPoint(MyClaimedNavPoint).Claimant;
			else if (MyClaimedNavPoint.bIsNavigationPointLite)
				MyNavPointClaimant = NavigationPointLite(MyClaimedNavPoint).Claimant;

			if (MyNavPointClaimant != self)
			{
				Log(name $ " - ClaimNavPoint: ERROR - MyClaimedNavPoint "$MyClaimedNavPoint.Name$" is claimed by " $MyNavPointClaimant);
				return false;
			}

			if (MyClaimedNavPoint.bIsNavigationPoint)
				NavigationPoint(MyClaimedNavPoint).Claimant = None;  // release my previously claimed NavPoint
			else if (MyClaimedNavPoint.bIsNavigationPointLite)
				NavigationPointLite(MyClaimedNavPoint).Claimant = None;  // release my previously claimed NavPoint
		}

		if (NavPointToClaim.bIsNavigationPoint)
			NavigationPoint(NavPointToClaim).Claimant = self;
		else if (NavPointToClaim.bIsNavigationPointLite)
			NavigationPointLite(NavPointToClaim).Claimant = self;

		MyClaimedNavPoint = NavPointToClaim;
		return true;
	}

	Log(name $ " - ClaimNavPoint: ERROR - NavPointToClaim "$NavPointToClaim.Name$" is already claimed by " $ NavPointClaimant.name, 'pawn' );
	return false;  // can't claim points already claimed by someone else
}

event UnClaimNavPoint()
{
	local Pawn NavPointClaimant;
	
	// Unclaim my prior navpoint
	if (MyClaimedNavPoint != None)
	{
		NavPointClaimant = None;
		if (MyClaimedNavPoint.bIsNavigationPoint)
			NavPointClaimant = NavigationPoint(MyClaimedNavPoint).Claimant;
		else if (MyClaimedNavPoint.bIsNavigationPointLite)
			NavPointClaimant = NavigationPointLite(MyClaimedNavPoint).Claimant;

		if (NavPointClaimant != self)
		{
			Log(name $ " - UnClaimNavPoint: ERROR - MyClaimedNavPoint "$MyClaimedNavPoint$" is claimed by " $NavPointClaimant);
			return;
		}

		if (MyClaimedNavPoint.bIsNavigationPoint)
			NavigationPoint(MyClaimedNavPoint).Claimant = None;  // release my previously claimed NavPoint
		else if (MyClaimedNavPoint.bIsNavigationPointLite)
			NavigationPointLite(MyClaimedNavPoint).Claimant = None;  // release my previously claimed NavPoint

		MyClaimedNavPoint = None;
	}
}

event SetMyRecentlyTouchedNavPoint(ActorLite NavPoint)
{
	MyRecentlyTouchedNavPoint = NavPoint;
}

simulated function SetWeaponAnims( class<ItemPawnAnimInfo> AnimInfoClass, bool bUnlinkOldAnims )
{
	local MeshAnimation	aMeshAnim;

	if (Level.bUrbanCover)
	{
		aMeshAnim = MeshAnimation(DynamicLoadObject("a_corner_city.a_corner_city",class'MeshAnimation'));
	}
	else
	{
		aMeshAnim = MeshAnimation(DynamicLoadObject("a_corner_standard.a_hold_rifle",class'MeshAnimation'));
	}
	if (aMeshAnim != None)
	{
		LinkSkelAnim(aMeshAnim);
	}
	PawnAnimInfoClass = AnimInfoClass;
	if ((PawnAnimInfoClass.Default.WeaponAnimSet != "") && (PawnAnimInfoClass.Default.WeaponAnimSet != CurMeshAnimName))
	{
		aMeshAnim = MeshAnimation(DynamicLoadObject(PawnAnimInfoClass.Default.WeaponAnimSet,class'MeshAnimation'));
		if (aMeshAnim != None)
		{
			if ((MeshAnim != None) && bUnlinkOldAnims)
				UnlinkSkelAnim(MeshAnim, false);
			if (LinkSkelAnim(aMeshAnim))
			{
				MeshAnim = aMeshAnim;
				MeshAnimName = PawnAnimInfoClass.Default.WeaponAnimSet;
				CurMeshAnimName = MeshAnimName;
			}
			bInitializeAnimation = false;
		}

		// GBX:PAD: In multiplayer, just to make sure we don't end up in a reference pose briefly, make sure to
		// flush the animation queue so no stray idles come in.
		FlushAnimQueueChannel( 0,, true );
		
		// GBX:PAD: I moved these in here since it didn't make sense to call playwaiting and playmoving unless the weapon
		// type actually changed.		
		PlayWaiting();
		PlayMoving();
	}
}

function bool IsTransitioning() { return false; }

function bool IsOkayToUnlink()
{
	// custom death animations can come from other animation sets and we don't want them unloaded when weapons are switched out
	if (bUseCustomDeathAnim)
		return false;

	return !IsTransitioning();
}

event bool GetLastVantagePoint( out ActorLite VantagePoint )
{
	return false;
}

event bool IsFiringFromCover()
{
	if ( IsHumanControlled() || Controller == None || !Controller.IsA( 'gbxAIController' ) )
		return false;
	else
	{
		return gbxAIController( Controller ).IsFiringFromCover();
	}
}

event bool IsCoveredFrom( Vector ThreatLocation, out ActorLite CoverPoint )
{
	return false;
}

simulated event IShotAtYou( gbxPawn Instigator, bool bIsWarningShot ) {} // Implement me.

function NewTargetForSpotter( gbxPawn NewTarget );	// Implement me.

function PointAtSpottedTarget();	// Implement me.

function BreakOutOfJob();			// Implement me.

function bool CanCrewTurret( TurretWeapon TheTurret );		// Implement me.

// Implement me.
function CrewTurret( TurretWeapon NewTurret, class<gbxAIController> NewMindClass, EJobType NewJob );

// Implemented in gbxGameplay.gbxPlayerPawn
function DoMeleeTrauma();
function BeginTraumaCam();
function EndTraumaCam();
function StartTraumaSound();

function ServerChangedWeapon(Weapon OldWeapon, Weapon NewWeapon)
{
	Super.ServerChangedWeapon( OldWeapon, NewWeapon );

	ClientChangedWeapon( Weapon );
}

simulated function ClientChangedWeapon( Weapon newWeapon )
{
	Weapon = newWeapon;
	if ( Weapon != None )
		Weapon.AttachToPawn(self);
}

// amb ---
function vector CameraShake()
{
    local vector x, y, z, shakevect;
    local PlayerController pc;

	if ((Controller == None) || (!Controller.bIsHumanPlayer))
		return shakevect;

    pc = PlayerController(Controller);

    if (pc == None)
        return shakevect;

    GetAxes(pc.Rotation, x, y, z);

    shakevect = pc.ShakeOffset.X * x +
                pc.ShakeOffset.Y * y +
                pc.ShakeOffset.Z * z;

//    return shakevect;
    return (pc.ShakeOffset * 0.9);
}
// --- amb


event Approaching(Actor Other, Vector OtherMovementDirection)
{
	// some other Actor is approaching this gbxPawn...
}


function SetCharacterType( int nCharType )
{
	m_nCharType = nCharType;
	m_nNewCharType = nCharType;
}

simulated function String GetCharacterFacialPackage()
{
	if (CharacterSetupClass != None)
		return CharacterSetupClass.Static.GetCharacterFacialPackage(m_nCharType);
	else
		return "";
}

simulated function Name GetCharacterHead()
{
//	if ((CharacterSetupClass != None) && ((Level.NetMode != NM_StandAlone) || (m_nCharType != 0)))
	if (CharacterSetupClass != None)
		return CharacterSetupClass.Static.GetCharacterHead(m_nCharType);
	else
		return '';
}
simulated function string GetCharacterVoiceType( optional bool bIsDemoBuild )
{
	if (CharacterSetupClass != None)
		return CharacterSetupClass.Static.GetCharacterVoiceType(m_nCharType,bIsDemoBuild);
	else
		return "";
}
simulated function float GetCharacterScale()
{
	if (CharacterSetupClass != None)
		return CharacterSetupClass.Static.GetCharacterScale(m_nCharType);
	else
		return 1.0f;
}
simulated function float GetCharacterRank()
{
	if (CharacterSetupClass != None)
		return CharacterSetupClass.Static.GetCharacterRank(m_nCharType);
	else
		return 0.0f;
}
simulated function string GetCharacterName()
{
	if (CharacterSetupClass == class'CharacterSetupGermany')
		return CharacterSetupClass.Static.GetCharacterName(Level.BaseUnitSkillLevel);
	else
		return CharacterSetupClass.Static.GetCharacterName(m_nCharType);
}

simulated event string GetCharacterRankName()
{
	if (CharacterSetupClass == class'CharacterSetupGermany')
		return CharacterSetupClass.Static.GetCharacterName(Level.BaseUnitSkillLevel);
	else
		return CharacterSetupClass.Static.GetCharacterRankName(m_nCharType);
}

simulated function name GetCharacterFName()
{
	if ( CharacterSetupClass != None )
	{
		return CharacterSetupClass.Static.GetCharacterFName(m_nCharType);
	}
	else
	{
		return '';
	}
}

simulated function string GetCharacterPortrait()
{
	if (CharacterSetupClass == class'CharacterSetupGermany')
	{
//		if (Level.IsXbox())
//		{
			return CharacterSetupClass.Static.GetCharacterPortrait(Level.BaseUnitSkillLevel);
//		}
//		else
//		{
//			return CharacterSetupClass.Static.GetCharacterPortrait(MyUnit.BaseSkillLevel);
//		}
	}
	else
		return CharacterSetupClass.Static.GetCharacterPortrait(m_nCharType);
}

function ClearProtectionTimer()
{
	LongTimerStart = 0.0f;
	ShortTimerStart = 0.0f;	
}

function bool DoWarningShot() 
{ 
	if ( !bEnableProtectionTimers )
		return false;

	// Has protection timer never been used, or has it expired?
	if ( LongTimerStart < 0.00001f || Level.TimeSeconds > ( LongTimerStart + TimerTotalDur ) )
	{		
		LongTimerStart = Level.TimeSeconds;
		ShortTimerStart = LongTimerStart + ( LongTimerDur - ShortTimerDur );
		//log("NAJ**** Starting new Protection Timer at "$LongTimerStart$" ; ShortTimerStart at "$ShortTimerStart$" ; 1st period expires "$(LongTimerStart+LongTimerDur), 'naj' );
		return true;
	}
	// Is the pawn still being protected by the first period of invincibility?
	else if ( Level.TimeSeconds < ( LongTimerStart + LongTimerDur ) )
	{
		//log("NAJ**** Still being protected by first period at "$Level.TimeSeconds, 'naj' );
		return true;
	}
	// Is the pawn being protected by the second period of invincibility?
	else if ( Level.TimeSeconds < ( ShortTimerStart + ShortTimerDur ) )
	{
		//log("NAJ**** Being protected by second period at "$Level.TimeSeconds, 'naj' );
		return true;
	}
	// Has the pawn passed the second invincibility period and entered the "vulnerable" window?
	// If so, let him get damaged and start a second period of invincibility.
	else if ( Level.TimeSeconds < ( ShortTimerStart + ShortTimerDur + VulnerableDur ) )
	{		
		ShortTimerStart = Level.TimeSeconds;
		//log("NAJ**** DAMAGE ALLOWED.  Starting second period at "$ShortTimerStart$" ; expires "$(ShortTimerStart+ShortTimerDur), 'naj' );
		return false;
	}
	// The pawn has survived long enough for the "vulnerable" window to elapse.
	// He's back in the second period of invincibility.
	else
	{		
		ShortTimerStart = Level.TimeSeconds;
		//log("NAJ**** Pawn outlasted vulnerability window.  Starting second period at "$ShortTimerStart$" ; expires "$(ShortTimerStart+ShortTimerDur), 'naj' );
		return true;
	}
}

function RegisterDamageWithProtectionTimer()
{
	//LastDamagedTime = Level.TimeSeconds;
}

/* PossessedBy()
 Pawn is possessed by Controller
*/
function PossessedBy(Controller C)
{
	local MeshAnimation	aMeshAnim;
	local string CharFacialPkg;
	
	Super.PossessedBy( C );

	if ((Controller != None) && (!Controller.bIsHumanPlayer))
	{
		log(self$" emotion package set to "$GetCharacterFacialPackage(), 'pad');
		CharFacialPkg = GetCharacterFacialPackage();
		if (CharFacialPkg != "")
		{
			aMeshAnim = MeshAnimation( DynamicLoadObject(CharFacialPkg, class'MeshAnimation') );
			if (aMeshAnim != None)
			{
				LinkSkelAnim(aMeshAnim);
			}
		}
	}
}

simulated event PostNetReceive()
{
	local MeshAnimation	aMeshAnim;
	local ExtendedAttachmentInfo	anEAInfo;
	local String facialPackage;
	local int			j;
	
	Super.PostNetReceive();
	
	if (Role < ROLE_Authority)
	{
		if (m_nCharType != m_nNewCharType)
		{
			m_nCharType = m_nNewCharType;
			facialPackage = GetCharacterFacialPackage();

			log(self$" emotion package set to a_ev_" $ facialPackage);
			if (facialPackage != "")
			{
				aMeshAnim = MeshAnimation(DynamicLoadObject(facialPackage, class'MeshAnimation'));
				if (aMeshAnim != None)
				{
					LinkSkelAnim(aMeshAnim);
				}
			}

			if (GetCharacterHead() != '')
			{
				if ((ExtendedAttachments.Length <= 0) || (ExtendedAttachments[0] == None))
				{
					anEAInfo = new( Level.Outer ) class'ExtendedAttachmentInfo';
					anEAInfo.m_nmSocketName = 'Head';
					anEAInfo.m_nmPartName = GetCharacterHead();

					ExtendedAttachments[0] = anEAInfo;
					ExtendedAttachments[0].m_AttachedPart = Spawn( class'AttachedPart', self );
				}
				else
				{
					if (GetCharacterHead() != '')
					{
						ExtendedAttachments[0].m_nmPartName = GetCharacterHead();
					}
				}
				
				if (ExtendedSkins.Length > 0)
				{
					for (j = 0; j < ExtendedSkins.Length; j++)
					{
						if (ExtendedSkins[j] != None)
						{
							ExtendedAttachments[0].m_AttachedPart.Skins[j] = ExtendedSkins[j];
						}
					}
				}
				
				if (ExtendedAttachments[0].m_szGroupName != "")
					ExtendedAttachmentNamedGroup( ExtendedAttachments[0].m_AttachedPart, ExtendedAttachments[0].m_szGroupName );
				else
					ExtendedAttachment( ExtendedAttachments[0].m_AttachedPart, ExtendedAttachments[0].m_nmSocketName, ExtendedAttachments[0].m_nmPartName );
			}
				
			SetVoiceType( GetCharacterVoiceType( Level.IsDemoBuild() ) );

			if (m_flLegScale == 1.0f)
			{
				m_flLegScale = GetCharacterScale();
				if (m_flLegScale != 1.0f)
				{
					ChangeCharacterHeight();
				}
			}

			Portrait = Texture( DynamicLoadObject( GetCharacterPortrait(), class'Texture' ));
		}
	}
}

function float GetIdealGroundSpeed();
function float GetIdealBaseMovementRate();

simulated function bool SpecialCalcView( out actor ViewActor, out vector CameraLocation, out rotator CameraRotation )
{
	local vector CamLookAt;

	if(bUseFaceCam)
	{
		// Look at face
		CamLookAt = GetBoneCoords(LeftEye).Origin;
		CameraLocation = CamLookAt + (vect(30, 0, 0) >> CameraRotation);
		CameraRotation = rotator(CamLookAt-CameraLocation);
		return true;
		}
	else
	{
		return super.SpecialCalcView( ViewActor, CameraLocation, CameraRotation );
	}
}

function SetTransitioningToRelaxed( bool bTransitioning )
{
	m_bTransitioningToRelaxed = bTransitioning;
}

event bool UsedBy(Pawn User)
{
	if (m_szUsedByTrigger != '')
	{
		TriggerEvent(m_szUsedByTrigger, Controller, self);
		return true;
	}
		
	return false;
}

event bool CanBeAttackedBy( Weapon aWeapon )
{
	// Overriden in Tank.
	return true;
}

event bool CanBeMeleed()
{
	// Overriden in Tank.
	return true;
}

function bool CanPlaceTNT() { return false; }
function PlaceTNT( Actor Target, TNTTrigger TheTNTTrigger ) {}
function TNTPlantAnimFinished() {}
function TNTMountAnimFinished() {}
function TNTDismountAnimFinished() {}

function bool CanGrenadeTank() { return false; }
function GrenadeTank( gbxPawn Target ) {}
function TankGrenadeAnimZoomIn() {}

simulated function PlayReloadTurret() {}

simulated function ChangeCharacterHeight();
/*
event PreRenderActor()
{
	SetCharacterRank( GetCharacterRank() );
}
*/
function bool RestockWeapons( WeaponLoadoutInfo WeaponInfo, int MaxWeaponPickupsCreated );
function bool RestockUsables( UsableLoadoutInfo WeaponInfo );

native function Vector GetEyePointAtPosture( int Posture, optional Vector FromLocation, optional bool bFromShoulders );

function bool IsNavigating()
{
	if ( Controller == None )
		return false;
	else if ( Controller.IsA( 'gbxAIController' ) )
	{
		return gbxAIController( Controller ).IsNavigating();
	}
	else
		return false;
}

function BlockingVolumeTeamSpecific IsTouchingTeamBlockingVolume()
{
	local BlockingVolumeTeamSpecific v;

	foreach TouchingActors(class'BlockingVolumeTeamSpecific', v)
	{
		return v;
	}

	return None;
}

function bool HasBetterWeaponThan( gbxPawn Other )
{
	local gbxWeapon MyWeapon, OtherWeapon;

	if ( Weapon == None || Other.Weapon == None )
		return false;
	else
	{
		MyWeapon = gbxWeapon( Weapon );
		OtherWeapon = gbxWeapon( Other.Weapon );
		if ( MyWeapon == None || OtherWeapon == None )
			return false;
		else
			return MyWeapon.IsBetterWeaponThan( OtherWeapon );
	}
}

simulated function DoBuzzView() {} // Overriden in gbxPlayerPawn

simulated function CreateTeamLogoShadowByTeam( optional ETeamIdentifier team )
{
	if (team == TEAM_None)
	{
		team = PawnTeam;
	}

	if ( team == TEAM_US )
	{
		CreateTeamLogoShadow("t_interface_mb.shadow_us_star");
	}
	else if ( team == TEAM_German )
	{
		CreateTeamLogoShadow("t_interface_mb.shadow_de_cross");
	}
}

simulated function CreateTeamLogoShadow( string texture )
{
	local BitmapMaterial ShadowTexture;
	ShadowTexture = BitmapMaterial( DynamicLoadObject( texture, class'Texture') );
	
	if ( ShadowTexture != None )
	{
		TeamLogoShadow = Spawn(class'TeamLogoProjector',None,'',Location);
		TeamLogoShadow.ShadowActor = self;
		TeamLogoShadow.LightDirection = vect(0,0,1);
		TeamLogoShadow.LightDistance = 250;
		TeamLogoShadow.MaxTraceDistance = 350;
		TeamLogoShadow.RootMotion = true;
		TeamLogoShadow.InitShadow(ShadowTexture, false);
		TeamLogoShadow.SetDrawScale(1.0);
		TeamLogoShadow.FOV = 1;	
//		TeamLogoShadow.ShadowActor = None;
		TeamLogoShadow.SetProjectorActor( None );
	}
}

simulated function DrawSelfForGBXHud(canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass);

// Override in tank child classes.
function bool IsTank() { return false; }
function bool IsTankCommander() { return false; }
function Pawn GetMyTank() { return None; }
function bool IsTankCommanderButtonedUp() { return true; }
function MakeTankCommanderGoInQuick() {}

simulated function bool DisarmWeapon( name BoneName )
{
	if (Weapon != None)
	{
		return Weapon.DisarmWeapon( BoneName );
	}
	return false;
}

simulated function bool RearmWeapon( name BoneName )
{
	if (Weapon != None)
	{
		return Weapon.RearmWeapon( BoneName );
	}
	return false;
}

function bool RepelsBullets( optional out float CutoffDistance )
{
	CutoffDistance = RepelBulletsCutoffDist;
	return bRepelBullets;
}

function SetRepelBullets( bool bRepel, optional float CutoffDistance )
{
	bRepelBullets = bRepel;
	RepelBulletsCutoffDist = CutoffDistance;
}

function LookAtPlayerOverShoulder( bool bLook ) {}

simulated function DoMeleeLunge();
simulated function CheckMeleeSuccess();
simulated function MortarFire();

simulated event PostRespawnPlay()
{
	Super.PostRespawnPlay();
	
	SetPhysics( PHYS_None );
	m_fRunningTorsoAnim = false;
	G_OverthrowFactor = Default.G_OverthrowFactor;
	G_FrustrationFactor = Default.G_FrustrationFactor;
	m_nCharType = Default.m_nCharType;
	m_nNewCharType = Default.m_nNewCharType;
	
	karma_need_to_wakeup = false;
	bEnableProtectionTimers = true;
}

simulated event int GetDefaultHealth()
{
	return default.Health;
}

simulated function Pawn GetPlayerLeader()
{
	if (MyUnit != None)
	{
		if (MyUnit.SuperUnit != None)
		{
			if (MyUnit.SuperUnit.Leader.Controller.IsA('PlayerController'))
			{
				return MyUnit.SuperUnit.Leader;
			}
		}
		else
		{
			if (MyUnit.Leader.Controller.IsA('PlayerController'))
			{
				return MyUnit.Leader;
			}
		}
	}
	return None;
}

simulated function bool IsSameFireTeamType( Unit aUnit )
{
	if (MyUnit.UnitType == aUnit.UnitType)
	{
		return true;
	}
	return false;
}

simulated function int GetFireTeamType()
{
	log (self$".GetFireTeamType() - "$MyUnit$" - "$MyUnit.UnitType);
	if (MyUnit != None)
	{
		return MyUnit.UnitType;
	}
	else
	{
		return Super.GetFireTeamType();
	}
}

simulated function bool ContainsPawn(gbxPawn SomeOtherPawn)
{
	// does this pawn contain some other pawn (like tank commanders riding in tanks?)...
	return false;
}

simulated function gbxPawn GetInspectorPawn()
{
	return self;
}

defaultproperties
{
	// don't change the default Physics property otherwise guys fall through terrain!!!
	Physics=PHYS_None

	BaseEyeHeight=79.0
	EyeHeight=79.0
	CrouchHeight=51.0

	MeleeRange=+20.0
	ControllerClass=class'Engine.Controller'
//	bMuffledHearing=true
	bMuffledHearing=false  // this is SLOW (does a line check for each sound heard)
	bLOSHearing=false  // this is SLOW (does a line check for each sound heard)

	Buoyancy=+00099.000000
	UnderWaterTime=+00020.000000
	GroundSpeed=+00600.000000
	AirSpeed=+00600.000000
	WaterSpeed=+00300.000000
	AccelRate=+02048.000000
	JumpZ=+00540.000000
	MinJumpZ=+00200.000000
	bCanStrafe=True
	bCanSwim=true
	DrawType=DT_Mesh
	LightBrightness=70
	LightHue=40
	LightSaturation=128
	LightRadius=6
	RotationRate=(Pitch=0,Yaw=30000,Roll=2048)
	AmbientGlow=30
	AirControl=+0.35
	bStasis=false
	bCanCrouch=true
	bCanClimbLadders=True
	bCanPickupInventory=True
	WalkingPct=+0.3
//	SprintPct=1.7
	SprintPct=1.15
	ForceType=FT_DragAlong
	ForceRadius=100
	ForceScale=2.5
	SightRadius=+12000.0
	LoadOut=255
	AttackSuitability=+0.5
	bAcceptAllInventory=true
	bPlayOwnFootsteps=true

	Begin Object Class=KarmaParamsSkel Name=PawnKParams
	KFriction=0.6
	KRestitution=0.3
	KAngularDamping=0.05
	KLinearDamping=0.15
	KBuoyancy=1
	KStartEnabled=True
	KImpactThreshold=500
	KVelDropBelowThreshold=0.01
	KConvulseSpacing=(Min=0.5,Max=2.2)
	bHighDetailOnly=False
	Name="PawnKParams"
	End Object
	KParams=KarmaParams'PawnKParams'

	ViewKickMax=(x=16384,y=2048,z=4096)
	ViewKickReturnLagMax = 0.35
	ViewKickReturnLag = 0.0

	RagImpactCueName="IMPACTS.BODY_GROUND"
	RagImpactSoundInterval=0.25

	RagdollLifeSpan=8
	RagDeathVel=200
	RagInvInertia=4
	RagShootStrength=8000
	RagSpinScale=2.5
	RagDeathUpKick=150
	m_fRunningTorsoAnim=false

	VoiceTypeName="gbxCharacters.VoiceTypeDefault"

	G_MaxTargetRange=3072.0
	G_RangeAccuracyMod=(Min=0.75,Max=2.0)
	G_LobAccuracyMod=(Min=128,Max=1024)
	G_MaxLobHeight=1024.0
	G_OverthrowFactor=0.0
	G_FrustrationFactor=1.0

	bPawnLooksAtTargets=false

	m_fCanTalk=true

	FatigueRecovery_Novice=0.125		// 8 seconds to go from 1 to 0
	FatigueRecovery_Interm=0.154		// 6.5 seconds to go from 1 to 0
	FatigueRecovery_Advanced=0.182		// 5.5 seconds to go from 1 to 0
	FatigueRecovery_Veteran=0.25		// 4 seconds to go from 1 to 0
	//FatigueRecovery_Player=0.125		// 8 seconds
	FatigueRecovery_Player=0.25			// SJP: Reducing per Marc Blondeau's suggestion

	FatigueRate_Sprinting=0.33
	FatigueRate_Running=0.165			
	FatigueRate_Walking=0.03

	FatigueJog_Rotation=1.0				// Maximum jog
	FatigueJog_Suppression=0.02			// Moderate jog (over several bullets)
	//FatigueJog_PostureChange=0.15		// Mild jog
	FatigueJog_PostureChange_AI=0.15			// GBX:naj - Increasing to make sniping more difficult on the PC.
	FatigueJog_PostureChange_Player=1.0		// GBX:naj - Increasing to make sniping more difficult on the PC.

	//FatigueJog_PlayerFiredShot=0.0		// SJP: Reducing per Marc Blondeau's suggestion
	//FatigueJog_PlayerFiredShot=1.0		// GBX:naj - Increasing to make sniping more difficult on the PC.
	FatigueJog_PlayerFiredShot=0.3			// GBX:naj - Decreased because it was too frustrating.
	FatigueJog_PlayerJump=1.0
	FatigueJog_PlayerWarningShot=1.0

	FatigueJogInterval=2.0				// Allow no more than 1 jog in any 2 second period

	m_nCharType=9
	m_nNewCharType=0
	
	karma_need_to_wakeup=false
	bEnableProtectionTimers=true

	EyeHeightDiff=71.0f
	EyeToShoulderHeightDiff=17.0f	

	flSecondaryUIFadeTime = 3;			// Initialize grenade icon fade so that when the game starts it will fade out
	
	SupressTalkToMessage = false;

	bIsVehicle=false
}
