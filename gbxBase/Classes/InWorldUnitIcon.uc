class InWorldUnitIcon extends InWorldAttachTarget
	native;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx



var   Unit  MyUnit;
var() Color ClockColorUnsuppressed;
var() Color ClockColorSuppressed;
var   Color CurrentClockColor;
var() Color BackgroundColor;
var   Color CurrentBackgroundColor;
var   float ClockPercentage;
var   int   ReplicatedClockPercentage;
var   bool  ShouldFlashClock;
var   int   ReplicatedShouldFlashClock;
var   int   LastReplicatedShouldFlashClock;
var() Color FlashColor;
var() float FlashLerpAlpha;

var	  bool	bOrderMode;
var   bool  bIsSuppressed;

var()	protected Material	MyClockMaterial;
var()	int					ClockMaterialWidth;		// TODO make private and internally calculated.
var()	int					ClockMaterialHeight;		// TODO make private and internally calculated.
var()	int					ClockMaterialU;
var()	int					ClockMaterialV;

var()	Canvas.CanvasIcon	IconClock;
var()	Canvas.CanvasIcon	IconUSUnit;
var()	Canvas.CanvasIcon	IconGermanUnit;
var()	Canvas.CanvasIcon	IconUnitBack;

//NAC+: added the following variables for targeted UnitIcon attachment
var	Canvas.CanvasIcon	AttackAssaultIcon;  //NAC: added for assault
var byte	bTargeted;			//NAC: is this unit targeted?
var float	PeerOffsetDistance;
var   Color UnitAttacking;
var   Color UnitAssaulting;
//NAC-

var()	Color				BackgroundUSColor;
var()	Color				BackgroundGermanColor;

replication
{
	reliable if( bNetDirty && (Role==ROLE_Authority) )
        MyUnit, bIsSuppressed;
        
	unreliable if( bNetDirty && (Role==ROLE_Authority) )
        ReplicatedClockPercentage, ReplicatedShouldFlashClock;
}


simulated function SetOrderMode( bool bOrdering )
{
	bOrderMode = bOrdering;

	if( bOrderMode )
	{
		MinDistShow = 0;
		Show();
	}
	else
	{
		MinDistShow = default.MinDistShow;
		Hide();
	}
}

simulated function SetSuppressed( bool bSuppressed )
{
	// The first time the unit goes from unsuppressed to suppressed, take all of the "red" out of the color.
	if ( !bIsSuppressed && bSuppressed )
	{
		CurrentClockColor.R = 255;
		CurrentClockColor.G = 255;
		CurrentClockColor.B = 255;
	}

	if (bIsSuppressed != bSuppressed)
	{
		bIsSuppressed = bSuppressed;
	}
}

simulated function DoRenderCalculations( Canvas aCanvas )
{	
	if( MyUnit != None &&
		aCanvas.Viewport.Actor != None &&
		aCanvas.Viewport.Actor.Pawn != None &&
		gbxPawn( aCanvas.Viewport.Actor.Pawn ).MyUnit != None )
	{
		// If the unit is empty, don't even think about showing it.
		// (If we show an empty unit, what team do we give it? -- it will show up as american even if its previous occupants were German.
		if( !MyUnit.AnyLivingMembers() )
		{
			bRenderIcon = false;
		}
		else if( gbxPlayerController( aCanvas.Viewport.Actor ).ShowUnitIcon( self ))
		{
			Show();
		}
		else
		{
			Hide();
		}
	}
	else
	{
		bRenderIcon = false;
	}

	Super.DoRenderCalculations( aCanvas );
}

