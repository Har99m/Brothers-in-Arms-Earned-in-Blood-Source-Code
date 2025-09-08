class Halftrack extends Tank;


var WeapDEHalftrackMG42_ MyMG;
var vector WeapMGOffset;

var InfantryGermany MyGunner;
var() bool	bHasAttachedGunner;
var() name GunnerTag;
var() bool bGunnerDismountsWhenFlanked;

var InfantryGermany MyPassengerOne;
var() bool	bHasAttachedPassengerOne;
var() name		PassengerOneTag;
var vector		PassengerOneOffset;
var InfantryGermany MyPassengerTwo;
var() bool	bHasAttachedPassengerTwo;
var() name		PassengerTwoTag;
var vector		PassengerTwoOffset;

var() bool			bIgnoreSuppression;
var() bool			bUseShotProtection;
var() float			Zone1OuterRadius,				// Distances defining three 'kill zones' for the turret.
					Zone2OuterRadius,				// (Zone 1 == closest to turret; Zone 3 == farthest).
					Zone3OuterRadius;
var() float			NoShotProtectionDist;			// Distance outside of which attackers cannot hit the gunner.
var() float			ShotProtectionCosTheta;
var() float			EnemyTooCloseDist;

var	bool	bDismountPassengers;
var bool	bGunnerDismounted;
var float	GunnerDismountTime;
var bool	bPassengerOneDismounted;
var float	PassengerOneDismountTime;
var bool	bPassengerTwoDismounted;
var float	PassengerTwoDismountTime;


const HT_NINEPOINT_CHANNEL0 = 0;
const HT_NINEPOINT_CHANNEL1 = 1;
const HT_NINEPOINT_CHANNEL2 = 2;


simulated function PreBeginPlay()
{
	Mesh = Mesh( DynamicLoadObject( "k_vehicle_de.de_halftrack", class'Mesh' ) );

	super.PreBeginPlay();
}

simulated function SetupTracks()
{
	// this property in the wheels doesn't seem to get set properly from the defaultproperties section.  WHY???
	Wheels[0].bInvertRollDirection=false;
	Wheels[1].bInvertRollDirection=false;

	Skins.Length = 5;
	Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_halftrack_gbx", class'GbxShaderMaterial' ) );
	Skins[1] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_halftrack_alpha_rev_gbx", class'GbxShaderMaterial' ) );
	Skins[2] = Texture( DynamicLoadObject( "t_military_de.Weapon.Mg42", class'Texture' ) );
	Skins[3] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_halftrack_track_left", class'GbxShaderMaterial' ) );
	Skins[4] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.Vehicle.de_halftrack_track_right", class'GbxShaderMaterial' ) );

	LeftTrackTextureIndex = 3;
	RightTrackTextureIndex = 4;

	super.SetupTracks();
}

simulated function BeginPlay()
{
	SetPhysics(PHYS_Karma);

	PlayAnim('Idle');

	SetTimer(0.1, true);
}

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();

	if ( EngineIdleSoundName != "" )
		EngineIdleSound = Sound( DynamicLoadObject( EngineIdleSoundName, class'Sound' ) );
	if ( DrivingSoundName != "" )
		DrivingSound = Sound( DynamicLoadObject( DrivingSoundName, class'Sound' ) );
}

simulated function Destroyed()
{
	if (MyGunner != None)
	{
		MyGunner.Destroy();
		MyGunner = None;
	}
	if (MyPassengerOne != None)
	{
		MyPassengerOne.Destroy();
		MyPassengerOne = None;
	}
	if (MyPassengerTwo != None)
	{
		MyPassengerTwo.Destroy();
		MyPassengerTwo = None;
	}
}

function bool TryToSetLocation(InfantryGermany SomePawn, vector SomeLoc)
{
	local int count;  // number of attempts to set the location
	local bool result;

	count = 0;

	result = SomePawn.SetLocation(SomeLoc);

	while ((!result) && (count < 20))
	{
		// keep pushing the pawn up until they don't collide!!!
		count++;
		SomeLoc = SomeLoc + vect(0,0,1);
		result = SomePawn.SetLocation(SomeLoc);
	}

	return result;
}

