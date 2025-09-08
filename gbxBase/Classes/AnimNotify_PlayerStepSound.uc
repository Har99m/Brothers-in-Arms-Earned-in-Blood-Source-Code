class AnimNotify_PlayerStepSound extends AnimNotify_Scripted;

var() int	nSide;
var() bool	bTurn;

event Notify( Actor Owner )
{
	local	gbxPawn	aPawn;
	
	aPawn = gbxPawn(Owner);
	if (aPawn != None)
	{
		if (bTurn)
			aPawn.FootTurnImpact( nSide );
		else
			aPawn.FootStepping( nSide );
	}
}
