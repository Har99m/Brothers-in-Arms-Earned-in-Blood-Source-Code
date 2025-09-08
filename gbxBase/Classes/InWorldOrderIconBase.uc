class InWorldOrderIconBase extends InWorldIcon
	abstract
	transient;

// This class is responsible for managing the display of the in-world order icon UI element.

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx

var() float RingMinScale;
var() float RingMaxScale;

var() float AttachToEdgeVOffset;
var() float PeerOffsetDistance;

var bool bIsAssaultCommand;	// Replace this with an enum in Object.uc when you need more than two squad commands.

var() Color		UnitBackgroundColors[ 3 ];	// normal high targetted
var() Canvas.CanvasIcon	UnitIcons[ 3 ];
var() Canvas.CanvasIcon	TargetPawnIcon;
var() Canvas.CanvasIcon AssaultIcon;  //NAC: added for new assault icon
//var() Canvas.CanvasIcon	AttackAssaultIcon;  //NAC: added for assault

var() float ExecutingLingerTime;

var float TweenSpinStart;
var float TweenSpinEnd;

var float DeltaUniversalTime;
var float LastUniversalTimeSeconds;

var()	protected Material	MyArrowMaterial;
var()	int					ArrowMaterialWidth;
var()	int					ArrowMaterialHeight;
var()	int					ArrowMaterialU;
var()	int					ArrowMaterialV;

//var Unit TargetUnit;
var InWorldIcon TargetIcon;
var gbxPawn TargetPawn;

var byte iOrderedUnit;
var int  iOrderedUnitSlot;
var InWorldIcon ReplacedOrderIcon;

// State "local" variables.
var int iCount;

var const float AssaultSwellScale;	// The factor to "swell" the order icon by when it indicates an "assault" command.

var PlayerController PlayerOwner;	// PSV: 8/3/2004 Added member variable because rendering code needs Owner to point to player pawn.

/////////////////////////////////////////////////////////////////////////////////
// API functions
/////////////////////////////////////////////////////////////////////////////////

simulated function bool IsShownInternal()
{
	return Super.IsShownInternal() || IsInState( 'Attaching' );
}

simulated function SetPlayerOwner( PlayerController PC )
{
	PlayerOwner = PC;
}

simulated function bool MarkValid( bool isValid )
{
	return isValid;
}

simulated function Update( 
	int ndxOrderedUnitSlot,
	byte ndxOrderedUnit, 
	bool IsAtValidPosition, 
	vector AimLocation, 
	InWorldIcon aTargetIcon, 
	gbxPawn aTargetPawn, 
	Vector GroundNormal )
{
/*	Log( name $ "<" $ GetStateName() $ ">.Update( " $ 
		ndxOrderedUnitSlot $ ", " $ 
		ndxOrderedUnit $ ", " $ 
		IsAtValidPosition $ ", " $ 
		AimLocation $ ", " $ 
		aTargetIcon $ ", " $ 
		aTargetPawn $ ", " $ 
		GroundNormal $ ", " $ 
		" )", 'jmw' );
*/
	if( bShow )
	{
		if( MarkValid( IsAtValidPosition ))
		{
			ShowInternal();

			// Should we highlight the target or the move order location?

			if( aTargetIcon == None && aTargetPawn == None && ( IsInState( 'Attaching' ) || IsInState( 'AttachedToParent' )))
			{
				GotoState( 'Shown' );
			}

			TargetIcon = aTargetIcon;
			TargetPawn = aTargetPawn;
			iOrderedUnitSlot = ndxOrderedUnitSlot;
			iOrderedUnit = ndxOrderedUnit;

			
		}
		else
		{
			HideInternal();
		}

		UpdateIcons( AimLocation );
	}

	// Has anything changed about my attachment? Have I changed what unit icon I'm attached to or what slot I'm in?
	if( AttachedParent != TargetIcon || iAttachedParentSlot != iOrderedUnitSlot )
	{
		// Reinstate my current replacement, if any. In any case, detach.
		if( ReplacedOrderIcon != None )
		{
			// This will detach me from the parent and nullify AttachedParent.				
			AttachedParent.AttachIcon( ReplacedOrderIcon, ReplacedOrderIcon.iAttachedParentSlot, true );
			ReplacedOrderIcon = None;
		}
		else
		{
			DetachFromParent( true );
		}

		if( TargetIcon != None )
		{
			// Stow away the order icon I'm about to replace.
			if( TargetIcon.AttachedIcons.Length >= iOrderedUnitSlot )
			{
				ReplacedOrderIcon = TargetIcon.AttachedIcons[ iOrderedUnitSlot ];
				if( ReplacedOrderIcon != None )
				{
					ReplacedOrderIcon.GotoState( 'StowedAway' );
				}
			}

			// Attach myself.
			TargetIcon.AttachIcon( Self, iOrderedUnitSlot, true );
			GotoState( 'Attaching' );
		}
	}
}

