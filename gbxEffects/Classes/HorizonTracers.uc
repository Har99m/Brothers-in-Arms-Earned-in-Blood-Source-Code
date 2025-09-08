//=============================================================================
// Bullet tracers glowing on the horizon.
//
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class HorizonTracers extends Actor placeable;




//---------------------------------------------------------
// Variables / Constants
//---------------------------------------------------------
var (HorizonTracers)	bool			bDisableTracers;
var (HorizonTracers)	float			PauseMin, PauseMax;		// In seconds, time between bursts.
var (HorizonTracers)	float			ThetaMin, ThetaMax;		// In degrees, angle of burst sweep.
var (HorizonTracers)	float			SpeedMin, SpeedMax;		// Degrees per second.
var (HorizonTracers)	class<Emitter>	EmitterClass;
var (HorizonTracers)	name			SoundProxyTag;			// Tag of actor that will emit sound for this gun
var						Sound			TracerFireLoop;
var						int				TracerFireLoopHandle;
var						Sound			TracerFireLastShot;
var						Actor			TracerTarget;			// If this actor exists, the tracers will aim at that target


var String LoopName, LastShotName;

var			Vector	AimVect;
var			Rotator	PitchOffset;
var			Rotator	YawOffset;
var			Rotator	AimRot;
var			float	SweepSpeed;
var			float	PauseLength;
var			float	Theta;
var const	float	TIME_SLICE;
var	transient	Emitter	HEmitter;
var			Actor	SoundProxy;

function PostBeginPlay()
{
	local Actor Proxy;

	foreach AllActors( class'Actor', Proxy, SoundProxyTag )
	{
		SoundProxy = Proxy;
		break;
	}

	if ( LoopName != "" )
	{
		TracerFireLoop = Sound( DynamicLoadObject( LoopName, class'Sound' ) );
	}

	if ( LastShotName != "" )
	{
		TracerFireLastShot = Sound( DynamicLoadObject( LastShotName, class'Sound' ) );
	}
}

function UpdateTracerTarget( Actor NewTarget )
{
	TracerTarget = NewTarget;
}

function RemoveTracerTarget()
{
	TracerTarget = None;
}

//=========================================================
//	State Firing
//=========================================================
auto state Firing
{

	//---------------------------------------------------------
	//	BeginState
	//---------------------------------------------------------
	function BeginState()
	{
		// Destroy the old emitter
		if( HEmitter != None )
		{
			HEmitter.Destroy();
			HEmitter = None;
		}

		// Spawn the emitter
		HEmitter = Spawn( EmitterClass );

		// Determine the sweep speed.
		SweepSpeed = ( SpeedMin + FRand() * (SpeedMax-SpeedMin) );

		// Determine the sweep angle and direction.
		Theta = ThetaMin + FRand() * (ThetaMax-ThetaMin);
		Theta = Clamp( Theta, 0, 359 );

		if( TracerTarget != None )
		{
			AimRot = Rotator( Normal(TracerTarget.Location - Location) );
			AimRot.Pitch = (AimRot.Pitch + 16384) & 65535;

			AimVect = Vector( AimRot );
		}
		else
		{
			YawOffset.Yaw = FRand() * 65535;

			// Take a vertical vector and pitch it backwards by 1/2 theta.
			PitchOffset.Pitch = 0.5 * (Theta * 65535/359);
			AimVect = Vect(1,0,0) >> PitchOffset >> YawOffset;
		}

		ApplyAimVect();
		TriggerTracers();

		// Trigger the start loop sound only if it's not already started
		//log("NAJ**** SoundProxy: "$SoundProxy.name$" ; TracerFireLoop: "$TracerFireLoop, 'naj');
		if (TracerFireLoopHandle == -1)
		{
			TracerFireLoopHandle = SoundProxy.PlaySound(TracerFireLoop, SLOT_None);
		}

		SetTimer( TIME_SLICE, true );
	}

	//---------------------------------------------------------
	//	Timer
	//---------------------------------------------------------
	function Timer()
	{
		local float DeltaSweep;
		//log("NAJ**** Firing::Timer().");

		if ( Theta <= 0.0 || bDisableTracers )
		{
			SetTimer( 0.0, false );
			GotoState( 'Pausing' );

			// Stop the loop sound to avoid stacking up sounds since the Pausing state will restart a Firing state
			if (TracerFireLoopHandle != -1)
			{
				SoundProxy.StopSound(TracerFireLoopHandle);
				TracerFireLoopHandle = -1;
			}

			// Trigger the end sound
			SoundProxy.PlaySound(TracerFireLastShot, SLOT_None);

			SuspendTracers();
		}
		else
		{
			// Adjust the firing angle.
			DeltaSweep = SweepSpeed * TIME_SLICE;
			Theta -= DeltaSweep;

			if( TracerTarget != None )
			{
				AimRot = Rotator( Normal(TracerTarget.Location - Location) );
				AimRot.Pitch = (AimRot.Pitch + 16384) & 65535;

				AimVect = Vector( AimRot );
				//AimVect = Normal( TracerTarget.Location - Location ) >> Rot( 0, 32768, 0 );
			}
			else
			{
				PitchOffset.Pitch -= (DeltaSweep * 65535/359);
				AimVect = Vect(1,0,0) >> PitchOffset >> YawOffset;
			}

			ApplyAimVect();
		}
	}
}

