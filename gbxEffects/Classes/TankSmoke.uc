class TankSmoke extends Emitter;


defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter405
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       Opacity=0.480000
       FadeOutStartTime=1.400000
       FadeOut=True
       FadeInEndTime=0.500000
       FadeIn=True
       MaxParticles=30
       Disabled=True
       Name="smoke_plume_lite"
       SpinParticles=True
       SpinsPerSecondRange=(X=(Max=0.100000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=0.700000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.200000)
       StartSizeRange=(X=(Max=200.000000),Y=(Max=200.000000),Z=(Max=200.000000))
       InitialParticlesPerSecond=2.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=5.000000,Max=5.000000)
       StartVelocityRange=(X=(Min=-40.000000,Max=40.000000),Y=(Min=-40.000000,Max=40.000000),Z=(Min=100.000000,Max=200.000000))
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter405'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter406
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       ColorMultiplierRange=(X=(Min=0.600000,Max=0.600000),Y=(Min=0.600000,Max=0.600000),Z=(Min=0.600000,Max=0.600000))
       Opacity=0.710000
       FadeOutStartTime=2.940000
       FadeOut=True
       FadeInEndTime=0.480000
       FadeIn=True
       MaxParticles=30
       Disabled=True
       Name="smoke_plume_med"
       SpinParticles=True
       SpinsPerSecondRange=(X=(Max=0.100000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.400000)
       StartSizeRange=(X=(Max=200.000000),Y=(Max=200.000000),Z=(Max=200.000000))
       InitialParticlesPerSecond=3.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=7.000000,Max=7.000000)
       StartVelocityRange=(X=(Min=-40.000000,Max=40.000000),Y=(Min=-40.000000,Max=40.000000),Z=(Min=100.000000,Max=200.000000))
   End Object
   Emitters(1)=SpriteEmitter'SpriteEmitter406'

   Begin Object Class=SpriteEmitter Name=SpriteEmitter407
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       ColorMultiplierRange=(X=(Min=0.300000,Max=0.300000),Y=(Min=0.300000,Max=0.300000),Z=(Min=0.300000,Max=0.300000))
       Opacity=0.920000
       FadeOutStartTime=1.400000
       FadeOut=True
       FadeInEndTime=0.500000
       FadeIn=True
       MaxParticles=30
       Disabled=True
       Name="smoke_plume_heavy"
       StartLocationRange=(X=(Min=-100.000000,Max=100.000000),Y=(Min=-100.000000,Max=100.000000),Z=(Min=-100.000000,Max=100.000000))
       SpinParticles=True
       SpinsPerSecondRange=(X=(Max=0.100000))
       StartSpinRange=(X=(Min=0.400000,Max=0.600000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=3.000000)
       StartSizeRange=(X=(Max=200.000000),Y=(Max=200.000000),Z=(Max=200.000000))
       InitialParticlesPerSecond=3.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.smoke_lit_a'
       TextureUSubdivisions=2
       TextureVSubdivisions=2
       UseRandomSubdivision=True
       LifetimeRange=(Min=10.000000,Max=10.000000)
       StartVelocityRange=(X=(Min=-30.000000,Max=30.000000),Y=(Min=-30.000000,Max=30.000000),Z=(Min=100.000000,Max=200.000000))
   End Object
   Emitters(2)=SpriteEmitter'SpriteEmitter407'

    bUnlit=True

	bDeleteSimple=false
	bNoDelete=false
	bStatic=false
	bHardAttach=true
	bBlockActors=false
	bBlockPlayers=false
}

