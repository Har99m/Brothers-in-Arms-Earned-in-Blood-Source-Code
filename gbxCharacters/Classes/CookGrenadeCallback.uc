class CookGrenadeCallback extends PawnAnimHandSwitchCallback;



static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterupt )
{
	// Don't switch back hands!
	return true;
}
