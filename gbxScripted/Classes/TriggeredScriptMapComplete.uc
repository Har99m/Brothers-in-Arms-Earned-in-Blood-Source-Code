//=============================================================================
// TriggeredScriptMapComplete.
//=============================================================================
class TriggeredScriptMapComplete extends TriggeredScript
	placeable;

state Triggered
{
	Begin:

	ACTION_SaveMemoryReport( Level.LocalizationFilename $ "_end" );
	ACTION_DisplayMapStats();

	ScriptEnd:
}
