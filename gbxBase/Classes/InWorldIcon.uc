class InWorldIcon extends Actor
	native
	placeable;




////////////////////////////////////////////////////////////////////////////////////////
/*	InWorldIcon

	The InWorldIcon class is a sprite with extra bonus features that are similar, but
	different, from those of a corona.

	Like a corona, an InWorldIcon can remain a constant on-screen size regardless of Z
	distance. Unlike a corona, an InWorldIcon can also scale *somewhat* but never
	get smaller than a certain size and never get bigger than another.

	Like a corona, an InWorldIcon is rendered in front of everything else but can be
	occluded by line traces. Unlike a corona, an InWorldIcon can opt never to be
	occluded, or to be occluded only at certain distance ranges.

	Like a corona, an InWorldIcon can render either as a normal texture or with a
	FinalBlend.

	Like a corona, InWorldIcons can fade in and out when appearing or disappearing.
	Unlike a corona, InWorldIcons can fade in and out in configurable ways, and
	can also add (in subclasses) additional animations and states.
*/
////////////////////////////////////////////////////////////////////////////////////////

var()	Canvas.CanvasIcon	MyIconBack;
var()	Canvas.CanvasIcon	MyIcon;



var()	protected Material	MyMaterial;
var()	int					MaterialWidth;		// TODO make private and internally calculated.
var()	int					MaterialHeight;		// TODO make private and internally calculated.
var()	float				MaterialCenterU;
var()	float				MaterialCenterV;
var()	int					MaterialU;
var()	int					MaterialV;
// GBX:PAD: We can't set a value in DefaultProperties to an enum, so setting this up as such is a problem.  For now,
// I just going to let it use the render style that is set before trying to draw it.
//var()	ERenderStyle		RenderStyle;

var()	float	MinSizeScalar;
var()	float	MaxSizeScalar;

var()	float	DistAtMaxSize;			// The distance at which the icon will be at its maximum size
var()	float	DistAtMinSize;			// The distance at which the icon will be at its smallest size (intervening distances are interpolated linearly).
var()	float	MaxDistClip;			// The farthest point at which intervening geometry clips (hides) the icon. This is based on intersection distance, not icon distance.
											// Beyond this point, the icon is not clipped by anything.
											// If this value is < 0, icon is always clipped by intervening geometry.
											// If 0, the icon is never clipped.
var()	float	MinDistShow;			// The minimum distance at which this icon is displayed. When it is nearer than this distance, it is hidden.
var()	float	MaxDistShow;			// The maximum distance at which this icon is displayed. When it is farther than this distance, it is hidden. Set to -1 to allow infinite range.

var()	protected bool bShow;					// True when the icon "wants" to be shown on a high level.
var()	bool	bOccluded;				// True when the icon cannot be shown due to occlusion (distance or linecheck).
var()	bool	bRenderIcon;			// True whenever the icon is rendered, which includes when it is disappearing.
var()	bool	bDisabled;

var()	byte	MaxAlpha;
var()   float	MaxScale;
var()	float	DurationAppear;
var()	float	DurationDisappear;
var()	float	AppearScaleMultiplier;
var()	float	DisappearScaleMultiplier;

var()	vector	LocationOffset;			// World space offset from this actor's location to draw the actual icon.

var()	Color	CurrentDrawColor;		// TODO Allow tweening of color rather than setting.

var()	float	UpdateInterval;
var()	float	OcclusionUpdateInterval;

var		int					 iAttachedParentSlot;
var		InWorldIcon			 AttachedParent;
var		array< InWorldIcon > AttachedIcons;

var		protected byte	CurrentAlpha;
var		protected float	CurrentScaleX;
var		protected float	CurrentScaleY;
var		protected float FalsePerspectiveScale;
var		protected float	NextUpdateTime;
var		protected float NextOcclusionUpdateTime;

var				rotator IconRotation;
var				rotator BackRotation;

var				  float ScreenScaleX;		// These affect screen size uniformly, not texel size.
var				  float ScreenScaleY;

