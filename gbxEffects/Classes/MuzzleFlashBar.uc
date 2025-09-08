//*********************************************************
// MuzzleFlashBar.uc
//
// Author: Neil Johnson
// 3/28/2003
//
// Implements the muzzle flash for the jeep-mounted machinegun
// when in 3rd-person view.
//
//*********************************************************

class MuzzleFlashBar extends gbxMuzzleFlash;

#exec OBJ LOAD FILE=..\texture\t_effect.utx



//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter115
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.10000
       FadeOutStartTime=0.130000
       FadeOut=True
       FadeInEndTime=0.040000
       FadeIn=True
       MaxParticles=3
       RespawnDeadParticles=False
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=10.000000)
       SpinParticles=True
       SpinsPerSecondRange=(X=(Max=0.100000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=0.300000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=0.600000)
       StartSizeRange=(X=(Min=50.000000,Max=80.000000),Y=(Min=50.000000,Max=80.000000),Z=(Min=50.000000,Max=80.000000))
       UniformSize=True
       InitialParticlesPerSecond=10000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       SubdivisionEnd=3
       UseRandomSubdivision=True
       LifetimeRange=(Min=0.400000,Max=0.600000)
       InitialDelayRange=(Min=0.080000,Max=0.080000)
       StartVelocityRange=(X=(Max=20.000000),Y=(Max=20.000000),Z=(Max=60.000000))
       VelocityLossRange=(X=(Min=2.000000,Max=2.000000),Y=(Min=2.000000,Max=2.000000),Z=(Min=2.000000,Max=2.000000))
	   ResetOnTrigger=true
	   TriggerDisabled=false
	End Object
	Emitters(0)=SpriteEmitter'SpriteEmitter115'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter116
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.920000
       FadeOutStartTime=0.090000
       MaxParticles=1
       RespawnDeadParticles=False
       AutoDestroy=false
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=2.000000)
       SpinParticles=True
       SpinsPerSecondRange=(X=(Max=1.000000))
       StartSpinRange=(X=(Max=1.000000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=0.500000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.000000)
       StartSizeRange=(X=(Min=10.000000,Max=20.000000),Y=(Min=10.000000,Max=20.000000),Z=(Min=10.000000,Max=20.000000))
       UniformSize=True
       InitialParticlesPerSecond=10000.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.particle.flash_blob_m1'
       LifetimeRange=(Min=0.070000,Max=0.090000)
	   ResetOnTrigger=true
	   TriggerDisabled=false
	   MustTickOnce=true
	   CoordinateSystem=PTCS_Relative
	End Object
	Emitters(1)=SpriteEmitter'SpriteEmitter116'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter117
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.100000
       FadeOutStartTime=0.090000
       MaxParticles=1
       RespawnDeadParticles=False
       AutoDestroy=false
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=2.000000)
       SpinParticles=True
       SpinsPerSecondRange=(X=(Max=1.000000))
       StartSpinRange=(X=(Max=1.000000))
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=0.500000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.000000)
       UniformSize=True
       InitialParticlesPerSecond=10000.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.particle.flash_blob_b'
       LifetimeRange=(Min=0.070000,Max=0.090000)
	   ResetOnTrigger=true
	   TriggerDisabled=false
	   MustTickOnce=true
	   CoordinateSystem=PTCS_Relative
	End Object
	Emitters(2)=SpriteEmitter'SpriteEmitter117'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter118
       UseDirectionAs=PTDU_Up
       Acceleration=(Z=-1000.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=0.056000
       FadeOut=True
       MaxParticles=5
       RespawnDeadParticles=False
       AutoDestroy=false
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=2.000000)
       UseRotationFrom=PTRS_Actor
       StartSizeRange=(X=(Min=2.000000,Max=5.000000),Y=(Min=5.000000,Max=10.000000),Z=(Min=2.000000,Max=5.000000))
       InitialParticlesPerSecond=100.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_Brighten
       Texture=Texture't_effect.particle.tracer_us'
       LifetimeRange=(Min=0.010000,Max=0.150000)
		StartVelocityRange=(X=(Min=-500.000000,Max=-150.000000),Y=(Min=-60.000000,Max=60.000000),Z=(Min=-60.000000,Max=60.000000))
		ResetOnTrigger=true
		TriggerDisabled=false
	   MustTickOnce=true
	   CoordinateSystem=PTCS_Relative
	End Object
	Emitters(3)=SpriteEmitter'SpriteEmitter118'

   DrawScale=0.050000

    bLightChanged=True
    bSelected=True
    bUnlit=True
    //bHardAttach=false // GBX:naj - modified 8/6/03
}
