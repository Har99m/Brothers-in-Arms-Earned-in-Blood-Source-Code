//=============================================================================
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class ImpactEmitterWood extends gbxImpactEmitter;

#exec OBJ LOAD FILE=..\texture\t_effect.utx
#exec OBJ LOAD FILE=..\staticmesh\s_gib.usx



//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SpriteEmitter74
		Acceleration=(Z=-20.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		ColorMultiplierRange=(X=(Min=0.960000,Max=0.960000),Y=(Min=0.760000,Max=0.760000),Z=(Min=0.620000,Max=0.620000))
		Opacity=0.330000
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
		StartSizeRange=(X=(Min=10.000000,Max=10.000000),Y=(Min=10.000000,Max=10.000000),Z=(Min=10.000000,Max=10.000000))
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
		LifetimeRange=(Min=1.000000,Max=1.000000)
		StartVelocityRange=(X=(Min=-20.000000,Max=20.000000),Y=(Min=-20.000000,Max=20.000000),Z=(Max=100.000000))
		VelocityLossRange=(X=(Max=0.500000),Y=(Max=0.500000),Z=(Min=3.000000,Max=3.000000))
		SecondsBeforeInactive=0.0
		AutoDestroy=True
    End Object
    Emitters(0)=SpriteEmitter'SpriteEmitter74'

    Begin Object Class=MeshEmitter Name=MeshEmitter1
		StaticMesh=StaticMesh's_gib.gib.gib_wood_a'
		Acceleration=(Z=-800.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        bUseZoneParticleAmbient=true
		MaxParticles=5
		RespawnDeadParticles=False
		SpinParticles=True
		SpinsPerSecondRange=(X=(Min=-1.500000,Max=1.500000),Y=(Min=-1.500000,Max=1.500000),Z=(Min=-1.500000,Max=1.500000))
		StartSpinRange=(X=(Min=-1.000000,Max=1.000000),Y=(Min=-1.000000,Max=1.000000),Z=(Min=-1.000000,Max=1.000000))
		StartSizeRange=(X=(Min=0.600000,Max=1.200000),Y=(Min=0.600000,Max=1.200000),Z=(Min=0.600000,Max=1.200000))
		UniformSize=True
		InitialParticlesPerSecond=100.000000
		AutomaticInitialSpawning=False
		LifetimeRange=(Min=2.000000,Max=2.000000)
		StartVelocityRange=(X=(Min=-40.000000,Max=40.000000),Y=(Min=-40.000000,Max=40.000000),Z=(Max=400.000000))
		SecondsBeforeInactive=0.0
		AutoDestroy=True
    End Object
    Emitters(1)=MeshEmitter'MeshEmitter1'

	DrawScale3D=(X=0.100000,Y=0.100000,Z=0.100000)

	bDeleteSimple=true
	AutoDestroy=True
	bNoDelete=false
}

