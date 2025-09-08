//=============================================================================
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class ImpactEmitterShrubbery extends gbxImpactEmitter;

#exec OBJ LOAD FILE=..\texture\t_effect.utx



//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
   Begin Object Class=SpriteEmitter Name=SpriteEmitter68
       Acceleration=(Z=-650.000000)
       ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
       ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
       ColorMultiplierRange=(X=(Min=0.600000,Max=0.600000),Y=(Min=0.600000,Max=0.600000),Z=(Min=0.600000,Max=0.600000))
       FadeOutStartTime=2.880000
       FadeOut=True
       MaxParticles=5
       RespawnDeadParticles=False
       StartLocationRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000))
       UseRotationFrom=PTRS_Actor
       SpinParticles=True
       SpinsPerSecondRange=(X=(Min=0.100000,Max=1.000000))
       StartSpinRange=(X=(Max=1.000000))
       UseSizeScale=True
       UseRegularSizeScale=False
       SizeScale(0)=(RelativeSize=1.000000)
       SizeScale(1)=(RelativeTime=1.000000,RelativeSize=1.700000)
       StartSizeRange=(X=(Min=10.000000,Max=15.000000),Y=(Min=10.000000,Max=15.000000),Z=(Min=10.000000,Max=15.000000))
       UniformSize=True
       InitialParticlesPerSecond=1000.000000
       AutomaticInitialSpawning=False
       DrawStyle=PTDS_AlphaBlend
       bUseZoneParticleAmbient=true
       Texture=Texture't_effect.particle.leaf_impact'
       TextureUSubdivisions=4
       TextureVSubdivisions=4
       SubdivisionEnd=15
       UseRandomSubdivision=True
       StartVelocityRange=(X=(Min=-150.000000,Max=150.000000),Y=(Min=-150.000000,Max=150.000000),Z=(Max=500.000000))
       VelocityLossRange=(X=(Min=1.000000,Max=4.000000),Y=(Min=1.000000,Max=4.000000),Z=(Min=1.000000,Max=4.000000))
	   SecondsBeforeInactive=0
	   AutoDestroy=true
   End Object
   Emitters(0)=SpriteEmitter'SpriteEmitter68'

   DrawScale3D=(X=0.100000,Y=0.100000,Z=0.100000)

	bDeleteSimple=true
   AutoDestroy=true
   bNoDelete=false

}
