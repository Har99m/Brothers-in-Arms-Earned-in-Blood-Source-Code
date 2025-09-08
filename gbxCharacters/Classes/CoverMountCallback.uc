// DEPRECATE THIS CLASS

class CoverMountCallback extends PawnAnimExtra;



/*
static function bool BeginAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt );

static function bool EndAnim( AnimPawn aPawn, bool fInterrupt )
{
	local Rotator NewRotation;
	local WargamePawn WGPawn;

	if (aPawn.IsA( 'WargamePawn' ) )
	{
		WGPawn = WargamePawn( aPawn );
		WGPawn.m_fDispositionAnimPlaying = false;
		WGPawn.bIsTransitioning = false;

		NewRotation = WGPawn.Rotation + Rot(0,32768,0);
		WGPawn.SetRotation( NewRotation );

		if ( WGPawn.Controller.IsA( 'gbxAIController' ) )
		{
			gbxAIController( WGPawn.Controller ).StopWaitingForCallback();
		}

		//gbxPawn(aPawn).PlayMoving();
		WGPawn.PlayWaiting();

		return true;
	}

	return false;
}
*/
