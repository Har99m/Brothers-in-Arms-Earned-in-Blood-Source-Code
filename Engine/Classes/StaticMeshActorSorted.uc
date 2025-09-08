// Polgyon back-to-front sorted for alphablending at runtime

class StaticMeshActorSorted extends StaticMeshActor
	native
	placeable;
	
var float RecalcDistance;   // How far the POV needs to move before the polygons are re-sorted

var transient   int             IndexBufferPtr[2]; // FRawIndexBuffer*
var transient   StaticMesh      IndicesFromMesh[2];// Sanity check to make sure the 'StaticMesh' field hasnt changed on us
var transient   vector          SortedPOV[2];      // Point-of-view of the last sorted position

defaultproperties
{
	DrawType=DT_StaticMeshSorted
	
	RecalcDistance=512.0
}
