//=============================================================================
// WaterBulletSplash
//		Spawned when a bullet hits the water.
//
// Author: Jeramy Cooke, Brian Burleson, Gearbox Software.
//=============================================================================
class WaterBulletSplash extends gbxImpactEmitter;

#exec OBJ LOAD FILE=..\texture\t_effect.utx

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SpriteEmitter343
		UseDirectionAs=PTDU_Up
		FadeOut=True
		RespawnDeadParticles=False
		UseSizeScale=True
		UseRegularSizeScale=False
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		FadeOutStartTime=0.108000
		MaxParticles=1
		StartLocationRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000))
		SizeScale(0)=(RelativeSize=0.200000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.000000)
		StartSizeRange=(X=(Min=27.000000,Max=27.000000),Z=(Min=27.000000,Max=27.000000))
		InitialParticlesPerSecond=1000.000000
		Texture=Texture't_effect.Particle.water_plume'
		LifetimeRange=(Min=0.200000,Max=0.200000)
		StartVelocityRange=(Z=(Min=600.000000,Max=900.000000))
		AutoDestroy=true
	End Object
	Emitters(0)=SpriteEmitter'SpriteEmitter343'
 
	Begin Object Class=SpriteEmitter Name=SpriteEmitter344
		UseDirectionAs=PTDU_Up
		FadeOut=True
		FadeIn=True
		RespawnDeadParticles=False
		UseSizeScale=True
		AutomaticInitialSpawning=False
		BlendBetweenSubdivisions=True
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-2000.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		Opacity=0.580000
		FadeOutStartTime=0.700000
		FadeInEndTime=0.090000
		MaxParticles=5
		StartSizeRange=(X=(Min=7.000000,Max=7.000000),Y=(Min=33.000000,Max=33.000000))
		InitialParticlesPerSecond=100.000000
		Texture=Texture't_effect.Particle.test_splash'
		TextureUSubdivisions=4
		TextureVSubdivisions=2
		LifetimeRange=(Min=1.000000,Max=1.000000)
		InitialDelayRange=(Min=0.050000,Max=0.050000)
		StartVelocityRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Min=400.000000,Max=900.000000))
		AutoDestroy=true
	End Object
	Emitters(1)=SpriteEmitter'SpriteEmitter344'
 
	Begin Object Class=SpriteEmitter Name=SpriteEmitter345
		UseMaxCollisions=True
		FadeOut=True
		RespawnDeadParticles=False
		SpinParticles=True
		UseSizeScale=True
		UseRegularSizeScale=False
		AutomaticInitialSpawning=False
		UseRandomSubdivision=True
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-1000.000000)
		MaxCollisions=(Min=1.000000,Max=1.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		FadeOutStartTime=0.110000
		MaxParticles=5
		StartLocationRange=(X=(Min=-1.000000,Max=1.000000),Y=(Min=-1.000000,Max=1.000000),Z=(Max=130.000000))
		SpinsPerSecondRange=(X=(Min=1.000000,Max=2.000000))
		StartSpinRange=(X=(Max=1.000000))
		SizeScale(0)=(RelativeSize=0.500000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.000000)
		StartSizeRange=(X=(Min=7.000000,Max=7.000000),Y=(Min=7.000000,Max=7.000000),Z=(Min=7.000000,Max=7.000000))
		InitialParticlesPerSecond=500.000000
		Texture=Texture't_effect.Particle.water_drop'
		TextureUSubdivisions=4
		TextureVSubdivisions=4
		LifetimeRange=(Min=0.500000,Max=1.000000)
		StartVelocityRange=(X=(Min=-20.000000,Max=20.000000),Y=(Min=-20.000000,Max=20.000000),Z=(Min=200.000000,Max=400.000000))
		AutoDestroy=true
	End Object
	Emitters(2)=SpriteEmitter'SpriteEmitter345'
  
	Begin Object Class=SpriteEmitter Name=SpriteEmitter346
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
		Opacity=0.700000
		FadeOutStartTime=0.260000
		MaxParticles=1
		StartLocationOffset=(Z=1.000000)
		StartLocationRange=(X=(Min=-5.000000,Max=5.000000),Y=(Min=-5.000000,Max=5.000000))
		StartSpinRange=(X=(Max=1.000000))
		SizeScale(0)=(RelativeSize=0.300000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.000000)
		StartSizeRange=(X=(Min=60.000000),Y=(Min=60.000000),Z=(Min=60.000000))
		InitialParticlesPerSecond=200.000000
		Texture=Texture't_effect.Particle.water_ripple'
		LifetimeRange=(Min=0.500000,Max=0.500000)
		AutoDestroy=true
	End Object
	Emitters(3)=SpriteEmitter'SpriteEmitter346'
 
	Begin Object Class=SpriteEmitter Name=SpriteEmitter347
		FadeOut=True
		RespawnDeadParticles=False
		SpinParticles=True
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-1000.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		Opacity=0.490000
		FadeOutStartTime=0.189000
		MaxParticles=4
		SpinsPerSecondRange=(X=(Min=0.100000,Max=0.500000))
		StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=20.000000,Max=27.000000),Y=(Min=20.000000,Max=27.000000),Z=(Min=20.000000,Max=27.000000))
		InitialParticlesPerSecond=1000.000000
		Texture=Texture't_effect.Particle.water_mist'
		LifetimeRange=(Min=0.700000,Max=0.700000)
		StartVelocityRange=(X=(Min=-40.000000,Max=40.000000),Y=(Min=-40.000000,Max=40.000000),Z=(Min=200.000000,Max=375.000000))
		AutoDestroy=true
	End Object
	Emitters(4)=SpriteEmitter'SpriteEmitter347'
 
	bDeleteSimple=true
	bLightChanged=true
	DrawScale=0.200000
	bNoDelete=false
	AutoDestroy=true
	RemoteRole=ROLE_None
}