// Internal Tween data
var		protected bool	bTweening;
var		protected float	TweenTimeStart;
var		protected float	TweenDuration;
var		protected float	TweenAlphaStart;
var		protected float	TweenAlphaEnd;
var		protected float	TweenScaleXStart;
var		protected float	TweenScaleXEnd;
var		protected float	TweenScaleYStart;
var		protected float	TweenScaleYEnd;

var float		m_flNextHudCalc;

var bool		bDestroyWhenNextHidden;

var     float			fOpacityMultiplier;

//var EUnitType targetingUnitType;		//NAC added this for access in InWorldUnitIcon
var Unit	TargetingUnit;				//NAC 1/3/05

////////////////////////////////////////////////////////////////////////////////////////
// API Functions
////////////////////////////////////////////////////////////////////////////////////////

simulated function bool IsShown()
{
	return bShow;
}

simulated function Show()
{
	if( !IsShown() )
	{
		//Log(self $ " InWorldIcon::Show() showing", 'BeaconsIcons');

		bShow = true;
		GotoState( 'Appearing' );
	}
}

simulated function Hide()
{
	if( IsShown() )
	{
		//Log(self $ " InWorldIcon::Hide() hiding", 'BeaconsIcons');

		bShow = false;
		GotoState( 'Disappearing' );
	}
}

simulated function SetMaterial( Material newMaterial )
{
	MyMaterial = newMaterial;
//	MaterialWidth = ???;		// TODO glean from MyMaterial.
//	MaterialHeight = ???;		// TODO glean from MyMaterial.
}


simulated function int GetNumAttachedIcons()
{
	local int i, iCount;

	for( i = 0; i < AttachedIcons.Length; i++ )
	{
		if( AttachedIcons[ i ] != None )
		{
			++iCount;
		}
	}
	return iCount;
}

simulated function Actor GetAssociatedActor() { return None; }
simulated function bool CanAcceptAttachmentsFrom( Pawn Attacher ) { return false; }

simulated function AttachIcon( InWorldIcon anIcon, optional int slot, optional bool bNoDestroy )
{
	if( anIcon == None )
	{
		return;
	}

	if( slot < AttachedIcons.Length && AttachedIcons[ slot ] != None && AttachedIcons[ slot ] != anIcon )
	{
		// Detach existing icon on this slot.
		DetachIcon( slot, bNoDestroy );
	}

	anIcon.AttachedParent = Self;
	anIcon.iAttachedParentSlot = slot;
	anIcon.GotoState( 'AttachedToParent' );

	AttachedIcons.Length = Max( AttachedIcons.Length, slot + 1 );
	AttachedIcons[ slot ] = anIcon;
}

simulated function DetachIcon( int slot, optional bool bNoDestroy )
{
	if( slot >= 0 && slot < AttachedIcons.Length )
	{
		AttachedIcons[ slot ].AttachedParent = None;
		AttachedIcons[ slot ].bDestroyWhenNextHidden = !bNoDestroy;
		if( !bNoDestroy )
		{
			AttachedIcons[ slot ].Hide();
		}

		AttachedIcons[ slot ] = None;
	}
}

simulated function DetachAllIcons( optional bool bNoDestroy )
{
	local int i;

	for( i = 0; i < AttachedIcons.Length; i++ )
	{
		AttachedIcons[ i ].AttachedParent = None;
		AttachedIcons[ i ].bDestroyWhenNextHidden = !bNoDestroy;
		if( !bNoDestroy )
		{
			AttachedIcons[ i ].Hide();
		}
	}

	AttachedIcons.Length = 0;
}

simulated function DetachFromParent( optional bool bNoDestroy )
{
	if( AttachedParent != None )
	{
		AttachedParent.DetachIcon( iAttachedParentSlot, bNoDestroy );
	}
}

////////////////////////////////////////////////////////////////////////////////////////
// Internal Implementation Functions
////////////////////////////////////////////////////////////////////////////////////////

simulated function SetOccluded( bool isOccluded )
{
	bOccluded = isOccluded;
}

simulated function bool IsShownInternal()
{
	return IsInState( 'Appearing' ) || IsInState( 'Shown' );
}

simulated function bool WantsShowInternal()
{
	return bShow && !bOccluded;
}

