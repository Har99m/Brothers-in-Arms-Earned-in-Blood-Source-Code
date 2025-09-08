//*********************************************************
// gbxMuzzleFlash.uc
//
// Author: Neil Johnson
// 4/3/2003
//
// Base class for muzzle flash classes that use particle
// emitters.
//
//*********************************************************
class gbxMuzzleFlash extends Emitter
	abstract
	transient;

//---------------------------------------------------------
// Variables
//---------------------------------------------------------
var					int				TickCount;			// How long to display it
var					bool			bFireButtonDown;	// Is the fire button pressed?
var					bool			bLowDetail;			// Whether we're drawing w/ low framerate in mind.
var(MuzzleFlash)	ELightType		FlashLightType;
var(MuzzleFlash)	ELightEffect	FlashLightEffect;
var					array<RangeVector> BaseStartVelocityRange;

//*********************************************************
//	PostNetBeginPlay
//*********************************************************
simulated function PostNetBeginPlay()
{
	local int i;

	Super.PostNetBeginPlay();
	InitializeMuzzleFlash();	// Implementation-dependent.

	// Save the start velocity range vectors from each sub emitter, as they
	// may need to be modified with TriggerEmitters()
	for( i = 0; i < Emitters.Length; i++ )
		BaseStartVelocityRange[i] = Emitters[i].StartVelocityRange;
}

simulated function DisableZTest()
{
    local int i;
    for (i=0; i<Emitters.Length; ++i)
    {
        Emitters[i].ZTest = false;
        Emitters[i].ZWrite = false;
    }
}

//*********************************************************
//	Flash
//*********************************************************
simulated function Flash()
{
	if (!bFireButtonDown)
	{
		bFireButtonDown = true;
		FireButtonPressed();
	}

	ShowMuzzleFlash();	// Implementation-dependent.

	// Check to see if we need to low-detail the emitter
	// (because the framerate has dropped too low, for example).
	if( (Level.bDropDetail || Level.DetailMode == DM_Low))
	{
		if (!bLowDetail)
		{
			bLowDetail = true;
			AdjustForLowDetail();
		}
	}
	else
	if (bLowDetail)
	{
		bLowDetail = false;
		ResetToHighDetail();
	}

	// Make the muzzle flash visible.
	GotoState('Visible');
}

//*********************************************************
//	FiringStopped
//*********************************************************
function FiringStopped()
{

	bFireButtonDown = false;
	FireButtonReleased();
}

//*********************************************************
//	InitializeMuzzleFlash - Implementation-dependent.
//*********************************************************
//
// Code for initializing your muzzle flash goes here.
//
function InitializeMuzzleFlash();

//*********************************************************
//	FireButtonPressed - Implementation-dependent.
//*********************************************************
//
// Code that should be executed when the user hits the fire
// button goes here.
//
function FireButtonPressed();

//*********************************************************
//	FireButtonReleased - Implementation-dependent.
//*********************************************************
//
// Code that should be executed when the user releases the
// fire button goes here.
//
function FireButtonReleased();

//*********************************************************
//	ShowMuzzleFlash - Implementation-dependent.
//*********************************************************
//
// Code that executes per each actual flash goes here.
//
simulated function ShowMuzzleFlash()
{
	local int i;

	for( i = 0; i < Emitters.Length; i++ )
	{
//		if( i > 0 || Emitters[ 0 ].AllParticlesDead )
			Emitters[i].Trigger();
	}
}

//*********************************************************
//	HideMuzzleFlash - Implementation-dependent.
//*********************************************************
//
// Code that executes when each flash finishes goes here.
//
function HideMuzzleFlash();

//*********************************************************
//	AdjustForLowDetail - Implementation-dependent.
//*********************************************************
//
// Adjust the effect for a lower framerate here.
//
simulated function AdjustForLowDetail();

//*********************************************************
//	ResetToHighDetail - Implementation-dependent.
//*********************************************************
//
// Reset the changes made in AdjustForLowDetail() here.
//
simulated function ResetToHighDetail();

//*********************************************************
//	IsFlashing
//*********************************************************
//
// Report if the flash is currently active
//
function bool IsFlashing()
{
	local int i;

	for( i = 0; i < Emitters.Length; i++ )
	{
		if( !Emitters[i].AllParticlesDead )
			return true;
	}

	return false;
}

//##########################################################
//	Visible State
//##########################################################
simulated state Visible
{
	//*********************************************************
	//	Tick
	//*********************************************************
	simulated event Tick(float Delta)
	{
		if (TickCount>2)
			gotoState('');

		TickCount++;
	}

	//*********************************************************
	//	EndState
	//*********************************************************
	simulated function EndState()
	{
		// Hide the muzzle flash (Implementation-dependent).
		HideMuzzleFlash();

		LightEffect=LE_None;
		LightType=LT_None;
	}

	//*********************************************************
	//	BeginState
	//*********************************************************
	simulated function BeginState()
	{

		TickCount=0;

		LightEffect = FlashLightEffect;
		LightType = FlashLightType;
	}
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	bDynamicLight=True
	//FlashLightEffect=LE_NonIncidence
	//FlashLightType=LT_Steady
	FlashLightEffect=LE_None
	FlashLightType=LT_None
    LightBrightness=1024
    //LightHue=13
    LightSaturation=16
    LightRadius=8

	bStatic=false
	bNoDelete=false
	bHardAttach=true
	bOnlyDrawIfAttached=false
	//bTrailerSameRotation=true
	//Physics=PHYS_Trailer
}
