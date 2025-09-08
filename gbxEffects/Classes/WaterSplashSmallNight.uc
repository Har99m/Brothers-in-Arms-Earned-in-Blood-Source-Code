//=============================================================================
// WaterSplashSmall
//		Spawned when a small object enters water (grenade, footstep, etc...)
//
// Author: Jeramy Cooke, Brian Burleson, Gearbox Software.
//=============================================================================

class WaterSplashSmallNight extends Emitter
	poolable( 0, 20 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Begin Object Class=SpriteEmitter Name=WaterSplashSmallNight334
		UseDirectionAs=PTDU_Up
		FadeOut=True
		FadeIn=True
		RespawnDeadParticles=False
		UseSizeScale=True
		AutomaticInitialSpawning=False
		BlendBetweenSubdivisions=True
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-500.000000)
		UseColorScale=True
		ColorScale(0)=(Color=(B=160,G=160,R=160,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=160,G=160,R=160,A=128))
		Opacity=0.580000
		FadeOutStartTime=0.700000
		FadeInEndTime=0.090000
		MaxParticles=5      
		StartSizeRange=(X=(Min=2.000000,Max=2.000000),Y=(Min=5.000000,Max=5.000000))
		InitialParticlesPerSecond=100.000000
		Texture=Texture't_effect.Particle.test_splash'
		TextureUSubdivisions=4
		TextureVSubdivisions=2
		LifetimeRange=(Min=1.000000,Max=1.000000)
		InitialDelayRange=(Min=0.050000,Max=0.050000)
		StartVelocityRange=(X=(Min=-50.000000,Max=50.000000),Y=(Min=-50.000000,Max=50.000000),Z=(Min=100.000000,Max=200.000000))
		AutoDestroy=true
	End Object
	Emitters(0)=SpriteEmitter'WaterSplashSmallNight334'
  
	Begin Object Class=SpriteEmitter Name=WaterSplashSmallNight335
		UseMaxCollisions=True
		FadeOut=True
		RespawnDeadParticles=False
		SpinParticles=True
		UseSizeScale=True
		UseRegularSizeScale=False
		AutomaticInitialSpawning=False
		UseRandomSubdivision=True
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-500.000000)
		MaxCollisions=(Min=1.000000,Max=1.000000)
		UseColorScale=True
		ColorScale(0)=(Color=(B=160,G=160,R=160,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=160,G=160,R=160,A=255))
		FadeOutStartTime=0.110000
		MaxParticles=5
		StartLocationRange=(X=(Min=-4.000000,Max=4.000000),Y=(Min=-4.000000,Max=4.000000))
		SpinsPerSecondRange=(X=(Min=1.000000,Max=2.000000))
		StartSpinRange=(X=(Max=1.000000))
		SizeScale(0)=(RelativeSize=0.500000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.000000)
		StartSizeRange=(X=(Min=5.000000,Max=5.000000),Y=(Min=5.000000,Max=5.000000),Z=(Min=5.000000,Max=5.000000))
		InitialParticlesPerSecond=500.000000
		Texture=Texture't_effect.Particle.water_drop'
		TextureUSubdivisions=4
		TextureVSubdivisions=4
		LifetimeRange=(Min=0.500000,Max=1.000000)
		StartVelocityRange=(X=(Min=-50.000000,Max=50.000000),Y=(Min=-50.000000,Max=50.000000),Z=(Min=100.000000,Max=200.000000))
		AutoDestroy=true
	End Object
	Emitters(1)=SpriteEmitter'WaterSplashSmallNight335'
  
	Begin Object Class=SpriteEmitter Name=WaterSplashSmallNight336
		UseDirectionAs=PTDU_Normal
		FadeOut=True
		RespawnDeadParticles=False
		SpinParticles=True
		UseSizeScale=True
		UseRegularSizeScale=False
		UniformSize=True
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		UseColorScale=True
		ColorScale(0)=(Color=(B=160,G=160,R=160,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=160,G=160,R=160,A=255))
		Opacity=0.490000
		FadeOutStartTime=0.260000
		MaxParticles=1
		StartLocationOffset=(Z=1.000000)
		StartLocationRange=(X=(Min=-5.000000,Max=5.000000),Y=(Min=-5.000000,Max=5.000000))
		StartSpinRange=(X=(Max=1.000000))
		SizeScale(0)=(RelativeSize=0.400000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=0.800000)
		StartSizeRange=(X=(Min=20.000000,Max=50.000000),Y=(Min=20.000000,Max=50.000000),Z=(Min=20.000000,Max=50.000000))
		InitialParticlesPerSecond=200.000000
		Texture=Texture't_effect.Particle.water_ripple'
		LifetimeRange=(Min=0.500000,Max=0.500000)
		AutoDestroy=true
	End Object
	Emitters(2)=SpriteEmitter'WaterSplashSmallNight336'

	bDeleteSimple=true
	bLightChanged=true
	DrawScale=0.100000
	bNoDelete=false
	AutoDestroy=true
	RemoteRole=ROLE_None
}