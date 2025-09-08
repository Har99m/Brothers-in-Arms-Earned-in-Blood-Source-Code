//=============================================================================
// MountControllerAnimCallback.uc
//
//	This callback class is used for mount animations fired off by the
//	MountController.
//
//=============================================================================
class MountControllerAnimCallback extends PawnAnimExtra;



static function bool EndAnim( AnimPawn aPawn, bool bNoStart, bool fInterrupt )
{
	local MountController MountCtrl;
	if ( aPawn.Controller.IsA( 'Mind' ) )
	{
		MountCtrl = Mind( aPawn.Controller ).GetMountController();
		MountCtrl.AnimationFinished();
	}

	return true;
}
