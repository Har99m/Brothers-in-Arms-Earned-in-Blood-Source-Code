class MeleeAttackCallback extends PawnAnimExtra;



static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	local WargamePawn WGPawn;

	if (aPawn.IsA( 'WargamePawn' ) )
	{
		WGPawn = WargamePawn( aPawn );
		WGPawn.m_fDispositionAnimPlaying = false;
		WGPawn.StopTransitioning();

		WGPawn.PlayWaiting();
		WGPawn.PlayMoving();

		if ( WGPawn.Controller.IsA( 'gbxAIController' ) )
		{
			gbxAIController( WGPawn.Controller ).NotifyMeleeAnimFinished();
		}
		return true;
	}

	return false;
}
