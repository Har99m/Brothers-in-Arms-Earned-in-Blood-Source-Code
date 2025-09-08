class TelephonePoint extends UtilityPole
    placeable;

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_ext_rural.telephone_pole.telephone_pole_post", class'StaticMesh')));
}

defaultproperties
{
//    StaticMesh=StaticMesh's_ext_rural.telephone_pole.telephone_pole_post'
	EditorStaticMeshName="s_ext_rural.telephone_pole.telephone_pole_post"

    WireOffset[0]=(X=-2,Y=-30,Z=17)
    NumSegments[0]=10
    Slack[0]=50.0
    Active[0]=1
}