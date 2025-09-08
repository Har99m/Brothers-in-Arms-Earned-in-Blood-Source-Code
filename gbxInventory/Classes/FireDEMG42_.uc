//=============================================================================
// German MG42 fire mode class.
//
// Author: Neil Johnson, Gearbox Software.
//=============================================================================
class FireDEMG42_ extends InstantFire;

// loops for things like machine guns
var String FireLoopSoundName;
var String StereoFireLoopSoundName;
var String FireEndLoopSoundName;
var String StereoFireEndLoopSoundName;

// sounds
var() Sound FireLoopSound;

// cues for the loops
var Cue FireLoopSoundCue;
var Cue StereoFireLoopSoundCue;
var Cue FireEndLoopSoundCue;
var Cue StereoFireEndLoopSoundCue;

var float FireLoopSustainEndTime;
var float fAmbientSoundFadeOutTime;

//---------------------------------------------------------
//	Variables
//---------------------------------------------------------
var Rotator		AimRot;		// Direction the weapon was aimed at.

// If the fire mode is being destroyed, stop any and all sounds immediatley
simulated function Destroyed()
{
	//log( self$" FireDEMG42_::Destroyed()", 'MP' );
    
    Super.Destroyed();
        
    // Make sure any looping sounds stop
	//log( self$ " FireDEMG42_::Destroyed() Weapon: "$Weapon, 'MP');
	
	if ( FireSoundHandle != 0 )
	{
		//log(self$ " FireDEMG42_::Destroyed() calling StopSound()!", 'MP');   
		StopSound( FireSoundHandle );
	}

	//log(self$ " FireDEMG42_::Destroyed() setting AmbientSound to None!", 'MP');   
	PlayAmbientSound(None);

    Super.Destroyed();
}

//---------------------------------------------------------
//	PostNetBeginPlay
//---------------------------------------------------------
function PostNetBeginPlay()
{
	//log( " FireDEMG42_::PostNetBeginPlay()", 'MP' );

	Super.PostNetBeginPlay();

	// GBX:naj - spawning the muzzle flash is required here to avoid it flashing the first time you mount the weapon.
	if ( ((FlashEmitter == None) || FlashEmitter.bDeleteMe) && FlashEmitterClass != None )
    {
		FlashEmitter = Spawn(FlashEmitterClass);
		gbxMuzzleFlash( FlashEmitter ).InitializeMuzzleFlash();
    }

	// Loops
	if ( FireLoopSoundName != "" )
	{
		FireLoopSoundCue = LoadSound( FireLoopSoundName );
		FireLoopSound = Sound( DynamicLoadObject( FireLoopSoundName, class'Sound' ) );
	}

	if ( StereoFireLoopSoundName != "" )
	{
		StereoFireLoopSoundCue = LoadSound( StereoFireLoopSoundName );
	}
		

	if ( FireEndLoopSoundName != "" )
		FireEndLoopSoundCue = LoadSound( FireEndLoopSoundName );
    
	if ( StereoFireEndLoopSoundName != "" )
		StereoFireEndLoopSoundCue = LoadSound( StereoFireEndLoopSoundName );

	if ( FireLoopSoundCue != None )
	{
		if ( Weapon.ThirdPersonActor != None )
		{
			Weapon.ThirdPersonActor.SoundRadius = FireLoopSoundCue.MaximumDistance;
		}
	}
	
	//log(self$ " FireDEMG42_::PostNetBeginPlay() FireLoopSoundCue: "$FireLoopSoundCue$" FireLoopSound: " $FireLoopSound$ " Weapon: " $Weapon$ " Weapon.ThirdPersonActor: " $Weapon.ThirdPersonActor, 'MP');
}

//---------------------------------------------------------
//	PlayFiring
//---------------------------------------------------------
function PlayFiring()
{
	if ( Instigator.Weapon.IsA( 'WeapDEMG42_' ) )
	{
		WeapDEMG42_( Instigator.Weapon ).PlayFiringAnim();
	}

	ClientPlayForceFeedback(FireForce);
}

//---------------------------------------------------------
//	PlayReloading
//---------------------------------------------------------
simulated function PlayReloading()
{
	local bool bKeepFiring;

	//log( self$ " FireDEMG42::PlayReloading()", 'MP' );

	bKeepFiring = bIsFiring;

	Weapon.ClientStopFire(0);
	Weapon.ReloadClip();

	if ( bKeepFiring )
		gbxWeapon( Weapon ).StartFiringWeapon();
}

