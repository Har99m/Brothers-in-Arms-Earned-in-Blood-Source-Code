class DynamicProjector extends Projector;

var transient Vector  OldLocation;
var transient rotator OldRotation;

simulated function Tick(float DeltaTime)
{
	if ((Location != OldLocation) || (OldRotation != Rotation))
	{
		DetachProjector(True);
		AttachProjector();
	}
	OldLocation = Location;
	OldRotation = Rotation;
}

defaultproperties
{
	Texture=Texture'Engine.S_ProjectorDynamic'
	bDynamicAttach=True
	bStatic=False
	bLevelStatic=False

	bProjFlag_Shadow=False
	bProjFlag_VehicleShadow=False
	bProjFlag_LevelShadow=False
	bProjFlag_Blood=False
	bProjFlag_Bullet=False
	bProjFlag_Blast=False
	bProjFlag_SAVIcon=False
	bProjFlag_ObjectiveIcon=False
	bProjFlag_CommandRing=False
}
