//=============================================================================
// PathNode.
//=============================================================================
class PathNode extends NavigationPoint
	placeable
	native;


var Material PathNodeTextures[4];

cpptext
{
	virtual void Modify();
	virtual void PostEditMove();
	virtual void PostEditChange();
	virtual void Spawned();
	virtual void Destroy();
	virtual void CheckForErrors();
	virtual UBOOL ReviewPath(APawn* Scout);
	virtual void CheckSymmetry(UActorLite* Other);
	virtual INT AddMyMarker(AActor *S);
}


defaultproperties
{
	SoundVolume=128
	Texture=Texture'Engine.S_PathNode'

	PathNodeTextures(0)=Texture'Engine.S_PathNode'
	PathNodeTextures(1)=Texture'Engine.S_PathNode_yellow'
	PathNodeTextures(2)=Texture'Engine.S_PathNode_blue'
	PathNodeTextures(3)=Texture'Engine.S_PathNode_green'
}
