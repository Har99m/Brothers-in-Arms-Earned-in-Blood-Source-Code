class GbxFluidSurface extends Actor
	showcategories(Movement,Collision,Lighting,LightColor,Karma,Force)
	native
	noexport
	placeable;

var(GbxFluidSurface) GbxShaderMaterial		ProceduralShader;	// The shader used to procedurally generate the texture.

defaultproperties
{
	DrawType=DT_GbxFluidSurface
	Texture=Texture'Engine.S_FluidSurf'

	bStatic=True
	bStaticLighting=True
	bPlanarSort=True
	SpecialSort=SS_Water
}