//=============================================================================
// TriggeredScriptDelayedMove.
// Accessor to gbxDelayedMove
//=============================================================================
class TriggeredScriptDelayedMove extends gbxDelayedMove
	placeable;

var TriggeredScriptSIManager m_TS;
var gbxMessageSI.SIData	m_Process;

state ProcessMove
{
	function OnTrigger()
	{
		GoToState( 'Triggered' );
	}

	function Trigger( Actor Other, Pawn EventInstigator )
	{
		GotoState( 'Triggered' );
	}

	Begin:

		if ( m_TS != None )
		{
			if( m_Process.Unit_DE != None )
			{
				sleep(fDelay);
				m_TS.DoOrderFinal( m_Process, m_MatchTag, m_TriggerTag, m_Location );
			}
			else
			{
				log( "ERROR: m_Process is None!", 'TriggeredScript' );
				GoToState( 'Triggered' );
			}
		}
		else
		{
			log( "ERROR: TriggeredScript NOT specified!", 'TriggeredScript' );
			GoToState( 'Triggered' );
		}

	ScriptEnd:
}

state Triggered
{
	function OnTrigger()
	{
		// Do nothing
	}

	Begin:
	
	ScriptEnd:
}

defaultproperties
{
	m_TS=None
	bHidden=true
}