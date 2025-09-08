class TelephonePole4Wall extends UtilityPole
    placeable;

//#exec OBJ LOAD FILE=..\staticmesh\s_ext_rural.usx

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_ext_rural.telephone_pole.telephone_pole_4_post", class'StaticMesh')));
}

defaultproperties
{
//    StaticMesh=StaticMesh's_ext_rural.telephone_pole.telephone_pole_4_post'
	EditorStaticMeshName="s_ext_rural.telephone_pole.telephone_pole_4_post"

    WireOffset[0]=(X=5,Y=-75,Z=130)
    WireOffset[1]=(X=5,Y=-75,Z=70)
    WireOffset[2]=(X=5,Y=-75,Z=10)
    WireOffset[3]=(X=5,Y=-75,Z=-50)
    NumSegments[0]=10
    NumSegments[1]=10
    NumSegments[2]=10
    NumSegments[3]=10
    Slack[0]=50.0
    Slack[1]=50.0
    Slack[2]=50.0
    Slack[3]=50.0
    Active[0]=1
    Active[1]=1
    Active[2]=1
    Active[3]=1
}