function Timer()
{
	local vector X, Y, Z;
	local vector PawnLoc;
	local class<gbxAIController> MindClass;
	local gbxAIController NewMind;
	local MeshAnimation	aMeshAnim;
	local int Num_Passengers, Num_Dead_Passengers;

	GetAxes(Rotation, X, Y, Z);

	if ((MyGunner == None) && (GunnerTag != '') && !bHasAttachedGunner)
	{
		ForEach DynamicActors(class'InfantryGermany', MyGunner, GunnerTag)
			break;

		if (MyGunner != None)
		{
			bHasAttachedGunner = true;

			AttachGunner();

			MyGunner.bUseCustomDeathAnim = true;
			MyGunner.CustomDeathAnims.Length = 1;
			MyGunner.CustomDeathAnims[0] = 'de_halftrack_death_mg42';

			MyGunner.bDontDropWeapon = true;  // dropped weapons interfere with the Karma vehicle, don't drop them
			MyGunner.bIsHalftrackRider = true;
		}
	}

	if ((MyPassengerOne == None) && (PassengerOneTag != '') && !bHasAttachedPassengerOne)
	{
		ForEach DynamicActors(class'InfantryGermany', MyPassengerOne, PassengerOneTag)
			break;

		if (MyPassengerOne != None)
		{
			bHasAttachedPassengerOne = true;

			MyPassengerOne.bDontDropWeapon = true;  // dropped weapons interfere with the Karma vehicle, don't drop them
			MyPassengerOne.bIsHalftrackRider = true;

			MyPassengerOne.SetCollisionSize( MyPassengerOne.Default.CollisionRadius * 0.8, MyPassengerOne.Default.CollisionHeight );	

			PawnLoc = Location + PassengerOneOffset.X*X + PassengerOneOffset.Y*Y + PassengerOneOffset.Z*Z;

			TryToSetLocation(MyPassengerOne, PawnLoc);
			MyPassengerOne.SetRotation( Rotation );

			MyPassengerOne.SetBase(None);
			MyPassengerOne.bHardAttach = true;
			MyPassengerOne.SetBase(self);

			// switch to a MindHalftrackPassenger so that the Pawns won't try to navigate anywhere (or run from grenades)
			MindClass = class<gbxAIController>( DynamicLoadObject( "gbxAI.MindHalftrackPassenger", class'Class' ) );

			NewMind = gbxAIController( MyPassengerOne.Controller ).ChangeMind( MindClass );

			NewMind.SetVehicle( self );

			MyPassengerOne.bUseCustomDeathAnim = true;
			MyPassengerOne.CustomDeathAnims.Length = 2;
			MyPassengerOne.CustomDeathAnims[0] = 'de_halftrack_death_1';
			MyPassengerOne.CustomDeathAnims[1] = 'de_halftrack_death_2';

			aMeshAnim = MeshAnimation( DynamicLoadObject( "a_hold_misc.Halftrack", class'MeshAnimation' ) );
			if ( aMeshAnim != None )
			{
				if (MyPassengerOne.LinkSkelAnim( aMeshAnim ))
				{
					MyPassengerOne.MeshAnim = aMeshAnim;
					MyPassengerOne.CurMeshAnimName = "a_hold_misc.Halftrack";
				}
				MyPassengerOne.bInitializeAnimation = false;
			}
		}
	}

	if ((MyPassengerTwo == None) && (PassengerTwoTag != '') && !bHasAttachedPassengerTwo)
	{
		ForEach DynamicActors(class'InfantryGermany', MyPassengerTwo, PassengerTwoTag)
			break;

		if (MyPassengerTwo != None)
		{
			bHasAttachedPassengerTwo = true;

			MyPassengerTwo.bDontDropWeapon = true;  // dropped weapons interfere with the Karma vehicle, don't drop them
			MyPassengerTwo.bIsHalftrackRider = true;

			MyPassengerTwo.SetCollisionSize( MyPassengerTwo.Default.CollisionRadius * 0.8, MyPassengerTwo.Default.CollisionHeight );	

			PawnLoc = Location + PassengerTwoOffset.X*X + PassengerTwoOffset.Y*Y + PassengerTwoOffset.Z*Z;

			TryToSetLocation(MyPassengerTwo, PawnLoc);
			MyPassengerTwo.SetRotation( Rotation );

			MyPassengerTwo.SetBase(None);
			MyPassengerTwo.bHardAttach = true;
			MyPassengerTwo.SetBase(self);

			// switch to a MindHalftrackPassenger so that the Pawns won't try to navigate anywhere (or run from grenades)
			MindClass = class<gbxAIController>( DynamicLoadObject( "gbxAI.MindHalftrackPassenger", class'Class' ) );

			NewMind = gbxAIController( MyPassengerTwo.Controller ).ChangeMind( MindClass );

			NewMind.SetVehicle( self );

			MyPassengerTwo.bUseCustomDeathAnim = true;
			MyPassengerTwo.CustomDeathAnims.Length = 2;
			MyPassengerTwo.CustomDeathAnims[0] = 'de_halftrack_death_1';
			MyPassengerTwo.CustomDeathAnims[1] = 'de_halftrack_death_2';

			aMeshAnim = MeshAnimation( DynamicLoadObject( "a_hold_misc.Halftrack", class'MeshAnimation' ) );
			if ( aMeshAnim != None )
			{
				if (MyPassengerTwo.LinkSkelAnim( aMeshAnim ))
				{
					MyPassengerTwo.MeshAnim = aMeshAnim;
					MyPassengerTwo.CurMeshAnimName = "a_hold_misc.Halftrack";
				}
				MyPassengerTwo.bInitializeAnimation = false;
			}
		}
	}

	if (Driver == self)  // is this Halftrack driven by AI?
	{
		Num_Passengers = 0;
		Num_Dead_Passengers = 0;

		if (MyGunner != None)
		{
			Num_Passengers++;
			if (MyGunner.Health <= 0)
				Num_Dead_Passengers++;
		}

		if (MyPassengerOne != None)
		{
			Num_Passengers++;
			if (MyPassengerOne.Health <= 0)
				Num_Dead_Passengers++;
		}

		if (MyPassengerTwo != None)
		{
			Num_Passengers++;
			if (MyPassengerTwo.Health <= 0)
				Num_Dead_Passengers++;
		}

		if (Num_Passengers == 0)  // no passengers? (everybody has dismounted)...
		{
			Throttle = 0.0f;
			Steering = 0.0f;
			Driver = None;  // stop the Halftrack from driving...

			AmbientSound = None;  // kill any engine idle or driving sounds...
			if (MyBulletListener != None)
				MyBulletListener.AmbientSound = None;
		}
		else if (Num_Passengers == Num_Dead_Passengers)  // all passengers are dead?
		{
			Throttle = 0.0f;
			Steering = 0.0f;
			Driver = None;  // stop the Halftrack from driving...

			AmbientSound = None;  // kill any engine idle or driving sounds...
			if (MyBulletListener != None)
				MyBulletListener.AmbientSound = None;
		}
	}
}

