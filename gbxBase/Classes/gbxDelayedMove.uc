//=============================================================================
// TriggeredScriptDelayedMove.
// 
// Interface to TriggeredScriptDelayedMove
//=============================================================================
class gbxDelayedMove extends Actor
	placeable;

var(Events) float fDelay;

//var name				Unit_DE;
//var name				nmPath;

var name				m_TriggerTag;
var name				m_MatchTag;
var int					m_Location;

defaultproperties
{
	m_TriggerTag='';
	m_MatchTag='';
	m_Location=0;
}