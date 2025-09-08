class TankDeath extends Emitter;

defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter1
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.030000
       FadeOut=True
       MaxParticles=10
       Name="fire"
       SphereRadiusRange=(Max=100.000000)
       RevolutionCenterOffsetRange=(Y=(Min=100.000000,Max=100.000000))
       RevolutionsPerSecondRange=(X=(Min=0.100000,Max=0.100000))
       SpinParticles=True
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       UseSizeScale=True
       StartSizeRange=(X=(Min=50.000000,Max=200.000000),Y=(Min=50.000000,Max=200.000000),Z=(Min=50.000000,Max=200.000000))
       UniformSize=True
       InitialParticlesPerSecond=30.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.fire_ground_a'
       TextureUSubdivisions=4
       TextureVSubdivisions=8
       BlendBetweenSubdivisions=True
       SubdivisionEnd=31
       LifetimeRange=(Min=1.000000,Max=2.000000)
       InitialDelayRange=(Min=0.500000,Max=0.500000)
       ResetOnTrigger=True
       SpawnOnTriggerPPS=120.000000
       StartVelocityRange=(Z=(Max=50.000000))
       AutoDestroy=true
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter1'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter8
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.170000
       FadeOutStartTime=0.250000
       FadeOut=True
       FadeInEndTime=0.250000
       FadeIn=True
       MaxParticles=20
       Name="fire_flicker"
       StartLocationRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Max=300.000000))
       SpinParticles=True
       StartSpinRange=(X=(Min=0.500000,Max=0.500000))
       StartSizeRange=(X=(Min=150.000000,Max=200.000000),Y=(Min=150.000000,Max=200.000000),Z=(Min=150.000000,Max=200.000000))
       InitialParticlesPerSecond=10.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.smoke_underlit'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=0.500000,Max=0.500000)
       InitialDelayRange=(Min=0.500000,Max=0.500000)
       ResetOnTrigger=True
       StartVelocityRange=(Z=(Min=50.000000,Max=100.000000))
       AutoDestroy=true
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter8'

    bUnlit=True

	bDeleteSimple=true
	AutoDestroy=true
	bNoDelete=false
	bStatic=false
	bBlockActors=false
	bBlockPlayers=false
}