simulated function bool ReadyToFire()
{
	return AllowFire();
}

//---------------------------------------------------------
//	AllowFire
//---------------------------------------------------------
simulated function bool AllowFire()
{
	if (Weapon.IsA('gbxWeapon') && Instigator.Controller.bIsHumanPlayer)
	{
		if (gbxWeapon(Weapon).bAimingAtFriendly)
			return false;
	}
	return Super.AllowFire();
	/*
	// Do the relatively-expensive muzzle check only on every third bullet.
	// (Handled in parent.)
	if ( ShotCount % 3 != 0 )
	{
		return true;
	}
    else if (Super.AllowFire() && Instigator.ApproveShot() )
	{
        return true;
	}
    else
    {
        //ClickTime = Level.TimeSeconds + 0.25;
        return false;
    }
	*/
}

//---------------------------------------------------------
//	GetMuzzleFlash
//---------------------------------------------------------
simulated function Emitter GetMuzzleFlash()
{
	local Vector X,Y,Z;
	local AttachmentDEMG42_ Attachment;

	GetAxes( Weapon.Rotation, X,Y,Z);

	if ( ((FlashEmitter == None) || FlashEmitter.bDeleteMe) && FlashEmitterClass != None )
    {
		Attachment = WeapDEMG42_( Weapon ).GetAttachment();
		if ( Attachment == None )
			return None;

        FlashEmitter = Spawn(FlashEmitterClass);
		FlashEmitter.SetLocation( Weapon.Location + Attachment.MuzzleOffset.X*X + Attachment.MuzzleOffset.Y*Y + Attachment.MuzzleOffset.Z*Z );
		FlashEmitter.SetRotation( Weapon.Rotation );
		FlashEmitter.SetBase( Weapon );		

		gbxMuzzleFlash( FlashEmitter ).InitializeMuzzleFlash();
    }

	FlashEmitter.Instigator = Self.Instigator;
	return FlashEmitter;
}

//---------------------------------------------------------
//	StartFiringWeapon
//---------------------------------------------------------
function StartFiringWeapon()
{
	//log(self$ " Time:"$Level.TimeSeconds$" FireDEMG42_::StartFiringWeapon() Weapon.ThirdPersonActor.Instigator="$Weapon.ThirdPersonActor.Instigator$" Instigator="$Instigator$" Local="$Instigator.IsLocallyControlled()$"Level.GetLocalPlayerController()="$Level.GetLocalPlayerController(), 'MP' );

	if ( FlashEmitter != None && FlashEmitter.IsA( 'gbxMuzzleFlash' ) )
		gbxMuzzleFlash( FlashEmitter ).FireButtonPressed();

    // client
    if (Instigator.IsLocallyControlled())
    {
		if ( Instigator.Controller == Level.GetLocalPlayerController() )
		{
			//log(self$ " Time:"$Level.TimeSeconds$" FireDEMG42_::StartFiringWeapon() Instigator.Controller == Level.GetLocalPlayerController()!  About to play sound locally!", 'MP' );

			if ( FireSoundHandle == 0 )  
			{
				if ( StereoFireLoopSoundCue != None /*&& (Instigator.Controller == Level.GetLocalPlayerController())*/ )
				{
					FireSoundHandle = Weapon.PlayLocalSoundCue(StereoFireLoopSoundCue, SLOT_None, false);	
					//log(self$ " FireDEMG42_::StartFiringWeapon() Setting SustainEndTime: " $FireLoopSustainEndTime, 'MP');  
				}
				else
				{
					//log( self$ " FireDEMG42_::StartFiringWeapon() StereoFireLoopSoundCue is NULL so MONO first person firing sound will play!  Baaaad!", 'MP' );				
					FireSoundHandle = Weapon.PlayOwnedSoundCue(FireLoopSoundCue, SLOT_None, TransientSoundVolume,,,,true);	
				}
			}
		}
    }

	// Change fire states
	if ( !WeapDEMG42_(Weapon).bWeaponFiring )
	{
		StartFiring();
	}
}

//---------------------------------------------------------
//	StopFiringWeapon
//---------------------------------------------------------
function StopFiringWeapon()
{
	//log( " FireDEMG42_::StopFiringWeapon()", 'MP' );

	if ( FlashEmitter != None && FlashEmitter.IsA( 'gbxMuzzleFlash' ) )
		gbxMuzzleFlash( FlashEmitter ).FireButtonReleased();

	StopFiring();
}

