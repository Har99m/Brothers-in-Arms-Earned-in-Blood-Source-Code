class TelephonePole4Post extends UtilityPole
    placeable;

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_ext_rural.telephone_pole.s_telephone_pole_wooden_4_post", class'StaticMesh')));
}

defaultproperties
{
//    StaticMesh=StaticMesh's_ext_rural.telephone_pole.s_telephone_pole_wooden_4_post'
	EditorStaticMeshName="s_ext_rural.telephone_pole.s_telephone_pole_wooden_4_post"

    WireOffset[0]=(X=-120,Y=-19,Z=932)
    NumSegments[0]=10
    Slack[0]=50.0
    Active[0]=1

    WireOffset[1]=(X=-60,Y=-19,Z=932)
    NumSegments[1]=10
    Slack[1]=50.0
    Active[1]=1

    WireOffset[2]=(X=60,Y=-19,Z=932)
    NumSegments[2]=10
    Slack[2]=50.0
    Active[2]=1

    WireOffset[3]=(X=121,Y=-19,Z=932)
    NumSegments[3]=10
    Slack[3]=50.0
    Active[3]=1
}