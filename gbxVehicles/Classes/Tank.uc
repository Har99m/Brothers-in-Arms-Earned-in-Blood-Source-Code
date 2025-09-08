class Tank extends gbxTreadCraft
	abstract
	native;


struct native Thruster
{
	var		name	BoneName;					// bone name for this thruster
	var		float	ThrusterOffset;				// amount to offset thruster (repulsor) from origin of track bone
	var		bool	bHasSuspension;				// this track moves up and down based on repulsor contact
	var		bool	bIsSuspensionChanging;
	var		float	SuspensionTravel;			// Z amount suspension will move for this thruster
	var		float	SuspensionTravelRate;		// how fast the suspension changes height in Unreal rotators per second
	var		int		LastThrusterContactState;	// save the previous ThrusterContact state
	var		float	SuspensionPosition;			// current suspension position while changing height
	var		int		NumWheels;					// number of wheels tied to this suspension
	var		int		WheelIndexes[4];			// wheel indexes of wheels which are tied to this suspension
	var		bool	bChecksForWater;			// does this thruster check for WaterVolume?
	var		float	fMakeSplashTime;			// time last splash was made for this thruster
};

struct native TrackWheel
{
	// stuff set in defaultproperties...
	var		int		TrackIndex;		// which track this wheel belongs to
	var		float	WheelRadius;	// radius of this wheel
	var		name	WheelBoneName;	// skeletal mesh bone name for this wheel
	var		bool	bHasSuspension; // this wheel moves up and down based on repulsor contact
	var		bool	bReverseWheelRotation;  // true if wheel rotation needs to be backwards (based on 3DMax bone orientation)

	// stuff calculated while moving...
	var		vector	PreviousLoc;	// previous wheel worldspace location
	var		rotator	CurrentRotation;
};

var array<Thruster>		Thrusters;
var array<TrackWheel>	TrackWheels;
var int NumWheels[2];  // number of wheels on each track

var GbxShaderMaterial LeftTrackMaterial, RightTrackMaterial;
var VariableTexPanner LeftTrackPanner, RightTrackPanner;
var int LeftTrackTextureIndex, RightTrackTextureIndex;

var class<Emitter> TrackDustEmitterClass;
var class<Emitter> TrackSplashEmitterClass;
var float fMakeDustTime;
var float fIsInWaterTime;
var TankSmoke SmokeEmitter;
var vector	SmokeEmitterOffset;
var int		SmokeEmitterDecayIndex;
var float	SmokeEmitterDisableTime;
var float	SmokeEmitterDecayTime;

var TankDeath TankDeathEmitter;
var float fTankDeathTime;  // time when TankDeathEmitter should be destroy and TankBlowedUpEmitter should be spawned
var vector TankDeathEmitterOffset;
var float TankDeathEmitterLifetime;
var float TankDeadSmokeEndDecayTime;

var TankBlowedUp BlowedUpEmitter;
var vector BlowedUpEmitterOffset;
var float fBlowedUpFireDecayTime;
var()	float	FireDecayStartTime;
var()	float	FireDecayRate;
var()	float	FireBurningSoundDecayStart;
var Cue		FireBurningSound;
var string	FireBurningSoundName;
var int		FireBurningSoundHandle;

var()	TNTTrigger	MyTNTTrigger;

var()	float	MaxPitchSpeed;
var()	float	TrackVelocityScale;
var()	float	TrackAvgVel[2];  // average velocity for each track

var Sound	EngineIdleSound;  // engine idle sound is looped
var string	EngineIdleSoundName;
var float	EngineIdleSoundStopTime;  // hack-hack, engine idle sound is played on the Tank actor
var Sound	DrivingSound;  // driving sound is looped
var string	DrivingSoundName;
var float	DrivingSoundStopTime;  // hack-hack, engine driving sound is played on the bullet listener (MyBulletListener)
var bool	bNoSound;  // turn off engine driving/idle sound?
var bool	bForceHatchOpen;  // tank will force the commander hatch open after 50% damage

// main gun damage stuff...
var()	float	DamageMax;
var()	float	DamageRadius;
var()	float	MomentumTransfer;
var()	class<DamageType>	CannonDamageType;
var()	float	AirBurstThreshold;		// Distance from ground where explosion is considered to be exploding in air
var()	float	ShakeRadius;			// radius within which to shake player views
var()	float	ViewRollTime;			// how long to roll the instigator's view
var()	float	RollMag;				// how far to roll view
var()	float	RollRate;				// how fast to roll view
var()	float	OffsetMagVertical;		// max view offset vertically
var()	float	OffsetRateVertical;		// how fast to offset view vertically
var()	float	OffsetMagHorizontal;	// max view offset horizontally
var()	float	OffsetRateHorizontal;	// how fast to offset view horizontally
var()	float	OffsetIterations;		// how many iterations to offset view
var()	float	HeavyTraumaRadius;		// Play 'Heavy Trauma' effect on player if he's within this radius of the grenade

var()	float	BlowupDamageMax;		// Max damage done when the tank explodes

var()	bool	bTriggerOnDeathFired;
var()	name	TriggerOnDeath;
var()	bool	bCrushFriendlyPawns;

// main gun firing animations...
const MAINGUN_ANIM_CHAN1 = 3;
const MAINGUN_ANIM_CHAN2 = 4;
var()	name	MainFireFrontHatchOpen;
var()	name	MainFireFrontHatchClosed;
var()	name	MainFireLeftHatchOpen;
var()	name	MainFireLeftHatchClosed;
var()	name	MainFireRightHatchOpen;
var()	name	MainFireRightHatchClosed;
var()	name	MainFireRearHatchOpen;
var()	name	MainFireRearHatchClosed;

// Nine point blending stuff (for firing mounted machine gun)...
var name	CurNinePointAnim1, CurNinePointAnim2;
var name	ForwardDownAnim, ForwardLevelAnim, ForwardUpAnim,
			LeftDownAnim, LeftLevelAnim, LeftUpAnim,
			RightDownAnim, RightLevelAnim, RightUpAnim;

// Channels used in nine-point blending.
var name NinePointBlendBone;
const NINEPOINT_CHANNEL1 = 17;
const NINEPOINT_CHANNEL2 = 18;

var() TankCommanderPawn CommanderPawn;
var() name TankCommanderTag;
var() CharacterSetup.EUSCharacterTypes	CommanderUSCharType;
var() CharacterSetup.EDECharacterTypes	CommanderDECharType;
var() vector TankCommanderPawnOffset;
var() rotator TankCommanderPawnRotation;
var() vector TankCommanderPawnHitCylinderOffset;
var() rotator TankCommanderPawnHitCylinderRotation;
var() bool bSpawnCommander;
var() bool bTankCommaderInvulnerable;
var   bool bInitCommander;  // has commander been initialized yet?
var   bool bTracksSetUp;

var		bool	bDisablePlayerUseableTriggers;

var()	name	TankHatchOpenIdleAnim;
var()	name	TankHatchClosedIdleAnim;

var()	string	CommanderAnimPkg;
var() array<name> CommanderIdleAnims;
var()	name	CommanderHitPulledInAnim;
var()	name	CommanderFlinchCloseAnim;
var()	name	CommanderOpenHatchAnim;
var()	name	CommanderCloseHatchAnim;
var()	name	CommanderMoveOutAnim;
var()	name	CommanderTankBlownupAnim;

var()	name	TankCommanderHitAnim;
var()	name	TankCommanderFlinchAnim;
var()	name	TankCommanderOpenHatchAnim;
var()	name	TankCommanderCloseHatchAnim;
var()	name	TankCommanderTankBlownupAnim;

// automatically generated corner point stuff...
var vector	CornerPointOffset[8];  // 8 corner points, 2 at front, 2 on left, 2 at rear and 2 on right (in that order)
var int		CornerPointYawRotation[8];
var byte	CornerPointIsLeftCorner[8];  // is this a 'left' corner point?
var byte	CornerPointIsStandingCorner[8];  // does this point provide standing cover?

