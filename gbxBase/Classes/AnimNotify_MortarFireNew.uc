class AnimNotify_MortarFireNew extends AnimNotify_Scripted;

event Notify( Actor Owner )
{
	local gbxPawn WGPawn;

	WGPawn = gbxPawn( Owner );
	if ( WGPawn != None )
	{
		WGPawn.MortarFire();
	}
}
