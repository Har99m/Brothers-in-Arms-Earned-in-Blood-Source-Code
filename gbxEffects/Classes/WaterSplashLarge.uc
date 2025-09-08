//=============================================================================
// WaterSplashLarge
//		Spawned when a large object falls into the water (characters, guns, etc...)
//
// Author: Jeramy Cooke, Brian Burleson, Gearbox Software.
//=============================================================================

class WaterSplashLarge extends Emitter
	poolable( 0, 20 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SpriteEmitter331
		UseDirectionAs=PTDU_Up
		FadeOut=True
		FadeIn=True
		RespawnDeadParticles=False
		UseSizeScale=True
		AutomaticInitialSpawning=False
		BlendBetweenSubdivisions=True
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-500.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		Opacity=0.580000
		FadeOutStartTime=0.700000
		FadeInEndTime=0.090000
		MaxParticles=20
		StartLocationRange=(X=(Min=-40.000000,Max=40.000000),Y=(Min=-40.000000,Max=40.000000))
		StartSizeRange=(X=(Min=5.000000,Max=5.000000),Y=(Min=20.000000,Max=20.000000))
		InitialParticlesPerSecond=200.000000
		Texture=Texture't_effect.Particle.test_splash'
		TextureUSubdivisions=4
		TextureVSubdivisions=2
		LifetimeRange=(Min=1.000000,Max=1.000000)
		InitialDelayRange=(Min=0.050000,Max=0.050000)
		StartVelocityRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Min=100.000000,Max=200.000000))
		AutoDestroy=true
	End Object
	Emitters(0)=SpriteEmitter'SpriteEmitter331'
	 
	Begin Object Class=SpriteEmitter Name=SpriteEmitter332
		UseMaxCollisions=True
		FadeOut=True
		RespawnDeadParticles=False
		SpinParticles=True
		UseSizeScale=True
		UseRegularSizeScale=False
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-700.000000)
		MaxCollisions=(Min=1.000000,Max=1.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		Opacity=0.590000
		FadeOutStartTime=0.110000
		MaxParticles=5     
		StartLocationRange=(X=(Min=-40.000000,Max=40.000000),Y=(Min=-40.000000,Max=40.000000))
		SpinsPerSecondRange=(X=(Min=0.100000,Max=0.300000))
		StartSpinRange=(X=(Max=1.000000))
		SizeScale(0)=(RelativeSize=0.500000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.000000)
		StartSizeRange=(X=(Min=70.000000,Max=70.000000),Y=(Min=70.000000,Max=70.000000),Z=(Min=70.000000,Max=70.000000))
		InitialParticlesPerSecond=500.000000
		Texture=Texture't_effect.Particle.water_mist'
		LifetimeRange=(Min=0.500000,Max=1.000000)
		StartVelocityRange=(X=(Min=-60.000000,Max=60.000000),Y=(Min=-60.000000,Max=60.000000),Z=(Min=150.000000,Max=200.000000))
		AutoDestroy=true
	End Object  
	Emitters(1)=SpriteEmitter'SpriteEmitter332'
   
	Begin Object Class=SpriteEmitter Name=SpriteEmitter333
		UseDirectionAs=PTDU_Normal
		FadeOut=True
		RespawnDeadParticles=False
		SpinParticles=True
		UseSizeScale=True
		UseRegularSizeScale=False
		UniformSize=True
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		Opacity=0.490000
		FadeOutStartTime=0.260000
		MaxParticles=6       
		StartLocationOffset=(Z=1.000000)
		StartLocationRange=(X=(Min=-30.000000,Max=30.000000),Y=(Min=-30.000000,Max=30.000000))
		StartSpinRange=(X=(Max=1.000000))
		SizeScale(0)=(RelativeSize=1.000000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=3.000000)
		StartSizeRange=(X=(Min=20.000000,Max=50.000000),Y=(Min=20.000000,Max=50.000000),Z=(Min=20.000000,Max=50.000000))
		InitialParticlesPerSecond=50.000000
		Texture=Texture't_effect.Particle.water_ripple'
		LifetimeRange=(Min=0.800000,Max=1.000000)      
		AutoDestroy=true
	End Object
	Emitters(2)=SpriteEmitter'SpriteEmitter333'

	bDeleteSimple=true
	bLightChanged=True
	DrawScale=0.500000
	bNoDelete=false
	AutoDestroy=true
	RemoteRole=ROLE_None
}