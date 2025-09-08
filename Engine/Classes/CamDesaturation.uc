class CamDesaturation extends CameraEffect
	native
	editinlinenew
	collapsecategories;


var transient const editconst BuiltInRenderTargetPtr RenderTargetA;
var color	        GlobalColor;

var float			SaturationStartTime;
var float			DesaturationRate;
var byte			MaxDesaturation;
var bool			bDesaturate;
var bool			bDesaturateUpdate;


simulated function bool UpdateCameraEffect(float DeltaTime)
{
    local bool rval;
    local float Pct;
    
	Pct = (Level.UniversalTimeSeconds - SaturationStartTime) * DesaturationRate;

	if (bDesaturateUpdate)
	{
		if( Pct < 1.0f )
		{
			GlobalColor.A = Lerp( Pct, GlobalColor.A, MaxDesaturation );
		}
	}
	else if (bDesaturate)
	{
		if( Pct < 1.0f )
		{
			GlobalColor.A = Lerp( Pct, 0, MaxDesaturation );
		}
	}
	else
	{
		if( Pct < 1.0f )
		{
			GlobalColor.A = Lerp( Pct, MaxDesaturation, 0 );
		}
		else
		{
			bDesaturateUpdate = false;
			rval = true;
		}
	}
	return rval;
}


defaultproperties
{
	MaxDesaturation = 150
	DesaturationRate = 2.0

	GlobalColor=(R=127,G=127,B=127,A=0) // GBX Color 127 = 1x, 255 = 2x, Alpha is monocrhome: 0 = full color, 255 = black & white
}
