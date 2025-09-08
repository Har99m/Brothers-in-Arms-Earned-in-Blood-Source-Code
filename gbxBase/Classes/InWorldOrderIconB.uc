class InWorldOrderIconB extends InWorldOrderIconBase
	transient;


var	Canvas.CanvasIcon	MyIconInvalid;

var bool bIsValid;
var bool bTweenRingScale;
var float TweenRingScaleStart;
var float TweenRingScaleEnd;
var float TweenRingScaleTimeStart;
var float TweenRingScaleDuration;

var DynamicProjector RingProjector;


simulated function bool MarkValid( bool isValid )
{
	bIsValid = isValid;
	return true;
}



simulated function UpdateIcons( vector AimLocation )
{
	local Actor HitActor;
	local vector HitLocation, HitNormal;

	if( LastUniversalTimeSeconds == 0 )
	{
		LastUniversalTimeSeconds = Level.UniversalTimeSeconds;
	}

	// Update commanded unit number.
	MyIcon = UnitIcons[ iOrderedUnit ];

	if( bIsValid )
	{
		MyIconBack = default.MyIconBack;

		if( (TargetPawn != None) && (TargetPawn.MyUnit != None) && (TargetPawn.PawnTeam != TEAM_None) && !TargetPawn.SameTeamAs(PlayerOwner.Pawn) )
		{
			// Targetting Pawn
			SetLocation( AimLocation );

			RingProjector.MaxTraceDistance = 0;

			DeltaUniversalTime = Level.UniversalTimeSeconds - LastUniversalTimeSeconds;

			// Update icon rotation.
			IconRotation.Yaw += DeltaUniversalTime * 12000;

			// Show a bullseye over the pawn.
			MyIconBack = TargetPawnIcon;
			MyIcon.PivotV = 0.5;
			MyIcon.DrawColor.R = 0;
			MyIcon.DrawColor.G = 0;
			MyIcon.DrawColor.B = 0;
				//UnitBackgroundColors[2];
		}
		else 
		{
			IconRotation.Yaw = 0;

			if( TargetIcon == None )
			{
				// Move Order
				SetLocation( AimLocation );

				// Update projector position
				HitActor = Trace(
					HitLocation,
					HitNormal,
					Location + vect( 0, 0, -1000 ),
					Location + vect( 0, 0, 256 ),
					false,
					vect( 512, 512, 0 )
				);
				if( HitActor != None )
				{
					RingProjector.SetLocation( HitLocation + vect( 0, 0, 32 ));
				}
				else
				{
					RingProjector.SetLocation( Location + vect( 0, 0, 4 ));
				}
				RingProjector.MaxTraceDistance = 512;

				MyIconBack.DrawColor = UnitBackgroundColors[0];
			}
			else
			{
				// Target Order

				// Location is updated when the icon is drawn.

				MyIconBack.DrawColor = UnitBackgroundColors[1];

				RingProjector.MaxTraceDistance = 0;

				SetLocation( TargetIcon.Location );
				MyIconBack.PivotV += AttachToEdgeVOffset;
			}
		}
	}
	else
	{
		MyIconBack = MyIconInvalid;
		SetLocation( AimLocation );
		RingProjector.MaxTraceDistance = 0;
	}

	LastUniversalTimeSeconds = Level.UniversalTimeSeconds;
}

/////////////////////////////////////////////////////////////////////////////////
// Implementation functions
/////////////////////////////////////////////////////////////////////////////////

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();

	RingProjector = Spawn( class'CommandRing', Owner,, Location + vect( 0, 0, 4 ), rotator( vect( 0, 0, -1 )) );
	RingProjector.SetDrawScale( RingMaxScale );
//	RingProjector.bHardAttach = true;
//	RingProjector.SetBase( self );

	GotoState( 'Appearing' );
}

simulated function Destroyed()
{
	RingProjector.Destroy();

	Super.Destroyed();
}

simulated function DrawGBXHud(canvas aCanvas, gbxHud Hud, FontInfo Fonts, int nPass)
{
	local float ScaleProportion;		// How far along in the tween are we, range (0,1) where 0=start of tween and 1=end of tween.

	if( aCanvas.Viewport.Actor != PlayerOwner )
	{
		return;
	}		

	if (nPass == 0)
	{
		Super.DrawGBXHud( aCanvas, Hud, Fonts, nPass );

		// Update ring.
		if( !bRenderIcon || TargetIcon != None || TargetPawn != None )
		{
			RingProjector.MaxTraceDistance = 0;
		}
		else
		{
			RingProjector.MaxTraceDistance = 512;
		}

		// If targetting (and rendering), keep position on the unit.
		if( bRenderIcon )
		{
//			RingColorModifier.Color.A = CurrentAlpha;

			if( bTweenRingScale )
			{
				ScaleProportion = Sin( FClamp(( Level.UniversalTimeSeconds - TweenRingScaleTimeStart ) / TweenRingScaleDuration, 0.0, 1.0 ));
				RingProjector.SetDrawScale( TweenRingScaleStart + ScaleProportion * ( TweenRingScaleEnd - TweenRingScaleStart ) );
			}
			else
			{
				RingProjector.SetDrawScale( TweenRingScaleEnd );
			}

			if( TargetIcon != None )
			{
				SetLocation( TargetIcon.Location );
				MyIconBack.PivotV = default.MyIconBack.PivotV + AttachToEdgeVOffset;
			}
		}
	}
}

simulated function SetAssaulting( bool bIsAssaulting )
{
	// Sets what order this unit currenty has stored up against said enemy
	bIsAssaultCommand = bIsAssaulting;	
}

// Replace this with a different accessor when you have more than just two commands.
simulated function bool IsAssaultCommand()
{
	return bIsAssaultCommand;
}


/////////////////////////////////////////////////////////////////////////////////
// States
/////////////////////////////////////////////////////////////////////////////////

simulated state Appearing
{
	simulated function BeginState()
	{
		Super.BeginState();

		bTweenRingScale = true;

		TweenRingScaleStart = RingMaxScale;
		TweenRingScaleEnd = RingMinScale;
		TweenRingScaleDuration = DurationAppear;
		TweenRingScaleTimeStart = Level.UniversalTimeSeconds;
		RingProjector.SetDrawScale( TweenRingScaleStart );
	}
}

defaultproperties
{
	MyIconBack=(Icon=Texture't_interface_mb.hud.interface_comp',U=480,V=186,UL=32,VL=50,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.9,ScaleY=0.9,PivotU=0.5,PivotV=1.0)	// command_tab
	MyIconInvalid=(Icon=Texture't_interface_mb.HUD.dead_x',U=0,V=0,UL=64,VL=64,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.5,PivotV=0.5)	// invalid-X

	LocationOffset=(Z=0.0)
	RingMinScale=1
	RingMaxScale=2

	AttachToEdgeVOffset=1.5
}
