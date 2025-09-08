class MuzzleFlashMortar extends Emitter
	poolable( 3, 0 );

defaultproperties
{
    Begin Object Class=SpriteEmitter Name=SpriteEmitter143
        Acceleration=(Z=-50.000000)
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))       
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        Opacity=0.630000
        FadeOutStartTime=0.170000
        FadeOut=True
        FadeInEndTime=0.170000
        FadeIn=True
        MaxParticles=5
        RespawnDeadParticles=False       
		StartLocationRange=(X=(Min=-20.000000,Max=20.000000),Y=(Min=-10.000000,Max=10.000000),Z=(Min=-20.000000,Max=20.000000))
        SpinParticles=True
        SpinsPerSecondRange=(X=(Min=0.050000,Max=0.200000))
        StartSpinRange=(X=(Min=0.400000,Max=0.700000))
        UseSizeScale=True
        UseRegularSizeScale=False
        SizeScale(0)=(RelativeSize=1.000000)
        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.500000)       
		StartSizeRange=(X=(Min=40.000000,Max=60.000000),Y=(Min=40.000000,Max=60.000000),Z=(Min=40.000000,Max=60.000000))
        InitialParticlesPerSecond=300.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.Particle.smoke_lit_a'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        UseRandomSubdivision=True
        LifetimeRange=(Min=1.000000,Max=2.000000)       
		StartVelocityRange=(Y=(Min=-100.000000,Max=-50.000000),Z=(Min=30.000000,Max=300.000000))
        VelocityLossRange=(Y=(Min=3.000000,Max=3.000000),Z=(Max=4.000000))
		AutoDestroy=True
    End Object
    Emitters(0)=SpriteEmitter'SpriteEmitter143'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter144
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))       
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        Opacity=0.400000
        FadeOutStartTime=0.007000
        FadeOut=True
        MaxParticles=1
        RespawnDeadParticles=False
        SpinParticles=True
        StartSpinRange=(X=(Max=1.000000))       
		StartSizeRange=(X=(Min=30.000000,Max=30.000000),Y=(Min=30.000000,Max=30.000000),Z=(Min=30.000000,Max=30.000000))
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.Particle.flash_blob_b'
        LifetimeRange=(Min=0.150000,Max=0.150000)
		AutoDestroy=True
    End Object
    Emitters(1)=SpriteEmitter'SpriteEmitter144'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter145
        Acceleration=(Z=-200.000000)
        UseColorScale=True
        ColorScale(0)=(Color=(B=138,G=154,R=172,A=255))       
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=138,G=154,R=172,A=255))
        Opacity=0.290000
        FadeOutStartTime=0.060000
        FadeOut=True
        FadeInEndTime=0.050000
        FadeIn=True
        MaxParticles=15
        RespawnDeadParticles=False
        StartLocationOffset=(Z=-40.000000)       
		StartLocationRange=(X=(Min=-150.000000,Max=150.000000),Y=(Min=-150.000000,Max=150.000000))
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.Particle.smoke_a'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        BlendBetweenSubdivisions=True
        UseRandomSubdivision=True
        LifetimeRange=(Min=1.000000,Max=1.000000)       
		StartVelocityRange=(X=(Min=-500.000000,Max=500.000000),Y=(Min=-500.000000,Max=500.000000),Z=(Min=80.000000,Max=100.000000))       
		VelocityLossRange=(X=(Min=2.000000,Max=2.000000),Y=(Min=3.000000,Max=3.000000),Z=(Min=2.000000,Max=2.000000))
		AutoDestroy=True
    End Object
    Emitters(2)=SpriteEmitter'SpriteEmitter145'

    AutoDestroy=True
    bLightChanged=True
    DrawScale=0.200000

	bNoDelete=false
	bStatic=false
}
