class WeapDEPAK88_ extends TurretWeapon;

//---------------------------------------------------------
//	Variables
//---------------------------------------------------------
var Actor	TargetActor;		// If this is None, the controller will assign random targets.
var	Name	GunBone, CoGunBone, HorizCrankBone, VertCrankBone;
var Name	GunnerAttach, FuseSetterAttach;
var Name	GunnerToDraft, FuseSetterToDraft, LoaderToDraft, SpotterToDraft;
var Name	DeathEvent;
var float	YawRotSpeed, PitchRotSpeed;
var float	NextCrewCheckTime;
var float	CrewCheckInterval;
var int		TotalShots;
var int		NumShotsSoFar;
var int		PlayerDownTime;	//NAC: this is used to give the player a little bit more time to move after he has been knocked on his ass.
var float	TimeBetweenShots;
var float	OffsetFromTarget;
var float	PlayerHitTimer;
var float	LoaderNoShotProtectionDist;

//sounds
var Sound	GunFireSound;
var string	GunFireSoundName;
var Sound	TurretRotatingSound;  // turret rotating sound is looped
var string	TurretRotatingSoundName;
var int		TurretRotatingSoundHandle;
var Sound	TurretStopSound;
var string	TurretStopSoundName;
var Sound	SteamSound;
var string	SteamSoundName;


var int		GunnerAimOffset;
var int		CurBaseYaw, CurGunPitch, PitchOffset;
var int		MaxPitch,MinPitch;
var int		MaxYawDelta, MaxPitchDeltaDown, MaxPitchDeltaUp;
var bool	bDontRecruit;
var bool	bCrewHasBeenDrafted;
var bool	bGunIsLoaded;
var bool	bNoFuseSetter;
var bool	bTurningLeft, bTurningRight, bTurningUp, bTurningDown, bIsTurning, bWasFiring;
var Rotator	DesiredRot, LastRequestedRot;
var gbxPawn	Gunner, FuseSetter, Loader, Spotter;
var Vector	GunnerOffset, FuseSetterOffset;
//var PAK88BrokenTurret BrokenTurret;

var Name					DismountEvent;
var Actor	LoaderRef;  //A reference point for the loader to move to 
var Actor	BarrelCollision1,BarrelCollision2,BarrelCollision3;  //HACK for collision on the Barrel of this gun

var const int		HorizRotChannel, VertRotChannel;

var enum ELoaderSide
{
	Loader_Left,
	Loader_Right

} LastSideToReload;

//---------------------------------------------------------
//	PostNetBeginPlay
//---------------------------------------------------------
function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	GiveAmmo(0);

	Mesh = Mesh(DynamicLoadObject("k_prop.de_88flak", class'Mesh'));
	LinkMesh( Mesh );
	CreateSounds();
	SetUpLoaderReference();
	SetUpBarrelCollision();
	DesiredRot = Rotation;
	PlayAnim( 'Idle' );	
}


simulated function CreateSounds()
{
	if ( GunFireSoundName != "" )
		GunFireSound = Sound( DynamicLoadObject( GunFireSoundName, class'Sound' ) );
	if ( TurretRotatingSoundName != "" )
		TurretRotatingSound = Sound( DynamicLoadObject( TurretRotatingSoundName, class'Sound' ) );
	if ( TurretStopSoundName != "" )
		TurretStopSound = Sound( DynamicLoadObject( TurretStopSoundName, class'Sound' ) );
	if ( SteamSoundName != "" )
		SteamSound = Sound( DynamicLoadObject( SteamSoundName, class'Sound' ) );
}


function SetUpLoaderReference()
{
	local vector LoaderRefOffset;

	LoaderRefOffset.X = 700.0; //700
	LoaderRefOffset.Y = 0.0;
	LoaderRefOffset.Z = 60.0;
	LoaderRef = spawn(class'gbxDummyObject');
	LoaderRef.bHidden=false;
	LoaderRef.SetBase( None );
	LoaderRef.SetPhysics( PHYS_None );
	AttachToBone( LoaderRef, 'Barrel_01' );		
	LoaderRef.SetRelativeRotation( Rot( 0,32768,16384 ) );
	LoaderRef.SetRelativeLocation( LoaderRefOffset );
}


