class CamOverlay extends CameraEffect
	native
	editinlinenew
	collapsecategories;


var() color		OverlayColor;
var() Material	OverlayMaterial;

simulated function bool UpdateCameraEffect(float DeltaTime)
{
    return false;   // return true if the effect is 'done'
}

defaultproperties
{
	OverlayColor=(R=255,G=255,B=255,A=255)
}
