class MountHalftrackPassengerCallback extends MountCallbackClass;


static function MountFinished( gbxPawn gbxP, bool bSuccess, EMountAction MountAction )
{
	MindHalftrackPassenger( gbxP.Controller ).MountOrDismountFinished( bSuccess, MountAction );
}