function SetUpBarrelCollision()
{
	local vector BarrelOffset;

	BarrelOffset.X = 50.0; 
	BarrelOffset.Y = 0.0;
	BarrelOffset.Z = 0.0;
	BarrelCollision1 = spawn(class'gbxDummyObject');
	BarrelCollision1.bHidden=false;
	BarrelCollision1.SetBase( None );
	BarrelCollision1.SetPhysics( PHYS_None );
	AttachToBone( BarrelCollision1, 'Barrel_01' );		
	BarrelCollision1.SetRelativeRotation( Rot( 0,32768,16384 ) );
	BarrelCollision1.SetCollision(true,true,true);
	BarrelCollision1.SetCollisionSize(50.0,10.0);
	BarrelCollision1.SetRelativeLocation( BarrelOffset );


	BarrelOffset.X = 150.0; 
	BarrelCollision2 = spawn(class'gbxDummyObject');
	BarrelCollision2.bHidden=false;
	BarrelCollision2.SetBase( None );
	BarrelCollision2.SetPhysics( PHYS_None );
	AttachToBone( BarrelCollision2, 'Barrel_01' );		
	BarrelCollision2.SetRelativeRotation( Rot( 0,32768,16384 ) );
	BarrelCollision2.SetCollision(true,true,true);
	BarrelCollision2.SetCollisionSize(50.0,10.0);
	BarrelCollision2.SetRelativeLocation( BarrelOffset );


	BarrelOffset.X = 250.0; 
	BarrelCollision3 = spawn(class'gbxDummyObject');
	BarrelCollision3.bHidden=false;
	BarrelCollision3.SetBase( None );
	BarrelCollision3.SetPhysics( PHYS_None );
	AttachToBone( BarrelCollision3, 'Barrel_01' );		
	BarrelCollision3.SetRelativeRotation( Rot( 0,32768,16384 ) );
	BarrelCollision3.SetCollision(true,true,true);
	BarrelCollision3.SetCollisionSize(50.0,10.0);
	BarrelCollision3.SetRelativeLocation( BarrelOffset );
}
//---------------------------------------------------------
//	IsAntiAir
//---------------------------------------------------------
function bool IsPak88() 
{ 
	return true; 
}

//---------------------------------------------------------
//	GetBracingAnim
//---------------------------------------------------------
// TBD: Get rid of this ugly function - move animation names into ItemPawnAnimInfo.
function Name GetBracingAnim( gbxPawn Loader )
{
	if ( Loader == FuseSetter )
		return 'de_88_fuse_setter_idle';
	else if (Loader == Spotter)
		return 'de_88_spotter_standing_idle';
	else
		return '';
}

//---------------------------------------------------------
//	SetTargetActor
//---------------------------------------------------------
function SetTargetActor( Actor NewTargetActor )
{
	TargetActor = NewTargetActor;
}

//---------------------------------------------------------
//	GetTargetActor
//---------------------------------------------------------
function Actor GetTargetActor()
{

	return TargetActor;	// May be None.
}

//---------------------------------------------------------
//	GetRotDelta
//---------------------------------------------------------
function GetRotDelta( int Requested, int Center, out int Diff, out int RightOfCenter )
{
	local bool bIsNegative, bDidSubtract;

	Requested = Requested & 65535;
	Center = Center & 65535;

	Diff = Requested - Center;
	bIsNegative = ( Diff < 0 );
	Diff = abs( Diff );

	if ( Diff > 32767 )
	{
		Diff = 65535 - Diff;
		bDidSubtract = true;
	}
	if ( ( bDidSubtract && !bIsNegative ) || ( !bDidSubtract && bIsNegative ) )
	{
		RightOfCenter = 0;
	}
	else if ( ( !bDidSubtract && !bIsNegative ) || ( bDidSubtract && bIsNegative ) )
	{
		RightOfCenter = 1;
	}
}

