//=============================================================================
// Muzzle flash effect for the Sherman Tank Main Gun.
//=============================================================================
class MuzzleFlashShermanTankMainGun extends Emitter
	transient;

#exec OBJ LOAD FILE=..\texture\t_effect.utx


//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Begin Object Class=BeamEmitter Name=BeamEmitter83
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		MaxParticles=1
		RespawnDeadParticles=False
		AutoDestroy=True
		SecondsBeforeInactive=0
		Name="flash_a"
//		StartLocationRange=(Y=(Min=-45.000000,Max=-45.000000))
		StartLocationRange=(X=(Min=-45.000000,Max=-45.000000))
		StartSizeRange=(X=(Min=20.000000,Max=200.000000),Y=(Min=20.000000,Max=200.000000),Z=(Min=20.000000,Max=200.000000))
		InitialParticlesPerSecond=1000.000000
		AutomaticInitialSpawning=False
		Texture=Texture't_effect.Particle.flash_spike_a'
		LifetimeRange=(Min=0.100000,Max=0.100000)
		UseRotationFrom=PTRS_Actor
//		StartVelocityRange=(Y=(Min=2000.000000,Max=2000.000000))
		StartVelocityRange=(X=(Min=2000.000000,Max=2000.000000))
	End Object
	Emitters(0)=BeamEmitter'BeamEmitter83'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter160
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		Opacity=0.540000
		MaxParticles=1
		RespawnDeadParticles=False
		AutoDestroy=True
		SecondsBeforeInactive=0
		Name="flash_blob"
//		StartLocationRange=(Y=(Min=130.000000,Max=130.000000))
		StartLocationRange=(X=(Min=130.000000,Max=130.000000))
		UseSizeScale=True
		UseRegularSizeScale=False
		SizeScale(0)=(RelativeSize=1.000000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
		StartSizeRange=(X=(Min=80.000000),Y=(Min=80.000000),Z=(Min=80.000000))
		InitialParticlesPerSecond=1000.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_Brighten
		Texture=Texture't_effect.Particle.flash_blob_a'
		LifetimeRange=(Min=0.100000,Max=0.100000)
		UseRotationFrom=PTRS_Actor
//		StartVelocityRange=(Y=(Max=200.000000))
		StartVelocityRange=(X=(Min=200.000000))
	End Object
	Emitters(1)=SpriteEmitter'SpriteEmitter160'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter161
		Acceleration=(Z=20.000000)
		UseColorScale=True
		ColorScale(0)=(Color=(B=184,G=180,R=182,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=184,G=180,R=182,A=255))
		Opacity=0.410000
		FadeOutStartTime=0.110000
		FadeOut=True
		FadeInEndTime=0.110000
		FadeIn=True
		MaxParticles=30
		RespawnDeadParticles=False
		AutoDestroy=True
		Name="cannon_puff"
//		StartLocationRange=(Y=(Min=50.000000,Max=100.000000))
		StartLocationRange=(X=(Min=50.000000,Max=100.000000))
		SphereRadiusRange=(Max=50.000000)
		SpinParticles=True
		SpinsPerSecondRange=(X=(Max=0.300000))
		StartSpinRange=(X=(Max=1.000000))
		UseSizeScale=True
		UseRegularSizeScale=False
		SizeScale(0)=(RelativeSize=0.700000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
		StartSizeRange=(X=(Min=10.000000,Max=150.000000),Y=(Min=10.000000,Max=150.000000),Z=(Min=10.000000,Max=150.000000))
		InitialParticlesPerSecond=1000.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		Texture=Texture't_effect.Particle.smoke_a'
		TextureUSubdivisions=2
		TextureVSubdivisions=2
		UseRandomSubdivision=True
		LifetimeRange=(Min=1.000000,Max=2.000000)
		UseRotationFrom=PTRS_Actor
//		StartVelocityRange=(X=(Min=-40.000000,Max=40.000000),Y=(Max=2000.000000),Z=(Max=50.000000))
		StartVelocityRange=(X=(Max=2000.000000),Y=(Min=-40.000000,Max=40.000000),Z=(Max=50.000000))
		VelocityLossRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=1.000000,Max=1.000000))
	End Object
	Emitters(2)=SpriteEmitter'SpriteEmitter161'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter162
		Acceleration=(Z=-1000.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		MaxParticles=100
		RespawnDeadParticles=False
		AutoDestroy=True
		SecondsBeforeInactive=0
		Name="rocks_jump"
//		StartLocationOffset=(Y=200.000000)
		StartLocationOffset=(X=200.000000)
//		StartLocationRange=(X=(Min=-400.000000,Max=400.000000),Y=(Min=-300.000000,Max=300.000000),Z=(Min=-180.000000,Max=-180.000000))
		StartLocationRange=(X=(Min=-300.000000,Max=300.000000),Y=(Min=-400.000000,Max=400.000000),Z=(Min=-180.000000,Max=-180.000000))
		SpinParticles=True
		SpinCCWorCW=(X=1.000000)
		SpinsPerSecondRange=(X=(Max=0.200000))
		StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=10.000000,Max=10.000000),Y=(Min=10.000000,Max=10.000000),Z=(Min=10.000000,Max=10.000000))
		InitialParticlesPerSecond=1000.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		Texture=Texture't_effect.Particle.dirt_bits'
		TextureUSubdivisions=2
		TextureVSubdivisions=2
		UseRandomSubdivision=True
		LifetimeRange=(Min=0.600000,Max=0.600000)
		UseRotationFrom=PTRS_Actor
