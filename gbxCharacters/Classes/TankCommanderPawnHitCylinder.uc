//=============================================================================
// TankCommanderPawnHitCylinder:  Actor used for the hittable collision cylinder
//=============================================================================

class TankCommanderPawnHitCylinder extends gbxPawn;

var TankCommanderPawn MyTankCommanderPawn;


function SetTankCommanderPawn(TankCommanderPawn TCP)
{
	MyTankCommanderPawn = TCP;
	Health = TCP.Health;
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
						Vector momentum, class<DamageType> damageType, optional name HitBoxName)
{
	// check for friendly fire...
	if (MyTankCommanderPawn != None)
	{
		if (MyTankCommanderPawn.SameTeamAs(instigatedBy))
			return;

		MyTankCommanderPawn.TakeDamage(Damage, instigatedBy, hitlocation, momentum, damageType);

		Health = MyTankCommanderPawn.Health;

		if (Health < 0)
		{
			SetCollision(false, false, false);
		}
	}
}

simulated event bool TargetFriendly( Vector aHitLoc, Pawn SourcePawn, bool bFiring )
{
	local bool value;

	value = Super.TargetFriendly( aHitLoc, SourcePawn, bFiring );

	if( Level.NetMode == NM_Standalone && MyTankCommanderPawn.SameTeamAs(SourcePawn) )
	{
		MyTankCommanderPawn.m_flLastDisplayPawnInfo = Level.TimeSeconds;
		MyTankCommanderPawn.bPawnInfoIconOnly = false;

		if (bFiring)
		{
			MyTankCommanderPawn.m_flLastDisplayPawnNoShoot = Level.TimeSeconds;
		}

		return !bHidden;
	}

	return false;
}


defaultproperties
{
	CollisionHeight=30
	CollisionRadius=30
	BaseEyeHeight=25
	EyeHeight=25

	bCollideActors=true
	bCollideWorld=false
	bBlockActors=true
	bBlockPlayers=false
	bProjTarget=true
	bCollideSkeletalMesh=false
	bCollideWhenPlacing=false

	bHidden=false

	Physics=PHYS_None

	bUsesHoldRifleAnim=false
}
