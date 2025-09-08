//=============================================================================
// PawnAnimFireCallback
//
//	This is a wrapper for BeginState and EndState functionality for an animation a pawn is running
//  It handles running the reload animation after the fire animation if the gun is empty.
//
//=============================================================================
class PawnAnimFireCallback extends PawnAnimExtra;



static function bool BeginAnim( AnimPawn aPawn );

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	if (aPawn.Controller.ReloadAfterWeaponFire() && aPawn.Weapon.NeedsToReload() && (aPawn.Controller.IsA('gbxAIController') || aPawn.Weapon.IsA('WeapDEPanzerfaust') || aPawn.Weapon.IsA('WeapUSBazooka')))
	{
		aPawn.Weapon.ForceReload();
		return true;
	}

	return false;
}
