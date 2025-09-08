class CamHighDynamicRange extends CameraEffect
	native
	editinlinenew
	collapsecategories;

var transient const editconst BuiltInRenderTargetPtr RenderTargetA;
var transient const editconst BuiltInRenderTargetPtr RenderTargetB;
var Color	EarlyColor;
var Color	LateColor;

var float FilterScale[ 3 ];

simulated function bool UpdateCameraEffect(float DeltaTime)
{
    return false;   // return true if the effect is 'done'
}

defaultproperties
{
	EarlyColor=(R=255,G=255,B=255,A=255) // GBX Color 127 = 1x, 255 = 2x, Alpha is monocrhome: 0 = full color, 255 = black & white
	LateColor=(R=192,G=192,B=255,A=255) // GBX Color 127 = 1x, 255 = 2x, Alpha is monocrhome: 0 = full color, 255 = black & white
	FilterScale(0)=1.15
	FilterScale(1)=1.15
	FilterScale(2)=1.15
}
