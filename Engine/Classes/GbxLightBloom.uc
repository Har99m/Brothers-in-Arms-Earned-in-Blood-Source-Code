//=============================================================================
// The light class.
//=============================================================================
class GbxLightBloom extends Light
	placeable
	native;

var(Bloom) Material LightBloomTexture;
var(Bloom) int		RayLength;

defaultproperties
{
	bBloom=True
    bStatic=True
    bHidden=True
    bNoDelete=True
	LightType=LT_None
	bMovable=False
	RayLength=16
}
