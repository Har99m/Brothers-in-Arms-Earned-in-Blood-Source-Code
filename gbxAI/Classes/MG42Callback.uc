class MG42Callback extends MountCallbackClass;



static function MountFinished( gbxPawn gbxP, bool bSuccess, EMountAction MountAction )
{
	if ( gbxP.Controller.IsA( 'MindMG42Gunner' ) )
	{
		MindMG42Gunner( gbxP.Controller ).MountOrDismountFinished( bSuccess, MountAction );
	}
}
