class GbxPixelShader extends Object
    native
    dependson(GbxShader);


// Mirrors GbxShaderVariable
struct native GbxPixelShaderVariable
{
    var editconst Name                    Name;       // friendly name
    var editconst byte                    Register;   // which register slot
    var editconst GbxShader.EGbxShaderRegisterType Type;       // what kind of data is it (for editor primarily)
    var editconst plane                   Value;      // the value
};

var editconst string                              Filename;   // raw DX vertex shader program
var editconst array<GbxPixelShaderVariable>       Registers;  // constant registers
var editconst array<GbxShader.EGbxTextureType>    Textures;   // texture types required for the texture slots
var transient const editconst int                 PixelShader;
var           array<BYTE>                         ShaderCode_PC;  // shader script (to be bytecode . . .)
var           array<BYTE>                         ShaderCode_XBOX;// shader script (to be bytecode . . .)
