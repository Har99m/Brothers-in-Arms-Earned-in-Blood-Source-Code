class AttachmentDEK98Sniper extends InstantFireWeaponAttachment;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_de.de_k98_sniper", class'StaticMesh')));
}

defaultproperties
{
	DrawScale=1.0
//    StaticMesh=StaticMesh's_npc_weapon_de.de_k98_sniper'
	DrawType=DT_StaticMesh

    LightType=LT_Pulse
    LightEffect=LE_NonIncidence
    LightPeriod=3
    LightBrightness=50
    LightHue=30
    LightSaturation=150
    LightRadius=4.0

	RelativeLocation=(X=0.000000,Y=1.0000,Z=-0.3000)

	MuzzleTagName=rifle_muzzle
	ChamberTagName=rifle_chamber

	bUseTracers=true
	TracerFrequency=1

	PawnAnimInfoClass=class'PawnAnimInfoFinalK98_'
}