simulated function ShowInternal()
{
//	Log( name $ "<" $ GetStateName() $ ">.ShowInternal()", 'JMW' );

	if( !bShow )
	{
		Log( name $ "<" $ GetStateName() $ ">.ShowInternal() ERROR: Called without bShow == true", 'JMW' );
	}

	if( !IsShownInternal() )
	{
		GotoState( 'Appearing' );
	}
}

simulated function HideInternal()
{
	if( IsShownInternal() )
	{
		GotoState( 'Disappearing' );
	}
}

simulated function HideAndDestroy()
{
	if( bRenderIcon )
	{
		bDestroyWhenNextHidden = true;
		Hide();
	}
	else
	{
		Destroy();
	}
}

simulated function Destroyed()
{
	local PlayerController PC;
	local int i;

	if( AttachedParent != None )
	{
		DetachFromParent();
	}

	for( i = 0; i < AttachedIcons.Length; i++ )
	{
		AttachedIcons[ i ].Destroy();
	}

	// Unregister self with all local gbxHUDs.
	foreach DynamicActors( class'PlayerController', PC )
	{
		if( gbxHUD( PC.myHUD ) != None )
		{
			gbxHUD( PC.myHUD ).UnregisterInWorldIcon( self );
		}
	}

	TargetingUnit = None;  // prevent references to/in destroyed objects

	Super.Destroyed();
}

simulated function vector GetCameraLocation( Canvas aCanvas )
{
	local Vector camLoc;
	local Rotator camRot;
	local Actor viewActor;

	aCanvas.Viewport.Actor.PlayerCalcView( viewActor, camLoc, camRot );

	return camLoc;
}

simulated function float GetDistanceFromCamera( Canvas aCanvas )
{
	return VSize( GetCameraLocation( aCanvas ) - Location );
}

simulated function bool ShouldDrawForPlayer(PlayerController player)
{
	return bRenderIcon;
}

simulated function DrawGBXHud(canvas aCanvas, gbxHud Hud, FontInfo Fonts, int nPass)
{
	if (nPass == 0)
	{
		DoRenderCalculations( aCanvas );

		if( ShouldDrawForPlayer(Hud.PlayerOwner) )
		{
			//Log(self $ " InWorldIcon::DrawGBXHud() shoulddrawforplayer=true, rendering", 'BeaconsIcons');
			RenderIcon( aCanvas, Hud );
		}
		else if( bDestroyWhenNextHidden )
		{
			Destroy();
			return;
		}
	}
}

