//=============================================================================
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class ImpactEmitterPlaster extends gbxImpactEmitter;

#exec OBJ LOAD FILE=..\texture\t_effect.utx

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter452
       FadeOut=True
       FadeIn=True
       RespawnDeadParticles=False
       SpinParticles=True
       UseSizeScale=True
       UseRegularSizeScale=False
       AutomaticInitialSpawning=False
       UseRandomSubdivision=True
       DrawStyle=PTDS_AlphaBlend
       bUseZoneParticleAmbient=true
       Acceleration=(Z=-100.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.540000
       FadeOutStartTime=0.140000
       FadeInEndTime=0.140000
       MaxParticles=6
	   UseRotationFrom=PTRS_Normal
       StartLocationRange=(Z=(Max=10.000000))
       SpinsPerSecondRange=(X=(Min=0.050000,Max=0.090000))
       StartSpinRange=(X=(Max=1.000000))
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
       StartSizeRange=(X=(Min=10.000000,Max=15.000000),Y=(Min=10.000000,Max=15.000000),Z=(Min=10.000000,Max=15.000000))
       InitialParticlesPerSecond=1000.000000
       Texture=Texture't_effect.Particle.smoke_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       LifetimeRange=(Min=2.000000,Max=2.000000)
       StartVelocityRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000),Z=(Min=50.000000,Max=350.000000))
       VelocityLossRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=8.000000,Max=8.000000))
       AutoDestroy=true
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter452'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter453
       RespawnDeadParticles=False
       SpinParticles=True
       AutomaticInitialSpawning=False
       UseRandomSubdivision=True
       DrawStyle=PTDS_AlphaBlend
       bUseZoneParticleAmbient=true
       Acceleration=(Z=-1000.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       MaxParticles=3
	   UseRotationFrom=PTRS_Normal
       SpinsPerSecondRange=(X=(Min=0.300000,Max=2.000000))
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=2.000000,Max=7.000000),Y=(Min=2.000000,Max=7.000000),Z=(Min=2.000000,Max=7.000000))
       InitialParticlesPerSecond=1000.000000
       Texture=Texture't_effect.Particle.stone_impact'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       StartVelocityRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Min=100.000000,Max=300.000000))
       AutoDestroy=true
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter453'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter454
       UseDirectionAs=PTDU_Up
       FadeOut=True
       FadeIn=True
       RespawnDeadParticles=False
       SpinParticles=True
	   UseRotationFrom=PTRS_Normal
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       bUseZoneParticleAmbient=true
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       ColorMultiplierRange=(X=(Min=0.800000,Max=0.800000),Y=(Min=0.800000,Max=0.800000),Z=(Min=0.800000,Max=0.800000))
       FadeOutStartTime=0.008000
       FadeInEndTime=0.008000
       MaxParticles=1
       StartLocationOffset=(Z=10.000000)
       StartSpinRange=(X=(Min=-0.250000,Max=-0.250000))
       StartSizeRange=(X=(Min=15.000000,Max=20.000000),Y=(Min=10.000000,Max=10.000000),Z=(Min=15.000000,Max=20.000000))
       InitialParticlesPerSecond=1000.000000
       Texture=Texture't_effect.Particle.blood_spurt_smoke'
       LifetimeRange=(Min=0.200000,Max=0.200000)
       StartVelocityRange=(Z=(Min=5.000000,Max=5.000000))
       AutoDestroy=true
   End Object
   Emitters(2)=SpriteEmitter'SpriteEmitter454'
   DrawScale=0.100000
	bDeleteSimple=true
   AutoDestroy=True
   bNoDelete=false
}