//---------------------------------------------------------
//	FaceRotation
//---------------------------------------------------------
function FaceRotation( Rotator Rot )
{
		local int Diff, RightOfCenter;

	if ( bHasBlownUp )
		return;

	if (TargetActor == None)  //if there is no target to rotate to, don't rotate!
		return;

	Rot.Pitch = Rot.Pitch & 65535;
	Rot.Yaw = Rot.Yaw & 65535;

	// Make sure the requested pitch and yaw do not go outside the bounds of the weapon.
	GetRotDelta( Rot.Pitch, Rotation.Pitch, Diff, RightOfCenter );
	if ( RightOfCenter == 1 && Diff > MaxPitchDeltaUp )
	{
		Rot.Pitch = ( Rotation.Pitch + MaxPitchDeltaUp ) & 65535;
	}
	else if ( RightOfCenter == 0 && Diff > MaxPitchDeltaDown )
	{
		Rot.Pitch = ( Rotation.Pitch - MaxPitchDeltaDown ) & 65535;
	}	


	DesiredRot = Rot;	
	DesiredRot.Pitch *= -1;		// Because at pitch=0, the gun may not actually be pointing horizontally	

	DesiredRot.Pitch = DesiredRot.Pitch & 65535;
	DesiredRot.Yaw = DesiredRot.Yaw & 65535;
}

//---------------------------------------------------------
//	GetAdjustedRotation
//---------------------------------------------------------
function int GetAdjustedRotation( int CurPosition, int DesiredPosition, float Speed, float DeltaTime, out int bRotatingLeft )
{
	local int Diff, NewPos, Offset;
	local bool bIsNegative, bDidSubtract, bSnap;
	local float AdjustedSpeed;

	Diff = DesiredPosition - CurPosition;
	bIsNegative = ( Diff < 0 );

	Diff = abs( Diff );

	if ( Diff > 32767)
	{
		Diff = 65536 - Diff;
		bDidSubtract = true;
	}

	AdjustedSpeed = Speed;
	Offset = AdjustedSpeed*DeltaTime;
	if ( Offset >= Diff )
	{
		do
		{
			AdjustedSpeed *= 0.75;
			Offset = AdjustedSpeed*DeltaTime;
		}
		until( AdjustedSpeed < 0.25*Speed || Offset <= Diff );
		
		if ( Offset >= Diff )
		{
			bSnap = true;
		}
	}
	
	if ( ( bDidSubtract && bIsNegative ) || ( !bDidSubtract && !bIsNegative ) )
	{
		if ( bSnap )
			NewPos = DesiredPosition;
		else
			NewPos = (CurPosition + Offset ) & 65535;
		
		bRotatingLeft = 0;
	}
	else
	{
		if ( bSnap )
			NewPos = DesiredPosition;
		else
			NewPos = (CurPosition - Offset ) & 65535;

		bRotatingLeft = 1;
	}

	return NewPos;	
}

//---------------------------------------------------------
//	PawnIsInCrew
//---------------------------------------------------------
function bool PawnIsInCrew( Pawn P ) 
{ 
	return P == Gunner || P == FuseSetter || P == Spotter || P == Loader;
}

