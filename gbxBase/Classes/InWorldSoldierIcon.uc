class InWorldSoldierIcon extends InWorldIcon;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx



defaultproperties
{
	bAlwaysTick=true
	bStatic=false
	bHidden=true
	bNoDelete=false
	CollisionRadius=+00024.000000
	CollisionHeight=+00024.000000

	MyMaterial=Texture't_interface_mb.hud.interface_comp'
	MaterialWidth=46
	MaterialHeight=46

// GBX:PAD: We can't set a value in DefaultProperties to an enum, so setting this up as such is a problem.  For now,
// I just going to let it use the render style that is set before trying to draw it.
//	RenderStyle=ERenderStyle.STY_Alpha
	CurrentDrawColor=(R=255,B=255,G=255,A=255)
	MaxAlpha=196
	DurationAppear=0.5
	DurationDisappear=0.5
	AppearScaleMultiplier=4
	DisappearScaleMultiplier=0.1

	MinDistShow=0
	MaxDistShow=-1

	MaxDistClip=0
	MinSizeScalar=0.4
	MaxSizeScalar=0.5
	DistAtMaxSize=2000
	DistAtMinSize=3000

	FalsePerspectiveScale=1.0

	OcclusionUpdateInterval=0.5

	LocationOffset=(Z=0.008)
	bDisabled=false
}
