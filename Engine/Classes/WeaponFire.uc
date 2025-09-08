class WeaponFire extends Actor
    native;

//const WEAP_StateFiring = 1;
//const WEAP_StateMelee = 2;
//const WEAP_StateReload = 3;
//const WEAP_StateThrow = 4;
//const WEAP_StateDeploy = 5;
//const WEAP_StateHolster = 6;

var() Weapon Weapon;
var() int ThisModeNum;
var() int FireType;
var() int ShotCount, ShotCountMod;

// animation //
var() Name DryFireAnim;
var() Name PreFireAnim;
var() Name FireAnim;
var() Name FireLoopAnim;
var() Name FireEndAnim;
var() Name ReloadAnim;

var() float PreFireAnimRate;
var() float FireAnimRate;
var() float FireLoopAnimRate;
var() float FireEndAnimRate;
var() float ReloadAnimRate;
var() float TweenTime;

// sound //
var() String StereoFireSoundName;
var() String FireSoundName;
var() String NoAmmoSoundName;

var() Cue FireSoundCue;			// Mono cue should be played when originating from non-local player
var() Cue StereoFireSoundCue;	// Stereo cue should be played when local player is firing

var() Sound NoAmmoSound;
var() int FireSoundHandle;

var globalconfig bool bPlayStereoWeapons;

var bool	bIgnoreDamageThisBullet;
var bool	bSoundsLoaded;

// jdf ---
// Force Feedback //
var() String FireForce;
var() String PreFireForce;
// --- jdf

// timing //
var() float PreFireTime;       // seconds before first shot
var() float FireRateSP;          // Singleplayer: seconds between shots
var() float FireRateMP;          // Multiplayer: seconds between shots
var() float AIFireRateSP;		// Singleplayer: seconds between shots for AI controlled weapons
var() float AIFireRateMP;		// Multiplayer: seconds between shots for AI controlled weapons
var() float AIFireRateVarianceSP;	// Singleplayer: Possible variation (lower or higher) in fire rate.
var() float AIFireRateVarianceMP;	// Multiplayer: Possible variation (lower or higher) in fire rate.
var() float	AIOpBurstMultiplierSP;
var() float	AIOpBurstMultiplierMP;

var() bool  bFireOnRelease;    // if true, shot will be fired when button is released, HoldTime will be the time the button was held for
var() bool  bWaitForRelease;   // if true, fire button must be released between each shot
var() bool  bModeExclusive;    // if true, no other fire modes can be active at the same time as this one
var   bool  bIsFiring;
var   bool  bNowWaiting;
var   bool  bServerDelayStopFire;
var   bool  bServerDelayStartFire;
var   bool  bIsReloading;
var   bool  bAccurateFirstShot;	// Machine guns with this flag set will always have an accurate first shot, at a minimum interval of Controller.ACCURATE_FIRST_SHOT_INTERVAL

var() float MaxHoldTime;
var() float HoldTime;
var   float NextFireTime;
var   float ServerStartFireTime;

// camera shakes //
var() vector ShakeRotMag;           // how far to rot view
var() vector ShakeRotRate;          // how fast to rot view
var() float  ShakeRotTime;          // how much time to rot the instigator's view
var() vector ShakeOffsetMag;        // max view offset vertically
var() vector ShakeOffsetRate;       // how fast to offset view vertically
var() float  ShakeOffsetTime;       // how much time to offset view

var   bool bWaitForAnim;			// Wait for the animation to finish before firing the next shot
// AI //
var() bool bSplashDamage;
var() bool bSplashJump;
var() bool bRecommendSplashDamage;
var() bool bTossed;
var() bool bLeadTarget;
var() bool bInstantHit;

var() class<Projectile> ProjectileClass;
var() float BotRefireRate;
var() float WarnTargetPct;

// muzzle flash & smoke //
var() class<Emitter> FlashEmitterClass;
var() transient Emitter FlashEmitter;
var() bool bAttachFlashEmitter;
//var() class<Emitter> SmokeEmitterClass;
//var() Emitter SmokeEmitter;
//var() bool bAttachSmokeEmitter;

