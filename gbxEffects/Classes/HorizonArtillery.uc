//=============================================================================
// Artillery fire emitter.
//
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class HorizonArtillery extends Emitter
	poolable( 0, 40 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx



defaultproperties
{
    Begin Object Class=SpriteEmitter Name=SpriteEmitter30
        Acceleration=(Z=-50.000000)
        UseColorScale=True
        ColorScale(0)=(Color=(B=221,G=224,R=230,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=194,G=200,R=205,A=200))
        FadeOutStartTime=1.000000
        FadeOut=True
        MaxParticles=5
        RespawnDeadParticles=False
        AutoResetTimeRange=(Min=1.000000,Max=1.000000)
        StartLocationShape=PTLS_Sphere
        SphereRadiusRange=(Max=60.000000)
        StartMassRange=(Min=10.000000,Max=100.000000)
        UseRotationFrom=PTRS_Normal
        SpinParticles=True
        RotationOffset=(Yaw=13107)
        SpinsPerSecondRange=(X=(Min=-0.030000,Max=0.030000))
        StartSpinRange=(X=(Min=0.400000,Max=0.600000))
        RotationNormal=(X=3.000000,Z=1.000000)
        UseSizeScale=True
        UseRegularSizeScale=False
        SizeScale(0)=(RelativeSize=4.000000)
        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=16.000000)
        StartSizeRange=(X=(Min=200.000000,Max=400.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.particle.smoke_dawn_a'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        UseRandomSubdivision=True
        LifetimeRange=(Min=15.000000,Max=20.000000)
        ResetOnTrigger=True
        SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
		StartVelocityRange=(X=(Min=-850.000000,Max=850.000000),Y=(Min=-850.000000,Max=850.000000),Z=(Max=7000.000000))
		VelocityLossRange=(X=(Min=1.000000,Max=2.000000),Y=(Min=1.000000,Max=2.000000),Z=(Min=2.000000,Max=3.000000))
		AutoDestroy=true
    End Object
    Emitters(0)=SpriteEmitter'SpriteEmitter30'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter31
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        FadeOutStartTime=0.150000
        FadeOut=True
        MaxParticles=5
        RespawnDeadParticles=False
        AutoResetTimeRange=(Min=1.000000,Max=1.000000)
        StartLocationShape=PTLS_Sphere
        SphereRadiusRange=(Max=300.000000)
        SpinParticles=True
        StartSpinRange=(X=(Max=360.000000),Y=(Max=360.000000))
        UseSizeScale=True
        UseRegularSizeScale=False
        SizeScale(0)=(RelativeSize=0.500000)
        SizeScale(1)=(RelativeTime=0.560000,RelativeSize=3.000000)
        SizeScale(2)=(RelativeTime=1.000000,RelativeSize=7.000000)
        StartSizeRange=(X=(Min=440.000000,Max=440.000000))
        UniformSize=True
        InitialParticlesPerSecond=500.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.fire_ball_anim'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        BlendBetweenSubdivisions=True
        LifetimeRange=(Min=0.200000,Max=0.400000)
        ResetOnTrigger=True
        SpawnOnTriggerRange=(Min=100.000000,Max=300.000000)
		StartVelocityRange=(X=(Min=-1000.000000,Max=1000.000000),Y=(Min=-1000.000000,Max=1000.000000),Z=(Max=1000.000000))
		VelocityLossRange=(X=(Min=5.000000,Max=10.000000),Y=(Min=5.000000,Max=10.000000),Z=(Min=5.000000,Max=10.000000))
		AutoDestroy=true
    End Object
    Emitters(1)=SpriteEmitter'SpriteEmitter31'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter32
        UseDirectionAs=PTDU_Up
        UseColorScale=True
        ColorScale(0)=(Color=(B=122,G=122,R=122))
        ColorScale(1)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(2)=(RelativeTime=1.000000,Color=(B=133,G=133,R=133))
        FadeOutStartTime=1.000000
        MaxParticles=1
        RespawnDeadParticles=False
        StartLocationOffset=(Z=20.000000)
        StartSizeRange=(X=(Min=6000.000000,Max=6000.000000))
        UniformSize=True
        SpawningSound=PTSC_LinearGlobal
        SpawningSoundProbability=(Min=100.000000,Max=100.000000)
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_Brighten
        Texture=Texture't_effect.particle.flash_blob_b'
        LifetimeRange=(Min=0.150000,Max=0.150000)
        ResetOnTrigger=True
        SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
        StartVelocityRange=(Z=(Min=1.000000,Max=1.000000))
        AutoDestroy=true
    End Object
    Emitters(2)=SpriteEmitter'SpriteEmitter32'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter33
        UseDirectionAs=PTDU_Normal
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        FadeOutStartTime=0.050000
        FadeOut=True
        FadeInEndTime=0.030000
        FadeIn=True
        MaxParticles=1
        RespawnDeadParticles=False
		StartLocationRange=(X=(Min=-2000.000000,Max=2000.000000),Y=(Min=-2000.000000,Max=2000.000000),Z=(Min=8000.000000,Max=8000.000000))
        SpinParticles=True
        StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=10000.000000,Max=15000.000000),Y=(Min=10000.000000,Max=15000.000000),Z=(Min=10000.000000,Max=15000.000000))
        UniformSize=True
        InitialParticlesPerSecond=100.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.particle.flak_flash'
        LifetimeRange=(Min=1.000000,Max=1.000000)
        ResetOnTrigger=True
        AutoDestroy=true
    End Object
    Emitters(3)=SpriteEmitter'SpriteEmitter33'
    bLightChanged=True

    DrawScale=10.000000

	bDeleteSimple=true
	bNoDelete=false
	bStatic=false
	AutoDestroy=true
}
