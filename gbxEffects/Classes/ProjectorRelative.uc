class ProjectorRelative extends Projector
    native;

var actor   RelParent;
var vector  RelLocation;
var rotator RelRotation;
var int     RelRoll;    // Roll is destroyed due to the math and must be explicitly managed
var float	RelParentSetTime;  // keep track of when Parent was set so we can remove the oldest one when there's too many


simulated native function SetRelativeProjector(actor Parent, optional vector WorldSpacePosition, optional rotator WorldSpaceRotation);
simulated native function UpdateRelativeProjector();

simulated function Tick(float DeltaTime)
{
    Super.Tick(DeltaTime);
    if (RelParent != None)
    {
        UpdateRelativeProjector();
    	DetachProjector();
    	AttachProjector(RelParent);
    }
}

defaultproperties
{
	bStatic=False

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
