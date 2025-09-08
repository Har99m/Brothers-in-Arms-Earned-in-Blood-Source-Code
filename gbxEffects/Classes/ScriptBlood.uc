class ScriptBlood extends Emitter
	poolable( 0, 20 );

defaultproperties
{
    Begin Object Class=SpriteEmitter Name=SpriteEmitter222
        Acceleration=(Z=-600.000000)
        UseCollision=True
		DampingFactorRange=(X=(Min=0.000000,Max=0.000000),Y=(Min=0.000000,Max=0.000000),Z=(Min=0.000000,Max=0.000000))
        UseMaxCollisions=True
        MaxCollisions=(Min=2.000000,Max=2.000000)
        SpawnFromOtherEmitter=1
        SpawnAmount=1
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		ColorMultiplierRange=(X=(Min=0.500000),Y=(Min=0.500000),Z=(Min=0.500000))
        MaxParticles=40
        RespawnDeadParticles=False
        UseRotationFrom=PTRS_Actor
        SpinParticles=True
        StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=5.000000,Max=10.000000),Y=(Min=5.000000,Max=10.000000),Z=(Min=5.000000,Max=10.000000))
        InitialParticlesPerSecond=200.000000
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.Particle.blood_bits'
        TextureUSubdivisions=4
        TextureVSubdivisions=4
        BlendBetweenSubdivisions=True
		StartVelocityRange=(X=(Min=150.000000,Max=200.000000),Y=(Max=10.000000),Z=(Max=10.000000))
        StartVelocityRadialRange=(Max=20.000000)
        AutoDestroy=true
    End Object
    Emitters(0)=SpriteEmitter'SpriteEmitter222'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter223
        UseDirectionAs=PTDU_Normal
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		ColorMultiplierRange=(X=(Min=0.100000,Max=0.800000),Y=(Min=0.100000,Max=0.800000),Z=(Min=0.100000,Max=0.800000))
        Opacity=0.700000
        MaxParticles=40
        RespawnDeadParticles=False
        SpinParticles=True
        StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=5.000000,Max=50.000000),Y=(Min=5.000000,Max=50.000000),Z=(Min=5.000000,Max=50.000000))
        AutomaticInitialSpawning=False
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.Particle.blood_spray'
        LifetimeRange=(Min=40.000000,Max=40.000000)
        AutoDestroy=true
    End Object
    Emitters(1)=SpriteEmitter'SpriteEmitter223'

    bLightChanged=True
    DrawScale=0.100000

	bDeleteSimple=true
	AutoDestroy=true
	bNoDelete=false
	bStatic=false
}