var int		MinDamageAmount;	// minimum amount of TakeDamage damage to cause Health loss
var int		HitPointsFront;		// how much Health is removed when hit in the front
var int		HitPointsSide;		// how much Health is removed when hit in the side
var int		HitPointsRear;		// how much Health is removed when hit in the rear
var int		HitPointsTurret;	// how much Health is removed when hit in the turret

var() float	PushForce;

var name	TankGrenadePlayerAnim;
var string	TankGrenadeMeshAnimName;
var vector	TankGrenadeMountAnimStartOffset;
var vector	TankGrenadeCameraStartOffset;
var vector	TankGrenadeCameraEndOffset;
var vector	TankGrenadeHeadZoomInOffset;
var int		TankGrenadeYawSet;
var vector	TankGrenadeTeleportOffset;

var()	TankCornerPoint	MyCornerPoints[8];  // two at the front, two on the left, two at the rear and two one the right (in that order)

var() ETankType	TankType;


function bool IsTank() 
{ 
	return true; 
}

function bool IsTankCommanderButtonedUp()
{
	if (CommanderPawn == None)
		return true;  // no commander = hatch closed

	return CommanderPawn.bHatchClosing;
}

// special case if player manages to jump on top of the tank while the commander is still out
function MakeTankCommanderGoInQuick()
{
	Log(name $ ".MakeTankCommanderGoInQuick()", 'Tank');
	if (CommanderPawn != None)
	{
		// do the same sort of stuff that the Idle to Combat state does except don't play the hatch closing animation...
		CommanderPawn.bAllowDamage = false;
		CommanderPawn.bHidden = true;
		CommanderPawn.AddAnimToQueue(CommanderCloseHatchAnim, 90, false, false, false, 1.0, 0.15);
		CommanderPawn.bHatchClosing = true;
		if (CommanderPawn.HitCylinder != None)
			CommanderPawn.HitCylinder.bHidden = true;
		CommanderPawn.GotoState('Combat');

		PlayAnim(TankHatchClosedIdleAnim);
	}
}

simulated function PostNetBeginPlay()
{
	local int index;
	local vector BoneLoc, WheelLoc;
	local vector Offset;

	NumWheels[0] = 0;
	NumWheels[1] = 0;

	// make sure the bone positions are calculated...
	BoneRefresh();

	// create all the thrusters based on bone positions...
	for (index = 0; index < Thrusters.Length; index++)
	{
		BoneLoc = GetBoneCoords(Thrusters[index].BoneName).origin;
		Offset = BoneLoc - Location;

		Thrusters[index].LastThrusterContactState = -1;  // unknown
		Thrusters[index].SuspensionPosition = 0.0f;  // suspension starts at offset of 0 rotation units

		Offset = Offset << Rotation;
		Offset.Z -= (Thrusters[index].ThrusterOffset - HoverCheckDist);

		ThrusterOffsets.Length = ThrusterOffsets.Length + 1;
		ThrusterOffsets[ThrusterOffsets.Length-1] = Offset;

		Thrusters[index].fMakeSplashTime = 0.0f;
	}

	// initialize all the wheel variables...
	for (index = 0; index < TrackWheels.Length; index++)
	{
		NumWheels[TrackWheels[index].TrackIndex]++;

		WheelLoc = GetBoneCoords(TrackWheels[index].WheelBoneName).origin;
		Offset = WheelLoc - Location;

		TrackWheels[index].PreviousLoc = WheelLoc;
		TrackWheels[index].CurrentRotation = rot(0,0,0);
	}

	fMakeDustTime = 0.0f;
	fIsInWaterTime = 0.0f;

	fTankDeathTime = -1.0f;
	SmokeEmitterDisableTime = -1.0f;
	SmokeEmitterDecayIndex = -1;
	TankDeadSmokeEndDecayTime = -1.0f;
	FireBurningSoundDecayStart = -1.0f;

	EngineIdleSoundStopTime = -1.0f;
	DrivingSoundStopTime = -1.0f;

	KarmaSleepTime = -1.0f;

	Super.PostNetBeginPlay();
}

function InitCommander()
{
	local TankCommanderPawnHitCylinder TCPHC;
	local int nHealth;

	if (bSpawnCommander)
	{
		CommanderPawn = spawn(class'TankCommanderPawn', self, TankCommanderTag);

		if (CommanderPawn != None)
		{
			CommanderPawn.PawnTeam = self.PawnTeam;  // commander is on same team as tank

			// Set up the commander's character type, which is used to determine his VoiceType for battle dialogue.
			if (IsA('TankStuart') || IsA('TankSherman'))
			{
				if ( CommanderUSCharType != USCharNone )
				{
					CommanderPawn.CharacterSetupClass = class'CharacterSetupUSA';
					CommanderPawn.SetCharacterType( CommanderUSCharType );

					SetCharacterType( CommanderUSCharType );
				}
			}
			else if ( CommanderDECharType != DECharNone )
			{
				CommanderPawn.CharacterSetupClass = class'CharacterSetupGermany';
				CommanderPawn.SetCharacterType( CommanderDECharType );
			}

			CommanderPawn.SetVoiceType( CommanderPawn.GetCharacterVoiceType() );

			AttachToBone( CommanderPawn, 'Commander' );

			CommanderPawn.SetRelativeRotation( TankCommanderPawnRotation );
			CommanderPawn.SetRelativeLocation( TankCommanderPawnOffset );

			CommanderPawn.SetCommanderAnims(CommanderAnimPkg, CommanderIdleAnims, CommanderHitPulledInAnim, CommanderFlinchCloseAnim,
											CommanderOpenHatchAnim,	CommanderCloseHatchAnim, CommanderMoveOutAnim, CommanderTankBlownupAnim);
			CommanderPawn.SetTankAnims(TankCommanderHitAnim, TankCommanderFlinchAnim, TankCommanderOpenHatchAnim,
									   TankCommanderCloseHatchAnim, TankCommanderTankBlownupAnim);

			PlayAnim(TankHatchOpenIdleAnim);  // play the open hatch animation on the tank

			if (!bTankCommaderInvulnerable)
			{
				TCPHC = spawn(class'TankCommanderPawnHitCylinder', self);

				AttachToBone( TCPHC, 'Commander' );

				TCPHC.SetRelativeRotation( TankCommanderPawnHitCylinderRotation );
				TCPHC.SetRelativeLocation( TankCommanderPawnHitCylinderOffset );
			}
			else
			{
				TCPHC = None;  // no hit cylinder, commander can't be hit
				CommanderPawn.bTankCommaderInvulnerable = true;
			}

			CommanderPawn.SetTankPawn(self, TCPHC);

			CommanderPawn.SetMainGunAnimChannels(MAINGUN_ANIM_CHAN1, MAINGUN_ANIM_CHAN2);

			// set the proper tank commander pawn health based on checkpoint value...
			nHealth = CommanderPawn.default.Health;

			// This is very slow, and has no meaning for MP anyways. So only do this stuff in SP games. 2004-12-02 JWS
			if (Level.NetMode == NM_Standalone)
			{
				if (Level.MissionManager.GetCheckpointPawnHealth(TankCommanderTag, nHealth))
				{
					if (nHealth <= 0)  // commander dead?
					{
						// since we know the tank is still alive (dead tanks don't reload at checkpoints), very quickly play the death animations...
						CommanderPawn.AddAnimToQueue(CommanderHitPulledInAnim, 9999, true, false, false, 10.0 /*FAST*/, 0.15);
						CommanderPawn.bHatchClosing = true;
						CommanderPawn.bHidePawn = true;  // hide pawn when animation is done playing
						CommanderPawn.GotoState('Dying');

						FlushAnimQueueChannel( 0,, true );
						StopAnimating(true);
						AddAnimToQueue(TankCommanderHitAnim, 99, true, false, false, 10.0 /*FAST*/, 0.15);
					}

					CommanderPawn.Health = nHealth;
				}
			}
		}
	}
	else
	{
		PlayAnim(TankHatchClosedIdleAnim);
	}
}

