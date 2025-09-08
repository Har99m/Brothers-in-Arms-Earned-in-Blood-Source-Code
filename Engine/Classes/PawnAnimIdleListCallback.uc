//=============================================================================
// PawnAnimIdleListCallback
//
//	This is a wrapper for BeginState and EndState functionality for an animation a pawn is running
//	This takes care of starting another random idle at the end of one animation in the loop.  If I don't do this, they
//  loop the same anim over and over again, which looks odd.
//
//=============================================================================
class PawnAnimIdleListCallback extends PawnAnimExtra;



static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	//local	int	nIdx;
	
	if (fNoStart)
		return false;

	aPawn.m_fRunNextQueueIdle = true;
	
	return true;
}
