class CamBlur extends CameraEffect
	native
	editinlinenew
	collapsecategories;


var transient const editconst BuiltInRenderTargetPtr RenderTargetA;
var transient const editconst BuiltInRenderTargetPtr RenderTargetB;
var color	BlurColor;      // Alpha is used as a percentage of color vs the scene
var float   BlurOffset;     // delta in percentage of screen (0.0 - 1.0)
var float   BlurDownsample; // what percentage of original screen to use for a downsampled version
var float   BlurAmount;     // What percentage of blurred frame should be blended in with the original

var float			TargetBlurOffset;
var float			BlurOffsetRate;
var float			TargetBlurAmount;
var float			BlurAmountRate;
var color			TargetBlurColor;
var float			CurBlurAlpha;
var float			BlurAlphaRate;
var float			BlurStartTime;
var float			BlurTime;



simulated function bool UpdateCameraEffect(float DeltaTime)
{
    local bool rval;
    local float Pct;
    
	if (Level.TimeSeconds < (BlurStartTime + BlurTime))
	{
		if (BlurOffsetRate != 0.0f)
		{
			Pct = DeltaTime * BlurOffsetRate;
			BlurOffset = BlurOffset + Pct;
		}
		if (BlurAmountRate != 0.0f)
		{
			Pct = DeltaTime * BlurAmountRate;
			BlurAmount = BlurAmount + Pct;
		}
		if (BlurAlphaRate != 0.0f)
		{
			Pct = DeltaTime * BlurAlphaRate;
			CurBlurAlpha = CurBlurAlpha + Pct;
			BlurColor.A = CurBlurAlpha;
		}
	}
	else
	{
		BlurOffset = TargetBlurOffset;
		BlurAmount = TargetBlurAmount;
		BlurColor.A = TargetBlurColor.A;
		
		if ((BlurOffset == 0.0) && (BlurAmount == 0.0))
		{
		    rval = true;
		}
	}
	
	return rval;
}	


defaultproperties
{
	BlurColor=(R=255,G=255,B=255,A=64) // Interpolate the rgb color vs the blurred frame buffer (0 = texture, 255 = color)
	BlurOffset=0.01
	BlurDownsample=1.0
	BlurAmount=0.75
}
