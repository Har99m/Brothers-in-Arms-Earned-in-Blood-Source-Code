//=============================================================================
// Author: Stephen Palmer, Jeramy Cooke, Gearbox Software.
//=============================================================================
class GrenadeExplosionGrass extends gbxGrenadeExplosion
	poolable( 0, 5 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx



defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter304
       Acceleration=(Z=-500.000000)
       UseColorScale=True
       ColorScale(0)=(Color=(B=111,G=130,R=162,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=60,G=69,R=79,A=200))
       Opacity=0.650000
       FadeOutStartTime=1.000000
       FadeOut=True
       MaxParticles=12
       RespawnDeadParticles=False
       AutoResetTimeRange=(Min=1.000000,Max=1.000000)
       StartLocationOffset=(Z=150.000000)
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=100.000000)
       StartMassRange=(Min=10.000000,Max=100.000000)
       SpinParticles=True
       RotationOffset=(Yaw=13107)
       SpinsPerSecondRange=(X=(Min=-0.090000,Max=0.090000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       RotationNormal=(X=3.000000,Z=1.000000)
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=4.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=10.000000)
       StartSizeRange=(X=(Min=35.000000,Max=45.000000))
       UniformSize=True
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       SubdivisionEnd=3
       UseRandomSubdivision=True
       LifetimeRange=(Min=3.000000,Max=7.000000)
       InitialDelayRange=(Min=0.050000,Max=0.050000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
       StartVelocityRange=(X=(Min=-800.000000,Max=800.000000),Y=(Min=-800.000000,Max=800.000000),Z=(Min=1.000000,Max=1700.000000))
       VelocityLossRange=(X=(Min=4.000000,Max=5.000000),Y=(Min=4.000000,Max=5.000000),Z=(Min=4.000000,Max=5.000000))
	   AutoDestroy=True
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter304'

   Begin Object Class=BeamEmitter Name=BeamEmitter29
       UseColorScale=True
       ColorScale(0)=(Color=(B=255,G=255,R=255))
       ColorScale(1)=(RelativeTime=0.014286,Color=(B=168,G=251,R=255,A=255))
       ColorScale(2)=(RelativeTime=0.025000,Color=(B=12,G=124,R=250,A=255))
       ColorScale(3)=(RelativeTime=0.025000,Color=(B=157,G=169,R=179,A=255))
       ColorScale(4)=(RelativeTime=1.000000,Color=(B=100,G=113,R=123))
       MaxParticles=15
       RespawnDeadParticles=False
       AutoResetTimeRange=(Min=1.000000,Max=1.000000)
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=100.000000)
       UseRotationFrom=PTRS_Normal
       RotationNormal=(X=2.000000,Z=1.000000)
       UseRegularSizeScale=False
       StartSizeRange=(X=(Min=80.000000,Max=120.000000),Y=(Min=80.000000,Max=200.000000),Z=(Min=40.000000,Max=40.000000))
       InitialParticlesPerSecond=300.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.smoke_plume'
       UseRandomSubdivision=True
       LifetimeRange=(Min=0.200000,Max=0.400000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=70.000000,Max=70.000000)
       StartVelocityRange=(X=(Min=-800.000000,Max=800.000000),Y=(Min=-800.000000,Max=800.000000),Z=(Min=80.000000,Max=1200.000000))
	   AutoDestroy=True
   End Object
   Emitters(1)=BeamEmitter'BeamEmitter29'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter305
       Acceleration=(Z=-1500.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=1.476000
       FadeOut=True
       MaxParticles=20
       RespawnDeadParticles=False
       AutoResetTimeRange=(Min=1.000000,Max=1.000000)
       StartLocationOffset=(Z=100.000000)
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=60.000000)
       StartMassRange=(Min=10.000000,Max=100.000000)
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=0.050000,Max=0.150000))
       StartSpinRange=(X=(Max=360.000000))
       RotationNormal=(X=1.500000,Z=1.000000)
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
       StartSizeRange=(X=(Min=150.000000,Max=150.000000),Y=(Min=150.000000,Max=150.000000),Z=(Min=150.000000,Max=150.000000))
       UniformSize=True
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.dirt_throw'
       LifetimeRange=(Min=1.800000,Max=1.800000)
       InitialDelayRange=(Min=0.100000,Max=0.100000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
       StartVelocityRange=(X=(Min=-600.000000,Max=600.000000),Y=(Min=-600.000000,Max=600.000000),Z=(Min=300.000000,Max=1000.000000))
       StartVelocityRadialRange=(Max=1000.000000)
       VelocityLossRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=1.000000,Max=1.000000))
	   AutoDestroy=True
   End Object
   Emitters(2)=SpriteEmitter'SpriteEmitter305'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter306
       Acceleration=(Z=-2000.000000)
       DampingFactorRange=(X=(Min=0.800000,Max=0.800000),Y=(Min=0.800000,Max=0.800000),Z=(Min=0.200000,Max=0.200000))
       UseMaxCollisions=True
       MaxCollisions=(Min=2.000000,Max=3.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=5.040000
       FadeOut=True
       MaxParticles=28
       RespawnDeadParticles=False
       AutoResetTimeRange=(Min=1.000000,Max=1.000000)
       StartLocationRange=(X=(Min=-150.000000,Max=150.000000),Y=(Min=-150.000000,Max=150.000000))
       SphereRadiusRange=(Max=60.000000)
       StartMassRange=(Min=10.000000,Max=100.000000)
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=1.000000,Max=-1.000000))
       StartSpinRange=(X=(Max=360.000000))
       StartSizeRange=(X=(Min=20.000000,Max=40.000000))
       UniformSize=True
       InitialParticlesPerSecond=2000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.dirt_bits'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       SecondsBeforeInactive=0.000000
       MinSquaredVelocity=10.000000
       LifetimeRange=(Min=3.200000,Max=3.200000)
       InitialDelayRange=(Min=0.100000,Max=0.100000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=1000.000000,Max=2000.000000)
       StartVelocityRange=(X=(Min=-900.000000,Max=900.000000),Y=(Min=-900.000000,Max=900.000000),Z=(Min=500.000000,Max=3000.000000))
	   AutoDestroy=True
   End Object
   Emitters(3)=SpriteEmitter'SpriteEmitter306'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter307
       Acceleration=(Z=-400.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       ColorMultiplierRange=(X=(Min=0.900000,Max=0.900000),Y=(Min=0.900000,Max=0.900000),Z=(Min=0.900000,Max=0.900000))
       MaxParticles=20
       RespawnDeadParticles=False
       StartLocationRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000))
       UseRotationFrom=PTRS_Actor
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=0.200000,Max=0.300000))
       StartSpinRange=(X=(Max=1.000000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.700000)
       StartSizeRange=(X=(Min=9.000000,Max=12.000000),Y=(Min=9.000000,Max=12.000000),Z=(Min=9.000000,Max=12.000000))
       UniformSize=True
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.grass_impact'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       SubdivisionEnd=4
       UseRandomSubdivision=True
       LifetimeRange=(Min=6.000000,Max=6.000000)
       StartVelocityRange=(X=(Min=-600.000000,Max=600.000000),Y=(Min=-600.000000,Max=600.000000),Z=(Min=200.000000,Max=1800.000000))
       VelocityLossRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=3.000000,Max=3.000000))
	   AutoDestroy=True
   End Object
   Emitters(4)=SpriteEmitter'SpriteEmitter307'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter308
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.150000
       FadeOut=True
       MaxParticles=5
       RespawnDeadParticles=False
       AutoResetTimeRange=(Min=1.000000,Max=1.000000)
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=100.000000)
       SpinParticles=True
       StartSpinRange=(X=(Max=360.000000),Y=(Max=360.000000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=0.500000)
       SizeScale(1)=(RelativeTime=0.560000,RelativeSize=3.000000)
       SizeScale(2)=(RelativeTime=1.000000,RelativeSize=7.000000)
       StartSizeRange=(X=(Min=40.000000,Max=80.000000))
       UniformSize=True
       InitialParticlesPerSecond=500.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.particle.fire_ball_anim'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       BlendBetweenSubdivisions=True
       LifetimeRange=(Min=0.200000,Max=0.200000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=100.000000,Max=300.000000)
       StartVelocityRange=(X=(Min=-1000.000000,Max=1000.000000),Y=(Min=-1000.000000,Max=1000.000000),Z=(Max=1000.000000))
       VelocityLossRange=(X=(Min=5.000000,Max=10.000000),Y=(Min=5.000000,Max=10.000000),Z=(Min=5.000000,Max=10.000000))
	   AutoDestroy=True
   End Object
   Emitters(5)=SpriteEmitter'SpriteEmitter308'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter309
       UseDirectionAs=PTDU_Up
       UseColorScale=True
       ColorScale(0)=(Color=(B=122,G=122,R=122))
       ColorScale(1)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(2)=(RelativeTime=1.000000,Color=(B=133,G=133,R=133))
       FadeOutStartTime=1.000000
       MaxParticles=1
       RespawnDeadParticles=False
       StartLocationOffset=(Z=50.000000)
       StartSizeRange=(X=(Max=800.000000))
       UniformSize=True
       Sounds(0)=(Sound=Sound'W_GRENADE.EXPLODE',Radius=(Min=8000.000000,Max=8000.000000),Volume=(Min=255.000000,Max=255.000000),Probability=(Min=1.000000,Max=1.000000))
       SpawningSound=PTSC_LinearLocal
       SpawningSoundProbability=(Min=100.000000,Max=100.000000)
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_Brighten
       Texture=Texture't_effect.particle.flash_blob_b'
       LifetimeRange=(Min=0.080000,Max=0.100000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
       StartVelocityRange=(Z=(Min=1.000000,Max=1.000000))
	   AutoDestroy=True
	   SpawnDelayedBySpeedOfSound=true	// GEARBOX: PSV 4/12/2004 added
   End Object
   Emitters(6)=SpriteEmitter'SpriteEmitter309'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter310
       Acceleration=(Z=-400.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.670000
       FadeOutStartTime=0.180000
       FadeOut=True
       FadeInEndTime=0.110000
       FadeIn=True
       MaxParticles=60
       RespawnDeadParticles=False
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=300.000000)
       UseSizeScale=True
       StartSizeRange=(X=(Min=2.000000,Max=8.000000),Y=(Min=2.000000,Max=8.000000),Z=(Min=2.000000,Max=8.000000))
       UniformSize=True
       InitialParticlesPerSecond=500.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.particle.flash_blob_b'
       LifetimeRange=(Min=0.100000,Max=1.000000)
       StartVelocityRange=(X=(Min=-200.000000,Max=200.000000),Y=(Min=-200.000000,Max=200.000000),Z=(Max=200.000000))
	   AutoDestroy=True
   End Object
   Emitters(7)=SpriteEmitter'SpriteEmitter310'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter311
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.020000
       FadeOutStartTime=0.200000
       FadeOut=True
       FadeInEndTime=0.005000
       FadeIn=True
       MaxParticles=1
       RespawnDeadParticles=False
       AlphaTest=False
       ZTest=True
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=30.000000)
       StartSizeRange=(X=(Min=50.000000,Max=50.000000),Y=(Min=50.000000,Max=50.000000),Z=(Min=50.000000,Max=50.000000))
       UniformSize=True
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_Brighten
       Texture=Texture't_effect.particle.shockwave'
       LifetimeRange=(Min=0.200000,Max=0.200000)
	   AutoDestroy=True
	End Object

	Emitters(8)=SpriteEmitter'SpriteEmitter311'

	bDeleteSimple=true
	AutoDestroy=true
	bNoDelete=false
	bStatic=false
}
