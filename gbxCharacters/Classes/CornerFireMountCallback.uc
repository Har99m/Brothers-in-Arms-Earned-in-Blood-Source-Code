class CornerFireMountCallback extends PawnAnimExtra;



static function bool BeginAnim( AnimPawn aPawn )
{
	local WargamePawn WGPawn;

	// Pop the pawn's location out to the new corner-firing position before playing the animation.
	if ( aPawn.IsA( 'WargamePawn' ) )
	{
		aPawn.SetLocation( WargamePawn( aPawn ).OutCornerPosition );
		WGPawn = WargamePawn( aPawn );
		WGPawn.Shadow.UpdateShadow();
		WGPawn.TeamLogoShadow.UpdateShadow();
	}

	return true;
}

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	local WargamePawn WGPawn;

	if (aPawn.IsA( 'WargamePawn' ) )
	{
		WGPawn = WargamePawn( aPawn );
		//WGPawn.bNoTurnBody = true;
		WGPawn.m_fDispositionAnimPlaying = false;
		WGPawn.StopTransitioning();

		WGPawn.PlayWaiting( true );

		return true;
	}

	return false;
}
