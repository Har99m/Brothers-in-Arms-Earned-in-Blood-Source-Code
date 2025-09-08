class gbxTargetPawn extends gbxPawn;

simulated function PostNetBeginPlay()
{
	SetCollision(false,false,false);
	SetPhysics(PHYS_None);
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,	Vector momentum, class<DamageType> damageType, optional name HitBoxName)
{
}
	
function SetMovementPhysics()
{
	SetPhysics(PHYS_None);
}

defaultproperties
{
	// don't change the default Physics property otherwise guys fall through terrain!!!
	Physics=PHYS_None

	DrawType=DT_None
	bCanCrouch=false
}
