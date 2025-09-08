class AttachedPart extends Actor;


simulated event Destroyed()
{
	SetOwner( None );
	Super.Destroyed();
}

defaultproperties
{
	bStatic=False
	DrawType=DT_Mesh
	SoundOcclusion=OCCLUSION_None
	
	RemoteRole=Role_NONE
}
