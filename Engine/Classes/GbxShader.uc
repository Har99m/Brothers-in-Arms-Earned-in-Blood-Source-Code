class GbxShader extends Object
    native;


// Updating this enum requires updating the list in UnrealEd/UnEdSrv.cpp
enum EGbxShaderRegisterType
{
    SR_Unused,
    SR_Color,     // Like VSR_Vector4 but normalized color information (for editor conveniences)
    SR_Vector1,   // (x, 0.0, 0.0, 1.0)
    SR_Vector2,   // (x, y,   0.0, 1.0)
    SR_Vector3,   // (x, y,   z,   1.0)
    SR_Vector4,   // (x, y,   z,   w)
    SR_Matrix3x2, // First row of a 3x2 Matrix (4th col is typically 1.0 or 0.0)
    SR_Matrix3x3, // First row of a 3x3 Matrix (4th col is typically 1.0 or 0.0)
    SR_Matrix4x2, // First row of a 4x2 Matrix
    SR_Matrix4x3, // First row of a 4x3 Matrix
    SR_Matrix4x4, // First row of a 4x4 Matrix
    SR_MatrixContd, // Ancillary rows to a full matrix
    
    SR_MatrixModel,        // 4x4 matrix of (Model)
    SR_MatrixModelI,       // 4x4 matrix of Inverse(Model)
    SR_MatrixModelIT,      // 4x4 matrix of Transpose(Inverse(Model))

    SR_MatrixView,         // 4x4 matrix of (View)
    SR_MatrixViewI,        // 4x4 matrix of Inverse(View)
    SR_MatrixViewIT,       // 4x4 matrix of Transpose(Inverse(View))

    SR_MatrixModelView,    // 4x4 matrix of (Model * View)
    SR_MatrixModelViewI,   // 4x4 matrix of Inverse(ModelView)
    SR_MatrixModelViewIT,  // 4x4 matrix of Transpose(Inverse(ModelView))

    SR_MatrixProj,         // 4x4 matrix of (Proj)
    SR_MatrixViewProj,     // 4x4 matrix of (View * Projection)
    SR_MatrixModelViewProj,// 4x4 matrix of (Model * View * Projection)
    
    // Cubemap rotations
    SR_MatrixCube,         // 3x3 matrix of (Cube)
    SR_MatrixCubeI,        // 3x3 matrix of Inverse(Cube)
    SR_MatrixCubeIT,       // 3x3 matrix of Transpose(Inverse(Cube))

    // Model to Cubemap Basis
    SR_MatrixModelCube,    // 4x3 matrix of ( Transpose(Inverse(Model)) * Inverse(Cube) )
    SR_MatrixModelCubeI,   // 4x3 matrix of Inverse( Transpose(Inverse(Model)) * Inverse(Cube) )
    SR_MatrixModelCubeIT,  // 4x3 matrix of Transpose(Inverse( Transpose(Inverse(Model)) * Inverse(Cube) ))
    
    // Eye to Cubemap
    SR_MatrixEyeCube,      // 4x3 matrix of (ModelView * -1) * Inverse(Cube)
    SR_MatrixEyeCubeI,     // 4x3 matrix of Inverse((ModelView * -1) * Inverse(Cube))
    SR_MatrixEyeCubeIT,    // 4x3 matrix of Transpose(Inverse((ModelView * -1) * Inverse(Cube)))
    
    SR_EyeWorld,           // Eye position in 'world' coordinates
    SR_EyeModel,           // Eye position in 'model' coordinates
    SR_EyeCubemap,         // Eye position in 'cubemap' coordinates

    SR_TimeX,
    SR_TimeXcos,
    SR_TimeXsin,
    SR_TimeXtan,
    SR_TimeXall,           // X= time, Y=cos(time), Z=sin(time), W=tan(time), cycled over 120 seconds

    SR_Time2PI,
    SR_Time2PIcos,
    SR_Time2PIsin,
    SR_Time2PItan,
    SR_Time2PIall,

    SR_Light_Ambient_Color,
    SR_Light_Sun_Color,
    SR_Light_Sun_Vector,

    SR_Light0_Position,
    SR_Light1_Position,
    SR_Light2_Position,
    SR_Light3_Position,
    SR_Light4_Position,
    SR_Light5_Position,
    SR_Light6_Position,
    SR_Light7_Position,

    SR_Light0_Attenuation,
    SR_Light1_Attenuation,
    SR_Light2_Attenuation,
    SR_Light3_Attenuation,
    SR_Light4_Attenuation,
    SR_Light5_Attenuation,
    SR_Light6_Attenuation,
    SR_Light7_Attenuation,