//---------------------------------------------------------
//	GetBestBurstLength
//---------------------------------------------------------
function GetBestBurstLength( ESuppressionLevel SuppressionLevel, out float MinLen, out float MaxLen )
{
	switch ( SuppressionLevel )
	{
	case SL_UNSUPPRESSED:
		MinLen = BurstLength_Low.Min;
		MaxLen = BurstLength_Low.Max;
		break;
	case SL_SUPPRESSED:
		MinLen = BurstLength_High.Min;
		MaxLen = BurstLength_High.Max;
		break;
	}
}

// PSV: 11/29/2004 Added fire loop support for machine guns
simulated function PlayAmbientSound(Sound aSound)
{
	if (Weapon.ThirdPersonActor == None) 
	{
        //log(self$ " FireDEMG42::PlayAmbientSound() Weapon: " $Weapon$ " Weapon.ThirdPersonActor == NULL!!!  BAD!!", 'MP');
		return;		
	}

	//log(self$ "FireDEMG42::PlayAmbientSound() aSound: "$aSound, 'MP');

	// Because users can fire and release super fast, we need to sustain the fireloop long enough 
	// so that at least one fire "bang" sound is played
    if ( aSound == None )
	{		
		if  ( Weapon.ThirdPersonActor.AmbientSound != None )
		{
			//log(self$ "FireDEMG42::PlayAmbientSound() Setting Weapon.ThirdPersonActor.AmbientSound:"$Weapon.ThirdPersonActor.AmbientSound$" to "$aSound, 'MP');
			// Set a fade-out time for the fire looping sound
			Weapon.ThirdPersonActor.m_fAmbientSoundFadeOutTime = fAmbientSoundFadeOutTime;
			Weapon.ThirdPersonActor.AmbientSound = aSound;
		}
		else
		{
			//log(self$ "FireDEMG42::PlayAmbientSound() Weapon.ThirdPersonActor.AmbientSound is already set to None.", 'MP');
		}
    }
	else
	{
		//log(self$ "PlayAmbientSound() Weapon.ThirdPersonActor="$Weapon.ThirdPersonActor$" AmbientSound set to "$aSound, 'MP');   
		Weapon.ThirdPersonActor.AmbientSound = aSound;
	}
}

// Called locally to stop first person fire loop and play one off shot
function StopFiring()
{
	//log( " FireDEMG42_::StopFiring() bIsFiring="$bIsFiring$" WeapDEMG42_(Weapon).bWeaponFiring="$WeapDEMG42_(Weapon).bWeaponFiring$" FireSoundHandle="$FireSoundHandle, 'MP' );

	if ( !WeapDEMG42_(Weapon).bWeaponFiring && FireSoundHandle == 0 )
	{
		//log(self$ " Time:"$Level.TimeSeconds$" FireDEMG42::StopFiring() Returning because Weapon.bWeaponFiring == FALSE!", 'MP' );
		return;
	}
	
	Super.StopFiring();

	//log(self$ " Time:"$Level.TimeSeconds$" FireDEMG42::StopFiring() Weapon.bWeaponFiring="$WeapDEMG42_(Weapon).bWeaponFiring$" FireSoundHandle=" $FireSoundHandle, 'MP' );

	if (Instigator.IsLocallyControlled())
	{
		//log(self$ " Time:"$Level.TimeSeconds$" FireDEMG42::StopFiring() LOCALLY CONTROLLED!", 'MP');

		if ( StereoFireEndLoopSoundCue != None && (Instigator.Controller == Level.GetLocalPlayerController()) )
		{
			if ( FireSoundHandle != 0 )
			{
				//log( self$ " FireDEMG42::StopFiring() Playing stereo one off shot", 'MP');	
				Weapon.PlayLocalSoundCue(StereoFireEndLoopSoundCue, SLOT_None, false);	
			}
			else
			{
				//log( self$ " Time:"$Level.TimeSeconds$" FireDEMG42::StopFiring() FireSoundHandle is NULL so we didnt play stereofireendloopsoundcue!", 'MP' );
			}
		}
		else
		{
			//log(self$ " Time:"$Level.TimeSeconds$" FireDEMG42::StopFiring() Weapon.ThirdPersonActor.AmbientSound="$Weapon.ThirdPersonActor.AmbientSound, 'MP' );
			//log(self$ " Time:"$Level.TimeSeconds$" FireDEMG42::StopFiring() Missing stereo cue or AI guy stopped firing on server.  Playing mono one off shot", 'MP');	
			Weapon.PlayLocalSoundCue(FireEndLoopSoundCue, SLOT_None, false);	
		}
	}

	if ( Weapon.ThirdPersonActor.AmbientSound != None )
	{
		// This shouldn't be the case for the local guy!!!!!!!! BAD!!!!
		//log(self$ " Time:"$Level.TimeSeconds$" FireDEMG42::StopFiring() Playing mono one off shot", 'MP');
		Weapon.PlayRemoteSoundCue(FireEndLoopSoundCue, SLOT_None, true, false);
	}
	else
	{
		//log(self$ " Time:"$Level.TimeSeconds$" FireDEMG42::StopFiring() Not playing one off end shot because Weapon.ThirdPersonActor.AmbientSound is NULL!");
	}
	
	// Was the stereo loop playing?
	if ( FireSoundHandle != 0 )					
		StopSound( FireSoundHandle );

	// Stop the mono loop
	PlayAmbientSound(None);

	FireSoundHandle = 0;
}

