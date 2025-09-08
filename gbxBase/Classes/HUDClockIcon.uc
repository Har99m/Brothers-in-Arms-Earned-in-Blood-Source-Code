class HUDClockIcon extends Actor
	native
	placeable;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx


////////////////////////////////////////////////////////////////////////////////////////
/*	HUDClockIcon

	The HUDClockIcon object is an icon which draws data represented as a clock. 
	This object is used only to represent time data, it does not have any mechanism
    for updating the time internally.
*/
////////////////////////////////////////////////////////////////////////////////////////

var() Color					ClockColorNormal;
var   Color					CurrentClockColor;
var() Color					BackgroundColor;
var() Color					PausedClockColor;
var   float					ClockPercentage;
var   int					ReplicatedClockPercentage;
var   bool					ShouldFlashClock;
var() Color					FlashColor;
var() float					FlashLerpAlpha;

var   float					ClockCenterX;
var   float					ClockCenterY;

var   float					fNextFlashTime;

var()	protected Material	MyClockMaterial;
var()	int					ClockMaterialWidth;		// TODO make private and internally calculated.
var()	int					ClockMaterialHeight;		// TODO make private and internally calculated.
var()	int					ClockMaterialU;
var()	int					ClockMaterialV;

var()	Canvas.CanvasIcon	IconClock;
var()	Canvas.CanvasIcon	IconBack;

var()   float				fRadius;

var     int					iSegments;
var     bool				bPaused;

replication
{
	unreliable if( bNetDirty && (Role==ROLE_Authority) )
        ReplicatedClockPercentage, ShouldFlashClock, CurrentClockColor, ClockColorNormal, bPaused;

	reliable if ( bNetInitial && (Role==ROLE_Authority) )
		IconClock, IconBack;
}

////////////////////////////////////////////////////////////////////////////////////////
// Internal Implementation Functions
////////////////////////////////////////////////////////////////////////////////////////

simulated function RenderIcon( Canvas aCanvas, gbxHud Hud )
{
	//Log(self $ " InWorldIcon::RenderIcon() Location(" $Location.X$ "," $Location.Y$ ")", 'PSV');

	aCanvas.DrawCanvasIconComposite(Location.X, Location.Y,	Hud.flMinScaleX, Hud.flMinScaleY, IconClock, IconBack );
}

simulated function Timer()
{
	ShouldFlashClock = false;
}

function RestartClock()
{
	ShouldFlashClock = true;
	CurrentClockColor = FlashColor;
	ClockColorNormal = default.ClockColorNormal;
	bPaused = false;

	SetTimer( 1.0f, false );
}

function PauseClock()
{
	ShouldFlashClock = true;
	CurrentClockColor = FlashColor;
	ClockColorNormal = PausedClockColor;
	bPaused = true;

	SetTimer( 1.0f, false );
}

simulated function DrawGBXHud(canvas aCanvas, gbxHud Hud, FontInfo Fonts, int nPass)
{
	//Log( self$ " HUDClockIcon::DrawGBXHud() ClockPercentage = "$ClockPercentage, 'PSV');

	if (nPass == 0)
	{
		//Log( self$ " HUDClockIcon::DrawGBXHud() nPass == 0!", 'PSV');

		if ( ClockPercentage < 0.25 && !ShouldFlashClock && !bPaused )
		{
			//Log( self$ " Setting CurrentClockColor to FlashColor!", 'PSV');
			ShouldFlashClock = true;
			CurrentClockColor = FlashColor;
			SetTimer( 1.0f, false );
		}
						
		// Render the clock.
		CurrentClockColor.R = Lerp( FlashLerpAlpha, CurrentClockColor.R, ClockColorNormal.R );
		CurrentClockColor.G = Lerp( FlashLerpAlpha, CurrentClockColor.G, ClockColorNormal.G );
		CurrentClockColor.B = Lerp( FlashLerpAlpha, CurrentClockColor.B, ClockColorNormal.B );
		//Log( self$ " Setting CurrentClockColor (" $CurrentClockColor.R$ "," $CurrentClockColor.G$ "," $CurrentClockColor.B$ ")", 'PSV');

		RenderClockBackground( aCanvas, Hud );

		RenderClock( MyClockMaterial, ClockMaterialU, ClockMaterialV, ClockMaterialWidth, ClockMaterialHeight, 
					Location, 0.5 * fRadius, iSegments, ClockPercentage, Hud, aCanvas );

		RenderClockForeground( aCanvas, Hud );
	}
}

