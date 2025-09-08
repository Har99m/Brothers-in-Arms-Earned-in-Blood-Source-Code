//=============================================================================
// I3DL2Listener: Base class for I3DL2 room effects.
//=============================================================================

class I3DL2Listener extends Object
	editinlinenew
	native;




var()			float		EnvironmentSize;
var()			float		EnvironmentDiffusion;
var()			int			Room;
var()			int			RoomHF;
var()			int			RoomLF;
var()			float		DecayTime;
var()			float		DecayHFRatio;
var()			float		DecayLFRatio;
var()			int			Reflections;
var()			float		ReflectionsDelay;
var()			vector		ReflectionsPan;
var()			int			Reverb;
var()			float		ReverbDelay;
var()			vector		ReverbPan;
var()			float		EchoTime;
var()			float		EchoDepth;
var()			float		ModulationTime;
var()			float		ModulationDepth;
var()			float		RoomRolloffFactor;
var()			float		AirAbsorptionHF;
var()			float		HFReference;
var()			float		LFReference;
var()			bool		bDecayTimeScale;
var()			bool		bReflectionsScale;
var()			bool		bReflectionsDelayScale;
var()			bool		bReverbScale;
var()			bool		bReverbDelayScale;
var()			bool		bEchoTimeScale;
var()			bool		bModulationTimeScale;
var()			bool		bDecayHFLimit;

var	transient	int			Environment;
var transient	int			Updated;

defaultproperties
{
	EnvironmentSize=100.0
	EnvironmentDiffusion=1.0
	Room=0
	RoomHF=-1831
	RoomLF=-1127
	DecayTime=0.94
	DecayHFRatio=0.1
	DecayLFRatio=2.00
	Reflections=-3943
	ReflectionsDelay=0.01
	Reverb=2000
	ReverbDelay=0.0
	EchoTime=0.25
	EchoDepth=1.0
	ModulationTime=0.03
	ModulationDepth=0.0
	RoomRolloffFactor=10.0
	AirAbsorptionHF=-22.54
	HFReference=1000
	LFReference=213.2
	bDecayTimeScale=true
	bReflectionsScale=true
	bReflectionsDelayScale=true
	bReverbScale=true
	bReverbDelayScale=true
	bEchoTimeScale=true
	bDecayHFLimit=true
}