// GEARBOX: AI and Human aim error values for weapons
// "Minimum" Error variables
var	int	AimErrorMin_AI_SP;
var	int	AimErrorMin_AI_MP;
var	int	AimErrorMin_Human;

// "Maximum" Error variables
var	int	AimErrorMax_AI_SP_Crouched;
var	int	AimErrorMax_AI_SP_Standing;
var	int	AimErrorMax_AI_SP_Moving;

var	int	AimErrorMax_AI_MP_Crouched;
var	int	AimErrorMax_AI_MP_Standing;
var	int	AimErrorMax_AI_MP_Moving;

var	int	AimErrorMax_Human_Crouched;
var	int	AimErrorMax_Human_Standing;
var	int	AimErrorMax_Human_MovingSlow;
var	int	AimErrorMax_Human_MovingFast;

// Machine guns have an accurate first shot
var int AimErrorMin_Human_FirstShot;
var int AimErrorMax_Human_FirstShot;


// "Maximum" error multipliers
var	float AimMultiplier_AI_SP_Sighted;
var float	AimMultiplier_AI_MP_Sighted;

// Human Zoomed-View Error variables
var int AimErrorMin_Human_Zoomed;
var int AimErrorMax_Human_Zoomed;

// Suppression Multiplier - Augments or reduces suppression done by this weapon.
var float	SuppressionMultiplierSP;
var float	SuppressionMultiplierMP;

// other useful stuff //
var() bool  bPawnRapidFireAnim; // for determining what anim the firer should play
var() bool  bReflective;
var() int ProjPerFire;

var int FireCount;
var() float DamageAtten; // attenuate instant-hit/projectile damage by this multiplier
var() float AutoAim; // cos of the max angle

var() class<Ammunition> AmmoClass;
var() int AmmoPerFire;
var() int Load;

simulated function PostBeginPlay()
{
    Load = AmmoPerFire;
    
    if (bFireOnRelease)
        bWaitForRelease = true;

    if (bWaitForRelease)
        bNowWaiting = true;

	// preload sounds
	if ( FireSoundName != "" )
		FireSoundCue = LoadSound( FireSoundName );

	if ( StereoFireSoundName != "" )
		StereoFireSoundCue = LoadSound( StereoFireSoundName );

    Weapon = Weapon(Owner);
}

simulated function Destroyed()
{
    DestroyEffects();

	Instigator = None;  // prevent references to/in destroyed objects
	SetOwner(None);
	Weapon = None;

    Super.Destroyed();
}

simulated function DestroyEffects()
{
    if (FlashEmitter != None)
    {
        //log("Destroyed "$FlashEmitter);
        FlashEmitter.Destroy();
    }
}

simulated function InitEffects()
{
    // don't even spawn on server
    if ( Level.NetMode == NM_DedicatedServer )
		return;

	/*
	if ( FlashEmitterClass != None && FlashEmitter == None )
    {
        FlashEmitter = Spawn(FlashEmitterClass);
        log("Spawned "$FlashEmitter);
    }
	*/
}

function DoFireEffect()
{
}

simulated function ClientDoFireEffect()
{
}

simulated function Emitter GetMuzzleFlash()
{
	if ( ( FlashEmitter == None || FlashEmitter.bDeleteMe ) && FlashEmitterClass != None )
    {
		FlashEmitter = Spawn(FlashEmitterClass);
        log("Spawned "$FlashEmitter, 'weapon');
    }

	return FlashEmitter;
}

// For first-person muzzle flashes only
event DrawMuzzleFlash(Canvas Canvas)
{
	if (FlashEmitter != None && FlashEmitter.Base != Weapon)
    {
        FlashEmitter.SetLocation( Weapon.GetEffectStart() );
        Canvas.DrawActor( FlashEmitter, Weapon.DisplayFOV );
    }
}

function FlashMuzzleFlash()
{
}


function ShakeView()
{
    local PlayerController P;

    P = PlayerController(Instigator.Controller);
    if (P != None)
    {
        P.ShakeView(ShakeRotTime, ShakeRotMag.Z, ShakeOffsetMag, ShakeRotRate.Z, ShakeOffsetRate, ShakeOffsetTime);
    }
}