simulated function string GetCharacterPortrait()
{
	return CharacterSetupClass.Static.GetTankPortrait(TankType);
}

simulated function string GetCharacterName()
{
	return CharacterSetupClass.Static.GetTankName(TankType);
}


function CreateTriggers()
{
}

function bool IsHatchClosed()
{
	if (bForceHatchOpen)
		return false;

	if (CommanderPawn != None)
		return CommanderPawn.bHatchClosing;

	return true;
}

function bool IsPlayerOnTank()
{
	local Controller PC;
	local float distance;

	PC = Level.GetLocalPlayerController();

	if ((PC != None) && (PC.Pawn != None))
	{
		distance = VSizeIgnoreZ(PC.Pawn.Location - Location);

		if ((distance < (VehicleCollisionRadius * 1.5f)) && (PC.Pawn.Location.Z > Location.Z))
			return true;
	}

	return false;
}

simulated function float PlaySpeech(Name speechName, optional Name keyName, optional out int SoundHandle )
{
	// tanks don't speak, the commander speaks...
	if (CommanderPawn != None)
	{
		return CommanderPawn.PlaySpeech(speechName, keyName, SoundHandle);
	}

	// else, do nothing...
	SoundHandle = -1;

	return 0.0f;
}

simulated function FireMainGun()
{
	// Implementation dependant
}

function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, Vector Momentum, class<DamageType> DamageType, optional name HitBoxName)
{
	local int actualDamage;
	local Controller Killer;
	local vector v_push, PushAngVel;
	local vector RotX, RotY, RotZ;

	if ( Role < ROLE_Authority )
	{
		return;
	}

	if ( Controller != None )
	{
		Controller.NotifyTakeHit(instigatedBy, HitLocation, actualDamage, DamageType, Momentum);

		if (Controller.bGodMode)
			return;
	}

	if (Health <= 0)  // dead already?
	{
		// is this an exploding type damage or hand grenade?
		if ((damageType.Default.m_bDamagesArmor) || (ClassIsChildOf(damageType, class'DamageGrenade')))
		{
			SetPhysics(PHYS_Karma);
			KWake();  // make sure we're awake

			KarmaSleepTime = Level.TimeSeconds + 3.0;  // put back to sleep again in 3.0 seconds

			// push the tank around some based on the Momentum vector
			v_push = Momentum * PushForce;
			Log(name $ ".TakeDamage - Momentum = " $ Momentum $ "  v_push = " $ v_push, 'Tank');

			PushAngVel = Normal(v_push) Cross ( Normal(v_push) * vect(1,1,0)) * PushForce;
			KSetSkelVel( v_push, PushAngVel );
			KAddImpulse(v_push, Location);
		}

		return;  // already dead, can't damage it any more
	}

	MakeNoise(1.0);

	if (!damageType.Default.m_bDamagesArmor)
	{
		Log(name $ ".TakeDamage - instigatedBy = " $ instigatedBy.name $ ", DamageType.name = " $ DamageType.name $ " (being ignored)", 'Tank');
		return;  // tanks are ONLY damaged by exploding things (but NOT by grenades)
	}

	if ((instigatedBy != None) && (SameTeamAs(instigatedBy)))
	{
		Log(name $ ".TakeDamage - instigatedBy = " $ instigatedBy.name $ ", DamageType.name = " $ DamageType.name $ " (friendly fire ignored)", 'Tank');
		return;  // friendly fire doesn't do damage
	}

	if (damageType == class'DamageGammonBomb')
	{
		Health -= (Health + 1);  // make sure tank is dead
	}
	else
	{
		if (Damage < MinDamageAmount)
		{
			Log(name $ ".TakeDamage - instigatedBy = " $ instigatedBy.name $ ", DamageType.name = " $ DamageType.name $ " (Damage less than MinDamageAmount)", 'Tank');
			return;  // not enough damage to cause loss in Health
		}

		actualDamage = 1;

		if (HitBoxName == 'front')
			actualDamage = HitPointsFront;
		else if ((HitBoxName == 'body') || (HitBoxName == 'base'))
			actualDamage = HitPointsSide;
		else if (HitBoxName == 'rear')
			actualDamage = HitPointsRear;
		else if (HitBoxName == 'turret')
			actualDamage = HitPointsTurret;

		Health -= actualDamage;
	}

	// Don't notify too often.
	if( Health > 0 && Level.TimeSeconds - LastTakeDamageNotifyTime > MIN_TAKEDAMAGE_NOTIFY_TIME )
	{
		NotifyPlayersImTakingDamage();
	}

	if ((SmokeEmitter == None) && (Health < default.Health))  // no smoke yet?
	{
	    GetAxes(Rotation,RotX,RotY,RotZ);

		// spawn some smoke coming out of the tank...
		SmokeEmitter = spawn(class'TankSmoke', self,, Location + SmokeEmitterOffset.X * RotX + SmokeEmitterOffset.Y * RotY + SmokeEmitterOffset.Z * RotZ, Rotation);
		SmokeEmitter.SetBase(self);

		if (Health >= ((2 * Default.Health) / 3))
			SmokeEmitter.Emitters[0].Disabled = false;
		else if (Health >= ((1 * Default.Health) / 3))
			SmokeEmitter.Emitters[1].Disabled = false;
		else
			SmokeEmitter.Emitters[2].Disabled = false;
	}
	else
	{
		if (Health >= ((1 * Default.Health) / 3))
		{
			if (!SmokeEmitter.Emitters[0].Disabled)
			{
				SmokeEmitterDecayIndex = 0;
				SmokeEmitterDecayTime = Level.TimeSeconds + 0.1;
				SmokeEmitterDisableTime = Level.TimeSeconds + 5.0;
			}

			if (SmokeEmitter.Emitters[1].Disabled)
				SmokeEmitter.Emitters[1].Disabled = false;
		}
		else
		{
			if (!SmokeEmitter.Emitters[0].Disabled)
			{
				SmokeEmitterDecayIndex = 0;
				SmokeEmitterDecayTime = Level.TimeSeconds + 0.1;
				SmokeEmitterDisableTime = Level.TimeSeconds + 5.0;
			}
			else if (!SmokeEmitter.Emitters[1].Disabled)
			{
				SmokeEmitterDecayIndex = 1;
				SmokeEmitterDecayTime = Level.TimeSeconds + 0.1;
				SmokeEmitterDisableTime = Level.TimeSeconds + 5.0;
			}

			if (SmokeEmitter.Emitters[2].Disabled)
				SmokeEmitter.Emitters[2].Disabled = false;
		}

	}

	if (Health <= 0)
	{
		if (instigatedBy != None)
			Killer = instigatedBy.Controller;

		NotifyPlayersIDied(); // this MUST come before the Died() function is called

		Died(Killer, damageType, HitLocation);

		if (CommanderPawn != None)
			CommanderPawn.KillCommander(instigatedBy, DamageType);

		if (SmokeEmitter != None)
		{
			SmokeEmitter.Destroy();
			SmokeEmitter = None;
		}

		// spawn the TankDeath emitter...
		TankDeathEmitter = spawn(class'TankDeath', self,, Location + TankDeathEmitterOffset, Rotation);
		if (TankDeathEmitter != None)
		{
			TankDeathEmitter.SetBase(self);
			fTankDeathTime = Level.TimeSeconds + TankDeathEmitterLifetime;

			FireBurningSound = LoadSound( FireBurningSoundName );
			FireBurningSoundHandle = PlaySoundCue(FireBurningSound);
			FireBurningSoundDecayStart = fTankDeathTime + 30.0f;
		}

		// make dead tanks easier to push around...
		ParkingDampFactor = 0.1;
		LateralDampFactor = 0.3;
		DecelerateDampFactor = 0.2;
		UprightDamping = UprightDamping * 0.1;

		Momentum = Normal(Momentum) * 20000.0;

		if (Momentum.Z > 10000)
			Momentum.Z = 10000;

		v_push = Momentum * PushForce;

		PushAngVel = Normal(v_push) Cross ( Normal(v_push) * vect(1,1,0)) * PushForce;
		KSetSkelVel( v_push, PushAngVel );
		KAddImpulse(v_push, Location);

		if (!bTriggerOnDeathFired)
		{
			bTriggerOnDeathFired = true;  // prevent from being called twice
			TriggerEvent(TriggerOnDeath, Controller, Self);
		}
	}
}

