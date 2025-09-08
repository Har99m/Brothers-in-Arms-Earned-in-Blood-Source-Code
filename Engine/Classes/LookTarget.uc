//=============================================================================
// LookTarget
//
// A convenience actor that you can point a matinee camera at.
//
// Isn't bStatic so you can attach these to movers and such.
//
//=============================================================================
class LookTarget extends KeyPoint
	native;



// Sprite.
defaultproperties
{
     bStatic=false
	 bNoDelete=true
     bHidden=True
     SoundVolume=0
	 Texture=Texture'Engine.S_LookTarget'
}