simulated function RenderClockBackground( Canvas aCanvas, gbxHud Hud )
{
	//local float XL, YL;
	
	aCanvas.DrawColor = IconBack.DrawColor;

	// Render the clock background.
	if ( !Hud.bIsSplitscreen )
	{
		aCanvas.SetPos( (aCanvas.SafeOffX + (Location.X * Hud.flMinScaleX)) - ((IconBack.UL/2) * IconBack.ScaleX * Hud.flMinScaleX), 
						(aCanvas.SafeOffY + (Location.Y * Hud.flMinScaleY)) - ((IconBack.VL/2) * IconBack.ScaleY * Hud.flMinScaleY) );
		aCanvas.DrawTile( IconBack.Icon, IconBack.UL * IconBack.ScaleX * Hud.flMinScaleX, 
					  IconBack.VL * IconBack.ScaleY * Hud.flMinScaleY, IconBack.U, IconBack.V, IconBack.UL, IconBack.VL );
	}
	else
	{
		aCanvas.SetPos( (aCanvas.SafeOffX + (Location.X * Hud.flSplitscreenScale)) - ((IconBack.UL/2) * IconBack.ScaleX * Hud.flSplitScreenScale), 
						(aCanvas.SafeOffY + (Location.Y * Hud.flSplitscreenScale)) - ((IconBack.VL/2) * IconBack.ScaleY * Hud.flSplitScreenScale) );
		aCanvas.DrawTile( IconBack.Icon, IconBack.UL * IconBack.ScaleX * Hud.flSplitScreenScale, 
					  IconBack.VL * IconBack.ScaleY * Hud.flSplitScreenScale, IconBack.U, IconBack.V, IconBack.UL, IconBack.VL );
	}
	
	//XL = IconBack.UL * IconBack.ScaleX * Hud.flMinScaleX;
	//YL =IconBack.VL * IconBack.ScaleY * Hud.flMinScaleY;
	//Log( self$ " RenderClockBackground() - XL: " $XL$ " YL: " $YL , 'PSV');
}

simulated function RenderClockForeground( Canvas aCanvas, gbxHud Hud )
{
	//local float XL, YL;
	aCanvas.DrawColor = IconClock.DrawColor;
	
	if ( !Hud.bIsSplitscreen )
	{
		aCanvas.SetPos( (aCanvas.SafeOffX + (Location.X * Hud.flMinScaleX)) - ((IconClock.UL/2) * IconClock.ScaleX * Hud.flMinScaleX), 
						(aCanvas.SafeOffY + (Location.Y * Hud.flMinScaleY)) - ((IconClock.VL/2) * IconClock.ScaleY * Hud.flMinScaleY) );
		aCanvas.DrawTile( IconClock.Icon, IconClock.UL * IconClock.ScaleX * Hud.flMinScaleX, 
					  IconClock.VL * IconClock.ScaleY * Hud.flMinScaleY, IconClock.U, IconClock.V, IconClock.UL, IconClock.VL );
	}
	else
	{
		aCanvas.SetPos( (aCanvas.SafeOffX + (Location.X * Hud.flSplitscreenScale)) - ((IconClock.UL/2) * IconClock.ScaleX * Hud.flSplitScreenScale), 
						(aCanvas.SafeOffY + (Location.Y * Hud.flSplitscreenScale)) - ((IconClock.VL/2) * IconClock.ScaleY * Hud.flSplitScreenScale) );
		aCanvas.DrawTile( IconClock.Icon, IconClock.UL * IconClock.ScaleX * Hud.flSplitScreenScale, 
					  IconClock.VL * IconClock.ScaleY * Hud.flSplitScreenScale, IconClock.U, IconClock.V, IconClock.UL, IconClock.VL );
	}
	
	//XL = IconClock.UL * IconClock.ScaleX * Hud.flMinScaleX;
	//YL =IconClock.VL * IconClock.ScaleY * Hud.flMinScaleY;
	//Log( self$ " RenderClockForeground() - XL: " $XL$ " YL: " $YL , 'PSV');
}

simulated native final function RenderClock( material Mat, float U, float V, float UL, float VL, vector Center, float Radius, int iSegments, float Percentage, Hud aHud, Canvas aCanvas );

defaultproperties
{
	DrawType=DT_None
	MyClockMaterial=material't_interface_mb.hud.interface_comp'		// solid_white
	ClockMaterialWidth=5
	ClockMaterialHeight=5
	ClockMaterialU=97
	ClockMaterialV=180

	IconClock=(Icon=Texture't_interface_mb.hud.interface_comp',U=143,V=0,UL=59,VL=59,DrawColor=(R=228,G=220,B=197,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.5,PivotV=0.5)	// suppression_circle
	IconBack=(Icon=Texture't_interface_mb.hud.interface_comp',U=192,V=131,UL=46,VL=46,DrawColor=(R=26,G=20,B=14,A=255),ScaleX=1.28,ScaleY=1.28,PivotU=0.5,PivotV=0.5)	// bg_unit

	CurrentClockColor=(R=185,G=48,B=38,A=255)
	ClockColorNormal=(R=185,G=48,B=38,A=255)
	PausedClockColor=(R=231,G=144,B=30,A=255)
	FlashColor=(R=255,B=255,G=255,A=255)
	FlashLerpAlpha=0.1
	ShouldFlashClock=false

	BackgroundColor=(R=0,G=0,B=0,A=255)
	
	ClockCenterX = 250
	ClockCenterY = 250
	fRadius = 52
	iSegments = 16
	bPaused = false;

	ReplicatedClockPercentage=0
	bNetNotify=True
	bAlwaysRelevant=True
	bSkipActorPropertyReplication=true
	bOnlyDirtyReplication=true
	RemoteRole=ROLE_SimulatedProxy
}
