class EmitterDirtBits extends Emitter
	poolable( 0, 20 );

defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter92
       Acceleration=(Z=-4000.000000)
       UseColorScale=True
       ColorScale(0)=(Color=(B=165,G=147,R=131,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       MaxParticles=20
       RespawnDeadParticles=False
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=0.200000,Max=1.000000))
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=10.000000,Max=30.000000),Y=(Min=10.000000,Max=30.000000),Z=(Min=10.000000,Max=30.000000))
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.dirt_bits'
       LifetimeRange=(Min=2.000000,Max=2.000000)
       StartVelocityRange=(X=(Min=-100.000000,Max=400.000000),Y=(Min=-200.000000,Max=200.000000),Z=(Min=400.000000,Max=1500.000000))
       AutoDestroy=True
	   SecondsBeforeInactive=0
	   ZTest=true
	   ZWrite=true
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter92'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter93
       Acceleration=(Z=-100.000000)
       UseColorScale=True
       ColorScale(0)=(Color=(B=53,G=62,R=68,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=53,G=62,R=68,A=255))
       Opacity=0.330000
       FadeOutStartTime=0.160000
       FadeOut=True
       FadeInEndTime=0.050000
       FadeIn=True
       MaxParticles=5
       RespawnDeadParticles=False
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=0.100000,Max=0.300000))
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=50.000000),Y=(Min=50.000000),Z=(Min=50.000000))
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=2.000000,Max=2.000000)
       StartVelocityRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Max=100.000000))
       VelocityLossRange=(X=(Min=1.000000,Max=2.000000),Y=(Min=1.000000,Max=2.000000),Z=(Min=1.000000,Max=2.000000))
       AutoDestroy=True
	   SecondsBeforeInactive=0
	   ZTest=true
	   ZWrite=false
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter93'

	bDeleteSimple=True
   AutoDestroy=True
   DrawScale=0.500000
}
