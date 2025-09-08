class AnimNotify_ReturnGrenade extends AnimNotify_Scripted;



event Notify( Actor Owner )
{
	gbxAIController( gbxPawn( Owner ).Controller ).GrenadeTossFromGroundCallBack();
}
