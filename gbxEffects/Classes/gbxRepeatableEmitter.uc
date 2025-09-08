//*********************************************************
// gbxRepeatableEmitter.uc
//
// Author: Stephen Palmer
// 10/25/2003
//
// Base class for emitters that are used to repeatedly spawn
// sub particles on demand.
//
//*********************************************************
class gbxRepeatableEmitter extends Emitter;



//-----------------------------
// Public variables
//-----------------------------
var string	EmitterSoundName;		// A sound to play with each trigger
var float	PlaySoundPct;			// Percentage of time to play the defined sound
var float	PawnVelocityFactor;		// Percentage of Instigator's velocity to add to sub emitter velocity

//-----------------------------
// Private fields
//-----------------------------
var Cue					EmitterSound;
var array<RangeVector>	BaseStartVelocityRange;

function PostBeginPlay()
{
	// Save the start velocity range vectors from each sub emitter, as they
	// may need to be modified with TriggerEmitters()

	local int i;

	for( i = 0; i < Emitters.Length; i++ )
		BaseStartVelocityRange[i] = Emitters[i].StartVelocityRange;
}

simulated function TriggerEmitters( Vector NewLocation, Rotator NewRotation )
{
	local float VelocityVal;
	local Vector PawnDirection, VelocityMod;
	local int i;
	local RangeVector NewStartVelocityRange;

	/// Play Sound
	if( frand() <= PlaySoundPct )
	{
		if( EmitterSound == None && EmitterSoundName != "" )
		{
			EmitterSound = LoadSound( EmitterSoundName );
		}

		if(EmitterSound != None )
		{
			PlaySoundCue( EmitterSound, SLOT_None );
		}
	}

	// Move the emitter into position
	SetLocation( NewLocation );
	//SetRotation( NewRotation );

	// Factor in the pawn's velocity
	if( (PawnVelocityFactor > 0.0f) && (Instigator != None) )
	{
		VelocityVal = PawnVelocityFactor * VSizeIgnoreZ(Instigator.Velocity);
		PawnDirection = Normal(Instigator.Velocity);

		VelocityMod.X = VelocityVal * PawnDirection dot Vector(Instigator.Rotation);
		VelocityMod.Y = VelocityVal * PawnDirection dot Vector(Instigator.Rotation + Rot(0, 16384, 0));
	}

	for( i = 0; i < Emitters.Length; i++ )
	{
		if( Emitters[i].UseRotationFrom == PTRS_Offset )
			Emitters[i].RotationOffset = NewRotation;

		// Factor in the pawn's velocity
		if( PawnVelocityFactor > 0.0f )
		{
			NewStartVelocityRange = BaseStartVelocityRange[i];

			NewStartVelocityRange.X.Min += VelocityMod.X;
			NewStartVelocityRange.Y.Min += VelocityMod.Y;
			NewStartVelocityRange.X.Max += VelocityMod.X;
			NewStartVelocityRange.Y.Max += VelocityMod.Y;

			Emitters[i].StartVelocityRange = NewStartVelocityRange;
		}
		else
		{
			Emitters[i].StartVelocityRange = BaseStartVelocityRange[i];
		}

		Emitters[i].SpawnParticle(1);
	}
}

defaultproperties
{
	// Default properties
	PlaySoundPct=0.0
	PawnVelocityFactor=0.85

	// Set emitter class properties
	AutoDestroy=false
	AutoReset=true
	bNoDelete=false
	bHidden=false
}
