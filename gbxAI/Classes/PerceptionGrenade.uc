/////////////////////////////////////////////////////////////////////////
/// PerceptionGrenade
///
/// Used by grenades to notify observant pawns about the grenade
/////////////////////////////////////////////////////////////////////////
class PerceptionGrenade extends Perception;



function AffectMind( Mind aMind )
{
	local gbxExplosive gExplosive;

	local float DistToGrenade;
	gExplosive = gbxExplosive(Sender);

	DistToGrenade = VSize( aMind.WGPawn.Location - gExplosive.Location );
	//NAC:our own teammates are always aware of when I throw a grenade, get them the heck out of the way
	if (gExplosive.Instigator.SameTeamAs(aMind.WGPawn) && DistToGrenade < gExplosive.DamageRadius)
	{
		aMind.SeeGrenade( gExplosive, true );
	}

	// Only notify this mind if I'm mostly in front of it's owner, or if it's really close
	else if( IsExplosiveInView( aMind.WGPawn, gExplosive ) || DistToGrenade < 128.0 )
	{
		aMind.SeeGrenade( gExplosive, true );
	}
}

function AffectUnit( Unit aUnit, float assumedDistanceFromUnit )
{
	aUnit.DoSuppressionGrenade();
}

function bool IsExplosiveInView( AnimPawn aPawn, gbxExplosive gExplosive )
{
	return Vector( aPawn.GetBoneRotation( aPawn.ScriptedViewBoneName ) ) dot Normal( gExplosive.Location - aPawn.Location ) > 0.31; // ~ 72 deg.
}

defaultproperties
{
	bBroadcastLOSBlocked = true;
}
