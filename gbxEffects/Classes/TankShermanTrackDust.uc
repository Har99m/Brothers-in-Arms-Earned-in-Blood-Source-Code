//=============================================================================
// Track Dust effect for the Sherman Tank Main Gun.
//=============================================================================
class TankShermanTrackDust extends TankTrackDustEmitter
	poolable( 0, 50 );

#exec OBJ LOAD FILE=..\texture\t_effect.utx

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
    DefaultColorScaleA=(B=150,G=175,R=188,A=255)
    DefaultColorScaleB=(B=150,G=175,R=188,A=255)
    MinLuminosity=0.50
    MaxLuminosity=1.50
    
	Begin Object Class=SpriteEmitter Name=SpriteEmitter403
		Acceleration=(Z=-15.000000)
		UseColorScale=True
		ColorScale(0)=(RelativeTime=0.0,Color=(B=150,G=175,R=188,A=255))
		ColorScale(1)=(RelativeTime=1.0,Color=(B=150,G=175,R=188,A=255))
		Opacity=0.600000
		FadeOutStartTime=0.900000
		FadeOut=True
		FadeInEndTime=0.900000
		FadeIn=True
		MaxParticles=30
		RespawnDeadParticles=False
		AutoDestroy=True
		SecondsBeforeInactive=0
		Name="dust_left"
//		StartLocationRange=(X=(Min=110.000000,Max=110.000000),Y=(Min=-300.000000,Max=100.000000),Z=(Max=30.000000))
		StartLocationRange=(X=(Min=-300.000000,Max=100.000000),Y=(Min=110.000000,Max=110.000000),Z=(Min=-120.000000,Max=-90.000000))
		SpinParticles=True
		SpinCCWorCW=(X=1.000000)
		SpinsPerSecondRange=(X=(Max=0.080000))
		StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=40.000000,Max=70.000000),Y=(Min=40.000000,Max=70.000000),Z=(Min=40.000000,Max=70.000000))
		DrawStyle=PTDS_AlphaBlend
		Texture=Texture't_effect.Particle.smoke_a'
		TextureUSubdivisions=2
		TextureVSubdivisions=2
		UseRandomSubdivision=True
		LifetimeRange=(Min=1.000000,Max=2.000000)
		UseRotationFrom=PTRS_Actor
//		StartVelocityRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000),Z=(Max=30.000000))
		StartVelocityRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000),Z=(Max=30.000000))
	End Object
	Emitters(0)=SpriteEmitter'SpriteEmitter403'

	Begin Object Class=SpriteEmitter Name=SpriteEmitter404
		Acceleration=(Z=-15.000000)
		UseColorScale=True
		ColorScale(0)=(RelativeTime=0.0,Color=(B=150,G=175,R=188,A=255))
		ColorScale(1)=(RelativeTime=1.0,Color=(B=150,G=175,R=188,A=255))
		Opacity=0.600000
		FadeOutStartTime=0.900000
		FadeOut=True
		FadeInEndTime=0.900000
		FadeIn=True
		MaxParticles=30
		RespawnDeadParticles=False
		AutoDestroy=True
		SecondsBeforeInactive=0
		Name="dust_right"
//		StartLocationRange=(X=(Min=-110.000000,Max=-110.000000),Y=(Min=-300.000000,Max=100.000000),Z=(Max=30.000000))
		StartLocationRange=(X=(Min=-300.000000,Max=100.000000),Y=(Min=-110.000000,Max=-110.000000),Z=(Min=-120.000000,Max=-90.000000))
		SpinParticles=True
		SpinCCWorCW=(X=1.000000)
		SpinsPerSecondRange=(X=(Max=0.080000))
		StartSpinRange=(X=(Max=1.000000))
		StartSizeRange=(X=(Min=40.000000,Max=70.000000),Y=(Min=40.000000,Max=70.000000),Z=(Min=40.000000,Max=70.000000))
		DrawStyle=PTDS_AlphaBlend
		Texture=Texture't_effect.Particle.smoke_a'
		TextureUSubdivisions=2
		TextureVSubdivisions=2
		UseRandomSubdivision=True
		LifetimeRange=(Min=1.000000,Max=2.000000)
		UseRotationFrom=PTRS_Actor
//		StartVelocityRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000),Z=(Max=30.000000))
		StartVelocityRange=(X=(Min=-10.000000,Max=10.000000),Y=(Min=-10.000000,Max=10.000000),Z=(Max=30.000000))
	End Object
	Emitters(1)=SpriteEmitter'SpriteEmitter404'

	bDeleteSimple=true
	bStatic=false
	bNoDelete=false
	bOnlyDrawIfAttached=false
	AutoDestroy=True
	bLightChanged=True
	DrawScale=0.200000
}
