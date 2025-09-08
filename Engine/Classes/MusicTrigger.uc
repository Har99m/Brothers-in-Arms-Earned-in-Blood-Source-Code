class MusicTrigger extends Triggers;



var()				string		Song;
var()				float		FadeInTime;
var()				float		FadeOutTime;
var()				bool		FadeOutAllSongs;

var 	transient	int			SongHandle;
var		transient	bool		Triggered;

function Trigger( Actor Other, Pawn EventInstigator )
{
	if( !Triggered )
	{
		Triggered	= true;

		if( FadeOutAllSongs )
		StopAllMusic( FadeOutTime );

		SongHandle	= PlayMusic( Song, FadeInTime );
	}
	else
	{
		Triggered	= false;

		if( SongHandle != -1 )
		{
			StopMusic( SongHandle, FadeOutTime );
		}
		else
		{
			Log("WARNING: invalid song handle");
		}
	}
}

defaultproperties
{
	Texture=Texture'Engine.S_TriggerMusic'
	bCollideActors=False
}
