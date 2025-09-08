//*********************************************************
// EmitterBulletTracerGeneric.uc
//
//*********************************************************
class EmitterBulletTracerGeneric extends gbxBulletTracer;

#exec OBJ LOAD FILE=..\texture\t_effect.utx



defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SpriteEmitter23
		UseCollision=false
		UseCollisionOnce=true
		CollisionDistTest=15000
		//CoordinateSystem=PTCS_Independant
		DampingFactorRange=(X=(Min=0,Max=0),Y=(Min=0,Max=0),Z=(Min=0,Max=0))
		UseDirectionAs=PTDU_Up
		UseRotationFrom=PTRS_Offset
		UseColorScale=False
		MaxParticles=1
		UniformSize=False
		StartSizeRange=(X=(Min=1.000000,Max=1.000000),Y=(Min=300.000000,Max=300.000000))
		Texture=Texture't_effect.particle.tracer_whizz'
		LifetimeRange=(Min=0.50000,Max=2.000000)
		//StartVelocityRange=(X=(Min=12000.000000,Max=12000.000000),Y=(Min=0.000000,Max=0.000000),Z=(Min=0.000000,Max=0.000000))
		StartVelocityRange=(X=(Min=7500.000000,Max=7500.000000),Y=(Min=0.000000,Max=0.000000),Z=(Min=0.000000,Max=0.000000))
		SecondsBeforeInactive=0
		RespawnDeadParticles=false
        ParticlesPerSecond=0.000000
        InitialParticlesPerSecond=0.000000
		AutomaticInitialSpawning=false
		DrawStyle=PTDS_AlphaBlend
    End Object

    Emitters=(SpriteEmitter'SpriteEmitter23')

	DrawScale=0.120000
}
