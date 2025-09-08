//=============================================================================
// scorch
// base class of Warfare damage decals
//=============================================================================
class Scorch extends Projector;



var() float Lifetime;
var() float PushBack;
var() bool  RandomOrient;
var config bool  bDecalsEnabled;

function PostBeginPlay()
{
    local Vector RX, RY, RZ;
    local Rotator R;

    if ( !bDecalsEnabled || Level.NetMode == NM_DedicatedServer )
    {
        Destroy();
        return;
    }

    if ( RandomOrient )
    {
        R.Yaw = 0;
        R.Pitch = 0;
        R.Roll = FRand() * 65535;
        GetAxes(R,RX,RY,RZ);
        RX = RX >> Rotation;
        RY = RY >> Rotation;
        RZ = RZ >> Rotation;
        R = OrthoRotation(RX,RY,RZ);
        SetRotation(R);
    }

    SetLocation( Location - Vector(Rotation)*PushBack );

    Super.PostBeginPlay();
    AbandonProjector(Lifetime);
    Destroy();
}

/* Reset()
reset actor to initial state - used when restarting level without reloading.
*/
function Reset()
{
	Destroy();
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
	
	FOV=1
	MaxTraceDistance=64
	bProjectBSP=true
	bProjectTerrain=true
	bProjectStaticMesh=true
	bProjectActor=false

	bClipBSP=true
	bClipStaticMesh=True
	bClipStaticMeshTris=True

    bNoDelete=false
    bStatic=false

	Lifetime=45
    PushBack=24
    RandomOrient=true
    bDecalsEnabled=true

	bProjFlag_Shadow=False
	bProjFlag_VehicleShadow=False
	bProjFlag_LevelShadow=False
	bProjFlag_Blood=False
	bProjFlag_Bullet=True
	bProjFlag_Blast=False
	bProjFlag_SAVIcon=False
	bProjFlag_ObjectiveIcon=False
	bProjFlag_CommandRing=False

	bDeleteSimple=true
}