    SR_Light0_Color,
    SR_Light1_Color,
    SR_Light2_Color,
    SR_Light3_Color,
    SR_Light4_Color,
    SR_Light5_Color,
    SR_Light6_Color,
    SR_Light7_Color,

    SR_Address_Register,
    SR_FirstBone,
    SR_FogRange,
    SR_XBOX_ScreenspaceScale,
    SR_XBOX_ScreenspaceOffset,
    SR_TextureFactor,
    SR_FogColor,       // xy = colorfog, zw = alphafog  (fog = dist * x + y)

    SR_DecodePosition,
    SR_DecodeTexCoord0,
    SR_DecodeTexCoord1,
    SR_DecodeTexCoord2,
    SR_DecodeTexCoord3,
    SR_DecodeTexCoord4,
    SR_DecodeTexCoord5,
    SR_DecodeTexCoord6,
    SR_DecodeTexCoord7,

    SR_MatrixTexture0,
    SR_MatrixTexture1,
    SR_MatrixTexture2,
    SR_MatrixTexture3,
    SR_MatrixTexture4,
    SR_MatrixTexture5,
    SR_MatrixTexture6,
    SR_MatrixTexture7,

    SR_Wind,
    SR_WindCycles,
    SR_BlastFactor,
    SR_BlastEpicenter0,
    SR_BlastEpicenter1,
    SR_FadeInFadeOut,

    SR_Texture0Info,   // width, height, # of mips, IsLinearFormat [XBOX!!!]
    SR_Texture1Info,   // width, height, # of mips, IsLinearFormat [XBOX!!!]
    SR_Texture2Info,   // width, height, # of mips, IsLinearFormat [XBOX!!!]
    SR_Texture3Info,   // width, height, # of mips, IsLinearFormat [XBOX!!!]
    SR_Texture4Info,   // width, height, # of mips, IsLinearFormat [XBOX!!!]
    SR_Texture5Info,   // width, height, # of mips, IsLinearFormat [XBOX!!!]
    SR_Texture6Info,   // width, height, # of mips, IsLinearFormat [XBOX!!!]
    SR_Texture7Info,   // width, height, # of mips, IsLinearFormat [XBOX!!!]

    SR_Light0123_Radius,
    SR_Light4567_Radius,
    SR_Light0123_InvRadius,
    SR_Light4567_InvRadius,

    SR_MatrixProjector,

    SR_VertexAlphaMask,    // Hack for running projectors onto US soldier helmet shader, because the mask source uses the same UV channel as another texture, and is selected by vertex alpha
    SR_CharacterHeadHands, // For lefthand/righthand/head (gore) selection on german models
    SR_CharacterRank,      // US Solider rank insignia
    SR_TransparentFactor,  // Controls lerp factor for particles so they can go transparent correctly
    SR_TransparentColor,   // Controls lerp factor for particles so they can go transparent correctly
    SR_ProjectorVector,    // Projector Normal in XYZ, and 0/1 mask in W for PRF_ProjectOnBackfaces/bProjectOnBackfaces handling
    SR_ProjectorPosition,  // Projector Position in XYZ, and 0/1 mask in W for PRF_Gradient/bGradient handling
};


enum EGbxTextureType
{
    TX_Undefined,       // Undefined/Uninitialized value
    
    TX_Texture2D,       // User defined 2d texture
    TX_TextureCube,     // User defined cube texture
    TX_TextureVolume,   // User defined volume texture
    
    TX_LightMap,        // Engine provided lightmap texture (Might be used if BSP surfaces are made to work with GbxShader)
    TX_EnvMap,          // Engine provided envmap texture (ZONER: 7/9/2004: UNUSED)
    TX_DiffuseCubeMap,  // Engine provided diffuse lighting cubemap texture (ZONER: 7/9/2004: UNUSED)
    TX_SpecularCubeMap, // Engine provided specular lighting cubemap texture (ZONER: 7/9/2004: UNUSED)

    TX_ProjectorTexture,
    TX_ProjectorAlphaMap,
};


enum EGbxZWrite      // ZWriteEnable
{
    zwrite_Undefined,
    zwrite_On,
    zwrite_Off,
};

enum EGbxColorWrite
{
	colorWrite_Undefined,
	colorWrite_Alpha,
	colorWrite_Color,
	colorWrite_All,
	colorWrite_None,
};

