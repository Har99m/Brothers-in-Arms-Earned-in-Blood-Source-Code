//=============================================================================
// Basically just the Unreal trigger, with an extra field for the mask test.
//=============================================================================
class gbxTrigger extends Trigger;



var int		m_nCurMask;
var()	int	m_nSetMask;
var()	export	editinline	array<MaskTestInfo>		m_TestMasks;

function CheckMask( Pawn EventInstigator)
{
	local int		i;

	for( i = 0; i < m_TestMasks.Length; i++ )
		if (m_TestMasks[ i ].m_nTestMask == m_nCurMask)
			TriggerEvent( m_TestMasks[ i ].m_szMaskEvent, self, EventInstigator );
}

function Trigger(actor Other, pawn EventInstigator)
{
	super.Trigger(Other,EventInstigator);

	if ((gbxTrigger(Other) != None) && (gbxTrigger(Other).m_nSetMask >= 0))
		m_nCurMask = m_nCurMask | (1 << gbxTrigger(Other).m_nSetMask);
	CheckMask( EventInstigator );
}

// bTraceListeners must be true for this to be triggered
event TraceTouch( Actor	Other, vector TouchLocation, vector	TouchNormal, vector	End, vector	Start, vector Extent, int TraceFlags )
{
	if ( bInitiallyActive && (TriggerType == TT_Shoot) && (Other != None) && (Other.Instigator != None) && (Other.IsA('WeaponFire') ) )
	{
		if ( ReTriggerDelay > 0 )
		{
			if ( Level.TimeSeconds - TriggerTime < ReTriggerDelay )
				return;
			TriggerTime = Level.TimeSeconds;
		}
		// Broadcast the Trigger message to all matching actors.
		TriggerEvent(Event, self, Other.Instigator);

		if( Message != "" )
			// Send a string message to the toucher.
			Other.Instigator.ClientMessage( Message );
	}
}

defaultproperties
{
	m_nSetMask=0
}