simulated function Died(Controller Killer, class<DamageType> damageType, vector HitLocation)
{
	local int i;
	local Pawn NavPointClaimant;
	local float distance;

	Log( name $ ".(Tank).Died()", 'Tank' );

	// unclaim any claimed navigation points that are outside the VehilceCollisionRadius of the tank...
	// (the tank still claims the navigation points that sit directly underneath it)
	for (i = MyClaimedNavPoints.Length-1; i >= 0; i--)
	{
		NavPointClaimant = None;
		if (MyClaimedNavPoints[i].bIsNavigationPoint)
			NavPointClaimant = NavigationPoint(MyClaimedNavPoints[i]).Claimant;
		else if (MyClaimedNavPoints[i].bIsNavigationPointLite)
			NavPointClaimant = NavigationPointLite(MyClaimedNavPoints[i]).Claimant;

		if (NavPointClaimant == self)
		{
			if (MyClaimedNavPoints[i].bIsNavigationPoint)
				distance = VSize(NavigationPoint(MyClaimedNavPoints[i]).Location - Location);
			else if (MyClaimedNavPoints[i].bIsNavigationPointLite)
				distance = VSize(NavigationPointLite(MyClaimedNavPoints[i]).Location - Location);

			if (distance > (VehicleCollisionRadius * 1.2f))  // add a 20% fudge factor to VehicleCollisionRadius
			{
				if (MyClaimedNavPoints[i].bIsNavigationPoint)
					NavigationPoint(MyClaimedNavPoints[i]).Claimant = None;
				else if (MyClaimedNavPoints[i].bIsNavigationPointLite)
					NavigationPointLite(MyClaimedNavPoints[i]).Claimant = None;

				MyClaimedNavPoints.Remove(i, 1);
			}
		}
	}

	if ( Controller != None )
		Controller.PawnDied(self);
}

simulated event Destroyed()
{
	local int i;

	Log( name $ ".(Tank).Destroyed()", 'Tank' );

	// if the tank drives itself...
	if (Driver == self)
		Driver = None;  // "remove" the driver

	DestroyTracks();

	if (TankDeathEmitter != None)
		TankDeathEmitter.Destroy();

	if (BlowedUpEmitter != None)
		BlowedUpEmitter.Destroy();

	if (SmokeEmitter != None)
		SmokeEmitter.Destroy();

	if (MyTNTTrigger != None)
		MyTNTTrigger.Destroy();

	if (CommanderPawn != None)
	{
		if (CommanderPawn.HitCylinder != None)
			CommanderPawn.HitCylinder.Destroy();

		CommanderPawn.Destroy();
	}

	RemoveCornerPointsFromNavPointCaches();

	// remove any corner points...
	for (i = 0; i < 8; i++)
	{
		if (MyCornerPoints[i] != None)
			MyCornerPoints[i].Destroy();
	}

	if (Controller != None)
		Controller.Destroy();

	super.Destroyed();
}

simulated function SetupTracks()
{
	local GbxShaderMaterial SrcMaterial;

	LeftTrackMaterial = GbxShaderMaterial(Level.ObjectPool.AllocateObject(class'GbxShaderMaterial', Level.Outer ));
	if (LeftTrackMaterial != None)
	{
		LeftTrackPanner = VariableTexPanner(Level.ObjectPool.AllocateObject(class'VariableTexPanner', Level.Outer ));
		if ( LeftTrackPanner != None )
		{
			SrcMaterial = GbxShaderMaterial(Skins[LeftTrackTextureIndex]);
			LeftTrackPanner.Material = SrcMaterial.Textures[0].T[0];
			LeftTrackPanner.PanDirection = rot(0, 0, 16384);
			LeftTrackPanner.PanRate = 0.0;
			LeftTrackMaterial.Textures = SrcMaterial.Textures;
			LeftTrackMaterial.Textures[0].T[0] = LeftTrackPanner;
			LeftTrackMaterial.Shader = SrcMaterial.Shader;
			LeftTrackMaterial.VertexShaderValues = SrcMaterial.VertexShaderValues;
			LeftTrackMaterial.PixelShaderValues = SrcMaterial.PixelShaderValues;
			Skins[LeftTrackTextureIndex] = LeftTrackMaterial;
		}
	}

	RightTrackMaterial = GbxShaderMaterial(Level.ObjectPool.AllocateObject(class'GbxShaderMaterial', Level.Outer ));
	if (RightTrackMaterial != None)
	{
		RightTrackPanner = VariableTexPanner(Level.ObjectPool.AllocateObject(class'VariableTexPanner', Level.Outer ));
		if ( RightTrackPanner != None )
		{
			SrcMaterial = GbxShaderMaterial(Skins[RightTrackTextureIndex]);
			RightTrackPanner.Material = SrcMaterial.Textures[0].T[0];
			RightTrackPanner.PanDirection = rot(0, 0, 16384);
			RightTrackPanner.PanRate = 0.0;
			RightTrackMaterial.Textures = SrcMaterial.Textures;
			RightTrackMaterial.Textures[0].T[0] = RightTrackPanner;
			RightTrackMaterial.Shader = SrcMaterial.Shader;
			RightTrackMaterial.VertexShaderValues = SrcMaterial.VertexShaderValues;
			RightTrackMaterial.PixelShaderValues = SrcMaterial.PixelShaderValues;
			Skins[RightTrackTextureIndex] = RightTrackMaterial;
		}
	}
}

simulated function DestroyTracks()
{
	if (LeftTrackMaterial != None)
	{
		Level.ObjectPool.FreeObject(LeftTrackMaterial);
		LeftTrackMaterial = None;
	}
	if (RightTrackMaterial != None)
	{
		Level.ObjectPool.FreeObject(RightTrackMaterial);
		RightTrackMaterial = None;
	}
	if ( LeftTrackPanner != None )
	{
		Level.ObjectPool.FreeObject(LeftTrackPanner);
		LeftTrackPanner = None;
	}
	if ( RightTrackPanner != None )
	{
		Level.ObjectPool.FreeObject(RightTrackPanner);
		RightTrackPanner = None;
	}
}