//=========================================================
//	State Pausing
//=========================================================
state Pausing
{
	//---------------------------------------------------------
	//	BeginState
	//---------------------------------------------------------
	function BeginState()
	{
		//log("NAJ**** Pausing::BeginState().");

		// Determine pause time.
		PauseLength = PauseMin + FRand() * (PauseMax-PauseMin);
		SetTimer( PauseLength, false );
	}

	//---------------------------------------------------------
	//	Timer
	//---------------------------------------------------------
	function Timer()
	{
		//log("NAJ**** Pausing::Timer().");
		Super.Timer();
		
		if ( !bDisableTracers )
		{
			GotoState( 'Firing' );
		}
		else
		{
			SetTimer( 0.5, false );
		}
	}
}

function ApplyAimVect()
{
	local int i;

	if( HEmitter == None )
	{
		return;
	}
	
	for( i = 0; i < HEmitter.Emitters.Length; i++ )
	{
		HEmitter.Emitters[i].RotationNormal = AimVect;
	}
}

function TriggerTracers()
{
	local int i;

	if( HEmitter == None )
	{
		// Spawn the emitter
		HEmitter = Spawn( EmitterClass );
	}

	for( i = 0; i < HEmitter.Emitters.Length; i++ )
	{
		HEmitter.Emitters[i].Trigger();
	}
}

function SuspendTracers()
{
	local int i;

	if( HEmitter == None )
	{
		return;
	}
	
	for( i = 0; i < HEmitter.Emitters.Length; i++ )
	{
		HEmitter.Emitters[i].SuspendSpawning();
	}
}

function StopTracers()
{
	bDisableTracers = true;
}

function RestartTracers()
{
	bDisableTracers = false;
}

function ToggleStopTracers()
{
	bDisableTracers = !bDisableTracers;
}

function Trigger( actor Other, pawn EventInstigator )
{
	ToggleStopTracers();
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	bHidden=true
	bNoDelete=false
	bStatic=false
	RemoteRole=ROLE_AutonomousProxy

	PauseMin=1.0
	PauseMax=2.0
	SpeedMin=45.0
	SpeedMax=45.0
	ThetaMin=30
	ThetaMax=70
	TIME_SLICE=0.5

	EmitterClass=class'EmitterHorizonTracers'
	//TracerFireLoop=Sound'D20630_SOUNDS.ANTIAIR_LOOP'
	//TracerFireLastShot=Sound'D20630_SOUNDS.ANTIAIR_STOP'
//	LoopName="D20630_SOUNDS.ANTIAIR_LOOP"
//	LastShotName="D20630_SOUNDS.ANTIAIR_STOP"
	TracerFireLoopHandle=-1
}
