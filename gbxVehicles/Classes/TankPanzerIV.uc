class TankPanzerIV extends Tank;


var()	int		TurretYaw;
var()	int		PreviousTurretYaw;
var()	int		OldTurretYaw;  // to decide if turret rotating sounds need to be played
var()	int		MainGunPitch;
var()	rotator	BowGunRotation;

var()	name	TurretBoneName;
var()	name	MainGunBoneName;
var()	name	MainGunMuzzleBoneName;
var()	name	BowGunBoneName;
var()	name	BowGunMuzzleBoneName;

var bool 	bHasCreatedTriggers;
var TankGrenadeTrigger MyTankGrenadeTrigger;
var vector	TankGrenadeTriggerOffset;
var float	TankGrenadeTriggerRadius;

var float 		MainGunTraceAccuracy;
var class<Projector> ExplosionDecal;
var float		ExploWallOut;	// distance to move explosions out from wall

var class<InstantFire> MainGunFireModeClass;
var InstantFire		MainGunFireMode;
var Ammunition 		MainGunAmmo;
var class<Emitter>	MainGunFlashEmitterClass;
var class<Emitter>	MainGunSmokeEmitterClass;
var() vector		MainGunEmitterOffset;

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
var int		AimErrorAI;

var bool	bWasCommanderAlive;
var bool	bWaitingHatchOpenAnimEnd;


simulated function PreBeginPlay()
{
	Mesh = Mesh( DynamicLoadObject( "k_vehicle_de.de_tank_panzer_IV", class'Mesh' ) );

	super.PreBeginPlay();
}

simulated function SetupTracks()
{
	Skins.Length = 4;
	Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzer_IV_gbx", class'GbxShaderMaterial' ) );
	Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzer_IV_alpha_gbx", class'GbxShaderMaterial' ) );
	Skins[2] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzerIV_track_left", class'GbxShaderMaterial' ) );
	Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzerIV_track_right", class'GbxShaderMaterial' ) );

	LeftTrackTextureIndex = 2;
	RightTrackTextureIndex = 3;

	super.SetupTracks();
}

simulated function BeginPlay()
{
	SetPhysics(PHYS_Karma);
}

simulated simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();

	MainGunFireMode = Spawn(MainGunFireModeClass, self);
	if (MainGunFireMode == None)
		Log(name $ ".PostNetBeginPlay() - Couldn't spawn MainGunFireMode!!!");
	else
	{
		MainGunAmmo = Spawn(MainGunFireMode.AmmoClass, MainGunFireMode);
	}

	BowGunFireMode = Spawn(BowGunFireModeClass, self);
	if (BowGunFireMode == None)
		Log(name $ ".PostNetBeginPlay() - Couldn't spawn BowGunFireMode!!!");
	else
	{
		BowGunAmmo = Spawn(BowGunFireMode.AmmoClass, BowGunFireMode);
		BowGunTracerEmitter = Spawn(gbxAmmo(BowGunAmmo).Default.BulletTracerClass, self);
	}

	SpawnMuzzleFlashEmitters();

	CreateSounds();

	BowGunTracerCount = 0;
	PreviousTurretYaw = TurretYaw;
	TurretStartTime = -1.0f;
	TurretStopTime = -1.0f;

	bWasCommanderAlive = true;
	bWaitingHatchOpenAnimEnd = false;
}

simulated function CreateSounds()
{
	if ( MainGunFireSoundName != "" )
		MainGunFireSound = LoadSound( MainGunFireSoundName );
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

	Offset = TankGrenadeTriggerOffset.X * RotX + TankGrenadeTriggerOffset.Y * RotY + TankGrenadeTriggerOffset.Z * RotZ;
	MyTankGrenadeTrigger = spawn(class'TankGrenadeTrigger', self,, Location + Offset);
	MyTankGrenadeTrigger.SetBase(self);
	MyTankGrenadeTrigger.SetCollisionSize(TankGrenadeTriggerRadius, 50 );
	MyTankGrenadeTrigger.SetCollision(true, false, false);
	MyTankGrenadeTrigger.m_aUseTarget = self;
	MyTankGrenadeTrigger.bHidden = true;

	MyTankGrenadeTrigger.bDisabled = true;
}

function Destroyed()
{
	Log( name $ ".(TankPanzerIV).Destroyed()", 'Tank' );

	if (MainGunFireMode != None)
		MainGunFireMode.Destroy();
	if (MainGunAmmo != None)
		MainGunAmmo.Destroy();

	if (BowGunFireMode != None)
		BowGunFireMode.Destroy();
	if (BowGunAmmo != None)
		BowGunAmmo.Destroy();
	if (BowGunTracerEmitter != None)
		BowGunTracerEmitter.Destroy();

	if (MyTankGrenadeTrigger != None)
		MyTankGrenadeTrigger.Destroy();

	super.Destroyed();
}

