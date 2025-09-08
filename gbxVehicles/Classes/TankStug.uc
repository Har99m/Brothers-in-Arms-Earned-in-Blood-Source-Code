class TankStug extends Tank;


var()	int		MainGunPitch;

var()	name	MainGunBoneName;
var()	name	MainGunMuzzleBoneName;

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

var		float	fMainGunReFireTime;
var()	float	fMainGunReFireDelay;

var()	float	MainGunRotationSpeed;	// degrees per second
var()	float	MainGunUpwardFireArc;	// in degrees
var()	float	MainGunDownwardFireArc;	// in degrees

var Cue		MainGunFireSound;
var string	MainGunFireSoundName;

var int		AimErrorAI;

var bool	bWasCommanderAlive;


simulated function PreBeginPlay()
{
	Mesh = Mesh( DynamicLoadObject( "k_vehicle_de.de_tank_stug", class'Mesh' ) );

	super.PreBeginPlay();
}

simulated function SetupTracks()
{
	Skins.Length = 4;
	Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_gbx", class'GbxShaderMaterial' ) );
	Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_track_left_gbx", class'GbxShaderMaterial' ) );
	Skins[2] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_track_right_gbx", class'GbxShaderMaterial' ) );
	Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_alpha_gbx", class'GbxShaderMaterial' ) );

	LeftTrackTextureIndex = 1;
	RightTrackTextureIndex = 2;

	super.SetupTracks();
}

simulated function BeginPlay()
{
	SetPhysics(PHYS_Karma);
}

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();

	MainGunFireMode = Spawn(MainGunFireModeClass, self);
	if (MainGunFireMode == None)
		Log(name $ ".PostNetBeginPlay() - Couldn't spawn MainGunFireMode!!!");
	else
	{
		MainGunAmmo = Spawn(MainGunFireMode.AmmoClass, MainGunFireMode);
	}

	CreateSounds();

	bWasCommanderAlive = true;
}

simulated function CreateSounds()
{
	if ( MainGunFireSoundName != "" )
		MainGunFireSound = LoadSound( MainGunFireSoundName );
	if ( EngineIdleSoundName != "" )
		EngineIdleSound = Sound( DynamicLoadObject( EngineIdleSoundName, class'Sound' ) );
	if ( DrivingSoundName != "" )
		DrivingSound = Sound( DynamicLoadObject( DrivingSoundName, class'Sound' ) );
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
	Log( name $ ".(TankStug).Destroyed()", 'Tank' );

	if (MainGunFireMode != None)
		MainGunFireMode.Destroy();
	if (MainGunAmmo != None)
		MainGunAmmo.Destroy();

	if (MyTankGrenadeTrigger != None)
		MyTankGrenadeTrigger.Destroy();

	super.Destroyed();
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

		return;
	}

	if ( !bDisablePlayerUseableTriggers && CheckIfCommanderDied() )
	{
		MyTankGrenadeTrigger.bDisabled = false;  // enable the tank grenaded trigger
	}

	if (Rise > 0)
		MainGunRotate(DeltaTime, true);  // up
	else if (Rise < 0)
		MainGunRotate(DeltaTime, false);  // down
}


