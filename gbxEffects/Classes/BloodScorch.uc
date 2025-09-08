class BloodScorch extends Scorch;

#exec OBJ LOAD FILE=..\texture\t_effect.utx



var texture Splats[3];

simulated function PostBeginPlay()
{
    ProjTexture = splats[Rand(3)];
	SetDrawScale( 0.8 + 1.2 * FRand() );
    Super.PostBeginPlay();
}

defaultproperties
{
	bNetTemporary=true
	bGameRelevant=true
	RemoteRole=ROLE_None
	MaxTraceDistance=60
	FOV=6
	splats(0)=Texture't_effect.decal.d_blood_splat_01'
	splats(1)=Texture't_effect.decal.d_blood_splat_02'
	splats(2)=Texture't_effect.decal.d_blood_splat_03'
	ProjTexture=Texture't_effect.decal.d_blood_splat_01'

	Lifetime=45
	
	bProjFlag_Shadow=False
	bProjFlag_VehicleShadow=False
	bProjFlag_LevelShadow=False
	bProjFlag_Blood=True
	bProjFlag_Bullet=False
	bProjFlag_Blast=False
	bProjFlag_SAVIcon=False
	bProjFlag_ObjectiveIcon=False
}
