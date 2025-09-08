class Projector extends Actor
	placeable
	native
	dependson(GbxShader);

enum EProjectorArchetype
{
    PRJA_Undefined,
    PRJA_Basic,                 // Simple projected texture (fullbright)
    PRJA_Shadow,                // Blurred multitextured object
    PRJA_Lit,                   // Simple projected texture (may be lit with point lights and will be lit with modulate2x math)
    PRJA_BasicRefPose,          // Same as simple but projects against RefPose for Skeletal Meshes
};

enum EProjectorClass
{
    PRJC_Undefined,
    PRJC_BSP,
    PRJC_Terrain,
    PRJC_StaticMesh,
    PRJC_SkeletalMesh,
    PRJC_Particle,
    PRJC_BatchedGeometry,
};

#exec Texture Import file=Textures\GRADIENT_Fade.tga Name=GRADIENT_Fade Mips=Off UCLAMPMODE=CLAMP VCLAMPMODE=CLAMP DXT=3
#exec Texture Import file=Textures\GRADIENT_Clip.tga Name=GRADIENT_Clip Mips=Off UCLAMPMODE=CLAMP VCLAMPMODE=CLAMP DXT=3

// Projector properties.

var() EProjectorArchetype           ProjectorArchetype;
var() GbxShader.EGbxBlendEquation   BlendEquation;
var() GbxShader.EGbxBlendFunction   BlendSrcFunction;
var() GbxShader.EGbxBlendFunction   BlendDstFunction;
var() Material	ProjTexture;
var() int		FOV;
var() int		MaxTraceDistance;
var() color     TransparentFactor;      // If a=1 lerp to TransparentColor.rgb to go transparent.  if b=1 lerp to TransparentColor.a to go transparent
var() color     TransparentColor;       // Color to lerp the projector to get it to be transparent (either via alphafog or angle dot product)
var() color     OverriddenFogColor;     // custom rgb fog color (alpha unused)
var() bool		bGradient;
var() bool		bLevelStatic;
var() bool		bDynamicAttach;
var() bool		bProjectBSP;
var() bool		bProjectTerrain;
var() bool		bProjectStaticMesh;
var() bool		bProjectParticles;
var() bool		bProjectActor;
var() bool		bClipBSP;
var() bool		bClipStaticMesh;     // render the entire model with the projector or a subset of the model
var() bool      bClipStaticMeshTris; // Clip static mesh triangles into smaller traingles
var() bool		bProjectOnUnlit;
var() bool		bProjectOnBackfaces;
var() bool		bProjectOnAlpha;
var() bool      bDoNotColorFog;     // projector ignores color fog
var() bool      bDoNotAlphaFog;     // projector ignores alpha fog
var() bool      bOverrideFogColor;  // projector uses a custom fog color
var() name		ProjectTag;


// Internal state.

var const transient plane FrustumPlanes[6];
var const transient vector FrustumVertices[8];
var const transient Box Box;
var const transient ProjectorRenderInfoPtr RenderInfo;
var transient Matrix Matrix;

// Native interface.

native function AttachProjector(optional Actor AttachActor);
native function DetachProjector(optional bool Force);
native function AbandonProjector(optional float Lifetime);

native function AttachActor( Actor A );
native function DetachActor( Actor A );

simulated event PostBeginPlay()
{
	AttachProjector();
	if( bLevelStatic )
	{
		AbandonProjector();
		Destroy();
	}
	if( bProjectActor )
		SetCollision(True, False, False);
}

simulated event Touch( Actor Other )
{
	if(Other==None)
		return;
	// Changed by Demiurge (ProjectorOptimize)
	// Changed so that we don't AttachActor() for static projector/static object combinations
	if( Other.bAcceptsProjectors && (ProjectTag=='' || Other.Tag==ProjectTag) && (bProjectStaticMesh || Other.StaticMesh == None) && !(Other.bStatic && bStatic))
		AttachActor(Other);
}

simulated event Untouch( Actor Other )
{
	DetachActor(Other);
}

simulated function SetProjectorArchetypeBasic()
{
	ProjectorArchetype = PRJA_Basic;
}

simulated function SetProjectorArchetypeShadow()
{
	ProjectorArchetype = PRJA_Shadow;
}

defaultproperties
{
    ProjectorArchetype=PRJA_Basic
	BlendEquation=blendequation_Add
	BlendSrcFunction=blend_SrcAlpha
	BlendDstFunction=blend_OneMinusSrcAlpha
	bDoNotColorFog=false
	bDoNotAlphaFog=false
	bOverrideFogColor=false
	TransparentFactor=(R=0,G=0,B=255,A=0)
	TransparentColor=(R=0,G=0,B=0,A=0)
	OverriddenFogColor=(R=0,G=0,B=0,A=0)
	
	FOV=0
	bDirectional=True
	Texture=Texture'Engine.S_Projector'
	MaxTraceDistance=1000
	bProjectBSP=True
	bProjectTerrain=True
	bProjectStaticMesh=True
	bProjectParticles=False
	bProjectActor=True
	bClipBSP=False
	bClipStaticMesh=False
	bLevelStatic=False
	bProjectOnUnlit=False
	bHidden=True
	bStatic=True
	bProjectOnBackfaces=False
	bDynamicAttach=False
	RemoteRole=ROLE_None

	bProjFlag_Shadow=False
	bProjFlag_VehicleShadow=False
	bProjFlag_LevelShadow=False
	bProjFlag_Blood=False
	bProjFlag_Bullet=False
	bProjFlag_Blast=False
	bProjFlag_SAVIcon=False
	bProjFlag_ObjectiveIcon=False
	bProjFlag_CommandRing=False
}