simulated function DrawGBXHud(canvas aCanvas, gbxHud Hud, FontInfo Fonts, int nPass)
{
	if (nPass == 0)
	{
		DoRenderCalculations( aCanvas );

		if( bRenderIcon )
		{

			if( gbxPlayerController( aCanvas.Viewport.Actor ) != None && 
				gbxPlayerController( aCanvas.Viewport.Actor ).ShouldShowSuppressionClockForUnitIcon( self ) )
			{
				if (ShouldFlashClock == true)
				{
					CurrentClockColor = FlashColor;
					ShouldFlashClock = false;
				}
								
				// Render the clock.
				if ( bIsSuppressed )
				{
					CurrentClockColor.R = Lerp( FlashLerpAlpha, CurrentClockColor.R, ClockColorSuppressed.R );
					CurrentClockColor.G = Lerp( FlashLerpAlpha, CurrentClockColor.G, ClockColorSuppressed.G );
					CurrentClockColor.B = Lerp( FlashLerpAlpha, CurrentClockColor.B, ClockColorSuppressed.B );
				}
				else
				{
					CurrentClockColor.R = Lerp( FlashLerpAlpha, CurrentClockColor.R, ClockColorUnsuppressed.R );
					CurrentClockColor.G = Lerp( FlashLerpAlpha, CurrentClockColor.G, ClockColorUnsuppressed.G );
					CurrentClockColor.B = Lerp( FlashLerpAlpha, CurrentClockColor.B, ClockColorUnsuppressed.B );
				}

				CurrentClockColor.A = CurrentAlpha * fOpacityMultiplier;

				CurrentBackgroundColor.A = Min( CurrentAlpha * fOpacityMultiplier, BackgroundColor.A );

				RenderClockBackground( aCanvas, Hud );

				RenderClock( MyClockMaterial, ClockMaterialU, ClockMaterialV, ClockMaterialWidth, ClockMaterialHeight, GetWorldLocation( aCanvas ), 0.5 * 54 * CurrentScaleX * FalsePerspectiveScale * ScreenScaleX * Hud.flMinScaleX, ClockPercentage, aCanvas );
				
				if (bTargeted > 0){ //NAC: If we are targeted then we need to render the appropriate targeted unit tags above the suppression clock
					if (GetNumAttachedIcons() >0){
						RenderTag(aCanvas,Hud);
					}
				}

				MyIcon = IconClock;
				MyIconBack = default.MyIconBack;

				// Ensure that the clock "ring" is set as the normal icon to render.
				MaterialWidth = default.MaterialWidth;
				MaterialHeight = default.MaterialHeight;
				MaterialU = default.MaterialU;
				MaterialV = default.MaterialV;

				ScreenScaleX = default.ScreenScaleX;
				ScreenScaleY = default.ScreenScaleY;

				RenderIcon( aCanvas, Hud );




			}
		}
		
		ShouldFlashClock = false;
	}
}

simulated function RenderClockBackground( Canvas aCanvas, gbxHud Hud )
{
	local Color canvasOldColor;

	canvasOldColor = aCanvas.DrawColor;

	// Render the clock background.
	aCanvas.DrawColor = CurrentBackgroundColor;

	aCanvas.DrawTile3D(
		Material't_interface_mb.hud.interface_comp',
		GetWorldLocation( aCanvas ),
		MaterialWidth * CurrentScaleX * FalsePerspectiveScale * ScreenScaleX * Hud.flMinScaleX,
		MaterialHeight * CurrentScaleY * FalsePerspectiveScale * ScreenScaleY * Hud.flMinScaleY,
		192, 132,
		46, 46,
		MaterialCenterU, MaterialCenterV );

	aCanvas.DrawColor = canvasOldColor;
}

//NAC+ added functions: setTargeted, setUntargeted, RenderTag, and GetTagWorldLocation for rendering attached target tags
//NAC: this function sets the unit to being targeted and will then attach icons necessary
simulated function setTargeted(Unit u)
{
	local   InWorldIcon			TargetTag;
	local int i, aIdx;
	local bool bAlreadyAttached;
	local byte myType;
	
	aIdx = AttachedIcons.Length;

	for( i = 0; i < AttachedIcons.Length; i++ )
	{
		if( AttachedIcons[ i ] == None )
		{
			aIdx = i;
			continue;
		}

		if( AttachedIcons[ i ].TargetingUnit == u )
		{
			bAlreadyAttached = true;
			break;
		}
	}

	if( !bAlreadyAttached )
	{
		if (TargetTag == None)
		{
			TargetTag = Spawn( class'InWorldOrderIcon');
			TargetTag.TargetingUnit = u;
		}

		TargetTag.MyIconBack = AttackAssaultIcon;
		TargetTag.MyIcon = u.TargetOrderIcon.UnitIcons[ u.UnitType ];

		AttachIcon( TargetTag, aIdx );

		myType = aIdx << 1;

  		if( myType == 0 )
		{
			myType = 1;
		}

		bTargeted = bTargeted | myType;
	}
}

//NAC: this function will remove the an attached icon of type passed in from the suppression clock
simulated function setUntargeted(Unit u)
{
	local int i;
	local byte myType;

	for( i = 0; i < AttachedIcons.Length; i++ )
	{
		if( AttachedIcons[ i ].TargetingUnit == u )
		{
			DetachIcon( i, false );

			myType = i << 1;

  			if( myType == 0 )
			{
				myType = 1;
			}
			
			bTargeted = bTargeted & ~myType;

			break;
		}
	}
}