simulated function UpdateWheels(float DeltaTime)
{
	local int index, index2, wheel_index;
	local rotator CurrentRotation;
	local float RotationalVelocity;
	local vector V;

	for (index = 0; index < Thrusters.Length; index++)
	{
		if (Thrusters[index].bHasSuspension)  // does this suspension move up and down?
		{
			if (index < ThrusterContacts.Length)
			{
				// check if thruster contact state has changed (was contacting, now not contacting, or vice versa)...
				if (Thrusters[index].LastThrusterContactState != ThrusterContacts[index])
				{
					Thrusters[index].LastThrusterContactState = ThrusterContacts[index];

					// this suspension needs to start moving upwards or downwards (based on contact state)
					Thrusters[index].bIsSuspensionChanging = true;
				}

				if (Thrusters[index].bIsSuspensionChanging)  // is suspension moving up or down?
				{
					// suspension moves up and down based on whether contacting anything...
					if (ThrusterContacts[index] > 0)  // is this thruster resting on something?
					{
						// suspension is moving upwards...

						if (abs(Thrusters[index].SuspensionPosition) < 0.01)
						{
							Thrusters[index].bIsSuspensionChanging = false;  // suspension is at maximum height
						}
						else
						{
							Thrusters[index].SuspensionPosition += Thrusters[index].SuspensionTravelRate * DeltaTime;  // move upwards
							Thrusters[index].SuspensionPosition = FClamp(Thrusters[index].SuspensionPosition, -Thrusters[index].SuspensionTravel, 0.0);
						}
					}
					else
					{
						// suspension is moving downwards...

						if (abs(Thrusters[index].SuspensionPosition - Thrusters[index].SuspensionTravel) < 0.01)
						{
							Thrusters[index].bIsSuspensionChanging = false;  // suspension is at maximum lowered position
						}
						else
						{
							Thrusters[index].SuspensionPosition -= Thrusters[index].SuspensionTravelRate * DeltaTime;  // move upwards
							Thrusters[index].SuspensionPosition = FClamp(Thrusters[index].SuspensionPosition, -Thrusters[index].SuspensionTravel, 0.0);
						}
					}

					if (Thrusters[index].BoneName != '')
					{
						V.X = 0.0f;
						V.Y = 0.0f;
						V.Z = Thrusters[index].SuspensionPosition;

						SetBoneDirection(Thrusters[index].BoneName, rot(0,0,0), V, 1.0, 0);
					}
				}
			}
		}

		// update the bone rotation and location for each wheel...
		for (index2 = 0; index2 < Thrusters[index].NumWheels; index2++)
		{
			wheel_index = Thrusters[index].WheelIndexes[index2];

			CurrentRotation = TrackWheels[wheel_index].CurrentRotation;

			RotationalVelocity = (TrackAvgVel[TrackWheels[wheel_index].TrackIndex] * DeltaTime * 65536/(2*PI)) / TrackWheels[wheel_index].WheelRadius;

			if (TrackWheels[wheel_index].bReverseWheelRotation)
				RotationalVelocity *= -1;

			CurrentRotation.Yaw = (CurrentRotation.Yaw + RotationalVelocity) & 65535;
			TrackWheels[wheel_index].CurrentRotation = CurrentRotation;

			// tires rotate as track moves...
			SetBoneRotation(TrackWheels[wheel_index].WheelBoneName, CurrentRotation, 0, 1.0);

			if (TrackWheels[wheel_index].bHasSuspension)  // does this wheel move up and down on a suspension?
			{
				if (Thrusters[index].bIsSuspensionChanging)  // is suspension moving up or down?
				{
					V.X = 0.0f;
					V.Y = 0.0f;
					V.Z = Thrusters[index].SuspensionPosition;

					SetBoneDirection(TrackWheels[wheel_index].WheelBoneName, rot(0,0,0), V, 1.0, 0);
				}
			}
		}
	}
}

simulated function Tick(float DeltaTime)
{
	local float LinTurnSpeed;
    local KRigidBodyState BodyState;
	local vector ground_velocity;
	local float ground_speed;
	local int index;
	local float decay;
	local vector Momentum, v_push, PushAngVel;

	super.Tick( DeltaTime );

	if ( !bTracksSetUp && (Level.NetMode != NM_DedicatedServer) )
	{
		SetupTracks();
		bTracksSetUp = true;
	}

	if (!bInitCommander)
	{
		InitCommander();
		bInitCommander = true;  // commander has been initialized
	}

	ground_velocity = Velocity;
	ground_velocity.Z = 0.0f;  // ignore Z velocity
	ground_speed = VSize(ground_velocity);

    KGetRigidBodyState(BodyState);
	LinTurnSpeed = abs(0.5 * BodyState.AngVel.Z);

	if ((Driver != None) && (Health > 0) && (!bNoSound))
	{
		if (MyBulletListener != None)
		{
			MyBulletListener.m_fAmbientSoundFadeInTime = m_fAmbientSoundFadeInTime;
			MyBulletListener.m_fAmbientSoundFadeOutTime = m_fAmbientSoundFadeOutTime;
		}

		if ((ground_speed < 20.0f) && (LinTurnSpeed < 0.02f))
		{
			if (AmbientSound == None)
			{
				AmbientSound = EngineIdleSound;
				DrivingSoundStopTime = Level.TimeSeconds + 0.5f;
			}
		}
		else
		{
			if ((MyBulletListener != None) && (MyBulletListener.AmbientSound == None))
			{
				MyBulletListener.AmbientSound = DrivingSound;
				EngineIdleSoundStopTime = Level.TimeSeconds + 0.5f;
			}
		}

	}

	if ((EngineIdleSoundStopTime > 0.0f) && (EngineIdleSoundStopTime <= Level.TimeSeconds))
	{
		EngineIdleSoundStopTime = -1.0f;
		AmbientSound = None;
	}

	if ((DrivingSoundStopTime > 0.0f) && (DrivingSoundStopTime <= Level.TimeSeconds))
	{
		DrivingSoundStopTime = -1.0f;
		if (MyBulletListener != None)
			MyBulletListener.AmbientSound = None;
	}

	if (Physics == PHYS_Karma)  // don't update wheel positions if Karma isn't simulating (i.e. vehicle asleep)
	UpdateWheels(DeltaTime);

	if ( LeftTrackPanner != None )
		LeftTrackPanner.PanRate = TrackAvgVel[0] / TrackVelocityScale;

	if ( RightTrackPanner != None )
		RightTrackPanner.PanRate = TrackAvgVel[1] / TrackVelocityScale;

	if ((TrackDustEmitterClass != None) && (ground_speed > 100.0f) && (fMakeDustTime < Level.TimeSeconds) && (fIsInWaterTime < (Level.TimeSeconds - 1.0f)))
	{
		fMakeDustTime = Level.TimeSeconds + 0.3f + (FRand() * 0.4f);

		spawn(TrackDustEmitterClass, self,, Location, Rotation);
	}

	if ((SmokeEmitterDisableTime > 0) && (SmokeEmitter != None))
	{
		if ((SmokeEmitterDecayIndex >= 0) && (SmokeEmitterDecayTime < Level.TimeSeconds))
		{
			SmokeEmitterDecayTime = Level.TimeSeconds + 0.1;
			SmokeEmitter.Emitters[SmokeEmitterDecayIndex].Opacity *= 0.9;
		}

		if (SmokeEmitterDisableTime < Level.TimeSeconds)
		{
			SmokeEmitterDisableTime = -1.0f;

			if (SmokeEmitterDecayIndex == 0)
				SmokeEmitter.Emitters[0].Disabled = true;
			else if (SmokeEmitterDecayIndex == 1)
				SmokeEmitter.Emitters[1].Disabled = true;
		}
	}

	if ((fTankDeathTime > 0.0) && (fTankDeathTime < Level.TimeSeconds))
	{
		if (TankDeathEmitter != None)
		{
			TankDeathEmitter.Destroy();
			TankDeathEmitter = None;
		}

		fTankDeathTime = -1.0f;

		// spawn the TankBlowedUp emitter...
		BlowedUpEmitter = spawn(class'TankBlowedUp', self,, Location + BlowedUpEmitterOffset, Rotation);
		if (BlowedUpEmitter != None)
		{
			BlowedUpEmitter.SetBase(self);
			fBlowedUpFireDecayTime = Level.TimeSeconds + FireDecayStartTime;
		}

		// make up some crazy vector
		Momentum.X = 0.1 + FRand() * 0.5;
		Momentum.Y = 0.1 + FRand() * 0.5;
		Momentum.Z = 1.0;

		Momentum = Normal(Momentum) * 20000.0;

		v_push = Momentum * PushForce;

		PushAngVel = Normal(v_push) Cross ( Normal(v_push) * vect(1,1,0)) * PushForce;
		KSetSkelVel( v_push, PushAngVel );
		KAddImpulse(v_push, Location);

		// Hurt stuff around me
		HurtRadius( BlowupDamageMax, DamageRadius, CannonDamageType, MomentumTransfer, Location );
	}

	if (BlowedUpEmitter != None)
	{
		if ((FireBurningSoundDecayStart > 0.0f) && (FireBurningSoundDecayStart < Level.TimeSeconds))
		{
			FireBurningSoundDecayStart = -1.0f;
			StopSound(FireBurningSoundHandle, 15.0f);  // fade out over 15 seconds
		}

		if (fBlowedUpFireDecayTime < Level.TimeSeconds)
		{
			fBlowedUpFireDecayTime += 0.2;

			index = BlowedUpEmitter.FireIndexStartSizeRange;
			BlowedUpEmitter.Emitters[index].StartSizeRange.X.Min *= FireDecayRate;
			BlowedUpEmitter.Emitters[index].StartSizeRange.X.Max *= FireDecayRate;
			BlowedUpEmitter.Emitters[index].StartSizeRange.Y.Min *= FireDecayRate;
			BlowedUpEmitter.Emitters[index].StartSizeRange.Y.Max *= FireDecayRate;
			BlowedUpEmitter.Emitters[index].StartSizeRange.Z.Min *= FireDecayRate;
			BlowedUpEmitter.Emitters[index].StartSizeRange.Z.Max *= FireDecayRate;

			index = BlowedUpEmitter.FireIndexOpacity;
			BlowedUpEmitter.Emitters[index].Opacity *= FireDecayRate;

			// if the blowed up emitter fire is almost out, start fading out the smoke
			if ((BlowedUpEmitter.Emitters[index].Opacity < 0.05) && (TankDeadSmokeEndDecayTime < 0.0f))
				TankDeadSmokeEndDecayTime = Level.TimeSeconds + 60.0f;  // fade out and destroy in 60 seconds
		}

		if (TankDeadSmokeEndDecayTime > 0.0f)
		{
			if (TankDeadSmokeEndDecayTime < Level.TimeSeconds)  // destroy the smoke emitter
			{
				BlowedUpEmitter.Destroy();
				BlowedUpEmitter = None;
			}
			else
			{
				index = BlowedUpEmitter.SmokeIndexOpacity;
				decay = (TankDeadSmokeEndDecayTime - Level.TimeSeconds) / 60.0f;  // percent of the way done
				BlowedUpEmitter.Emitters[index].Opacity = class'TankBlowedUp'.Default.Emitters[index].Opacity * decay;
			}
		}
	}
}


