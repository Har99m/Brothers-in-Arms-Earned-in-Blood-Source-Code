//=============================================================================
// Muzzle flash effect for the German MG42 machine gun.
//
// Author: Neil Johnson, Gearbox Software.
//=============================================================================
class MuzzleFlashMG42_ extends gbxMuzzleFlash
	poolable( 12, 0 );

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
	Emitters[1].Trigger();
	Emitters[1].Trigger();
	//Emitters[2].Trigger();
	//Emitters[3].Trigger();
	//Emitters[4].Trigger();
	//Emitters[5].Trigger();
	//Emitters[6].Trigger();
}

//---------------------------------------------------------
//	HideMuzzleFlash
//---------------------------------------------------------
function HideMuzzleFlash()
{	
}

//---------------------------------------------------------
//	FireButtonPressed
//---------------------------------------------------------
function FireButtonPressed()
{
	Emitters[0].Trigger();
	Emitters[0].Trigger();
	Emitters[0].bSuspendSpawning = false;
}

//---------------------------------------------------------
//	FireButtonReleased
//---------------------------------------------------------
function FireButtonReleased()
{
	Emitters[0].bSuspendSpawning = true;
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	Begin Object Class=SpriteEmitter Name=SpriteEmitter141
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        Opacity=0.130000
        FadeOutStartTime=0.260000
        FadeOut=True
        FadeInEndTime=0.040000
        FadeIn=True
        //MaxParticles=1
		MaxParticles=10	//naj
        //RespawnDeadParticles=False
		RespawnDeadParticles=true
		StartLocationRange=(X=(Min=-70.000000),Y=(Min=-5.000000,Max=5.000000),Z=(Min=-5.000000,Max=5.000000))
        SphereRadiusRange=(Max=10.000000)
        SpinParticles=True
        SpinsPerSecondRange=(X=(Max=0.100000))
        StartSpinRange=(X=(Min=0.400000,Max=0.600000))
        UseSizeScale=True
        UseRegularSizeScale=False
        SizeScale(0)=(RelativeSize=0.300000)
        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=0.600000)
		StartSizeRange=(X=(Min=40.000000,Max=80.000000),Y=(Min=40.000000,Max=80.000000),Z=(Min=40.000000,Max=80.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=true
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.particle.smoke_lit_a'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        SubdivisionEnd=3
        UseRandomSubdivision=True
        LifetimeRange=(Min=0.500000,Max=1.500000)
        InitialDelayRange=(Min=0.080000,Max=0.080000)
		StartVelocityRange=(X=(Max=20.000000),Y=(Max=20.000000),Z=(Max=60.000000))
		VelocityLossRange=(X=(Min=2.000000,Max=2.000000),Y=(Min=2.000000,Max=2.000000),Z=(Min=2.000000,Max=2.000000))
		ResetOnTrigger=true
    End Object
    Emitters(0)=SpriteEmitter'SpriteEmitter141'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter142
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
		ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
        MaxParticles=1
        RespawnDeadParticles=False
		//RespawnDeadParticles=True	//naj
		UseRotationFrom=PTRS_Actor	//naj
		//RotationOffset=(Pitch=32768,Yaw=0,Roll=0) //naj
        StartLocationOffset=(X=-15.000000)
		//StartLocationRange=(X=(Min=-3.000000),Y=(Min=-3.000000,Max=3.000000),Z=(Min=-3.000000,Max=3.000000))
		StartLocationRange=(X=(Min=3.000000),Y=(Min=-3.000000,Max=3.000000))
        SphereRadiusRange=(Max=2.000000)
        SpinParticles=True
        StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=18.000000,Max=30.000000),Y=(Min=18.000000,Max=30.000000),Z=(Min=18.000000,Max=30.000000))
        UniformSize=True
        InitialParticlesPerSecond=1000.000000
        AutomaticInitialSpawning=False
        Texture=Texture't_effect.particle.flash_blob_a'
        LifetimeRange=(Min=0.050000,Max=0.050000)
		ResetOnTrigger=true	//naj
		MustTickOnce=true
    End Object
    Emitters(1)=SpriteEmitter'SpriteEmitter142'

    bLightChanged=True
    DrawScale=0.050000
    bUnlit=True

	bNoDelete=false
	bStatic=false
	bHardAttach=true
}
