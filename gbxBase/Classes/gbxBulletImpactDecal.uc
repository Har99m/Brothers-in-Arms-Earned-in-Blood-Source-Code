//=============================================================================
// Author: Stephen Palmer, Gearbox Software.
//=============================================================================
class gbxBulletImpactDecal extends Projector
	transient
	native
	poolable(0,20);

cpptext
{
	void RefreshImpactDecal( AActor* HitActor, UMaterial* PTexture, const FVector& NewLoc, FRotator& NewRot );
}

var() float Lifetime;
var() bool  RandomOrient;
var() float	BaseScale;
var config bool  bDecalsEnabled;

var bool bIsAttached;

simulated function PostBeginPlay()
{
	if ( !bDecalsEnabled || Level.NetMode == NM_DedicatedServer )
    {
        Destroy();
        return;
    }
}

function DetachProjector( optional bool Force )
{
	bIsAttached = false;
	Super.DetachProjector( Force );
}

function AttachProjector(optional Actor AttachActor)
{
	bIsAttached = true;
	Super.AttachProjector(AttachActor);
}

defaultproperties
{
	BlendEquation=blendequation_Add
	BlendSrcFunction=blend_DstColor
	BlendDstFunction=blend_SrcColor
	bDoNotColorFog=false
	bDoNotAlphaFog=false
	bOverrideFogColor=true
	TransparentFactor=(R=0,G=0,B=0,A=255)
	TransparentColor=(R=128,G=128,B=128,A=255)
	OverriddenFogColor=(R=128,G=128,B=128,A=255)
	
	RemoteRole=ROLE_None
	FOV=1

	MaxTraceDistance=8
	bProjectBSP=true
	bProjectTerrain=true
	bProjectStaticMesh=true
	bProjectActor=false
	
	bClipBSP=true
	bClipStaticMesh=True
	bClipStaticMeshTris=True
	
	bStatic=false
	bNoDelete=false

    RandomOrient=true
    bDecalsEnabled=true

	BaseScale = 0.2f

	bProjFlag_Shadow=False
	bProjFlag_VehicleShadow=False
	bProjFlag_LevelShadow=False
	bProjFlag_Blood=False
	bProjFlag_Bullet=True
	bProjFlag_Blast=False
	bProjFlag_SAVIcon=False
	bProjFlag_ObjectiveIcon=False
	bProjFlag_CommandRing=False
}
