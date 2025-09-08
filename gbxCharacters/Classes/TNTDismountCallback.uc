class TNTDismountCallback extends PawnAnimExtra;

static function bool BeginAnim( AnimPawn aPawn ) 
{
	return true;
}

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	if ( aPawn != None && aPawn.IsA( 'gbxPawn' ) )
	{
		gbxPawn( aPawn ).TNTDismountAnimFinished();
	}

	return true;
}