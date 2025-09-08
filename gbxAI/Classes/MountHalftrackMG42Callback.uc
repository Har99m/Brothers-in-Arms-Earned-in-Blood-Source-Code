class MountHalftrackMG42Callback extends MountCallbackClass;


static function MountFinished( gbxPawn gbxP, bool bSuccess, EMountAction MountAction )
{
	MindHalftrackMG42Gunner( gbxP.Controller ).MountOrDismountFinished( bSuccess, MountAction );
}