function AttachGunner()
{
	local vector RotX, RotY, RotZ;
	local vector BoneLoc;
	local class<gbxAIController> MindClass;
	local gbxAIController NewMind;
	local MeshAnimation	aMeshAnim;

	if (MyGunner == None)
		return;

    GetAxes(Rotation,RotX,RotY,RotZ);

	BoneLoc = GetBoneCoords('mg42_vertical').origin;

	// spawn the MG42 weapon (hidden) that will actually fire the bullets...
	MyMG = spawn(class'WeapDEHalftrackMG42_', self,, BoneLoc + WeapMGOffset.X * RotX + WeapMGOffset.Y * RotY + WeapMGOffset.Z * RotZ);

	if (MyMG == None)
	{
		Log(name $ ".AttachGunner() - Failed to spawn WeapDEHalftrackMG42_ weapon!!!");
		return;
	}

	MyMG.SetBase(self);

	MyMG.bIgnoreSuppression = bIgnoreSuppression;
	MyMG.bUseShotProtection = bUseShotProtection;
	MyMG.Zone1OuterRadius = Zone1OuterRadius;
	MyMG.Zone2OuterRadius = Zone2OuterRadius;
	MyMG.Zone3OuterRadius = Zone3OuterRadius;
	MyMG.NoShotProtectionDist = NoShotProtectionDist;
	MyMG.ShotProtectionCosTheta = ShotProtectionCosTheta;
	MyMG.EnemyTooCloseDist = EnemyTooCloseDist;

	// unlike the MG42Factory code, you HAVE to spawn the Mind first, THEN manually attach the weapon since
	// the Mind will try to switch to the "best" weapon in the Inventory (which is usually only the K98)...
	MindClass = class<gbxAIController>( DynamicLoadObject( "gbxAI.MindHalftrackMG42Gunner", class'Class' ) );

	NewMind = gbxAIController( MyGunner.Controller ).ChangeMind( MindClass );

	NewMind.StartJob( Job_MG42_Gunner );

	NewMind.SetVehicle( self );

	aMeshAnim = MeshAnimation( DynamicLoadObject( "a_hold_misc.Halftrack", class'MeshAnimation' ) );
	if ( aMeshAnim != None )
	{
		if (MyGunner.LinkSkelAnim( aMeshAnim ))
		{
			MyGunner.MeshAnim = aMeshAnim;
			MyGunner.CurMeshAnimName = "a_hold_misc.Halftrack";
		}
		MyGunner.bInitializeAnimation = false;
	}

	MyGunner.PrepareToMount();

	MyGunner.bIsManningTurret = true;	

	MyMG.CompleteMount( MyGunner );

	MyGunner.StopLookAt(true, false, true);
	MyGunner.ResetLookAtImmediate(true, false, true);

	MyGunner.StopTransitioning();

	MyGunner.Velocity = Vect(0,0,0);
	MyGunner.Acceleration = Vect(0,0,0);
		
	MyGunner.bInterpolating = false;	

	MyGunner.Turret = MyMG;
}

