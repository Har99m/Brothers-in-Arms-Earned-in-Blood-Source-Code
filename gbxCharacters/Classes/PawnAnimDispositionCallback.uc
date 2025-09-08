//=============================================================================
// PawnAnimDispositionCallback
//
//	This is a wrapper for BeginState and EndState functionality for an animation a pawn is running
//	This takes care of resetting flags related to the pawns disposition (e.g. crouched, wall hug, etc).
//
//=============================================================================
class PawnAnimDispositionCallback extends PawnAnimExtra;



static function bool BeginAnim( AnimPawn aPawn )
{
	if (gbxPawn(aPawn) != None)
	{
		gbxPawn(aPawn).m_fDispositionAnimPlaying = true;
//		gbxPawn(aPawn).m_fStartDispositionChange = false;

		return true;
	}

	return false;
}

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	local WargamePawn WGPawn;

	/*
	if (fNoStart)
	{
		return false;
	}
	*/

	if (aPawn.IsA( 'WargamePawn' ) )
	{
		WGPawn = WargamePawn( aPawn );
		WGPawn.m_fDispositionAnimPlaying = false;
		WGPawn.StopTransitioning();

		if ( fNoStart )
			return false;

		if (!WGPawn.bIsCrouched)
			WGPawn.m_bIsCowering = false;
			
		WGPawn.PlayWaiting();
		WGPawn.PlayMoving();

		return true;
	}

	return false;
}
