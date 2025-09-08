class TankStuart extends Tank;


var()	int		TurretYaw;
var()	int		PreviousTurretYaw;
var()	int		OldTurretYaw;  // to decide if turret rotating sounds need to be played
var()	int		MainGunPitch;
var()	rotator	BowGunRotation;

var()	name	TurretBoneName;
var()	name	MainGunBoneName;
var()	name	MainGunMuzzleBoneName;
var()	name	CoaxGunBoneName;
var()	name	CoaxGunMuzzleBoneName;
var()	name	BowGunBoneName;
var()	name	BowGunMuzzleBoneName;

var float 		MainGunTraceAccuracy;
var class<Projector> ExplosionDecal;
var float		ExploWallOut;	// distance to move explosions out from wall

var class<InstantFire> MainGunFireModeClass;
var InstantFire		MainGunFireMode;
var Ammunition 		MainGunAmmo;
var class<Emitter>	MainGunFlashEmitterClass;
var class<Emitter>	MainGunSmokeEmitterClass;
var() vector		MainGunEmitterOffset;

var class<InstantFire> CoaxGunFireModeClass;
var InstantFire		CoaxGunFireMode;
var Ammunition 		CoaxGunAmmo;
var float 			CoaxGunTraceAccuracy;
var transient gbxBulletTracer	CoaxGunTracerEmitter;
var() int			CoaxGunTracerFrequency;
var int				CoaxGunTracerCount;
var() vector		CoaxGunEmitterOffset;

var class<InstantFire> BowGunFireModeClass;
var InstantFire		BowGunFireMode;
var Ammunition 		BowGunAmmo;
var float 			BowGunTraceAccuracy;
var transient gbxBulletTracer	BowGunTracerEmitter;
var() int			BowGunTracerFrequency;
var int				BowGunTracerCount;
var() vector		BowGunEmitterOffset;

var		float	fMainGunReFireTime;
var()	float	fMainGunReFireDelay;
var		float	fCoaxGunReFireTime;
var()	float	fCoaxGunReFireDelay;
var		float	fBowGunReFireTime;
var()	float	fBowGunReFireDelay;

var()	float	TurretRotationSpeed;	// degrees per second
var()	float	MainGunRotationSpeed;	// degrees per second
var()	float	MainGunUpwardFireArc;	// in degrees
var()	float	MainGunDownwardFireArc;	// in degrees
var()	float	BowGunRotationSpeed;	// degrees per second
var()	float	BowGunRotateMax;		// in degrees (min/max bow machine gun rotation in all directions)

var Cue		MainGunFireSound;
var string	MainGunFireSoundName;
var Cue		CoaxGunFireLoopSound;
var string	CoaxGunFireLoopSoundName;
var int		CoaxGunSoundHandle;
var Cue		CoaxGunFireOnceSound;
var string	CoaxGunFireOnceSoundName;
var Cue		BowGunFireLoopSound;
var string	BowGunFireLoopSoundName;
var int		BowGunSoundHandle;
var Cue		BowGunFireOnceSound;
var string	BowGunFireOnceSoundName;

var Cue		TurretRotatingSound;  // turret rotating sound is looped
var string	TurretRotatingSoundName;
var int		TurretRotatingSoundHandle;
var Cue		TurretStopSound;
var string	TurretStopSoundName;
var float	TurretStartTime;
var float	TurretStopTime;

// player usable 30 cal. machine gun...
var WeapUSStuart30cal WeapUSStuart30calMachineGun;
var vector Weap30calOffset;
var AttachedPart ExtendedAttachment_30cal;
var string ExtendedAttachmentMeshName;

var bool 	bHasCreatedTriggers;
var gbxContextUseTrigger MachineGunRearTrigger;	// Trigger to allow the player to mount the machine gun.
var vector	MachineGunRearTriggerOffset;
var float	MachineGunRearTriggerRadius;
var gbxContextUseTrigger MachineGunTurretTrigger;	// Trigger to allow the player to mount the machine gun.
var vector	MachineGunTurretTriggerOffset;
var float	MachineGunTurretTriggerRadius;

var int		AimErrorAICoax, AimErrorAIBow;

