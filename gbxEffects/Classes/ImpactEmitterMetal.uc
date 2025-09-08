//=============================================================================
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class ImpactEmitterMetal extends gbxImpactEmitter;

#exec OBJ LOAD FILE=..\texture\t_effect.utx



//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SpriteEmitter63
		Acceleration=(Z=-20.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		Opacity=0.130000
		FadeOutStartTime=0.390000
		FadeOut=True
		FadeInEndTime=0.090000
		FadeIn=True
		MaxParticles=4
		RespawnDeadParticles=False
		//UseRotationFrom=PTRS_Actor
		UseRotationFrom=PTRS_Normal
		SpinParticles=True
		SpinsPerSecondRange=(X=(Min=0.025000,Max=0.025000))
		StartSpinRange=(X=(Min=0.400000,Max=0.600000))
		UseSizeScale=True
		UseRegularSizeScale=False
		SizeScale(0)=(RelativeSize=1.000000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
		StartSizeRange=(X=(Min=10.000000,Max=15.000000),Y=(Min=10.000000,Max=15.000000),Z=(Min=10.000000,Max=15.000000))
		UniformSize=True
		InitialParticlesPerSecond=1000.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
        bUseZoneParticleAmbient=true
		Texture=Texture't_effect.particle.smoke_dawn_a'
		TextureUSubdivisions=2
		TextureVSubdivisions=2
		SubdivisionEnd=4
		UseRandomSubdivision=True
		LifetimeRange=(Min=1.000000,Max=2.000000)
		StartVelocityRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000),Z=(Min=20.000000,Max=80.000000))
		VelocityLossRange=(X=(Max=0.500000),Y=(Max=0.500000),Z=(Min=3.000000,Max=3.000000))
		SecondsBeforeInactive=0
		AutoDestroy=True
		ZTest=true
		ZWrite=false
	End Object
	Emitters(0)=SpriteEmitter'SpriteEmitter63'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter64
		UseDirectionAs=PTDU_Up
		Acceleration=(Z=-1600.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		FadeOutStartTime=0.056000
		FadeOut=True
		MaxParticles=3
		RespawnDeadParticles=False
		//UseRotationFrom=PTRS_Actor
		UseRotationFrom=PTRS_Normal
		StartSizeRange=(X=(Min=15.000000,Max=15.000000),Y=(Min=30.000000,Max=30.000000),Z=(Min=15.000000,Max=15.000000))
		InitialParticlesPerSecond=100.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_Brighten
		Texture=Texture't_effect.particle.tracer_us'
		LifetimeRange=(Min=0.010000,Max=0.150000)
		StartVelocityRange=(X=(Min=-700.000000,Max=700.000000),Y=(Min=-700.000000,Max=700.000000),Z=(Max=700.000000))
		SecondsBeforeInactive=0
		AutoDestroy=True
		ZTest=true
		ZWrite=false
		LODDistance=1500.0
	End Object
	Emitters(1)=SpriteEmitter'SpriteEmitter64'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter65
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		MaxParticles=1
		RespawnDeadParticles=False
		AlphaTest=False
		//UseRotationFrom=PTRS_Actor
		UseRotationFrom=PTRS_Normal
		SpinParticles=True
		StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=1.000000,Max=20.000000),Y=(Min=1.000000,Max=20.000000),Z=(Min=1.000000,Max=20.000000))
		UniformSize=True
		InitialParticlesPerSecond=100.000000
		AutomaticInitialSpawning=False
		Texture=Texture't_effect.particle.flash_blob_b'
		LifetimeRange=(Min=0.050000,Max=0.050000)
		SecondsBeforeInactive=0
		AutoDestroy=True
		ZTest=true
		ZWrite=false
	End Object
	Emitters(2)=SpriteEmitter'SpriteEmitter65'

	DrawScale3D=(X=0.100000,Y=0.100000,Z=0.100000)

	bDeleteSimple=true
	AutoDestroy=True
	bNoDelete=false
}

