class BitmapMaterial extends RenderedMaterial
	abstract
	native
	noexport;



var(Texture) const editconst enum ETextureFormat
{
	TEXF_P8,
	TEXF_RGBA7,
	TEXF_RGB16,
	TEXF_DXT1,
	TEXF_RGB8,
	TEXF_RGBA8,
	TEXF_NODATA,
	TEXF_DXT3,
	TEXF_DXT5,
	TEXF_L8,							// || GEARBOX/ZONER:modify: adding support for A8/L8/AL8 formats
	TEXF_G16,
	TEXF_RRRGGGBBB,
	TEXF_A8,						   	// || GEARBOX/ZONER:modify: adding support for A8/L8/AL8 formats
	TEXF_AL8,						   	// || GEARBOX/ZONER:modify: adding support for A8/L8/AL8 formats
	TEXF_DXT1A,						   	// || GEARBOX/ZONER:modify: adding DXT1A so we can tell when DXT textures have alpha mask (most of the time)
} Format;

var(Texture) enum ETexClampMode
{
	TC_Wrap,
	TC_Clamp,
} UClampMode, VClampMode;

var(Texture) enum ETexFilterMode
{
    TF_Default,         // Whatever the d3ddrv code used to do (linear or anisotropic depending on ini settings)
	TF_None,
	TF_Point,
    TF_Linear,
    TF_Anisotropic,
} MinFilterMode, MagFilterMode, MipFilterMode;

var const byte  UBits, VBits;
var const int   USize, VSize;
var(Texture) const int UClamp, VClamp;
var(Texture) float MipMapLodBias;
var(Texture) byte XBOX_UseNumMips;
var(Texture) byte LowDetailMipNum;
var(Surface) bool bAlphaKill;
var(Texture) bool bUseMipMapLodBias;
var	bool bNoFlushMipMaps;				// If set, UnloadAllMips will do nothing for this texture