simulated event AnimEnd(int Channel)
{
	local rotator TurretRot;
	local rotator MainGunRot;

	if (bWaitingHatchOpenAnimEnd)
	{
		bWaitingHatchOpenAnimEnd = false;

		TurretRot.Pitch = 0;
		TurretRot.Yaw = TurretYaw;
		TurretRot.Roll = 0;

		SetBoneRotation(TurretBoneName, TurretRot, 0, 1.0);

		MainGunRot.Pitch = 0;
		MainGunRot.Yaw = 0;
		MainGunRot.Roll = MainGunPitch;

		SetBoneRotation(MainGunBoneName, MainGunRot, 0, 1.0);
	}
}

function bool CheckIfCommanderDied()
{
	if (CommanderPawn != None)
	{
		if (bWasCommanderAlive)
		{
			if (CommanderPawn.Health <= 0)
			{
				bWasCommanderAlive = false;
				return true;
			}

			bWasCommanderAlive = true;
		}
	}

	return false;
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

	if ( !bDisablePlayerUseableTriggers && CheckIfCommanderDied() )
	{
		MyTankGrenadeTrigger.bDisabled = false;  // enable the tank grenaded trigger
	}

//	if (Rise > 0)
//		TurretRotate(DeltaTime, true);  // counter-clockwise
//	else if (Rise < 0)
//		TurretRotate(DeltaTime, false);  // clockwise

	if (Rise > 0)
		MainGunRotate(DeltaTime, true);  // up
	else if (Rise < 0)
		MainGunRotate(DeltaTime, false);  // down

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

	InitialHealth = Health;

	Super.TakeDamage(Damage, instigatedBy, Hitlocation, Momentum, DamageType, HitBoxName);

	if ((InitialHealth > 0) && (Health <= 0))  // did we just now die?
	{
		// swap the skins out for the damaged versions...
		Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzer_dmg_gbx", class'GbxShaderMaterial' ) );
		Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzer_dmg_alpha_gbx", class'GbxShaderMaterial' ) );
		Skins[2] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzerIV_dmg_track_left", class'GbxShaderMaterial' ) );
		Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_panzerIV_dmg_track_right", class'GbxShaderMaterial' ) );

		if (MyTankGrenadeTrigger != None)
		{
			MyTankGrenadeTrigger.Destroy();
			MyTankGrenadeTrigger = None;
		}
	}
	else if (float(Health) <= (float(default.Health) * 0.5f))  // tank more than 50% dead
	{
		if (!bForceHatchOpen && !bDisablePlayerUseableTriggers)
		{
			MyTankGrenadeTrigger.bDisabled = false;  // enable the tank grenaded trigger

			bForceHatchOpen = true;

			StopAnimating(true);  // clear all the animation channels (since the firing animation can mess up the blending of the hatch)

			bWaitingHatchOpenAnimEnd = true;

			if (CommanderPawn != None)
			{
				if (CommanderPawn.Health > 0)  // still alive?
					CommanderPawn.KillCommander(instigatedBy, DamageType);
				else
					PlayAnim(TankHatchOpenIdleAnim, 10.0f);  // open the hatch
			}
			else
			{
				PlayAnim(TankHatchOpenIdleAnim, 10.0f);  // open the hatch
			}
		}
	}
}

simulated function SpawnMuzzleFlashEmitters()
{
	local Emitter MuzzleFlash;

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
//	local vector HitLocation, HitNormal;
//	local Actor HitActor;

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

/*
	HitActor = Trace(HitLocation, HitNormal, EndTrace, MainGunLoc, true);

	if (HitActor != None)
	{
		Explosion(HitLocation + ExploWallOut * HitNormal);

		if ( (ExplosionDecal != None) && (Level.NetMode != NM_DedicatedServer) )
			Spawn(ExplosionDecal,self,,HitLocation, rotator(-HitNormal));
	}
*/

	TankShell = Spawn( class'gbxTankShell', self,, MainGunLoc, AdjustedAim );
	TankShell.Instigator = self;

	PlaySoundCue( MainGunFireSound, SLOT_NONE, TransientSoundVolume,,,,false);

	PlayMainGunFiringAnim(TurretYaw);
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
		AimError = AimErrorAI;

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
			if (BowGunTracerEmitter == None)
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
}

