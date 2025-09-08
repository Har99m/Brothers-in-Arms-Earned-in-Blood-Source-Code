class BlastMark extends Scorch;

#exec OBJ LOAD FILE=..\texture\t_effect.utx


simulated function PostBeginPlay()
{
	SetDrawScale( 3.0 + 2.0 * FRand() );
    Super.PostBeginPlay();
}

defaultproperties
{
	RemoteRole=ROLE_None
	FOV=1
	ProjTexture=Texture't_effect.decal.d_blast_mark'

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
