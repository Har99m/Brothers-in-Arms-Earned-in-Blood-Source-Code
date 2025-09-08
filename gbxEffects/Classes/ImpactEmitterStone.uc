//=============================================================================
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class ImpactEmitterStone extends gbxImpactEmitter;

#exec OBJ LOAD FILE=..\texture\t_effect.utx



//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
    Begin Object Class=SpriteEmitter Name=SpriteEmitter70
        Acceleration=(Z=-20.000000)
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		ColorMultiplierRange=(X=(Min=0.960000,Max=0.960000),Y=(Min=0.760000,Max=0.760000),Z=(Min=0.620000,Max=0.620000))
        Opacity=0.460000
        FadeOutStartTime=0.390000
        FadeOut=True
        FadeInEndTime=0.090000
        FadeIn=True
        MaxParticles=4
        RespawnDeadParticles=False
        UseRotationFrom=PTRS_Normal
        SpinParticles=True
        SpinsPerSecondRange=(X=(Min=0.025000,Max=0.025000))
        StartSpinRange=(X=(Min=0.400000,Max=0.600000))
        UseSizeScale=True
        UseRegularSizeScale=False
        SizeScale(0)=(RelativeSize=1.000000)
        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
		StartSizeRange=(X=(Min=10.000000,Max=20.000000),Y=(Min=10.000000,Max=20.000000),Z=(Min=10.000000,Max=20.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        bUseZoneParticleAmbient=true
        Texture=Texture't_effect.particle.smoke_dawn_a'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        SubdivisionEnd=4
        UseRandomSubdivision=True
        LifetimeRange=(Min=1.000000,Max=3.000000)
		StartVelocityRange=(X=(Min=-20.000000,Max=20.000000),Y=(Min=-20.000000,Max=20.000000),Z=(Min=20.000000,Max=150.000000))
		VelocityLossRange=(X=(Max=0.500000),Y=(Max=0.500000),Z=(Min=3.000000,Max=3.000000))
		SecondsBeforeInactive=0.0
		AutoDestroy=True
    End Object
    Emitters(0)=SpriteEmitter'SpriteEmitter70'

    Begin Object Class=BeamEmitter Name=BeamEmitter6
        UseColorScale=True
        ColorScale(0)=(Color=(B=255,G=255,R=255))
		ColorScale(1)=(RelativeTime=0.014286,Color=(B=168,G=251,R=255,A=255))
        ColorScale(2)=(RelativeTime=0.025000,Color=(B=12,G=124,R=250,A=255))
		ColorScale(3)=(RelativeTime=0.025000,Color=(B=157,G=169,R=179,A=255))
        ColorScale(4)=(RelativeTime=1.000000,Color=(B=100,G=113,R=123))
		ColorMultiplierRange=(X=(Min=0.800000,Max=0.800000),Y=(Min=0.800000,Max=0.800000),Z=(Min=0.800000,Max=0.800000))
        FadeOut=True
        MaxParticles=5
        RespawnDeadParticles=False
        AutoResetTimeRange=(Min=1.000000,Max=1.000000)
        UseRotationFrom=PTRS_Normal
        UseRegularSizeScale=False
		StartSizeRange=(X=(Min=6.000000,Max=8.000000),Y=(Min=6.000000,Max=8.000000))
        InitialParticlesPerSecond=110.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        bUseZoneParticleAmbient=true
        Texture=Texture't_effect.particle.smoke_plume'
        UseRandomSubdivision=True
        LifetimeRange=(Min=0.450000,Max=0.450000)
        ResetOnTrigger=True
        SpawnOnTriggerRange=(Min=70.000000,Max=70.000000)
		StartVelocityRange=(X=(Min=-80.000000,Max=80.000000),Y=(Min=-80.000000,Max=80.000000),Z=(Min=20.000000,Max=120.000000))
		SecondsBeforeInactive=0.0
		AutoDestroy=True
	End Object
    Emitters(1)=BeamEmitter'BeamEmitter6'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter71
        Acceleration=(Z=-800.000000)
        UseCollision=True
		CollisionLODDistance=1000
		DampingFactorRange=(X=(Min=0.400000,Max=0.400000),Y=(Min=0.400000,Max=0.400000),Z=(Min=0.400000,Max=0.400000))
        MaxCollisions=(Min=2.000000,Max=2.000000)
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		ColorMultiplierRange=(X=(Min=0.900000,Max=0.900000),Y=(Min=0.900000,Max=0.900000),Z=(Min=0.900000,Max=0.900000))
        FadeOutStartTime=1.950000
        FadeOut=True
        MaxParticles=5
        RespawnDeadParticles=False
		StartLocationRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000))
        UseRotationFrom=PTRS_Normal
        SpinParticles=True
        SpinsPerSecondRange=(X=(Max=0.400000))
        StartSpinRange=(X=(Max=1.000000))
		DampRotation=True
		RotationDampingFactorRange=(X=(Min=0.400000,Max=0.400000),Y=(Min=0.400000,Max=0.400000),Z=(Min=0.400000,Max=0.400000))
		StartSizeRange=(X=(Min=3.000000,Max=6.000000),Y=(Min=3.000000,Max=6.000000),Z=(Min=3.000000,Max=6.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        bUseZoneParticleAmbient=true
        Texture=Texture't_effect.particle.stone_impact'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        SubdivisionEnd=4
        UseRandomSubdivision=True
        MinSquaredVelocity=0.100000
        LifetimeRange=(Min=3.000000,Max=3.000000)
		StartVelocityRange=(X=(Min=-80.000000,Max=80.000000),Y=(Min=-80.000000,Max=80.000000),Z=(Min=80.000000,Max=400.000000))
		SecondsBeforeInactive=0.0
		AutoDestroy=True
	End Object
    Emitters(2)=SpriteEmitter'SpriteEmitter71'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter72
        UseDirectionAs=PTDU_Up
        Acceleration=(Z=-1600.000000)
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        FadeOutStartTime=0.056000
        FadeOut=True
        MaxParticles=2
        RespawnDeadParticles=False
        UseRotationFrom=PTRS_Normal
		StartSizeRange=(X=(Min=10.000000,Max=10.000000),Y=(Min=20.000000,Max=20.000000),Z=(Min=10.000000,Max=10.000000))
        InitialParticlesPerSecond=100.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_Brighten
        Texture=Texture't_effect.particle.tracer_de'
        LifetimeRange=(Min=0.001000,Max=0.150000)
		StartVelocityRange=(X=(Min=-600.000000,Max=600.000000),Y=(Min=-600.000000,Max=600.000000),Z=(Min=-600.000000,Max=600.000000))
		SecondsBeforeInactive=0.0
		AutoDestroy=True
		LODDistance=1500.0
    End Object
    Emitters(3)=SpriteEmitter'SpriteEmitter72'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter73
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        Opacity=0.620000
        MaxParticles=1
        RespawnDeadParticles=False
        UseRotationFrom=PTRS_Normal
		StartSizeRange=(X=(Min=0.500000,Max=10.000000),Y=(Min=0.500000,Max=10.000000),Z=(Min=0.500000,Max=10.000000))
        UniformSize=True
        InitialParticlesPerSecond=100.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.flash_blob_b'
        LifetimeRange=(Min=0.100000,Max=0.100000)
		SecondsBeforeInactive=0.0
		AutoDestroy=True
    End Object
    Emitters(4)=SpriteEmitter'SpriteEmitter73'

    DrawScale3D=(X=0.100000,Y=0.100000,Z=0.100000)

	bDeleteSimple=true
	AutoDestroy=True
	bNoDelete=false
}
