class TelephonePole1Post extends UtilityPole
    placeable;

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_ext_rural.telephone_pole.s_telephone_pole_wooden_1_post", class'StaticMesh')));
}

defaultproperties
{
//    StaticMesh=StaticMesh's_ext_rural.telephone_pole.s_telephone_pole_wooden_1_post'
	EditorStaticMeshName="s_ext_rural.telephone_pole.s_telephone_pole_wooden_1_post"

    WireOffset[0]=(X=-3,Y=-30,Z=950)
    NumSegments[0]=10
    Slack[0]=50.0
    Active[0]=1
}