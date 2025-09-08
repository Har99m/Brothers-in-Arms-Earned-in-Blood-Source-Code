class FlakVReloadCallback extends PawnAnimExtra;

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	if ( gbxPawn( aPawn ).Turret != None )
	{
		gbxPawn( aPawn ).Turret.ReloadFinished();
		return true;
	}

	return false;
}