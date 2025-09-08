class TankM10_ extends Tank;


var	int		TurretYaw;
var	int		PreviousTurretYaw;
var	int		OldTurretYaw;  // to decide if turret rotating sounds need to be played
var	int		MainGunPitch;

var	name	TurretBoneName;
var	name	MainGunBoneName;
var	name	MainGunMuzzleBoneName;

var float 		MainGunTraceAccuracy;
var class<Projector> ExplosionDecal;
var float		ExploWallOut;	// distance to move explosions out from wall

var class<InstantFire> MainGunFireModeClass;
var InstantFire		MainGunFireMode;
var Ammunition 		MainGunAmmo;
var class<Emitter>	MainGunFlashEmitterClass;
var class<Emitter>	MainGunSmokeEmitterClass;
var vector		MainGunEmitterOffset;

var		float	fMainGunReFireTime;
var		float	fMainGunReFireDelay;

var		float	TurretRotationSpeed;	// degrees per second
var		float	MainGunRotationSpeed;	// degrees per second
var		float	MainGunUpwardFireArc;	// in degrees
var		float	MainGunDownwardFireArc;	// in degrees

var Cue		MainGunFireSound;
var string	MainGunFireSoundName;

var Cue		TurretRotatingSound;  // turret rotating sound is looped
var string	TurretRotatingSoundName;
var int		TurretRotatingSoundHandle;
var Cue		TurretStopSound;
var string	TurretStopSoundName;
var float	TurretStartTime;
var float	TurretStopTime;

// player usable 50 cal. machine gun...
var WeapUSM10_50cal WeapUSM10_50calMachineGun;
var vector Weap50calOffset;
var AttachedPart ExtendedAttachment_50cal;
var string ExtendedAttachmentMeshName;

var bool 	bHasCreatedTriggers;
var gbxContextUseTrigger MachineGunRearTrigger;	// Trigger to allow the player to mount the machine gun.
var vector	MachineGunRearTriggerOffset;
var float	MachineGunRearTriggerRadius;
var gbxContextUseTrigger MachineGunTurretTrigger;	// Trigger to allow the player to mount the machine gun.
var vector	MachineGunTurretTriggerOffset;
var float	MachineGunTurretTriggerRadius;

var array<name> CommanderStandingIdleAnims;
var array<name> CommanderSittingIdleAnims;
var name CommanderStandingToSittingAnim;
var name CommanderSittingToStandingAnim;

var TankM10LoaderPawn M10LoaderPawn;
var vector TankLoaderPawnOffset;
var rotator TankLoaderPawnRotation;

var() CharacterSetup.EUSCharacterTypes	LoaderUSCharType;
var string LoaderAnimPkg;
var array<name> LoaderIdleAnims;
var name LoaderFireAnim;
var name LoaderReloadAnim;
var name LoaderDeathAnim;

var TankM10GunnerPawn TankGunnerPawn;
var vector TankGunnerPawnOffset;
var rotator TankGunnerPawnRotation;

var() CharacterSetup.EUSCharacterTypes	GunnerUSCharType;
var string GunnerAnimPkg;
var name GunnerIdleAnim;


simulated function PreBeginPlay()
{
	Mesh = Mesh( DynamicLoadObject( "k_vehicle_us.m10_tank", class'Mesh' ) );

	super.PreBeginPlay();
}

simulated function SetupTracks()
{
	Skins.Length = 4;
	Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_m10_gbx", class'GbxShaderMaterial' ) );
	Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_m10_alpha_gbx", class'GbxShaderMaterial' ) );
	Skins[2] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_m10_trackleft_gbx", class'GbxShaderMaterial' ) );
	Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_m10_trackright_gbx", class'GbxShaderMaterial' ) );

	LeftTrackTextureIndex = 2;
	RightTrackTextureIndex = 3;

	super.SetupTracks();
}

simulated function BeginPlay()
{
	SetPhysics(PHYS_Karma);
}

simulated function PostNetBeginPlay()
{
	local vector RotX, RotY, RotZ;
	local vector BoneLoc;

	Super.PostNetBeginPlay();

	MainGunFireMode = Spawn(MainGunFireModeClass, self);
	if (MainGunFireMode == None)
		Log(name $ ".PostNetBeginPlay() - Couldn't spawn MainGunFireMode!!!");
	else
	{
		MainGunAmmo = Spawn(MainGunFireMode.AmmoClass, MainGunFireMode);
	}

	ExtendedAttachment_50cal = Spawn( class'AttachedPart', self );
	ExtendedAttachment( ExtendedAttachment_50cal, 'mounted_mg', '50cal' );

    GetAxes(Rotation,RotX,RotY,RotZ);

	BoneLoc = GetBoneCoords(NinePointBlendBone).origin;
	WeapUSM10_50calMachineGun = spawn(class'WeapUSM10_50cal', self,, BoneLoc + Weap50calOffset.X * RotX + Weap50calOffset.Y * RotY + Weap50calOffset.Z * RotZ);
	WeapUSM10_50calMachineGun.SetBase(self);
	WeapUSM10_50calMachineGun.Tag = WeapUSM10_50calMachineGun.name;
	WeapUSM10_50calMachineGun.bHidden = true;

	WeapUSM10_50calMachineGun.SetMount(self);
	WeapUSM10_50calMachineGun.SetExtendedAttachment(ExtendedAttachment_50cal);
	WeapUSM10_50calMachineGun.SetAnims(ForwardLevelAnim, TankHatchClosedIdleAnim);

	CreateSounds();
}