// This will get called if we couldn't move a Pawn out of the way ('Crushed' instead of 'DamageRunOver')
function bool EncroachingOn( actor Other )
{
	local vector v1, v2;
	local float dotproduct;
	local vector Momentum;
	local vector ground_velocity;
	local float LinTurnSpeed;
    local KRigidBodyState BodyState;

	if ( Other == None )
		return false;

	// If its a non-vehicle Pawn, do lots of damage.
	if( Pawn(Other) != None && gbxSVehicle(Other) == None )
	{
		ground_velocity = Velocity;
		ground_velocity.Z = 0.0f;  // ignore Z velocity

	    KGetRigidBodyState(BodyState);
		LinTurnSpeed = abs(0.5 * BodyState.AngVel.Z);

		if ((VSize(ground_velocity) < 80) && (LinTurnSpeed < 0.018))
			return false;

		// don't damage this Pawn if the Pawn and the vehicle are on the same team...
		if (!SameTeamAs(Pawn(Other)) || bCrushFriendlyPawns)
		{
			// do a dot product check to see if the Pawn is in front of the tank...
			v1 = Other.Location - Location;
			v2 = Vector(Rotation);
			dotproduct = v1 dot v2;

			if (dotproduct < 0.8660)  // beyond +/- 30 degrees?
			{
				// do no damage to Pawns that aren't at the front of the tank
				return false;
			}

			Momentum = Normal(Other.Location - Location);
			Momentum = ((Momentum * 500) / Other.Mass) + (Velocity * 0.25);

			Other.TakeDamage(10000, Instigator, Other.Location, Momentum, class'DamageRunOver');
		}

		return false;
	}

	return true;  // don't allow this vehicle to encroach on Other
}

// RanInto() called for encroaching actors which successfully moved the other actor out of the way
event RanInto(Actor Other)
{
	local vector v1, v2;
	local float dotproduct;
	local float Speed;
	local vector Momentum;

	if (Pawn(Other) == None || gbxSVehicle(Other) != None || Other == Instigator || Other.Role != ROLE_Authority)
		return;

	if ( (Pawn(Other) != None) && SameTeamAs(Pawn(Other)) && !bCrushFriendlyPawns)
	{
		// do no damage to Pawns on our team, push them instead, EncroachingOn will crush them if they can't be pushed away
		return;
	}

	// do a dot product check to see if the Pawn is in front of the tank...
	v1 = Other.Location - Location;
	v2 = Vector(Rotation);
	dotproduct = v1 dot v2;

	if (dotproduct < 0.8660)  // beyond +/- 30 degrees?
	{
		// do no damage to Pawns that aren't at the front of the tank
		return;
	}

	Speed = VSize(Velocity);

	if (Speed > MinRunOverSpeed)
	{
		Momentum = Normal(Other.Location - Location);
		Momentum = ((Momentum * 500) / Other.Mass) + (Velocity * 0.25);

		Other.TakeDamage(10000, Instigator, Other.Location, Momentum, class'DamageRunOver');
	}
}


function KDriverEnter(Pawn P)
{
    Super.KDriverEnter(P);

	Driver.bHidden = true;

    SVehicleUpdateParams();
}

function bool KDriverLeave(bool bForceLeave)
{
	local bool result;

	Driver.bHidden = false;

	result = Super.KDriverLeave(bForceLeave);

	return result;
}

function ClientKDriverLeave(PlayerController PC)
{
	Super.ClientKDriverLeave(PC);
}

function VehicleFire(bool bWasAltFire)
{
	Super.VehicleFire(bWasAltFire);
}

function VehicleCeaseFire(bool bWasAltFire)
{
	Super.VehicleCeaseFire(bWasAltFire);
}