simulated function DoRenderCalculations( Canvas aCanvas )
{
	local Actor HitActor;
	local float DistCamera, DistHit, NormalizedDistForScale;
	local vector CamLocation, HitLocation, HitNormal, TargetLocation;
	local gbxPlayerController myPlayerController;

	//Log(self $ " InWorldIcon::DoRenderCalculations() begin", 'BeaconsIcons');

	CamLocation = GetCameraLocation( aCanvas );
	DistCamera = VSizeSquared( CamLocation - GetWorldLocation( aCanvas ) );

	if( aCanvas.Viewport.Actor == None || aCanvas.Viewport.Actor.Pawn == None || gbxPlayerController( aCanvas.Viewport.Actor ) == None )
	{
		// This icon isn't being rendered to any meaningful player.
		return;
	}

	myPlayerController = gbxPlayerController( aCanvas.Viewport.Actor );

	if( myPlayerController.ShouldRefuseIconOcclusion( Self ) )
	{
		// Player controller doesn't allow occlusion.
		SetOccluded( false );
	}
	else
	{
		// Distance based occlusion.
		if( DistCamera < MinDistShow * MinDistShow || ( MaxDistShow >= 0 && DistCamera > MaxDistShow * MaxDistShow ))
		{
			// Outside of show range. Disappear.
			SetOccluded( true );

			//Log(self $ " InWorldIcon::DoRenderCalculations() occluded due to out of range", 'BeaconsIcons');
		}
		else if( NextOcclusionUpdateTime < Level.UniversalTimeSeconds )
		{
			NextOcclusionUpdateTime = Level.UniversalTimeSeconds + OcclusionUpdateInterval;
			// Linecheck-based occlusion.
			TargetLocation = GetWorldLocation( aCanvas );
			HitActor = Trace( HitLocation, HitNormal, TargetLocation, CamLocation );

			if( HitActor == None )
			{
				SetOccluded( false );
			}
			else if( HitActor.IsA( 'TerrainInfo' ))
			{
				SetOccluded( true );

				//Log(self $ " InWorldIcon::DoRenderCalculations() occluded due to terrain info", 'BeaconsIcons');
			}
			else
			{
				DistHit = VSizeSquared( GetWorldLocation( aCanvas ) - HitLocation );

				SetOccluded( MaxDistClip >= 0 && DistHit > MaxDistClip * MaxDistClip );
			
				//if (bOccluded)
				//{
				//	Log(self $ " InWorldIcon::DoRenderCalculations() occluded due max dist clip", 'BeaconsIcons');
				//}
			}
	/*
			// Old system, based on dist from cam.
			{
				DistHit = VSizeSquared( HitLocation - CamLocation );
				SetOccluded( MaxDistClip < 0 || DistHit <= MaxDistClip * MaxDistClip );
			}
	*/
		}
	}

	// What state should we be in?

	if( WantsShowInternal() )
	{
		ShowInternal();
	}
	else
	{
		HideInternal();
	}

	// Do the rendering.

	if( bRenderIcon )
	{
		if( bTweening )
		{
			DoTweenCalculations();
		}

		aCanvas.DrawColor = CurrentDrawColor;
		aCanvas.DrawColor.A = CurrentAlpha * fOpacityMultiplier;
//		aCanvas.Style = Default.RenderStyle;

		// Compute actual scale to use.
		NormalizedDistForScale = FClamp( ( Sqrt( DistCamera ) - DistAtMaxSize ) / ( DistAtMinSize - DistAtMaxSize ), 0.0, 1.0 );
		FalsePerspectiveScale = Lerp( NormalizedDistForScale, MaxSizeScalar, MinSizeScalar );
	}
}

simulated function DoTweenCalculations()
{
	local float TweenProportion;		// How far along in the tween are we, range (0,1) where 0=start of tween and 1=end of tween.

	TweenProportion = FClamp(( Level.UniversalTimeSeconds - TweenTimeStart ) / TweenDuration, 0.0, 1.0 );

	CurrentAlpha	= TweenAlphaStart  + TweenProportion * ( TweenAlphaEnd  - TweenAlphaStart  );
	CurrentScaleX	= TweenScaleXStart + TweenProportion * ( TweenScaleXEnd - TweenScaleXStart );
	CurrentScaleY	= TweenScaleYStart + TweenProportion * ( TweenScaleYEnd - TweenScaleYStart );
}


simulated function vector GetScreenToWorldDelta( vector inVector, float distFromCam )
{
	local float fovRadians;

	fovRadians = Level.GetLocalPlayerController().FOVAngle / 180 * Pi;

	return inVector * ( distFromCam / Cos( fovRadians ));
}


simulated function vector GetWorldLocation( Canvas aCanvas )
{
	return Location + GetScreenToWorldDelta( LocationOffset, VSize( GetCameraLocation( aCanvas ) - Location ));		// inverse perspective scale
}

simulated function RenderIcon( Canvas aCanvas, gbxHud Hud )
{
	local vector screenPos;
	local float ScaleX, ScaleY;

	screenPos = aCanvas.ScreenProject(GetWorldLocation( aCanvas ));

	//Log(self $ " InWorldIcon::RenderIcon() screenPos = " $ screenPos, 'BeaconsIcons');

	if (screenPos.Z < 1.0)
	{
		ScaleX = CurrentScaleX * FalsePerspectiveScale * Hud.flMinScaleX;
		ScaleY = CurrentScaleY * FalsePerspectiveScale * Hud.flMinScaleY;

		MyIconBack.DrawColor.A = CurrentAlpha * fOpacityMultiplier;
		MyIcon.DrawColor.A = CurrentAlpha * fOpacityMultiplier;

		//Log(self $ " InWorldIcon::RenderIcon() drawing" @ ScreenPos.X @ ScreenPos.Y @ ScaleX @ ScaleY @ CurrentScaleX @ CurrentScaleY @ FalsePerspectiveScale @ Hud.flMinScaleX @ Hud.flMinScaleY, 'BeaconsIcons');

		aCanvas.DrawCanvasIconComposite(	
							ScreenPos.X, ScreenPos.Y,
							ScaleX,
							ScaleY,
							MyIcon, 
							MyIconBack,
							IconRotation,
							BackRotation );
	}
}