function InitCommander()
{
	local TankCommanderPawnHitCylinder TCPHC;
	local int nHealth;

	if (bSpawnCommander)
	{
		CommanderPawn = spawn(class'TankM10CommanderPawn', self, TankCommanderTag);

		// Set up the commander's character type, which is used to determine his VoiceType for battle dialogue.
		if ( CommanderUSCharType != USCharNone )
		{
			CommanderPawn.CharacterSetupClass = class'CharacterSetupUSA';
			CommanderPawn.SetCharacterType( CommanderUSCharType );

			SetCharacterType( CommanderUSCharType );
		}

		CommanderPawn.SetVoiceType( CommanderPawn.GetCharacterVoiceType() );

		if (CommanderPawn != None)
		{
			AttachToBone( CommanderPawn, 'Commander' );

			CommanderPawn.SetRelativeRotation( TankCommanderPawnRotation );
			CommanderPawn.SetRelativeLocation( TankCommanderPawnOffset );

			CommanderPawn.SetM10CommanderAnims(CommanderAnimPkg, CommanderStandingIdleAnims, CommanderSittingIdleAnims,
											CommanderHitPulledInAnim, CommanderStandingToSittingAnim, CommanderSittingToStandingAnim,
											CommanderMoveOutAnim, CommanderTankBlownupAnim);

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
						CommanderPawn.bHidePawn = false;  // don't hide the pawn when animation is done playing
						CommanderPawn.GotoState('Dying');
					}

					CommanderPawn.Health = nHealth;
				}
			}

		}

		M10LoaderPawn = spawn(class'TankM10LoaderPawn', self);

		// Set up the loader's character type, which is used to determine his VoiceType for battle dialogue.
		if ( LoaderUSCharType != USCharNone )
		{
			M10LoaderPawn.CharacterSetupClass = class'CharacterSetupUSA';
			M10LoaderPawn.SetCharacterType( LoaderUSCharType );
		}

		M10LoaderPawn.SetVoiceType( M10LoaderPawn.GetCharacterVoiceType() );

		if (M10LoaderPawn != None)
		{
			AttachToBone( M10LoaderPawn, 'Loader' );

			M10LoaderPawn.SetRelativeRotation( TankLoaderPawnRotation );
			M10LoaderPawn.SetRelativeLocation( TankLoaderPawnOffset );

			M10LoaderPawn.SetM10LoaderAnims(LoaderAnimPkg, LoaderIdleAnims, LoaderFireAnim, LoaderReloadAnim, LoaderDeathAnim);
		}

		TankGunnerPawn = spawn(class'TankM10GunnerPawn', self);

		// Set up the loader's character type, which is used to determine his VoiceType for battle dialogue.
		if ( GunnerUSCharType != USCharNone )
		{
			TankGunnerPawn.CharacterSetupClass = class'CharacterSetupUSA';
			TankGunnerPawn.SetCharacterType( GunnerUSCharType );
		}

		TankGunnerPawn.SetVoiceType( TankGunnerPawn.GetCharacterVoiceType() );

		if (TankGunnerPawn != None)
		{
			AttachToBone( TankGunnerPawn, 'Gunner' );

			TankGunnerPawn.SetRelativeRotation( TankGunnerPawnRotation );
			TankGunnerPawn.SetRelativeLocation( TankGunnerPawnOffset );

			TankGunnerPawn.SetM10GunnerAnim(GunnerAnimPkg, GunnerIdleAnim);
		}
	}
	else
	{
		PlayAnim(TankHatchClosedIdleAnim);
	}
}

simulated function CreateSounds()
{
	if ( MainGunFireSoundName != "" )
		MainGunFireSound = LoadSound( MainGunFireSoundName );
	if ( EngineIdleSoundName != "" )
		EngineIdleSound = Sound( DynamicLoadObject( EngineIdleSoundName, class'Sound' ) );
	if ( DrivingSoundName != "" )
		DrivingSound = Sound( DynamicLoadObject( DrivingSoundName, class'Sound' ) );

	if ( TurretRotatingSoundName != "" )
		TurretRotatingSound = LoadSound( TurretRotatingSoundName );
	if ( TurretStopSoundName != "" )
		TurretStopSound = LoadSound( TurretStopSoundName );
}