simulated function PlayMainGunFiringAnim(int TankTurretYaw)
{
	local int TurretYawBlend;
	local float percent;

	TurretYawBlend = TankTurretYaw & 65535;

	if (TurretYawBlend < 16384)
	{
		// front and left
		AnimBlendParams(MAINGUN_ANIM_CHAN1, 1.0);

		if (IsHatchClosed())
			PlayAnim(MainFireFrontHatchClosed, 1.0, 0.0, MAINGUN_ANIM_CHAN1);
		else
			PlayAnim(MainFireFrontHatchOpen, 1.0, 0.0, MAINGUN_ANIM_CHAN1);

		percent = float(TurretYawBlend) / 16384.0f;

		AnimBlendParams(MAINGUN_ANIM_CHAN2, percent);

		if (IsHatchClosed())
			PlayAnim(MainFireLeftHatchClosed, 1.0, 0.0, MAINGUN_ANIM_CHAN2);
		else
			PlayAnim(MainFireLeftHatchOpen, 1.0, 0.0, MAINGUN_ANIM_CHAN2);
	}
	else if (TurretYawBlend < 32768)
	{
		// left and rear
		AnimBlendParams(MAINGUN_ANIM_CHAN1, 1.0);

		if (IsHatchClosed())
			PlayAnim(MainFireLeftHatchClosed, 1.0, 0.0, MAINGUN_ANIM_CHAN1);
		else
			PlayAnim(MainFireLeftHatchOpen, 1.0, 0.0, MAINGUN_ANIM_CHAN1);

		percent = float(TurretYawBlend - 16384) / 16384.0f;

		AnimBlendParams(MAINGUN_ANIM_CHAN2, percent);

		if (IsHatchClosed())
			PlayAnim(MainFireRearHatchClosed, 1.0, 0.0, MAINGUN_ANIM_CHAN2);
		else
			PlayAnim(MainFireRearHatchOpen, 1.0, 0.0, MAINGUN_ANIM_CHAN2);
	}
	else if (TurretYawBlend < 49152)
	{
		// right and rear
		AnimBlendParams(MAINGUN_ANIM_CHAN1, 1.0);

		if (IsHatchClosed())
			PlayAnim(MainFireRearHatchClosed, 1.0, 0.0, MAINGUN_ANIM_CHAN1);
		else
			PlayAnim(MainFireRearHatchOpen, 1.0, 0.0, MAINGUN_ANIM_CHAN1);

		percent = float(TurretYawBlend - 32768) / 16384.0f;

		AnimBlendParams(MAINGUN_ANIM_CHAN2, percent);

		if (IsHatchClosed())
			PlayAnim(MainFireRightHatchClosed, 1.0, 0.0, MAINGUN_ANIM_CHAN2);
		else
			PlayAnim(MainFireRightHatchOpen, 1.0, 0.0, MAINGUN_ANIM_CHAN2);
	}
	else
	{
		// front and right
		AnimBlendParams(MAINGUN_ANIM_CHAN1, 1.0);

		if (IsHatchClosed())
			PlayAnim(MainFireRightHatchClosed, 1.0, 0.0, MAINGUN_ANIM_CHAN1);
		else
			PlayAnim(MainFireRightHatchOpen, 1.0, 0.0, MAINGUN_ANIM_CHAN1);

		percent = float(TurretYawBlend - 49152) / 16384.0f;

		AnimBlendParams(MAINGUN_ANIM_CHAN2, percent);

		if (IsHatchClosed())
			PlayAnim(MainFireFrontHatchClosed, 1.0, 0.0, MAINGUN_ANIM_CHAN2);
		else
			PlayAnim(MainFireFrontHatchOpen, 1.0, 0.0, MAINGUN_ANIM_CHAN2);
	}
}

simulated function BlowUp(vector HitLocation, optional bool bDoNoDamage)
{
	if (bDoNoDamage)
	{
		HurtRadius(0, 0, CannonDamageType, 0, HitLocation );
	}
	else
	{
		HurtRadius(DamageMax, DamageRadius, CannonDamageType, MomentumTransfer, HitLocation );
	}

	if ( Role == ROLE_Authority )
		MakeNoise(1.0);
}

function PrepareToMount()
{
	//turn off all blending of firing animations (otherwise it interferes with machine gun 9 point blending
	AnimBlendParams(MAINGUN_ANIM_CHAN1, 0.0);
	AnimBlendParams(MAINGUN_ANIM_CHAN2, 0.0);
}

function CompleteMount()
{
}

simulated function Explosion(vector HitLocation, optional bool bDoNoDamage)
{
	local Controller C;
	local vector OffsetMag, OffsetRate;
	local IImpactManager ImpactMgr;
	local Material FloorMat;
	local Vector HitLoc, HitNormal;
	local gbxMessage ExplosionMsg;

	local float AirBurstDistance, BurstDist;

	if ( Level.NetMode != NM_DedicatedServer )
	{
		Trace( HitLoc, HitNormal, HitLocation - Vect(0, 0, 4096), HitLocation, false,, FloorMat );

		AirBurstDistance = VSize(HitLocation - HitLoc);

		// Clear the floor material so the impact manager will understand the explosion as an air burst
		if( AirBurstDistance > AirBurstThreshold )
			FloorMat = None;

		ImpactMgr = class'ImpactManager'.static.GetInstance( Level.Outer, self );
		if (ImpactMgr != None)
			ImpactMgr.HandleExplosionImpact(self, FloorMat,	WC_Grenade, HitLocation, rotator( HitNormal ));

		// Suppress any units in the vicinity.
		ExplosionMsg = new( None ) class<gbxMessage>( DynamicLoadObject( "gbxAI.PerceptionGrenadeExplosion", class'Class' ));
		ExplosionMsg.bUseSenderLocation = false;
		ExplosionMsg.bHasLocation = true;
		ExplosionMsg.aLocation = None;
		ExplosionMsg.vLocation = HitLocation;
		ExplosionMsg.bBroadcastLOSBlocked = true;
		ExplosionMsg.bBroadcastRadially = true;
		ExplosionMsg.BroadcastRadius = 8.0 * DamageRadius;
		PostGBXMessage( ExplosionMsg );

		// shake the players a bit...
		OffsetMag = OffsetMagHorizontal * vect(1,1,0) + OffsetMagVertical * vect(0,0,1);
		OffsetRate = OffsetRateHorizontal * vect(1,1,0) + OffsetRateVertical * vect(0,0,1);
		for ( C=Level.ControllerList; C!=None; C=C.NextController )
		{
			if ( PlayerController(C) != None )
			{
				BurstDist = VSize(Location - PlayerController(C).ViewTarget.Location);

				if( BurstDist < ShakeRadius && BurstDist > HeavyTraumaRadius )
					C.ShakeView(ViewRollTime,RollMag,OffsetMag,RollRate,OffsetRate,OffsetIterations);
			}
		}
	}
	
	BlowUp( HitLocation, bDoNoDamage );
}

event bool CanBeAttackedBy( Weapon aWeapon )
{
	if (gbxWeapon(aWeapon) != None)
	{
		return gbxWeapon(aWeapon).bDamagesVehicles;
	}

	return false;
}

event bool CanBeMeleed()
{
	// Although I'd like to see them try!
	return false;
}

//---------------------------------------------------------
//	DoNinePointBlending
//---------------------------------------------------------
function DoNinePointBlending( NinePointDir Dir1, float BlendAlpha1, NinePointDir Dir2, float BlendAlpha2, optional bool fTorsoOnly )
{
	local Name Dir1Anim, Dir2Anim;

	if (BlendAlpha2 > 0.01) {
		AnimBlendParams(NINEPOINT_CHANNEL2, BlendAlpha2, 0.0f, 0, NinePointBlendBone);
	}
	if (BlendAlpha1 > 0.01) {
		AnimBlendParams(NINEPOINT_CHANNEL1, BlendAlpha1, 0.0f, 0, NinePointBlendBone);
	}
	
	// Dir1 denotes the first animation to blend.  The first animation
	// should be an "edge animation" (aligned with one of the cardinal
	// directions of up, down, left, or right).
	//
	// Dir2 denotes the second animation to blend.
	// It represents a "diagonal animation" (aligned with one
	// of the diagonal directions: e.g. up-left, down-right, etc.
	//
	switch(Dir1) {
		case NPD_UpLeft:
			Dir1Anim = LeftUpAnim;
			break;
		case NPD_UpCenter:
			Dir1Anim = ForwardUpAnim;
			break;
		case NPD_UpRight:
			Dir1Anim = RightUpAnim;
			break;
		//--------------
		case NPD_MidLeft:
			Dir1Anim = LeftLevelAnim;
			break;
		case NPD_MidCenter:
			Dir1Anim = ForwardLevelAnim;
			break;
		case NPD_MidRight:
			Dir1Anim = RightLevelAnim;
			break;
		//--------------
		case NPD_LowLeft:
			Dir1Anim = LeftDownAnim;
			break;
		case NPD_LowCenter:
			Dir1Anim = ForwardDownAnim;
			break;
		case NPD_LowRight:
			Dir1Anim = RightDownAnim;
			break;
	}

	switch(Dir2) {
		case NPD_UpLeft:
			Dir2Anim = LeftUpAnim;
			break;
		case NPD_UpCenter:
			Dir2Anim = ForwardUpAnim;
			break;
		case NPD_UpRight:
			Dir2Anim = RightUpAnim;
			break;
		//--------------
		case NPD_MidLeft:
			Dir2Anim = LeftLevelAnim;
			break;
		case NPD_MidCenter:
			Dir2Anim = ForwardLevelAnim;
			break;
		case NPD_MidRight:
			Dir2Anim = RightLevelAnim;
			break;
		//--------------
		case NPD_LowLeft:
			Dir2Anim = LeftDownAnim;
			break;
		case NPD_LowCenter:
			Dir2Anim = ForwardDownAnim;
			break;
		case NPD_LowRight:
			Dir2Anim = RightDownAnim;
			break;
	}

	// Play the new Dir1 animation if it has changed.
	if (Dir1Anim != CurNinePointAnim1) {
		CurNinePointAnim1 = Dir1Anim;
		LoopAnim(CurNinePointAnim1, 1.0, 0.1, NINEPOINT_CHANNEL1);
	}

	// Play the new Dir2 animation if it has changed.
	if (Dir2Anim != CurNinePointAnim2) {
		CurNinePointAnim2 = Dir2Anim;
		LoopAnim(CurNinePointAnim2, 1.0, 0.1, NINEPOINT_CHANNEL2);
	}
}

