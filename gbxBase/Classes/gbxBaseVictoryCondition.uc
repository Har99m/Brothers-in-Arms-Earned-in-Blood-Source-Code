// GEARBOX 2005-02-08 JWS created
//
// this is the ultimate base of all victory conditions in the map; it exists to solve package dependency problems

class gbxBaseVictoryCondition extends Info
	abstract placeable
	native;

simulated function PostBeginPlay()
{
	local PlayerController PC;

	Super.PostBeginPlay();

	foreach DynamicActors( class'PlayerController', PC )
	{
		if( gbxHUD( PC.myHUD ) != None )
		{
			gbxHUD( PC.myHUD ).RegisterVictoryCondition( self );
		}
	}
}

simulated function Destroyed()
{
	local PlayerController PC;

	foreach DynamicActors( class'PlayerController', PC )
	{
		if( gbxHUD( PC.myHUD ) != None )
		{
			gbxHUD( PC.myHUD ).UnRegisterVictoryCondition( self );
		}
	}

	Super.Destroyed();
}

// PSV: 5/11/2004 Allow each victory condition to draw something to the hud if needed
simulated function DrawGBXHud(canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass);