// jdf ---
function ClientPlayForceFeedback( String EffectName )
{
    local PlayerController PC;

    PC = PlayerController(Instigator.Controller);
    if (PC != None && PC.bEnableWeaponForceFeedback )
    {
        PC.ClientPlayForceFeedback(EffectName);
    }
}

function ClientStopForceFeedback( String EffectName )
{
    local PlayerController PC;

    PC = PlayerController(Instigator.Controller);
    if (PC != None && PC.bEnableWeaponForceFeedback )
        {
        PC.ClientStopForceFeedback(EffectName);
    }
}
// --- jdf

function Update(float dt)
{
}

function StartFiring()
{
	
}

// Called locally to stop first person fire loop and play one off shot
function StopFiring();

function StartOpBurst() 
{
	AIFireRateSP = default.AIFireRateSP * AIOpBurstMultiplierSP;
	AIFireRateMP = default.AIFireRateMP * AIOpBurstMultiplierMP;

	if ( !Level.UseMPStyleFatigue() )
		FireAnimRate = default.FireAnimRate * AIOpBurstMultiplierSP;
	else
		FireAnimRate = default.FireAnimRate * AIOpBurstMultiplierMP;
}

function StartBerserk()
{
	StartOpBurst();
}

function StopBerserk() 
{
	AIFireRateSP = default.AIFireRateSP;
	AIFireRateMP = default.AIFireRateMP;
    FireAnimRate = default.FireAnimRate;
}

function bool IsFiring()
{
	return bIsFiring;
}

event ModeTick(float dt);