function CreateTriggers()
{
	local vector RotX, RotY, RotZ;
	local vector Offset;

    GetAxes(Rotation,RotX,RotY,RotZ);

	Offset = MachineGunRearTriggerOffset.X * RotX + MachineGunRearTriggerOffset.Y * RotY + MachineGunRearTriggerOffset.Z * RotZ;
	MachineGunRearTrigger = spawn(class'gbxContextUseTrigger', self,, Location + Offset);
	MachineGunRearTrigger.SetBase(self);
	MachineGunRearTrigger.SetCollisionSize(MachineGunRearTriggerRadius, 50 );
	MachineGunRearTrigger.SetCollision(true, false, false);
	MachineGunRearTrigger.m_eUseType=UseTankMachineGun;
	MachineGunRearTrigger.Event = WeapUSM10_50calMachineGun.Tag;
	MachineGunRearTrigger.bHidden = true;
	if (bDisablePlayerUseableTriggers)
		MachineGunRearTrigger.bDisabled = true;

	Offset = MachineGunTurretTriggerOffset.X * RotX + MachineGunTurretTriggerOffset.Y * RotY + MachineGunTurretTriggerOffset.Z * RotZ;
	MachineGunTurretTrigger = spawn(class'gbxContextUseTrigger', self,, Location + Offset);
	MachineGunTurretTrigger.SetBase(self);
	MachineGunTurretTrigger.SetCollisionSize(MachineGunTurretTriggerRadius, 50);
	MachineGunTurretTrigger.SetCollision(true, false, false);
	MachineGunTurretTrigger.m_eUseType=UseTankMachineGun;
	MachineGunTurretTrigger.Event = WeapUSM10_50calMachineGun.Tag;
	MachineGunTurretTrigger.bHidden = true;
	if (bDisablePlayerUseableTriggers)
		MachineGunTurretTrigger.bDisabled = true;

	WeapUSM10_50calMachineGun.SetTriggers(MachineGunRearTrigger, MachineGunTurretTrigger);
}

function MatchStarting()
{
	local MeshAnimation	aMeshAnim;

	Super.MatchStarting();

	ExtendedAttachment( ExtendedAttachment_50cal, 'mounted_mg', '50cal' );

	aMeshAnim = MeshAnimation( DynamicLoadObject( ExtendedAttachmentMeshName, class'MeshAnimation' ) );
	if ( aMeshAnim != None )
	{
		if ( MeshAnim != None )
			UnlinkSkelAnim( MeshAnim, false );
		if (LinkSkelAnim( aMeshAnim ))
		{
			MeshAnim = aMeshAnim;
		}
		bInitializeAnimation = false;
	}

	RestartAnimQueue();
}

simulated function Destroyed()
{
	Log( name $ ".(TankM10_).Destroyed()", 'Tank' );

	if (MainGunFireMode != None)
		MainGunFireMode.Destroy();

	if (MainGunAmmo != None)
		MainGunAmmo.Destroy();

	if (WeapUSM10_50calMachineGun != None)
		WeapUSM10_50calMachineGun.Destroy();

	if (MachineGunRearTrigger != None)
		MachineGunRearTrigger.Destroy();
	if (MachineGunTurretTrigger != None)
		MachineGunTurretTrigger.Destroy();

	if (ExtendedAttachment_50cal != None)
		ExtendedAttachment_50cal.Destroy();

	if (M10LoaderPawn != None)
		M10LoaderPawn.Destroy();

	if (TankGunnerPawn != None)
		TankGunnerPawn.Destroy();

	super.Destroyed();
}

