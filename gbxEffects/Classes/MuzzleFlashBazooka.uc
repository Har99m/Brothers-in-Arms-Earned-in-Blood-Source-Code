class MuzzleFlashBazooka extends gbxMuzzleFlash
	poolable( 2, 0 );

defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter119
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.170000
       FadeOut=True
       FadeInEndTime=0.050000
       FadeIn=True
       RespawnDeadParticles=False
       StartLocationRange=(X=(Max=50.000000),Y=(Min=-5.000000,Max=5.000000),Z=(Min=-5.000000,Max=5.000000))
       SpinParticles=True
       SpinCCWorCW=(X=0.140000)
       SpinsPerSecondRange=(X=(Min=0.400000,Max=0.500000))
       StartSpinRange=(X=(Min=0.400000,Max=0.700000))
       StartSizeRange=(X=(Min=25.000000,Max=35.000000),Y=(Min=25.000000,Max=35.000000),Z=(Min=25.000000,Max=35.000000))
       InitialParticlesPerSecond=300.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=0.500000,Max=1.000000)
       StartVelocityRange=(X=(Max=200.000000),Y=(Min=-20.000000,Max=20.000000),Z=(Min=-20.000000,Max=20.000000))
       VelocityLossRange=(X=(Min=4.000000,Max=4.000000))
	   AutoDestroy=false
	   ResetOnTrigger=true
	   TriggerDisabled=false
	   CoordinateSystem=PTCS_Relative
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter119'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter120
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.007000
       FadeOut=True
       MaxParticles=1
       RespawnDeadParticles=False
       SpinParticles=True
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=120.000000,Max=120.000000),Y=(Min=120.000000,Max=120.000000),Z=(Min=120.000000,Max=120.000000))
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.flash_blob_b'
       LifetimeRange=(Min=0.150000,Max=0.150000)
	   AutoDestroy=false
	   ResetOnTrigger=true
	   TriggerDisabled=false
	   CoordinateSystem=PTCS_Relative
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter120'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter121
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.170000
       FadeOut=True
       FadeInEndTime=0.050000
       FadeIn=True
       MaxParticles=15
       RespawnDeadParticles=False
       StartLocationOffset=(X=-140.000000)
       StartLocationRange=(X=(Min=-50.000000),Y=(Min=-5.000000,Max=5.000000),Z=(Min=-5.000000,Max=5.000000))
       SpinParticles=True
       SpinCCWorCW=(X=0.140000)
       SpinsPerSecondRange=(X=(Min=0.300000,Max=0.400000))
       StartSpinRange=(X=(Min=0.400000,Max=0.500000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
       StartSizeRange=(X=(Min=20.000000,Max=35.000000),Y=(Min=20.000000,Max=35.000000),Z=(Min=20.000000,Max=35.000000))
       InitialParticlesPerSecond=300.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=0.500000,Max=1.000000)
       InitialDelayRange=(Min=0.080000,Max=0.080000)
       StartVelocityRange=(X=(Min=-1000.000000,Max=-100.000000),Y=(Min=-20.000000,Max=20.000000),Z=(Min=-20.000000,Max=20.000000))
       VelocityLossRange=(X=(Min=4.000000,Max=4.000000))
	   AutoDestroy=false
	   ResetOnTrigger=true
	   TriggerDisabled=false
	   CoordinateSystem=PTCS_Relative
   End Object
   Emitters(2)=SpriteEmitter'SpriteEmitter121'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter122
       UseDirectionAs=PTDU_Up
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.007000
       FadeOut=True
       MaxParticles=1
       RespawnDeadParticles=False
       StartLocationOffset=(X=-220.000000)
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=50.000000,Max=50.000000),Y=(Min=200.000000,Max=200.000000),Z=(Min=50.000000,Max=50.000000))
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.flash_blob_b'
       LifetimeRange=(Min=0.150000,Max=0.150000)
       StartVelocityRange=(X=(Min=-300.000000,Max=-300.000000))
	   AutoDestroy=false
	   ResetOnTrigger=true
	   TriggerDisabled=false
	   CoordinateSystem=PTCS_Relative
   End Object
   Emitters(3)=SpriteEmitter'SpriteEmitter122'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter123
       UseDirectionAs=PTDU_Up
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.026000
       FadeOut=True
       MaxParticles=1
       RespawnDeadParticles=False
       StartLocationOffset=(X=100.000000)
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=15.000000,Max=15.000000),Y=(Min=200.000000,Max=200.000000),Z=(Min=15.000000,Max=15.000000))
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.flash_blob_b'
       LifetimeRange=(Min=0.150000,Max=0.150000)
       StartVelocityRange=(X=(Min=10000.000000,Max=10000.000000))
	   AutoDestroy=false
	   ResetOnTrigger=true
	   TriggerDisabled=false
	   CoordinateSystem=PTCS_Relative
   End Object
   Emitters(4)=SpriteEmitter'SpriteEmitter123'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter124
       Acceleration=(Z=-200.000000)
       UseColorScale=True
       ColorScale(0)=(Color=(B=138,G=154,R=172,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=138,G=154,R=172,A=255))
       Opacity=0.290000
       FadeOutStartTime=0.060000
       FadeOut=True
       FadeInEndTime=0.050000
       FadeIn=True
       MaxParticles=15
       RespawnDeadParticles=False
       StartLocationOffset=(X=-200.000000,Z=-100.000000)
       StartLocationRange=(X=(Min=-150.000000,Max=150.000000),Y=(Min=-150.000000,Max=150.000000))
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       BlendBetweenSubdivisions=True
       UseRandomSubdivision=True
       LifetimeRange=(Min=1.000000,Max=1.000000)
       StartVelocityRange=(X=(Min=-400.000000,Max=-200.000000),Y=(Min=-200.000000,Max=200.000000),Z=(Min=80.000000,Max=200.000000))
       VelocityLossRange=(X=(Min=2.000000,Max=2.000000),Y=(Min=3.000000,Max=3.000000),Z=(Min=2.000000,Max=2.000000))
	   AutoDestroy=false
	   ResetOnTrigger=true
	   TriggerDisabled=false
	   CoordinateSystem=PTCS_Relative
   End Object
   Emitters(5)=SpriteEmitter'SpriteEmitter124'

   DrawScale=0.300000
}
