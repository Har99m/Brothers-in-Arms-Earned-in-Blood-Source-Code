//*********************************************************
// MuzzleFlashThompson.uc
//
// Author: Neil Johnson
// 3/28/2003
//
// Implements the muzzle flash for the jeep-mounted machinegun
// when in 3rd-person view.
//
//*********************************************************

class MuzzleFlashThompson extends gbxMuzzleFlash
	poolable( 12, 0 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx


//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter175
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.110000
       FadeOutStartTime=0.260000
	   UseRotationFrom=PTRS_Actor
       FadeOut=True
       FadeInEndTime=0.040000
       FadeIn=True
       MaxParticles=2
       RespawnDeadParticles=False
       AutoDestroy=false
       StartLocationRange=(X=(Min=10.000000,Max=10.000000),Y=(Min=-5.000000,Max=5.000000),Z=(Min=-5.000000,Max=5.000000))
       SphereRadiusRange=(Max=10.000000)
       SpinParticles=True
       SpinsPerSecondRange=(X=(Max=0.100000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=0.300000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=0.600000)
       StartSizeRange=(X=(Min=20.000000,Max=50.000000),Y=(Min=20.000000,Max=50.000000),Z=(Min=20.000000,Max=50.000000))
       UniformSize=True
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       SubdivisionEnd=3
       UseRandomSubdivision=True
       LifetimeRange=(Min=0.500000,Max=0.800000)
       InitialDelayRange=(Min=0.080000,Max=0.080000)
       StartVelocityRange=(X=(Max=20.000000),Y=(Max=20.000000),Z=(Max=60.000000))
       VelocityLossRange=(X=(Min=2.000000,Max=2.000000),Y=(Min=2.000000,Max=2.000000),Z=(Min=2.000000,Max=2.000000))
	   ResetOnTrigger=true
	   TriggerDisabled=false
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter175'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter176
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.600000
       MaxParticles=1
       RespawnDeadParticles=False
       AutoDestroy=false
       StartLocationOffset=(X=15.000000)
       StartLocationRange=(X=(Min=-2.000000),Y=(Min=-2.000000,Max=2.000000),Z=(Min=-2.000000,Max=2.000000))
       SphereRadiusRange=(Max=2.000000)
       SpinParticles=True
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=15.000000,Max=20.000000),Y=(Min=15.000000,Max=20.000000),Z=(Min=15.000000,Max=20.000000))
       UniformSize=True
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.particle.flash_blob_a'
       LifetimeRange=(Min=0.100000,Max=0.100000)
       ResetOnTrigger=true
	   TriggerDisabled=false
	   MustTickOnce=true
	   UseRotationFrom=PTRS_Actor
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter176'

   Begin Object Class=BeamEmitter Name=BeamEmitter95
       BeamDistanceRange=(Min=-60.000000,Max=-80.000000)
       UseRotationFrom=PTRS_Actor
	   DetermineEndPointBy=PTEP_Distance
       LowFrequencyPoints=2
       HighFrequencyPoints=2
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.600000
       MaxParticles=1
       RespawnDeadParticles=False
       AutoDestroy=false
       StartLocationRange=(X=(Min=-20.000000,Max=-20.000000))
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=5.000000)
       UseSizeScale=True
       UseRegularSizeScale=False
       StartSizeRange=(X=(Min=15.000000,Max=20.000000),Y=(Min=15.000000,Max=20.000000),Z=(Min=15.000000,Max=20.000000))
       UniformSize=True
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       Texture=Texture't_effect.particle.flash_spike_a'
       LifetimeRange=(Min=0.100000,Max=0.100000)
       StartVelocityRange=(X=(Min=-10.000000,Max=-10.000000))
       ResetOnTrigger=true
	   TriggerDisabled=false
	   MustTickOnce=true
   End Object
   Emitters(2)=BeamEmitter'BeamEmitter95'

   DrawScale=0.050000

    bLightChanged=True
    bSelected=True
    bUnlit=True
    //bHardAttach=false // GBX:naj - modified 8/6/03
}