simulated function Destroyed()
{
	if( ReplacedOrderIcon != None )
	{
		if( AttachedParent != None )
		{
			// This will detach me from the parent and nullify AttachedParent.				
			AttachedParent.AttachIcon( ReplacedOrderIcon, ReplacedOrderIcon.iAttachedParentSlot, true );
		}
		else
		{
			ReplacedOrderIcon.Destroy();
		}
	}

	TargetIcon = None;  // prevent references to/in destroyed objects
	TargetPawn = None;
	ReplacedOrderIcon = None;
	PlayerOwner = None;

	Super.Destroyed();
}

simulated function UpdateIcons( vector AimLocation )
{
	// Implemented in subclasses.
}

simulated function DoTweenCalculations()
{
	local float TweenProportion; 

	Super.DoTweenCalculations();

//	Log( name $ "<" $ GetStateName() $ ">.DoTweenCalculations(): TargetPawn==" $ TargetPawn, 'jmw' );

	if( TargetPawn != None && ( IsInState( 'Appearing' ) || IsInState( 'Disappearing' )) )
	{
		TweenProportion = Sin( FClamp(( Level.UniversalTimeSeconds - TweenTimeStart ) / TweenDuration, 0.0, 1.0 ));

		IconRotation.Yaw = TweenSpinStart + TweenProportion * ( TweenSpinEnd - TweenSpinStart );
	}
}

simulated function Hide()
{
	Log( name $ "<" $ GetStateName() $ ">.Hide()", 'jmw' );
	Super.Hide();
}

simulated function Execute()
{
	// Flicker the icon, then hide.

	Log( name $ "<" $ GetStateName() $ ">.Execute()", 'jmw' );

	// Already gone or on its way out?
	if( !IsShown() )
	{
		return;
	}
	else
	{
		if( TargetPawn != None )
		{
			bShow = false;
			GotoState( 'ExecutingTargetPawn' );
		}
		else if( TargetIcon == None )
		{
			bShow = false;
			GotoState( 'Executing' );
		}
		else
		{
			bShow = true;
			GotoState( 'Targetting' );
		}
	}
}

/////////////////////////////////////////////////////////////////////////////////
// Implementation functions
/////////////////////////////////////////////////////////////////////////////////

