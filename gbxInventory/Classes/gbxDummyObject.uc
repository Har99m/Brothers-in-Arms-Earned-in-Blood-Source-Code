class gbxDummyObject extends Actor;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	//SetStaticMesh(StaticMesh(DynamicLoadObject("s_military_de.Weapon.mortar_round", class'StaticMesh')));
}



simulated function Tick(float DeltaTime)
{
	Super.Tick( DeltaTime );

}

simulated function Timer()
{
	Super.Timer();
	SetPhysics( PHYS_None );
}


defaultproperties
{

	Physics=PHYS_None
	DrawScale=1.00000
    bCollideWorld=true
	bFixedRotationDir=True
	DrawType=DT_STATICMESH
}