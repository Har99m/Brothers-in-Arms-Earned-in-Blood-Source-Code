//=============================================================================
// TurretMountCallback
//
//	Callback class used with turret mount animations for player pawns only.
//
//=============================================================================
class TurretMountCallback extends PawnAnimExtra;



static function bool BeginAnim( AnimPawn aPawn );

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	local WargamePawn WGPawn;

	if (aPawn.IsA( 'WargamePawn' ) )
	{
		WGPawn = WargamePawn( aPawn );
		WGPawn.m_fDispositionAnimPlaying = false;

		if ( WGPawn.Controller.bIsHumanPlayer )
		{
			if ( WGPawn.bIsManningTurret )
				WGPawn.CompleteTurretDismount();
			else
				WGPawn.CompleteTurretMount( fNoStart );
		}

		WGPawn.PlayWaiting();
		WGPawn.PlayMoving();

		return true;
	}

	return false;
}
