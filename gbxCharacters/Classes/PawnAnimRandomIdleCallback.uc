//=============================================================================
// PawnAnimRandomIdleCallback
//
//	This is a wrapper for BeginState and EndState functionality for an animation a pawn is running
//	This takes care of starting another random idle at the end of one animation in the loop.  If I don't do this, they
//  loop the same anim over and over again, which looks odd.
//
//=============================================================================
class PawnAnimRandomIdleCallback extends PawnAnimExtra;



static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	if (fNoStart)
		return false;

	if (fInterrupt)
		return false;
		
	if ( !aPawn.bIsManningTurret && gbxPawn(aPawn) != None && gbxPawn(aPawn).PawnAnimInfoClass != None )
	{
		// GBX:PAD: OK.  This really sucks, but I've hardcoded in this 90, which is the animation priority for idles.
		// I'll have to ultimately figure out a better place to define these constants that is accessible elsewhere.
		aPawn.AddAnimToQueue(gbxPawn(aPawn).PawnAnimInfoClass.Static.PawnIdleAnim( aPawn ), 90, false, true, false, 1.0, 0.15, class'PawnAnimRandomIdleCallback');
		return true;
	}

	if ( aPawn.Controller.IsA( 'gbxAIController' ) )
		gbxAIController( aPawn.Controller ).NotifyIdleFinished();

	return false;
}
