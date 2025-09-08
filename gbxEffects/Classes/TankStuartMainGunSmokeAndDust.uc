//=============================================================================
// Muzzle flash effect for the Stuart Tank Main Gun.
//=============================================================================
class TankStuartMainGunSmokeAndDust extends Emitter
	transient
	poolable( 0, 5 );


#exec OBJ LOAD FILE=..\texture\t_effect.utx


//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SpriteEmitter408
		Acceleration=(Y=10.000000,Z=-60.000000)
		UseColorScale=True
		ColorScale(0)=(Color=(B=135,G=160,R=184,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=135,G=160,R=184,A=255))
		Opacity=0.660000
		FadeOutStartTime=0.110000
		FadeOut=True
		FadeInEndTime=0.110000
		FadeIn=True
		MaxParticles=40
		RespawnDeadParticles=False
		AutoDestroy=True
		Name="ground_dust"
//		StartLocationRange=(X=(Min=-200.000000,Max=200.000000),Y=(Min=-500.000000),Z=(Min=-150.000000,Max=-150.000000))
		StartLocationRange=(X=(Min=-500.000000),Y=(Min=-200.000000,Max=200.000000),Z=(Min=-150.000000,Max=-150.000000))
		SpinParticles=True
		SpinCCWorCW=(X=1.000000)
		SpinsPerSecondRange=(X=(Max=0.200000))
		StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=80.000000,Max=120.000000),Y=(Min=80.000000,Max=120.000000),Z=(Min=80.000000,Max=120.000000))
		InitialParticlesPerSecond=1000.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		Texture=Texture't_effect.Particle.smoke_a'
		TextureUSubdivisions=2
		TextureVSubdivisions=2
		UseRandomSubdivision=True
		LifetimeRange=(Min=1.000000,Max=3.000000)
		UseRotationFrom=PTRS_Actor
//		StartVelocityRange=(Y=(Min=-200.000000,Max=-50.000000),Z=(Max=100.000000))
		StartVelocityRange=(X=(Min=-200.000000,Max=-50.000000),Z=(Max=100.000000))
		VelocityLossRange=(Y=(Min=1.000000,Max=1.000000))
	End Object
	Emitters(0)=SpriteEmitter'SpriteEmitter408'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter409
		Acceleration=(Z=20.000000)
		UseColorScale=True
		ColorScale(0)=(Color=(B=154,G=169,R=180,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=154,G=169,R=180,A=255))
		Opacity=0.310000
		FadeOutStartTime=0.110000
		FadeOut=True
		FadeInEndTime=0.110000
		FadeIn=True
		RespawnDeadParticles=False
		AutoDestroy=True
		Name="cannon_harmonic"
		StartLocationOffset=(Z=-180.000000)
//		StartLocationRange=(Y=(Min=50.000000,Max=200.000000))
		StartLocationRange=(X=(Min=50.000000,Max=200.000000))
		SphereRadiusRange=(Max=50.000000)
		SpinParticles=True
		SpinCCWorCW=(X=1.000000)
		SpinsPerSecondRange=(X=(Max=0.300000))
		StartSpinRange=(X=(Max=1.000000))
		UseSizeScale=True
		UseRegularSizeScale=False
		SizeScale(0)=(RelativeSize=0.700000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
		StartSizeRange=(X=(Min=5.000000,Max=150.000000),Y=(Min=5.000000,Max=150.000000),Z=(Min=5.000000,Max=150.000000))
		InitialParticlesPerSecond=1000.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		Texture=Texture't_effect.Particle.smoke_a'
		TextureUSubdivisions=2
		TextureVSubdivisions=2
		UseRandomSubdivision=True
		LifetimeRange=(Min=1.000000,Max=2.000000)
		UseRotationFrom=PTRS_Actor
//		StartVelocityRange=(X=(Min=-40.000000,Max=40.000000),Y=(Max=500.000000),Z=(Max=50.000000))
		StartVelocityRange=(X=(Max=500.000000),Y=(Min=-40.000000,Max=40.000000),Z=(Max=50.000000))
		VelocityLossRange=(X=(Min=2.000000,Max=2.000000),Y=(Min=2.000000,Max=2.000000),Z=(Min=2.000000,Max=2.000000))
	End Object
	Emitters(1)=SpriteEmitter'SpriteEmitter409'

	bDeleteSimple=true
	bStatic=false
	bNoDelete=false
	bOnlyDrawIfAttached=false
	AutoDestroy=True
	bLightChanged=True
	DrawScale=0.200000
}
