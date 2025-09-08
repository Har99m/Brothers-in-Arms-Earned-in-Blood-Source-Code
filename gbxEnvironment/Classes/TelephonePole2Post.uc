class TelephonePole2Post extends UtilityPole
    placeable;

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_ext_rural.telephone_pole.s_telephone_pole_wooden_2_post", class'StaticMesh')));
}

defaultproperties
{
//    StaticMesh=StaticMesh's_ext_rural.telephone_pole.s_telephone_pole_wooden_2_post'
	EditorStaticMeshName="s_ext_rural.telephone_pole.s_telephone_pole_wooden_2_post"

    WireOffset[0]=(X=-2,Y=-31,Z=950)
    NumSegments[0]=10
    Slack[0]=50.0
    Active[0]=1

    WireOffset[1]=(X=-2,Y=-31,Z=890)
    NumSegments[1]=10
    Slack[1]=50.0
    Active[1]=1
}