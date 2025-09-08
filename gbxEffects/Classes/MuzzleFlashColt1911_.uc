//*********************************************************
// MuzzleFlashColt1911_.uc
//
// Author: Neil Johnson
// 3/28/2003
//
// Implements the muzzle flash for the jeep-mounted machinegun
// when in 3rd-person view.
//
//*********************************************************

class MuzzleFlashColt1911_ extends gbxMuzzleFlash
	poolable( 12, 0 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx



//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter128
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.240000
       FadeOutStartTime=0.260000
       FadeOut=True
       FadeInEndTime=0.040000
       FadeIn=True
       MaxParticles=3
       RespawnDeadParticles=False
       AutoDestroy=false
       StartLocationShape=PTLS_Sphere
       SphereRadiusRange=(Max=10.000000)
       SpinParticles=True
       SpinsPerSecondRange=(X=(Max=0.100000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=0.300000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=0.600000)
       StartSizeRange=(X=(Min=30.000000,Max=40.000000),Y=(Min=30.000000,Max=40.000000),Z=(Min=30.000000,Max=40.000000))
       UniformSize=True
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       SubdivisionEnd=3
       UseRandomSubdivision=True
       LifetimeRange=(Min=0.800000,Max=1.200000)
       InitialDelayRange=(Min=0.080000,Max=0.080000)
       StartVelocityRange=(X=(Max=20.000000),Y=(Max=20.000000),Z=(Max=60.000000))
       VelocityLossRange=(X=(Min=2.000000,Max=2.000000),Y=(Min=2.000000,Max=2.000000),Z=(Min=2.000000,Max=2.000000))
   	   ResetOnTrigger=true
	   TriggerDisabled=false
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter128'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter129
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.890000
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
       Texture=Texture't_effect.particle.flash_blob_b'
       LifetimeRange=(Min=0.070000,Max=0.090000)
   	   ResetOnTrigger=true
	   TriggerDisabled=false
	   MustTickOnce=true
	   CoordinateSystem=PTCS_Relative
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter129'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter130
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
       StartSizeRange=(X=(Min=30.000000,Max=50.000000),Y=(Min=30.000000,Max=50.000000),Z=(Min=30.000000,Max=50.000000))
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
   Emitters(2)=SpriteEmitter'SpriteEmitter130'

   DrawScale=0.050000

    bLightChanged=True
    bSelected=True
    bUnlit=True
    //bHardAttach=false // GBX:naj - modified 8/6/03
}