//---------------------------------------------------------
//	DraftCrew
//---------------------------------------------------------
function DraftCrew()
{
	local gbxPawn aDraftee;
	local class<gbxAIController> MindClass;
	local int index;
	local MeshAnimation	aMeshAnim;
	local gbxAIController NewMind;
	
	ForEach DynamicActors(class'gbxPawn', aDraftee )
	{
		if ( aDraftee.Tag == GunnerToDraft && Gunner == None )
		{
			Gunner = aDraftee;

			//clear out all of the animation queues
			Gunner.FlushAnimQueueChannel( 0 );
			for (index=1; index <= 16; index++)
				Gunner.FlushAnimQueueChannel( index, false, true );

			MindClass = class<gbxAIController>( DynamicLoadObject( "gbxAI.MindPAK88Gunner", class'Class' ) );
			Gunner.CrewTurret( Self, MindClass, Job_PAK88_Gunner );
		}
		else if ( aDraftee.Tag == FuseSetterToDraft && FuseSetter == None && !bNoFuseSetter )
		{
			FuseSetter = aDraftee;
			MindClass = class<gbxAIController>( DynamicLoadObject( "gbxAI.MindPAK88FuseSetter", class'Class' ) );
			//clear out all of the animation queues
			FuseSetter.FlushAnimQueueChannel( 0 );
			for (index=1; index <= 16; index++)
				FuseSetter.FlushAnimQueueChannel( index, false, true );
	                FuseSetter.CrewTurret( Self, MindClass, Job_PAK88_FuseSetter );
		}
		else if ( aDraftee.Tag == LoaderToDraft && Loader == None  )
		{

			Loader = aDraftee;

			Loader.SetBase(None);
			Loader.bHardAttach = true;
			Loader.SetBase(self);

			MindClass = class<gbxAIController>( DynamicLoadObject( "gbxAI.MindPAK88Loader", class'Class' ) );

			if( Loader != None && !Loader.IsDead() )
			{
				aMeshAnim = MeshAnimation(DynamicLoadObject("a_hold_misc.88",class'MeshAnimation'));
				if (aMeshAnim != None)
				{
					if(Loader.LinkSkelAnim(aMeshAnim))
					{
						Loader.MeshAnim = aMeshAnim;
						Loader.CurMeshAnimName = "a_hold_misc.88";
					}
					Loader.bInitializeAnimation = false;
				}
			}

			Loader.SetWeapon(None);

			Loader.CrewTurret( Self, MindClass, Job_PAK88_Loader );

			Loader.SetPhysics(PHYS_FALLING);

		}
		else if ( aDraftee.Tag == SpotterToDraft && Spotter == None  )
		{
			Spotter = aDraftee;

			Spotter.SetBase(None);
			Spotter.bHardAttach = true;
			Spotter.SetBase(self);

			MindClass = class<gbxAIController>( DynamicLoadObject( "gbxAI.MindPAK88Spotter", class'Class' ) );

			NewMind = gbxAIController( Spotter.Controller ).ChangeMind( MindClass );

			if( Spotter != None && !Spotter.IsDead() )
			{
				aMeshAnim = MeshAnimation(DynamicLoadObject("a_hold_misc.88",class'MeshAnimation'));
				if (aMeshAnim != None)
				{
					if(Spotter.LinkSkelAnim(aMeshAnim))
					{
						Spotter.MeshAnim = aMeshAnim;
						Spotter.CurMeshAnimName = "a_hold_misc.88";
					}
					Spotter.bInitializeAnimation = false;
				}
			}

			Spotter.SetWeapon(None);

			Spotter.SetPhysics(PHYS_FALLING);
			gbxAIController( Spotter.Controller ).StartJob();
		}
	}


	if ( Gunner != None )
	{
		if (Spotter==None)
			Gunner.MyUnit.MemberGainedMachineGun(Gunner);  //OK, he doesn't have an MG, but he's got a Frickin 88....we want suppression to behave the same way if there is no spotter.
		bCrewHasBeenDrafted = true;
	}


}

//---------------------------------------------------------
//	GetFireRotation
//---------------------------------------------------------
function Rotator GetFireRotation()
{
	local Rotator Temp;
	Temp.Pitch = CurGunPitch;
	Temp.Pitch = (Temp.Pitch *-1 ) & 65535;
	Temp.Yaw = CurBaseYaw + GunnerAimOffset;
	return Temp;
}

//---------------------------------------------------------
//	SetPlayerHitTimer
//---------------------------------------------------------
function SetPlayerHitTimer(float time)
{
	PlayerHitTimer = time;

}

//---------------------------------------------------------
//	OKToFire
//---------------------------------------------------------
simulated function bool OKToFire()
{

	if(TargetActor == Level.GetLocalPlayerController().Pawn )  //if we are shooting at the player, he is close enough to fire at, and we've given him time to get up if shot at before, ok the shot
	{
		//log("**************PLAYER SHOT AT TIME DIFF:"$(Level.TimeSeconds - PlayerHitTimer),'NAC');
		if( (Level.TimeSeconds - PlayerHitTimer) < PlayerDownTime)
		{
			// since we haven't given the player time to get up, do nothing.
			return false;
		}
		return true;
	}
	return true;
}



//---------------------------------------------------------
//	GetViewOrigin
//---------------------------------------------------------
function Vector GetViewOrigin()
{
	if ( Gunner != None )
		return Gunner.Location;
}

