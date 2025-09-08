class CornerFireDismountCallback extends PawnAnimExtra;



static function bool BeginAnim( AnimPawn aPawn );
/*
{
	//gbxPawn(aPawn).m_fDispositionAnimPlaying = true;
	//gbxPawn(aPawn).m_fStartDispositionChange = true;
	return true;
}
*/

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	local WargamePawn WGPawn;

	if (aPawn.IsA( 'WargamePawn' ) )
	{
		WGPawn = WargamePawn( aPawn );
		WGPawn.m_fDispositionAnimPlaying = false;
		WGPawn.StopTransitioning();

		WGPawn.SetLocation( WargamePawn( aPawn ).LastCornerPosition );

		WGPawn.bNoTurnBody = false;
		WGPawn.Shadow.UpdateShadow();
		WGPawn.TeamLogoShadow.UpdateShadow();

		WGPawn.PlayWaiting( true );

		return true;
	}

	return false;
}
