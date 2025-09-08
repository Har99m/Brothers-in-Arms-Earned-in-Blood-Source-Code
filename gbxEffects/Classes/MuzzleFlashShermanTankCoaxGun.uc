//=============================================================================
// Muzzle flash effect for the Sherman Tank bow machine gun
//=============================================================================
class MuzzleFlashShermanTankCoaxGun extends gbxMuzzleFlash
	transient;

#exec OBJ LOAD FILE=..\texture\t_effect.utx



//---------------------------------------------------------
//	InitializeMuzzleFlash
//---------------------------------------------------------
function InitializeMuzzleFlash()
{
	Emitters[0].Trigger();
	Emitters[0].bSuspendSpawning = true;
}

//---------------------------------------------------------
//	ShowMuzzleFlash
//---------------------------------------------------------
function ShowMuzzleFlash()
{
	local int i;

	for( i = 1; i < Emitters.Length; i++ )
	{
		Emitters[i].Trigger();
	}
}

//---------------------------------------------------------
//	HideMuzzleFlash
//---------------------------------------------------------
function HideMuzzleFlash()
{
}

//---------------------------------------------------------
//	FireButtonPressed
//---------------------------------------------------------
function FireButtonPressed()
{
	Emitters[0].Trigger();
	Emitters[0].Trigger();
	Emitters[0].bSuspendSpawning = false;
}

