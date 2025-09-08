//=============================================================================
//	TriggeredScriptCheckpointSaveData
//	Created by: Ryan Conlon
//	Description:
//		This actor handles save data from checkpoints. A mapper must attach an 
//		event. When this actor is triggered, it sets its TagValue to 1 and saves
//		off the checkpoint data. When the map is loaded, each of these actors 
//		checks if the checkpoint is being loaded and also checks the TagValue, 
//		triggering that event if it was previously triggered.
//=============================================================================
class TriggeredScriptCheckpointSaveData extends TriggeredScript
	placeable;

var()	name	AttachedEvent;
var()	name	TagName;
var		int		TagValue;
var		int		iCheckpointID;

state Default
{
	Begin:
		if( Level.Game.GameReplicationInfo.GameType == GT_SKIRMISH )
			iCheckpointID = Level.MissionManager.SkirmishGetCheckpointID();
		else
			iCheckpointID = Level.MissionManager.GetCheckpointID();

		if( iCheckpointID > 0 )	// if true, a checkpoint has been loaded
		{
			ACTION_LoadSavedValues();
			ACTION_GetSavedValue( TagName, TagValue );

			if( TagValue > 0 )	// if true, trigger the attached event
			{
				if( AttachedEvent != '' )
				{
					sleep(0.25);
					ACTION_TriggerEvent( AttachedEvent );
				}
			}
		}

	ScriptEnd:
}

state Triggered
{
	function OnTrigger()
	{
		// Trigger once
	}

	Begin:

		TagValue=1;
		if( TagName != '' )
			ACTION_SaveScriptValue( TagName, TagValue );

	ScriptEnd:
}

defaultproperties
{
	TagValue=0

	iCheckpointID=0
}
