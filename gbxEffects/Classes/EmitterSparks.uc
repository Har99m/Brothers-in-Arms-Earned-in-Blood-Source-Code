//=============================================================================
// Sparks emitter.
//
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class EmitterSparks extends Emitter
	poolable( 0, 20 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter98
       Acceleration=(Z=-20.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.130000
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
       StartSizeRange=(X=(Min=10.000000,Max=15.000000),Y=(Min=10.000000,Max=15.000000),Z=(Min=10.000000,Max=15.000000))
       UniformSize=True
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_dawn_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       SubdivisionEnd=4
       UseRandomSubdivision=True
       LifetimeRange=(Min=1.000000,Max=2.000000)
       StartVelocityRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000),Z=(Min=20.000000,Max=80.000000))
	   TriggerDisabled=False
       //SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
       VelocityLossRange=(X=(Max=0.500000),Y=(Max=0.500000),Z=(Min=3.000000,Max=3.000000))
	   Autodestroy=true
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter98'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter99
       UseDirectionAs=PTDU_Up
       Acceleration=(Z=-1000.000000)
       UseCollision=True
       CollisionLODDistance=1000
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.320000
       FadeOut=True
       MaxParticles=30
       RespawnDeadParticles=False
       UseRotationFrom=PTRS_Normal
       StartSizeRange=(X=(Min=8.000000,Max=8.000000),Y=(Min=5.000000,Max=30.000000),Z=(Min=8.000000,Max=8.000000))
       InitialParticlesPerSecond=1000.000000
	   TriggerDisabled=False
       //SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_Brighten
       Texture=Texture't_effect.Particle.tracer_us'
       LifetimeRange=(Min=0.200000,Max=1.000000)	   
       StartVelocityRange=(X=(Min=-700.000000,Max=700.000000),Y=(Min=-700.000000,Max=700.000000),Z=(Min=-700.000000,Max=700.000000))
	   Autodestroy=true
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter99'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter100
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       MaxParticles=1
       RespawnDeadParticles=False
       AlphaTest=False
       ZTest=False
       UseRotationFrom=PTRS_Normal
       SpinParticles=True
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=10.000000,Max=30.000000),Y=(Min=10.000000,Max=30.000000),Z=(Min=10.000000,Max=30.000000))
       UniformSize=True
       InitialParticlesPerSecond=100.000000
	   TriggerDisabled=False
       //SpawnOnTriggerRange=(Min=100.000000,Max=100.000000)
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.flash_blob_b'	   
       LifetimeRange=(Min=0.050000,Max=0.050000)
	   Autodestroy=true
   End Object
   Emitters(2)=SpriteEmitter'SpriteEmitter100'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter101
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.039200
       FadeOut=True
	   Opacity=0.600000
       MaxParticles=1
       RespawnDeadParticles=False
       SpinParticles=True
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=300.000000,Max=300.000000),Y=(Min=300.000000,Max=300.000000),Z=(Min=300.000000,Max=300.000000))
       InitialParticlesPerSecond=1000.000000
	   TriggerDisabled=False
       //SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.flak_flash'
       LifetimeRange=(Min=0.080000,Max=0.080000)
       InitialDelayRange=(Min=0.050000,Max=0.050000)
       //ResetOnTrigger=True
       SpawnOnTriggerPPS=1000.000000
	   Autodestroy=true
   End Object
   Emitters(3)=SpriteEmitter'SpriteEmitter101'

	bDeleteSimple=true
   Autodestroy=true
   bLightChanged=True
   DrawScale=0.100000
   bNoDelete=false
   bStatic=false
}
