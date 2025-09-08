class NavigationControllerCallback extends MountCallbackClass;


static function MountFinished( gbxPawn gbxP, bool bSuccess, EMountAction MountAction )
{
	local NavigationController NavCtrl;

	if ( gbxP.Controller.IsA( 'Mind' ) )
	{
		NavCtrl = Mind( gbxP.Controller ).NavigationController;
		if (NavCtrl != None)
			NavCtrl.MountFinished( bSuccess, MountAction );
	}
}