//NAC: this function renders the unit target tag above the suppression clock
simulated function RenderTag( Canvas aCanvas, gbxHud Hud )
{
	local vector screenPos;
	local float ScaleX, ScaleY;
	local int i, count;
	local byte j;
	local float XL,YL;

	count = 0;
	screenPos = aCanvas.ScreenProject(GetWorldLocation( aCanvas ));
	if (screenPos.Z < 1.0)
	{
		ScaleX = CurrentScaleX * FalsePerspectiveScale * Hud.flMinScaleX;
		ScaleY = CurrentScaleY * FalsePerspectiveScale * Hud.flMinScaleY;

		if (GetNumAttachedIcons()>0){
			if (GetNumAttachedIcons()==1){
				screenPos = aCanvas.ScreenProject(GetTagWorldLocation( aCanvas,i ));
				j=bTargeted>>1;
				if (AttachedIcons[j].TargetingUnit.GetNumLivingMembers()>0 ){
					if (AttachedIcons[j].TargetingUnit.bAssaultingTargetUnit){
						
						AttachedIcons[j].MyIconBack.DrawColor = UnitAssaulting;
					}
					else{
						AttachedIcons[j].MyIconBack.DrawColor = UnitAttacking;
					
					}
					aCanvas.CanvasIconSize(AttachedIcons[j].MyIconBack,  XL, YL, ScaleX, ScaleY/1.5);
					aCanvas.DrawCanvasIconComposite(	
							ScreenPos.X, ScreenPos.Y-YL,
							ScaleX,
							ScaleY,
							AttachedIcons[j].MyIcon, 
							AttachedIcons[j].MyIconBack,
							IconRotation,
							BackRotation );				
				}
			}
			else{
				for (i=0;i<AttachedIcons.Length;i++){
					if (AttachedIcons[i] != None && AttachedIcons[i].TargetingUnit.GetNumLivingMembers()>0){ //&& AttachedIcons[i].TargetingUnit.AssignedTargetUnit !=None
						screenPos = aCanvas.ScreenProject(GetTagWorldLocation( aCanvas,count ));
						aCanvas.CanvasIconSize(AttachedIcons[i].MyIconBack,  XL, YL, ScaleX, ScaleY/1.5);
						++count;
						if (AttachedIcons[i].TargetingUnit.bAssaultingTargetUnit){
							AttachedIcons[i].MyIconBack.DrawColor = UnitAssaulting;
						}
						else
							AttachedIcons[i].MyIconBack.DrawColor = UnitAttacking;

						aCanvas.DrawCanvasIconComposite(	
							ScreenPos.X, ScreenPos.Y - YL,
							ScaleX,
							ScaleY,
							AttachedIcons[i].MyIcon, 
							AttachedIcons[i].MyIconBack,
							IconRotation,
							BackRotation );
					}
				}
			}
			
		}
	}
}

simulated function vector GetTagWorldLocation( Canvas aCanvas, int iOrderedUnitSlot )
{
		local vector baseLoc, rightVec, camLocation;
		local float offsetSign, distCamera,FOV;
		local gbxPlayerController myPlayerController;

		if( GetNumAttachedIcons() > 1 )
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
		
		camLocation = GetCameraLocation( aCanvas );

		baseLoc = GetWorldLocation( aCanvas );
		rightVec = Normal(( baseLoc - camLocation ) cross vect(0,0,1));

		distCamera = VSize( CamLocation - baseLoc );
		
		myPlayerController = gbxPlayerController( aCanvas.Viewport.Actor );
		FOV =gbxWeapon(myPlayerController.Pawn.Weapon).ZoomFovMod;
		//special cases for weapons with sniper zoom
		if(FOV>35 && (myPlayerController.Pawn.Weapon.ClientState == WS_ZoomIn || myPlayerController.IsZoomed()) && myPlayerController.Pawn.Weapon.ClientState != WS_ZoomOut ){
			return baseLoc + GetScreenToWorldDelta( rightVec * ( offsetSign * (PeerOffsetDistance - 0.0045) ), distCamera );
		}
		else{
			
			return baseLoc + GetScreenToWorldDelta( rightVec * ( offsetSign * PeerOffsetDistance ), distCamera );
		}
}
//NAC-

simulated native final function RenderClock( material Mat, float U, float V, float UL, float VL, vector Center, float Radius, float Percentage, Canvas aCanvas );