//---------------------------------------------------------
//	Tick
//---------------------------------------------------------
function Tick( float DeltaTime )
{
	local Rotator BaseRot, GunRot;
	local int RotatingLeft, RotatingUp;

	Super.Tick( DeltaTime );

	if ( bHasBlownUp )
	{
		//overwrite the idle animation with the broken one
		PlayAnim( 'Idle_broken', 1.0, 0.0 );

		//NAC:if the crew has been drafted and the gun has blown up, make sure the crew members abandon ship!
		if (bCrewHasBeenDrafted)
		{
			if (Gunner !=None)
				ForceCrewDismount();
			if (Loader != None)
				ForceCrewDismount();
			if (Spotter != None)
				ForceCrewDismount();
			if (FuseSetter != None)
				ForceCrewDismount();
		}
		return;
	}

	// Make sure that this weapon is manned.
	//if ( !bCrewHasBeenDrafted )
	//{
	if ( !bDontRecruit && !bCrewHasBeenDrafted && Level.TimeSeconds > NextCrewCheckTime )
	{
		NextCrewCheckTime = Level.TimeSeconds + CrewCheckInterval;
		DraftCrew();		
	}

	if ( Gunner == None )
	{
		//NAC:if the crew has been drafted and there is no Gunner, make sure the other crew members abandon ship!
		if (bCrewHasBeenDrafted)
	{
		if (Loader != None)
				ForceCrewDismount();
		if (Spotter != None)
				ForceCrewDismount();
		if (FuseSetter != None)
				ForceCrewDismount();
		}
		return;
	}

	bTurningLeft = false;
	bTurningRight = false;
	bTurningUp = false;
	bTurningDown = false;
	
	// Determine which direction (if any) the weapon is turning.
	if ( abs( DesiredRot.Yaw - CurBaseYaw ) > 0 )
	{		
		CurBaseYaw = GetAdjustedRotation( CurBaseYaw, DesiredRot.Yaw, YawRotSpeed, DeltaTime, RotatingLeft );
		BaseRot.Pitch = Rotation.Yaw-CurBaseYaw - GunnerAimOffset;	// Yes, I must use the pitch component to yaw the base.  Confusing, isn't it?
		SetBoneRotation( GunBone, BaseRot, 1.0 );
		
		if ( RotatingLeft == 1 )
		{
			bTurningLeft = true;
		}
		else
		{
			bTurningRight = true;
		}
	}
	if ( abs( DesiredRot.Pitch - CurGunPitch ) > 0 )
	{
		CurGunPitch = GetAdjustedRotation( CurGunPitch, DesiredRot.Pitch, PitchRotSpeed, DeltaTime, RotatingUp );
		GunRot.Yaw = CurGunPitch & 65535;
		SetBoneRotation( CoGunBone, GunRot, 1.0 );
		
		if ( RotatingUp == 1 )
			bTurningUp = true;
		else
			bTurningDown = true;
	}	
	
	// Play the appropriate hand-cranking animation if the weapon is turning.
	if ( bTurningLeft )
	{		
		PlayCrankAnimations( 'de_88_gunner_cranking' );
	}
	else if ( bTurningRight )
	{		
		PlayCrankAnimations( 'de_88_gunner_cranking' );
	}
	else if ( bTurningUp )
	{
		PlayCrankAnimations( 'de_88_gunner_cranking' );
	}
	else if ( bTurningDown )
	{
		PlayCrankAnimations( 'de_88_gunner_cranking' );
	}
	else
		StopRotatingAction('de_88_gunner_idle');

	if ( !FireMode[0].bIsFiring && bWasFiring )
	{
		//Self.LoopAnim( 'Idle', 1.0, 0.25 );
		gbxAIController( Gunner.Controller ).NotifyStopFiring();
		if (!bNoFuseSetter)
		gbxAIController( FuseSetter.Controller ).NotifyStopFiring();
		bWasFiring = false;
	}
}

//---------------------------------------------------------
//	PlayCrankAnimations
//---------------------------------------------------------
simulated function PlayCrankAnimations( Name GunnerAnim )
{

		Gunner.AddAnimToQueue( GunnerAnim, 96.0, true, false,, 2.0, 0.30 );
		if (TurretRotatingSoundHandle < 0 )
		{
			TurretRotatingSoundHandle = PlaySound( TurretRotatingSound, SLOT_NONE, TransientSoundVolume,,,,false);
		}
		bIsTurning = true;
}