event ModeDoFire()
{
	local float AppliedFireRate;
	local PlayerController PC;
	local bool bLocalPlayerFiring;
	local bool ammoOveride;

	bLocalPlayerFiring = false;
	
	if( !Instigator.Controller.AllowFire() || !AllowFire())
	{
		Weapon.InvalidateBurst();
		return;
	}


	// If client, check to see if are clip amount is correct.
	// Lag can cause this to be incorrectly set to low, and we think
	// we are out of ammo. Bit of a hack fix.
	ammoOveride = false;
	if (Weapon.Role < ROLE_Authority)
	{
		if (Weapon.ClipAmt < Weapon.localClipAmt - 1)
		{
			ammoOveride = true;
			Weapon.localClipAmt = Weapon.ClipAmt+1;
		}
		else
			Weapon.localClipAmt = Weapon.ClipAmt;
	}

	if ( !Weapon.HasAmmo() && !ammoOveride)
	{
		return;
	}
	else if (Weapon.NeedsToReload() && !Weapon.bDelayReloading && !ammoOveride)
	{
		if ( !Weapon.AlwaysAutoReload() && !(Instigator.Controller.ReloadAfterWeaponFire()))
		{
			PlayDryFire();
		}
		else if ((Weapon.ClientState != WS_Reloading) && (Instigator.Controller.IsA('gbxAIController') || Weapon.AlwaysAutoReload()))
		{		
			PlayReloading();
		}
		else
		{
			if ( Weapon.IsAutomatic() && FireSoundHandle != 0 )
			{
				Weapon.ClientStopFire(0);
			}
		}	
		return; 
	}

	else if (Weapon.IsA('WeapDEPAK88_'))
	{
		if (!Weapon.OKToFire())
		{
			return;
		}
		Weapon.StopFire(0);  //NAC this thing only gets to fire when its firingcontroller says so!
	}

    if (MaxHoldTime > 0.0)
        HoldTime = FMin(HoldTime, MaxHoldTime);

    // server
    if (Weapon.Role == ROLE_Authority)
    {
		Load = AmmoPerFire;

	    DoFireEffect();

        Weapon.ConsumeAmmo(ThisModeNum, Load);

        if (Weapon == None || Instigator == None)
		{
			return;
		}
    }
	else
	{
		ClientDoFireEffect();
	}

	// client
    if (Instigator.IsLocallyControlled())
    {
		PlayFiring();

		for( PC = Level.PlayerControllerList; PC != None; PC = PC.nextPlayerController )
		{
			if ( Instigator.Controller == PC )
			{
				bLocalPlayerFiring = true;
				break;
			}
		}

		if ( StereoFireSoundCue != None && bLocalPlayerFiring && (Instigator.Controller == Level.GetLocalPlayerController()) )
		{
            //log( self$ " ModeDoFire() Instigator.Controller == Level.GetLocalPlayerController()!  About to play sound locally!", 'MP' );
			
            FireSoundHandle = Weapon.PlayLocalSoundCue(StereoFireSoundCue, SLOT_None, false);	

			if( Level.NetMode != NM_Standalone )
			{
				//log( self$ " ModeDoFire() Instigator.Controller == Level.GetLocalPlayerController()!  About to remote mono sound!", 'MP' );
				Weapon.PlayRemoteSoundCue(FireSoundCue, SLOT_None, true, false);
			}
		}
		else
		{
			//log( self$ " ModeDoFire() StereoFireSoundCue: "$StereoFireSoundCue$" bLocalPlayerFiring: "$bLocalPlayerFiring$ " Firing coming from somebody who is not local player controller!  Only playing mono sound!", 'MP' );

				FireSoundHandle = Weapon.PlayOwnedSoundCue(FireSoundCue, SLOT_None, TransientSoundVolume,,,,true);	
        }
    }
	else
	{
		FireSoundHandle = Weapon.PlayOwnedSoundCue(FireSoundCue, SLOT_None, TransientSoundVolume,,,,true);
	}

	if ( Weapon.IsAutomatic() )
	{
		if ( Weapon.m_eNextWeaponSoundSlot == SLOT_WeaponFire1 )
			Weapon.m_eNextWeaponSoundSlot = SLOT_WeaponFire2;
		else
			Weapon.m_eNextWeaponSoundSlot = SLOT_WeaponFire1;
	}

	Weapon.IncrementFlashCount(FireType);

	if (Instigator.Controller.IsA('AIController'))
	{
		if ( !Level.UseMPStyleFatigue() )
			AppliedFireRate = AIFireRateSP;
		else
			AppliedFireRate = AIFireRateMP;

		// set the next firing time. must be careful here so client and server do not get out of sync
		if (bFireOnRelease)
		{
			if (bIsFiring)
			{				
				NextFireTime += ( MaxHoldTime + AppliedFireRate*Weapon.FireRateAtten + GetRandomFireRateChange() );
			}
			else
			{
				NextFireTime = Level.TimeSeconds + AppliedFireRate*Weapon.FireRateAtten + GetRandomFireRateChange();
			}
		}
		else
		{
			NextFireTime += ( AppliedFireRate*Weapon.FireRateAtten + GetRandomFireRateChange() );
			NextFireTime = FMax(NextFireTime, Level.TimeSeconds);			
		}
	}
	else
	{
		if ( !Level.UseMPStyleFatigue() )
			AppliedFireRate = FireRateSP;
		else
			AppliedFireRate = FireRateMP;

		// set the next firing time. must be careful here so client and server do not get out of sync
		if (bFireOnRelease)
		{
			if (bIsFiring)
				NextFireTime += MaxHoldTime + AppliedFireRate*Weapon.FireRateAtten;
			else
				NextFireTime = Level.TimeSeconds + AppliedFireRate*Weapon.FireRateAtten;
		}
		else
		{
			NextFireTime += AppliedFireRate*Weapon.FireRateAtten;
			NextFireTime = FMax(NextFireTime, Level.TimeSeconds);
		}
	}

    HoldTime = 0;

    if (Instigator.PendingWeapon != Weapon && Instigator.PendingWeapon != None)
    {
        if (Weapon.PutDown())
            bIsFiring = false;
    }

	bWaitForAnim = true;
}

event ModeHoldFire()
{
    if (Instigator.IsLocallyControlled())
        PlayStartHold();
}

