//=============================================================================
// Flak emitter.
//
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class EmitterFlak extends Emitter
	poolable( 0, 10 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx


//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter94
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.039200
       FadeOut=True
       MaxParticles=1
       RespawnDeadParticles=False
       SpinParticles=True
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=3000.000000,Max=3000.000000),Y=(Min=3000.000000,Max=3000.000000),Z=(Min=3000.000000,Max=3000.000000))
       InitialParticlesPerSecond=1000.000000
	   TriggerDisabled=False
//       SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.flak_flash'
       LifetimeRange=(Min=0.080000,Max=0.080000)
       InitialDelayRange=(Min=0.050000,Max=0.050000)
       SpawnOnTriggerPPS=1000.000000
	   Sounds(0)=(Sound=Sound'EXPLOSIONS.Flak',Radius=(Min=800000.000000,Max=800000.000000),Pitch=(Min=1.000000,Max=1.000000),Weight=1,Volume=(Min=255.000000,Max=255.000000),Probability=(Min=1.000000,Max=1.000000))
       //SpawningSound=PTSC_Random
	   SpawningSound=PTSC_LinearLocal
       //SpawningSoundIndex=(Max=5.000000)
       SpawningSoundProbability=(Min=1.000000,Max=1.000000)
       AutoDestroy=true
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter94'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter95
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.640000
       MaxParticles=1
       RespawnDeadParticles=False
       SpinParticles=True
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=800.000000,Max=1200.000000),Y=(Min=800.000000,Max=1200.000000),Z=(Min=800.000000,Max=1200.000000))
       InitialParticlesPerSecond=1000.000000
	   TriggerDisabled=False
//       SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.flak_flash'
       LifetimeRange=(Min=0.100000,Max=0.100000)
       SpawnOnTriggerPPS=1000.000000
       AutoDestroy=true
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter95'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter96
       Acceleration=(X=-300.000000)
       UseColorScale=True
       ColorScale(0)=(Color=(B=128,G=128,R=128,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=192,G=192,R=192,A=255))
       FadeOutStartTime=0.700000
       FadeOut=True
       FadeInEndTime=0.060000
       FadeIn=True
       MaxParticles=5
       RespawnDeadParticles=False
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=300.000000)
       SpinParticles=True
       SpinsPerSecondRange=(X=(Max=0.100000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=0.500000)
       SizeScale(1)=(RelativeTime=0.070000,RelativeSize=1.000000)
       SizeScale(2)=(RelativeTime=1.000000,RelativeSize=2.000000)
       StartSizeRange=(X=(Min=300.000000,Max=300.000000),Y=(Min=300.000000,Max=300.000000),Z=(Min=300.000000,Max=300.000000))
       InitialParticlesPerSecond=500.000000
	   TriggerDisabled=False
//       SpawnOnTriggerRange=(Min=500.000000,Max=500.000000)
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_dawn_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=2.000000)
       InitialDelayRange=(Min=0.080000,Max=0.080000)
       SpawnOnTriggerPPS=500.000000
       StartVelocityRange=(X=(Min=-40.000000,Max=40.000000),Y=(Min=-40.000000,Max=40.000000),Z=(Min=-40.000000,Max=40.000000))
       AutoDestroy=true
   End Object
   Emitters(2)=SpriteEmitter'SpriteEmitter96'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter97
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.640000
       MaxParticles=1
       RespawnDeadParticles=False
       StartSizeRange=(X=(Min=8000.000000,Max=8000.000000),Y=(Min=8000.000000,Max=8000.000000),Z=(Min=8000.000000,Max=8000.000000))
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.glow_lamp'
       LifetimeRange=(Min=0.050000,Max=0.050000)
       SpawnOnTriggerPPS=1000.000000
       AutoDestroy=true
   End Object
   Emitters(3)=SpriteEmitter'SpriteEmitter97'

	bDeleteSimple=true
   Autodestroy=true
   AutoReset=True
   bLightChanged=True
   bNoDelete=false
   bStatic=false
}
