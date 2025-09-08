class AnimNotify_MeleeStrikeNew extends AnimNotify_Scripted;

var() enum ENotifyDesc
{
	Melee_Lunge,
	Melee_Strike,
} StrikeType;

event Notify( Actor Owner )
{
	local gbxPawn WGPawn;

	WGPawn = gbxPawn( Owner );
	if ( WGPawn != None )
	{
		if ( StrikeType == Melee_Lunge )
		{
			WGPawn.DoMeleeLunge();
		}
		else
		{
			WGPawn.CheckMeleeSuccess();
		}
	}
}
