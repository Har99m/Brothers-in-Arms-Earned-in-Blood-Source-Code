//*********************************************************
// EmitterBulletTracerGeneric.uc
//
//*********************************************************
class EmitterRain extends Emitter;

#exec OBJ LOAD FILE=..\texture\t_effect.utx

const MaxParticlesPerSecond = 300.0;
const InitialIntensity = 0.5;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	Emitters[0].ParticlesPerSecond = MaxParticlesPerSecond * InitialIntensity;
	Emitters[0].InitialParticlesPerSecond = MaxParticlesPerSecond * InitialIntensity;
}

function AdjustRainIntensity( float modifier )
{
	modifier = FClamp( modifier, 0.0, 1.0 );
	Emitters[0].ParticlesPerSecond = MaxParticlesPerSecond * modifier;
	Emitters[0].InitialParticlesPerSecond = MaxParticlesPerSecond * modifier;
}

defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SpriteEmitter28
		UseCollision=false
		UseCollisionOnce=true
		CollisionDistTest=5000
		CoordinateSystem=PTCS_Independant
		DampingFactorRange=(X=(Min=0,Max=0),Y=(Min=0,Max=0),Z=(Min=0,Max=0))
		UseDirectionAs=PTDU_Up
		UseRotationFrom=PTRS_Offset
		UseColorScale=False
		MaxParticles=300
		UniformSize=False
		StartSizeRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=25.000000,Max=75.000000))
		Texture=Texture't_effect.particle.tracer_whizz'
		LifetimeRange=(Min=1.00000,Max=1.000000)
		StartVelocityRange=(X=(Min=0.000000,Max=0.000000),Y=(Min=0.000000,Max=0.000000),Z=(Min=-3096.000000,Max=-6000.000000))
		StartLocationRange=(X=(Min=-768.000000,Max=768.000000),Y=(Min=-768.000000,Max=768.000000),Z=(Max=0.000000))
		StartLocationOffset=(Z=3096.000000)
		RotationNormal=(X=0.00000,Y=0.00000,Z=1.00000)
		SecondsBeforeInactive=0
		RespawnDeadParticles=false
        ParticlesPerSecond=150.000000
        InitialParticlesPerSecond=150.000000
		AutomaticInitialSpawning=true
		DrawStyle=PTDS_AlphaBlend
		Opacity=0.25
    End Object

    Emitters=(SpriteEmitter'SpriteEmitter28')
	AutoReset=true
	AutoDestroy=false
	bStatic=false
	bNoDelete=false
	bHardAttach=true
	DrawScale=0.120000
}
