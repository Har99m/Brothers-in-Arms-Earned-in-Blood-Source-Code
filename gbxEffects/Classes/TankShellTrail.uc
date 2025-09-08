// ====================================================================
// ====================================================================

class TankShellTrail extends Emitter;

defaultproperties
{
    Begin Object Class=SpriteEmitter Name=SpriteEmitter34
        UseColorScale=True
        ColorScale(0)=(Color=(B=196,G=213,R=217))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=89,G=108,R=108))
        FadeOutStartTime=1.000000
        FadeOut=True
        FadeInEndTime=0.500000
        FadeIn=True
        MaxParticles=25
        SpinParticles=True
		SpinsPerSecondRange=(X=(Min=0.200000,Max=0.200000),Y=(Min=0.050000,Max=0.050000),Z=(Min=0.050000,Max=0.050000))
        UseSizeScale=True
        UseRegularSizeScale=False
        SizeScale(0)=(RelativeSize=0.250000)
        SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.000000)
        DrawStyle=PTDS_AlphaBlend
        Texture=Texture't_ext_vehicle.car.peugeot_203'
        TextureUSubdivisions=3
        TextureVSubdivisions=3
        BlendBetweenSubdivisions=True
//        LifetimeRange=(Min=1.000000,Max=1.000000)
        LifetimeRange=(Min=4.000000,Max=4.000000)
		SecondsBeforeInactive=0
        Name="SpriteEmitter34"
    End Object
    Begin Object Class=SpriteEmitter Name=SpriteEmitter35
        UseColorScale=True
        ColorScale(0)=(Color=(B=253,G=184,R=2))
        ColorScale(1)=(RelativeTime=1.000000,Color=(B=228,G=228,R=5))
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
        Texture=Texture't_effect.particle.glow_lamp'
        LifetimeRange=(Min=0.2500,Max=0.25000)
		RespawnDeadParticles=true
		AlphaTest=false
		SecondsBeforeInactive=0
        Name="SpriteEmitter35"
    End Object
    bDynamicLight=True
	AutoReset=True
	AutoDestroy=False
	Emitters=(SpriteEmitter'SpriteEmitter34',SpriteEmitter'SpriteEmitter35')	
	bNoDelete=False
	RemoteRole=ROLE_SimulatedProxy
	Physics=PHYS_Trailer
	bTrailerSameRotation=true
}
