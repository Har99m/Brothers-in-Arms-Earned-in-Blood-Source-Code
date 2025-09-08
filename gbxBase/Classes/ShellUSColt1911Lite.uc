class ShellUSColt1911Lite extends gbxWeaponShells;

#exec OBJ LOAD FILE=..\texture\t_effect.utx

defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter8
	   SecondsBeforeInactive=0
       Acceleration=(Z=-900.000000)
       UseCollision=False
       DampingFactorRange=(X=(Min=0.500000,Max=0.500000),Y=(Min=0.500000,Max=0.500000),Z=(Min=0.500000,Max=0.500000))
       UseMaxCollisions=True
       MaxCollisions=(Min=3.000000,Max=5.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       FadeOutStartTime=3.200000
       FadeOut=True
       MaxParticles=30
       RespawnDeadParticles=False
       UseRotationFrom=PTRS_Offset
       SpinParticles=True
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=5.000000,Max=5.000000),Y=(Min=5.000000,Max=5.000000),Z=(Min=5.000000,Max=5.000000))
       UniformSize=True
       InitialParticlesPerSecond=0.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.particle.casing_m1'
       TextureUSubdivisions=4
       TextureVSubdivisions=8
       BlendBetweenSubdivisions=True
       SubdivisionEnd=31
       LifetimeRange=(Min=2.000000)
       StartVelocityRange=(X=(Min=-20.000000,Max=20.000000),Y=(Min=100.000000,Max=150.000000),Z=(Min=150.000000,Max=250.000000))
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter8'

	//EmitterSoundName="W_COLT.SHELL"
	EmitterSoundName="GEAR.SHELL"	// GBX:naj - bug 11544
	PlaySoundPct = 1.0
}
