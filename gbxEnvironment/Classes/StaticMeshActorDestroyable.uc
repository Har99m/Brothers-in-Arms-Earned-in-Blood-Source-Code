//=============================================================================
// StaticMeshActorDestroyable.
// An actor that is drawn using a static mesh(a mesh that never changes, and
// can be cached in video memory, resulting in a speed boost).  This extends the
// standard StaticMeshActor, but sets the static flag so it can be destroyed.
//=============================================================================

class StaticMeshActorDestroyable extends StaticMeshActor
	placeable;



defaultproperties
{
	DrawType=DT_StaticMesh
	bEdShouldSnap=True
	bStatic=False
	bStaticLighting=True
	bShadowCast=True
	bCollideActors=True
	bBlockActors=True
	bBlockPlayers=True
	bBlockKarma=True
	bWorldGeometry=True
    CollisionHeight=+000001.000000
	CollisionRadius=+000001.000000
	bAcceptsProjectors=True
	bExactProjectileCollision=true

	bNetInitialRotation=true
}
