class CamOldMovie extends CameraEffect
	native
	editinlinenew
	collapsecategories;


var transient const editconst BuiltInRenderTargetPtr RenderTargetA;
var color	        GlobalColor;

simulated function bool UpdateCameraEffect(float DeltaTime)
{
	return false;
}

defaultproperties
{
	GlobalColor=(R=200,G=177,B=182,A=200) // GBX Color 127 = 1x, 255 = 2x, Alpha is monocrhome: 0 = full color, 255 = black & white
}
