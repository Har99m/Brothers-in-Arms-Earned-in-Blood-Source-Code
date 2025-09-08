//=============================================================================
// Author: Me
//=============================================================================
class MortarExplosionDefault extends gbxGrenadeExplosion
	poolable( 0, 5 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx


defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter13
       FadeOut=True
       FadeIn=True
       RespawnDeadParticles=False
       SpinParticles=True
       UseSizeScale=True
       UseRegularSizeScale=False
       AutomaticInitialSpawning=False
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.020000
       FadeInEndTime=0.020000
       MaxParticles=1
       Name="fire_blast"
       StartLocationRange=(X=(Min=-20.000000,Max=20.000000),Y=(Min=-20.000000,Max=20.000000),Z=(Min=-20.000000,Max=20.000000))
       StartSpinRange=(X=(Max=1.000000))
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
       StartSizeRange=(X=(Min=150.000000,Max=150.000000),Y=(Min=150.000000,Max=150.000000),Z=(Min=150.000000,Max=150.000000))
       Sounds(0)=(Sound=Sound'W_MORTAR.IMPACT',Radius=(Min=8000.000000,Max=8000.000000),Volume=(Min=255.000000,Max=255.000000),Probability=(Min=1.000000,Max=1.000000))
       SpawningSound=PTSC_LinearLocal
       SpawningSoundProbability=(Min=100.000000,Max=100.000000)
       InitialParticlesPerSecond=1000.000000
       Texture=Texture't_effect.Particle.flash_blob_b'
       LifetimeRange=(Min=0.100000,Max=0.100000)
       AutoDestroy=true
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter13'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter14
       FadeOut=True
       FadeIn=True
       RespawnDeadParticles=False
       SpinParticles=True
       UseSizeScale=True
       UseRegularSizeScale=False
       AutomaticInitialSpawning=False
       UseRandomSubdivision=True
       Acceleration=(Z=-300.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       ColorMultiplierRange=(X=(Min=0.500000,Max=0.500000),Y=(Min=0.450000,Max=0.450000),Z=(Min=0.400000,Max=0.400000))
       FadeOutStartTime=0.390000
       FadeInEndTime=0.390000
       MaxParticles=18
       Name="smoke_column"
       StartLocationOffset=(Z=100.000000)
       StartLocationRange=(X=(Min=-150.000000,Max=150.000000),Y=(Min=-150.000000,Max=150.000000))
       SpinsPerSecondRange=(X=(Min=0.050000,Max=0.100000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.200000)
       StartSizeRange=(X=(Min=250.000000,Max=250.000000),Y=(Min=250.000000,Max=250.000000),Z=(Min=250.000000,Max=250.000000))
       InitialParticlesPerSecond=100.000000
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       SubdivisionEnd=3
       LifetimeRange=(Min=3.000000,Max=3.000000)
       StartVelocityRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Max=3000.000000))
       VelocityLossRange=(X=(Min=0.300000,Max=0.300000),Y=(Min=0.300000,Max=0.300000),Z=(Min=3.000000,Max=3.000000))
       AutoDestroy=true
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter14'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter15
       FadeOut=True
       FadeIn=True
       RespawnDeadParticles=False
       SpinParticles=True
       UseSizeScale=True
       UseRegularSizeScale=False
       AutomaticInitialSpawning=False
       UseRandomSubdivision=True
       Acceleration=(Z=-150.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       ColorMultiplierRange=(X=(Min=0.500000,Max=0.500000),Y=(Min=0.450000,Max=0.450000),Z=(Min=0.400000,Max=0.400000))
       Opacity=0.800000
       FadeOutStartTime=0.840000
       FadeInEndTime=0.840000
       MaxParticles=25
       Name="smoke_ball"
       StartLocationOffset=(Z=800.000000)
       StartLocationRange=(X=(Min=-300.000000,Max=300.000000),Y=(Min=-300.000000,Max=300.000000))
       SpinsPerSecondRange=(X=(Min=0.050000,Max=0.100000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.200000)
       StartSizeRange=(X=(Min=250.000000,Max=300.000000),Y=(Min=250.000000,Max=300.000000),Z=(Min=250.000000,Max=300.000000))
       InitialParticlesPerSecond=100.000000
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       SubdivisionEnd=3
       LifetimeRange=(Min=3.000000,Max=4.500000)
       StartVelocityRange=(X=(Min=-300.000000,Max=300.000000),Y=(Min=-300.000000,Max=300.000000),Z=(Min=450.000000,Max=450.000000))
       VelocityLossRange=(X=(Min=0.400000,Max=0.400000),Y=(Min=0.400000,Max=0.400000),Z=(Min=1.000000,Max=1.000000))
       AutoDestroy=true
   End Object
   Emitters(2)=SpriteEmitter'SpriteEmitter15'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter16
       FadeOut=True
       RespawnDeadParticles=False
       SpinParticles=True
       UseSizeScale=True
       UseRegularSizeScale=False
       AutomaticInitialSpawning=False
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.016000
       MaxParticles=15
       Name="SpriteEmitter16"
       StartLocationRange=(X=(Min=-70.000000,Max=70.000000),Y=(Min=-70.000000,Max=70.000000))
       StartSpinRange=(X=(Min=0.450000,Max=0.550000))
       SizeScale(0)=(RelativeSize=0.500000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=9.000000)
       StartSizeRange=(X=(Min=80.000000,Max=80.000000),Y=(Min=80.000000,Max=80.000000),Z=(Min=80.000000,Max=80.000000))
       InitialParticlesPerSecond=1000.000000
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.dirt_blast'
       LifetimeRange=(Min=0.200000,Max=0.400000)
       InitialDelayRange=(Min=0.050000,Max=0.050000)
       StartVelocityRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Min=600.000000,Max=4500.000000))
       VelocityLossRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=1.000000,Max=1.000000))
       AutoDestroy=true
   End Object
   Emitters(3)=SpriteEmitter'SpriteEmitter16'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter17
       RespawnDeadParticles=False
       SpinParticles=True
       AutomaticInitialSpawning=False
       Acceleration=(Z=-4000.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       MaxParticles=6
       Name="SpriteEmitter17"
       SpinsPerSecondRange=(X=(Min=0.100000,Max=0.100000))
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=250.000000,Max=250.000000),Y=(Min=250.000000,Max=250.000000),Z=(Min=250.000000,Max=250.000000))
       InitialParticlesPerSecond=300.000000
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.dirt_throw'
       LifetimeRange=(Min=1.500000,Max=1.500000)
       InitialDelayRange=(Min=0.200000,Max=0.200000)
       StartVelocityRange=(X=(Min=-200.000000,Max=200.000000),Y=(Min=-200.000000,Max=200.000000),Z=(Min=1000.000000,Max=2000.000000))
       AutoDestroy=true
   End Object
   Emitters(4)=SpriteEmitter'SpriteEmitter17'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter18
       RespawnDeadParticles=False
       SpinParticles=True
       AutomaticInitialSpawning=False
       UseRandomSubdivision=True
       Acceleration=(Z=-3000.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       MaxParticles=3
       Name="SpriteEmitter18"
       SpinsPerSecondRange=(X=(Min=0.100000,Max=0.100000))
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Max=200.000000),Y=(Max=200.000000),Z=(Max=200.000000))
       InitialParticlesPerSecond=300.000000
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.dirt_bits'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       LifetimeRange=(Min=1.000000,Max=1.000000)
       InitialDelayRange=(Min=0.100000,Max=0.100000)
       StartVelocityRange=(X=(Min=-200.000000,Max=200.000000),Y=(Min=-200.000000,Max=200.000000),Z=(Min=800.000000,Max=1500.000000))
       AutoDestroy=true
   End Object
   Emitters(5)=SpriteEmitter'SpriteEmitter18'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter19
       RespawnDeadParticles=False
       SpinParticles=True
       AutomaticInitialSpawning=False
       UseRandomSubdivision=True
       Acceleration=(Z=-4000.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       MaxParticles=35
       Name="SpriteEmitter19"
       StartLocationRange=(X=(Min=-300.000000,Max=300.000000),Y=(Min=-300.000000,Max=300.000000),Z=(Max=800.000000))
       SpinsPerSecondRange=(X=(Min=0.100000,Max=0.100000))
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=10.000000,Max=80.000000),Y=(Min=10.000000,Max=80.000000),Z=(Min=10.000000,Max=80.000000))
       InitialParticlesPerSecond=300.000000
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.dirt_bits'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       InitialDelayRange=(Min=0.100000,Max=0.100000)
       StartVelocityRange=(X=(Min=-800.000000,Max=800.000000),Y=(Min=-800.000000,Max=800.000000),Z=(Min=1500.000000,Max=5000.000000))
       AutoDestroy=true
   End Object
   Emitters(6)=SpriteEmitter'SpriteEmitter19'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter20
       FadeOut=True
       FadeIn=True
       RespawnDeadParticles=False
       SpinParticles=True
       AutomaticInitialSpawning=False
       Acceleration=(Z=-300.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=1.110000
       FadeInEndTime=1.110000
       MaxParticles=3
       Name="SpriteEmitter20"
       StartLocationRange=(X=(Min=-400.000000,Max=400.000000),Y=(Min=-400.000000,Max=400.000000),Z=(Min=300.000000,Max=900.000000))
       StartSizeRange=(X=(Min=580.000000,Max=580.000000),Y=(Min=580.000000,Max=580.000000),Z=(Min=580.000000,Max=580.000000))
       InitialParticlesPerSecond=300.000000
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.dirt_rain'
       LifetimeRange=(Min=2.000000,Max=3.000000)
       InitialDelayRange=(Min=1.000000,Max=1.000000)
       StartVelocityRange=(X=(Min=-60.000000,Max=60.000000),Y=(Min=-60.000000,Max=60.000000),Z=(Min=-100.000000,Max=150.000000))
       AutoDestroy=true
   End Object
   Emitters(7)=SpriteEmitter'SpriteEmitter20'

    bLightChanged=True

	bDeleteSimple=true
	AutoDestroy=true
	bNoDelete=false
	bStatic=false
}
