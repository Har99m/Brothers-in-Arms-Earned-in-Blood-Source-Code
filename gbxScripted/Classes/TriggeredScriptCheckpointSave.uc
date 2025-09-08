//=============================================================================
// TriggeredScriptCheckpointSave.
// Created by: Dorian Gorski
//=============================================================================
class TriggeredScriptCheckpointSave extends TriggeredScript
	placeable;

var(Events) int numCheckpoint;
var(Events) bool fSaveCustom;
var(Events) string szCustomMapName;

state Triggered
{
	function OnTrigger()
	{
		// Trigger once
	}

	Begin:

	ACTION_SaveMemoryReport( Level.LocalizationFilename $ "_checkpoint_" $ numCheckpoint );
	ACTION_CheckPointSave( numCheckpoint, , Event, fSaveCustom, szCustomMapName );

	ScriptEnd:
}