simulated function PreBeginPlay()
{
	Mesh = Mesh( DynamicLoadObject( "k_vehicle_us.us_tank_stuart", class'Mesh' ) );

	super.PreBeginPlay();
}

simulated function SetupTracks()
{
	Skins.Length = 4;
	Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_stuart_f_gbx", class'GbxShaderMaterial' ) );
	Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_stuart_alpha_f_gbx", class'GbxShaderMaterial' ) );
	Skins[2] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_stuart_t_left_f", class'GbxShaderMaterial' ) );
	Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_stuart_t_right_f", class'GbxShaderMaterial' ) );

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

	CoaxGunFireMode = Spawn(CoaxGunFireModeClass, self);
	if (CoaxGunFireMode == None)
		Log(name $ ".PostNetBeginPlay() - Couldn't spawn CoaxGunFireMode!!!");
	else
	{
		CoaxGunAmmo = Spawn(CoaxGunFireMode.AmmoClass, CoaxGunFireMode);
		CoaxGunTracerEmitter = Spawn(gbxAmmo(CoaxGunAmmo).Default.BulletTracerClass, self);
	}

	BowGunFireMode = Spawn(BowGunFireModeClass, self);
	if (BowGunFireMode == None)
		Log(name $ ".PostNetBeginPlay() - Couldn't spawn BowGunFireMode!!!");
	else
	{
		BowGunAmmo = Spawn(BowGunFireMode.AmmoClass, BowGunFireMode);
		BowGunTracerEmitter = Spawn(gbxAmmo(BowGunAmmo).Default.BulletTracerClass, self);
	}

	ExtendedAttachment_30cal = Spawn( class'AttachedPart', self );
	ExtendedAttachment( ExtendedAttachment_30cal, '30cal', '30cal' );

    GetAxes(Rotation,RotX,RotY,RotZ);

	BoneLoc = GetBoneCoords('30cal').origin;
	WeapUSStuart30calMachineGun = spawn(class'WeapUSStuart30cal', self,, BoneLoc + Weap30calOffset.X * RotX + Weap30calOffset.Y * RotY + Weap30calOffset.Z * RotZ);
	WeapUSStuart30calMachineGun.SetBase(self);
	WeapUSStuart30calMachineGun.Tag = WeapUSStuart30calMachineGun.name;
	WeapUSStuart30calMachineGun.bHidden = true;

	WeapUSStuart30calMachineGun.SetMount(self);
	WeapUSStuart30calMachineGun.SetExtendedAttachment(ExtendedAttachment_30cal);
	WeapUSStuart30calMachineGun.SetAnims(ForwardLevelAnim, TankHatchClosedIdleAnim);

	SpawnMuzzleFlashEmitters();

	CreateSounds();

	CoaxGunTracerCount = 0;
	BowGunTracerCount = 0;
}

simulated function CreateSounds()
{
	if ( MainGunFireSoundName != "" )
		MainGunFireSound = LoadSound( MainGunFireSoundName );
	if ( CoaxGunFireLoopSoundName != "" )
		CoaxGunFireLoopSound = LoadSound( CoaxGunFireLoopSoundName );
	if ( CoaxGunFireOnceSoundName != "" )
		CoaxGunFireOnceSound = LoadSound( CoaxGunFireOnceSoundName );
	if ( BowGunFireLoopSoundName != "" )
		BowGunFireLoopSound = LoadSound( BowGunFireLoopSoundName );
	if ( BowGunFireOnceSoundName != "" )
		BowGunFireOnceSound = LoadSound( BowGunFireOnceSoundName );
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
	MachineGunRearTrigger.Event = WeapUSStuart30calMachineGun.Tag;
	MachineGunRearTrigger.bHidden = true;
	if (bDisablePlayerUseableTriggers)
		MachineGunRearTrigger.bDisabled = true;

	Offset = MachineGunTurretTriggerOffset.X * RotX + MachineGunTurretTriggerOffset.Y * RotY + MachineGunTurretTriggerOffset.Z * RotZ;
	MachineGunTurretTrigger = spawn(class'gbxContextUseTrigger', self,, Location + Offset);
	MachineGunTurretTrigger.SetBase(self);
	MachineGunTurretTrigger.SetCollisionSize(MachineGunTurretTriggerRadius, 50);
	MachineGunTurretTrigger.SetCollision(true, false, false);
	MachineGunTurretTrigger.m_eUseType=UseTankMachineGun;
	MachineGunTurretTrigger.Event = WeapUSStuart30calMachineGun.Tag;
	MachineGunTurretTrigger.bHidden = true;
	if (bDisablePlayerUseableTriggers)
		MachineGunTurretTrigger.bDisabled = true;

	WeapUSStuart30calMachineGun.SetTriggers(MachineGunRearTrigger, MachineGunTurretTrigger);
}

