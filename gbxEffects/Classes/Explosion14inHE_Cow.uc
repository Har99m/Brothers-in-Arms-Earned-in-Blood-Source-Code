//=============================================================================
// Explosion class (add more detail here).
//
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class Explosion14inHE_Cow extends DelayedExplosion;

#exec OBJ LOAD FILE=..\texture\t_effect.utx
#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx
#exec OBJ LOAD FILE=..\staticmesh\s_gib.usx



//---------------------------------------------------------
// Variables
//---------------------------------------------------------

// NOTE TO SELF: Make AutoDestroy=False WHEN YOU CAN

//---------------------------------------------------------
// GetInitialDelay
//---------------------------------------------------------
function float GetInitialDelay()
{
	return 1.8;
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter250
       UseDirectionAs=PTDU_Up
       UseColorScale=True
       ColorScale(0)=(Color=(B=122,G=122,R=122))
       ColorScale(1)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(2)=(RelativeTime=1.000000,Color=(B=133,G=133,R=133))
       FadeOutStartTime=1.000000
       MaxParticles=1
       RespawnDeadParticles=False
       AutoDestroy=True
       StartLocationOffset=(Z=20.000000)
       StartSizeRange=(X=(Min=6000.000000,Max=6000.000000))
       UniformSize=True
       Sounds(0)=(Sound=Sound'EXPLOSIONS.ARTILLERY_IMPACT',Radius=(Min=50000.000000,Max=50000.000000),Volume=(Min=255.000000,Max=255.000000),Probability=(Min=1.000000,Max=1.000000))
       SpawningSound=PTSC_LinearLocal
       SpawningSoundProbability=(Min=100.000000,Max=100.000000)
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_Brighten
       Texture=Texture't_effect.particle.flash_blob_b'
       LifetimeRange=(Min=0.150000,Max=0.150000)
       InitialDelayRange=(Min=3.000000,Max=3.000000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
       StartVelocityRange=(Z=(Min=1.000000,Max=1.000000))
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter250'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter251
       Acceleration=(Z=-2000.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=1.000000
       FadeOut=True
       MaxParticles=20
       RespawnDeadParticles=False
       AutoDestroy=True
       AutoResetTimeRange=(Min=1.000000,Max=1.000000)
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=60.000000)
       StartMassRange=(Min=10.000000,Max=100.000000)
       UseRotationFrom=PTRS_Normal
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=0.050000,Max=0.150000))
       StartSpinRange=(X=(Max=360.000000))
       RotationNormal=(X=1.500000,Z=1.000000)
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=3.500000)
       StartSizeRange=(X=(Min=200.000000,Max=200.000000),Y=(Min=200.000000,Max=200.000000),Z=(Min=200.000000,Max=200.000000))
       UniformSize=True
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.dirt_throw'
       LifetimeRange=(Min=2.500000,Max=2.500000)
       InitialDelayRange=(Min=3.000000,Max=3.000000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
       StartVelocityRange=(X=(Min=-500.000000,Max=500.000000),Y=(Min=-500.000000,Max=500.000000),Z=(Min=1000.000000,Max=2500.000000))
       StartVelocityRadialRange=(Max=1000.000000)
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter251'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter252
       Acceleration=(Z=-50.000000)
       UseColorScale=True
       ColorScale(0)=(Color=(B=221,G=224,R=230,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=194,G=200,R=205,A=200))
       Opacity=0.880000
       FadeOutStartTime=1.000000
       FadeOut=True
       MaxParticles=8
       RespawnDeadParticles=False
       AutoDestroy=True
       AutoResetTimeRange=(Min=1.000000,Max=1.000000)
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=60.000000)
       StartMassRange=(Min=10.000000,Max=100.000000)
       UseRotationFrom=PTRS_Normal
       SpinParticles=True
       RotationOffset=(Yaw=13107)
       SpinsPerSecondRange=(X=(Min=-0.030000,Max=0.030000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       RotationNormal=(X=3.000000,Z=1.000000)
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=6.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=10.000000)
       StartSizeRange=(X=(Max=180.000000))
       UniformSize=True
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.smoke_dawn_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=5.000000,Max=8.000000)
       InitialDelayRange=(Min=3.000000,Max=3.000000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
       StartVelocityRange=(X=(Min=-850.000000,Max=850.000000),Y=(Min=-850.000000,Max=850.000000),Z=(Min=400.000000,Max=6000.000000))
       VelocityLossRange=(X=(Min=1.000000,Max=2.000000),Y=(Min=1.000000,Max=2.000000),Z=(Min=2.000000,Max=3.000000))
   End Object
   Emitters(2)=SpriteEmitter'SpriteEmitter252'
   Begin Object Class=BeamEmitter Name=BeamEmitter22
       UseColorScale=True
       ColorScale(0)=(Color=(B=255,G=255,R=255))
       ColorScale(1)=(RelativeTime=0.014286,Color=(B=168,G=251,R=255,A=255))
       ColorScale(2)=(RelativeTime=0.025000,Color=(B=12,G=124,R=250,A=255))
       ColorScale(3)=(RelativeTime=0.025000,Color=(B=157,G=169,R=179,A=255))
       ColorScale(4)=(RelativeTime=1.000000,Color=(B=100,G=113,R=123))
       MaxParticles=5
       RespawnDeadParticles=False
       AutoDestroy=True
       AutoResetTimeRange=(Min=1.000000,Max=1.000000)
       UseRotationFrom=PTRS_Normal
       RotationNormal=(X=2.000000,Z=1.000000)
       UseRegularSizeScale=False
       StartSizeRange=(X=(Min=200.000000,Max=300.000000),Y=(Min=200.000000,Max=500.000000))
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.smoke_plume'
       UseRandomSubdivision=True
       LifetimeRange=(Min=0.400000,Max=0.600000)
       InitialDelayRange=(Min=3.000000,Max=3.200000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=70.000000,Max=70.000000)
       StartVelocityRange=(X=(Min=-2000.000000,Max=2000.000000),Y=(Min=-2000.000000,Max=2000.000000),Z=(Min=200.000000,Max=4000.000000))
   End Object
   Emitters(3)=BeamEmitter'BeamEmitter22'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter253
       UseDirectionAs=PTDU_Scale
       UseColorScale=True
       ColorScale(0)=(Color=(B=207,G=221,R=231,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=192,G=192,R=192,A=255))
       FadeOutStartTime=0.250000
       FadeOut=True
       FadeInEndTime=0.250000
       FadeIn=True
       MaxParticles=15
       RespawnDeadParticles=False
       AutoDestroy=True
       StartLocationRange=(X=(Min=-30.000000,Max=30.000000),Y=(Min=-30.000000,Max=30.000000))
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=0.050000,Max=-0.050000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=4.000000)
       StartSizeRange=(X=(Min=300.000000,Max=300.000000),Y=(Min=80.000000,Max=80.000000))
       InitialParticlesPerSecond=2000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.smoke_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=0.300000,Max=0.800000)
       InitialDelayRange=(Min=3.000000,Max=3.000000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=2000.000000,Max=2000.000000)
       StartVelocityRange=(X=(Min=-6000.000000,Max=6000.000000),Y=(Min=-6000.000000,Max=6000.000000),Z=(Min=700.000000,Max=700.000000))
       VelocityLossRange=(X=(Min=0.100000,Max=0.250000),Y=(Min=0.100000,Max=0.250000),Z=(Min=5.000000,Max=5.000000))
   End Object
   Emitters(4)=SpriteEmitter'SpriteEmitter253'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter254
       Acceleration=(Z=-2000.000000)
       DampingFactorRange=(X=(Min=0.800000,Max=0.800000),Y=(Min=0.800000,Max=0.800000),Z=(Min=0.200000,Max=0.200000))
       UseMaxCollisions=True
       MaxCollisions=(Min=2.000000,Max=3.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=5.040000
       FadeOut=True
       MaxParticles=50
       RespawnDeadParticles=False
       AutoDestroy=True
       AutoResetTimeRange=(Min=1.000000,Max=1.000000)
       StartLocationRange=(X=(Min=-150.000000,Max=150.000000),Y=(Min=-150.000000,Max=150.000000))
       SphereRadiusRange=(Max=60.000000)
       StartMassRange=(Min=10.000000,Max=100.000000)
       ZWrite=True
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=1.000000,Max=-1.000000))
       StartSpinRange=(X=(Max=360.000000))
       StartSizeRange=(X=(Min=70.000000,Max=90.000000))
       UniformSize=True
       InitialParticlesPerSecond=2000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.dirt_bits'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       SubdivisionEnd=3
       UseRandomSubdivision=True
       SecondsBeforeInactive=0.000000
       MinSquaredVelocity=10.000000
       LifetimeRange=(Min=3.000000,Max=3.000000)
       InitialDelayRange=(Min=3.000000,Max=3.000000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=1000.000000,Max=2000.000000)
       StartVelocityRange=(X=(Min=-900.000000,Max=900.000000),Y=(Min=-900.000000,Max=900.000000),Z=(Min=700.000000,Max=3000.000000))
   End Object
   Emitters(5)=SpriteEmitter'SpriteEmitter254'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter255
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.150000
       FadeOut=True
       RespawnDeadParticles=False
       AutoDestroy=True
       AutoResetTimeRange=(Min=1.000000,Max=1.000000)
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=300.000000)
       SpinParticles=True
       StartSpinRange=(X=(Max=360.000000),Y=(Max=360.000000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=0.500000)
       SizeScale(1)=(RelativeTime=0.560000,RelativeSize=3.000000)
       SizeScale(2)=(RelativeTime=1.000000,RelativeSize=7.000000)
       StartSizeRange=(X=(Min=140.000000,Max=200.000000))
       UniformSize=True
       InitialParticlesPerSecond=500.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.particle.fire_ball_anim'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       BlendBetweenSubdivisions=True
       LifetimeRange=(Min=0.200000,Max=0.400000)
       InitialDelayRange=(Min=3.000000,Max=3.000000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=100.000000,Max=300.000000)
       StartVelocityRange=(X=(Min=-1000.000000,Max=1000.000000),Y=(Min=-1000.000000,Max=1000.000000),Z=(Max=1000.000000))
       VelocityLossRange=(X=(Min=5.000000,Max=10.000000),Y=(Min=5.000000,Max=10.000000),Z=(Min=5.000000,Max=10.000000))
   End Object
   Emitters(6)=SpriteEmitter'SpriteEmitter255'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter256
       UseDirectionAs=PTDU_Normal
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.080000
       FadeOut=True
       FadeInEndTime=0.020000
       FadeIn=True
       MaxParticles=1
       RespawnDeadParticles=False
       AutoDestroy=True
       StartLocationRange=(Z=(Min=8000.000000,Max=8000.000000))
       SpinParticles=True
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=9000.000000,Max=9000.000000),Y=(Min=9000.000000,Max=9000.000000),Z=(Min=9000.000000,Max=9000.000000))
       UniformSize=True
       InitialParticlesPerSecond=100.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.flak_flash'
       LifetimeRange=(Min=1.000000,Max=1.000000)
       InitialDelayRange=(Min=3.000000,Max=3.000000)
       ResetOnTrigger=True
   End Object
   Emitters(7)=SpriteEmitter'SpriteEmitter256'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter257
       UseDirectionAs=PTDU_Up
       Acceleration=(Z=-17000.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.330000
       FadeOutStartTime=4.000000
       FadeInEndTime=0.280000
       FadeIn=True
       MaxParticles=1
       RespawnDeadParticles=False
       AutoDestroy=True
       StartLocationOffset=(X=40000.000000,Z=4000.000000)
       StartSizeRange=(X=(Min=80.000000,Max=80.000000),Y=(Min=2000.000000,Max=2000.000000),Z=(Min=400.000000,Max=400.000000))
       SpawningSound=PTSC_LinearLocal
       SpawningSoundProbability=(Min=100.000000,Max=100.000000)
       InitialParticlesPerSecond=100.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.incoming_shell'
       LifetimeRange=(Min=1.000000,Max=1.000000)
       InitialDelayRange=(Min=2.400000,Max=2.400000)
       ResetOnTrigger=True
       StartVelocityRange=(X=(Min=-59500.000000,Max=-59500.000000))
       MaxAbsVelocity=(X=100000.000000,Y=100000.000000,Z=100000.000000)
   End Object
   Emitters(8)=SpriteEmitter'SpriteEmitter257'
   Begin Object Class=SpriteEmitter Name=SpriteEmitter258
       UseDirectionAs=PTDU_Up
       Acceleration=(Z=-17000.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.330000
       FadeOutStartTime=4.000000
       FadeInEndTime=0.280000
       FadeIn=True
       MaxParticles=1
       RespawnDeadParticles=False
       AutoDestroy=True
       StartLocationOffset=(X=40000.000000,Z=4000.000000)
       StartSizeRange=(X=(Min=80.000000,Max=80.000000),Y=(Min=2000.000000,Max=2000.000000),Z=(Min=400.000000,Max=400.000000))
       Sounds(0)=(Sound=Sound'EXPLOSIONS.ARTILLERY_INCOMING',Radius=(Min=40000.000000,Max=40000.000000),Pitch=(Min=1.000000,Max=1.000000),Volume=(Min=255.000000,Max=255.000000),Probability=(Min=1.000000,Max=1.000000))
       SpawningSound=PTSC_LinearLocal
       SpawningSoundProbability=(Min=100.000000,Max=100.000000)
       InitialParticlesPerSecond=100.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.incoming_shell'
       LifetimeRange=(Min=0.001000,Max=0.001000)
       ResetOnTrigger=True
       StartVelocityRange=(X=(Min=-59500.000000,Max=-59500.000000))
       MaxAbsVelocity=(X=100000.000000,Y=100000.000000,Z=100000.000000)
   End Object
   Emitters(9)=SpriteEmitter'SpriteEmitter258'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter259
       Acceleration=(Z=-2000.000000)
       DampingFactorRange=(X=(Min=0.800000,Max=0.800000),Y=(Min=0.800000,Max=0.800000),Z=(Min=0.200000,Max=0.200000))
       UseMaxCollisions=True
       MaxCollisions=(Min=2.000000,Max=3.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.240000
       FadeOut=True
       MaxParticles=80
       RespawnDeadParticles=False
       AutoDestroy=True
       AutoResetTimeRange=(Min=1.000000,Max=1.000000)
       StartLocationRange=(X=(Min=-150.000000,Max=150.000000),Y=(Min=-150.000000,Max=150.000000))
       SphereRadiusRange=(Max=60.000000)
       StartMassRange=(Min=10.000000,Max=100.000000)
       ZWrite=False
       SpinParticles=True
       SpinCCWorCW=(X=0.000000)
       SpinsPerSecondRange=(X=(Max=0.300000))
       StartSpinRange=(X=(Max=1.000000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=3.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=6.000000)
       StartSizeRange=(X=(Min=40.000000,Max=60.000000))
       UniformSize=True
       InitialParticlesPerSecond=2000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.blood_spray'
       SecondsBeforeInactive=0.000000
       MinSquaredVelocity=10.000000
       LifetimeRange=(Min=1.000000,Max=2.000000)
       InitialDelayRange=(Min=3.000000,Max=3.000000)
       ResetOnTrigger=True
       SpawnOnTriggerRange=(Min=1000.000000,Max=2000.000000)
       StartVelocityRange=(X=(Max=600.000000),Y=(Min=-600.000000),Z=(Min=700.000000,Max=4000.000000))
   End Object
   Emitters(10)=SpriteEmitter'SpriteEmitter259'

   Begin Object Class=MeshEmitter Name=MeshEmitter2
       StaticMesh=StaticMesh's_gib.gib.gib_cow_large'
       UseMeshBlendMode=False
       Acceleration=(Z=-2000.000000)
       UseCollision=True
       ExtentMultiplier=(X=1.200000,Y=1.200000,Z=1.200000)
       DampingFactorRange=(X=(Min=0.200000,Max=0.200000),Y=(Min=0.200000,Max=0.200000),Z=(Min=0.200000,Max=0.200000))
       MaxCollisions=(Min=5.000000,Max=5.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=2.640000
       FadeOut=True
       MaxParticles=14
       RespawnDeadParticles=False
       StartLocationOffset=(Z=100.000000)
       AlphaTest=False
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=-0.500000,Max=0.500000),Y=(Min=-0.500000,Max=0.500000),Z=(Min=-0.500000,Max=0.500000))
       StartSpinRange=(X=(Min=-1.000000,Max=1.000000),Y=(Min=-1.000000,Max=1.000000),Z=(Min=-1.000000,Max=1.000000))
	   DampRotation=True
       RotationDampingFactorRange=(X=(Min=0.100000,Max=0.100000),Y=(Min=0.100000,Max=0.100000),Z=(Min=0.100000,Max=0.100000))
       StartSizeRange=(X=(Max=2.000000),Y=(Max=2.000000),Z=(Max=2.000000))
       Sounds(0)=(Sound=Sound'IMPACTS.HALF_COW_HIT_GROUND',Radius=(Min=2000.000000,Max=2000.000000),Pitch=(Min=0.500000,Max=0.500000),Weight=100,Volume=(Min=255.000000,Max=255.000000),Probability=(Min=0.100000,Max=0.100000))
       CollisionSoundProbability=(Min=0.500000,Max=0.500000)
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       LifetimeRange=(Min=1.000000,Max=12.000000)
       InitialDelayRange=(Min=3.000000,Max=3.000000)
       StartVelocityRange=(X=(Max=800.000000),Y=(Min=-100.000000,Max=400.000000),Z=(Min=500.000000,Max=2500.000000))
   End Object
   Emitters(11)=MeshEmitter'MeshEmitter2'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter260
       Acceleration=(Z=-100.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.800000
       FadeOutStartTime=0.590000
       FadeOut=True
       FadeInEndTime=0.110000
       FadeIn=True
       MaxParticles=300
       RespawnDeadParticles=False
       AddLocationFromOtherEmitter=11
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=30.000000)
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=0.200000,Max=0.300000))
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=20.000000,Max=40.000000),Y=(Min=20.000000,Max=40.000000),Z=(Min=20.000000,Max=40.000000))
       UniformSize=True
       InitialParticlesPerSecond=120.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.blood_bits'
       TextureUSubdivisions=4
       TextureVSubdivisions=4
       SubdivisionEnd=15
       UseRandomSubdivision=True
       LifetimeRange=(Min=1.000000,Max=1.000000)
       InitialDelayRange=(Min=3.000000,Max=3.000000)
       StartVelocityRange=(X=(Min=-50.000000,Max=50.000000),Y=(Min=-50.000000,Max=50.000000),Z=(Min=-50.000000,Max=50.000000))
   End Object
   Emitters(12)=SpriteEmitter'SpriteEmitter260'

   bUnlit=False

	bNoDelete=false
	bStatic=false
}
