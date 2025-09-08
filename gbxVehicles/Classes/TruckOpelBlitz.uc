class TruckOpelBlitz extends gbxWheeledCraft;


var TruckDriverPawn MyDriver;
var vector		DriverOffset;
var() name		DriverTag;
var string		DriverAnimPackage;
var name		DriverIdleAnim;
var array<name> DriverDismountAnims;
var () name		DriverUnitToJoin;
var () CharacterSetup.EDECharacterTypes	DriverCharacterType;

var gbxCharacterSpawner DriverSpawner;  // this gets set by the TruckOpelBlitzSpawner in gbxScripted
var vector		DriverSpawnerOffset;  // this is OUTSIDE the truck

var() int		NumberOfPassengersToSpawn;

var bool		bSpawningPassengers;  // this includes the driver
var string		PassengerAnimPackage;
var array<name>	PassengerDismountAnims;

var gbxCharacterSpawner PassengerSpawner;  // this gets set by the TruckOpelBlitzSpawner in gbxScripted
var vector		PassengerSpawnerOffset;  // this is OUTSIDE the truck

var bool		bTriggerOnDeathFired;
var() name		TriggerOnDeath;

var() float		PushForce;
var vector		X, Y, Z;

var() bool		bHasDriver;


simulated function PreBeginPlay()
{
	Mesh = Mesh( DynamicLoadObject( "k_vehicle_de.de_opel_blitz", class'Mesh' ) );

	super.PreBeginPlay();
}

simulated function BeginPlay()
{
	SetPhysics(PHYS_Karma);

	super.BeginPlay();

	GetAxes(Rotation, X, Y, Z);

	bSpawningPassengers = false;
}

function SpawnDriver()
{
	local ExtendedAttachmentInfo anEAInfo;
	local MeshAnimation	aMeshAnim;
	local int j;

	if (bHasDriver)
	{
		MyDriver = spawn(class'TruckDriverPawn', self);

		MyDriver.SetLocation(Location + DriverOffset.X * X + DriverOffset.Y * Y + DriverOffset.Z * Z);
		MyDriver.SetBase(self);

		anEAInfo = new( Level.Outer ) class'ExtendedAttachmentInfo';

		MyDriver.Mesh = Mesh(DynamicLoadObject("K_character_de.de_conscript_body", class'Mesh'));

		anEAInfo.m_nmSocketName = 'Head';
		anEAInfo.m_nmPartName = 'hans';

		MyDriver.ExtendedAttachments.Length = MyDriver.ExtendedAttachments.Length + 1;
		MyDriver.ExtendedAttachments[0] = anEAInfo;
		MyDriver.ExtendedAttachments[0].m_AttachedPart = Spawn( class'AttachedPart', self );
		if (MyDriver.ExtendedSkins.Length > 0)
		{
			for (j = 0; j < MyDriver.ExtendedSkins.Length; j++)
			{
				if (MyDriver.ExtendedSkins[j] != None)
				{
					MyDriver.ExtendedAttachments[0].m_AttachedPart.Skins[j] = MyDriver.ExtendedSkins[j];
				}
			}
		}

		MyDriver.ExtendedAttachment( MyDriver.ExtendedAttachments[0].m_AttachedPart, MyDriver.ExtendedAttachments[0].m_nmSocketName, MyDriver.ExtendedAttachments[0].m_nmPartName );

		aMeshAnim = MeshAnimation(DynamicLoadObject("a_ev_all.a_ev_corrion", class'MeshAnimation'));
		if (aMeshAnim != None)
		{
			MyDriver.LinkSkelAnim(aMeshAnim);
		}

		aMeshAnim = MeshAnimation( DynamicLoadObject( DriverAnimPackage, class'MeshAnimation' ) );
		if ( aMeshAnim != None )
		{
			if ( MyDriver.MeshAnim != None )
				MyDriver.UnlinkSkelAnim( MyDriver.MeshAnim, false );
			if (MyDriver.LinkSkelAnim( aMeshAnim ))
			{
				MyDriver.MeshAnim = aMeshAnim;
			}
			MyDriver.bInitializeAnimation = false;
		}

		MyDriver.LoopAnim(DriverIdleAnim);
	}
}

