/////////////////////////////////////////////////////////////////////////
/// PerceptionGrenadeNotify
///
/// Used by pawns to notify nearby pawns about a grenade they discovered
/////////////////////////////////////////////////////////////////////////
class PerceptionGrenadeNotify extends Perception;



var gbxExplosive Grenade;				/// The grenade to tell everyone around us about

function AffectMind( Mind aMind )
{
	if( Grenade != None )
	{
		aMind.SeeGrenade( Grenade, false );
	}
}

function AffectUnit( Unit aUnit, float assumedDistanceFromUnit )
{
	aUnit.DoSuppressionGrenade();
}

event bool ActorWasDeleted( Actor anActor )
{
	Super.ActorWasDeleted( anActor );
	if (Grenade == anActor)
	{
		Grenade = None;
	}
	return false;
}

defaultproperties
{
	bDupable=false
}
