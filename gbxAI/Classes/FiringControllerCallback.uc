class FiringControllerCallback extends MountCallbackClass;



static function MountFinished( gbxPawn gbxP, bool bSuccess, EMountAction MountAction )
{
	local FiringControllerBase FireCtrl;

	if ( gbxP.Controller.IsA( 'Mind' ) )
	{
		FireCtrl = Mind( gbxP.Controller ).GetFiringController();
		FireCtrl.MountFinished( bSuccess, MountAction );
	}
}
