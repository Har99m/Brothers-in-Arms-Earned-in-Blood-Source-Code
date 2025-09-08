class MuzzleFlashFlakvierling extends gbxMuzzleFlash
	poolable( 21, 0 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx

//---------------------------------------------------------
//	InitializeMuzzleFlash
//---------------------------------------------------------
function InitializeMuzzleFlash()
{
	Emitters[0].Trigger();
	Emitters[0].bSuspendSpawning = true;
}

//---------------------------------------------------------
//	ShowMuzzleFlash
//---------------------------------------------------------
function ShowMuzzleFlash()
{
	//Only trigger the non smoke effects.
	Emitters[0].bSuspendSpawning = false;
	Emitters[1].Trigger();
	Emitters[2].Trigger();
	Emitters[3].Trigger();
}


//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
  Begin Object Class=SpriteEmitter Name=SpriteEmitter392
      FadeOut=True
      FadeIn=True
      SpinParticles=True
      UseSizeScale=True
      UseRegularSizeScale=False
      AutomaticInitialSpawning=False
      BlendBetweenSubdivisions=True
      DrawStyle=PTDS_AlphaBlend
      Acceleration=(Z=-20.000000)
      ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
      ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
      Opacity=0.630000
      FadeOutStartTime=1.440000
      FadeInEndTime=0.960000
      StartLocationOffset=(X=60.000000,Z=10.000000)
      SpinsPerSecondRange=(X=(Min=0.050000,Max=0.100000))
      StartSpinRange=(X=(Min=0.400000,Max=0.600000))
      SizeScale(0)=(RelativeSize=1.000000)
      SizeScale(1)=(RelativeTime=1.000000,RelativeSize=2.000000)
      StartSizeRange=(X=(Min=50.000000,Max=70.000000),Y=(Min=50.000000,Max=70.000000),Z=(Min=50.000000,Max=70.000000))
      InitialParticlesPerSecond=2.000000
      Texture=Texture't_effect.Particle.smoke_fade'
      TextureUSubdivisions=2
      TextureVSubdivisions=2
      LifetimeRange=(Min=2.000000,Max=4.000000)
      StartVelocityRange=(Z=(Min=30.000000,Max=60.000000))
  End Object
  Emitters(0)=SpriteEmitter'SpriteEmitter392' 


  Begin Object Class=BeamEmitter Name=BeamEmitter390
      BeamDistanceRange=(Min=400.000000,Max=1800.000000)
      DetermineEndPointBy=PTEP_Distance
      RespawnDeadParticles=False
      AutomaticInitialSpawning=False
      UseRotationFrom=PTRS_Actor
      ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
      ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
      MaxParticles=1
      StartLocationOffset=(X=-80.000000)
      StartLocationRange=(Z=(Min=-5.000000,Max=5.000000))
      StartSizeRange=(X=(Min=80.000000,Max=120.000000),Y=(Min=80.000000,Max=120.000000),Z=(Min=80.000000,Max=120.000000))
      InitialParticlesPerSecond=1000.000000
      Texture=Texture't_effect.Particle.flash_spike_a'
      LifetimeRange=(Min=0.100000,Max=0.100000)
      InitialDelayRange=(Min=0.050000,Max=0.050000)
      StartVelocityRange=(X=(Min=1.000000,Max=2000.000000))
      ResetOnTrigger=true
	  TriggerDisabled=false
  End Object
  Emitters(1)=BeamEmitter'BeamEmitter390'

  Begin Object Class=SpriteEmitter Name=SpriteEmitter391
      RespawnDeadParticles=False
      SpinParticles=True
      AutomaticInitialSpawning=False
      UseRotationFrom=PTRS_Actor
      ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
      ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
      Opacity=0.610000
      MaxParticles=1    
      StartLocationOffset=(X=100.000000)
      StartSpinRange=(X=(Max=1.000000))
      StartSizeRange=(X=(Min=200.000000,Max=250.000000),Y=(Min=200.000000,Max=250.000000),Z=(Min=200.000000,Max=250.000000))
      InitialParticlesPerSecond=1000.000000
      Texture=Texture't_effect.Particle.flash_blob_b'
      LifetimeRange=(Min=0.100000,Max=0.100000)
	  ResetOnTrigger=true
	  TriggerDisabled=false
  End Object
  Emitters(2)=SpriteEmitter'SpriteEmitter391'



  Begin Object Class=SpriteEmitter Name=SpriteEmitter393
      UseDirectionAs=PTDU_Up
      FadeOut=True
      RespawnDeadParticles=False
      SpinParticles=True
      AutomaticInitialSpawning=False
      UseRotationFrom=PTRS_Actor
      StartLocationShape=PTLS_Sphere
      Acceleration=(Z=-1000.000000)
      ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
      ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
      FadeOutStartTime=0.015000
      StartLocationOffset=(X=40.000000)
      SphereRadiusRange=(Max=20.000000)
      StartSizeRange=(X=(Min=30.000000,Max=70.000000),Y=(Min=80.000000,Max=140.000000))
      InitialParticlesPerSecond=100.000000
      Texture=Texture't_effect.Particle.tracer_us'
      LifetimeRange=(Min=0.100000,Max=0.400000)
      StartVelocityRange=(X=(Min=500.000000,Max=2000.000000),Y=(Min=-200.000000,Max=200.000000),Z=(Min=-200.000000,Max=500.000000))
      ResetOnTrigger=true
	  TriggerDisabled=false
  End Object
  Emitters(3)=SpriteEmitter'SpriteEmitter393'

  bLightChanged=True
  bDirectional=True
  DrawScale=0.300000
  bUnlit=True


	bNoDelete=false
	bStatic=false
    //bHardAttach=false // GBX:naj - modified 8/6/03
}
