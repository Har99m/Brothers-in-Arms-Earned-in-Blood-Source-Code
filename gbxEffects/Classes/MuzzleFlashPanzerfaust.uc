class MuzzleFlashPanzerfaust extends gbxMuzzleFlash
	poolable( 3, 0 );

defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter149
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.170000
       FadeOut=True
       FadeInEndTime=0.170000
       FadeIn=True
       RespawnDeadParticles=False
       StartLocationRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-20.000000,Max=20.000000),Z=(Min=-20.000000,Max=20.000000))
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=0.050000,Max=0.200000))
       StartSpinRange=(X=(Min=0.400000,Max=0.700000))
       StartSizeRange=(X=(Min=40.000000,Max=60.000000),Y=(Min=40.000000,Max=60.000000),Z=(Min=40.000000,Max=60.000000))
       InitialParticlesPerSecond=300.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=1.000000,Max=2.000000)
       StartVelocityRange=(X=(Min=80.000000,Max=200.000000),Y=(Min=-30.000000,Max=30.000000),Z=(Min=-30.000000,Max=30.000000))
       VelocityLossRange=(X=(Min=3.000000,Max=3.000000))
	   AutoDestroy=false
	   ResetOnTrigger=true
	   TriggerDisabled=false
	   CoordinateSystem=PTCS_Relative
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter149'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter150
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.170000
       FadeOut=True
       FadeInEndTime=0.050000
       FadeIn=True
       MaxParticles=20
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
       StartVelocityRange=(X=(Max=800.000000),Y=(Min=-20.000000,Max=20.000000),Z=(Min=-20.000000,Max=20.000000))
       VelocityLossRange=(X=(Min=4.000000,Max=4.000000))
	   AutoDestroy=false
	   ResetOnTrigger=true
	   TriggerDisabled=false
	   CoordinateSystem=PTCS_Relative
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter150'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter151
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.007000
       FadeOut=True
       MaxParticles=1
       RespawnDeadParticles=False
       SpinParticles=True
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=150.000000,Max=150.000000),Y=(Min=150.000000,Max=150.000000),Z=(Min=150.000000,Max=150.000000))
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.flash_blob_b'
       LifetimeRange=(Min=0.150000,Max=0.150000)
	   AutoDestroy=false
	   ResetOnTrigger=true
	   TriggerDisabled=false
	   CoordinateSystem=PTCS_Relative
   End Object
   Emitters(2)=SpriteEmitter'SpriteEmitter151'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter152
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.760000
       FadeOutStartTime=0.170000
       FadeOut=True
       FadeInEndTime=0.170000
       FadeIn=True
       RespawnDeadParticles=False
       StartLocationOffset=(X=-120.000000)
       StartLocationRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-40.000000,Max=40.000000),Z=(Min=-40.000000,Max=40.000000))
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=0.050000,Max=0.200000))
       StartSpinRange=(X=(Min=0.400000,Max=0.700000))
       StartSizeRange=(X=(Min=80.000000),Y=(Min=80.000000),Z=(Min=80.000000))
       InitialParticlesPerSecond=300.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=3.000000,Max=3.000000)
       StartVelocityRange=(X=(Min=-400.000000),Y=(Min=-50.000000,Max=50.000000),Z=(Min=-50.000000,Max=50.000000))
       VelocityLossRange=(X=(Min=3.000000,Max=3.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=1.000000,Max=1.000000))
	   AutoDestroy=false
	   ResetOnTrigger=true
	   TriggerDisabled=false
	   CoordinateSystem=PTCS_Relative
   End Object
   Emitters(3)=SpriteEmitter'SpriteEmitter152'

   DrawScale=0.200000
}
