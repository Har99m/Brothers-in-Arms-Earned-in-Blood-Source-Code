class MortarCallback extends PawnAnimExtra;

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	local gbxPawn gbxP;

	gbxP = gbxPawn( aPawn );
	if ( gbxP.Turret != None && gbxP.Turret.IsA( 'WeapDEMortar' ) )
	{
		WeapDEMortar( gbxP.Turret ).NotifyLoadShellAnimEnd();
	}

	return true;
}