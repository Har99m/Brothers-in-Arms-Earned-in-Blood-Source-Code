//=============================================================================
// Object to facilitate loading a checkpoint state when the map is loaded
//
// << GBX/PAD:created -- entire file
//
//=============================================================================

class CheckpointManager extends Info
	placeable;



var()	export	editinline	array<name>				CheckpointEvents;		// A list of Events to fire depending on which checkpoint is loaded.

function PostLoadGame()
{
	SetTimer( 0.1, false );
}

function Timer()
{
	local int nIdx;
	
	if (Level.Game.IsA('WargameSkirmish'))
	{
		nIdx = Level.MissionManager.SkirmishGetCheckpointID();
	}
	else
	{
		nIdx = Level.MissionManager.GetCheckpointID();
	}
	
	log(self$".PostLoadGame() - "$nIdx$" - "$CheckpointEvents[ nIdx ]);
	TriggerEvent( CheckpointEvents[ nIdx ], self, None );
}

defaultproperties
{
     bStatic=False
     bHidden=True
	 Texture=Texture'Engine.S_Keypoint'
}