function MatchStarting()
{
	local MeshAnimation	aMeshAnim;

	Super.MatchStarting();

	ExtendedAttachment( ExtendedAttachment_30cal, '30cal', '30cal' );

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
	Log( name $ ".(TankStuart).Destroyed()", 'Tank' );

	if (MainGunFireMode != None)
		MainGunFireMode.Destroy();

	if (MainGunAmmo != None)
		MainGunAmmo.Destroy();
	if (CoaxGunFireMode != None)
		CoaxGunFireMode.Destroy();
	if (CoaxGunAmmo != None)
		CoaxGunAmmo.Destroy();
	if (CoaxGunTracerEmitter != None)
		CoaxGunTracerEmitter.Destroy();

	if (BowGunFireMode != None)
		BowGunFireMode.Destroy();
	if (BowGunAmmo != None)
		BowGunAmmo.Destroy();
	if (BowGunTracerEmitter != None)
		BowGunTracerEmitter.Destroy();

	if (WeapUSStuart30calMachineGun != None)
		WeapUSStuart30calMachineGun.Destroy();

	if (MachineGunRearTrigger != None)
		MachineGunRearTrigger.Destroy();
	if (MachineGunTurretTrigger != None)
		MachineGunTurretTrigger.Destroy();

	if (ExtendedAttachment_30cal != None)
		ExtendedAttachment_30cal.Destroy();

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

		if (CoaxGunSoundHandle != 0)
		{
			StopSound( CoaxGunSoundHandle, 0.1 );
			CoaxGunSoundHandle = 0;
		}
		if (BowGunSoundHandle != 0)
		{
			StopSound( BowGunSoundHandle, 0.1 );
			BowGunSoundHandle = 0;
		}
		if (TurretRotatingSoundHandle != 0)
		{
			StopSound( TurretRotatingSoundHandle, 0.1 );
			TurretRotatingSoundHandle = 0;
		}

		return;
	}

	if (Rise > 0)
		TurretRotate(DeltaTime, true);  // counter-clockwise
	else if (Rise < 0)
		TurretRotate(DeltaTime, false);  // clockwise

//	if (Rise > 0)
//		MainGunRotate(DeltaTime, true);  // up
//	else if (Rise < 0)
//		MainGunRotate(DeltaTime, false);  // down

//	if (Rise > 0)
//		BowGunPitchChange(DeltaTime, true);  // up
//	else if (Rise < 0)
//		BowGunPitchChange(DeltaTime, false);  // down

