class AnimNotify_ReturnGrenadePickup extends AnimNotify_Scripted;



event Notify( Actor Owner )
{
	gbxAIController( gbxPawn( Owner ).Controller ).PickupGrenadeFromGroundCallBack();
}
