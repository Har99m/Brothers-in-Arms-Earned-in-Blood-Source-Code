//=============================================================================
// Texture: An Unreal texture map.
// This is a built-in Unreal class and it shouldn't be modified.
//=============================================================================
class Texture extends BitmapMaterial
	safereplace
	native
	noteditinlinenew
	dontcollapsecategories
	noexport;



// Palette.
var(Texture) palette Palette;

// Detail texture.
var(Texture) Material Detail;

// Texture flags.
var(Surface)			bool bMasked;
var(Surface)			bool bAlphaTexture;
var(Surface)			bool bTwoSided;
var private             bool bRealtimeChanged;    // Changed since last render.
var(Texture)            bool bDoNotPrecache;

// Mipmaps.
var private native const array<int> Mips;

var const transient int	RenderInterface;

defaultproperties
{
}
