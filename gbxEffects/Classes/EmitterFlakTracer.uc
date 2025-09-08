//*********************************************************
// EmitterBulletTracerGerman.uc
//
// (c) 2001, Epic Games, Inc - All Rights Reserved
//
//*********************************************************

class EmitterFlakTracer extends Emitter
	poolable( 0, 10 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx

//---------------------------------------------------------
//	InitializeTracer
//---------------------------------------------------------
function PostNetBeginPlay()
{
	bAlphaFogable=false;
	bIgnoreFarPlane=true;
}

defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SpriteEmitter690
		Acceleration=(Z=-4000.000000)
		ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
		StartSizeRange=(X=(Min=400.000000,Max=400.000000),Y=(Min=700.000000,Max=700.000000),Z=(Min=200.000000,Max=200.000000))
		AutomaticInitialSpawning=False
		InitialParticlesPerSecond=5.0
		UseRotationFrom=PTRS_Actor
		FadeOutStartTime=3.240000
        FadeOut=True
		UseDirectionAs=PTDU_Up
		StartLocationShape=PTLS_Sphere
		StartLocationOffset=(X=200.000000)
		RespawnDeadParticles=False
		Texture=Texture't_effect.Particle.tracer_de'		
		StartVelocityRange=(X=(Min=30000.000000,Max=30000.000000))
		MaxAbsVelocity=(X=30000.000000,Y=30000.000000,Z=30000.000000)
		MaxParticles=1.0
		Disabled=True
		AutoDestroy=true
	End Object
	Emitters(0)=SpriteEmitter'SpriteEmitter690' 

	bDeleteSimple=true
	Autodestroy=true
	bNoDelete=false
	bStatic=false
	bLightChanged=True
}