function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, Vector Momentum, class<DamageType> DamageType, optional name HitBoxName)
{
	local int InitialHealth;

	InitialHealth = Health;

	Super.TakeDamage(Damage, instigatedBy, Hitlocation, Momentum, DamageType, HitBoxName);

	if ((InitialHealth > 0) && (Health <= 0))  // did we just now die?
	{
		// swap the skins out for the damaged versions...
		Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_dmg_gbx", class'GbxShaderMaterial' ) );
		Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_dmg_track_left", class'GbxShaderMaterial' ) );
		Skins[2] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_dmg_track_right", class'GbxShaderMaterial' ) );
		Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_stug_dmg_alpha_gbx", class'GbxShaderMaterial' ) );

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

simulated function rotator AdjustAimMainGun()
{
	local rotator MainGunRot;

	MainGunRot.Pitch = (Rotation.Pitch + MainGunPitch) & 65535;
	MainGunRot.Yaw = Rotation.Yaw & 65535;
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
	MainGunRot.Yaw = 0;
	MainGunRot.Roll = 0;

	MainGunRot = Rotation + MainGunRot;

    GetAxes(MainGunRot,RotX,RotY,RotZ);

	MainGunLoc = MainGunLoc + MainGunEmitterOffset.X * RotX + MainGunEmitterOffset.Y * RotY + MainGunEmitterOffset.Z * RotZ;

	// spawn main gun muzzle flash emitter...
	spawn(MainGunFlashEmitterClass, None,, MainGunLoc, MainGunRot);

	MainGunRot.Pitch = 0;  // ignore main gun pitch for main gun smoke and dust emitter
	MainGunRot.Yaw = 0;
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

	PlayMainGunFiringAnim(0);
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
}

simulated function VehicleCeaseFire(bool bWasAltFire)
{
	super.VehicleCeaseFire( bWasAltFire );
}

simulated function PlayMainGunFiringAnim(int TankTurretYaw)
{
	// StuG III tanks can't rotate the turret, so no blending required...

	if (IsHatchClosed())
		PlayAnim(MainFireFrontHatchClosed, 1.0, 0.0, MAINGUN_ANIM_CHAN1);
	else
		PlayAnim(MainFireFrontHatchOpen, 1.0, 0.0, MAINGUN_ANIM_CHAN1);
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

function GrenadeHasBeenPlanted(Pawn GrenadePlanter)
{
	local TankGrenade MyTankGrenade;

	Log(name $ ".(TankStug).GrenadeHasBeenPlanted() - planter = " $ GrenadePlanter.name, 'Tank');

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
	EditorMeshName="k_vehicle_de.de_tank_stug"
    Physics=PHYS_None

	Health=4
	CollisionHeight=2.0
	CollisionRadius=2.0
	VehicleCollisionHeight=128.0
	VehicleCollisionRadius=290.0
	BaseEyeHeight=140
	EyeHeight=140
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

	MainGunBoneName="main_gun"
	MainGunMuzzleBoneName="main_gun_muzzle"

	MainGunFireModeClass=class'gbxInventory.FireStugMainGun'
	MainGunTraceAccuracy=+0.1

	MainGunFlashEmitterClass=class'gbxEffects.MuzzleFlashStuartTankMainGun'
	MainGunSmokeEmitterClass=class'gbxEffects.TankStuartMainGunSmokeAndDust'

	MainGunEmitterOffset=(X=10,Y=0,Z=0)

	// GBX:naj - bug 11544: this sound no longer exists, and anyway 'ImpactSound' appears not to be used.
	//ImpactSound=Sound'explosions.close_artillery_d'		
	ExplosionDecal=class'TankProjectileScorch'
	ExploWallOut=1.0

	// sounds
	MainGunFireSoundName="V_TANK_MARK_IV.turret_fire"

	EngineIdleSoundName="V_TANK_STUG.IDLE"
	DrivingSoundName="V_TANK_STUG.DRIVING_LOOP"

	// tank driving max pitch speed
	MaxPitchSpeed=200.0

	fMainGunReFireDelay=8.0

	MainGunRotationSpeed=36.0
	MainGunUpwardFireArc=20.0
	MainGunDownwardFireArc=12.0

	// thruster positions left to right, front to back...
	Thrusters(0)=(BoneName="spokewheel_left",ThrusterOffset=56.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=0,bChecksForWater=true)
	Thrusters(1)=(BoneName="spokewheel_right",ThrusterOffset=56.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=1,bChecksForWater=true)
	Thrusters(2)=(BoneName="track_left_1",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=2)
	Thrusters(3)=(BoneName="track_right_1",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=3)
	Thrusters(4)=(BoneName="track_left_2",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=4)
	Thrusters(5)=(BoneName="track_right_2",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=5)
	Thrusters(6)=(BoneName="track_left_3",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=6)
	Thrusters(7)=(BoneName="track_right_3",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=7)
	Thrusters(8)=(BoneName="track_left_4",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=8)
	Thrusters(9)=(BoneName="track_right_4",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=9)
	Thrusters(10)=(BoneName="track_left_5",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=10)
	Thrusters(11)=(BoneName="track_right_5",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=11)
	Thrusters(12)=(BoneName="track_left_6",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=12)
	Thrusters(13)=(BoneName="track_right_6",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=15.0,SuspensionTravelRate=100.0,NumWheels=1,WheelIndexes[0]=13)
	Thrusters(14)=(BoneName="wheel_left_7",ThrusterOffset=66.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=14,bChecksForWater=true)
	Thrusters(15)=(BoneName="wheel_right_7",ThrusterOffset=66.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=15,bChecksForWater=true)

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
	TrackWheels(14)=(TrackIndex=0,WheelRadius=37.0,WheelBoneName="wheel_left_7",bHasSuspension=false)
	TrackWheels(15)=(TrackIndex=1,WheelRadius=37.0,WheelBoneName="wheel_right_7",bHasSuspension=false)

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
	SteerDampFactor=250.0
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
	TankCommanderPawnOffset=(X=6,Y=-22,Z=0)
	TankCommanderPawnRotation=(Pitch=49152,Yaw=32768,Roll=16384)
	TankCommanderPawnHitCylinderOffset=(X=0,Y=-80,Z=0)
	TankCommanderPawnHitCylinderRotation=(Pitch=0,Yaw=0,Roll=0)

	// animations...
	MainFireFrontHatchOpen="fire_open_hatch"
	MainFireFrontHatchClosed="fire_closed_hatch"

	TankHatchOpenIdleAnim="hatch_open"
	TankHatchClosedIdleAnim="hatch_closed"

	CommanderAnimPkg="a_hold_misc.stug"

	CommanderIdleAnims(0)="stug_commander_idle_1"
	CommanderIdleAnims(1)="stug_commander_idle_2"
	CommanderIdleAnims(2)="stug_commander_idle_3"
	CommanderIdleAnims(3)="stug_looking_thru_binocs"

	CommanderHitPulledInAnim="stug_commander_hit_pulled_in"
	CommanderFlinchCloseAnim="stug_flinch_close_hatch"
	CommanderOpenHatchAnim="stug_open_hatch"
	CommanderCloseHatchAnim="stug_close_hatch"
	CommanderMoveOutAnim="stug_gesture_forward"
	CommanderTankBlownupAnim="stug_expires"

	TankCommanderHitAnim="com_hit_pulled_in"
	TankCommanderFlinchAnim="flinch_close_hatch"
	TankCommanderOpenHatchAnim="open_hatch"
	TankCommanderCloseHatchAnim="close_hatch"
	TankCommanderTankBlownupAnim="expires"

	AimErrorAI=50

	CornerPointOffset(0)=(X=320,Y=90,Z=-50)		// front
	CornerPointOffset(1)=(X=320,Y=-90,Z=-50)	// front
	CornerPointOffset(2)=(X=175,Y=-215,Z=-50)	// left
	CornerPointOffset(3)=(X=-170,Y=-215,Z=-50)	// left
	CornerPointOffset(4)=(X=-320,Y=-90,Z=-50)	// rear
	CornerPointOffset(5)=(X=-320,Y=90,Z=-50)	// rear
	CornerPointOffset(6)=(X=-170,Y=215,Z=-50)	// right
	CornerPointOffset(7)=(X=175,Y=215,Z=-50)	// right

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

	VehicleShadowDrawScale = 6

	bHasCreatedTriggers=false
	TankGrenadeTriggerOffset=(X=-240,Y=0,Z=-50)
	TankGrenadeTriggerRadius=180;

	TankGrenadePlayerAnim="stug_grenaded"  // in a_hold_misc.panzer
	TankGrenadeMeshAnimName="a_hold_misc.stug"
	TankGrenadeMountAnimStartOffset=(X=-186.0,Y=204.0,Z=-48.0)
	TankGrenadeCameraStartOffset=(X=-50.0,Y=400.0,Z=300.0)
	TankGrenadeCameraEndOffset=(X=-50.0,Y=500.0,Z=200.0)
	TankGrenadeHeadZoomInOffset=(X=-117.3,Y=-46.8,Z=186.8)
	TankGrenadeYawSet=0
	TankGrenadeTeleportOffset=(X=-130.0,Y=-40.0,Z=100.0)

	SmokeEmitterOffset=(X=-160.0,Y=0.0,Z=0.0)
	TankDeathEmitterOffset=(X=0.0,Y=0.0,Z=32.0)
	BlowedUpEmitterOffset=(X=0.0,Y=0.0,Z=32.0)

	CharacterSetupClass=class'CharacterSetupGermany'
}