//		StartVelocityRange=(X=(Min=-100.000000,Max=100.000000),Y=(Max=1000.000000),Z=(Max=300.000000))
		StartVelocityRange=(X=(Max=-1000.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Max=300.000000))
	End Object
	Emitters(3)=SpriteEmitter'SpriteEmitter162'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter163
		Acceleration=(Z=-1000.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		MaxParticles=100
		RespawnDeadParticles=False
		AutoDestroy=True
		SecondsBeforeInactive=0
		Name="rocks_jump_b"
//		StartLocationOffset=(Y=-300.000000)
		StartLocationOffset=(X=-300.000000)
//		StartLocationRange=(X=(Min=-400.000000,Max=400.000000),Y=(Min=-300.000000,Max=300.000000),Z=(Min=-180.000000,Max=-180.000000))
		StartLocationRange=(X=(Min=-300.000000,Max=300.000000),Y=(Min=-400.000000,Max=400.000000),Z=(Min=-180.000000,Max=-180.000000))
		SpinParticles=True
		SpinCCWorCW=(X=1.000000)
		SpinsPerSecondRange=(X=(Max=0.200000))
		StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=10.000000,Max=10.000000),Y=(Min=10.000000,Max=10.000000),Z=(Min=10.000000,Max=10.000000))
		InitialParticlesPerSecond=1000.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		Texture=Texture't_effect.Particle.dirt_bits'
		TextureUSubdivisions=2
		TextureVSubdivisions=2
		UseRandomSubdivision=True
		LifetimeRange=(Min=0.600000,Max=0.600000)
		UseRotationFrom=PTRS_Actor
//		StartVelocityRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Max=300.000000))
		StartVelocityRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Max=300.000000))
	End Object
	Emitters(4)=SpriteEmitter'SpriteEmitter163'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter164
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		Opacity=0.130000
		MaxParticles=1
		RespawnDeadParticles=False
		AutoDestroy=True
		SecondsBeforeInactive=0
		Name="bigflash"
//		StartLocationRange=(Y=(Min=130.000000,Max=130.000000))
		StartLocationRange=(X=(Min=130.000000,Max=130.000000))
		SpinParticles=True
		StartSpinRange=(X=(Max=1.000000))
		UseSizeScale=True
		UseRegularSizeScale=False
		SizeScale(0)=(RelativeSize=1.000000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
		StartSizeRange=(X=(Min=900.000000,Max=1500.000000),Y=(Min=900.000000,Max=1500.000000),Z=(Min=900.000000,Max=1500.000000))
		InitialParticlesPerSecond=1000.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_Brighten
		Texture=Texture't_effect.Particle.flash_blob_a'
		LifetimeRange=(Min=0.050000,Max=0.050000)
		UseRotationFrom=PTRS_Actor
//		StartVelocityRange=(Y=(Max=200.000000))
		StartVelocityRange=(X=(Max=200.000000))
	End Object
	Emitters(5)=SpriteEmitter'SpriteEmitter164'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter165
		UseDirectionAs=PTDU_Up
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		Opacity=0.440000
		MaxParticles=1
		RespawnDeadParticles=False
		AutoDestroy=True
		ZTest=True
		UseCollision=true
		DampingFactorRange=(X=(Min=0,Max=0),Y=(Min=0,Max=0),Z=(Min=0,Max=0))
		SecondsBeforeInactive=0
		Name="streak"
		StartSizeRange=(X=(Min=10.000000,Max=10.000000),Y=(Min=500.000000,Max=500.000000),Z=(Min=500.000000,Max=500.000000))
		InitialParticlesPerSecond=1000.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		Texture=Texture't_effect.Particle.incoming_shell'
		UseRotationFrom=PTRS_Actor
//		StartVelocityRange=(Y=(Min=18000.000000,Max=18000.000000))
		StartVelocityRange=(X=(Min=10000.000000,Max=10000.000000))
//		MaxAbsVelocity=(X=90000.000000,Y=90000.000000,Z=90000.000000)
		MaxAbsVelocity=(X=150000.000000,Y=150000.000000,Z=150000.000000)
	End Object
	Emitters(6)=SpriteEmitter'SpriteEmitter165'

	bDeleteSimple=true
	bStatic=false
	bNoDelete=false
	bOnlyDrawIfAttached=false
	AutoDestroy=True
	bLightChanged=True
	DrawScale=0.200000
}
