class GbxVertexShader extends Object
    native
    dependson(GbxShader);


// Mirrors GbxShaderVariable
struct native GbxVertexShaderVariable
{
    var editconst Name                    Name;       // friendly name
    var editconst byte                    Register;   // which register slot
    var editconst GbxShader.EGbxShaderRegisterType Type;// what kind of data is it
    var editconst plane                   Value;      // the value
};

struct native GbxVertexShaderByteCode
{
    var array<byte> ByteCode;
};

var editconst string                          Filename;           // raw DX vertex shader program
var editconst array<GbxVertexShaderVariable>  Registers;          // constant registers
var editconst array<byte>                     StreamMapping;      // stream mappings (This is really an array of EFixedVertexFunction)
var editconst int                             NumLights;          // Up to how many dynamic lights the shader supports
var transient array<int>                      VertexShaders;      // Array should be NumLights+1 in size, contains all combinations of vertex shaders for 0..N lights
var           array<GbxVertexShaderByteCode>  ShaderCode_PC;      // shader script (to be bytecode . . .)
var           array<GbxVertexShaderByteCode>  ShaderCode_XBOX;    // shader script (to be bytecode . . .)