function MatchStarting()
{
	local MeshAnimation	aMeshAnim;

	Super.MatchStarting();

	if (MyDriver != None)
	{
		MyDriver.ExtendedAttachment( MyDriver.ExtendedAttachments[0].m_AttachedPart, MyDriver.ExtendedAttachments[0].m_nmSocketName, MyDriver.ExtendedAttachments[0].m_nmPartName );

		aMeshAnim = MeshAnimation(DynamicLoadObject("a_ev_all.a_ev_corrion", class'MeshAnimation'));
		if (aMeshAnim != None)
		{
			MyDriver.LinkSkelAnim(aMeshAnim);
		}

		aMeshAnim = MeshAnimation( DynamicLoadObject( DriverAnimPackage, class'MeshAnimation' ) );
		if ( aMeshAnim != None )
		{
			if ( MyDriver.MeshAnim != None )
				MyDriver.UnlinkSkelAnim( MyDriver.MeshAnim, false );
			if (MyDriver.LinkSkelAnim( aMeshAnim ))
			{
				MyDriver.MeshAnim = aMeshAnim;
			}
			MyDriver.bInitializeAnimation = false;
		}

		MyDriver.RestartAnimQueue();
	}

	MyDriver.LoopAnim(DriverIdleAnim);
}

simulated function Destroyed()
{
	if (MyDriver != None)
	{
		MyDriver.Destroy();
		MyDriver = None;
	}
	if (DriverSpawner != None)
	{
		DriverSpawner.Destroy();
		DriverSpawner = None;
	}
	if (PassengerSpawner != None)
	{
		PassengerSpawner.Destroy();
		PassengerSpawner = None;
	}
}

function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, Vector Momentum, class<DamageType> DamageType, optional name HitBoxName)
{
	local int actualDamage;
	local vector v_push, PushAngVel;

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

	// don't take any damage - HACKHACK
	return;

	if (!bTriggerOnDeathFired)
	{
		bTriggerOnDeathFired = true;  // prevent from being called twice
		TriggerEvent(TriggerOnDeath, Controller, Self);
	}
}

function Trigger( actor Other, Pawn EventInstigator )
{
	if (!bSpawningPassengers)
	{
		bSpawningPassengers = true;

		GotoState('SpawningPassengers');
	}
}

function ChooseFireAt(Actor A)
{
	if (Pawn(A) != None && Vehicle(A) == None && VSize(A.Location - Location) < 1500 && Controller.LineOfSightTo(A))
	{
		if (!bWeaponIsAltFiring)
			AltFire(0);
	}
	else if (bWeaponIsAltFiring)
		VehicleCeaseFire(true);

	Fire(0);
}

function AltFire(optional float F)
{
	//avoid sending altfire to weapon
	Super(Vehicle).AltFire(F);
}

function ClientVehicleCeaseFire(bool bWasAltFire)
{
	//avoid sending altfire to weapon
	if (bWasAltFire)
		Super(Vehicle).ClientVehicleCeaseFire(bWasAltFire);
	else
		Super.ClientVehicleCeaseFire(bWasAltFire);
}

function VehicleFire(bool bWasAltFire)
{
	if (bWasAltFire)
	{
		bWeaponIsAltFiring = True;
    }
	else
		Super.VehicleFire(bWasAltFire);
}

function VehicleCeaseFire(bool bWasAltFire)
{
	if (bWasAltFire)
    {
		bWeaponIsAltFiring = False;
	}
	else
		Super.VehicleCeaseFire(bWasAltFire);
}

function bool IsRoomToSpawnPawn(gbxCharacterSpawner Spawner)
{
	local Pawn P;
	local float distance;

	ForEach DynamicActors(class'Pawn', P)
	{
		distance = VSize(P.Location - Spawner.Location);

		if (distance < 50.0)  // Pawn too close to spawner, no room to spawn new pawn
		{
			return false;
		}
	}

	return true;
}


auto state Idle
{
Begin:

	if (bHasDriver)
		SpawnDriver();
}

state SpawningPassengers
{

Begin:

	// make sure the truck is stopped...
	while (VSize(velocity) > 10.0f)
	{
		Sleep(0.1);
	}

	GetAxes(Rotation, X, Y, Z);

	// sometimes the CharacterSpawners aren't at the proper offsets from the vehicle (WHY???), reset their locations...
	DriverSpawner.SetLocation(Location + DriverSpawnerOffset.X * X + DriverSpawnerOffset.Y * Y + DriverSpawnerOffset.Z * Z);
	DriverSpawner.SetRotation(Rotation + rot(0,49152,0));  // face away from the truck

	PassengerSpawner.SetLocation(Location + PassengerSpawnerOffset.X * X + PassengerSpawnerOffset.Y * Y + PassengerSpawnerOffset.Z * Z);
	PassengerSpawner.SetRotation(Rotation + rot(0,32768,0));  // face away from the truck

	MyDriver.bHidden = true;  // hide the driver
	DriverSpawner.Trigger(None, self);
	PlayAnim('driver_dismount', 1.0);

	if (NumberOfPassengersToSpawn > 0)
	{
		NumberOfPassengersToSpawn--;
		PassengerSpawner.Trigger(None, self);

		Sleep(1.0);  // pause a bit between each passenger

		while (NumberOfPassengersToSpawn > 0)
		{
			while ( !IsRoomToSpawnPawn(PassengerSpawner) )
			{
				Sleep(0.2);
			}

			NumberOfPassengersToSpawn--;
			PassengerSpawner.Trigger(None, self);

			Sleep(1.0);  // pause a bit between each passenger
		}
	}
}


