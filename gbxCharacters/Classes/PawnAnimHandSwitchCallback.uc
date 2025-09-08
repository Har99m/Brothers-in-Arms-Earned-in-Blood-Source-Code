//=============================================================================
// PawnAnimHandSwitchCallback
//
//	This is a wrapper for BeginState and EndState functionality for an animation a pawn is running
//  It handles switching the hand the weapon is attached to before and after the animation.
//
//=============================================================================
class PawnAnimHandSwitchCallback extends PawnAnimExtra;



static function bool BeginAnim( AnimPawn aPawn )
{
	if ((gbxPawn(aPawn) != None) && (aPawn.Weapon != None))
	{
		gbxPawn(aPawn).m_fWeaponRightHand = false;
		aPawn.Weapon.AttachToPawn( aPawn );
		return true;
	}

	return false;
}

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	if (fNoStart)
	{
		return false;
	}

	if (gbxPawn(aPawn) != None)
	{
		gbxPawn(aPawn).m_fWeaponRightHand = true;
		aPawn.Weapon.AttachToPawn( aPawn );
		return true;
	}

	return false;
}