//---------------------------------------------------------
//	StopRotatingAction
//---------------------------------------------------------
simulated function StopRotatingAction( Name GunnerAnim )
{

		Gunner.AnimEnd(0);
		Gunner.AddAnimToQueue( 'de_88_gunner_idle', 96.0, true, false,, 2.0, 0.15 );
		if (TurretRotatingSoundHandle >= 0)
		{
			StopSound( TurretRotatingSoundHandle );
			TurretRotatingSoundHandle = -1;
			PlaySound( TurretStopSound, SLOT_NONE, TransientSoundVolume,,,,false);

		}
		bIsTurning = false;	
}



//---------------------------------------------------------
//	PlayFiring
//---------------------------------------------------------
simulated function PlayFiring()
{
	local name AnimName;
	local float AnimFrame, AnimRate;	

	Gunner.GetAnimParams( 0, AnimName, AnimFrame, AnimRate );

	gbxAIController( Gunner.Controller ).NotifyBeginFiring();
	if (!bNoFuseSetter)
	gbxAIController( FuseSetter.Controller ).NotifyBeginFiring();
	Loader.Controller.GotoState('Reloading');

	PlaySound( GunFireSound, SLOT_NONE, TransientSoundVolume,,,,false);
	SetTimer( 0.2, false );
	bWasFiring = true;

}

//---------------------------------------------------------
//	Timer
//---------------------------------------------------------
function Timer()
{
	if ( bHasBlownUp )		//If the timer was set before a dismount it will fire again.  
	{
		SetTimer( 0.0, false );
		return;
	}

	Super.Timer();
}

//---------------------------------------------------------
//	CompleteMount
//---------------------------------------------------------
function CompleteMount( gbxPawn gbxP )
{
	if ( gbxP == Gunner )
	{
		Gunner.SetBase( None );
		Gunner.SetPhysics( PHYS_None );
		AttachToBone( Gunner, GunnerAttach );		
		Gunner.SetRelativeRotation( Rot( 0,32768,16384 ) );
		Gunner.SetRelativeLocation( GunnerOffset );
		Gunner.FlushAnimQueueChannel( 0,, true );
		Gunner.StopAnimating();
		Gunner.LoadMountAnimations( Mount_MountPak88Gunner );
		Gunner.bDoTorsoTwist = false;
		Gunner.SetWeapon( Self );

		Instigator = Gunner;
		if ( Ammo[0] != None )
			Ammo[0].Instigator = Instigator;
		if ( FireMode[0] != None )
			FireMode[0].Instigator = Instigator;
		if ( ThirdPersonActor != None )
			ThirdPersonActor.Instigator = Instigator;

	}
	else if ( gbxP == FuseSetter )
	{
		FuseSetter.SetBase( None );
		FuseSetter.SetPhysics( PHYS_None );
		AttachToBone( FuseSetter, FuseSetterAttach );
		FuseSetter.SetRelativeRotation( Rot( 28900,32768,16384 ) );
		FuseSetter.SetRelativeLocation( FuseSetterOffset );
		FuseSetter.FlushAnimQueueChannel( 0,, true );
		FuseSetter.StopAnimating();
		FuseSetter.LoadMountAnimations( Mount_MountPak88FuseSetter );
		FuseSetter.bDoTorsoTwist = false;
		FuseSetter.SetWeapon( None );
	}


	else if ( gbxP == Loader )
	{
		Loader.SetBase( None );
		Loader.SetPhysics( PHYS_FALLING );
		Loader.FlushAnimQueueChannel( 0,, true );
		Loader.LoadMountAnimations( Mount_MountPak88Loader );
		Loader.SetWeapon( None );
	}

	else if ( gbxP == Spotter )
	{
		Spotter.SetBase( None );
		Spotter.SetPhysics( PHYS_FALLING );
		Spotter.FlushAnimQueueChannel( 0,, true );
		Spotter.SetWeapon( None );
	}

	gbxP.PlayWaiting();
}