//	if (Rise > 0)
//		BowGunYawChange(DeltaTime, true);  // to the left
//	else if (Rise < 0)
//		BowGunYawChange(DeltaTime, false);  // to the right

	if (bWeaponIsAltFiring && (fBowGunReFireTime < Level.Timeseconds))
	{
		FireBowGun();
	}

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

	Super.TakeDamage(Damage, instigatedBy, Hitlocation, Momentum, DamageType, HitBoxName);

	if ((InitialHealth > 0) && (Health <= 0))  // did we just now die?
	{
		// swap the skins out for the damaged versions...
		Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_stuart_dmg_gbx", class'GbxShaderMaterial' ) );
		Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_stuart_dmg_alpha_gbx", class'GbxShaderMaterial' ) );
		Skins[2] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_stuart_dmg_track_left", class'GbxShaderMaterial' ) );
		Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_us.Vehicle.us_stuart_dmg_track_right", class'GbxShaderMaterial' ) );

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

simulated function SpawnMuzzleFlashEmitters()
{
	local Emitter MuzzleFlash;

	MuzzleFlash = CoaxGunFireMode.GetMuzzleFlash();
	if (gbxMuzzleFlash(MuzzleFlash) != None)
		gbxMuzzleFlash(MuzzleFlash).InitializeMuzzleFlash();

	MuzzleFlash = BowGunFireMode.GetMuzzleFlash();
	if (gbxMuzzleFlash(MuzzleFlash) != None)
		gbxMuzzleFlash(MuzzleFlash).InitializeMuzzleFlash();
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
}

simulated function rotator AdjustAimCoaxGun()
{
	local rotator CoaxGunRot;

	CoaxGunRot.Pitch = (Rotation.Pitch + MainGunPitch) & 65535;
	CoaxGunRot.Yaw = (Rotation.Yaw - TurretYaw) & 65535;
	CoaxGunRot.Roll = 0;

	return CoaxGunRot;
}

simulated function FireCoaxGun()
{
	local vector CoaxGunLoc;
	local rotator CoaxGunRot;
	local vector RotX, RotY, RotZ;
	local float YOffset, ZOffset;
	local vector EndTrace, X;
	local int AimError;
	local rotator AdjustedAim;
	local Emitter MuzzleFlash;

	YOffset = 0.0f;
	ZOffset = 0.0f;

	if (CoaxGunFireMode != None)
	{
		fCoaxGunReFireTime = Level.TimeSeconds + fCoaxGunReFireDelay;

		CoaxGunLoc = GetTagCoords( CoaxGunMuzzleBoneName ).origin;

		CoaxGunRot.Pitch = Rotation.Pitch + MainGunPitch;
		CoaxGunRot.Yaw = Rotation.Yaw - TurretYaw;
		CoaxGunRot.Roll = 0;

	    GetAxes(CoaxGunRot,RotX,RotY,RotZ);

		CoaxGunLoc = CoaxGunLoc + CoaxGunEmitterOffset.X * RotX + CoaxGunEmitterOffset.Y * RotY + CoaxGunEmitterOffset.Z * RotZ;

		Owner.MakeNoise(1.0);

		//AimError = CoaxGunFireMode.AimErrorAI;
		AimError = AimErrorAICoax;

		AdjustedAim = AdjustAimCoaxGun();
		EndTrace = CoaxGunLoc + (YOffset + CoaxGunTraceAccuracy * (FRand() - 0.5 ) ) * RotY * 1000
			+ (ZOffset + CoaxGunTraceAccuracy * (FRand() - 0.5 )) * RotZ * 1000;
		X = vector(AdjustedAim);
		EndTrace += (10000 * X);

		AdjustedAim = rotator(EndTrace - CoaxGunLoc);

		CoaxGunFireMode.DoTrace(CoaxGunLoc, AdjustedAim);

		CoaxGunTracerCount++;

		if ( CoaxGunTracerCount >= CoaxGunTracerFrequency )
		{
			CoaxGunTracerCount = 0;

			// Emit a tracer
			// GBX:PAD: Added this because it is now transient, so it won't be recreated in PostNetBeginPlay, so doing
			// this guarantees it will be created if not there.
			if ( CoaxGunTracerEmitter == None )
			{
				CoaxGunTracerEmitter = Spawn(gbxAmmo(CoaxGunAmmo).Default.BulletTracerClass, self);
			}
			if( (CoaxGunTracerEmitter != None) )
				CoaxGunTracerEmitter.TriggerEmitters( CoaxGunLoc, AdjustedAim );
		}

		MuzzleFlash = CoaxGunFireMode.GetMuzzleFlash();

		MuzzleFlash.SetLocation(CoaxGunLoc);
		MuzzleFlash.SetRotation(CoaxGunRot);

		if ( MuzzleFlash.IsA( 'gbxMuzzleFlash' ) )
			gbxMuzzleFlash(MuzzleFlash).ShowMuzzleFlash();
	}
}

simulated function rotator AdjustAimBowGun()
{
	return Rotation - BowGunRotation;
}

simulated function FireBowGun()
{
	local vector BowGunLoc;
	local rotator BowGunRot;
	local vector RotX, RotY, RotZ;
	local float YOffset, ZOffset;
	local vector EndTrace, X;
	local int AimError;
	local rotator AdjustedAim;
	local Emitter MuzzleFlash;

	YOffset = 0.0f;
	ZOffset = 0.0f;

	if (BowGunFireMode != None)
	{
		fBowGunReFireTime = Level.TimeSeconds + fBowGunReFireDelay;

		BowGunLoc = GetTagCoords( BowGunMuzzleBoneName ).origin;

		BowGunRot = Rotation - BowGunRotation;

	    GetAxes(BowGunRot,RotX,RotY,RotZ);

		BowGunLoc = BowGunLoc + BowGunEmitterOffset.X * RotX + BowGunEmitterOffset.Y * RotY + BowGunEmitterOffset.Z * RotZ;

		Owner.MakeNoise(1.0);

		//AimError = BowGunFireMode.AimErrorAI;
		AimError = AimErrorAIBow;

		AdjustedAim = AdjustAimBowGun();
		EndTrace = BowGunLoc + (YOffset + BowGunTraceAccuracy * (FRand() - 0.5 ) ) * RotY * 1000
			+ (ZOffset + BowGunTraceAccuracy * (FRand() - 0.5 )) * RotZ * 1000;
		X = vector(AdjustedAim);
		EndTrace += (10000 * X);

		AdjustedAim = rotator(EndTrace - BowGunLoc);

		BowGunFireMode.DoTrace(BowGunLoc, AdjustedAim);

		BowGunTracerCount++;

		if ( BowGunTracerCount >= BowGunTracerFrequency )
		{
			BowGunTracerCount = 0;

			// Emit a tracer
			// GBX:PAD: Added this because it is now transient, so it won't be recreated in PostNetBeginPlay, so doing
			// this guarantees it will be created if not there.
			if ( BowGunTracerEmitter == None )
			{
				BowGunTracerEmitter = Spawn(gbxAmmo(BowGunAmmo).Default.BulletTracerClass, self);
			}
			if( (BowGunTracerEmitter != None) )
				BowGunTracerEmitter.TriggerEmitters( BowGunLoc, AdjustedAim );
		}

		MuzzleFlash = BowGunFireMode.GetMuzzleFlash();

		MuzzleFlash.SetLocation(BowGunLoc);
		MuzzleFlash.SetRotation(BowGunRot);

		if ( MuzzleFlash.IsA( 'gbxMuzzleFlash' ) )
			gbxMuzzleFlash(MuzzleFlash).ShowMuzzleFlash();
	}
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
	local Emitter MuzzleFlash;

	super.VehicleFire( bWasAltFire );

	if (!bWasAltFire)  // fire the main gun
	{
		if (fMainGunReFireTime < Level.TimeSeconds)
		{
			fMainGunReFireTime = Level.TimeSeconds + fMainGunReFireDelay;

			FireMainGun();
		}
	}

	if (bWasAltFire)  // fire the machine gun
	{
		BowGunSoundHandle = PlaySoundCue( BowGunFireLoopSound, SLOT_NONE, TransientSoundVolume,,,,false);

		MuzzleFlash = BowGunFireMode.GetMuzzleFlash();

		if ( MuzzleFlash.IsA( 'gbxMuzzleFlash' ) )
			gbxMuzzleFlash(MuzzleFlash).FireButtonPressed();

		FireBowGun();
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
	local Emitter MuzzleFlash;

	super.VehicleCeaseFire( bWasAltFire );

	if (bWasAltFire)  // stop the machine gun
	{
		StopSound( BowGunSoundHandle );
		PlaySoundCue( BowGunFireOnceSound, SLOT_NONE, TransientSoundVolume,,,,false);

		MuzzleFlash = BowGunFireMode.GetMuzzleFlash();

		if ( MuzzleFlash.IsA( 'gbxMuzzleFlash' ) )
			gbxMuzzleFlash(MuzzleFlash).FireButtonReleased();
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

	TurretRot.Pitch = 0;
	TurretRot.Yaw = TurretYaw;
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
	MainGunRot.Yaw = 0;
	MainGunRot.Roll = MainGunPitch;

	SetBoneRotation(MainGunBoneName, MainGunRot, 0, 1.0);
}

simulated function BowGunPitchChange(float DeltaTime, bool bUp)
{
	local float MaxPitch, MinPitch;
	local float PitchOffset;
	local rotator BowGunRot;

	MaxPitch = (BowGunRotateMax / 360.0) * 65536;
	MinPitch = (-BowGunRotateMax / 360.0) * 65536;
	PitchOffset = (BowGunRotationSpeed * DeltaTime / 360.0) * 65536;

	if (bUp)
		BowGunRotation.Pitch = BowGunRotation.Pitch - PitchOffset;
	else
		BowGunRotation.Pitch = BowGunRotation.Pitch + PitchOffset;

	BowGunRotation.Pitch = Clamp(BowGunRotation.Pitch, MinPitch, MaxPitch);

	BowGunRot.Pitch = BowGunRotation.Yaw;
	BowGunRot.Yaw = BowGunRotation.Pitch;
	BowGunRot.Roll = 0;

	SetBoneRotation(BowGunBoneName, BowGunRot, 0, 1.0);
}

simulated function BowGunYawChange(float DeltaTime, bool bLeft)
{
	local float MaxYaw, MinYaw;
	local float YawOffset;
	local rotator BowGunRot;

	MaxYaw = (BowGunRotateMax / 360.0) * 65536;
	MinYaw = (-BowGunRotateMax / 360.0) * 65536;
	YawOffset = (BowGunRotationSpeed * DeltaTime / 360.0) * 65536;

	if (bLeft)
		BowGunRotation.Yaw = BowGunRotation.Yaw + YawOffset;
	else
		BowGunRotation.Yaw = BowGunRotation.Yaw - YawOffset;

	BowGunRotation.Yaw = Clamp(BowGunRotation.Yaw, MinYaw, MaxYaw);

	BowGunRot.Pitch = BowGunRotation.Yaw;
	BowGunRot.Yaw = BowGunRotation.Pitch;
	BowGunRot.Roll = 0;

	SetBoneRotation(BowGunBoneName, BowGunRot, 0, 1.0);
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
	if (WeapUSStuart30calMachineGun.IsInUse())
		return;  // don't play firing animation if player is using the machine gun

	Super.PlayMainGunFiringAnim(TankTurretYaw);
}


defaultproperties
{
	DrawType=DT_Mesh
	Mesh=None  // use DymamicLoadObject instead
	EditorMeshName="k_vehicle_us.us_tank_stuart"
    Physics=PHYS_None

	Health=4
	CollisionHeight=2.0
	CollisionRadius=2.0
	VehicleCollisionHeight=128.0
	VehicleCollisionRadius=210.0
	BaseEyeHeight=140
	EyeHeight=140
	bTurnInPlace=true
	bCanStrafe=true

	MinDamageAmount=300
	HitPointsFront=2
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
	CoaxGunBoneName="coax_base"
	CoaxGunMuzzleBoneName="coax_mg_muzzle"
	BowGunBoneName="bow_mg"
	BowGunMuzzleBoneName="bow_mg_muzzle"

	MainGunFireModeClass=class'gbxInventory.FireStuartMainGun'
	MainGunTraceAccuracy=+0.1
	CoaxGunFireModeClass=class'gbxInventory.FireStuartCoaxGun'
	CoaxGunTraceAccuracy=+0.4
	CoaxGunTracerFrequency=3
	BowGunFireModeClass=class'gbxInventory.FireStuartBowGun'
	BowGunTraceAccuracy=+0.4
	BowGunTracerFrequency=3

	MainGunFlashEmitterClass=class'gbxEffects.MuzzleFlashStuartTankMainGun'
	MainGunSmokeEmitterClass=class'gbxEffects.TankStuartMainGunSmokeAndDust'

	MainGunEmitterOffset=(X=10,Y=0,Z=0)
	CoaxGunEmitterOffset=(X=7,Y=0,Z=0)
	BowGunEmitterOffset=(X=9,Y=0,Z=0)

	//GBX:PAD: This sound file is bad, so until it gets fixed, it is messing up the creating of linear load files.
//	ImpactSound=Sound'explosions.close_artillery_d'
	ExplosionDecal=class'TankProjectileScorch'
	ExploWallOut=1.0

	// sounds
	MainGunFireSoundName="V_TANK_SHERMAN.turret_fire"
	BowGunFireLoopSoundName="V_TANK_SHERMAN.MACHINEGUN_LOOP_A"
	BowGunFireOnceSoundName="V_TANK_SHERMAN.MACHINEGUN_SHOT_A"
	CoaxGunFireLoopSoundName="V_TANK_SHERMAN.MACHINEGUN_LOOP_B"
	CoaxGunFireOnceSoundName="V_TANK_SHERMAN.MACHINEGUN_SHOT_B"

	EngineIdleSoundName="V_TANK_STUART.IDLE"
	DrivingSoundName="V_TANK_STUART.DRIVING_LOOP"

	TurretRotatingSoundName="V_TANK_SHERMAN.turret_loop"
	TurretStopSoundName="V_TANK_SHERMAN.turret_stop"

	// tank driving max pitch speed
	MaxPitchSpeed=200.0

	fMainGunReFireDelay=6.0
	fCoaxGunReFireDelay=0.07
	fBowGunReFireDelay=0.07

	TurretRotationSpeed=45.0

	MainGunRotationSpeed=36.0
	MainGunUpwardFireArc=20.0
	MainGunDownwardFireArc=12.0

	BowGunRotationSpeed=90.0
	BowGunRotateMax=15.0

	// thruster positions left to right, front to back...
	Thrusters(0)=(BoneName="spokewheel_left",ThrusterOffset=60.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=0,bChecksForWater=true)
	Thrusters(1)=(BoneName="spokewheel_right",ThrusterOffset=60.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=1,bChecksForWater=true)
	Thrusters(2)=(BoneName="track_left_1",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=2)
	Thrusters(3)=(BoneName="track_right_1",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=3)
	Thrusters(4)=(BoneName="track_left_2",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=4)
	Thrusters(5)=(BoneName="track_right_2",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=5)
	Thrusters(6)=(BoneName="track_left_3",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=6)
	Thrusters(7)=(BoneName="track_right_3",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=7)
	Thrusters(8)=(BoneName="track_left_4",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=8)
	Thrusters(9)=(BoneName="track_right_4",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=9)
	Thrusters(10)=(BoneName="track_left_5",ThrusterOffset=60.0,bHasSuspension=true,SuspensionTravel=10.0,SuspensionTravelRate=75.0,NumWheels=1,WheelIndexes[0]=10,bChecksForWater=true)
	Thrusters(11)=(BoneName="track_right_5",ThrusterOffset=60.0,bHasSuspension=true,SuspensionTravel=10.0,SuspensionTravelRate=75.0,NumWheels=1,WheelIndexes[0]=11,bChecksForWater=true)

	// wheels left then right, front to back...
	TrackWheels(0)=(TrackIndex=0,WheelRadius=38.0,WheelBoneName="spokewheel_left",bHasSuspension=false)
	TrackWheels(1)=(TrackIndex=1,WheelRadius=38.0,WheelBoneName="spokewheel_right",bHasSuspension=false)
	TrackWheels(2)=(TrackIndex=0,WheelRadius=35.0,WheelBoneName="wheel_left_1",bHasSuspension=true)
	TrackWheels(3)=(TrackIndex=1,WheelRadius=35.0,WheelBoneName="wheel_right_1",bHasSuspension=true)
	TrackWheels(4)=(TrackIndex=0,WheelRadius=35.0,WheelBoneName="wheel_left_2",bHasSuspension=true)
	TrackWheels(5)=(TrackIndex=1,WheelRadius=35.0,WheelBoneName="wheel_right_2",bHasSuspension=true)
	TrackWheels(6)=(TrackIndex=0,WheelRadius=35.0,WheelBoneName="wheel_left_3",bHasSuspension=true)
	TrackWheels(7)=(TrackIndex=1,WheelRadius=35.0,WheelBoneName="wheel_right_3",bHasSuspension=true)
	TrackWheels(8)=(TrackIndex=0,WheelRadius=35.0,WheelBoneName="wheel_left_4",bHasSuspension=true)
	TrackWheels(9)=(TrackIndex=1,WheelRadius=35.0,WheelBoneName="wheel_right_4",bHasSuspension=true)
	TrackWheels(10)=(TrackIndex=0,WheelRadius=53.0,WheelBoneName="wheel_left_5",bHasSuspension=true)
	TrackWheels(11)=(TrackIndex=1,WheelRadius=53.0,WheelBoneName="wheel_right_5",bHasSuspension=true)

	HoverSoftness=0.05
	HoverPenScale=1.5
	HoverCheckDist=65

	UprightStiffness=500
	UprightDamping=300

	MaxThrust=96.66		// max speed in decimeters per second (0.1 * centimeters per second)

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
	ForwardDownAnim="30_forward_down"
	ForwardLevelAnim="30_forward_level"
	ForwardUpAnim="30_forward_up"
	LeftDownAnim="30_left_down"
	LeftLevelAnim="30_left_level"
	LeftUpAnim="30_left_up"
	RightDownAnim="30_right_down"
	RightLevelAnim="30_right_level"
	RightUpAnim="30_right_up"

	NinePointBlendBone="30cal_lateral"
	Weap30calOffset=(X=60,Y=0,Z=10)

	bHasCreatedTriggers=false
	MachineGunRearTriggerOffset=(X=-200,Y=0,Z=-50)
	MachineGunRearTriggerRadius=80;
	MachineGunTurretTriggerOffset=(X=0,Y=0,Z=100)
	MachineGunTurretTriggerRadius=100;

	bSpawnCommander=true
	TankCommanderPawnOffset=(X=-4,Y=-2,Z=37)
	TankCommanderPawnRotation=(Pitch=0,Yaw=32768,Roll=0)
	TankCommanderPawnHitCylinderOffset=(X=-4,Y=-2,Z=96)
	TankCommanderPawnHitCylinderRotation=(Pitch=0,Yaw=0,Roll=0)

	// animations...
	MainFireFrontHatchOpen="fire_front_open_hatch"
	MainFireFrontHatchClosed="fire_front_closed_hatch"
	MainFireLeftHatchOpen="fire_left_open_hatch"
	MainFireLeftHatchClosed="fire_left_closed_hatch"
	MainFireRightHatchOpen="fire_right_open_hatch"
	MainFireRightHatchClosed="fire_right_closed_hatch"
	MainFireRearHatchOpen="fire_back_open_hatch"
	MainFireRearHatchClosed="fire_back_closed_hatch"

	TankHatchOpenIdleAnim="hatch_open_idle"
	TankHatchClosedIdleAnim="hatch_closed_idle"

	CommanderAnimPkg="a_hold_misc.stuart"
	ExtendedAttachmentMeshName="k_vehicle_us.us_tank_stuart"

	CommanderIdleAnims(0)="stuart_commander_idle_1"
	CommanderIdleAnims(1)="stuart_commander_idle_2"
	CommanderIdleAnims(2)="stuart_commander_idle_3"
	CommanderIdleAnims(3)="stuart_looking_thru_binocs"

	CommanderHitPulledInAnim="stuart_commander_hit_pulled_in"
	CommanderFlinchCloseAnim="stuart_flinch_close_hatch"
	CommanderOpenHatchAnim="stuart_open_hatch"
	CommanderCloseHatchAnim="stuart_close_hatch"
	CommanderMoveOutAnim="stuart_gesture_forward"
	CommanderTankBlownupAnim="stuart_expires"

	TankCommanderHitAnim="stuart_commander_hit_pulled_in"
	TankCommanderFlinchAnim="stuart_flinch"
	TankCommanderOpenHatchAnim="stuart_open_hatch"
	TankCommanderCloseHatchAnim="stuart_close_hatch"
	TankCommanderTankBlownupAnim="stuart_expires"

	AimErrorAICoax=50
	AimErrorAIBow=50

	CornerPointOffset(0)=(X=280,Y=70,Z=-50)		// front
	CornerPointOffset(1)=(X=280,Y=-70,Z=-50)	// front
	CornerPointOffset(2)=(X=165,Y=-185,Z=-50)	// left
	CornerPointOffset(3)=(X=-150,Y=-185,Z=-50)	// left
	CornerPointOffset(4)=(X=-260,Y=-70,Z=-50)	// rear
	CornerPointOffset(5)=(X=-260,Y=70,Z=-50)	// rear
	CornerPointOffset(6)=(X=-150,Y=185,Z=-50)	// right
	CornerPointOffset(7)=(X=165,Y=185,Z=-50)	// right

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
	ScriptedViewBoneName="chassis"
	ScriptedViewOffset=(X=0,Y=0,Z=180.0f)

	CharacterSetupClass=class'CharacterSetupUSA'
	m_eCharacterType=USCharTankCommanderA
}