simulated function VehicleCeaseFire(bool bWasAltFire)
{
	local Emitter MuzzleFlash;

	super.VehicleCeaseFire( bWasAltFire );

	if (bWasAltFire)  // stop the machine gun
	{
		StopSound( BowGunSoundHandle );
		PlaySoundCue( BowGunFireOnceSound, SLOT_NONE, TransientSoundVolume,,,,false);

		if ( MuzzleFlash.IsA( 'gbxMuzzleFlash' ) )
			gbxMuzzleFlash(MuzzleFlash).FireButtonReleased();
	}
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

function GrenadeHasBeenPlanted(Pawn GrenadePlanter)
{
	local rotator TurretRot;
	local TankGrenade MyTankGrenade;

	Log(name $ ".(TankPanzerIV).GrenadeHasBeenPlanted() - planter = " $ GrenadePlanter.name, 'Tank');

	TurretYaw = 0;

	TurretRot.Pitch = 0;
	TurretRot.Yaw = TurretYaw;
	TurretRot.Roll = 0;

	SetBoneRotation(TurretBoneName, TurretRot, 0, 1.0);

	if (CommanderPawn != None)
	{
		CommanderPawn.bAllowDamage = false;

		if (CommanderPawn.HitCylinder != None)
			CommanderPawn.HitCylinder.bHidden = true;

		CommanderPawn.GotoState('GrenadePlanted');
	}

	MyTankGrenade = spawn(class'TankGrenade', GrenadePlanter,, Location, Rotation);
	MyTankGrenade.Instigator = GrenadePlanter;
	MyTankGrenade.bActivated = true;

	Super.GrenadeHasBeenPlanted( GrenadePlanter );
}


defaultproperties
{
	DrawType=DT_Mesh
	Mesh=None  // use DymamicLoadObject instead
	EditorMeshName="k_vehicle_de.de_tank_panzer_IV"
    Physics=PHYS_None

	Health=4
	CollisionHeight=2.0
	CollisionRadius=2.0
	VehicleCollisionHeight=128.0
	VehicleCollisionRadius=300.0
	BaseEyeHeight=180
	EyeHeight=180
	bTurnInPlace=true
	bCanStrafe=true

	MinDamageAmount=300
	HitPointsFront=1
	HitPointsSide=2
	HitPointsRear=3
	HitPointsTurret=2
	StopMovingHealth=1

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
	ExitPositions(2)=(Y=0.000000,Z=-400.000000)
	ExitPositions(3)=(Y=0.000000,Z=400.000000)

	TurretBoneName="Turret"
	MainGunBoneName="main_gun"
	MainGunMuzzleBoneName="main_gun_muzzle"
	BowGunBoneName="bow_mg"
	BowGunMuzzleBoneName="bow_mg_muzzle"

	MainGunFireModeClass=class'gbxInventory.FirePanzerMainGun'
	MainGunTraceAccuracy=+0.1
	BowGunFireModeClass=class'gbxInventory.FirePanzerBowGun'
	BowGunTraceAccuracy=+0.4
	BowGunTracerFrequency=3

	MainGunFlashEmitterClass=class'gbxEffects.MuzzleFlashStuartTankMainGun'
	MainGunSmokeEmitterClass=class'gbxEffects.TankStuartMainGunSmokeAndDust'

	MainGunEmitterOffset=(X=10,Y=0,Z=0)
	BowGunEmitterOffset=(X=5,Y=0,Z=0)

	ExplosionDecal=class'TankProjectileScorch'
	ExploWallOut=1.0

	// sounds
	MainGunFireSoundName="V_TANK_MARK_IV.turret_fire"
	BowGunFireLoopSoundName="V_TANK_MARK_IV.MACHINEGUN_LOOP_A"
	BowGunFireOnceSoundName="V_TANK_MARK_IV.MACHINEGUN_SHOT_A"

	EngineIdleSoundName="V_TANK_MARK_IV.idle"
	DrivingSoundName="V_TANK_MARK_IV.driving_loop"

	TurretRotatingSoundName="V_TANK_MARK_IV.turret_loop"
	TurretStopSoundName="V_TANK_MARK_IV.turret_stop"

	// tank driving max pitch speed
	MaxPitchSpeed=200.0

	fMainGunReFireDelay=10.0
	fBowGunReFireDelay=0.07

	TurretRotationSpeed=18.0

	MainGunRotationSpeed=36.0
	MainGunUpwardFireArc=20.0
	MainGunDownwardFireArc=12.0

	BowGunRotationSpeed=90.0
	BowGunRotateMax=15.0

	// thruster positions left to right, front to back...
	Thrusters(0)=(BoneName="spokewheel_left",ThrusterOffset=60.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=0,bChecksForWater=true)
	Thrusters(1)=(BoneName="spokewheel_right",ThrusterOffset=60.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=1,bChecksForWater=true)
	Thrusters(2)=(BoneName="track_left_1",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=2,WheelIndexes[0]=2,WheelIndexes[1]=4)
	Thrusters(3)=(BoneName="track_right_1",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=2,WheelIndexes[0]=3,WheelIndexes[1]=5)
	Thrusters(4)=(BoneName="track_left_2",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=2,WheelIndexes[0]=6,WheelIndexes[1]=8)
	Thrusters(5)=(BoneName="track_right_2",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=2,WheelIndexes[0]=7,WheelIndexes[1]=9)
	Thrusters(6)=(BoneName="track_left_3",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=2,WheelIndexes[0]=10,WheelIndexes[1]=12)
	Thrusters(7)=(BoneName="track_right_3",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=2,WheelIndexes[0]=11,WheelIndexes[1]=13)
	Thrusters(8)=(BoneName="track_left_4",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=2,WheelIndexes[0]=14,WheelIndexes[1]=16)
	Thrusters(9)=(BoneName="track_right_4",ThrusterOffset=45.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=2,WheelIndexes[0]=15,WheelIndexes[1]=17)
	Thrusters(10)=(BoneName="wheel_left_9",ThrusterOffset=60.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=18,bChecksForWater=true)
	Thrusters(11)=(BoneName="wheel_right_9",ThrusterOffset=60.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=19,bChecksForWater=true)

	// wheels left then right, front to back...
	TrackWheels(0)=(TrackIndex=0,WheelRadius=40.0,WheelBoneName="spokewheel_left",bHasSuspension=false)
	TrackWheels(1)=(TrackIndex=1,WheelRadius=40.0,WheelBoneName="spokewheel_right",bHasSuspension=false)
	TrackWheels(2)=(TrackIndex=0,WheelRadius=23.0,WheelBoneName="wheel_left_1",bHasSuspension=true)
	TrackWheels(3)=(TrackIndex=1,WheelRadius=23.0,WheelBoneName="wheel_right_1",bHasSuspension=true)
	TrackWheels(4)=(TrackIndex=0,WheelRadius=23.0,WheelBoneName="wheel_left_2",bHasSuspension=true)
	TrackWheels(5)=(TrackIndex=1,WheelRadius=23.0,WheelBoneName="wheel_right_2",bHasSuspension=true)
	TrackWheels(6)=(TrackIndex=0,WheelRadius=23.0,WheelBoneName="wheel_left_3",bHasSuspension=true)
	TrackWheels(7)=(TrackIndex=1,WheelRadius=23.0,WheelBoneName="wheel_right_3",bHasSuspension=true)
	TrackWheels(8)=(TrackIndex=0,WheelRadius=23.0,WheelBoneName="wheel_left_4",bHasSuspension=true)
	TrackWheels(9)=(TrackIndex=1,WheelRadius=23.0,WheelBoneName="wheel_right_4",bHasSuspension=true)
	TrackWheels(10)=(TrackIndex=0,WheelRadius=23.0,WheelBoneName="wheel_left_5",bHasSuspension=true)
	TrackWheels(11)=(TrackIndex=1,WheelRadius=23.0,WheelBoneName="wheel_right_5",bHasSuspension=true)
	TrackWheels(12)=(TrackIndex=0,WheelRadius=23.0,WheelBoneName="wheel_left_6",bHasSuspension=true)
	TrackWheels(13)=(TrackIndex=1,WheelRadius=23.0,WheelBoneName="wheel_right_6",bHasSuspension=true)
	TrackWheels(14)=(TrackIndex=0,WheelRadius=23.0,WheelBoneName="wheel_left_7",bHasSuspension=true)
	TrackWheels(15)=(TrackIndex=1,WheelRadius=23.0,WheelBoneName="wheel_right_7",bHasSuspension=true)
	TrackWheels(16)=(TrackIndex=0,WheelRadius=23.0,WheelBoneName="wheel_left_8",bHasSuspension=true)
	TrackWheels(17)=(TrackIndex=1,WheelRadius=23.0,WheelBoneName="wheel_right_8",bHasSuspension=true)
	TrackWheels(18)=(TrackIndex=0,WheelRadius=37.0,WheelBoneName="wheel_left_9",bHasSuspension=false)
	TrackWheels(19)=(TrackIndex=1,WheelRadius=37.0,WheelBoneName="wheel_right_9",bHasSuspension=false)

	HoverSoftness=0.05
	HoverPenScale=1.5
	HoverCheckDist=65

	UprightStiffness=500
	UprightDamping=300

	MaxThrust=33.3		// max speed in decimeters per second (0.1 * centimeters per second)

//	MaxSteerTorque=100.0
	MaxSteerTorque=200.0
	ForwardDampFactor=0.1
	LateralDampFactor=10.0
	ParkingDampFactor=0.8
//	SteerDampFactor=100.0
	SteerDampFactor=600.0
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

	PawnTeam=TEAM_German
	TrackDustEmitterClass=class'TankStuartTrackDust'

	bSpawnCommander=true
	TankCommanderPawnOffset=(X=0,Y=2,Z=79)
	TankCommanderPawnRotation=(Pitch=0,Yaw=32768,Roll=0)
	TankCommanderPawnHitCylinderOffset=(X=0,Y=4,Z=129)
	TankCommanderPawnHitCylinderRotation=(Pitch=0,Yaw=0,Roll=0)

	// animations...
	MainFireFrontHatchOpen="fire_forward_open"
	MainFireFrontHatchClosed="fire_forward_closed"
	MainFireLeftHatchOpen="fire_left_open"
	MainFireLeftHatchClosed="fire_left_closed"
	MainFireRightHatchOpen="fire_right_open"
	MainFireRightHatchClosed="fire_right_closed"
	MainFireRearHatchOpen="fire_backward_open"
	MainFireRearHatchClosed="fire_backward_closed"

	TankHatchOpenIdleAnim="hatch_open"
	TankHatchClosedIdleAnim="hatch_closed"

	CommanderAnimPkg="a_hold_misc.panzer"

	CommanderIdleAnims(0)="panzer_commander_idle_1"
	CommanderIdleAnims(1)="panzer_commander_idle_2"
	CommanderIdleAnims(2)="panzer_commander_idle_3"
	CommanderIdleAnims(3)="panzer_looking_thru_binocs"

	CommanderHitPulledInAnim="panzer_commander_hit_pulled_in"
	CommanderFlinchCloseAnim="panzer_flinch_close_hatch"
	CommanderOpenHatchAnim="panzer_open_hatch"
	CommanderCloseHatchAnim="panzer_close_hatch"
	CommanderMoveOutAnim="panzer_gesture_forward"
	CommanderTankBlownupAnim="panzer_expires"

	TankCommanderHitAnim="commander_hit"
	TankCommanderFlinchAnim="flinch"
	TankCommanderOpenHatchAnim="open_hatch"
	TankCommanderCloseHatchAnim="close_hatch"
	TankCommanderTankBlownupAnim="expires"

	AimErrorAI=50

	CornerPointOffset(0)=(X=350,Y=90,Z=-50)		// front
	CornerPointOffset(1)=(X=350,Y=-90,Z=-50)	// front
	CornerPointOffset(2)=(X=195,Y=-215,Z=-50)	// left
	CornerPointOffset(3)=(X=-210,Y=-215,Z=-50)	// left
	CornerPointOffset(4)=(X=-350,Y=-90,Z=-50)	// rear
	CornerPointOffset(5)=(X=-350,Y=90,Z=-50)	// rear
	CornerPointOffset(6)=(X=-210,Y=215,Z=-50)	// right
	CornerPointOffset(7)=(X=195,Y=215,Z=-50)	// right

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

	VehicleShadowDrawScale=6

	bHasCreatedTriggers=false
	TankGrenadeTriggerOffset=(X=-250,Y=0,Z=-50)
	TankGrenadeTriggerRadius=180;

	TankGrenadePlayerAnim="panzer_grenaded"  // in a_hold_misc.panzer
	TankGrenadeMeshAnimName="a_hold_misc.panzer"
	TankGrenadeMountAnimStartOffset=(X=-207.0,Y=186.0,Z=-50.0)
	TankGrenadeCameraStartOffset=(X=-50.0,Y=400.0,Z=300.0)
	TankGrenadeCameraEndOffset=(X=-50.0,Y=500.0,Z=200.0)
	TankGrenadeHeadZoomInOffset=(X=-112.0,Y=93.6,Z=195.7)
	TankGrenadeYawSet=1820
	TankGrenadeTeleportOffset=(X=-152.0,Y=40.0,Z=134.0)

	SmokeEmitterOffset=(X=-180.0,Y=0.0,Z=0.0)
	TankDeathEmitterOffset=(X=0.0,Y=0.0,Z=64.0)
	BlowedUpEmitterOffset=(X=0.0,Y=0.0,Z=64.0)

	CharacterSetupClass=class'CharacterSetupGermany'
}

