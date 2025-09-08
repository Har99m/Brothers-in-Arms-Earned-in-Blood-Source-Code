class AnimNotify_HeadLookAt extends AnimNotify_Scripted;



var() bool m_bEnabled;

event Notify( Actor Owner )
{
	if (AnimPawn(Owner) != None)
	{
		if (!m_bEnabled)
		{
			AnimPawn(Owner).ResetLookAt( true, true, false );
		}
		AnimPawn(Owner).bDoHeadTurn = m_bEnabled;
	}
}
