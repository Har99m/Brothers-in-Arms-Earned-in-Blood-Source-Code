class GbxShaderMaterial extends RenderedMaterial
    native
    dontcollapsecategories
    dependson(GbxShader);


struct native GbxShaderRegister
{
    var byte            Slotmask;   // bitmask for the 1-4 vectors for partial override supoort
    var int             Slot;       // which register is overridden
    var name            Name;       // sanity/resync check for register names
    var plane           Value;      // custom value
};

struct native GbxShaderRegisterArray
{
    var array<GbxShaderRegister> R;
};

struct native GbxTextureList
{
    var array<Material> T;
};

var()         editconst GbxShader                     Shader;
var           editconst array<GbxShaderRegisterArray> VertexShaderValues;   // This array should be the same size as Shader->NumPasses in size at all times
var           editconst array<GbxShaderRegisterArray> PixelShaderValues;    // This array should be the same size as Shader->NumPasses in size at all times
var           array<GbxTextureList>                   Textures;             // This array should be the same size as Shader->NumPasses in size at all times
var()         GbxShader.GbxRenderState                CustomRenderState;    // User defined render state (used in all passes if multipass)
var()         bool bSelfAlphaSorting;                                       // Model is not world-sorted due to alpha blending, only render sorted with itself
var()         bool bAlwaysAlphaSort;                                        // Model always is placed in alpha list for sorting
var()         bool bDoNotColorFog;                                          // Sets distance fog range to 0/0 (disabled)
var()         bool bDoNotAlphaFog;                                          // Sets alpha fog range to 0/0 (disabled)
var()         bool bOverrideFogColor;                                       // material uses a fixed hardcoded fog color instead of zoneinfo's color
var()         bool bAllowDynamicAlphaBlend;                                 // Material should switch to normal alpha blend when RI is set to force it on (used for alpha fogging objects)
var()         color OverriddenFogColor;                                     // The custom hardcoded fog color to use (alpha is irrelevant here)
