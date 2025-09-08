class CamMotionBlur extends CameraEffect
	native
	editinlinenew
	collapsecategories;


var transient const editconst BuiltInRenderTargetPtr RenderTargetA;
var transient const editconst BuiltInRenderTargetPtr RenderTargetB;
var transient const editconst float	LastFrameTime;
var color		    RenderColor;
var color		    ClearColor;
var color			TargetSrcColor;
var color			TargetDstColor;
var float			RealTimeBuffer;
var float			TimeScale;
var float			FadeRate;
var float			FadeStartTime;
var byte			Blur;
var byte            BlurAlpha;
var bool			bFade;
var bool		    bDoClear;			// If set true, PreRender will clear to Clear color, then set false


simulated function bool UpdateCameraEffect(float DeltaTime)
{
    local bool rval;
	local float RealDeltaTime;
	local float FadePct;
    
	if( RealTimeBuffer == 0 )
		RealTimeBuffer = Level.UniversalTimeSeconds;

	RealDeltaTime = Level.UniversalTimeSeconds - RealTimeBuffer;
	RealTimeBuffer = Level.UniversalTimeSeconds;

	if( bFade )
	{
		FadePct = (Level.UniversalTimeSeconds - FadeStartTime) * FadeRate;

		if( FadePct < 1.0f )
		{
			// reduce blur
			BlurAlpha = Lerp( FadePct, Blur, 255 );

			// interpolate color
			RenderColor = InterpolateColor( FadePct, TargetSrcColor, TargetDstColor );

			// Bring back the saturation
			RenderColor.A = Lerp( FadePct, TargetDstColor.A, 0 );

			// Bring back time
			Level.Game.SetGameSpeed( Lerp( FadePct, TimeScale, 1.0f ) );
		}
		else
		{
			Level.Game.SetGameSpeed( 1.0f );
			bFade = false;
			rval = true;
		}
	}
	return rval;
}


defaultproperties
{
	ClearColor=(R=255,G=255,B=255,A=255) // Clear color of white
	RenderColor=(R=127,G=127,B=127,A=0) // GBX Color 127 = 1x, 255 = 2x, Alpha is monocrhome: 0 = full color, 255 = black & white
	BlurAlpha=64
    FadeRate=0.25
	TimeScale=0.5
	bShouldRenderBlooms=false
}