simulated function Tick(float DeltaTime)
{
	super.Tick( DeltaTime );

	if (!bHasCreatedTriggers)
	{
		CreateTriggers();
		bHasCreatedTriggers = true;
	}

	if (Health <= 0)  // died?
	{
		bNoSound = false;  // make sure sounds aren't played anymore on this tank

		AmbientSound = None;
		if (MyBulletListener != None)
			MyBulletListener.AmbientSound = None;

		if (TurretRotatingSoundHandle != 0)
		{
			StopSound( TurretRotatingSoundHandle, 0.1 );
			TurretRotatingSoundHandle = 0;
		}

		return;
	}

//	if (Rise > 0)
//		TurretRotate(DeltaTime, true);  // counter-clockwise
//	else if (Rise < 0)
//		TurretRotate(DeltaTime, false);  // clockwise

	if (Rise > 0)
		MainGunRotate(DeltaTime, true);  // up
	else if (Rise < 0)
		MainGunRotate(DeltaTime, false);  // down

//	if (bVehicleIsAltFiring && (fCoaxGunReFireTime < Level.Timeseconds))
//	{
//		FireCoaxGun();
//	}

	if (abs(TurretYaw - OldTurretYaw) > 500)  // has turret moved a large amount?
	{
		if (TurretStartTime < 0)  // has start time not been set yet?
		{
			TurretStartTime = Level.TimeSeconds;  // set it
		}
		else if (TurretStartTime + 0.1 < Level.TimeSeconds)  // has it been going for at least 1/10th a second?
		{
			if (TurretRotatingSoundHandle == 0)
			{
				TurretRotatingSoundHandle = PlaySoundCue( TurretRotatingSound, SLOT_NONE, TransientSoundVolume,,,,false);
			}
			OldTurretYaw = TurretYaw;
			TurretStopTime = -1.0f;  // hasn't stopped yet
		}
	}
	else if ((TurretRotatingSoundHandle != 0) && (TurretYaw == PreviousTurretYaw))  // turret is rotating and turret might have stopped...
	{
		if (TurretStopTime < 0)  // has stop time not been set yet?
		{
			TurretStopTime = Level.TimeSeconds;
		}
		else if (TurretStopTime + 0.1 < Level.TimeSeconds)  // has it been stopped at least 1/10th of a second?
		{
			if (TurretRotatingSoundHandle != 0)
			{
				StopSound( TurretRotatingSoundHandle );
				TurretRotatingSoundHandle = 0;

				PlaySoundCue( TurretStopSound, SLOT_NONE, TransientSoundVolume,,,,false);
				TurretStartTime = -1.0f;  // hasn't started yet
			}
		}
	}

	PreviousTurretYaw = TurretYaw;
}


function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, Vector Momentum, class<DamageType> DamageType, optional name HitBoxName)
{
	local int InitialHealth;
	local WargamePawn WP;

	InitialHealth = Health;

//	Log(name $ ".TakeDamage - Damage = " $ Damage $ "  instigatedBy = " $ instigatedBy.name $ ", DamageType.name = " $ DamageType.name, 'Tank');

	super.TakeDamage(Damage, instigatedBy, Hitlocation, Momentum, DamageType, HitBoxName);

	if ((InitialHealth > 0) && (Health <= 0))  // did we just now die?
	{
		// swap the skins out for the damaged versions...
		Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_m10_dmg_gbx", class'GbxShaderMaterial' ) );
		Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_m10_alpha_dmg_gbx", class'GbxShaderMaterial' ) );
		Skins[2] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_m10_trackleft_dmg_gbx", class'GbxShaderMaterial' ) );
		Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_m10_trackright_dmg_gbx", class'GbxShaderMaterial' ) );

		if (M10LoaderPawn != None)
			M10LoaderPawn.KillLoader(instigatedBy, DamageType);

		// if the player is using the machine gun, kick them off before removing the triggers...
		WP = WargamePawn( Level.GetLocalPlayerController().Pawn );

		if ((WP != None) && (WP.bIsManningTurret))
		{
			WP.PrepareTurretDismount();
			WP.CompleteTurretDismount();
			WP.StartGoingToStand(true);  // don't play the animation
		}

		if (MachineGunRearTrigger != None)
		{
			MachineGunRearTrigger.Destroy();
			MachineGunRearTrigger = None;
		}
		if (MachineGunTurretTrigger != None)
		{
			MachineGunTurretTrigger.Destroy();
			MachineGunTurretTrigger = None;
		}
	}
}

simulated function rotator AdjustAimMainGun()
{
	local rotator MainGunRot;

	MainGunRot.Pitch = (Rotation.Pitch + MainGunPitch) & 65535;
	MainGunRot.Yaw = (Rotation.Yaw - TurretYaw) & 65535;
	MainGunRot.Roll = 0;

	return MainGunRot;
}

simulated function FireMainGun()
{
	local vector MainGunLoc;
	local rotator MainGunRot;
	local vector RotX, RotY, RotZ;
	local float YOffset, ZOffset;
	local vector EndTrace, X;
	local int AimError;
	local rotator AdjustedAim;
	local gbxTankShell TankShell;

	MainGunLoc = GetTagCoords( MainGunMuzzleBoneName ).origin;

	MainGunRot.Pitch = MainGunPitch;
	MainGunRot.Yaw = -TurretYaw;
	MainGunRot.Roll = 0;

	MainGunRot = Rotation + MainGunRot;

    GetAxes(MainGunRot,RotX,RotY,RotZ);

	MainGunLoc = MainGunLoc + MainGunEmitterOffset.X * RotX + MainGunEmitterOffset.Y * RotY + MainGunEmitterOffset.Z * RotZ;

	// spawn main gun muzzle flash emitter...
	spawn(MainGunFlashEmitterClass, None,, MainGunLoc, MainGunRot);

	MainGunRot.Pitch = 0;  // ignore main gun pitch for main gun smoke and dust emitter
	MainGunRot.Yaw = -TurretYaw;
	MainGunRot.Roll = 0;

	MainGunRot = Rotation + MainGunRot;

	// spawn main gun smoke and dust emitter...
	spawn(MainGunSmokeEmitterClass, None,, MainGunLoc, MainGunRot);

	YOffset = 0.0f;
	ZOffset = 0.0f;

	AimError = 10;

	AdjustedAim = AdjustAimMainGun();
	EndTrace = MainGunLoc + (YOffset + MainGunTraceAccuracy * (FRand() - 0.5 ) ) * RotY * 1000
		+ (ZOffset + MainGunTraceAccuracy * (FRand() - 0.5 )) * RotZ * 1000;
	X = vector(AdjustedAim);
	EndTrace += (10000 * X);

	AdjustedAim = rotator(EndTrace - MainGunLoc);

	TankShell = Spawn( class'gbxTankShell', self,, MainGunLoc, AdjustedAim );
	TankShell.Instigator = self;

	PlaySoundCue( MainGunFireSound, SLOT_NONE, TransientSoundVolume,,,,false);

	PlayMainGunFiringAnim(TurretYaw);

	if (M10LoaderPawn != None)
		M10LoaderPawn.GotoState('FireThenReload');
}

