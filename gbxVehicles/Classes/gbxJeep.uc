class gbxJeep extends gbxWheeledCraft;


defaultproperties
{
	Mesh=Mesh'k_vehicle_de.de_opel_blitz'
	VehiclePositionString="in an Opel Blitz"
	VehicleNameString="OpelBlitz"
	bReplicateAnimations=True

	Health=300
	CollisionHeight=+40.0
	CollisionRadius=+100.0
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

	bDoStuntInfo=true
	DaredevilThreshInAirSpin=180.0
	DaredevilThreshInAirPitch=300.0
	DaredevilThreshInAirRoll=300.0
	DaredevilThreshInAirTime=1.7
	DaredevilThreshInAirDistance=21.0

	AirTurnTorque=35.0
	AirPitchTorque=55.0
	AirPitchDamping=35.0
	AirRollTorque=35.0
	AirRollDamping=35.0

	bDrawDriverInTP=True
	bDrawMeshInFP=True
	bHasHandbrake=true
	bAllowBigWheels=true

//	DrivePos=(X=2.0,Y=0.0,Z=38.0)
	DrivePos=(X=2.0,Y=0.0,Z=120.0)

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

	WheelPenScale=1.2
	WheelPenOffset=0.01
	WheelSoftness=0.025
	WheelRestitution=0.1
	WheelAdhesion=0.0
	WheelLongFrictionFunc=(Points=((InVal=0,OutVal=0.0),(InVal=100.0,OutVal=1.0),(InVal=200.0,OutVal=0.9),(InVal=10000000000.0,OutVal=0.9)))
	WheelLongFrictionScale=1.1
	WheelLatFrictionScale=1.35
	WheelLongSlip=0.001
	WheelLatSlipFunc=(Points=((InVal=0.0,OutVal=0.0),(InVal=30.0,OutVal=0.009),(InVal=45.0,OutVal=0.00),(InVal=10000000000.0,OutVal=0.00)))
	WheelHandbrakeSlip=0.01
	WheelHandbrakeFriction=0.1
	WheelSuspensionTravel=15.0
	WheelSuspensionOffset=0.0
	WheelSuspensionMaxRenderTravel=15.0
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
	WheelInertia=0.1

	TransRatio=0.15
	GearRatios[0]=-0.5
	GearRatios[1]=0.4
	GearRatios[2]=0.65
	GearRatios[3]=0.85
	GearRatios[4]=1.1
	ChangeUpPoint=2000
	ChangeDownPoint=1000
	LSDFactor=1.0

	VehicleMass=3.5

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
		KInertiaTensor(0)=1.0
		KInertiaTensor(1)=0.0
		KInertiaTensor(2)=0.0
		KInertiaTensor(3)=3.0
		KInertiaTensor(4)=0.0
		KInertiaTensor(5)=3.0
		KCOMOffset=(X=-0.25,Y=0.0,Z=-1.0)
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
//		SupportBoneName="chassis"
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
//		SupportBoneName="chassis"
	End Object
	Wheels(1)=SVehicleWheel'LRWheel'

	Begin Object Class=SVehicleWheel Name=RFWheel
		BoneName="tire_front_right"
		BoneRollAxis=AXIS_Z
		bInvertRollDirection=True
		BoneSteerAxis=AXIS_Y
		BoneOffset=(X=0.0,Y=0.0,Z=0.0)
		WheelRadius=47
		bPoweredWheel=True
		SteerType=VST_Steered
		SupportBoneAxis=AXIS_X
//		SupportBoneName="chassis"
	End Object
	Wheels(2)=SVehicleWheel'RFWheel'

	Begin Object Class=SVehicleWheel Name=LFWheel
		BoneName="tire_front_left"
		BoneRollAxis=AXIS_Z
		bInvertRollDirection=True
		BoneSteerAxis=AXIS_Y
		BoneOffset=(X=0.0,Y=0.0,Z=0.0)
		WheelRadius=47
		bPoweredWheel=True
		SteerType=VST_Steered
		SupportBoneAxis=AXIS_X
//		SupportBoneName="chassis"
	End Object
	Wheels(3)=SVehicleWheel'LFWheel'

	GroundSpeed=940

	MaxDesireability=0.4
	ObjectiveGetOutDist=1500.0
}
