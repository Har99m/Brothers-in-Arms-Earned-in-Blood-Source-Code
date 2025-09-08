class PrepareGrenadeThrowCallback extends PawnAnimHandSwitchCallback;



static function bool BeginAnim( AnimPawn aPawn )
{
	return true;
}

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterupt )
{
	if( WargamePawn( aPawn ) != None )
	{
		WargamePawn( aPawn ).PlayThrow(1);
	}
	return true;
}
