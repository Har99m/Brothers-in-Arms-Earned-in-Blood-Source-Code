//=============================================================================
// Author: Gearbox Software.
//=============================================================================
#exec OBJ LOAD FILE=..\texture\t_effect.utx

class ImpactEmitterHay extends gbxImpactEmitter;

defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter450
       UseColorScale=True
       FadeOut=True
       RespawnDeadParticles=False
       SpinParticles=True
       AutomaticInitialSpawning=False
       UseRandomSubdivision=True
       DrawStyle=PTDS_AlphaBlend
       bUseZoneParticleAmbient=true
       //UseRotationFrom=PTRS_Actor
	   UseRotationFrom=PTRS_Normal
       Acceleration=(Z=-100.000000)
       ColorScale(0)=(Color=(B=169,G=198,R=214,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=169,G=198,R=214,A=255))
       Opacity=0.380000
       MaxParticles=4
       SpinsPerSecondRange=(X=(Min=0.010000,Max=0.050000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       StartSizeRange=(X=(Min=30.000000,Max=30.000000),Y=(Min=30.000000,Max=30.000000),Z=(Min=30.000000,Max=30.000000))
       InitialParticlesPerSecond=1000.000000
       Texture=Texture't_effect.Particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       LifetimeRange=(Min=2.000000,Max=2.000000)
       StartVelocityRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Min=200.000000,Max=400.000000))
       VelocityLossRange=(X=(Min=10.000000,Max=15.000000),Y=(Min=10.000000,Max=15.000000),Z=(Min=10.000000,Max=15.000000))
       AutoDestroy=true
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter450'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter451
       FadeOut=True
       RespawnDeadParticles=False
       SpinParticles=True
       AutomaticInitialSpawning=False
       UseRandomSubdivision=True
       DrawStyle=PTDS_AlphaBlend
       bUseZoneParticleAmbient=true
       //UseRotationFrom=PTRS_Actor
	   UseRotationFrom=PTRS_Normal
       Acceleration=(Z=-800.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.860000
       SpinsPerSecondRange=(X=(Min=0.100000,Max=0.500000))
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=10.000000,Max=20.000000),Y=(Min=10.000000,Max=20.000000),Z=(Min=10.000000,Max=20.000000))
       InitialParticlesPerSecond=1000.000000
       Texture=Texture't_effect.Particle.hay_bits'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       LifetimeRange=(Min=1.000000,Max=1.000000)
       StartVelocityRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Min=100.000000,Max=300.000000))
       VelocityLossRange=(X=(Min=2.000000,Max=3.000000),Y=(Min=2.000000,Max=3.000000),Z=(Min=2.000000,Max=3.000000))
       AutoDestroy=true
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter451'

   bDirectional=True
   DrawScale=0.100000

	bDeleteSimple=true
   AutoDestroy=True
   bNoDelete=false
}
