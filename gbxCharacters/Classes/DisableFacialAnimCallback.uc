// DEPRECATE THIS CLASS

class DisableFacialAnimCallback extends PawnAnimExtra;


static function bool BeginAnim( AnimPawn aPawn )
{
	local InfantryUSA	aFriendly;
	
	if ( aPawn.IsA( 'gbxPawn' ) )
	{
		gbxPawn( aPawn ).StartFlinching();

		if ( aPawn.IsA( 'InfantryUSA' ) )
		{
			aFriendly = InfantryUSA(aPawn);			
			aFriendly.DisableFacialExpression( 20.0f );
		}
	}
	return false;
}

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	local InfantryUSA	aFriendly;
	
	if ( aPawn.IsA( 'gbxPawn' ) )
	{
		gbxPawn( aPawn ).StopFlinching();

		if (!fNoStart)
		{
			if ( aPawn.IsA( 'InfantryUSA' ) )
			{
				aFriendly = InfantryUSA(aPawn);				
				aFriendly.FacialExpressionBlendingState = aFriendly.EFacialBlendingState.E_None;
				aFriendly.FacialExpressionCheckDistanceTime = aFriendly.Level.TimeSeconds;
			}
		}
	}
	
	return false;
}
