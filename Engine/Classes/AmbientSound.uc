//=============================================================================
// Ambient sound, sits there and emits its sound.  This class is no different
// than placing any other actor in a level and setting its ambient sound.
//=============================================================================
class AmbientSound extends Keypoint;

function PostBeginPlay()
{
	local Sound NewSound;

	Super.PostBeginPlay();
	
	// Replace the ambient sound with a cue variation
	if( AmbientSound != None )
	{
		NewSound = GetCueVariationFromSound( AmbientSound );

		if( NewSound != None )
		{
			Log( "*****SJP: Replacing my AmbientSound with '"$NewSound$"'", 'SJP' );
			AmbientSound = NewSound;
		}
	}
}

defaultproperties
{
	 Texture=Texture'Engine.S_Ambient'
	 //SoundRadius=64
	 SoundVolume=255
	 //SoundPitch=64
     RemoteRole=ROLE_None
}