function KDriverEnter(Pawn P)
{
    Super.KDriverEnter(P);

	AmbientSound = EngineIdleSound;
}

function bool KDriverLeave(bool bForceLeave)
{
	local bool result;

	result = Super.KDriverLeave(bForceLeave);

	AmbientSound = None;
	if (MyBulletListener != None)
		MyBulletListener.AmbientSound = None;

	return result;
}

simulated function VehicleFire(bool bWasAltFire)
{
	super.VehicleFire( bWasAltFire );

	if (!bWasAltFire)  // fire the main gun
	{
		if (fMainGunReFireTime < Level.TimeSeconds)
		{
			fMainGunReFireTime = Level.TimeSeconds + fMainGunReFireDelay;

			FireMainGun();
		}
	}

//	if (bWasAltFire)  // fire the machine gun
//	{
//		CoaxGunSoundHandle = PlaySound( CoaxGunFireLoopSound, SLOT_NONE, TransientSoundVolume,,,,false);
//
//		MuzzleFlash = CoaxFireMode.GetMuzzleFlash();
//
//		if ( MuzzleFlash.IsA( 'gbxMuzzleFlash' ) )
//			gbxMuzzleFlash(MuzzleFlash).FireButtonPressed();
//
//		FireCoaxGun();
//	}
}

simulated function VehicleCeaseFire(bool bWasAltFire)
{
	super.VehicleCeaseFire( bWasAltFire );

	if (bWasAltFire)  // stop the machine gun
	{
	}

//	if (bWasAltFire)  // stop the machine gun
//	{
//		StopSound( CoaxGunSoundHandle );
//		PlaySound( CoaxGunFireOnceSound, SLOT_NONE, TransientSoundVolume,,,,false);
//
//		MuzzleFlash = CoaxGunFireMode.GetMuzzleFlash();
//
//		if ( MuzzleFlash.IsA( 'gbxMuzzleFlash' ) )
//			gbxMuzzleFlash(MuzzleFlash).FireButtonReleased();
//	}
}


simulated function TurretRotate(float DeltaTime, bool bCounterClockwise)
{
	local float YawOffset;
	local rotator TurretRot;

	// Rotate CW or CCW...
	YawOffset = (TurretRotationSpeed * DeltaTime / 360.0) * 65536;

	if (bCounterClockwise)
		TurretYaw = (TurretYaw + int(YawOffset)) & 65535;
	else
		TurretYaw = (TurretYaw - int(YawOffset)) & 65535;

	TurretRot.Pitch = TurretYaw;
	TurretRot.Yaw = 0;
	TurretRot.Roll = 0;

	SetBoneRotation(TurretBoneName, TurretRot, 0, 1.0);
}

simulated function MainGunRotate(float DeltaTime, bool bUp)
{
	local float MaxPitchUp, MaxPitchDown;
	local float PitchOffset;
	local rotator MainGunRot;

	MaxPitchUp = (MainGunUpwardFireArc / 360.0) * 65536;
	MaxPitchDown = (MainGunDownwardFireArc / 360.0) * 65536;
	PitchOffset = (MainGunRotationSpeed * DeltaTime / 360.0) * 65536;

	if (bUp)
		MainGunPitch = MainGunPitch + int(PitchOffset);
	else
		MainGunPitch = MainGunPitch - int(PitchOffset);

	MainGunPitch = Clamp(MainGunPitch, -MaxPitchDown, MaxPitchUp);

	MainGunRot.Pitch = 0;
	MainGunRot.Yaw = -MainGunPitch;
	MainGunRot.Roll = 0;

	SetBoneRotation(MainGunBoneName, MainGunRot, 0, 1.0);
}

