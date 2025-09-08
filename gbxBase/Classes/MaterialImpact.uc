//*********************************************************
// MaterialImpact.uc
//
// Author: Neil Johnson
// 5/14/2003
//
// Base class for material impact handlers.  Each subclass
// of MaterialImpact is responsible for spawning visual/sound
// effects for a particular material type, such as metal or wood.
//
//*********************************************************
class MaterialImpact extends Actor
	transient
	native;

cpptext
{
	void HandleBulletImpact(AActor* HitActor, AActor* Spawner, BYTE WeaponCategory, const FVector& ImpactLoc, const FRotator& ImpactRot, UBOOL bLowDetail);
	class UMaterial* GetImpactDecal() { return ImpactDecals[ appRand()%4 ]; }
}

//---------------------------------------------------------
// Variables
//---------------------------------------------------------
var SoundProxy		Proxy;
//var transient Emitter		ImpactEffect;	// Keep track of the emitter in order to play a sound effect on it.
var transient Material		ImpactDecals[4];

var String			ImpactSoundFile;
var String			MeleeImpactSoundFile;
var String			FootStepSoundFile;
var String			FootTurnSoundFile;
var String			GrenadeBounceSoundFile;


var Cue				ImpactSoundCue;
var Cue				MeleeImpactSoundCue;
var Cue				FootStepSoundCue;
var Cue				StereoFootStepSoundCue;
var Cue				FootTurnSoundCue;
var Cue				StereoFootTurnSoundCue;

var Cue				GrenadeBounceSoundCue;

var bool			bDisableEmitters, bDisableSounds;
var bool			bFootStepSoundsLoaded;
var bool			bFootTurnSoundsLoaded;
var bool			bGrenadeBounceSoundLoaded;
var bool			bMeleeImpactSoundLoaded;

//---------------------------------------------------------
//	Initialize
//---------------------------------------------------------
function Initialize()
{
	local string stereoName;
	local int idx;

	if ( ImpactSoundFile != "" )
		ImpactSoundCue = LoadSound( ImpactSoundFile );

	// PSV: 3/30/2004 Footsteps sound now use cues
	/*
	if ( FootStepSoundFile != "" )
		FootStepSound = Sound( DynamicLoadObject( FootStepSoundFile, class'Sound' ) );
	*/

	// Load cue if it hasn't been loaded already
	if ( !bFootStepSoundsLoaded )
	{
		if ( FootStepSoundFile != "" )
		{
			bFootStepSoundsLoaded = true;
		
			// Call DLO on Sound if Xbox or Cue if other platform
			FootStepSoundCue = LoadSound( FootStepSoundFile );

			// Stereo name is like PLAYER.FOOTSTEP_ST_BLAHBLAHBLAH
			idx = InStr( FootStepSoundFile, "_", true );

			if( idx >= 0 )
			{
				stereoName = Left( FootStepSoundFile, idx + 1 )$"ST"$Mid( FootStepSoundFile, idx );
				StereoFootStepSoundCue = LoadSound( stereoName );
			}
		}

		// Set this to true even if FootStepSoundFile is empty so we don't keep trying to load 
		bFootStepSoundsLoaded = true;
	}

	// Load cue if it hasn't been loaded already
	if ( !bFootTurnSoundsLoaded )
	{
		if ( FootTurnSoundFile != "" )
		{
			bFootTurnSoundsLoaded = true;
		
			// Call DLO on Sound if Xbox or Cue if other platform
			FootTurnSoundCue = LoadSound( FootTurnSoundFile );

			// Stereo name is like PLAYER.FOOTSTEP_ST_BLAHBLAHBLAH
			idx = InStr( FootTurnSoundFile, "_", true );

			if( idx >= 0 )
			{
				stereoName = Left( FootTurnSoundFile, idx + 1 )$"ST"$Mid( FootTurnSoundFile, idx );
				StereoFootTurnSoundCue = LoadSound( stereoName );
			}
		}

		// Set this to true even if FootTurnSoundFile is empty so we don't keep trying to load 
		bFootTurnSoundsLoaded = true;
	}
	
	if ( !bGrenadeBounceSoundLoaded )
	{
		if( GrenadeBounceSoundFile != "" )
		{
			GrenadeBounceSoundCue = LoadSound( GrenadeBounceSoundFile );
		}

		bGrenadeBounceSoundLoaded = true;
	}

	// Load melee impact sound cue
	if ( !bMeleeImpactSoundLoaded )
	{
		if( MeleeImpactSoundFile != "" )
		{
			MeleeImpactSoundCue = LoadSound( MeleeImpactSoundFile );
		}

		bMeleeImpactSoundLoaded = true;
	}
}

function HandleExplosionImpact(Actor Spawner, EWeaponCategory WeaponCategory, Vector ImpactLoc, Rotator ImpactRot);
function HandleMeleeImpact( Actor Spawner, Material HitMaterial, Vector ImpactLoc, Rotator ImpactRot);

//---------------------------------------------------------
//	HandleBulletImpact
//---------------------------------------------------------
event HandleBulletImpact(Actor HitActor, Actor Spawner, EWeaponCategory WeaponCategory, Vector ImpactLoc, Rotator ImpactRot, bool bLowDetail)
{
	if ( Proxy == None )
	{
		Proxy = Spawner.Spawn( class'SoundProxy' );
	}
}

