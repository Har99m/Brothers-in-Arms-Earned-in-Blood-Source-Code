class TelephonePole2Wall extends UtilityPole
    placeable;

//#exec OBJ LOAD FILE=..\staticmesh\s_ext_rural.usx

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_ext_rural.telephone_pole.telephone_pole_2_post", class'StaticMesh')));
}

defaultproperties
{
//    StaticMesh=StaticMesh's_ext_rural.telephone_pole.telephone_pole_2_post'
	EditorStaticMeshName="s_ext_rural.telephone_pole.telephone_pole_2_post"

    WireOffset[0]=(X=5,Y=-75,Z=67)
    WireOffset[1]=(X=5,Y=-75,Z=10)
    NumSegments[0]=10
    NumSegments[1]=10
    Slack[0]=50.0
    Slack[1]=50.0
    Active[0]=1
    Active[1]=1
}