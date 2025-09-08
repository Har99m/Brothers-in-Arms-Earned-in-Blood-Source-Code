//=============================================================================
// Explosion class (add more detail here).
//
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class ExplosionFlak extends gbxGrenadeExplosion
	poolable( 0, 10 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx



//---------------------------------------------------------
// Variables
//---------------------------------------------------------

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
    Begin Object Class=SpriteEmitter Name=SpriteEmitter270
        UseDirectionAs=PTDU_Normal
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        Opacity=0.610000
        FadeOut=True
        MaxParticles=1
        RespawnDeadParticles=False
        SpinParticles=True
        StartSpinRange=(X=(Max=1.000000))
        StartSizeRange=(X=(Min=12.000000,Max=30.000000),Y=(Min=12.000000,Max=30.000000),Z=(Min=12.000000,Max=30.000000))
        UniformSize=True
        InitialParticlesPerSecond=100.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.particle.flak_flash'
        LifetimeRange=(Min=0.500000,Max=0.500000)
        TriggerDisabled=False
        SpawnOnTriggerRange=(Min=100.000000,Max=100.000000)
        StartVelocityRange=(X=(Min=-1.000000,Max=-1.000000))
        AutoDestroy=true
    End Object
    Emitters(0)=SpriteEmitter'SpriteEmitter270'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter271
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        MaxParticles=8
        RespawnDeadParticles=False
        StartLocationShape=PTLS_Sphere
        SphereRadiusRange=(Max=1.200000)
        SpinParticles=True
        SpinsPerSecondRange=(X=(Max=0.500000))
        StartSpinRange=(X=(Max=1.000000))
        StartSizeRange=(X=(Min=2.000000,Max=2.000000),Y=(Min=2.000000,Max=2.000000),Z=(Min=2.000000,Max=2.000000))
        UniformSize=True
        InitialParticlesPerSecond=100.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.fire_ball_anim'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        UseRandomSubdivision=True
        LifetimeRange=(Min=0.100000,Max=0.100000)
        TriggerDisabled=False
        SpawnOnTriggerRange=(Min=100.000000,Max=100.000000)
        AutoDestroy=true
    End Object
    Emitters(1)=SpriteEmitter'SpriteEmitter271'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter272
        Acceleration=(X=-1.200000)
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        ColorMultiplierRange=(X=(Min=0.580000,Max=0.580000),Y=(Min=0.580000,Max=0.580000),Z=(Min=0.600000,Max=0.600000))
        Opacity=0.340000
        FadeOutStartTime=0.240000
        FadeOut=True
        RespawnDeadParticles=False
        StartLocationRange=(X=(Min=-1.000000,Max=1.000000),Y=(Min=-1.000000,Max=1.000000),Z=(Min=-1.000000,Max=1.000000))
        SpinParticles=True
        StartSpinRange=(X=(Min=-0.300000,Max=-0.300000))
        StartSizeRange=(X=(Min=1.000000,Max=2.000000),Y=(Min=1.000000,Max=2.000000),Z=(Min=1.000000,Max=2.000000))
        UniformSize=True
        InitialParticlesPerSecond=100.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.particle.smoke_dawn_a'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        UseRandomSubdivision=True
        LifetimeRange=(Max=6.000000)
        InitialDelayRange=(Min=0.200000,Max=0.200000)
        TriggerDisabled=False
        SpawnOnTriggerRange=(Min=100.000000,Max=100.000000)
        StartVelocityRange=(X=(Min=-1.200000,Max=1.200000),Y=(Min=-1.200000,Max=1.200000),Z=(Min=-1.200000,Max=1.200000))
        VelocityLossRange=(X=(Min=0.400000,Max=0.600000),Y=(Min=0.400000,Max=0.600000),Z=(Min=0.400000,Max=0.600000))
        AutoDestroy=true
    End Object
    Emitters(2)=SpriteEmitter'SpriteEmitter272'

	bDeleteSimple=true
    AutoDestroy=true
    bLightChanged=True
    DrawScale3D=(X=2.000000,Y=2.000000,Z=2.000000)
    bUnlit=False
    SoundVolume=0
    bDirectional=True
	bNoDelete=false
	bStatic=false
}
