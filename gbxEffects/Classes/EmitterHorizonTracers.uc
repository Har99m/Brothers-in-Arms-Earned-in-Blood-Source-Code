class EmitterHorizonTracers extends Emitter;

#exec OBJ LOAD FILE=..\texture\t_effect.utx



defaultproperties
{
    Begin Object Class=SpriteEmitter Name=SpriteEmitter26
        UseDirectionAs=PTDU_Up
		UseRotationFrom=PTRS_Normal
        Acceleration=(Z=-4000.000000)
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        FadeOutStartTime=3.240000
        FadeOut=True
        MaxParticles=20
        RespawnDeadParticles=False
        Disabled=True
        StartLocationRange=(X=(Min=-180.000000,Max=180.000000),Y=(Min=-180.000000,Max=180.000000))
        StartSizeRange=(X=(Min=200.000000,Max=200.000000),Y=(Min=700.000000,Max=700.000000),Z=(Min=200.000000,Max=200.000000))
        InitialParticlesPerSecond=5.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.tracer_de'
        StartVelocityRange=(X=(Min=-200.000000,Max=200.000000),Y=(Min=-200.000000,Max=200.000000),Z=(Min=25000.000000,Max=30000.000000))
        MaxAbsVelocity=(X=30000.000000,Y=30000.000000,Z=30000.000000)
    End Object
    Emitters(0)=SpriteEmitter'SpriteEmitter26'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter27
		UseRotationFrom=PTRS_Normal
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        MaxParticles=20
        RespawnDeadParticles=False
        Disabled=True
        SpinParticles=True
        StartSpinRange=(X=(Max=1.000000))
        StartSizeRange=(X=(Min=200.000000,Max=400.000000),Y=(Min=500.000000,Max=1500.000000),Z=(Min=500.000000,Max=1500.000000))
        UniformSize=True
        InitialParticlesPerSecond=10.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.flash_blob_b'
        LifetimeRange=(Min=0.050000,Max=0.050000)
    End Object
    Emitters(1)=SpriteEmitter'SpriteEmitter27'

	bLightChanged=True

	bNoDelete=false
	bStatic=false
}