simulated function PostNetBeginPlay()
{
	local PlayerController PC;

	Super.PostBeginPlay();

	// Register self with all local gbxHUDs.
	for( PC = Level.PlayerControllerList; PC != None; PC = PC.nextPlayerController )
	{
		if( gbxHUD( PC.myHUD ) != None )
		{
			gbxHUD( PC.myHUD ).RegisterInWorldIcon( self );
		}
	}
}


/*simulated function BeginState()		// TODO DEBUGGING
{
	Log( name $ "<" $ GetStateName() $ ">.BeginState()", 'JMW' );
}
*/

////////////////////////////////////////////////////////////////////////////////////////
// States
////////////////////////////////////////////////////////////////////////////////////////

simulated state Appearing
{
	simulated function BeginState()
	{
		//Log(self $ " InWorldIcon::BeginState()[Appearing]", 'BeaconsIcons');

		Global.BeginState();

	}

	simulated function StartTween()
	{
		//Log(self $ " InWorldIcon::StartTween()[Appearing] begin", 'BeaconsIcons');

		bRenderIcon = true;
		bTweening = true;

		// Setup tween.

		TweenTimeStart = Level.UniversalTimeSeconds;
		TweenDuration  = DurationAppear;

		TweenAlphaStart = 0;
		TweenScaleXStart = AppearScaleMultiplier;
		TweenScaleYStart = TweenScaleXStart;

		TweenAlphaEnd = MaxAlpha;
		TweenScaleXEnd = MaxScale;
		TweenScaleYEnd = TweenScaleXEnd;

		CurrentAlpha = 0;
		CurrentScaleX = TweenScaleXStart;
		CurrentScaleY = TweenScaleYStart;
	}

Begin:
	//Log(self $ " InWorldIcon::State Code[Appearing] begin", 'BeaconsIcons');
	// Wait a moment in case this is just a "click".
	Sleep( 0.1 );

	// Do the tween.
	StartTween();

	Sleep( TweenDuration );
	//Log(self $ " InWorldIcon::State Code[Appearing] end, going to Shown state", 'BeaconsIcons');
	GotoState( 'Shown' );
}

simulated state Shown
{
	simulated function BeginState()
	{
		//Log(self $ " InWorldIcon::BeginState()[Shown]", 'BeaconsIcons');
	
		Global.BeginState();

		bRenderIcon = true;

		bTweening = false;

		CurrentAlpha = MaxAlpha;
		CurrentScaleX = MaxScale;
		CurrentScaleY = CurrentScaleX;
	}
}


simulated state AttachedToParent
{
	simulated function bool IsShown()
	{
		return AttachedParent.IsShown();
	}

	simulated function Show()
	{
	}

	simulated function Hide()
	{
	}

	simulated function HideAndDestroy()
	{
		DetachFromParent();
	}

	simulated function SetOccluded( bool isOccluded )
	{
	}

	simulated function bool IsShownInternal()
	{
		return AttachedParent.IsShownInternal();
	}

	simulated function ShowInternal()
	{
	}

	simulated function HideInternal()
	{
	}

	simulated function DoRenderCalculations( Canvas aCanvas )
	{
		if( AttachedParent == None )
		{
			Log( name $ "<" $ GetStateName() $ ">.DoRenderCalculations(): WARNING: AttachedParent == None.", 'JMW' );
			Destroy();
			return;
		}
		bShow = AttachedParent.bShow;
		bOccluded = AttachedParent.bOccluded;
		bRenderIcon = AttachedParent.bRenderIcon;
		CurrentAlpha	= AttachedParent.CurrentAlpha;	// TODO offset
		CurrentScaleX	= AttachedParent.CurrentScaleX; // TODO offset
		CurrentScaleY	= AttachedParent.CurrentScaleY; // TODO offset

		aCanvas.DrawColor = CurrentDrawColor;
		aCanvas.DrawColor.A = CurrentAlpha * fOpacityMultiplier;
//		aCanvas.Style = Default.RenderStyle;

		// Compute actual scale to use.
		FalsePerspectiveScale = AttachedParent.FalsePerspectiveScale;
	}
}

