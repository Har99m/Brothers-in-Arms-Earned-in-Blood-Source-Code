class FinalBlend extends Modifier
	showcategories(Material)
	native
	dependson(GbxShader);

enum EFrameBufferBlending
{
	FB_Overwrite,
	FB_Modulate,
	FB_AlphaBlend,
	FB_AlphaModulate_MightNotFogCorrectly,
	FB_Translucent,
	FB_Darken,
	FB_Brighten,
	FB_Invisible,
	FB_ShadowBlend,
	FB_Custom
};

var() bool ZWrite;
var() bool ZTest;
var() bool AlphaTest;
var() bool TwoSided;
var() bool ForceFogDisabled;
var() color ForcedFogColor;
var() byte AlphaRef;
var() EFrameBufferBlending FrameBufferBlending;
var() GbxShader.EGbxBlendEquation BlendEquation;
var() GbxShader.EGbxBlendFunction BlendSrcFunction;
var() GbxShader.EGbxBlendFunction BlendDstFunction;

defaultproperties
{
	FrameBufferBlending=FB_Overwrite
	ZWrite=True
	ZTest=True
	TwoSided=False
	ForceFogDisabled=False
	BlendEquation=blendequation_Add
	BlendSrcFunction=blend_SrcAlpha
	BlendDstFunction=blend_OneMinusSrcAlpha
}
