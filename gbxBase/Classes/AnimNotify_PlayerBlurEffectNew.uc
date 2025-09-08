class AnimNotify_PlayerBlurEffectNew extends AnimNotify_Scripted;

var() bool	bEnable;

event Notify( Actor Owner )
{
	local	gbxPawn	aPawn;
	
	aPawn = gbxPawn(Owner);
	if ((aPawn != None) && (aPawn.IsA('gbxPlayerPawn')))
	{
		if (bEnable)
		{
			aPawn.BeginTraumaCam();
		}
		else
		{
			aPawn.EndTraumaCam();
		}
	}
}