function FlashPlayerSuppression( float amount )
{
	ShouldFlashClock = true;
	ReplicatedShouldFlashClock++;
}

simulated function Actor GetAssociatedActor() 
{ 
	return MyUnit; 
}

simulated function bool CanAcceptAttachmentsFrom( Pawn Attacher ) 
{ 
	return !MyUnit.SameTeamAs( Attacher ); 
}

simulated event PostNetReceive()
{	
	Super.PostNetReceive();
	
	if (Role < ROLE_Authority)
	{
		ClockPercentage = ReplicatedClockPercentage;
		
		if (ReplicatedShouldFlashClock != LastReplicatedShouldFlashClock)
		{
			ShouldFlashClock = true;
		}
		LastReplicatedShouldFlashClock = ReplicatedShouldFlashClock;
	}
}

defaultproperties
{
	LocationOffset=(Z=0.008)

	MaterialWidth=58
	MaterialHeight=58

	MyClockMaterial=material't_interface_mb.hud.interface_comp'		// solid_white
	ClockMaterialWidth=5
	ClockMaterialHeight=5
	ClockMaterialU=97
	ClockMaterialV=180

	IconClock=(Icon=Texture't_interface_mb.hud.interface_comp',U=412,V=147,UL=58,VL=58,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.5,PivotV=0.5)	// suppression_circle
	IconUSUnit=(Icon=Texture't_interface_mb.hud.interface_comp',U=276,V=99,UL=29,VL=29,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.5,ScaleY=1.5,PivotU=0.5,PivotV=0.5)	// icon_us_star
	IconGermanUnit=(Icon=Texture't_interface_mb.hud.interface_comp',U=305,V=99,UL=29,VL=29,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=1.5,ScaleY=1.5,PivotU=0.5,PivotV=0.5)	// icon_de_cross
	IconUnitBack=(Icon=Texture't_interface_mb.hud.interface_comp',U=192,V=131,UL=46,VL=46,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=1.5,ScaleY=1.5,PivotU=0.5,PivotV=0.5)	// bg_unit
	BackgroundUSColor=(R=88,G=108,B=47,A=255)
	BackgroundGermanColor=(R=181,G=56,B=41,A=255)

	ScreenScaleX=1.0
	ScreenScaleY=1.0

// GBX:PAD: We can't set a value in DefaultProperties to an enum, so setting this up as such is a problem.  For now,
// I just going to let it use the render style that is set before trying to draw it.
//	RenderStyle=ERenderStyle.STY_Alpha
	CurrentDrawColor=(R=255,B=255,G=255,A=255)
	MaxAlpha=255
	DurationAppear=0.3
	DurationDisappear=0.2
	AppearScaleMultiplier=4
	DisappearScaleMultiplier=1

	MinDistShow=400
	MaxDistShow=12000

	MaxDistClip=500
	MinSizeScalar=0.4
	MaxSizeScalar=0.6
	DistAtMaxSize=0
	DistAtMinSize=3000

	ClockColorSuppressed=(R=48,G=48,B=48,A=192)
	ClockColorUnsuppressed=(R=185,G=48,B=38,A=192)
	CurrentClockColor=(R=185,G=48,B=38,A=192)
	FlashColor=(R=255,B=255,G=255,A=255)
	FlashLerpAlpha=0.1
	ShouldFlashClock=false

	OcclusionUpdateInterval=0.5

	BackgroundColor=(R=255,G=255,B=255,A=64)
	CurrentBackgroundColor=(R=255,G=255,B=255,A=64)
	
	ReplicatedClockPercentage=0
	ReplicatedShouldFlashClock=0
	LastReplicatedShouldFlashClock=0
	bNetNotify=True
	bAlwaysRelevant=True
	RemoteRole=ROLE_AutonomousProxy

	bSkipActorPropertyReplication=true
	bOnlyDirtyReplication=true

	//NAC+ set the default values of stuff used for attached icons
	AttackAssaultIcon=(Icon=Texture't_interface_mb.hud.interface_comp',U=480,V=186,UL=32,VL=50,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.9,ScaleY=0.9,PivotU=0.5,PivotV=1.0)	// command_tab NAC
	bTargeted=0; 
	PeerOffsetDistance=0.006 
	TargetingUnit = None;
	UnitAttacking=(R=176,G=57,B=30,A=255)
	UnitAssaulting=(R=250,G=218,B=77,A=255)
	//NAC-
}

