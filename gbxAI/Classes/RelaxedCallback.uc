class RelaxedCallback extends MountCallbackClass;

static function MountFinished( gbxPawn gbxP, bool bSuccess, EMountAction MountAction )
{
	if ( gbxP.Controller.IsA( 'Mind' ) )
	{
		Mind( gbxP.Controller ).NotifyRelaxed();
	}
}