class CameraEffect extends Object
	abstract
	native
	noteditinlinenew;
	
struct BuiltInRenderTargetPtr
{
    var int RenderTarget;
};

var LevelInfo        Level;
var float	         Alpha;			// Used to transition camera effects. 0 = no effect, 1 = full effect
var bool             bShouldRenderBlooms;

simulated function bool UpdateCameraEffect(float DeltaTime)
{
    return false;   // return true if the effect is 'done'
}

//
//	Default properties
//

defaultproperties
{
	Alpha=1.0
	bShouldRenderBlooms=true
}