//---------------------------------------------------------
//	PreparePawnToDismount
//---------------------------------------------------------
function PreparePawnToDismount( gbxPawn gbxP )
{
	
	gbxP.SetPhysics( PHYS_Falling );
	//make sure we suspend spawning of smoke when they exit
	FireDEPAK88_( FireMode[0] ).StopFiring();
	FireDEPAK88_( FireMode[1] ).StopFiring();

	if (TurretRotatingSoundHandle >= 0)
	{
		StopSound( TurretRotatingSoundHandle );
		TurretRotatingSoundHandle = -1;
		PlaySound( TurretStopSound, SLOT_NONE, TransientSoundVolume,,,,false);

	}
}

//---------------------------------------------------------
//	CompleteDismount
//---------------------------------------------------------
function CompleteDismount( gbxPawn gbxP )
{
	//make sure we suspend spawning of smoke when they exit
	FireDEPAK88_( FireMode[0] ).StopFiring();
}

//---------------------------------------------------------
//	ForceCrewDismount
//---------------------------------------------------------
function ForceCrewDismount( optional Pawn InstigatedBy )
{
	bDontRecruit = true;

	bTurningLeft = false;
	bTurningRight = false;
	bTurningUp = false;
	bTurningDown = false;

	if ( Gunner != None )
	{
		StopFiringWeapon();
		gbxAIController( Gunner.Controller ).BreakOutJustMe( InstigatedBy );
		// Send out a dismount event to anyone who may be interested.
		TriggerEvent( DismountEvent, Self, Gunner );
		Gunner.MyUnit.MemberLostMachineGun(Gunner); 
	}

	if ( FuseSetter != None )
	{
		gbxAIController( FuseSetter.Controller ).BreakOutJustMe( InstigatedBy );
		// Send out a dismount event to anyone who may be interested.
		TriggerEvent( DismountEvent, Self, FuseSetter );
	}

	if (Spotter != None)
	{
		gbxAIController( Spotter.Controller ).BreakOutJustMe( InstigatedBy );
		// Send out a dismount event to anyone who may be interested.
		TriggerEvent( DismountEvent, Self, Spotter );
	}

	if (Loader != None)
	{
		gbxAIController( Loader.Controller ).BreakOutJustMe( InstigatedBy );
		// Send out a dismount event to anyone who may be interested.
		TriggerEvent( DismountEvent, Self, Loader );
	}

	Gunner = None;
	FuseSetter = None;
	Loader = None;
	Spotter = None;

}

// Special override fixes a rare bug where the FiringController tells the weapon to stop firing right after it has consumed its last
// bullet.  This had prevented the weapon from ever firing again.
function StopFiringWeapon()
{
	Super.StopFiringWeapon();
	if ( NeedsToReload() )
	{
		PlayReloading();
	}
}

//---------------------------------------------------------
//	PlayReloading
//---------------------------------------------------------
simulated function PlayReloading() 
{
	if (!bNoFuseSetter)
	gbxAIController( FuseSetter.Controller ).ReloadTurret();
}

//---------------------------------------------------------
//	ReloadFinished
//---------------------------------------------------------
function ReloadFinished()
{
	ReloadClip();
	if (!bNoFuseSetter)
	gbxAIController( FuseSetter.Controller ).NotifyReloadFinished();
}

//---------------------------------------------------------
//	NotifyForceDismount
//---------------------------------------------------------
function NotifyForceDismount( optional bool bDoNothingIfHumanControlled )
{
	ForceCrewDismount();
}

//---------------------------------------------------------
//	SetBlownUp
//---------------------------------------------------------
function SetBlownUp()
{
	Super.SetBlownUp();

	StopFiringWeapon();

	bTurningLeft = false;
	bTurningRight = false;
	bTurningUp = false;
	bTurningDown = false;

	if ( Gunner != None )
	{
		Gunner.Destroy();
	}
		
	if ( FuseSetter != None )
	{
		FuseSetter.Destroy();
	}
	
	if ( Spotter != None )
	{
		Spotter.Destroy();
	}

	//set the animation to be the broken one
	PlayAnim( 'Idle_broken', 1.0, 0.0 );
	//set the texture on the gun to be damaged
	Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.de_88mm_deployed_dmg_gbx", class'GbxShaderMaterial' ) );

	PlaySound( SteamSound, SLOT_NONE, TransientSoundVolume,,,,false);

}




