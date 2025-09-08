class TankProjectileScorch extends Scorch;

#exec OBJ LOAD FILE=..\texture\t_effect.utx


simulated function PostBeginPlay()
{
	SetDrawScale( 5.0 + 3.0 * FRand() );
    Super.PostBeginPlay();
}

defaultproperties
{
    ProjectorArchetype=PRJA_BasicRefPose
	RemoteRole=ROLE_None
	ProjTexture=Texture't_effect.decal.d_blast_mark'

	FOV=1
	bProjectBSP=true
	bProjectTerrain=true
	bProjectStaticMesh=true
	bProjectActor=true
	bProjectOnBackfaces=true

	Lifetime=45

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
