//=============================================================================
// Breaking glass emitter.
//
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class EmitterBreakingGlass extends Emitter
	poolable( 0, 10 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter91
       Acceleration=(Z=-900.000000)
       UseCollision=True
       CollisionLODDistance=1000
       DampingFactorRange=(X=(Min=0.500000,Max=0.600000),Y=(Min=0.500000,Max=0.600000),Z=(Min=0.500000,Max=0.600000))
       UseColorScale=True
       ColorScale(0)=(Color=(B=109,G=77,R=58,A=255))
       ColorScale(1)=(RelativeTime=0.071429,Color=(B=255,G=255,R=255,A=255))
       ColorScale(2)=(RelativeTime=0.128571,Color=(B=109,G=77,R=58,A=255))
       ColorScale(3)=(RelativeTime=0.289286,Color=(B=255,G=255,R=255,A=255))
       ColorScale(4)=(RelativeTime=0.457143,Color=(B=47,G=47,R=255,A=255))
       ColorScale(5)=(RelativeTime=0.850000,Color=(B=109,G=77,R=58,A=255))
       ColorScale(6)=(RelativeTime=0.907143,Color=(B=255,G=255,R=255,A=255))
       ColorScale(7)=(RelativeTime=1.000000,Color=(B=215,G=193,R=181,A=255))
       Opacity=0.400000
       MaxParticles=30
       RespawnDeadParticles=False
       StartLocationRange=(X=(Min=-20.000000,Max=20.000000),Z=(Min=-15.000000,Max=15.000000))
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=0.500000,Max=1.500000))
       StartSpinRange=(X=(Max=1.000000))
       StartSizeRange=(X=(Min=2.000000,Max=12.000000),Y=(Min=2.000000,Max=12.000000),Z=(Min=2.000000,Max=12.000000))
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       Texture=Texture't_effect.Particle.p_glass_a'
       TextureUSubdivisions=4
       TextureVSubdivisions=4
       UseRandomSubdivision=True
       LifetimeRange=(Min=2.000000)
	   TriggerDisabled=False
       SpawnOnTriggerRange=(Min=1000.000000,Max=1000.000000)
       //StartVelocityRange=(X=(Min=-300.000000,Max=300.000000),Y=(Min=-1000.000000,Max=-200.000000),Z=(Min=-300.000000,Max=300.000000))
	   StartVelocityRange=(X=(Min=-300.000000,Max=300.000000),Y=(Min=-1000.000000,Max=-200.000000),Z=(Min=0.000000,Max=600.000000))
	   AutoDestroy=true
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter91'

	bDeleteSimple=True
   AutoDestroy=true
   bLightChanged=True
   DrawScale=0.100000
   CollisionRadius=47.411507
   CollisionHeight=33.525002
   bNoDelete=false
   bStatic=false
}