//---------------------------------------------------------
//	FireButtonReleased
//---------------------------------------------------------
function FireButtonReleased()
{
	Emitters[0].bSuspendSpawning = true;
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SpriteEmitter158
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        Opacity=0.130000
        FadeOutStartTime=0.260000
        FadeOut=True
        FadeInEndTime=0.040000
        FadeIn=True
        //MaxParticles=1
		MaxParticles=10	//naj
        //RespawnDeadParticles=False
		RespawnDeadParticles=true
		StartLocationRange=(X=(Min=-70.000000),Y=(Min=-5.000000,Max=5.000000),Z=(Min=-5.000000,Max=5.000000))
        SphereRadiusRange=(Max=10.000000)
        SpinParticles=True
        SpinsPerSecondRange=(X=(Max=0.100000))
        StartSpinRange=(X=(Min=0.400000,Max=0.600000))
        UseSizeScale=True
        UseRegularSizeScale=False
        SizeScale(0)=(RelativeSize=0.300000)
        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=0.600000)
		StartSizeRange=(X=(Min=40.000000,Max=80.000000),Y=(Min=40.000000,Max=80.000000),Z=(Min=40.000000,Max=80.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=true
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.particle.smoke_lit_a'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        SubdivisionEnd=3
        UseRandomSubdivision=True
        LifetimeRange=(Min=0.500000,Max=1.500000)
        InitialDelayRange=(Min=0.080000,Max=0.080000)
		StartVelocityRange=(X=(Max=20.000000),Y=(Max=20.000000),Z=(Max=60.000000))
		VelocityLossRange=(X=(Min=2.000000,Max=2.000000),Y=(Min=2.000000,Max=2.000000),Z=(Min=2.000000,Max=2.000000))
		ResetOnTrigger=true
    End Object
    Emitters(0)=SpriteEmitter'SpriteEmitter158'

    Begin Object Class=BeamEmitter Name=BeamEmitter78
        BeamDistanceRange=(Min=30.000000,Max=45.000000)
        DetermineEndPointBy=PTEP_Distance
        LowFrequencyPoints=2
        HighFrequencyPoints=2
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        MaxParticles=1
        RespawnDeadParticles=False
		//RespawnDeadParticles=True	//naj
		UseRotationFrom=PTRS_Actor	//naj
		//RotationOffset=(Pitch=32768,Yaw=0,Roll=0) //naj
        UseSizeScale=True
        UseRegularSizeScale=False
		StartSizeRange=(X=(Min=5.000000,Max=8.000000),Y=(Min=5.000000,Max=8.000000),Z=(Min=5.000000,Max=8.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.flash_spike_a'
        LifetimeRange=(Min=0.100000,Max=0.100000)
		//StartVelocityRange=(X=(Min=-1.000000,Max=-1.000000),Y=(Min=-12.000000,Max=-8.000000),Z=(Min=8.000000,Max=12.000000))
		StartVelocityRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=-12.000000,Max=-8.000000),Z=(Min=8.000000,Max=12.000000))
		ResetOnTrigger=true	//naj
		UseSkeletalLocationAs=PTSU_Location
		MustTickOnce=true
    End Object
    Emitters(1)=BeamEmitter'BeamEmitter78'

    Begin Object Class=BeamEmitter Name=BeamEmitter79
        BeamDistanceRange=(Min=120.000000,Max=140.000000)
        DetermineEndPointBy=PTEP_Distance
        LowFrequencyPoints=2
        HighFrequencyPoints=2
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        MaxParticles=1
        RespawnDeadParticles=False
		//RespawnDeadParticles=True	//naj
		UseRotationFrom=PTRS_Actor	//naj
		//RotationOffset=(Pitch=32768,Yaw=0,Roll=0) //naj
        //StartLocationRange=(X=(Min=-20.000000,Max=-20.000000))
		StartLocationRange=(X=(Min=20.000000,Max=20.000000))
        StartLocationShape=PTLS_Sphere
        SphereRadiusRange=(Max=5.000000)
        UseSizeScale=True
        UseRegularSizeScale=False
		StartSizeRange=(X=(Min=18.000000,Max=30.000000),Y=(Min=18.000000,Max=30.000000),Z=(Min=18.000000,Max=30.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.flash_spike_a'
        LifetimeRange=(Min=0.100000,Max=0.100000)
        //StartVelocityRange=(X=(Min=-10.000000,Max=-10.000000))
		StartVelocityRange=(X=(Min=10.000000,Max=10.000000))
		ResetOnTrigger=true	//naj
		MustTickOnce=true
    End Object
    Emitters(2)=BeamEmitter'BeamEmitter79'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter159
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        MaxParticles=1
        RespawnDeadParticles=False
		//RespawnDeadParticles=True	//naj
		UseRotationFrom=PTRS_Actor	//naj
		//RotationOffset=(Pitch=32768,Yaw=0,Roll=0) //naj
        StartLocationOffset=(X=-15.000000)
		//StartLocationRange=(X=(Min=-3.000000),Y=(Min=-3.000000,Max=3.000000),Z=(Min=-3.000000,Max=3.000000))
		StartLocationRange=(X=(Min=3.000000),Y=(Min=-3.000000,Max=3.000000),Z=(Min=-3.000000,Max=3.000000))
        SphereRadiusRange=(Max=2.000000)
        SpinParticles=True
        StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=18.000000,Max=30.000000),Y=(Min=18.000000,Max=30.000000),Z=(Min=18.000000,Max=30.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.flash_blob_a'
        LifetimeRange=(Min=0.100000,Max=0.100000)
		ResetOnTrigger=true	//naj
		MustTickOnce=true
    End Object
    Emitters(3)=SpriteEmitter'SpriteEmitter159'

    Begin Object Class=BeamEmitter Name=BeamEmitter80
        BeamDistanceRange=(Min=30.000000,Max=45.000000)
        DetermineEndPointBy=PTEP_Distance
        LowFrequencyPoints=2
        HighFrequencyPoints=2
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        MaxParticles=1
        RespawnDeadParticles=False
		//RespawnDeadParticles=True	//naj
		UseRotationFrom=PTRS_Actor	//naj
		//RotationOffset=(Pitch=32768,Yaw=0,Roll=0) //naj
        UseSizeScale=True
        UseRegularSizeScale=False
		StartSizeRange=(X=(Min=5.000000,Max=8.000000),Y=(Min=5.000000,Max=8.000000),Z=(Min=5.000000,Max=8.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.flash_spike_a'
        LifetimeRange=(Min=0.100000,Max=0.100000)
		//StartVelocityRange=(X=(Min=-1.000000,Max=-1.000000),Y=(Min=8.000000,Max=12.000000),Z=(Min=8.000000,Max=12.000000))
		StartVelocityRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=8.000000,Max=12.000000),Z=(Min=8.000000,Max=12.000000))
		ResetOnTrigger=true	//naj
		MustTickOnce=true
    End Object
    Emitters(4)=BeamEmitter'BeamEmitter80'

    Begin Object Class=BeamEmitter Name=BeamEmitter81
        BeamDistanceRange=(Min=30.000000,Max=45.000000)
        DetermineEndPointBy=PTEP_Distance
        LowFrequencyPoints=2
        HighFrequencyPoints=2
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        MaxParticles=1
        RespawnDeadParticles=False
		//RespawnDeadParticles=True	//naj
		UseRotationFrom=PTRS_Actor	//naj
		//RotationOffset=(Pitch=32768,Yaw=0,Roll=0) //naj
        UseSizeScale=True
        UseRegularSizeScale=False
		StartSizeRange=(X=(Min=5.000000,Max=8.000000),Y=(Min=5.000000,Max=8.000000),Z=(Min=5.000000,Max=8.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.flash_spike_a'
        LifetimeRange=(Min=0.100000,Max=0.100000)
		//StartVelocityRange=(X=(Min=-1.000000,Max=-1.000000),Y=(Min=8.000000,Max=12.000000),Z=(Min=-12.000000,Max=-8.000000))
		StartVelocityRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=8.000000,Max=12.000000),Z=(Min=-12.000000,Max=-8.000000))
		ResetOnTrigger=true	//naj
		MustTickOnce=true
    End Object
    Emitters(5)=BeamEmitter'BeamEmitter81'

    Begin Object Class=BeamEmitter Name=BeamEmitter82
        BeamDistanceRange=(Min=30.000000,Max=45.000000)
        DetermineEndPointBy=PTEP_Distance
        LowFrequencyPoints=2
        HighFrequencyPoints=2
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        MaxParticles=1
        RespawnDeadParticles=False
		//RespawnDeadParticles=True	//naj
		UseRotationFrom=PTRS_Actor	//naj
		//RotationOffset=(Pitch=32768,Yaw=0,Roll=0) //naj
        UseSizeScale=True
        UseRegularSizeScale=False
		StartSizeRange=(X=(Min=5.000000,Max=8.000000),Y=(Min=5.000000,Max=8.000000),Z=(Min=5.000000,Max=8.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.flash_spike_a'
        LifetimeRange=(Min=0.100000,Max=0.100000)
		//StartVelocityRange=(X=(Min=-1.000000,Max=-1.000000),Y=(Min=-12.000000,Max=-8.000000),Z=(Min=-12.000000,Max=-8.000000))
		StartVelocityRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=-12.000000,Max=-8.000000),Z=(Min=-12.000000,Max=-8.000000))
		ResetOnTrigger=true	//naj
		MustTickOnce=true
    End Object
    Emitters(6)=BeamEmitter'BeamEmitter82'

    bLightChanged=True
    DrawScale=0.050000
    bUnlit=True

	bNoDelete=false
	bStatic=false
	bHardAttach=true
}