// do stuff necessary to allow player to mount this tank...
function PrepareToMount()
{
	if (Controller == None)  // if no controller...
	{
		// reset the turret and main gun to straight forward...
		TurretYaw = 0;
		SetBoneRotation(TurretBoneName, rot(0,0,0), 0, 1.0);

		MainGunPitch = 0;
		SetBoneRotation(MainGunBoneName, rot(0,0,0), 0, 1.0);
	}

	if (CommanderPawn != None)
		CommanderPawn.PrepareToMount();

	Super.PrepareToMount();
}

function CompleteMount()
{
	if (CommanderPawn != None)
		CommanderPawn.CompleteMount();
}

simulated function PlayMainGunFiringAnim(int TankTurretYaw)
{
	if (WeapUSM10_50calMachineGun.IsInUse())
		return;  // don't play firing animation if player is using the machine gun

	Super.PlayMainGunFiringAnim(TankTurretYaw);
}


defaultproperties
{
	DrawType=DT_Mesh
	Mesh=None  // use DymamicLoadObject instead
	EditorMeshName="k_vehicle_us.m10_tank"
    Physics=PHYS_None

	Health=4
	CollisionHeight=2.0
	CollisionRadius=2.0
	VehicleCollisionHeight=128.0
	VehicleCollisionRadius=310.0
	BaseEyeHeight=180
	EyeHeight=180
	bTurnInPlace=true
	bCanStrafe=true

	MinDamageAmount=300
	HitPointsFront=1
	HitPointsSide=2
	HitPointsRear=3
	HitPointsTurret=2

	FPCamPos=(X=-10,Y=-30,Z=140)
	TPCamLookat=(X=-100,Y=0,Z=100)
	TPCamDistance=1200

	bDrawDriverInTP=true
	bDrawMeshInFP=true

	MaxViewYaw=16000
	MaxViewPitch=16000

	DrivePos=(X=105,Y=-50,Z=85)
	DriveRot=(Pitch=0,Yaw=0,Roll=0)

	ExitPositions(0)=(Y=-415.000000,Z=100.000000)
	ExitPositions(1)=(Y=415.000000,Z=100.000000)

	TurretBoneName="Turret"
	MainGunBoneName="main_gun"
	MainGunMuzzleBoneName="main_gun_muzzle"

	MainGunFireModeClass=class'gbxInventory.FireM10_MainGun'
	MainGunTraceAccuracy=+0.1

	MainGunFlashEmitterClass=class'gbxEffects.MuzzleFlashStuartTankMainGun'
	MainGunSmokeEmitterClass=class'gbxEffects.TankStuartMainGunSmokeAndDust'

	MainGunEmitterOffset=(X=10,Y=0,Z=0)

	//GBX:PAD: This sound file is bad, so until it gets fixed, it is messing up the creating of linear load files.
//	ImpactSound=Sound'explosions.close_artillery_d'
	ExplosionDecal=class'TankProjectileScorch'
	ExploWallOut=1.0

	// sounds
	MainGunFireSoundName="V_TANK_SHERMAN.turret_fire"

	EngineIdleSoundName="V_TANK_STUART.IDLE"
	DrivingSoundName="V_TANK_STUART.DRIVING_LOOP"

	TurretRotatingSoundName="V_TANK_SHERMAN.turret_loop"
	TurretStopSoundName="V_TANK_SHERMAN.turret_stop"

	// tank driving max pitch speed
	MaxPitchSpeed=200.0

	fMainGunReFireDelay=6.0

	TurretRotationSpeed=45.0

	MainGunRotationSpeed=36.0
	MainGunUpwardFireArc=30.0
	MainGunDownwardFireArc=10.0

	// thruster positions left to right, front to back...
	Thrusters(0)=(BoneName="front_left",ThrusterOffset=63.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=0,bChecksForWater=true)
	Thrusters(1)=(BoneName="front_right",ThrusterOffset=63.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=1,bChecksForWater=true)
	Thrusters(2)=(BoneName="track_left_1",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=2)
	Thrusters(3)=(BoneName="track_right_1",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=3)
	Thrusters(4)=(BoneName="track_left_2",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=4)
	Thrusters(5)=(BoneName="track_right_2",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=5)
	Thrusters(6)=(BoneName="track_left_3",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=6)
	Thrusters(7)=(BoneName="track_right_3",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=7)
	Thrusters(8)=(BoneName="track_left_4",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=8)
	Thrusters(9)=(BoneName="track_right_4",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=9)
	Thrusters(10)=(BoneName="track_left_5",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=10)
	Thrusters(11)=(BoneName="track_right_5",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=11)
	Thrusters(12)=(BoneName="track_left_6",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=12)
	Thrusters(13)=(BoneName="track_right_6",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=13)
	Thrusters(14)=(BoneName="rear_left",ThrusterOffset=63.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=14,bChecksForWater=true)
	Thrusters(15)=(BoneName="rear_right",ThrusterOffset=63.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=15,bChecksForWater=true)

	// wheels left then right, front to back...
	TrackWheels(0)=(TrackIndex=0,WheelRadius=39.0,WheelBoneName="front_left",bHasSuspension=false)
	TrackWheels(1)=(TrackIndex=1,WheelRadius=39.0,WheelBoneName="front_right",bHasSuspension=false)
	TrackWheels(2)=(TrackIndex=0,WheelRadius=27.0,WheelBoneName="wheel_left_1",bHasSuspension=true)
	TrackWheels(3)=(TrackIndex=1,WheelRadius=27.0,WheelBoneName="wheel_right_1",bHasSuspension=true)
	TrackWheels(4)=(TrackIndex=0,WheelRadius=27.0,WheelBoneName="wheel_left_2",bHasSuspension=true)
	TrackWheels(5)=(TrackIndex=1,WheelRadius=27.0,WheelBoneName="wheel_right_2",bHasSuspension=true)
	TrackWheels(6)=(TrackIndex=0,WheelRadius=27.0,WheelBoneName="wheel_left_3",bHasSuspension=true)
	TrackWheels(7)=(TrackIndex=1,WheelRadius=27.0,WheelBoneName="wheel_right_3",bHasSuspension=true)
	TrackWheels(8)=(TrackIndex=0,WheelRadius=27.0,WheelBoneName="wheel_left_4",bHasSuspension=true)
	TrackWheels(9)=(TrackIndex=1,WheelRadius=27.0,WheelBoneName="wheel_right_4",bHasSuspension=true)
	TrackWheels(10)=(TrackIndex=0,WheelRadius=27.0,WheelBoneName="wheel_left_5",bHasSuspension=true)
	TrackWheels(11)=(TrackIndex=1,WheelRadius=27.0,WheelBoneName="wheel_right_5",bHasSuspension=true)
	TrackWheels(12)=(TrackIndex=0,WheelRadius=27.0,WheelBoneName="wheel_left_6",bHasSuspension=true)
	TrackWheels(13)=(TrackIndex=1,WheelRadius=27.0,WheelBoneName="wheel_right_6",bHasSuspension=true)
	TrackWheels(14)=(TrackIndex=0,WheelRadius=29.0,WheelBoneName="rear_left",bHasSuspension=false)
	TrackWheels(15)=(TrackIndex=1,WheelRadius=29.0,WheelBoneName="rear_right",bHasSuspension=false)

	HoverSoftness=0.05
	HoverPenScale=1.5
	HoverCheckDist=65

	UprightStiffness=500
	UprightDamping=300

	MaxThrust=56.64		// max speed in decimeters per second (0.1 * centimeters per second)

//	MaxSteerTorque=100.0
	MaxSteerTorque=200.0
	ForwardDampFactor=0.1
	LateralDampFactor=10.0
	ParkingDampFactor=0.8
//	SteerDampFactor=100.0
	SteerDampFactor=300.0
	PitchTorqueFactor=0.0
	PitchDampFactor=0.0
	BankTorqueFactor=0.0
	BankDampFactor=0.0
	TurnDampFactor=0.0
	DecelerateDampFactor=0.7
	SteerDecayDampFactor=400.0

	InvertSteeringThrottleThreshold=-0.1
	VehicleMass=12.0

	TrackVelocityScale=-153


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

	PawnTeam=TEAM_US
	TrackDustEmitterClass=class'TankStuartTrackDust'

	// Nine-point blending animations.
	ForwardDownAnim="forward_down"
	ForwardLevelAnim="forward_level"
	ForwardUpAnim="forward_up"
	LeftDownAnim="left_down"
	LeftLevelAnim="left_level"
	LeftUpAnim="left_up"
	RightDownAnim="right_down"
	RightLevelAnim="right_level"
	RightUpAnim="right_up"

	NinePointBlendBone="50cal_horizontal"
	Weap50calOffset=(X=20,Y=0,Z=52)

	bHasCreatedTriggers=false
	MachineGunRearTriggerOffset=(X=-280,Y=0,Z=-50)
	MachineGunRearTriggerRadius=120;
	MachineGunTurretTriggerOffset=(X=-160,Y=0,Z=100)
	MachineGunTurretTriggerRadius=100;

	bSpawnCommander=true
	TankCommanderPawnOffset=(X=14,Y=-33,Z=10)
	TankCommanderPawnRotation=(Pitch=49152,Yaw=0,Roll=49152)  // pitch changes yaw of mesh
	TankCommanderPawnHitCylinderOffset=(X=0,Y=-100,Z=0)  // Pawn + 60
	TankCommanderPawnHitCylinderRotation=(Pitch=0,Yaw=0,Roll=0)

	TankLoaderPawnOffset=(X=0,Y=-40,Z=0)
	TankLoaderPawnRotation=(Pitch=49152,Yaw=0,Roll=49152)

	TankGunnerPawnOffset=(X=22,Y=-3,Z=30)
	TankGunnerPawnRotation=(Pitch=0,Yaw=49152,Roll=0)

	// animations...
	MainFireFrontHatchOpen="fire_forward"
	MainFireFrontHatchClosed="fire_forward"
	MainFireLeftHatchOpen="fire_left"
	MainFireLeftHatchClosed="fire_left"
	MainFireRightHatchOpen="fire_right"
	MainFireRightHatchClosed="fire_right"
	MainFireRearHatchOpen="fire_back"
	MainFireRearHatchClosed="fire_back"

	TankHatchOpenIdleAnim="idle"
	TankHatchClosedIdleAnim="idle"

	CommanderAnimPkg="a_hold_misc.m10"
	ExtendedAttachmentMeshName="k_vehicle_us.m10_tank"

	CommanderStandingIdleAnims(0)="m10_commander_standing_idle_1"
	CommanderStandingIdleAnims(1)="m10_commander_standing_idle_2"
	CommanderStandingIdleAnims(2)="m10_commander_looking_thru_binocs"

	CommanderSittingIdleAnims(0)="m10_commander_sitting_idle_1"
	CommanderSittingIdleAnims(1)="m10_commander_sitting_idle_2"

	CommanderHitPulledInAnim="m10_commander_death_standing"
	CommanderStandingToSittingAnim="m10_commander_duck_to_sitting"
	CommanderSittingToStandingAnim="m10_commander_sitting_to_standing"
	CommanderMoveOutAnim="m10_commander_gesture_forward"
	CommanderTankBlownupAnim="m10_commander_death"

	LoaderUSCharType=USCharTankCommanderB
	LoaderAnimPkg="a_hold_misc.m10"
	LoaderIdleAnims(0)="m10_loader_idle_1"
	LoaderIdleAnims(1)="m10_loader_idle_2"
	LoaderFireAnim="m10_loader_react_to_fire"
	LoaderReloadAnim="m10_loader_reload"
	LoaderDeathAnim="m10_loader_death"

	GunnerUSCharType=USCharTankCommanderB
	GunnerAnimPkg="a_hold_misc.m10"
	GunnerIdleAnim="m10_gunner_idle"

	CornerPointOffset(0)=(X=340,Y=115,Z=-50)	// front
	CornerPointOffset(1)=(X=340,Y=-115,Z=-50)	// front
	CornerPointOffset(2)=(X=275,Y=-205,Z=-50)	// left
	CornerPointOffset(3)=(X=-250,Y=-205,Z=-50)	// left
	CornerPointOffset(4)=(X=-325,Y=-115,Z=-50)	// rear
	CornerPointOffset(5)=(X=-325,Y=115,Z=-50)	// rear
	CornerPointOffset(6)=(X=-250,Y=205,Z=-50)	// right
	CornerPointOffset(7)=(X=275,Y=205,Z=-50)	// right

	CornerPointYawRotation(0)=0			// front - out away from the tank
	CornerPointYawRotation(1)=0			// front
	CornerPointYawRotation(2)=-16384	// left
	CornerPointYawRotation(3)=-16384	// left
	CornerPointYawRotation(4)=32768		// rear
	CornerPointYawRotation(5)=32768		// rear
	CornerPointYawRotation(6)=16384		// right
	CornerPointYawRotation(7)=16384		// right

	CornerPointIsLeftCorner(0)=1;	// front
	CornerPointIsLeftCorner(1)=0;	// front
	CornerPointIsLeftCorner(2)=1;	// left
	CornerPointIsLeftCorner(3)=0;	// left
	CornerPointIsLeftCorner(4)=1;	// rear
	CornerPointIsLeftCorner(5)=0;	// rear
	CornerPointIsLeftCorner(6)=1;	// right
	CornerPointIsLeftCorner(7)=0;	// right

	CornerPointIsStandingCorner(0)=0;	// front
	CornerPointIsStandingCorner(1)=0;	// front
	CornerPointIsStandingCorner(2)=0;	// left
	CornerPointIsStandingCorner(3)=1;	// left
	CornerPointIsStandingCorner(4)=1;	// rear
	CornerPointIsStandingCorner(5)=1;	// rear
	CornerPointIsStandingCorner(6)=1;	// right
	CornerPointIsStandingCorner(7)=0;	// right

	VehicleShadowDrawScale = 5

	SmokeEmitterOffset=(X=-160.0,Y=0.0,Z=0.0)
	TankDeathEmitterOffset=(X=0.0,Y=0.0,Z=64.0)
	BlowedUpEmitterOffset=(X=0.0,Y=0.0,Z=64.0)

	bFriendlyFireListen=true
	ScriptedViewBoneName="Base"
	ScriptedViewOffset=(X=0,Y=0,Z=230.0f)

	CharacterSetupClass=class'CharacterSetupUSA'
	m_eCharacterType=USCharTankCommanderC
}
