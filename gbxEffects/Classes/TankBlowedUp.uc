class TankBlowedUp extends Emitter;

var int	FireIndexStartSizeRange;
var int FireIndexOpacity;
var int	SmokeIndexOpacity;


defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter1
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.030000
       FadeOut=True
       MaxParticles=60
       Name="fire"
       SphereRadiusRange=(Max=100.000000)
       RevolutionCenterOffsetRange=(Y=(Min=100.000000,Max=100.000000))
       RevolutionsPerSecondRange=(X=(Min=0.100000,Max=0.100000))
       SpinParticles=True
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       UseSizeScale=True
       StartSizeRange=(X=(Min=50.000000,Max=200.000000),Y=(Min=50.000000,Max=200.000000),Z=(Min=50.000000,Max=200.000000))
       UniformSize=True
       InitialParticlesPerSecond=30.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.fire_ground_a'
       TextureUSubdivisions=4
       TextureVSubdivisions=8
       BlendBetweenSubdivisions=True
       SubdivisionEnd=31
       LifetimeRange=(Min=1.000000,Max=2.000000)
       InitialDelayRange=(Min=0.500000,Max=0.500000)
       ResetOnTrigger=True
       SpawnOnTriggerPPS=120.000000
       StartVelocityRange=(Z=(Max=50.000000))
       AutoDestroy=true
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter1'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter3
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       MaxParticles=1
       RespawnDeadParticles=False
       Name="flash"
       SpinParticles=True
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=500.000000,Max=900.000000),Y=(Min=500.000000,Max=900.000000),Z=(Min=500.000000,Max=900.000000))
       Sounds(0)=(Sound=Sound'EXPLOSIONS.TANKEXPLODE',Radius=(Min=8000.000000,Max=8000.000000),Volume=(Min=255.000000,Max=255.000000),Probability=(Min=1.000000,Max=1.000000))
       SpawningSound=PTSC_LinearLocal
       SpawningSoundProbability=(Min=100.000000,Max=100.000000)
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.flash_blob_b'
       LifetimeRange=(Min=0.100000,Max=0.100000)
       ResetOnTrigger=True
	   SpawnDelayedBySpeedOfSound=true	// GEARBOX: PSV 4/12/2004 added
       AutoDestroy=true
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter3'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter5
       Acceleration=(Z=300.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.600000
       FadeOut=True
       FadeInEndTime=0.240000
       FadeIn=True
       MaxParticles=15
       RespawnDeadParticles=False
       Name="smoke_ball_a"
       SpinParticles=True
       SpinsPerSecondRange=(X=(Max=0.100000))
       StartSpinRange=(X=(Min=0.400000,Max=0.400000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=0.500000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.500000)
       StartSizeRange=(X=(Min=300.000000,Max=300.000000),Y=(Min=300.000000,Max=300.000000),Z=(Min=300.000000,Max=300.000000))
       InitialParticlesPerSecond=100.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_dawn_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       ResetOnTrigger=True
       StartVelocityRange=(X=(Min=-300.000000,Max=300.000000),Y=(Min=-300.000000,Max=300.000000),Z=(Max=2000.000000))
       VelocityLossRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=3.000000,Max=3.000000))
       AutoDestroy=true
   End Object
   Emitters(2)=SpriteEmitter'SpriteEmitter5'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter6
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       MaxParticles=5
       RespawnDeadParticles=False
       Name="fire_ball"
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=300.000000)
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.000000)
       StartSizeRange=(X=(Min=300.000000,Max=300.000000),Y=(Min=300.000000,Max=300.000000),Z=(Min=300.000000,Max=300.000000))
       InitialParticlesPerSecond=500.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.flash_blob_b'
       LifetimeRange=(Min=0.200000,Max=0.200000)
       ResetOnTrigger=True
       StartVelocityRange=(X=(Min=-400.000000,Max=400.000000),Y=(Min=-400.000000,Max=400.000000),Z=(Min=-400.000000,Max=400.000000))
       AutoDestroy=true
   End Object
   Emitters(3)=SpriteEmitter'SpriteEmitter6'

   Begin Object Class=MeshEmitter Name=MeshEmitter0
       StaticMesh=StaticMesh's_gib.tank_parts.tankscrap_medium_de'
       Acceleration=(Z=-2000.000000)
       UseCollision=True
       DampingFactorRange=(X=(Min=0.400000,Max=0.400000),Y=(Min=0.400000,Max=0.400000),Z=(Min=0.400000,Max=0.400000))
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       MaxParticles=7
       RespawnDeadParticles=False
       Name="tank_chunks"
       StartLocationRange=(X=(Min=-200.000000,Max=200.000000),Y=(Min=-200.000000,Max=200.000000),Z=(Min=-200.000000,Max=200.000000))
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=-1.000000,Max=1.000000),Y=(Min=-1.000000,Max=1.000000),Z=(Min=-1.000000,Max=1.000000))
       StartSpinRange=(X=(Max=1.000000),Y=(Max=1.000000),Z=(Max=1.000000))
       DampRotation=True
       RotationDampingFactorRange=(X=(Min=0.500000,Max=0.500000),Y=(Min=0.500000,Max=0.500000),Z=(Min=0.500000,Max=0.500000))
       StartSizeRange=(X=(Min=2.000000,Max=6.000000),Y=(Min=2.000000,Max=6.000000),Z=(Min=2.000000,Max=6.000000))
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       LifetimeRange=(Min=6.000000,Max=6.000000)
       ResetOnTrigger=True
       StartVelocityRange=(X=(Min=-1500.000000,Max=1500.000000),Y=(Min=-1500.000000,Max=1500.000000),Z=(Min=500.000000,Max=1500.000000))
       AutoDestroy=true
   End Object
   Emitters(4)=MeshEmitter'MeshEmitter0'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter7
       Acceleration=(Z=300.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.840000
       FadeOutStartTime=3.600000
       FadeOut=True
       FadeInEndTime=1.200000
       FadeIn=True
       MaxParticles=20
       Name="smoke_plume"
       StartLocationRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000))
       SpinParticles=True
       SpinsPerSecondRange=(X=(Max=0.050000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=0.500000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.300000)
       StartSizeRange=(X=(Min=300.000000,Max=300.000000),Y=(Min=300.000000,Max=300.000000),Z=(Min=300.000000,Max=300.000000))
       InitialParticlesPerSecond=1.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_dawn_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=5.000000,Max=8.000000)
       ResetOnTrigger=True
       StartVelocityRange=(X=(Min=-20.000000,Max=20.000000),Y=(Min=-20.000000,Max=20.000000),Z=(Min=50.000000,Max=600.000000))
       VelocityLossRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=3.000000,Max=3.000000))
       AutoDestroy=true
   End Object
   Emitters(5)=SpriteEmitter'SpriteEmitter7'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter8
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.470000
       FadeOutStartTime=0.250000
       FadeOut=True
       FadeInEndTime=0.250000
       FadeIn=True
       MaxParticles=20
       Name="fire_flicker"
       StartLocationRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Max=300.000000))
       SpinParticles=True
       StartSpinRange=(X=(Min=0.500000,Max=0.500000))
       StartSizeRange=(X=(Min=150.000000,Max=200.000000),Y=(Min=150.000000,Max=200.000000),Z=(Min=150.000000,Max=200.000000))
       InitialParticlesPerSecond=10.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.smoke_underlit'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=0.500000,Max=0.500000)
       InitialDelayRange=(Min=0.500000,Max=0.500000)
       ResetOnTrigger=True
       StartVelocityRange=(Z=(Min=50.000000,Max=100.000000))
       AutoDestroy=true
   End Object
   Emitters(6)=SpriteEmitter'SpriteEmitter8'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter0
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.630000
       FadeOutStartTime=0.160000
       FadeOut=True
       FadeInEndTime=0.080000
       FadeIn=True
       MaxParticles=600
       RespawnDeadParticles=False
       Name="smoke_trails"
       AddLocationFromOtherEmitter=4
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=40.000000)
       RevolutionCenterOffsetRange=(Y=(Min=100.000000,Max=100.000000))
       RevolutionsPerSecondRange=(X=(Min=0.100000,Max=0.100000))
       SpinParticles=True
       StartSpinRange=(X=(Min=0.300000,Max=0.700000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
       StartSizeRange=(X=(Min=70.000000,Max=70.000000),Y=(Min=200.000000,Max=200.000000),Z=(Min=50.000000,Max=80.000000))
       UniformSize=True
       InitialParticlesPerSecond=300.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_dawn_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=1.000000,Max=3.000000)
       ResetOnTrigger=True
       SpawnOnTriggerPPS=120.000000
       StartVelocityRange=(Z=(Max=100.000000))
       AddVelocityMultiplierRange=(X=(Min=0.200000,Max=0.200000),Y=(Min=0.200000,Max=0.200000),Z=(Min=0.200000,Max=0.200000))
       AutoDestroy=true
   End Object
   Emitters(7)=SpriteEmitter'SpriteEmitter0'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter4
       UseDirectionAs=PTDU_Up
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.030000
       FadeOut=True
       MaxParticles=200
       RespawnDeadParticles=False
       Name="flame_streaks"
       AddLocationFromOtherEmitter=4
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=40.000000)
       RevolutionCenterOffsetRange=(Y=(Min=100.000000,Max=100.000000))
       RevolutionsPerSecondRange=(X=(Min=0.100000,Max=0.100000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=0.500000)
       StartSizeRange=(X=(Min=40.000000,Max=40.000000),Y=(Min=200.000000,Max=200.000000),Z=(Min=50.000000,Max=80.000000))
       InitialParticlesPerSecond=600.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.Particle.fire_ground_a'
       TextureUSubdivisions=4
       TextureVSubdivisions=8
       BlendBetweenSubdivisions=True
       SubdivisionEnd=31
       LifetimeRange=(Min=0.500000,Max=0.500000)
       ResetOnTrigger=True
       SpawnOnTriggerPPS=120.000000
       AddVelocityFromOtherEmitter=4
       AddVelocityMultiplierRange=(X=(Min=0.200000,Max=0.200000),Y=(Min=0.200000,Max=0.200000),Z=(Min=0.200000,Max=0.200000))
       AutoDestroy=true
   End Object
   Emitters(8)=SpriteEmitter'SpriteEmitter4'

    bUnlit=True

	bDeleteSimple=true
	AutoDestroy=true
	bNoDelete=false
	bStatic=false
	bBlockActors=false
	bBlockPlayers=false

	FireIndexStartSizeRange=0
	FireIndexOpacity=6
	SmokeIndexOpacity=5
}

