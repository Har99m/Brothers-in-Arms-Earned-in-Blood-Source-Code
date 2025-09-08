class AnimNotify_TankGrenadedZoomIn extends AnimNotify_Scripted;


event Notify( Actor Owner )
{
	if (Owner.IsA('gbxPawn'))
	{
		gbxPawn( Owner ).TankGrenadeAnimZoomIn();
	}
}
