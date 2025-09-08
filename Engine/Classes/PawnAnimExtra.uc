//=============================================================================
// PawnAnimExtra
//
//	This is a wrapper for BeginState and EndState functionality for an animation a Pawn is running
//
//=============================================================================
class PawnAnimExtra extends Object;



static function bool BeginAnim( AnimPawn aPawn );
static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt );
