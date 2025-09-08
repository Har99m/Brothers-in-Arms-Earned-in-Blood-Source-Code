class CameraEffectManager extends Object
	native
	noteditinlinenew;

var transient   CameraEffect	            CurrentCameraEffect;        // Primarily needed by c++ code

var	transient	CamRenderTarget		        CamRenderTargetEffect;
var	transient	CamMotionBlur			    CamMotionBlurEffect;
var	transient	CamDesaturation		        CamDesaturationEffect;
var	transient	CamOldMovie					CamOldMovie;
var	transient	CamHighDynamicRange         CamHighDynamicRangeEffect;
var transient   CamBlur                     CamBlurEffect;
var transient   CamSituationalAwareness     CamSituationalAwarenessEffect;
var transient   CamOverlay                  CamOverlayEffect;
var transient   CameraEffect                CustomCameraEffect;

var CameraMode  CurrentCameraMode;
var CameraMode  DefaultCameraMode;

//
//	Default properties
//

simulated event SetCustomCameraEffect(CameraEffect InCustomCameraEffect)
{
    CustomCameraEffect = InCustomCameraEffect;
    if (InCustomCameraEffect != None)
    {
        CurrentCameraEffect = InCustomCameraEffect;
        CurrentCameraMode = CAM_OverlayCustom;
    }
}

simulated function SetCameraEffect(CameraMode NewMode, optional bool IsDefault)
{
    switch (NewMode)
    {
    case CAM_None:
        CurrentCameraEffect = CamRenderTargetEffect;
        break;
    case CAM_Default:
        CurrentCameraEffect = CamRenderTargetEffect;
        break;
    case CAM_MotionBlur:
        CurrentCameraEffect = CamMotionBlurEffect;
        break;
    case CAM_Desaturation:
        CurrentCameraEffect = CamDesaturationEffect;
        break;
    case CAM_HighDynamicRange:
        CurrentCameraEffect = CamHighDynamicRangeEffect;
        break;
    case CAM_Blur:
        CurrentCameraEffect = CamBlurEffect;
        break;
    case CAM_SituationalAwareness:
        CurrentCameraEffect = CamSituationalAwarenessEffect;
        break;
    case CAM_Overlay:
        CurrentCameraEffect = CamOverlayEffect;
        break;
    case CAM_OverlayCustom:
        CurrentCameraEffect = CustomCameraEffect;
        break;	
	case CAM_OldMovie:
        CurrentCameraEffect = CamOldMovie;
        break;
    default:
        CurrentCameraEffect = CamRenderTargetEffect;
        break;
    }
    
    // log("!!! CameraEffectManager::SetCameraEffect("$NewMode$","$IsDefault$")", 'SDC');
    // log("!!! CurrentCameraEffect.Name="$CurrentCameraEffect.Name, 'SDC');
    
    CurrentCameraMode = NewMode;

    if (IsDefault)
    {
        DefaultCameraMode = NewMode;
    }
}

simulated event RestoreDefaultEffect()
{
    SetCameraEffect(DefaultCameraMode);
}

simulated function bool UpdateCameraEffect( float DeltaTime )
{
    local bool rval;

    if (CurrentCameraEffect != None)
    {
        rval = CurrentCameraEffect.UpdateCameraEffect(DeltaTime);
        if (rval)
        {
            SetCameraEffect(DefaultCameraMode);
        }
    }
    
    return rval;
}

simulated function Initialize(LevelInfo Level)
{
    CamMotionBlurEffect             = new(self)class'CamMotionBlur';
    CamDesaturationEffect           = new(self)class'CamDesaturation';
	CamOldMovie			            = new(self)class'CamOldMovie';
    CamHighDynamicRangeEffect       = new(self)class'CamHighDynamicRange';
    CamBlurEffect                   = new(self)class'CamBlur';
    CamSituationalAwarenessEffect   = new(self)class'CamSituationalAwareness';
    CamRenderTargetEffect           = new(self)class'CamRenderTarget';
    CamOverlayEffect                = new(self)class'CamOverlay';
    
    CamMotionBlurEffect.Level              = Level;
    CamDesaturationEffect.Level            = Level;
    CamOldMovie.Level					   = Level;
    CamHighDynamicRangeEffect.Level        = Level;
    CamBlurEffect.Level                    = Level;
    CamSituationalAwarenessEffect.Level    = Level;
    CamRenderTargetEffect.Level            = Level;
    CamOverlayEffect.Level                 = Level;
    
    SetCameraEffect(CAM_Default, true);
}

defaultproperties
{
}
