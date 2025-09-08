//=============================================================================
// Author: Gearbox Software.
//=============================================================================
#exec OBJ LOAD FILE=..\texture\t_effect.utx

class ImpactEmitterFlesh extends gbxImpactEmitter;

defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter97
       RespawnDeadParticles=False
       SpinParticles=True
       AutomaticInitialSpawning=False
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.690000
       MaxParticles=1
       Name="blood_flash"
       StartLocationOffset=(X=-10.000000)
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=30.000000,Max=35.000000),Y=(Min=30.000000,Max=35.000000),Z=(Min=30.000000,Max=35.000000))
       InitialParticlesPerSecond=1000.000000
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.flak_flash'
       LifetimeRange=(Min=0.100000,Max=0.100000)
       AutoDestroy=true
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter97'
   Begin Object Class=BeamEmitter Name=BeamEmitter93
       BeamDistanceRange=(Min=4.000000,Max=40.000000)
       RotatingSheets=1
       RespawnDeadParticles=False
       AutomaticInitialSpawning=False
       UseRandomSubdivision=True
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.590000
       MaxParticles=15
       Name="blood_spikes"
       StartLocationOffset=(X=-20.000000)
       UseRotationFrom=PTRS_Actor
       StartSizeRange=(X=(Min=5.000000,Max=15.000000),Y=(Min=5.000000,Max=15.000000),Z=(Min=5.000000,Max=15.000000))
       InitialParticlesPerSecond=200.000000
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.blood_spurt'
       TextureUSubdivisions=4
       TextureVSubdivisions=4
       LifetimeRange=(Min=0.100000,Max=0.100000)
       StartVelocityRange=(X=(Min=100.000000,Max=600.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Min=-100.000000,Max=100.000000))
       AutoDestroy=true
   End Object
   Emitters(1)=BeamEmitter'BeamEmitter93'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter98
       FadeOut=True
       RespawnDeadParticles=False
       SpinParticles=True
       UseSizeScale=True
       UseRegularSizeScale=False
       AutomaticInitialSpawning=False
       UseRandomSubdivision=True
       Acceleration=(Z=-200.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.003000
       MaxParticles=5
       Name="blood_puff"
       StartLocationOffset=(X=-10.000000)
       StartLocationRange=(Y=(Min=-3.000000,Max=3.000000),Z=(Min=-3.000000,Max=3.000000))
       SpinsPerSecondRange=(X=(Min=0.100000,Max=0.100000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       SizeScale(0)=(RelativeSize=0.800000)
       SizeScale(1)=(RelativeTime=0.560000,RelativeSize=1.300000)
       StartSizeRange=(X=(Min=10.000000,Max=30.000000),Y=(Min=10.000000,Max=30.000000),Z=(Min=10.000000,Max=30.000000))
       InitialParticlesPerSecond=80.000000
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.blood_puff'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       LifetimeRange=(Min=0.300000,Max=0.300000)
       StartVelocityRange=(X=(Min=200.000000,Max=300.000000),Y=(Min=-70.000000,Max=70.000000),Z=(Min=-70.000000,Max=70.000000))
       VelocityLossRange=(X=(Min=5.000000,Max=10.000000))
       AutoDestroy=true
       LODDistance=2500.0
   End Object
   Emitters(2)=SpriteEmitter'SpriteEmitter98'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter99
       RespawnDeadParticles=False
       AutomaticInitialSpawning=False
       UseRandomSubdivision=True
       Acceleration=(Z=-800.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Name="blood_bits"
       StartLocationOffset=(X=-10.000000)
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=5.000000)
       StartSizeRange=(X=(Min=2.000000,Max=4.000000),Y=(Min=2.000000,Max=4.000000),Z=(Min=2.000000,Max=4.000000))
       InitialParticlesPerSecond=100.000000
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.blood_bits'
       TextureUSubdivisions=4
       TextureVSubdivisions=4
       LifetimeRange=(Min=1.000000,Max=1.000000)
       StartVelocityRange=(X=(Min=100.000000,Max=180.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Min=10.000000,Max=280.000000))
       VelocityLossRange=(X=(Min=2.000000,Max=2.000000))
       AutoDestroy=true
       LODDistance=1500.0
   End Object
   Emitters(3)=SpriteEmitter'SpriteEmitter99'

   bDirectional=True
   DrawScale=0.100000

   bDeleteSimple=true
   AutoDestroy=True
   bNoDelete=false
}