//---------------------------------------------------------
//	BlowUp
//---------------------------------------------------------
function BlowUp( Pawn EventInstigator )
{
	local Rotator NewTurretRot, HurtOffsetRot;

	Super.BlowUp( EventInstigator );

	bTurningLeft = false;
	bTurningRight = false;
	bTurningUp = false;
	bTurningDown = false;

	//set the animation to be the broken one
	PlayAnim( 'Idle_broken', 1.0, 0.0 );
	//set the texture on the gun to be damaged
	Skins[0] = GbxShaderMaterial( DynamicLoadObject( "t_military_de.de_88mm_deployed_dmg_gbx", class'GbxShaderMaterial' ) );

	PlaySound( SteamSound, SLOT_NONE, TransientSoundVolume,,,,false);

	HurtOffsetRot = NewTurretRot;
	HurtOffsetRot.Pitch = 0;
	
	HurtRadius( 500.0,500.0, class'DamageTankCannon', 50000, Location - 100.0*Vector( HurtOffsetRot ) );

	if ( DeathEvent != '' )
	{
		TriggerEvent( DeathEvent, Self, EventInstigator );
	}
}

//---------------------------------------------------------
//	CanBeDestroyedBy
//---------------------------------------------------------
function bool CanBeDestroyedBy( class<DamageType> DamageType ) 
{ 
	return (
		DamageType == class'DamageGammonBomb' || 
		DamageType == class'DamageTankCannon' ||
		DamageType == class'DamageDEPanzerfaust' ||
		DamageType == class'DamageUSBazooka' 
		);
}

//---------------------------------------------------------
//	AlwaysAutoReload
//---------------------------------------------------------
function bool AlwaysAutoReload()
{
	return true;
}

simulated event RenderOverlays( Canvas Canvas ) {}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	DrawType=DT_Mesh

	Mesh=None
	StaticMesh=None
	Texture=Texture'Engine.S_Weapon'

	FireModeClass(0)=FireDEPAK88_
	FireModeClass(1)=FireDEPAK88_
	AttachmentClass=class'AttachmentDEPak88_'

	GunBone=Horizontal
	CoGunBone=Elevation

	GunnerAttach= Right
	FuseSetterAttach=Left

	YawRotSpeed=1000.0
	PitchRotSpeed=1000.0
	PitchOffset=5385
	MaxPitch=16384
	MinPitch=8192
	MaxPitchDeltaDown=2000
	MaxPitchDeltaUp=5000

	GunnerOffset=(x=0.0,y=17.0,z=0.0)
	FuseSetterOffset=(x=1.0,y=0.0,z=2.0)
	GunnerAimOffset = 200
	
	HorizRotChannel=1
	VertRotChannel=2

	ClientState=WS_Hidden
	AmmoClipSize=20

	//Sounds
	GunFireSoundName = "W_88GUN.FIRE"
	TurretRotatingSoundName = "W_88GUN.ROTATE_LOOP"
	TurretStopSoundName = "W_88GUN.ROTATE_STOP"
	SteamSoundName = "W_88GUN.STEAM"
	TurretRotatingSoundHandle = -1


	Physics=PHYS_Falling
	bStatic=false
	bCollideActors=true
	bBlockActors=true
	bBlockPlayers=true
	bCollideWorld=true
	bCollideSkeletalMesh=true
	bBlockZeroExtentTraces=true
	bBlockNonZeroExtentTraces=true
	bNoFuseSetter = true 
	CollisionHeight=0.0

	CrewCheckInterval=3.0

	BreatheProfileClass=class'gbxSupportedBreatheProfile'

	bGunIsLoaded = true;
	bOpaqueForSituationalAwarenessView=true
	
	NumShotsSoFar = -1

	PlayerDownTime = 13  // 13 is not a lucky number!

	Zone1OuterRadius = 2500.0
	Zone2OuterRadius = 5000.0 
	Zone3OuterRadius = 25000.0
}