//=============================================================================
// Author: Stephen Palmer, Jeramy Cooke, Gearbox Software.
//=============================================================================
class GrenadeExplosionDefault extends gbxGrenadeExplosion
	poolable( 0, 5 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx



defaultproperties
{
    Begin Object Class=SpriteEmitter Name=SpriteEmitter293
        Acceleration=(Z=-500.000000)
        UseColorScale=True
        ColorScale(0)=(Color=(B=165,G=177,R=197,A=255))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=97,G=112,R=129,A=200))
        Opacity=0.430000
        FadeOutStartTime=1.000000
        FadeOut=True
        MaxParticles=12
        RespawnDeadParticles=False
        AutoResetTimeRange=(Min=1.000000,Max=1.000000)
        StartLocationOffset=(Z=150.000000)
        StartLocationShape=PTLS_Sphere
        SphereRadiusRange=(Max=100.000000)
        StartMassRange=(Min=10.000000,Max=100.000000)
        SpinParticles=True
        RotationOffset=(Yaw=13107)
        SpinsPerSecondRange=(X=(Min=-0.090000,Max=0.090000))
        StartSpinRange=(X=(Min=0.400000,Max=0.600000))
        RotationNormal=(X=3.000000,Z=1.000000)
        UseSizeScale=True
        UseRegularSizeScale=False
        SizeScale(0)=(RelativeSize=4.000000)
        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=10.000000)
        StartSizeRange=(X=(Min=35.000000,Max=45.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.particle.smoke_lit_a'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        SubdivisionEnd=3
        UseRandomSubdivision=True
        LifetimeRange=(Min=3.000000,Max=7.000000)
        InitialDelayRange=(Min=0.050000,Max=0.050000)
        ResetOnTrigger=True
        SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
		StartVelocityRange=(X=(Min=-800.000000,Max=800.000000),Y=(Min=-800.000000,Max=800.000000),Z=(Min=1.000000,Max=1700.000000))
		VelocityLossRange=(X=(Min=4.000000,Max=5.000000),Y=(Min=4.000000,Max=5.000000),Z=(Min=4.000000,Max=5.000000))
		AutoDestroy=True
    End Object
    Emitters(0)=SpriteEmitter'SpriteEmitter293'

    Begin Object Class=BeamEmitter Name=BeamEmitter27
        UseColorScale=True
        ColorScale(0)=(Color=(B=255,G=255,R=255))
		ColorScale(1)=(RelativeTime=0.014286,Color=(B=168,G=251,R=255,A=255))
        ColorScale(2)=(RelativeTime=0.025000,Color=(B=12,G=124,R=250,A=255))
		ColorScale(3)=(RelativeTime=0.025000,Color=(B=157,G=169,R=179,A=255))
        ColorScale(4)=(RelativeTime=1.000000,Color=(B=100,G=113,R=123))
        MaxParticles=15
        RespawnDeadParticles=False
        AutoResetTimeRange=(Min=1.000000,Max=1.000000)
        StartLocationShape=PTLS_Sphere
        SphereRadiusRange=(Max=100.000000)
        UseRotationFrom=PTRS_Normal
        RotationNormal=(X=2.000000,Z=1.000000)
        UseRegularSizeScale=False
		StartSizeRange=(X=(Min=80.000000,Max=120.000000),Y=(Min=80.000000,Max=200.000000),Z=(Min=40.000000,Max=40.000000))
        InitialParticlesPerSecond=300.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.particle.smoke_plume'
        UseRandomSubdivision=True
        LifetimeRange=(Min=0.200000,Max=0.400000)
        ResetOnTrigger=True
        SpawnOnTriggerRange=(Min=70.000000,Max=70.000000)
		StartVelocityRange=(X=(Min=-800.000000,Max=800.000000),Y=(Min=-800.000000,Max=800.000000),Z=(Min=80.000000,Max=1200.000000))
		AutoDestroy=True
    End Object
    Emitters(1)=BeamEmitter'BeamEmitter27'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter294
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        FadeOutStartTime=0.150000
        FadeOut=True
        MaxParticles=5
        RespawnDeadParticles=False
        AutoResetTimeRange=(Min=1.000000,Max=1.000000)
        StartLocationShape=PTLS_Sphere
        SphereRadiusRange=(Max=100.000000)
        SpinParticles=True
        StartSpinRange=(X=(Max=360.000000),Y=(Max=360.000000))
        UseSizeScale=True
        UseRegularSizeScale=False
        SizeScale(0)=(RelativeSize=0.500000)
        SizeScale(1)=(RelativeTime=0.560000,RelativeSize=3.000000)
        SizeScale(2)=(RelativeTime=1.000000,RelativeSize=7.000000)
        StartSizeRange=(X=(Min=40.000000,Max=80.000000))
        UniformSize=True
        InitialParticlesPerSecond=500.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.fire_ball_anim'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        BlendBetweenSubdivisions=True
        LifetimeRange=(Min=0.200000,Max=0.200000)
        ResetOnTrigger=True
        SpawnOnTriggerRange=(Min=100.000000,Max=300.000000)
		StartVelocityRange=(X=(Min=-1000.000000,Max=1000.000000),Y=(Min=-1000.000000,Max=1000.000000),Z=(Max=1000.000000))
		VelocityLossRange=(X=(Min=5.000000,Max=10.000000),Y=(Min=5.000000,Max=10.000000),Z=(Min=5.000000,Max=10.000000))
		AutoDestroy=True
    End Object
    Emitters(2)=SpriteEmitter'SpriteEmitter294'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter295
        UseDirectionAs=PTDU_Up
        UseColorScale=True
        ColorScale(0)=(Color=(B=122,G=122,R=122))
        ColorScale(1)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(2)=(RelativeTime=1.000000,Color=(B=133,G=133,R=133))
        FadeOutStartTime=1.000000
        MaxParticles=1
        RespawnDeadParticles=False
        StartLocationOffset=(Z=50.000000)
        StartSizeRange=(X=(Max=800.000000))
        UniformSize=True
		Sounds(0)=(Sound=Sound'W_GRENADE.EXPLODE',Radius=(Min=8000.000000,Max=8000.000000),Volume=(Min=255.000000,Max=255.000000),Probability=(Min=1.000000,Max=1.000000))
        SpawningSound=PTSC_LinearLocal
        SpawningSoundProbability=(Min=100.000000,Max=100.000000)
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_Brighten
        Texture=Texture't_effect.particle.flash_blob_b'
        LifetimeRange=(Min=0.080000,Max=0.100000)
        ResetOnTrigger=True
        SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
        StartVelocityRange=(Z=(Min=1.000000,Max=1.000000))
		AutoDestroy=True
		SpawnDelayedBySpeedOfSound=true	// GEARBOX: PSV 4/12/2004 added
    End Object
    Emitters(3)=SpriteEmitter'SpriteEmitter295'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter296
        Acceleration=(Z=-400.000000)
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        Opacity=0.670000
        FadeOutStartTime=0.180000
        FadeOut=True
        FadeInEndTime=0.110000
        FadeIn=True
        MaxParticles=60
        RespawnDeadParticles=False
        StartLocationShape=PTLS_Sphere
        SphereRadiusRange=(Max=300.000000)
        UseSizeScale=True
		StartSizeRange=(X=(Min=2.000000,Max=8.000000),Y=(Min=2.000000,Max=8.000000),Z=(Min=2.000000,Max=8.000000))
        UniformSize=True
        InitialParticlesPerSecond=500.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.flash_blob_b'
        LifetimeRange=(Min=0.100000,Max=1.000000)
		StartVelocityRange=(X=(Min=-200.000000,Max=200.000000),Y=(Min=-200.000000,Max=200.000000),Z=(Max=200.000000))
		AutoDestroy=True
    End Object
    Emitters(4)=SpriteEmitter'SpriteEmitter296'

    bLightChanged=True

	bDeleteSimple=true
	AutoDestroy=true
	bNoDelete=false
	bStatic=false
}