auto state Idle
{
    function BeginState()
    {
	//log(" Time:"$Level.TimeSeconds$" FireDEMG42_::Idle::BeginState()", 'MP' );
        PlayAmbientSound(None);
    }

    function EndState()
    {
    }

    function StartFiring()
    {
	//log( " Time:"$Level.TimeSeconds$" FireDEMG42_::Idle::StartFiring()", 'MP' );
	//bWeaponFiring = true;
        GotoState('FireLoop');
    }
}

state FireLoop
{
    function BeginState()
    {
	//log( " Time:"$Level.TimeSeconds$" FireDEMG42_::FireLoop::StartFiring() Calling PlayAmbientSound("$FireLoopSound$")", 'MP');
	PlayAmbientSound(FireLoopSound);
    }

    function StopFiring()
    {
	//log( " Time:"$Level.TimeSeconds$" FireDEMG42_::FireLoop::StopFiring()", 'MP' );
	Global.StopFiring();
	GotoState('Idle');
    }

    function EndState()
    {
    }
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
    AmmoClass=class'AmmoDEMG42_'
    AmmoPerFire=1
    DamageType=class'DamageDEMG42_'
	Damage_Human_SP=(min=90,max=120)
	Damage_Human_MP=(min=90,max=120)
	Damage_AI_SP=(min=90,max=120)
	Damage_AI_MP=(min=90,max=120)
    bPawnRapidFireAnim=true
	Load=1

	FireAnim=Fire
    FireEndAnim=None
    FireLoopAnim=None
	ReloadAnim=None

	FlashEmitterClass=class'gbxEffects.MuzzleFlashMG42_'

    FireForce="MachineGunFire"   // jdf

	PreFireTime=0.0
	FireRateSP=0.06
	FireRateMP=0.06
    AIFireRateSP=0.06
	AIFireRateMP=0.06
    bModeExclusive=true

	SuppressionMultiplierSP=1.5

	TraceRange=15000

	bWaitForRelease=false

	ShakeOffsetMag=(X=1.0,Y=1.0,Z=1.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=2
    ShakeRotMag=(X=50.0,Y=50.0,Z=50.0)
    ShakeRotRate=(X=10000.0,Y=10000.0,Z=10000.0)
    ShakeRotTime=2

	BurstLength_Low=(Min=0.05,Max=1.5)
	BurstLength_High=(Min=0.2,Max=0.5)

	// This really sucks, but constants are supported here, so I'm just setting this to the value of the constant.
	FireType=1

	AimErrorMin_Human=450
	AimErrorMax_Human_Crouched=500	
	AimErrorMax_Human_Standing=900
	AimErrorMin_Human_Zoomed=150
	AimErrorMax_Human_Zoomed=450

	AimErrorMin_AI_SP=250
	AimErrorMax_AI_SP_Crouched=250
	AimMultiplier_AI_SP_Sighted=1.0

	ShotCountMod=3

	// One off sounds
	//FireSoundName="W_MG42A.FIRELOOPEND"
	
	// Loops
	FireLoopSoundName="W_MG42A.FIRELOOP"
	StereoFireLoopSoundName="W_MG42A.FIRELOOP_ST"
	FireEndLoopSoundName="W_MG42A.FIRELOOPEND"
	StereoFireEndLoopSoundName="W_MG42A.FIRELOOPEND_ST"

	//MinFireLoopSustainTime = 0.0
	//bCheckForEndSustainLoop = false
	FireLoopSustainEndTime = 0.0
	fAmbientSoundFadeOutTime = 0.1
}
