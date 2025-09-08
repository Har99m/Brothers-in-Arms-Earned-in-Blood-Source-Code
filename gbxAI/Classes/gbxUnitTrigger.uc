//=============================================================================
// Basically just the Unreal trigger, with an extra field for the mask test.
//=============================================================================
class gbxUnitTrigger extends gbxTrigger;



//
// See whether the other actor is relevant to this trigger.
//
function bool IsRelevant( actor Other )
{
	local gbxPawn	aPawn;
	
	if( !bInitiallyActive )
		return false;

	if( MatchTag != '' )
	{
		if (Other.Tag != MatchTag)
		{
			aPawn = gbxPawn(Other);
			if (aPawn != None)
			{
				if (aPawn.MyUnit.Tag != MatchTag)
					return false;
			}
			else
				return false;
		}
	}

	switch( TriggerType )
	{
	case TT_HumanPlayerProximity:
			return (Pawn(Other) != None) && Pawn(Other).IsHumanControlled();
		case TT_PlayerProximity:
			return (Pawn(Other) != None) && (Pawn(Other).IsPlayerPawn() || Pawn(Other).WasPlayerPawn());
		case TT_PawnProximity:
			return (Pawn(Other) != None) && Pawn(Other).CanTrigger(self);
		case TT_ClassProximity:
			return ClassIsChildOf(Other.Class, ClassProximityType);
		case TT_AnyProximity:
			return true;
		case TT_Shoot:
			return ( (Projectile(Other) != None) && (Projectile(Other).Damage >= DamageThreshold) );
	}
}