enum EGbxAlphaBlend     //
{
    alphablend_Undefined,
    alphablend_On,
    alphablend_Off,
};

enum EGbxDepthFunction  // Matches D3DCMPFUNC
{
    depth_Undefined,
    depth_Never,
    depth_Less,
    depth_Equal,
    depth_LessEqual,
    depth_Greater,
    depth_NotEqual,
    depth_GreaterEqual,
    depth_Always,
};

enum EGbxBlendEquation  // Matches D3DBLENDOP
{
    blendequation_Undefined,
    blendequation_Add,
    blendequation_Subtract,
    blendequation_ReverseSubtract,
    blendequation_Min,
    blendequation_Max,
};

enum EGbxBlendFunction  // Matches D3DBLEND
{
    blend_Undefined,
    blend_Zero,
    blend_One,
    blend_SrcColor,
    blend_OneMinusSrcColor,
    blend_SrcAlpha,
    blend_OneMinusSrcAlpha,
    blend_DstAlpha,
    blend_OneMinusDstAlpha,
    blend_DstColor,
    blend_OneMinusDstColor,
    blend_XBOX_CONSTANTCOLOR,
    blend_XBOX_INVCONSTANTCOLOR,
    blend_XBOX_CONSTANTALPHA,
    blend_XBOX_INVCONSTANTALPHA,
};

enum EGbxAlphaFunction  // Matches D3DCMPFUNC
{
    alpha_Undefined,
    alpha_Never,
    alpha_Less,
    alpha_Equal,
    alpha_LessEqual,
    alpha_Greater,
    alpha_NotEqual,
    alpha_GreaterEqual,
    alpha_Always,       // automagically disables alpha test if this is set
};

enum EGbxCullMode       // Matches D3DCULL
{
    cull_Undefined,
    cull_None,
    cull_CW,
    cull_CCW,
};

enum EGbxSpecularMode   // controlls XBOX specular enable which disables the secondary color interpolator for a fillrate improvement
{
    specular_Undefined,
    specular_Enabled,
    specular_Disabled,
};

enum EShaderArchetype
{
    SA_Undefined,
    SA_STM,
    SA_SKL,
    SA_TER,
    SA_PRJ,
    SA_SCR,
    SA_RTE,
    SA_DEC,
    SA_BSP,
};

struct native GbxRenderState
{
    var   byte                Wireframe;
    var() EGbxZWrite          DepthWrite;
    var() EGbxDepthFunction   DepthFunction;
    var() EGbxAlphaFunction   AlphaFunction;
    var() byte                AlphaRef;
    var() EGbxBlendEquation   BlendEquation;
    var() EGbxAlphaBlend      BlendEnable;
    var() EGbxBlendFunction   BlendSrcFunction;
    var() EGbxBlendFunction   BlendDstFunction;
    var   EGbxSpecularMode    SpecularMode;
    var   EGbxColorWrite      ColorWriteFlags;
    var() EGbxCullMode        CullMode;
};

struct native GbxShaderVariable
{
    var editconst Name                    Name;       // friendly name
    var editconst byte                    Register;   // which register slot
    var editconst GbxShader.EGbxShaderRegisterType Type;// what kind of data is it
    var editconst plane                   Value;      // the value
};

var() editconst int                    NumPasses;
var() editconst array<GbxRenderState>  RenderState;
var() editconst array<GbxVertexShader> VertexShader;
var() editconst array<GbxPixelShader>  PixelShader;
var() editconst bool                   bHidden;                     // Hidden from GbxShaderBrowser (i.e. for projector based shaders that designers don't need to see)
var() editconst bool                   bDeprecated;                 // Deprecated and hidden from GbxShaderBrowser
var() editconst bool                   bMaskedMaterial;             // Used to tell projectors if the material is masked and needs a masked projector
var() editconst bool                   bSpecialVertexAlphaMaskMaterial; // Hack for US helmet shader which shares UVs with the alphatexture which confuses projectors without some massaging
var() editconst int                    MaskedMaterialPass;          // Which pass the mask texture comes from for masked projectors
var() editconst int                    MaskedMaterialIndex;         // Which texture from the pass is the alpha mask source
var() editconst int                    MaskedMaterialTexCoordIndex; // Which texture coordinate stream is used to access the alpha mask source texture
var() editconst byte                   UVMask;                      // Bitmask of which uv channels are required for the vertex shader(s)
var() editconst EShaderArchetype       ShaderArchetype;

defaultproperties
{
    NumPasses = 1;
}
