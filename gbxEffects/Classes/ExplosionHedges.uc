class ExplosionHedges extends Emitter
	poolable( 0, 10 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx
#exec OBJ LOAD FILE=..\staticmesh\s_gib.usx

defaultproperties
{
	Begin Object Class=SpriteEmitter Name=LeavesEmitter01
		RespawnDeadParticles=False
		UseRevolution=True
		SpinParticles=True
		AutomaticInitialSpawning=False
		UseRandomSubdivision=True
		ResetOnTrigger=True
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-800.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		ColorMultiplierRange=(X=(Min=0.800000,Max=0.800000),Y=(Min=0.800000,Max=0.800000),Z=(Min=0.800000,Max=0.800000))
		MaxParticles=100
		StartLocationRange=(X=(Min=-200.000000,Max=200.000000),Y=(Min=-200.000000,Max=200.000000))
		RevolutionsPerSecondRange=(Y=(Min=0.050000),Z=(Min=0.100000))
		SpinsPerSecondRange=(X=(Max=2.000000))
		StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=20.000000,Max=30.000000),Y=(Min=20.000000,Max=30.000000),Z=(Min=20.000000,Max=30.000000))
		InitialParticlesPerSecond=1000.000000
		Texture=Texture't_effect.Particle.leaf_impact'
		TextureUSubdivisions=4
		TextureVSubdivisions=4
		StartVelocityRange=(X=(Min=-3000.000000,Max=3000.000000),Y=(Min=-3000.000000,Max=3000.000000),Z=(Min=100.000000,Max=2000.000000))
		VelocityLossRange=(X=(Min=2.000000,Max=6.000000),Y=(Min=2.000000,Max=6.000000),Z=(Min=1.000000,Max=1.000000))
	End Object

	Begin Object Class=SpriteEmitter Name=BaseFlash01
		RespawnDeadParticles=False
		SpawnDelayedBySpeedOfSound=True
		AutomaticInitialSpawning=False
		SpawningSound=PTSC_LinearLocal
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		MaxParticles=1
		StartLocationOffset=(Z=150.000000)
		StartSizeRange=(X=(Min=400.000000,Max=400.000000),Y=(Min=400.000000,Max=400.000000),Z=(Min=400.000000,Max=400.000000))
		Sounds(0)=(Sound=Sound'IMPACTS.TANKSHELL_DIRT',Radius=(Min=8000.000000,Max=8000.000000),Volume=(Min=255.000000,Max=255.000000),Probability=(Min=1.000000,Max=1.000000))
		SpawningSoundProbability=(Min=100.000000,Max=100.000000)
		InitialParticlesPerSecond=1000.000000
		Texture=Texture't_effect.Particle.flash_blob_b'
		LifetimeRange=(Min=0.100000,Max=0.100000)
	End Object
	Begin Object Class=SpriteEmitter Name=BaseSmoke01
		UseColorScale=True
		FadeOut=True
		FadeIn=True
		RespawnDeadParticles=False
		SpinParticles=True
		UseSizeScale=True
		UseRegularSizeScale=False
		AutomaticInitialSpawning=False
		UseRandomSubdivision=True
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-400.000000)
		ColorScale(0)=(Color=(B=117,G=138,R=153,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=117,G=138,R=153,A=255))
		Opacity=0.680000
		FadeOutStartTime=0.320000
		FadeInEndTime=0.320000
		MaxParticles=5
		StartSpinRange=(X=(Min=0.400000,Max=0.600000))
		SizeScale(0)=(RelativeSize=1.000000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
		StartSizeRange=(X=(Min=400.000000,Max=400.000000),Y=(Min=400.000000,Max=400.000000),Z=(Min=400.000000,Max=400.000000))
		InitialParticlesPerSecond=1000.000000
		Texture=Texture't_effect.Particle.smoke_lit_a'
		TextureUSubdivisions=2
		TextureVSubdivisions=2
		LifetimeRange=(Min=2.000000,Max=2.000000)
		StartVelocityRange=(X=(Min=-300.000000,Max=300.000000),Y=(Min=-1000.000000,Max=1000.000000),Z=(Min=300.000000,Max=1000.000000))
		VelocityLossRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=4.000000,Max=4.000000))
	End Object

	Begin Object Class=SpriteEmitter Name=SmokeEmitter01
		UseColorScale=True
		FadeOut=True
		FadeIn=True
		RespawnDeadParticles=False
		SpinParticles=True
		UseSizeScale=True
		UseRegularSizeScale=False
		AutomaticInitialSpawning=False
		UseRandomSubdivision=True
		DrawStyle=PTDS_AlphaBlend
		Acceleration=(Z=-400.000000)
		ColorScale(0)=(Color=(B=169,G=183,R=192,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=169,G=183,R=192,A=255))
		Opacity=0.680000
		FadeOutStartTime=0.320000
		FadeInEndTime=0.320000
		MaxParticles=5
		StartSpinRange=(X=(Min=0.400000,Max=0.600000))
		SizeScale(0)=(RelativeSize=1.000000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
		StartSizeRange=(X=(Min=400.000000,Max=400.000000),Y=(Min=400.000000,Max=400.000000),Z=(Min=400.000000,Max=400.000000))
		InitialParticlesPerSecond=1000.000000
		Texture=Texture't_effect.Particle.smoke_lit_a'
		TextureUSubdivisions=2
		TextureVSubdivisions=2
		StartVelocityRange=(X=(Min=-300.000000,Max=300.000000),Y=(Min=-300.000000,Max=300.000000),Z=(Min=300.000000,Max=6000.000000))
		VelocityLossRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=4.000000,Max=4.000000))
	End Object

	Begin Object Class=MeshEmitter Name=TreeChunks01
		StaticMesh=StaticMesh's_gib.hedge_explode_gib.shrub_b'
		UseMaxCollisions=True
		RespawnDeadParticles=False
		SpinParticles=True
		DampRotation=True
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_Regular
		Acceleration=(Z=-2000.000000)
		DampingFactorRange=(X=(Min=0.400000,Max=0.400000),Y=(Min=0.400000,Max=0.400000),Z=(Min=0.400000,Max=0.400000))
		MaxCollisions=(Min=20.000000,Max=20.000000)
		ColorScale(0)=(Color=(B=13,G=13,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		MaxParticles=12
		StartLocationRange=(X=(Min=-400.000000,Max=400.000000),Z=(Max=100.000000))
		SpinsPerSecondRange=(X=(Min=0.100000,Max=0.400000),Y=(Min=0.100000,Max=0.400000),Z=(Min=0.100000,Max=0.400000))
		StartSpinRange=(X=(Min=-1.000000,Max=1.000000),Y=(Min=-1.000000,Max=1.000000),Z=(Min=-1.000000,Max=1.000000))
		RotationDampingFactorRange=(X=(Min=0.050000,Max=0.100000),Y=(Min=0.050000,Max=0.100000),Z=(Min=0.050000,Max=0.100000))
		StartSizeRange=(X=(Min=1.500000,Max=2.000000),Y=(Min=1.500000,Max=2.000000),Z=(Min=1.500000,Max=2.000000))
		InitialParticlesPerSecond=500.000000
		LifetimeRange=(Min=2.000000,Max=2.000000)
		StartVelocityRange=(X=(Min=-500.000000,Max=500.000000),Y=(Min=-300.000000,Max=300.000000),Z=(Max=800.000000))
		VelocityLossRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=1.000000,Max=1.000000))
	End Object

	Begin Object Class=MeshEmitter Name=Chunks01
		StaticMesh=StaticMesh's_gib.hedge_explode_gib.dirt_a'
		UseCollision=True
		UseMaxCollisions=True
		RespawnDeadParticles=False
		SpinParticles=True
		DampRotation=True
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_Regular
		Acceleration=(Z=-2000.000000)
		DampingFactorRange=(X=(Min=0.400000,Max=0.400000),Y=(Min=0.400000,Max=0.400000),Z=(Min=0.400000,Max=0.400000))
		MaxCollisions=(Min=20.000000,Max=20.000000)
		ColorScale(0)=(Color=(B=13,G=13,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		MaxParticles=20
		StartLocationRange=(X=(Min=-300.000000,Max=300.000000),Z=(Max=200.000000))
		SpinsPerSecondRange=(X=(Min=0.300000,Max=1.000000),Y=(Min=0.300000,Max=1.000000),Z=(Min=0.300000,Max=1.000000))
		StartSpinRange=(X=(Min=-1.000000,Max=1.000000),Y=(Min=-1.000000,Max=1.000000),Z=(Min=-1.000000,Max=1.000000))
		RotationDampingFactorRange=(X=(Min=0.050000,Max=0.100000),Y=(Min=0.050000,Max=0.100000),Z=(Min=0.050000,Max=0.100000))
		StartSizeRange=(X=(Min=0.200000,Max=0.500000),Y=(Min=0.200000,Max=0.500000),Z=(Min=0.200000,Max=0.500000))
		InitialParticlesPerSecond=500.000000
		LifetimeRange=(Min=8.000000,Max=8.000000)
		StartVelocityRange=(X=(Min=-1000.000000,Max=1000.000000),Y=(Min=-1000.000000,Max=1000.000000),Z=(Min=-2000.000000,Max=2000.000000))
		VelocityLossRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=1.000000,Max=1.000000),Z=(Min=1.000000,Max=1.000000))
	End Object

    Emitters(0)=SpriteEmitter'LeavesEmitter01'
	Emitters(1)=SpriteEmitter'BaseFlash01'
    Emitters(2)=SpriteEmitter'BaseSmoke01'
    Emitters(3)=SpriteEmitter'SmokeEmitter01'
    Emitters(4)=MeshEmitter'TreeChunks01'
    Emitters(5)=MeshEmitter'Chunks01'

    bUnlit=False

	bDeleteSimple=true
	AutoDestroy=true
	bNoDelete=false
	bStatic=false
}