// GBX:naj - Allow for a small variation in the rate of fire to seem more human.
function float GetRandomFireRateChange()
{
	local float AppliedVariance;

	if ( !Level.UseMPStyleFatigue() )
		AppliedVariance = AIFireRateVarianceSP;
	else
		AppliedVariance = AIFireRateVarianceMP;

	if ( AppliedVariance > 0.0 )
	{
		if ( Rand( 2 ) == 0 )
			return FRand() * AppliedVariance;
		else
			return -FRand() * AppliedVariance;
	}
	else
	{
		// Save a little on a Rand() and an FRand().  :)
		return 0.0;
	}
}

// GBX:naj - Avoid call to expensive InstantFire function AllowFire by using only the WeaponFire logic from AllowFire().
simulated function bool ReadyToFire()
{
	return ( (Weapon.Ammo[ThisModeNum] != None) && (Weapon.Ammo[ThisModeNum].AmmoAmount >= AmmoPerFire) );
}

simulated function bool AllowFire()
{
	local bool bReadyToFire;

	// if this is a multiplayer game and the weapon is not ready to fire (i.e. zooming, reloading, etc), return false
	if( Level.NetMode != NM_Standalone && Weapon.ClientState != WS_ReadyToFire )
		bReadyToFire = false;
	else
		bReadyToFire = true;

    return ( Weapon.Ammo[ThisModeNum] != None && Weapon.Ammo[ThisModeNum].AmmoAmount >= AmmoPerFire && bReadyToFire );
}


//// client animation ////

function PlayPreFire()
{
    if ((Weapon.Mesh != None) && Weapon.HasAnim(PreFireAnim))
    {
	    Weapon.PlayAnim(PreFireAnim, PreFireAnimRate, TweenTime);
    }

    ClientPlayForceFeedback(PreFireForce);  // jdf
}

function PlayStartHold()
{
}

function PlayFiring()
{
	if ( Instigator.IsFirstPerson() )
	{
		//DHW + -- Removed outdated weapon kick code
		//ShakeView();
		//DHW -

		if (Weapon.Mesh != None)
		{
			if (FireCount > 0)
			{
				if (Weapon.HasAnim(FireLoopAnim))
				{
					Weapon.PlayAnim(FireLoopAnim, FireLoopAnimRate, 0.0);
				}
				else
				{
					Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);
				}
			}
			else
			{
				Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);
			}
		}

		if( FireForce != "" )
		{
			ClientPlayForceFeedback(FireForce);  // jdf
		}
	}

    FireCount++;
}

function PlayFireEnd()
{
	if ((Weapon.Mesh != None) && Weapon.HasAnim(FireEndAnim))
    {
        Weapon.PlayAnim(FireEndAnim, FireEndAnimRate, TweenTime);
    }
}

simulated function PlayReloading()
{
	if (Weapon.HasAnim(ReloadAnim) && !Weapon.bDelayReloading)
	{
		Weapon.ClientStopFire(0);

		if (Weapon.Mesh != None)
		{
			Weapon.PlayAnim(ReloadAnim, ReloadAnimRate, TweenTime);
		}

	    Weapon.ClientState = WS_Reloading;
		bIsReloading = true;
	}

	if (WeaponAttachment(Weapon.ThirdPersonActor) != None)
		Weapon.IncrementFlashCount(WeaponAttachment(Weapon.ThirdPersonActor).WEAP_StateReload);
}

simulated function PlayDryFire()
{
	if ( (Weapon.Mesh != None) && Instigator.IsFirstPerson() )
	{
		Weapon.PlayAnim(DryFireAnim, FireAnimRate, TweenTime);
	}
}

function Rotator AdjustAimNew(Vector Start, optional out int bSkipDoTrace)
{
    local Ammunition Ammo;

    // stuff Ammo with AI info
    Ammo = Weapon.Ammo[ThisModeNum];
    if (Ammo == None)
    {
        Log("warning:"@Weapon@self@"needs an ammo class for nefarious AI purposes");
        return Instigator.Rotation;
    }
    else
    {
        Ammo.bTossed = bTossed;
        Ammo.bTrySplash = bRecommendSplashDamage;
        Ammo.bLeadTarget = bLeadTarget;
        Ammo.bInstantHit = bInstantHit;
        Ammo.ProjectileClass = ProjectileClass;
		Ammo.WarnTargetPct = WarnTargetPct;
        Ammo.MaxRange = MaxRange(); //amb: for autoaim
        Ammo.AutoAim = AutoAim;
		return Instigator.AdjustAimNew(Ammo, Start, bSkipDoTrace);
    }
}

