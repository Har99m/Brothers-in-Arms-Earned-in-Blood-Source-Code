class CommandRing extends DynamicProjector
	transient;

defaultproperties
{
	bHidden=false
	Texture=None
	bDoNotAlphaFog=true
	bDoNotColorFog=true
	RemoteRole=ROLE_None //SDJ 03/17/2004: The order icon should not be replicated
	FOV=1
	ProjTexture=Texture't_interface_mb.HUD.CommandRing'
	bProjectActor=false
	Rotation=(Roll=0,Yaw=0,Pitch=-16384)
	Physics=PHYS_Rotating
	bFixedRotationDir=true
	RotationRate=(Yaw=4000)
	MaxTraceDistance=512
	bOnlyOwnerSee=true	// PSV: 8/3/2004: Only the player controlling this should see it in the world

	bProjFlag_Shadow=False
	bProjFlag_VehicleShadow=False
	bProjFlag_LevelShadow=False
	bProjFlag_Blood=False
	bProjFlag_Bullet=False
	bProjFlag_Blast=False
	bProjFlag_SAVIcon=False
	bProjFlag_ObjectiveIcon=False
	bProjFlag_CommandRing=True
}