simulated state Disappearing
{
	simulated function BeginState()
	{
		//Log(self $ " InWorldIcon::BeginState()[Disappearing]", 'BeaconsIcons');

		Global.BeginState();

		// Setup tween.

		bTweening = true;

		TweenTimeStart = Level.UniversalTimeSeconds;
		if( Level.NetMode == NM_ListenServer || Level.NetMode == NM_Client )
			TweenDuration  = 0;
		else
			TweenDuration  = DurationDisappear;

		TweenAlphaStart = CurrentAlpha * fOpacityMultiplier;
		TweenScaleXStart = CurrentScaleX;
		TweenScaleYStart = CurrentScaleY;

		TweenAlphaEnd = 0;
		TweenScaleXEnd = DisappearScaleMultiplier;
		TweenScaleYEnd = TweenScaleXEnd;
	}

Begin:
	//Log(self $ " InWorldIcon::State Code[Disappearing] begin", 'BeaconsIcons');
	Sleep( TweenDuration );
	//Log(self $ " InWorldIcon::State Code[Disappearing] end, going to Hidden state", 'BeaconsIcons');
	GotoState( 'Hidden' );
}

auto simulated state Hidden
{
	simulated function BeginState()
	{
		//Log(self $ " InWorldIcon::BeginState()[Hidden]", 'BeaconsIcons');

		Global.BeginState();

		// GBX:PAD: It's possible that a low frame rate bogged things down enough to the point where tweening didn't
		// finish in time, so make sure to set these to their target values so that we don't have ghost images hanging
		// around.
		CurrentAlpha	= TweenAlphaEnd;
		CurrentScaleX	= TweenScaleXEnd;
		CurrentScaleY	= TweenScaleYEnd;

		bRenderIcon = false;
		bTweening = false;
	}
}

defaultproperties
{
	bStatic=false
	bHidden=true
	bNoDelete=false
	CollisionRadius=+00024.000000
	CollisionHeight=+00024.000000

	MyMaterial=Texture't_interface_mb.debug.FC_RedLight'
	MaterialWidth=64
	MaterialHeight=64
	MaterialCenterU=0.5
	MaterialCenterV=0.5
	MaterialU=0
	MaterialV=0

	MyIcon=(DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.5,PivotV=0.5)
	MyIconBack=(DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.5,PivotV=0.5)
	//AttackAssaultIcon=(DrawColor=(R=0,G=255,B=255,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.5,PivotV=0.5)

// GBX:PAD: We can't set a value in DefaultProperties to an enum, so setting this up as such is a problem.  For now,
// I just going to let it use the render style that is set before trying to draw it.
//	RenderStyle=ERenderStyle.STY_Alpha
	CurrentDrawColor=(R=255,B=255,G=255,A=255)
	MaxAlpha=128
	MaxScale=1.0
	DurationAppear=0.5
	DurationDisappear=0.5
	AppearScaleMultiplier=4
	DisappearScaleMultiplier=0.1

	ScreenScaleX=1.0
	ScreenScaleY=1.0

	MinDistShow=0
	MaxDistShow=-1

	MaxDistClip=5000
	MinSizeScalar=0.7
	MaxSizeScalar=1.0
	DistAtMaxSize=2000
	DistAtMinSize=3000

	FalsePerspectiveScale=1.0

	OcclusionUpdateInterval=1.0

	bDisabled=false
	
	fOpacityMultiplier = 1.0

	//targetingUnitType=UnitType_None;	//NAC added default value
}
