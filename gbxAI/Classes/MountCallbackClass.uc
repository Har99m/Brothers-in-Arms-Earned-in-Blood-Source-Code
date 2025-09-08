//=============================================================================
// MountCallbackClass.uc
//
//	This is an interface for callback classes used by the MountController.
//	The MountController calls MountFinished() when a mount action has
//	completed.
//
//=============================================================================
class MountCallbackClass extends Object;



static function MountFinished( gbxPawn gbxP, bool bSuccess, EMountAction MountAction );
//static function ManeuverFinished( WargamePawn WGPawn, bool bSuccess );
