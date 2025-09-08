//*********************************************************
// EmitterBulletTracerGerman.uc
//
// (c) 2001, Epic Games, Inc - All Rights Reserved
//
//*********************************************************

class EmitterBulletTracerGerman extends gbxBulletTracer;

#exec OBJ LOAD FILE=..\texture\t_effect.utx



defaultproperties
{

	Begin Object Class=SpriteEmitter Name=SpriteEmitter24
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
		StartSizeRange=(X=(Min=3.000000,Max=6.000000),Y=(Min=150.000000,Max=150.000000))
		Texture=Texture't_effect.particle.tracer_de'
		LifetimeRange=(Min=0.50000,Max=2.000000)
		//StartVelocityRange=(X=(Min=10000.000000,Max=10000.000000),Y=(Min=0.000000,Max=0.000000),Z=(Min=0.000000,Max=0.000000))
		StartVelocityRange=(X=(Min=7500.000000,Max=7500.000000),Y=(Min=0.000000,Max=0.000000),Z=(Min=0.000000,Max=0.000000))
		SecondsBeforeInactive=0
		RespawnDeadParticles=false
        ParticlesPerSecond=0.000000
        InitialParticlesPerSecond=0.000000
		AutomaticInitialSpawning=False
		//DrawStyle=PTDS_AlphaBlend
    End Object

    Emitters=(SpriteEmitter'SpriteEmitter24')

	DrawScale=0.120000
}