simulated function RenderAssaultArrows( Canvas aCanvas, gbxHUD Hud )
{
	aCanvas.DrawTile3D(
		MyArrowMaterial,
		TargetIcon.GetWorldLocation( aCanvas ),
		2.0 * ArrowMaterialWidth * TargetIcon.CurrentScaleX * TargetIcon.FalsePerspectiveScale * TargetIcon.ScreenScaleX * Hud.flMinScaleX,
		2.0 * ArrowMaterialHeight * TargetIcon.CurrentScaleY * TargetIcon.FalsePerspectiveScale * TargetIcon.ScreenScaleY * Hud.flMinScaleY,
		0, 0, 
		ArrowMaterialWidth, ArrowMaterialWidth );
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

simulated function ShowRing( bool bShow )
{
	// Implemented in subclasses.
}



/////////////////////////////////////////////////////////////////////////////////
// States
/////////////////////////////////////////////////////////////////////////////////

simulated state Appearing
{
	simulated function BeginState()
	{
		Super.BeginState();

		TweenSpinStart = 0;
		TweenSpinEnd = 0x3fff;
	}

	simulated function StartTween()
	{
		Super.StartTween();
		ShowRing( true );
	}

}

simulated state Shown
{
	simulated function BeginState()
	{
		Super.BeginState();

		ShowRing( true );
	}
}

simulated state Disappearing
{
	simulated function BeginState()
	{
		Super.BeginState();

		if( TargetPawn != None )
		{
			TweenSpinStart = IconRotation.Yaw;
			TweenSpinEnd = IconRotation.Yaw - 0xffff;

			TweenScaleXEnd = RingMaxScale;
			TweenScaleYEnd = TweenScaleXEnd;
		}
	}
Begin:
	//Log(self $ " InWorldIcon::State Code[Disappearing] begin", 'BeaconsIcons');
	Sleep( TweenDuration );
	//Log(self $ " InWorldIcon::State Code[Disappearing] end, going to Hidden state", 'BeaconsIcons');
	GotoState( 'Hidden' );

}

simulated state Executing
{
	simulated function BeginState()
	{
		// Fully show the icon and ring, as with the shown state.

		Global.BeginState();

		bRenderIcon = true;

		bTweening = false;

		CurrentAlpha = MaxAlpha;
		CurrentScaleX = 1;
		CurrentScaleY = CurrentScaleX;

		MyIcon = UnitIcons[ iOrderedUnit ];

		//if( TargetUnit == None )
		if( TargetIcon == None )
		{
			// Move Order
			MyIconBack.DrawColor = UnitBackgroundColors[0];
		}
		else
		{
			// Target Order
			MyIconBack.DrawColor = UnitBackgroundColors[2];
		}
	}

	simulated function Highlight()
	{
		MyIconBack.DrawColor = UnitBackgroundColors[1];
	}

	simulated function DeHighlight()
	{
		if (TargetIcon == None)
			MyIconBack.DrawColor = UnitBackgroundColors[0];
		else
			MyIconBack.DrawColor = UnitBackgroundColors[2];
	}

Begin:

	// Flash the highlights a few times.
	for( iCount = 0; iCount < 6; ++iCount )
	{
		if(( iCount & 1 ) == 0 )	// Even number
		{
			Highlight();
		}
		else
		{
			DeHighlight();
		}

		Sleep( 0.06 );
	}

	// Tween to pale, then wait a moment.
	bTweening = true;

	TweenTimeStart = Level.UniversalTimeSeconds;
	TweenDuration  = DurationDisappear;

	TweenAlphaStart = CurrentAlpha;
	TweenScaleXStart = CurrentScaleX;
	TweenScaleYStart = CurrentScaleY;

	TweenAlphaEnd = 128;
	TweenScaleXEnd = CurrentScaleX;
	TweenScaleYEnd = TweenScaleXEnd;

	Sleep( ExecutingLingerTime );

	GotoState( 'Disappearing' );
}

simulated state ExecutingTargetPawn extends Executing
{
	simulated function BeginState()
	{
		Global.BeginState();

		bRenderIcon = true;

		bTweening = false;

		CurrentAlpha = MaxAlpha;
		CurrentScaleX = 1;
		CurrentScaleY = CurrentScaleX;
	}

	simulated function DrawGBXHud(canvas aCanvas, gbxHud Hud, FontInfo Fonts, int nPass)
	{
		// Target pawn order

		if( LastUniversalTimeSeconds == 0 )
		{
			LastUniversalTimeSeconds = Level.UniversalTimeSeconds;
		}

		DeltaUniversalTime = Level.UniversalTimeSeconds - LastUniversalTimeSeconds;

		// Update icon rotation.
		IconRotation.Yaw += DeltaUniversalTime * 6000;

		super.DrawGBXHud( aCanvas, Hud, Fonts, nPass );
		//RenderTag(aCanvas,Hud);

		LastUniversalTimeSeconds = Level.UniversalTimeSeconds;
	}

Begin:

	// Flash the highlights a few times.
	if (bIsAssaultCommand){
		MyIconBack = AssaultIcon; //NAC: added new assault icon
	}
	for( iCount = 0; iCount < 6; ++iCount )
	{
		if(( iCount & 1 ) == 0 )	// Even number
		{
			MyIcon.DrawColor = UnitBackgroundColors[1];
			MyIconBack.DrawColor = UnitBackgroundColors[1];
		}
		else
		{
			MyIcon.DrawColor = UnitBackgroundColors[2];
			MyIconBack.DrawColor = UnitBackgroundColors[2];
		}

		Sleep( 0.06 );
	}

	// If assault order, use the bright color.
	if( bIsAssaultCommand )
	{
		MyIcon.DrawColor = UnitBackgroundColors[1];
		MyIconBack.DrawColor = UnitBackgroundColors[1];
	}

	// Tween to pale, then wait a moment.
	bTweening = true;

	TweenTimeStart = Level.UniversalTimeSeconds;
	TweenDuration  = DurationDisappear;

	TweenAlphaStart = CurrentAlpha;
	TweenScaleXStart = CurrentScaleX;
	TweenScaleYStart = CurrentScaleY;

	TweenAlphaEnd = 128;
	TweenScaleXEnd = CurrentScaleX;
	TweenScaleYEnd = TweenScaleXEnd;

	Sleep( ExecutingLingerTime );

	GotoState( 'Disappearing' );
}

simulated state AttachedToParent
{
	simulated function BeginState()
	{
		Global.BeginState();
		ShowRing( false );
	}

	simulated function vector GetWorldLocation( Canvas aCanvas )
	{
		local vector baseLoc, rightVec, camLocation;
		local float offsetSign, distCamera;

		if( AttachedParent == None )
		{
			Log( name $ "<" $ GetStateName() $ ">.GetWorldLocation( " $ aCanvas $ " ): WARNING: AttachedParent == None.", 'JMW' );
		}

		if( AttachedParent != None && AttachedParent.GetNumAttachedIcons() > 1 )
		{
			if(( iOrderedUnitSlot & 1 ) == 0 )
			{
				offsetSign = 1;
			}
			else
			{
				offsetSign = -1;
			}
		}
		else
		{
			offsetSign = 0;
		}

		//Log( name $ "<" $ GetStateName() $ ">.GetWorldLocation( " $ aCanvas $ " ): iOrderedUnit=" $ iOrderedUnit $ ", offsetSign=" $ offsetSign, 'JMW' );

		camLocation = GetCameraLocation( aCanvas );
		baseLoc = Super.GetWorldLocation( aCanvas );
		rightVec = Normal(( baseLoc - camLocation ) cross vect(0,0,1));

		distCamera = VSize( CamLocation - baseLoc );

		return baseLoc + GetScreenToWorldDelta( rightVec * ( offsetSign * PeerOffsetDistance ), distCamera );
	}

	// GBX:naj - added 2/23/04
	simulated function RenderIcon( Canvas aCanvas, gbxHud Hud )
	{
		if ( bIsAssaultCommand )
		{
			CurrentScaleX *= 1.2;
			CurrentScaleY *= 1.2;
			RenderAssaultArrows( aCanvas, Hud );
		}

		Super.RenderIcon( aCanvas, Hud );
	}
}

simulated state Attaching extends AttachedToParent
{

	simulated function BeginState()
	{
		Global.BeginState();

		bRenderIcon = true;

		bTweening = false;

		CurrentAlpha = MaxAlpha;

		MyIcon = UnitIcons[ iOrderedUnit ];

		ShowRing( false );

		// Target Order
		MyIconBack.DrawColor = UnitBackgroundColors[1];
	}

/*	function BeginState()
	{
		Super.BeginState();		
	}
*/

	simulated function UpdateIcons( vector AimLocation )
	{
		// Target Order
	}

	// GBX:naj - added 2/23/04
	simulated function RenderIcon( Canvas aCanvas, gbxHud Hud )
	{
		if ( bIsAssaultCommand )
		{
			CurrentScaleX *= AssaultSwellScale;
			CurrentScaleY *= AssaultSwellScale;
		}

		Super.RenderIcon( aCanvas, Hud );
	}

Begin:

	// Flicker the ring a few times toward target color

	for( iCount = 0; iCount < 7; ++iCount )
	{
		if(( iCount & 1 ) == 0 )	// Even number
		{
			MyIconBack.DrawColor = UnitBackgroundColors[1];
		}
		else
		{
			MyIconBack.DrawColor = UnitBackgroundColors[0];
		}

		Sleep( 0.08 );
	}

	GotoState( 'AttachedToParent' );
}

state Hidden
{
	simulated function BeginState()
	{
		ShowRing( false );
		bShow = false;
		Super.BeginState();
	}
}

state StowedAway extends Hidden
{
	simulated function Update(
		int ndxOrderedUnitSlot,
		byte ndxOrderedUnit, 
		bool IsAtValidPosition, 
		vector AimLocation, 
		InWorldIcon aTargetIcon, 
		gbxPawn aTargetPawn, 
		Vector GroundNormal )
	{
	}

	simulated function Show()
	{
	}

	simulated function Hide()
	{
	}

	simulated function ShowInternal()
	{
	}

	simulated function HideInternal()
	{
	}
}

simulated state Targetting extends AttachedToParent
{
	simulated function BeginState()
	{
		Global.BeginState();

		bRenderIcon = true;

		bTweening = false;

		CurrentAlpha = MaxAlpha;

		MyIcon = UnitIcons[ iOrderedUnit ];

		ShowRing( false );

		MyIconBack.DrawColor = UnitBackgroundColors[2];
	}

	simulated function Highlight()
	{
		MyIconBack.DrawColor = UnitBackgroundColors[1];
	}

	simulated function DeHighlight()
	{
		MyIconBack.DrawColor = UnitBackgroundColors[2];
	}

Begin:

	// Flash the highlights a few times.
	for( iCount = 0; iCount < 6; ++iCount )
	{
		if(( iCount & 1 ) == 0 )	// Even number
		{
			Highlight();
		}
		else
		{
			DeHighlight();
		}

		Sleep( 0.06 );
	}

	// Tween to pale
	bTweening = true;

	TweenTimeStart = Level.UniversalTimeSeconds;
	TweenDuration  = DurationDisappear;

	TweenAlphaStart = CurrentAlpha;
	TweenScaleXStart = CurrentScaleX;
	TweenScaleYStart = CurrentScaleY;
	TweenScaleXEnd = CurrentScaleX;
	TweenScaleYEnd = CurrentScaleY;

	TweenAlphaEnd = 128;

	GotoState( 'AttachedToParent' );
}

defaultproperties
{
	MyIconBack=(Icon=Texture't_interface_mb.hud.interface_comp',U=480,V=186,UL=32,VL=50,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.9,ScaleY=0.9,PivotU=0.5,PivotV=1.0)	// command_tab
	
	UnitBackgroundColors(0)=(R=99,G=117,B=165,A=255)	// normal
	UnitBackgroundColors(1)=(R=250,G=218,B=77,A=255)	// hi
	UnitBackgroundColors(2)=(R=176,G=57,B=30,A=255)		// red (target)

	UnitIcons(0)=(Icon=Texture't_interface_mb.hud.interface_comp',U=132,V=93,UL=40,VL=36,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.5,ScaleY=0.5,PivotU=0.5,PivotV=0.9)	// icon_team_assault
	UnitIcons(1)=(Icon=Texture't_interface_mb.hud.interface_comp',U=214,V=105,UL=40,VL=24,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.45,ScaleY=0.45,PivotU=0.5,PivotV=1.0)	// icon_team_fire
	UnitIcons(2)=(Icon=Texture't_interface_mb.hud.interface_comp',U=174,V=106,UL=40,VL=23,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.45,ScaleY=0.45,PivotU=0.5,PivotV=1.0)	// icon_team_tank

	TargetPawnIcon=(Icon=Texture't_interface_mb.hud.team_fire',U=0,V=0,UL=64,VL=64,DrawColor=(R=176,G=57,B=30,A=255),ScaleX=1,ScaleY=1,PivotU=0.5,PivotV=0.5)  //NAC: changed for new icon
	AssaultIcon=(Icon=Texture't_interface_mb.hud.team_assault',U=0,V=0,UL=64,VL=64,DrawColor=(R=176,G=57,B=30,A=255),ScaleX=1,ScaleY=1,PivotU=0.5,PivotV=0.5)  //NAC: added for new assault icon
	//AttackAssaultIcon=(Icon=Texture't_interface_mb.hud.interface_comp',U=480,V=186,UL=32,VL=50,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.9,ScaleY=0.9,PivotU=0.5,PivotV=1.0)	// command_tab NAC

	MaterialWidth=32
	MaterialHeight=64
	MaterialCenterU=0.5
	MaterialCenterV=1.0

	ScreenScaleX=0.9
	ScreenScaleY=0.9


// GBX:PAD: We can't set a value in DefaultProperties to an enum, so setting this up as such is a problem.  For now,
// I just going to let it use the render style that is set before trying to draw it.
//	RenderStyle=ERenderStyle.STY_Alpha
	CurrentDrawColor=(R=255,B=255,G=255,A=255)
	MaxAlpha=255
	DurationAppear=0.3
	DurationDisappear=0.2
	AppearScaleMultiplier=4
	DisappearScaleMultiplier=1.0

	LocationOffset=(Z=0.008)

	MinDistShow=0
	MaxDistShow=-1

	MaxDistClip=0
	MinSizeScalar=0.4
	MaxSizeScalar=1.0
	DistAtMaxSize=500
	DistAtMinSize=3000
	
	ExecutingLingerTime=2.0

	UpdateInterval=0
	OcclusionUpdateInterval=0

	RingMinScale=0.5
	RingMaxScale=2

	AttachToEdgeVOffset=0.5

	PeerOffsetDistance=0.006

	AssaultSwellScale=1.2


	MyArrowMaterial=material't_interface_mb.debug.AssaultIcon'
	ArrowMaterialWidth=64
	ArrowMaterialHeight=64
	ArrowMaterialU=0
	ArrowMaterialV=0


}