//---------------------------------------------------------
// PlayGrenadeBounceSound
//---------------------------------------------------------
event PlayGrenadeBounceSound( Actor Sponsor )
{
	if ( bDisableSounds )
		return;

	if ( GrenadeBounceSoundCue != None && !GrenadeBounceSoundCue.IsEmpty() && Sponsor != None )
	{
		Sponsor.PlaySoundCue( GrenadeBounceSoundCue, SLOT_None,,,,,);	
	}	
}

//---------------------------------------------------------
//	PlayMeleeImpactSound
//---------------------------------------------------------
event PlayMeleeImpactSound(Actor Sponsor, Vector ImpactLoc )
{

	if ( bDisableSounds)
		return;

	if ( ImpactSoundCue != None )
	{
		Sponsor.PlaySoundCue( MeleeImpactSoundCue, SLOT_None,,,,,);	
	}
}


//---------------------------------------------------------
//	PlayBulletImpactSound
//---------------------------------------------------------
event PlayBulletImpactSound(EWeaponCategory WeaponCategory, Vector ImpactLoc )
{
	if ( bDisableSounds || Proxy == None )
		return;

	if ( ImpactSoundCue != None )
	{
		Proxy.SetLocation( ImpactLoc );
		Proxy.PlaySoundCue( ImpactSoundCue, SLOT_None,,,,, );
	}
}

//---------------------------------------------------------
//	PlayFootStepSound
//---------------------------------------------------------
simulated function PlayFootStepSound( Actor Sponsor )
{
	if ( FootStepSoundCue != None && !FootStepSoundCue.IsEmpty() && Sponsor != None )
	{
		// Don't play footsteps in splitscreen
		if ( !Sponsor.IsSplitscreen() )
		{
			if( Pawn(Sponsor) != None && Pawn(Sponsor).IsFirstPerson() )
			{
				Sponsor.PlayLocalSoundCue(StereoFootStepSoundCue, SLOT_None, false);
			}
			else
			{
				Sponsor.PlaySoundCue( FootStepSoundCue, SLOT_None,,,,,);	
			}
		}
	}	
}

//---------------------------------------------------------
//	PlayFootTurnSound
//---------------------------------------------------------
simulated function PlayFootTurnSound( Actor Sponsor )
{
	if ( FootTurnSoundCue != None && !FootTurnSoundCue.IsEmpty() && Sponsor != None )
	{
		// Don't play footsteps in splitscreen
		if ( !Sponsor.IsSplitscreen() )
		{
			if( Pawn(Sponsor) != None && Pawn(Sponsor).IsFirstPerson() )
			{
				Sponsor.PlayLocalSoundCue(StereoFootTurnSoundCue, SLOT_None, false);
			}
			else
			{
				Sponsor.PlaySoundCue( FootTurnSoundCue, SLOT_None,,,,,);	
			}
		}
	}	
}

//---------------------------------------------------------
//	GetImpactDecal
//---------------------------------------------------------
function Material GetImpactDecal()
{
	local int nRand;
	
	nRand = Rand(4);
	return ImpactDecals[ nRand ];
}

function CreateHudDirtEffect( PlayerController PC, vector ImpactLoc, float MaxDistanceSquared, range ParticleCountRange, bool bScaleByDistance, bool bImpactMustBeVisible )
{
	local float SquaredDist, fAngle;
	local int numParticles;

	// Throw dirt on the screen
	if( PC !=None && PC.Pawn != None )
	{
		if( bImpactMustBeVisible )
		{
			fAngle = PC.Pawn.GetFacingAngleToLocation( ImpactLoc );

			if( !(fAngle > (360.0 - PC.DesiredFOV / 2) || fAngle < (PC.DesiredFOV / 2)) )
				return;
		}

		SquaredDist = VSizeSquared( ImpactLoc - Pc.Pawn.Location );

		if( SquaredDist <= MaxDistanceSquared )
		{
			if( bScaleByDistance )
			{
				numParticles = Lerp( 1.0 - SquaredDist/MaxDistanceSquared, ParticleCountRange.Min, ParticleCountRange.Max );
			}
			else
			{	
				numParticles = RandRange( ParticleCountRange.Min, ParticleCountRange.Max );
			}
			
			PC.CreateHudDirtEffect( numParticles );
		}
	}
}

function CreateHudWaterEffect( PlayerController PC, vector ImpactLoc, float MaxDistanceSquared, range ParticleCountRange, bool bScaleByDistance, bool bImpactMustBeVisible )
{
	local float SquaredDist, fAngle;
	local int numParticles;

	// Throw dirt on the screen
	if( PC !=None && PC.Pawn != None )
	{
		if( bImpactMustBeVisible )
		{
			fAngle = PC.Pawn.GetFacingAngleToLocation( ImpactLoc );

			if( !(fAngle > (360.0 - PC.DesiredFOV / 2) || fAngle < (PC.DesiredFOV / 2)) )
				return;
		}

		SquaredDist = VSizeSquared( ImpactLoc - Pc.Pawn.Location );

		if( SquaredDist <= MaxDistanceSquared )
		{
			if( bScaleByDistance )
			{
				numParticles = Lerp( 1.0 - SquaredDist/MaxDistanceSquared, ParticleCountRange.Min, ParticleCountRange.Max );
			}
			else
			{	
				numParticles = RandRange( ParticleCountRange.Min, ParticleCountRange.Max );
			}
			
			PC.CreateHudRainEffect( numParticles );
		}
	}
}


//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	bFootStepSoundsLoaded=false
	bHidden=true
}
