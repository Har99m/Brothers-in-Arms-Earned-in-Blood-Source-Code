//=============================================================================
// StaticMeshActorSwitch.
//=============================================================================
class StaticMeshActorSwitch extends StaticMeshActorDynamic
	placeable;

var(Events) const StaticMesh SM_Switch;

event Trigger( Actor Other, Pawn EventInstigator )
{
	SetStaticMesh( SM_Switch );
}