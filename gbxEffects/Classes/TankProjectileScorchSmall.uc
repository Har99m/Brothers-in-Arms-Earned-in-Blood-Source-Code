class TankProjectileScorchSmall extends ProjectorRelative;

#exec OBJ LOAD FILE=..\texture\t_effect.utx


simulated function PostBeginPlay()
{
	SetDrawScale( 1.0 + 1.0*FRand() );
    Super.PostBeginPlay();
}

defaultproperties
{
    ProjectorArchetype=PRJA_BasicRefPose
	RemoteRole=ROLE_None
	ProjTexture=Texture't_effect.decal.d_blast_mark'
	
	BlendEquation=blendequation_Add
	BlendSrcFunction=blend_DstColor
	BlendDstFunction=blend_SrcColor
	bDoNotColorFog=false
	bDoNotAlphaFog=false
	bOverrideFogColor=true
	TransparentFactor=(R=0,G=0,B=0,A=255)
	TransparentColor=(R=128,G=128,B=128,A=255)
	OverriddenFogColor=(R=128,G=128,B=128,A=255)
	
	FOV=1
	MaxTraceDistance=64
	bProjectBSP=true
	bProjectTerrain=true
	bProjectStaticMesh=true
	bProjectActor=true

	bClipBSP=true
	bClipStaticMesh=True
	bClipStaticMeshTris=True

    bNoDelete=false
    bStatic=false

	bProjFlag_Shadow=False
	bProjFlag_VehicleShadow=False
	bProjFlag_LevelShadow=False
	bProjFlag_Blood=False
	bProjFlag_Bullet=False
	bProjFlag_Blast=True
	bProjFlag_SAVIcon=False
	bProjFlag_ObjectiveIcon=False
	bProjFlag_CommandRing=False
}
