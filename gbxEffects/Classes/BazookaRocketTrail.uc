// ====================================================================
// ====================================================================

class BazookaRocketTrail extends Emitter;

function ShutdownTrail()
{
	Emitters[0].AutomaticInitialSpawning=False;
	Emitters[0].RespawnDeadParticles=false;
	Emitters[1].AutomaticInitialSpawning=False;
	Emitters[1].RespawnDeadParticles=false;
	Emitters[1].ParticlesPerSecond=0;
	AutoReset=False;
	AutoDestroy=True;
}

defaultproperties
{
    Begin Object Class=SpriteEmitter Name=SpriteEmitter21
        UseColorScale=True
        ColorScale(0)=(Color=(B=128,G=128,R=128))
        ColorScale(1)=(RelativeTime=2.000000,Color=(B=20,G=20,R=20))
        FadeOutStartTime=1.000000
        FadeOut=True
        FadeInEndTime=0.250000
        FadeIn=True
        MaxParticles=25
        SpinParticles=True
		SpinsPerSecondRange=(X=(Min=0.200000,Max=0.200000),Y=(Min=0.050000,Max=0.050000),Z=(Min=0.050000,Max=0.050000))

//        UseSizeScale=True
//        UseRegularSizeScale=False
//        SizeScale(0)=(RelativeSize=0.250000)
//        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=0.500000)
		UniformSize=False
		StartSizeRange=(X=(Min=40.000000,Max=40.000000),Y=(Min=500.000000,Max=500.000000))

        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_effect.Particle.smoke_a'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        BlendBetweenSubdivisions=True
        LifetimeRange=(Min=2.000000,Max=2.000000)

//		UseDirectionAs=PTDU_Up
//		UseRotationFrom=PTRS_Offset
//		GetVelocityDirectionFrom=PTVD_StartPositionAndOwner
//		StartVelocityRange=(X=(Min=1000.000000,Max=1000.000000),Y=(Min=0.000000,Max=0.000000),Z=(Min=0.000000,Max=0.000000))

		SecondsBeforeInactive=0
        Name="SpriteEmitter21"
    End Object
    Begin Object Class=SpriteEmitter Name=SpriteEmitter22
        UseColorScale=True
        ColorScale(0)=(Color=(B=2,G=184,R=253))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=5,G=228,R=228))
        FadeOutStartTime=-0.050000
        FadeOut=True
        MaxParticles=15
		ParticlesPerSecond=90
        SpinParticles=True
        SpinCCWorCW=(X=0.250000,Y=0.250000,Z=0.250000)
		SpinsPerSecondRange=(X=(Min=0.120000,Max=0.120000),Y=(Min=0.120000,Max=0.120000))
        UseSizeScale=True
        UseRegularSizeScale=False
        SizeScale(0)=(RelativeSize=0.100000)
        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=0.400000)
        DrawStyle=PTDS_Brighten
        Texture=Texture't_effect.Particle.fire_ball_anim'
        TextureUSubdivisions=2
        TextureVSubdivisions=2
        BlendBetweenSubdivisions=True
        LifetimeRange=(Min=0.2500,Max=0.25000)
		RespawnDeadParticles=true
		AlphaTest=false
		SecondsBeforeInactive=0
        Name="SpriteEmitter22"
    End Object
    bDynamicLight=True
	AutoReset=True
	AutoDestroy=False
	Emitters=(SpriteEmitter'SpriteEmitter21',SpriteEmitter'SpriteEmitter22')	
	bNoDelete=False
	Physics=PHYS_Trailer
	bTrailerSameRotation=true
}
