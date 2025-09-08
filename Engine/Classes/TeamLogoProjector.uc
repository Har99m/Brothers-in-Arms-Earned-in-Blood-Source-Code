//
//	ShadowProjector
//

class TeamLogoProjector extends ShadowProjector;

function Destroyed()
{
	Instigator = None;  // prevent references to/in destroyed objects

    super.Destroyed();
}


defaultproperties
{
    ProjectorArchetype=PRJA_Basic
	BlendEquation=blendequation_Add
    BlendSrcFunction=blend_SrcAlpha
    BlendDstFunction=blend_OneMinusSrcAlpha
	bDoNotColorFog=true
	bDoNotAlphaFog=true
	bOverrideFogColor=true
	TransparentFactor=(R=0,G=0,B=255,A=0)
	TransparentColor=(R=0,G=0,B=0,A=0)
	OverriddenFogColor=(R=0,G=0,B=0,A=0)

    bGradient=False
    bBlobShadow=True
    bOrientedShadow=False

	bProjFlag_Shadow=False
	bProjFlag_VehicleShadow=False
	bProjFlag_LevelShadow=False
	bProjFlag_Blood=False
	bProjFlag_Bullet=False
	bProjFlag_Blast=False
	bProjFlag_SAVIcon=True
	bProjFlag_ObjectiveIcon=False
	bProjFlag_CommandRing=False
}