function TakeDamage(int Damage, Pawn instigatedBy, Vector Hitlocation, Vector Momentum, class<DamageType> DamageType, optional name HitBoxName)
{
	// don't take any damage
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

function bool IsTank() 
{ 
	return false; 
}

simulated function Tick(float DeltaTime)
{
	local float LinTurnSpeed;
    local KRigidBodyState BodyState;
	local vector ground_velocity;
	local float ground_speed;

	Super(gbxTreadCraft).Tick(DeltaTime);

	if ( !bTracksSetUp && (Level.NetMode != NM_DedicatedServer) )
	{
		SetupTracks();
		bTracksSetUp = true;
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

	UpdateWheels(DeltaTime);

	if ( LeftTrackPanner != None )
		LeftTrackPanner.PanRate = TrackAvgVel[0] / TrackVelocityScale;

	if ( RightTrackPanner != None )
		RightTrackPanner.PanRate = TrackAvgVel[1] / TrackVelocityScale;

	if ((TrackDustEmitterClass != None) && (fMakeDustTime < Level.TimeSeconds))
	{
		if (VSize(ground_velocity) > 100.0f)
		{
			fMakeDustTime = Level.TimeSeconds + 0.3f + (FRand() * 0.4f);

			spawn(TrackDustEmitterClass, self,, Location, Rotation);
		}
	}

	if (bDismountPassengers)
	{
		if ((MyGunner != None) && (MyGunner.Health > 0) && (MyGunner.Controller != None) && (!bGunnerDismounted) && (GunnerDismountTime <= Level.TimeSeconds))
		{
			bGunnerDismounted = true;
			MyGunner.Controller.Trigger(self, None);  // start dismount, then change Minds
			MyGunner = None;
		}

		if ((MyPassengerOne != None) && (MyPassengerOne.Health > 0) && (MyPassengerOne.Controller != None) && (!bPassengerOneDismounted) && (PassengerOneDismountTime <= Level.TimeSeconds))
		{
			bPassengerOneDismounted = true;
			MyPassengerOne.Controller.Trigger(self, None);  // start dismount, then change Minds
			MyPassengerOne = None;
		}

		if ((MyPassengerTwo != None) && (MyPassengerTwo.Health > 0) && (MyPassengerTwo.Controller != None) && (!bPassengerTwoDismounted) && (PassengerTwoDismountTime <= Level.TimeSeconds))
		{
			bPassengerTwoDismounted = true;
			MyPassengerTwo.Controller.Trigger(self, None);  // start dismount, then change Minds
			MyPassengerTwo = None;
		}
	}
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
		AnimBlendParams(HT_NINEPOINT_CHANNEL2, BlendAlpha2, 0.0f, 0);
	}
	if (BlendAlpha1 > 0.01) {
		AnimBlendParams(HT_NINEPOINT_CHANNEL1, BlendAlpha1, 0.0f, 0);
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
		LoopAnim(CurNinePointAnim1, 1.0, 0.1, HT_NINEPOINT_CHANNEL1);
	}

	// Play the new Dir2 animation if it has changed.
	if (Dir2Anim != CurNinePointAnim2) {
		CurNinePointAnim2 = Dir2Anim;
		LoopAnim(CurNinePointAnim2, 1.0, 0.1, HT_NINEPOINT_CHANNEL2);
	}
}

simulated event bool TargetFriendly( Vector aHitLoc, Pawn SourcePawn, bool bFiring )
{
	// anyone can shoot us!
	return false;
}

function Trigger( actor Other, Pawn EventInstigator )
{
	local float delay;

	bDismountPassengers = true;

	GunnerDismountTime = Level.TimeSeconds;
	delay = FRand() * 1.0f;
	PassengerOneDismountTime = Level.TimeSeconds + delay;
	PassengerTwoDismountTime = Level.TimeSeconds + (1.0f - delay);
}


defaultproperties
{
	DrawType=DT_Mesh
	Mesh=None  // use DymamicLoadObject instead
	EditorMeshName="k_vehicle_de.de_halftrack"
    Physics=PHYS_None

	Health=4
	CollisionHeight=2.0
	CollisionRadius=2.0
	VehicleCollisionHeight=100.0
	VehicleCollisionRadius=280.0
	bTurnInPlace=false
	bCanStrafe=false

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

	EngineIdleSoundName="V_TANK_STUART.IDLE"
	DrivingSoundName="V_TANK_STUART.DRIVING_LOOP"

	// tank driving max pitch speed
	MaxPitchSpeed=200.0

	Begin Object Class=SVehicleWheel Name=HT_LFWheel
		BoneName="tire_left"
		BoneRollAxis=AXIS_Z
		BoneSteerAxis=AXIS_Y
		BoneOffset=(X=0.0,Y=0.0,Z=0.0)
		WheelRadius=35
		bPoweredWheel=False
		bInvertRollDirection=False
		SteerType=VST_Steered
		SupportBoneAxis=AXIS_X
		SupportBoneName="left_strut"
		SuspensionTravel=0.0
		SuspensionOffset=0.0
		SuspensionMaxRenderTravel=0.0
		PenScale=0.3
		PenOffset=0.01
		Softness=0.01
		Restitution=0.1
		Adhesion=0.0
		LongFriction=0.9
		LatFriction=0.9
		LongSlip=0.001
		LatSlip=0.005
	End Object
	Wheels(0)=SVehicleWheel'HT_LFWheel'

	Begin Object Class=SVehicleWheel Name=HT_RFWheel
		BoneName="tire_right"
		BoneRollAxis=AXIS_Z
		BoneSteerAxis=AXIS_Y
		BoneOffset=(X=0.0,Y=0.0,Z=0.0)
		WheelRadius=35
		bPoweredWheel=False
		bInvertRollDirection=False
		SteerType=VST_Steered
		SupportBoneAxis=AXIS_X
		SupportBoneName="right_strut"
		SuspensionTravel=0.0
		SuspensionOffset=0.0
		SuspensionMaxRenderTravel=0.0
		PenScale=0.3
		PenOffset=0.01
		Softness=0.01
		Restitution=0.1
		Adhesion=0.0
		LongFriction=0.9
		LatFriction=0.9
		LongSlip=0.001
		LatSlip=0.005
	End Object
	Wheels(1)=SVehicleWheel'HT_RFWheel'

	// thruster positions left to right, front to back...
	Thrusters(0)=(BoneName="left_track_1",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=5.0,SuspensionTravelRate=80.0,NumWheels=3,WheelIndexes[0]=0,WheelIndexes[1]=2,WheelIndexes[2]=4)
	Thrusters(1)=(BoneName="right_track_1",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=5.0,SuspensionTravelRate=80.0,NumWheels=3,WheelIndexes[0]=1,WheelIndexes[1]=3,WheelIndexes[2]=5)
	Thrusters(2)=(BoneName="left_track_2",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=5.0,SuspensionTravelRate=80.0,NumWheels=2,WheelIndexes[0]=6,WheelIndexes[1]=8)
	Thrusters(3)=(BoneName="right_track_2",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=5.0,SuspensionTravelRate=80.0,NumWheels=2,WheelIndexes[0]=7,WheelIndexes[1]=9)
	Thrusters(4)=(BoneName="left_track_3",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=5.0,SuspensionTravelRate=80.0,NumWheels=2,WheelIndexes[0]=10,WheelIndexes[1]=12)
	Thrusters(5)=(BoneName="right_track_3",ThrusterOffset=42.0,bHasSuspension=true,SuspensionTravel=5.0,SuspensionTravelRate=80.0,NumWheels=2,WheelIndexes[0]=11,WheelIndexes[1]=13)
	Thrusters(6)=(BoneName="left_track_4",ThrusterOffset=42.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=14)
	Thrusters(7)=(BoneName="right_track_4",ThrusterOffset=42.0,bHasSuspension=false,NumWheels=1,WheelIndexes[0]=15)

	// wheels left then right, front to back...
	TrackWheels(0)=(TrackIndex=0,WheelRadius=30.0,WheelBoneName="left_wheel_1",bHasSuspension=false)
	TrackWheels(1)=(TrackIndex=1,WheelRadius=30.0,WheelBoneName="right_wheel_1",bHasSuspension=false)
	TrackWheels(2)=(TrackIndex=0,WheelRadius=30.0,WheelBoneName="left_wheel_2",bHasSuspension=true)
	TrackWheels(3)=(TrackIndex=1,WheelRadius=30.0,WheelBoneName="right_wheel_2",bHasSuspension=true)
	TrackWheels(4)=(TrackIndex=0,WheelRadius=30.0,WheelBoneName="left_wheel_3",bHasSuspension=true)
	TrackWheels(5)=(TrackIndex=1,WheelRadius=30.0,WheelBoneName="right_wheel_3",bHasSuspension=true)
	TrackWheels(6)=(TrackIndex=0,WheelRadius=30.0,WheelBoneName="left_wheel_4",bHasSuspension=true)
	TrackWheels(7)=(TrackIndex=1,WheelRadius=30.0,WheelBoneName="right_wheel_4",bHasSuspension=true)
	TrackWheels(8)=(TrackIndex=0,WheelRadius=30.0,WheelBoneName="left_wheel_5",bHasSuspension=true)
	TrackWheels(9)=(TrackIndex=1,WheelRadius=30.0,WheelBoneName="right_wheel_5",bHasSuspension=true)
	TrackWheels(10)=(TrackIndex=0,WheelRadius=30.0,WheelBoneName="left_wheel_6",bHasSuspension=true)
	TrackWheels(11)=(TrackIndex=1,WheelRadius=30.0,WheelBoneName="right_wheel_6",bHasSuspension=true)
	TrackWheels(12)=(TrackIndex=0,WheelRadius=30.0,WheelBoneName="left_wheel_7",bHasSuspension=true)
	TrackWheels(13)=(TrackIndex=1,WheelRadius=30.0,WheelBoneName="right_wheel_7",bHasSuspension=true)
	TrackWheels(14)=(TrackIndex=0,WheelRadius=30.0,WheelBoneName="left_wheel_8",bHasSuspension=false)
	TrackWheels(15)=(TrackIndex=1,WheelRadius=30.0,WheelBoneName="right_wheel_8",bHasSuspension=false)

	HoverSoftness=0.05
	HoverPenScale=1.5
	HoverCheckDist=65

	UprightStiffness=500
	UprightDamping=300

	MaxThrust=75.0	// max speed in decimeters per second (0.1 * centimeters per second)

	SteerSpeed=160.0
	MaxSteerAngle=25.0
	FTScale=100.0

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

	PawnTeam=TEAM_Germany

	TrackDustEmitterClass=class'TankStuartTrackDust'

	VehicleShadowDrawScale = 5

	bFriendlyFireListen=true
	ScriptedViewBoneName="chassis"
	ScriptedViewOffset=(X=0,Y=0,Z=180.0f)

	WeapMGOffset=(X=-20,Y=0,Z=10)

	// Nine-point blending animations.
	ForwardDownAnim=mg42_forward_down
	ForwardLevelAnim=mg42_forward_level
	ForwardUpAnim=mg42_forward_up
	LeftDownAnim=mg42_left_down
	LeftLevelAnim=mg42_left_level
	LeftUpAnim=mg42_left_up
	RightDownAnim=mg42_right_down
	RightLevelAnim=mg42_right_level
	RightUpAnim=mg42_right_up

	bIgnoreSuppression=true;
	bUseShotProtection=true;
	Zone1OuterRadius=2000.0
	Zone2OuterRadius=2500.0
	Zone3OuterRadius=3000.0
	NoShotProtectionDist=1000.0
	ShotProtectionCosTheta=0.7071
	EnemyTooCloseDist=1000.0

	bGunnerDismountsWhenFlanked=true

	PassengerOneOffset=(X=-127,Y=0,Z=30)
	PassengerTwoOffset=(X=-195,Y=0,Z=30)
}
