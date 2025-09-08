//=============================================================================
// Cue: Sound cue object
// This is a built-in Unreal class and it shouldn't be modified.
//
// Notes.
//
//	PLAYLIST_SHUFFLE, PLAYLIST_PARAMETER_CONTROLLED, and PLAYLIST_ORDERED_FROM_RANDOM
//	are not supported.
//
// 	Pitch variation is clamped 0.5 - 2.0
//	Volume variation is clamped 0.0 - 1.0
//=============================================================================
class Cue extends Object
	editinlinenew
	native;

// Generic axis enum.
enum EPlaylist
{
	PLAYLIST_RANDOM_NO_REPEATS,  
	PLAYLIST_ORDERED,			 		
	PLAYLIST_SHUFFLE,            
	PLAYLIST_PARAMETER_CONTROLLED,
	PLAYLIST_RANDOM,
	PLAYLIST_ORDERED_FROM_RANDOM
};

struct native CueSound
{
	var ()	sound	Sound;
	var ()	float	Weight;
};

var (Cue)	array<CueSound>	Sounds;			
var (Cue)	EPlaylist		VariationType;
var (Cue)	float			MasterPitch;
var (Cue)	float			PitchLow;
var (Cue)	float			PitchHigh;
var (Cue)	float			MasterVolume;
var (Cue)	float			VolumeLow;
var (Cue)	float			VolumeHigh;
var (Cue)	byte			UsePitchVariation;
var (Cue)	byte			UseVolumeVariation;
var (Cue)   float           MinimumDistance;
var (Cue)   float           MaximumDistance;
var			int				iPlaylistFlags;		
var			int				iNumSoundsPlayed;

function bool IsEmpty()
{
	return (Sounds.Length == 0);
}

function sound GetFirstSound()
{
	return (Sounds[0]).Sound;
}

cpptext
{
	void Serialize(FArchive& Ar);
	void PostLoad();
	void Destroy();
	void PostEditChange();
	FLOAT GetPitchRange( void );
	FLOAT GetVolumeRange( void );
	USound* GetNextSound( void );
	FLOAT GetNextPitch( FLOAT pitch = 1.0f );
	FLOAT GetNextVolume( FLOAT vol = 1.0f );
}

defaultproperties
{
	VariationType = PLAYLIST_ORDERED
	MasterPitch = 1.0
	PitchLow = 0
	PitchHigh = 0
	MasterVolume = 0.0	// 0db by default
	VolumeLow = 0
	VolumeHigh = 0
	UsePitchVariation = 0
	UseVolumeVariation = 0
	MinimumDistance = 1.0
	MaximumDistance = 100000.0
	iPlaylistFlags = 0
	iNumSoundsPlayed = 0
}
