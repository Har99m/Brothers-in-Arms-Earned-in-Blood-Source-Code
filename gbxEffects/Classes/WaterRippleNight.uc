//=============================================================================
// WaterRipple
//		Ripple spawned from a character standing in water.
//
// Author: Jeramy Cooke, Brian Burleson, Gearbox Software.
//=============================================================================
class WaterRippleNight extends Emitter;

#exec OBJ LOAD FILE=..\texture\t_effect.utx


function PostBeginPlay()
{	
	Super.PostBeginPlay();	
	Emitters[0].bSuspendSpawning = true;	
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Begin Object Class=SpriteEmitter Name=WaterRippleNight330
		UseDirectionAs=PTDU_Normal
		FadeOut=True
		SpinParticles=True
		UseSizeScale=True
		UseRegularSizeScale=False
		UniformSize=True
		AutomaticInitialSpawning=False
		DrawStyle=PTDS_AlphaBlend
		UseColorScale=True
		ColorScale(0)=(Color=(B=128,G=128,R=128,A=223))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=160,G=160,R=160,A=225))
		Opacity=0.240000
		FadeOutStartTime=0.260000
		MaxParticles=8
		StartLocationOffset=(Z=1.000000)
		StartLocationRange=(X=(Min=-5.000000,Max=5.000000),Y=(Min=-5.000000,Max=5.000000))
		StartSpinRange=(X=(Max=1.000000))
		SizeScale(0)=(RelativeSize=0.300000)
		SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.500000)
		StartSizeRange=(X=(Min=60.000000),Y=(Min=60.000000),Z=(Min=60.000000))
		InitialParticlesPerSecond=6.000000
		Texture=Texture't_effect.Particle.water_ripple'
		LifetimeRange=(Min=1.500000,Max=1.500000)
		SecondsBeforeInactive=0.0
		AutoReset=false
	End Object
	Emitters(0)=SpriteEmitter'WaterRippleNight330'

	bLightChanged=true
	bNoDelete=false
	bStatic=false
	RemoteRole=ROLE_None
}

