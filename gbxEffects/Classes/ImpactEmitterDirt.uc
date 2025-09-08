//=============================================================================
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class ImpactEmitterDirt extends gbxImpactEmitter;

#exec OBJ LOAD FILE=..\texture\t_effect.utx



//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SpriteEmitter59
		Acceleration=(Z=-20.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		ColorMultiplierRange=(X=(Min=0.509000,Max=0.509000),Y=(Min=0.440000,Max=0.440000),Z=(Min=0.426000,Max=0.426000))
		Opacity=0.650000
		FadeOutStartTime=0.390000
		FadeOut=True
		FadeInEndTime=0.090000
		FadeIn=True
		MaxParticles=8
		RespawnDeadParticles=False
		//UseRotationFrom=PTRS_Actor
		UseRotationFrom=PTRS_Normal
		SpinParticles=True
		SpinsPerSecondRange=(X=(Min=0.080000,Max=0.080000))
		StartSpinRange=(X=(Min=0.400000,Max=0.600000))
		UseSizeScale=True
		UseRegularSizeScale=False
		SizeScale(0)=(RelativeSize=0.800000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.500000)
		StartSizeRange=(X=(Min=20.000000,Max=40.000000),Y=(Min=20.000000,Max=40.000000),Z=(Min=20.000000,Max=40.000000))
		UniformSize=True
		InitialParticlesPerSecond=1000.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
        bUseZoneParticleAmbient=true
		Texture=Texture't_effect.particle.smoke_a'
		TextureUSubdivisions=2
		TextureVSubdivisions=2
		SubdivisionEnd=4
		UseRandomSubdivision=True
		LifetimeRange=(Min=2.000000,Max=2.000000)
		StartVelocityRange=(X=(Min=-20.000000,Max=20.000000),Y=(Min=-20.000000,Max=20.000000),Z=(Min=50.000000,Max=300.000000))
		VelocityLossRange=(X=(Max=0.500000),Y=(Max=0.500000),Z=(Min=3.000000,Max=3.000000))
		SecondsBeforeInactive=0
		AutoDestroy=True
	End Object
	Emitters(0)=SpriteEmitter'SpriteEmitter59'

	Begin Object Class=BeamEmitter Name=BeamEmitter3
		UseColorScale=True
		ColorScale(0)=(Color=(B=255,G=255,R=255))
		ColorScale(1)=(RelativeTime=0.014286,Color=(B=168,G=251,R=255,A=255))
		ColorScale(2)=(RelativeTime=0.025000,Color=(B=12,G=124,R=250,A=255))
		ColorScale(3)=(RelativeTime=0.025000,Color=(B=157,G=169,R=179,A=255))
		ColorScale(4)=(RelativeTime=1.000000,Color=(B=100,G=113,R=123))
		ColorMultiplierRange=(X=(Min=0.800000,Max=0.800000),Y=(Min=0.800000,Max=0.800000),Z=(Min=0.800000,Max=0.800000))
		FadeOut=True
		MaxParticles=5
		RespawnDeadParticles=False
		AutoResetTimeRange=(Min=1.000000,Max=1.000000)
		//UseRotationFrom=PTRS_Actor
		UseRotationFrom=PTRS_Normal
		UseRegularSizeScale=False
		StartSizeRange=(X=(Min=6.000000,Max=8.000000),Y=(Min=6.000000,Max=8.000000))
		InitialParticlesPerSecond=110.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
        bUseZoneParticleAmbient=true
		Texture=Texture't_effect.particle.smoke_plume'
		UseRandomSubdivision=True
		LifetimeRange=(Min=0.450000,Max=0.450000)
		ResetOnTrigger=True
		SpawnOnTriggerRange=(Min=70.000000,Max=70.000000)
		StartVelocityRange=(X=(Min=-50.000000,Max=50.000000),Y=(Min=-50.000000,Max=50.000000),Z=(Min=90.000000,Max=120.000000))
		SecondsBeforeInactive=0
		AutoDestroy=True
	End Object
	Emitters(1)=BeamEmitter'BeamEmitter3'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter60
		Acceleration=(Z=-800.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		ColorMultiplierRange=(X=(Min=0.900000,Max=0.900000),Y=(Min=0.900000,Max=0.900000),Z=(Min=0.900000,Max=0.900000))
		FadeOutStartTime=1.232000
		FadeOut=True
		MaxParticles=8
		RespawnDeadParticles=False
		StartLocationRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000))
		//UseRotationFrom=PTRS_Actor
		UseRotationFrom=PTRS_Normal
		SpinParticles=True
		SpinsPerSecondRange=(X=(Min=0.100000,Max=0.200000))
		StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=10.000000,Max=10.000000),Y=(Min=10.000000,Max=10.000000),Z=(Min=10.000000,Max=10.000000))
		UniformSize=True
		InitialParticlesPerSecond=1000.000000
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
        bUseZoneParticleAmbient=true
		Texture=Texture't_effect.particle.dirt_bits'
		TextureUSubdivisions=2
		TextureVSubdivisions=2
		SubdivisionEnd=4
		UseRandomSubdivision=True
		LifetimeRange=(Min=1.400000,Max=1.400000)
		StartVelocityRange=(X=(Min=-50.000000,Max=50.000000),Y=(Min=-50.000000,Max=50.000000),Z=(Min=200.000000,Max=500.000000))
		SecondsBeforeInactive=0
		AutoDestroy=True
	End Object
	Emitters(2)=SpriteEmitter'SpriteEmitter60'

	bDeleteSimple=true
	Autodestroy=true
	DrawScale3D=(X=0.100000,Y=0.100000,Z=0.100000)

	bNoDelete=false
}

