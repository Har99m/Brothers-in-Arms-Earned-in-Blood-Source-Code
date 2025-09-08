class AttachmentUSThompson extends InstantFireWeaponAttachment;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_us.us_thompson", class'StaticMesh')));
}

defaultproperties
{
	DrawScale=1.0
//    StaticMesh=StaticMesh's_npc_weapon_us.us_thompson'
	DrawType=DT_StaticMesh

    //MuzFlashClass=class'gbxEffects.MuzzleFlashThompson'
    //bFlashForPrimary=true
    //bFlashLight=true

    LightType=LT_Pulse
    LightEffect=LE_NonIncidence
    LightPeriod=3
    LightBrightness=50
    LightHue=30
    LightSaturation=150
    LightRadius=4.0

	RelativeLocation=(X=0.000000,Y=1.0000,Z=-0.3000)

	MuzzleTagName=rifle_muzzle_thompson
	ChamberTagName=rifle_chamber

	PawnAnimInfoClass=class'PawnAnimInfoFinalSubMachineGun'

	bUseTracers=true
	bFirstPersonTracers=false
	TracerFrequency=3
}
