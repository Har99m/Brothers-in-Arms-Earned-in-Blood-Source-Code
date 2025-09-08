class StaticMeshActorExplodeable extends StaticMeshActor;

var() const staticMesh		BrokenMesh;

event TakeDamage( int Damage, Pawn EventInstigator,	vector HitLocation,	vector Momentum, class<DamageType> DamageType, optional	name HitBoxName)
{
	if ( ClassIsChildOf( DamageType, Class'gbxDamageExploded' ) )
	{
		SetStaticMesh( BrokenMesh );
	}
}

event Trigger( Actor Other, Pawn EventInstigator )
{
	SetStaticMesh( BrokenMesh );
}

defaultproperties
{
}