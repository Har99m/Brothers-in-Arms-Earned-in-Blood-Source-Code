class FireDEFG42Sniper extends FireSubMachineGun
	config(User);

defaultproperties
{
    AmmoClass=class'AmmoDEFG42_'
    AmmoPerFire=1
    DamageType=class'DamageDEFG42_'
    //DamageMin=50
    //DamageMax=60
	Damage_Human_SP=(min=45,max=60)
	Damage_Human_MP=(min=35,max=35)
	Damage_AI_SP=(min=30,max=45)
	Damage_AI_MP=(min=35,max=35)
    bPawnRapidFireAnim=true
	Load=1

    FireAnim=fire
    FireEndAnim=None
    FireLoopAnim=None
    FireAnimRate=1.0
	ReloadAnim=reload
	ReloadAnimRate=1.0

    FlashEmitterClass=class'gbxEffects.MuzzleFlashFG42_'

	FireSoundName="W_FG42.FIRE"

	// Loops
	FireLoopSoundName="W_FG42.FIRELOOP"
	StereoFireLoopSoundName="W_FG42.FIRELOOP_ST"
	FireEndLoopSoundName="W_FG42.FIRELOOPEND"
	StereoFireEndLoopSoundName="W_FG42.FIRELOOPEND_ST"

    //FireSound=Sound'WeaponSounds.AssaultRifle.AssaultRifleFire'
    FireForce="AssaultRifleFire"   // jdf

	PreFireTime=0.0
    FireRateSP=0.1 // SJP: 0.1 = 600 Rnds/min (accurate)
	FireRateMP=0.1 // SJP: 0.1 = 600 Rnds/min (accurate)
    AIFireRateSP=0.1
	AIFireRateMP=0.1
    bModeExclusive=true

	SuppressionMultiplierSP=0.8
	SuppressionMultiplierMP=1.2

    AimErrorMin_Human=450
	AimErrorMax_Human_Crouched=500	
	AimErrorMax_Human_Standing=900
	AimErrorMax_Human_MovingSlow=1200
	AimErrorMax_Human_MovingFast=1300
	AimErrorMin_Human_Zoomed=200
	AimErrorMax_Human_Zoomed=1700
	AimErrorMin_Human_FirstShot=50
	AimErrorMax_Human_FirstShot=150

	AimErrorMin_AI_MP=450
	AimErrorMax_AI_MP_Crouched=500
	AimErrorMax_AI_MP_Standing=900
	AimErrorMax_AI_MP_Moving=1200
	AimMultiplier_AI_MP_Sighted=1.0

	AimErrorMin_AI_SP=450
	AimErrorMax_AI_SP_Crouched=500
	AimErrorMax_AI_SP_Standing=900
	AimErrorMax_AI_SP_Moving=1200
	AimMultiplier_AI_SP_Sighted=1.0

    ShakeOffsetMag=(X=0.0,Y=0.0,Z=0.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=2
    ShakeRotMag=(X=50.0,Y=50.0,Z=50.0)
    ShakeRotRate=(X=10000.0,Y=10000.0,Z=10000.0)
    ShakeRotTime=2

    TweenTime = 0.01

	bWaitForRelease=false

	// Burst count levels.
	Burst_High_SP=(Min=2,Max=3)
	Burst_High_MP=(Min=10,Max=20)
	Burst_Low_SP=(Min=4,Max=6)
	Burst_Low_MP=(Min=10,Max=20)
	Burst_Op_SP=(Min=4,Max=6)
	Burst_Op_MP=(Min=10,Max=30)

	ShotCountMod=3

	m_flRandomBurstRange=0.0

	// This really sucks, but constants are supported here, so I'm just setting this to the value of the constant.
	FireType=1
	bAccurateFirstShot=true
	
	MinFireLoopSustainTime = 0.06
}