function Cue GetCuePlayerSayingMyName()
{
	if ( CommanderPawn != None )
		return CommanderPawn.GetCuePlayerSayingMyName();
	else
		return None;
}

function RemoveCornerPointsFromNavPointCaches()
{
	local UnitController UC;
	local int index, my_index;

	// loop through all UnitControllerAI actors and add this tanks TankCornerPoints to the cache...
	ForEach DynamicActors(class'UnitController', UC)
	{
		for (my_index = 0; my_index < 8; my_index++)
		{
			// go from the last array elements downwards since we are removing elements from the array (and they will be at the tail end)
			index = UC.FormationNavPointCache.Length - 1;
			while (index >= 0)
			{
				if (UC.FormationNavPointCache[index].NavPoint == MyCornerPoints[my_index])
				{
					UC.FormationNavPointCache.Remove( index, 1 );

					break;  // break out of while loop
				}

				index--;
			}
		}
	}
}

simulated event bool TargetFriendly( Vector aHitLoc, Pawn SourcePawn, bool bFiring )
{
	// anyone can shoot us!
	return false;
}

// GBX:PAD: If we are modifying this tanks health directly rather than through take damage, set up the smoke to
// emit if necessary.
simulated function RespawnSmoke()
{
	local vector RotX, RotY, RotZ;
	
	if (SmokeEmitter == None)  // no smoke yet?
	{
	    GetAxes(Rotation,RotX,RotY,RotZ);

		// spawn some smoke coming out of the tank...
		SmokeEmitter = spawn(class'TankSmoke', self,, Location + SmokeEmitterOffset.X * RotX + SmokeEmitterOffset.Y * RotY + SmokeEmitterOffset.Z * RotZ, Rotation);
		SmokeEmitter.SetBase(self);

		if (Health >= ((2 * Default.Health) / 3))
			SmokeEmitter.Emitters[0].Disabled = false;
		else if (Health >= ((1 * Default.Health) / 3))
			SmokeEmitter.Emitters[1].Disabled = false;
		else
			SmokeEmitter.Emitters[2].Disabled = false;
	}
	else
	{
		if (Health >= ((1 * Default.Health) / 3))
		{
			if (!SmokeEmitter.Emitters[0].Disabled)
			{
				SmokeEmitterDecayIndex = 0;
				SmokeEmitterDecayTime = Level.TimeSeconds + 0.1;
				SmokeEmitterDisableTime = Level.TimeSeconds + 5.0;
			}

			if (SmokeEmitter.Emitters[1].Disabled)
				SmokeEmitter.Emitters[1].Disabled = false;
		}
		else
		{
			if (!SmokeEmitter.Emitters[0].Disabled)
			{
				SmokeEmitterDecayIndex = 0;
				SmokeEmitterDecayTime = Level.TimeSeconds + 0.1;
				SmokeEmitterDisableTime = Level.TimeSeconds + 5.0;
			}
			else if (!SmokeEmitter.Emitters[1].Disabled)
			{
				SmokeEmitterDecayIndex = 1;
				SmokeEmitterDecayTime = Level.TimeSeconds + 0.1;
				SmokeEmitterDisableTime = Level.TimeSeconds + 5.0;
			}

			if (SmokeEmitter.Emitters[2].Disabled)
				SmokeEmitter.Emitters[2].Disabled = false;
		}

	}
}

simulated function bool ContainsPawn(gbxPawn SomeOtherPawn)
{
	// does this pawn contain some other pawn (like tank commanders riding in tanks?)...
	if (SomeOtherPawn == CommanderPawn)
		return true;

	return false;
}


defaultproperties
{
	bDrawVehicleShadow=true

	bTurnInPlace=true
	bCanStrafe=true

	EntryPosition=(X=0,Y=0,Z=-200)
	EntryRadius=500.0

	FPCamPos=(X=-10,Y=-30,Z=140)
	TPCamLookat=(X=-100,Y=0,Z=100)
	TPCamDistance=900

	bDrawDriverInTP=true
	bDrawMeshInFP=true

	MaxViewYaw=16000
	MaxViewPitch=16000

	HoverSoftness=0.05
	HoverPenScale=1.5
	HoverCheckDist=65

	UprightStiffness=500
	UprightDamping=300

	MaxThrust=65.0
	MaxSteerTorque=100.0
	ForwardDampFactor=0.1
	LateralDampFactor=10.0
	ParkingDampFactor=0.8
	SteerDampFactor=100.0
	PitchTorqueFactor=0.0
	PitchDampFactor=0.0
	BankTorqueFactor=0.0
	BankDampFactor=0.0
	TurnDampFactor=0.0
	DecelerateDampFactor=0.7
	SteerDecayDampFactor=400.0

	InvertSteeringThrottleThreshold=-0.1
	VehicleMass=12.0

	GroundSpeed=520
	TrackVelocityScale=153

	Begin Object Class=KarmaParamsRBFull Name=KParamsTank
		KStartEnabled=True
		KFriction=0.5
		KLinearDamping=0
		KAngularDamping=0
		bKNonSphericalInertia=False
		bHighDetailOnly=False
		bClientOnly=False
		bKDoubleTickRate=True
		bKStayUpright=True
		bKAllowRotate=True
		KInertiaTensor(0)=1.3
		KInertiaTensor(1)=0.0
		KInertiaTensor(2)=0.0
		KInertiaTensor(3)=4.0
		KInertiaTensor(4)=0.0
		KInertiaTensor(5)=4.5
		KCOMOffset=(X=0.0,Y=0.0,Z=0.0)
		Name="KParamsTank"
	End Object
	KParams=KarmaParams'KParamsTank'

	DamageMax=1000.0
	DamageRadius=500.0
	MomentumTransfer=100000.0
	CannonDamageType=class'DamageTankCannon'

	AirBurstThreshold=150
    ShakeRadius=2000.000000
	ViewRollTime=0.200000
	RollMag=20.000000
	RollRate=100.000000
	OffsetMagVertical=20.000000
	OffsetRateVertical=800.000000
	OffsetMagHorizontal=20.000000
	OffsetRateHorizontal=800.000000
	OffsetIterations=10.000000
	HeavyTraumaRadius=384.0

	bTriggerOnDeathFired=false
	bInitCommander=false

	bCrushFriendlyPawns=false

	PushForce=10.0
	bNoSound=false

	TankDeathEmitterLifetime=5.0

	FireDecayStartTime=30.0
	FireDecayRate=0.95

	BlowupDamageMax=200.0

	FireBurningSoundName="FIRES.Vehicle"

	m_fAmbientSoundFadeInTime=0.5f
	m_fAmbientSoundFadeOutTime=0.5f

	TrackSplashEmitterClass=class'WaterSplashLarge'
}
