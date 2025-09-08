class CamSituationalAwareness extends CameraEffect
	native
	editinlinenew
	collapsecategories;
	
#exec Texture Import File=Textures\SituationalAwareness.tga               MIPS=OFF MASKED=0 ALPHATEXTURE=1 COMPRESS=A8 PRECACHE

var transient const editconst BuiltInRenderTargetPtr RenderTargetA;
var transient const editconst BuiltInRenderTargetPtr RenderTargetB;
var Color	        GlobalColor;
var Texture         Texture;

var float			SaturationStartTime;
var float			DesaturationRate;
var float			OverlayAlphaFloat;
var byte            OverlayAlpha;
var byte			MaxOverlayAlpha;
var byte			MaxDesaturation;
var bool			bDesaturate;


simulated function bool UpdateCameraEffect( float DeltaTime )
{
    local bool rval;
	local float Pct;

	Pct = ( ( Level.UniversalTimeSeconds - SaturationStartTime ) * DesaturationRate ) / MaxDesaturation;

	Pct = FClamp( Pct, 0.0, 1.0 );

	if( bDesaturate )
	{
		GlobalColor.A = Lerp( Pct, 0, MaxDesaturation );
		
		UpdateOverlayAlpha( DeltaTime, true );
	}
	else
	{
		GlobalColor.A = Lerp( Pct, MaxDesaturation, 0 );
		
		UpdateOverlayAlpha( DeltaTime, false );

		if( Pct == 1.0  )
		{
			rval = true;
		}
	}
	
	return rval;
}

simulated function UpdateOverlayAlpha( float DeltaTime, bool bDoDesaturate )
{
	if( bDoDesaturate )
	{
		OverlayAlphaFloat = FCLamp( OverlayAlphaFloat + DesaturationRate * 2.0 * DeltaTime, 0.0, MaxOverlayAlpha );
	}
	else
	{
		OverlayAlphaFloat = FCLamp( OverlayAlphaFloat - DesaturationRate * 2.0 * DeltaTime, 0.0, MaxOverlayAlpha );
	}

	OverlayAlpha = OverlayAlphaFloat;
}


defaultproperties
{
	MaxDesaturation = 192
	DesaturationRate = 250.0

	GlobalColor=(R=127,G=127,B=127,A=0) // GBX Color 127 = 1x, 255 = 2x, Alpha is monocrhome: 0 = full color, 255 = black & white
	OverlayAlphaFloat=200
	OverlayAlpha=200
	MaxOverlayAlpha=200
	
	Texture=Texture'SituationalAwareness'
}