simulated function vector GetFireStart(vector X, vector Y, vector Z)
{
    return Instigator.Location + Instigator.EyePosition();
}

simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
    Canvas.SetDrawColor(0,255,0);
    Canvas.DrawText("  FIREMODE "$GetItemName(string(self))$" IsFiring "$bIsFiring);
    YPos += YL;
    Canvas.SetPos(4,YPos);
/*
    Canvas.DrawText("  FireOnRelease "$bFireOnRelease$" HoldTime "$HoldTime$" MaxHoldTime "$MaxHoldTime);
    YPos += YL;
    Canvas.SetPos(4,YPos);

    Canvas.DrawText("  NextFireTime "$NextFireTime$" NowWaiting "$bNowWaiting);
    YPos += YL;
    Canvas.SetPos(4,YPos);
*/
}

function float MaxRange()
{
	return 5000;
}

// If this is a projectile weapon, then fire that projectile now.  This is separate from regular firing since, with
// things such as grenade throws, the projectile does not actually fly until far into the animation.
simulated function FireProjectile()
{
}

// GBX:naj - added 9/4/03 - implement in subclasses.
function Rotator GetLastAimRotator()
{
	return Rot(0,0,0);
}

function GetBestBurstCount( ESuppressionLevel SuppressionLevel, out int MinShots, out int MaxShots )
{
	// Override me.
	MinShots = 0;
	MaxShots = 0;
	log("GetBestBurstCount() not overridden for WeaponFire subclass "$Self.name, 'ScriptWarning' );
}

function GetOpBurstCount( out int MinShots, out int MaxShots )
{
	// Override me.
	MinShots = 0;
	MaxShots = 0;
	log("GetOpBurstCount() not overridden for WeaponFire subclass "$Self.name, 'ScriptWarning' );
}

function GetBestBurstLength( ESuppressionLevel SuppressionLevel, out float MinLen, out float MaxLen )
{
	// Override me.
	MinLen = 0.0;
	MaxLen = 0.0;
	log("GetBestBurstLength() not overridden for WeaponFire subclass "$Self.name, 'ScriptWarning' );
}

// GBX:naj - added 2/5/04
function SetNoDamageThisBullet()
{
	bIgnoreDamageThisBullet = true;
}

function SetInstaKill( bool bInstaKill );	// Implement me.

defaultproperties
{
    bHidden=true
    RemoteRole=ROLE_None

	DryFireAnim=fire_empty
    PreFireAnim=PreFire
    FireAnim=Fire
    FireLoopAnim=FireLoop
    FireEndAnim=FireEnd
    ReloadAnim=Reload

    PreFireAnimRate=1.0
    FireAnimRate=1.0
    FireLoopAnimRate=1.0
    FireEndAnimRate=1.0
    ReloadAnimRate=1.0
    TweenTime=0.1

    PreFireTime=0.0
    FireRateSP=0.5
	FireRateMP=0.5
	AIOpBurstMultiplierSP=1.0
	AIOpBurstMultiplierMP=1.0

    bModeExclusive=true

    // AI //
    bSplashDamage=false
    bRecommendSplashDamage=false
    BotRefireRate=0.95
    bTossed=false
    bLeadTarget=false
    bInstantHit=true
    ProjectileClass=None
    ProjPerFire=1
    DamageAtten=1.0
    AutoAim=0.92

	SuppressionMultiplierSP=1.0			// 1.0 has no effect.
	SuppressionMultiplierMP=1.0			// 1.0 has no effect.
	AimMultiplier_AI_MP_Sighted=1.0		// 1.0 has no effect.
	AimMultiplier_AI_SP_Sighted=1.0		// 1.0 has no effect.

    TransientSoundVolume=0.6
	MaxHoldTime=0.0

	bIsFiring=false
	bFireOnRelease=false
	bSoundsLoaded=false
	bPlayStereoWeapons=true
}