defaultproperties
{
	DrawType=DT_Mesh
	Mesh=None  // use DymamicLoadObject instead
	EditorMeshName="k_vehicle_de.de_opel_blitz"
    Physics=PHYS_None

	VehiclePositionString="in an Opel Blitz"
	VehicleNameString="OpelBlitz"
	bReplicateAnimations=True

	Health=300
	CollisionHeight=2.0
	CollisionRadius=2.0
	VehicleCollisionHeight=128.0
	VehicleCollisionRadius=300.0

	DriverDamageMult=0.80
//	bHasAltFire=false
//	bSeparateTurretFocus=true
	RanOverDamageType=class'Crushed'
	CrushedDamageType=class'Crushed'

	DrawScale=1.0
	DrawScale3D=(X=1.0,Y=1.0,Z=1.0)

	FPCamPos=(X=15,Y=0,Z=25)
	TPCamLookat=(X=0,Y=0,Z=0)
	TPCamWorldOffset=(X=0,Y=0,Z=100)
//	TPCamDistance=375
	TPCamDistance=800

	bDrawDriverInTP=True
	bDrawMeshInFP=True
	bHasHandbrake=true
	bAllowBigWheels=false

	DrivePos=(X=20.0,Y=0.0,Z=100.0)

	MaxViewYaw=16000
	MaxViewPitch=16000

//	IdleSound=sound'ONSVehicleSounds-S.RV.RVEng01'
//	StartUpSound=sound'ONSVehicleSounds-S.RV.RVStart01'
//	ShutDownSound=sound'ONSVehicleSounds-S.RV.RVStop01'
	EngineRPMSoundRange=9000
	SoundVolume=180
	IdleRPM=500
	RevMeterScale=4000

//	SteerBoneName="SteeringWheel"
//	SteerBoneAxis=AXIS_Z
//	SteerBoneMaxAngle=90

	EntryPosition=(X=0,Y=0,Z=-200)
//	EntryRadius=300.0
	EntryRadius=500.0

	ExitPositions(0)=(X=0,Y=-400,Z=100)
	ExitPositions(1)=(X=0,Y=400,Z=100)
	ExitPositions(2)=(X=0,Y=-400,Z=-100)
	ExitPositions(3)=(X=0,Y=400,Z=-100)

	WheelPenScale=0.7
	WheelPenOffset=0.01
	WheelSoftness=0.01
	WheelRestitution=0.1
	WheelAdhesion=0.0
	WheelLongFrictionFunc=(Points=((InVal=0,OutVal=0.0),(InVal=100.0,OutVal=1.0),(InVal=200.0,OutVal=0.9),(InVal=10000000000.0,OutVal=0.9)))
//	WheelLongFrictionScale=1.1
	WheelLongFrictionScale=2.5
//	WheelLatFrictionScale=1.35
	WheelLatFrictionScale=3.0
	WheelLongSlip=0.001
	WheelLatSlipFunc=(Points=((InVal=0.0,OutVal=0.0),(InVal=30.0,OutVal=0.009),(InVal=45.0,OutVal=0.00),(InVal=10000000000.0,OutVal=0.00)))
	WheelHandbrakeSlip=0.01
	WheelHandbrakeFriction=0.1
	WheelSuspensionTravel=2.0
	WheelSuspensionOffset=0.0
	WheelSuspensionMaxRenderTravel=2.0
	TurnDamping=35

	HandbrakeThresh=200
	FTScale=0.03
	ChassisTorqueScale=0.4

	MinBrakeFriction=4.0
	MaxBrakeTorque=20.0
	MaxSteerAngleCurve=(Points=((InVal=0,OutVal=25.0),(InVal=1500.0,OutVal=11.0),(InVal=1000000000.0,OutVal=11.0)))
	SteerSpeed=160
	StopThreshold=100
	TorqueCurve=(Points=((InVal=0,OutVal=9.0),(InVal=200,OutVal=10.0),(InVal=1500,OutVal=11.0),(InVal=2800,OutVal=0.0)))
	EngineBrakeFactor=0.0001
	EngineBrakeRPMScale=0.1
	EngineInertia=0.1
//	WheelInertia=0.1
	WheelInertia=0.02

	TransRatio=0.15
	GearRatios[0]=-0.5
	GearRatios[1]=0.4
	GearRatios[2]=0.65
	GearRatios[3]=0.85
	GearRatios[4]=1.1
	ChangeUpPoint=2000
	ChangeDownPoint=1000
	LSDFactor=1.0

	VehicleMass=10.0

    Begin Object Class=KarmaParamsRBFull Name=KParams0
		KStartEnabled=True
		KFriction=0.5
		KLinearDamping=0.05
		KAngularDamping=0.05
		KImpactThreshold=700
		bKNonSphericalInertia=True
        bHighDetailOnly=False
        bClientOnly=False
		bKDoubleTickRate=True
		KInertiaTensor(0)=1.0  // roll stiffness
		KInertiaTensor(1)=0.0
		KInertiaTensor(2)=0.0
		KInertiaTensor(3)=3.0  // pitch stiffness
		KInertiaTensor(4)=0.0
		KInertiaTensor(5)=3.0  // yaw stiffness
		KCOMOffset=(X=-0.25,Y=0.0,Z=-3.0)
		bDestroyOnWorldPenetrate=True
		bDoSafetime=True
        Name="KParams0"
    End Object
    KParams=KarmaParams'KParams0'

	Begin Object Class=SVehicleWheel Name=RRWheel
		BoneName="tire_rear_right"
		BoneRollAxis=AXIS_Z
		bInvertRollDirection=True
		BoneSteerAxis=AXIS_Z
		BoneOffset=(X=0.0,Y=0.0,Z=0.0)
		WheelRadius=47
		bPoweredWheel=True
		bHandbrakeWheel=True
		SteerType=VST_Fixed
		SupportBoneAxis=AXIS_X
		SupportBoneName="strut_rear_right"
	End Object
	Wheels(0)=SVehicleWheel'RRWheel'

	Begin Object Class=SVehicleWheel Name=LRWheel
		BoneName="tire_rear_left"
		BoneRollAxis=AXIS_Z
		bInvertRollDirection=True
		BoneSteerAxis=AXIS_Z
		BoneOffset=(X=0.0,Y=0.0,Z=0.0)
		WheelRadius=47
		bPoweredWheel=True
		bHandbrakeWheel=True
		SteerType=VST_Fixed
		SupportBoneAxis=AXIS_X
		SupportBoneName="strut_rear_left"
	End Object
	Wheels(1)=SVehicleWheel'LRWheel'

	Begin Object Class=SVehicleWheel Name=OB_RFWheel
		BoneName="tire_front_right"
		BoneRollAxis=AXIS_Z
		bInvertRollDirection=True
		BoneSteerAxis=AXIS_Y
		BoneOffset=(X=0.0,Y=0.0,Z=0.0)
		WheelRadius=47
		bPoweredWheel=True
		SteerType=VST_Steered
		SupportBoneAxis=AXIS_X
		SupportBoneName="strut_front_right"
	End Object
	Wheels(2)=SVehicleWheel'OB_RFWheel'

	Begin Object Class=SVehicleWheel Name=OB_LFWheel
		BoneName="tire_front_left"
		BoneRollAxis=AXIS_Z
		bInvertRollDirection=True
		BoneSteerAxis=AXIS_Y
		BoneOffset=(X=0.0,Y=0.0,Z=0.0)
		WheelRadius=47
		bPoweredWheel=True
		SteerType=VST_Steered
		SupportBoneAxis=AXIS_X
		SupportBoneName="strut_front_left"
	End Object
	Wheels(3)=SVehicleWheel'OB_LFWheel'

	GroundSpeed=320

	MaxDesireability=0.4
	ObjectiveGetOutDist=1500.0

//	bUseHeadlights=true

//	HeadlightCoronaOffset(0)=(X=300,Y=80,Z=-40)
//	HeadlightCoronaOffset(1)=(X=300,Y=-80,Z=-40)
//	HeadlightCoronaMaterial=Texture't_effect.test.headlight_corona'
//	HeadlightCoronaMaxSize=65

//	HeadlightProjectorOffset=(X=320,Y=0,Z=-40)
//	HeadlightProjectorRotation=(Yaw=0,Pitch=-1000,Roll=0)
//	HeadlightProjectorMaterial=Texture't_effect.test.headlight'
//	HeadlightProjectorScale=0.3

	PushForce=10.0

	DriverOffset=(X=107,Y=-45,Z=33)
	DriverAnimPackage="a_hold_misc.opel"
	DriverIdleAnim="opel_driver_idle"
	DriverDismountAnims(0)="opel_driver_dismount"

	DriverSpawnerOffset=(X=107,Y=-148,Z=-25)

	PassengerAnimPackage="a_hold_misc.opel"
	PassengerDismountAnims(0)="opel_back_passenger_dismount_1"
	PassengerDismountAnims(1)="opel_back_passenger_dismount_2"
	PassengerDismountAnims(2)="opel_back_passenger_dismount_3"

	PassengerSpawnerOffset=(X=-352,Y=0,Z=-25)

	bHasDriver=true
}
