class TelephonePole3Post extends UtilityPole
    placeable;

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_ext_rural.telephone_pole.telephone_pole_concrete", class'StaticMesh')));
}

defaultproperties
{
//    StaticMesh=StaticMesh's_ext_rural.telephone_pole.telephone_pole_concrete'
	EditorStaticMeshName="s_ext_rural.telephone_pole.telephone_pole_concrete"

    WireOffset[0]=(X=-63,Y=-16,Z=933)
    NumSegments[0]=10
    Slack[0]=50.0
    Active[0]=1

    WireOffset[1]=(X=63,Y=-16,Z=990)
    NumSegments[1]=10
    Slack[1]=50.0
    Active[1]=1

    WireOffset[2]=(X=63,Y=-16,Z=874)
    NumSegments[2]=10
    Slack[2]=50.0
    Active[2]=1
}