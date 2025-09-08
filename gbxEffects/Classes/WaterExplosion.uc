//=============================================================================
// WaterExplosion
//		Spawned when there is an explosion under water (Grenade, Rocket, etc...)
//
// Author: Jeramy Cooke, Brian Burleson, Gearbox Software.
//=============================================================================
class WaterExplosion extends Emitter
	poolable( 0, 5 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SpriteEmitter337
		UseColorScale=True
		FadeOut=True
		RespawnDeadParticles=False
		SpinParticles=True
		UseSizeScale=True
		UseRegularSizeScale=False
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-4000.000000)
		ColorScale(0)=(Color=(B=248,G=247,R=239,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=122,G=122,R=122,A=255))
		FadeOutStartTime=0.210000
		MaxParticles=20
		StartLocationOffset=(Z=30.000000)
		StartLocationRange=(X=(Min=-60.000000,Max=60.000000),Y=(Min=-60.000000,Max=60.000000))
		SpinsPerSecondRange=(X=(Min=0.100000,Max=0.200000))
		StartSpinRange=(X=(Max=1.000000))
		SizeScale(0)=(RelativeSize=1.000000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
		StartSizeRange=(X=(Min=80.000000),Y=(Min=80.000000),Z=(Min=80.000000))
		InitialParticlesPerSecond=500.000000
		Texture=Texture't_effect.Particle.water_mist'
		LifetimeRange=(Min=0.300000,Max=0.900000)
		StartVelocityRange=(X=(Min=-120.000000,Max=120.000000),Y=(Min=-120.000000,Max=120.000000),Z=(Min=800.000000,Max=2000.000000))
		AutoDestroy=true
	End Object
	Emitters(0)=SpriteEmitter'SpriteEmitter337'
  
	Begin Object Class=SpriteEmitter Name=SpriteEmitter338
		UseDirectionAs=PTDU_Up
		FadeOut=True
		FadeIn=True
		RespawnDeadParticles=False
		SpinParticles=True
		UseSizeScale=True
		UseRegularSizeScale=False
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		FadeOutStartTime=0.020000
		FadeInEndTime=0.020000
		MaxParticles=2
		StartLocationOffset=(Z=120.000000)
		StartLocationRange=(X=(Min=-30.000000,Max=30.000000),Y=(Min=-30.000000,Max=30.000000))
		SizeScale(0)=(RelativeSize=1.000000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=7.000000)
		StartSizeRange=(X=(Min=80.000000,Max=80.000000),Y=(Min=190.000000,Max=190.000000),Z=(Min=80.000000,Max=80.000000))
		InitialParticlesPerSecond=1000.000000
		Sounds(0)=(Sound=Sound'IMPACTS.SPLASH_EXPLOSION',Radius=(Min=8000.000000,Max=8000.000000),Volume=(Min=255.000000,Max=255.000000),Probability=(Min=1.000000,Max=1.000000))
		Sounds(1)=(Sound=Sound'EXPLOSIONS.WATER',Radius=(Min=8000.000000,Max=8000.000000),Volume=(Min=255.000000,Max=255.000000),Probability=(Min=1.000000,Max=1.000000))
		SpawningSound=PTSC_LinearLocal
		SpawningSoundProbability=(Min=100.000000,Max=100.000000)
		Texture=Texture't_effect.Particle.water_plume'
		LifetimeRange=(Min=0.500000,Max=0.500000)
		StartVelocityRange=(Z=(Min=2500.000000,Max=2500.000000))
		AutoDestroy=true
	End Object
	Emitters(1)=SpriteEmitter'SpriteEmitter338'
 
	Begin Object Class=SpriteEmitter Name=SpriteEmitter339
		UseDirectionAs=PTDU_Normal
		FadeOut=True
		RespawnDeadParticles=False
		SpinParticles=True
		UseSizeScale=True
		UseRegularSizeScale=False
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		UseRotationFrom=PTRS_Normal
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		Opacity=0.680000
		MaxParticles=5
		StartLocationRange=(Z=(Min=-30.000000,Max=30.000000),Y=(Min=-30.000000,Max=30.000000))
		SpinsPerSecondRange=(X=(Max=0.050000))
		StartSpinRange=(X=(Max=1.000000))
		RotationNormal=(Z=1.000000)
		SizeScale(0)=(RelativeSize=0.900000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=3.000000)
		StartSizeRange=(X=(Min=120.000000,Max=120.000000),Y=(Min=120.000000,Max=120.000000),Z=(Min=120.000000,Max=120.000000))
		InitialParticlesPerSecond=10.000000
		Texture=Texture't_effect.Particle.water_ripple'
		LifetimeRange=(Min=0.500000,Max=1.500000)
		AutoDestroy=true
	End Object
	Emitters(2)=SpriteEmitter'SpriteEmitter339'
 
	Begin Object Class=SpriteEmitter Name=SpriteEmitter340
		FadeOut=True
		FadeIn=True
		RespawnDeadParticles=False
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-600.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		Opacity=0.120000
		FadeOutStartTime=0.350000
		FadeInEndTime=0.350000
		StartLocationRange=(X=(Min=-80.000000,Max=80.000000),Y=(Min=-80.000000,Max=80.000000),Z=(Max=400.000000))
		StartSizeRange=(X=(Min=250.000000,Max=250.000000),Y=(Min=250.000000,Max=250.000000),Z=(Min=250.000000,Max=250.000000))
		InitialParticlesPerSecond=20.000000
		Texture=Texture't_effect.Particle.water_plume'
		LifetimeRange=(Min=1.000000,Max=1.000000)
		AutoDestroy=true
	End Object 
	Emitters(3)=SpriteEmitter'SpriteEmitter340'
  
	Begin Object Class=SpriteEmitter Name=SpriteEmitter341
		UseDirectionAs=PTDU_Up
		FadeOut=True
		FadeIn=True
		RespawnDeadParticles=False
		SpinParticles=True
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		Opacity=0.800000
		FadeOutStartTime=0.016000
		FadeInEndTime=0.016000
		MaxParticles=5
		StartLocationOffset=(Z=220.000000)
		StartLocationRange=(X=(Min=-50.000000,Max=50.000000),Y=(Min=-50.000000,Max=50.000000))
		StartSizeRange=(X=(Min=150.000000,Max=200.000000),Y=(Min=150.000000,Max=300.000000),Z=(Min=150.000000,Max=200.000000))
		InitialParticlesPerSecond=200.000000
		Texture=Texture't_effect.Particle.water_plume'
		LifetimeRange=(Min=0.200000,Max=0.200000)
		StartVelocityRange=(Z=(Min=100.000000,Max=100.000000))
		AutoDestroy=true
	End Object
	Emitters(4)=SpriteEmitter'SpriteEmitter341'
  
	Begin Object Class=SpriteEmitter Name=SpriteEmitter342
		UseDirectionAs=PTDU_Up
		UseColorScale=True
		FadeOut=True
		FadeIn=True
		RespawnDeadParticles=False
		UseSizeScale=True
		AutomaticInitialSpawning=False
		BlendBetweenSubdivisions=True
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-3000.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=126,G=128,R=117,A=255))
		Opacity=0.580000
		FadeOutStartTime=0.680000
		FadeInEndTime=0.080000
		MaxParticles=30
		StartLocationRange=(X=(Min=-40.000000,Max=40.000000),Y=(Min=-40.000000,Max=40.000000))
		StartSizeRange=(X=(Min=20.000000,Max=20.000000))
		InitialParticlesPerSecond=300.000000
		Texture=Texture't_effect.Particle.test_splash'
		TextureUSubdivisions=4
		TextureVSubdivisions=2
		LifetimeRange=(Min=1.000000,Max=2.000000)
		InitialDelayRange=(Min=0.050000,Max=0.050000)
		StartVelocityRange=(X=(Min=-250.000000,Max=250.000000),Y=(Min=-250.000000,Max=250.000000),Z=(Min=1000.000000,Max=1900.000000))
		AutoDestroy=true
	End Object
	Emitters(5)=SpriteEmitter'SpriteEmitter342'

	bDeleteSimple=true
	bLightChanged=true
	bNoDelete=false
	AutoDestroy=true
	RemoteRole=ROLE_None
}