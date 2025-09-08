class AIDebugCamera extends IAIDebugCamera
	native
	transient;


var protected gbxPlayerController	MyPlayerController;				// gbxPlayerController this camera is associated with
var protected gbxPawn				CurPawn, LastPawnOnOtherSide;
var protected int					ndxCurEnemy;
var protected int					ndxCurNode;
var protected ETeamIdentifier		CurTeam;
var protected Unit					CurUnit, LastUnitOnOtherSide;
var protected bool					bIsActive;
var protected bool					bIsPawnLevelView;
var protected bool					bIsTargetMode;
var protected bool					bIsPaused;
var protected bool					bZoomingUpwards;
var protected Texture				IconsTex;
var protected Vector				LastCameraLoc;
var protected Vector				DesiredCameraLoc;
var protected Rotator				LastCameraRot;
var protected float					CameraHeight;
var protected float					CameraMoveTime;
var protected float					TimeSeconds, MoveStartTime;
var protected float					XDistMiddleText, YDistMiddleText, XDistMiddleIcons, YDistMiddleIcons, 
									XDistLeftText1, YDistLeftText1, XDistLeftText2, YDistLeftText2, XDistLeftText3, YDistLeftText3,
									XDistLeftIcons1, YDistLeftIcons1, XDistLeftIcons2, YDistLeftIcons2,
									XDistLeftIcons3, YDistLeftIcons3, XDistNodeScore, YDistNodeScore,
									XDistEnemyDist, YDistEnemyDist, XDistExposure, YDistExposure;
var protected int					IconSizeBig, IconSizeMed, IconSizeSmall, TextScaleBig, TextScaleMed, TextScaleSmall;


cpptext
{
#ifndef SHIP
	virtual UBOOL IsActive();
#endif
}

simulated function LoadResources()
{
	IconsTex = Texture( DynamicLoadObject("t_interface_mb.debug.AIDebug_Icons", class'Texture') );
}

simulated function SetOwnerPlayerController( gbxPlayerController PC )
{
	MyPlayerController = PC;	
}

simulated function SetActive( bool bActive )
{
	if ( !bIsActive && bActive )
	{
		InitializeTeamUnitAndPawn();
		
		if ( CurUnit == None || CurPawn == None )
			return;	// Can't do anything; no units or pawns to show!

		bIsPawnLevelView = false;
		MyPlayerController.SetOraclePause( true );
		bIsPaused = true;

		LastCameraLoc = MyPlayerController.Pawn.Location;
		LastCameraRot = MyPlayerController.Pawn.Rotation;
	}

	bIsActive = bActive;

	if ( !bIsActive )
	{
		LastUnitOnOtherSide = None;
		LastPawnOnOtherSide = None;
		MyPlayerController.SetOraclePause( false );
		bIsPaused = false;
		bIsTargetMode = false;
		bIsPawnLevelView = false;
		CurUnit = None;
		CurPawn = None;
		CameraHeight = Default.CameraHeight;
		MyPlayerController.ConsoleCommand( "viewself" );
	}

	MoveStartTime = TimeSeconds;
}

simulated function TogglePause()
{
	MyPlayerController.SetOraclePause( !bIsPaused );
	bIsPaused = !bIsPaused;
}

simulated function bool IsActive()
{
	return bIsActive;
}

simulated function InitializeTeamUnitAndPawn()
{
	local int Attempt;
	local Unit aUnit;	

	if ( MyPlayerController != None && MyPlayerController.Pawn != None )
	{
		if ( MyPlayerController.Pawn.IsA( 'gbxPawn' ) )
			CurTeam = gbxPawn( MyPlayerController.Pawn ).PawnTeam;
		else
			CurTeam = TEAM_US;

		for( Attempt = 0; Attempt < 2; ++Attempt )
		{
			foreach MyPlayerController.DynamicActors( class'Unit', aUnit )
			{
				if ( aUnit.Leader != None && aUnit.Leader.PawnTeam == CurTeam && !aUnit.Leader.IsHumanControlled())
				{
					CurUnit = aUnit;
					CurPawn = CurUnit.Leader;								
					ndxCurEnemy = -1;
					ndxCurNode = -1;
					
					MyPlayerController.SetViewTarget( CurPawn );
					MyPlayerController.bBehindView = true;
					MyPlayerController.FixFOV();

					MoveStartTime = TimeSeconds;
				}			
			}		
			
			if ( CurUnit != None )
				break;
			else
			{
				// Switch team type and try again.
				if ( CurTeam == TEAM_US )
					CurTeam = TEAM_German;
				else
					CurTeam = TEAM_US;
			}
		}
	}
	else
	{
		log("NAJ**** "$Self.Name$" ; InitializeTeamUnitAndPawn: Warning: PC or PC's pawn are None. PC="$MyPlayerController$" ; Pawn="$MyPlayerController.Pawn, 'naj' );
	}
}

simulated function ToggleActive()
{
	SetActive( !bIsActive );
}

simulated function ToggleTeam() 
{
	local Unit aUnit, TempUnit;	
	local gbxPawn TempPawn;
	local Mind aMind;

	if ( !bIsActive )
	{
		SetActive( true );
		return;
	}	

	TempUnit = CurUnit;
	TempPawn = CurPawn;

	if ( CurTeam == TEAM_US )
		CurTeam = TEAM_German;
	else
		CurTeam = TEAM_US;

	// If in Targetting mode and an enemy is in view, toggle straight to that enemy.
	if ( bIsTargetMode && ndxCurEnemy != -1 )
	{
		// TBD: find the enemy and his unit.
		aMind = Mind( CurPawn.Controller );
		if ( aMind != None && aMind.AITracker != None && !aMind.AITracker.Enemies[ ndxCurEnemy ].Target.IsHumanControlled() )
		{
			CurPawn = aMind.AITracker.Enemies[ ndxCurEnemy ].Target;
			CurUnit = CurPawn.MyUnit;

			ndxCurEnemy = -1;
			LastPawnOnOtherSide = TempPawn;	

			MoveStartTime = TimeSeconds;

			MyPlayerController.SetViewTarget( CurPawn );
			MyPlayerController.bBehindView = true;
			MyPlayerController.FixFOV();
			return;
		}
	}	
	
	bIsPawnLevelView = false;

	if ( LastUnitOnOtherSide != None )
	{		
		CurUnit = LastUnitOnOtherSide;
		LastUnitOnOtherSide = TempUnit;		
	}
	else
	{
		foreach MyPlayerController.DynamicActors( class'Unit', aUnit )
		{
			if ( aUnit.Leader != None && aUnit.Leader.PawnTeam == CurTeam && !aUnit.Leader.IsHumanControlled() )
			{				
				CurUnit = aUnit;
				LastUnitOnOtherSide = TempUnit;
			}
		}
	}

	if ( LastPawnOnOtherSide == None )
		CurPawn = CurUnit.Leader;
	else
		CurPawn = LastPawnOnOtherSide;
	
	ndxCurEnemy = -1;
	ndxCurNode = -1;
	LastPawnOnOtherSide = TempPawn;	

	MoveStartTime = TimeSeconds;

	MyPlayerController.SetViewTarget( CurPawn );
	MyPlayerController.bBehindView = true;
	MyPlayerController.FixFOV();
}

simulated function ToggleUnit() 
{
	local Unit aUnit, FirstUnit;
	local bool bFound;

	if ( !bIsActive )
	{
		SetActive( true );
		return;
	}

	bIsPawnLevelView = false;

	// Find the next unit in the level that is of the same team as the currently-selected one.
	foreach MyPlayerController.DynamicActors( class'Unit', aUnit )
	{
		if ( FirstUnit == None && aUnit.SameTeamAsUnitIgnoreNeutrals( CurUnit ) && aUnit.Leader != None && !aUnit.Leader.IsHumanControlled())
		{
			FirstUnit = aUnit;			
		}

		if ( bFound )
		{
			if ( aUnit.SameTeamAsUnitIgnoreNeutrals( CurUnit ) && aUnit.Leader != None && !aUnit.Leader.IsHumanControlled() )
			{
				CurUnit = aUnit;
				CurPawn = CurUnit.Leader;
				ndxCurEnemy = -1;
				ndxCurNode = -1;

				MoveStartTime = TimeSeconds;

				MyPlayerController.SetViewTarget( CurPawn );
				MyPlayerController.bBehindView = true;
				MyPlayerController.FixFOV();
				return;
			}			
		}
		else if ( aUnit == CurUnit )
		{
			bFound = true;
		}
	}

	CurUnit = FirstUnit;
	CurPawn = CurUnit.Leader;
	ndxCurEnemy = -1;
	ndxCurNode = -1;

	MoveStartTime = TimeSeconds;

	MyPlayerController.SetViewTarget( CurPawn );
	MyPlayerController.bBehindView = true;
	MyPlayerController.FixFOV();
}

simulated function TogglePawn() 
{
	local gbxPawn aPawn, FirstPawn;
	local bool bFound;

	if ( !bIsActive )
	{
		SetActive( true );
		return;
	}

	if ( !bIsPawnLevelView )
	{
		bIsPawnLevelView = true;
		MoveStartTime = TimeSeconds;
		return;
	}
	
	foreach MyPlayerController.DynamicActors( class'gbxPawn', aPawn )
	{
		if ( FirstPawn == None && aPawn.MyUnit == CurPawn.MyUnit )
		{
			FirstPawn = aPawn;
		}

		if ( bFound )
		{
			if ( aPawn.MyUnit == CurPawn.MyUnit )
			{
				CurPawn = aPawn;
				ndxCurEnemy = -1;
				ndxCurNode = -1;
				MoveStartTime = TimeSeconds;

				MyPlayerController.SetViewTarget( CurPawn );
				MyPlayerController.bBehindView = true;
				MyPlayerController.FixFOV();
				return;
			}
		}
		else if ( aPawn == CurPawn )
		{
			bFound = true;
		}
	}

	CurPawn = FirstPawn;
	ndxCurEnemy = -1;
	ndxCurNode = -1;

	MyPlayerController.SetViewTarget( CurPawn );
	MyPlayerController.bBehindView = true;
	MyPlayerController.FixFOV();

	MoveStartTime = TimeSeconds;
}

simulated function ToggleEnemy()
{
	local Mind aMind;

	if ( bIsPawnLevelView && bIsTargetMode )
	{
		aMind = Mind( CurPawn.Controller );
		if ( aMind != None && aMind.TargetQueue.Length > 0 )
		{
			if ( ndxCurEnemy == -1 )
			{
				ndxCurEnemy = 0;
			}
			else
			{
				ndxCurEnemy = ( ndxCurEnemy + 1 ) % aMind.TargetQueue.Length;
				if ( ndxCurEnemy == 0 )
					ndxCurEnemy = -1;	// Cycle back to the CurPawn first before wrapping back around.
			}
		}		
	}

	MoveStartTime = TimeSeconds;
}

simulated function PrevNodeOrEnemy()
{	
	local Mind aMind;
	
	if ( bIsPawnLevelView )
	{
		aMind = Mind( CurPawn.Controller );
		if ( aMind != None )
		{
			if ( bIsTargetMode )
			{
				if ( aMind.TargetQueue.Length > 0 )
				{
					// Target mode: view the previous enemy.							
					if ( ndxCurEnemy > -1 )
						ndxCurEnemy--;						
					else			
						ndxCurEnemy = aMind.TargetQueue.Length-1;
				}
				else
				{
					ndxCurEnemy = -1;
				}
			}
			else
			{
				if ( aMind.AITracker != None && aMind.AITracker.MyPathNodes.Length > 0 )
				{
					// Node selection mode: View the previous pathnode.
					if ( ndxCurNode > -1 )
						ndxCurNode--;						
					else			
						ndxCurNode = aMind.AITracker.MyPathNodes.Length-1;
				}
				else
				{
					ndxCurNode = -1;
				}
			}
		}
	}

	MoveStartTime = TimeSeconds;
}

simulated function NextNodeOrEnemy()
{
	local Mind aMind;
	
	if ( bIsPawnLevelView )
	{
		aMind = Mind( CurPawn.Controller );
		if ( aMind != None )
		{
			if ( bIsTargetMode )
			{
				if ( aMind.TargetQueue.Length > 0 )
				{
					// Target mode: view the next enemy.			
					if ( ndxCurEnemy == -1 )
					{
						ndxCurEnemy = 0;
					}
					else
					{
						ndxCurEnemy = ( ndxCurEnemy + 1 ) % aMind.TargetQueue.Length;
						if ( ndxCurEnemy == 0 )
							ndxCurEnemy = -1;	// Cycle back to the CurPawn first before wrapping back around.
					}
				}
				else
				{
					ndxCurEnemy = -1;
				}
			}
			else
			{
				if ( aMind.AITracker != None && aMind.AITracker.MyPathNodes.Length > 0 )
				{
					// Node selection mode: View the next pathnode.
					if ( ndxCurNode == -1 )
					{
						ndxCurNode = 0;
					}
					else
					{
						ndxCurNode = ( ndxCurNode + 1 ) % aMind.AITracker.MyPathNodes.Length;
						if ( ndxCurNode == 0 )
							ndxCurNode = -1;	// Cycle back to the CurPawn first before wrapping back around.
					}
				}
				else
				{
					ndxCurNode = -1;
				}
			}
		}
	}

	MoveStartTime = TimeSeconds;
}

simulated function ToggleMode()
{
	bIsTargetMode = !bIsTargetMode;
	if ( !bIsTargetMode )
		ndxCurEnemy = -1;
	else
		ndxCurNode = -1;
}

simulated function ResetCamera() 
{
	local Mind aMind;

	if ( bIsPawnLevelView )
	{
		if ( bIsTargetMode && ndxCurEnemy > -1 )
		{
			aMind = Mind( CurPawn.Controller );
			if ( aMind != None && aMind.AITracker != None )
				DesiredCameraLoc = aMind.AITracker.Enemies[ndxCurEnemy].Target.Location;
			else
				DesiredCameraLoc = CurPawn.Location;
		}
		else if ( !bIsTargetMode && ndxCurNode > -1 )
		{
			aMind = Mind( CurPawn.Controller );
			if ( aMind != None && aMind.AITracker != None )
				DesiredCameraLoc = aMind.AITracker.MyPathNodes[ndxCurNode].Location;
			else
				DesiredCameraLoc = CurPawn.Location;
		}
		else
		{
			DesiredCameraLoc = CurPawn.Location;
		}
	}
	else
	{
		if ( CurUnit != None && CurUnit.FormationCenter != None )
			DesiredCameraLoc = GetLocation( CurUnit.FormationCenter );
		else
			DesiredCameraLoc = CurPawn.Location;
	}

	DesiredCameraLoc.Z += CameraHeight;
}

simulated function bool SpecialCalcView( out actor ViewActor, out vector CameraLocation, out rotator CameraRotation )
{
	local float T;
	
	ViewActor = MyPlayerController;

	ResetCamera();

	T = FClamp( ( TimeSeconds - MoveStartTime ) / CameraMoveTime, 0.0, 1.0 );
	CameraLocation = LastCameraLoc + T * ( DesiredCameraLoc - LastCameraLoc );

	CameraRotation.Pitch = -16384;
	
	LastCameraLoc = CameraLocation;
	LastCameraRot = CameraRotation;

	return true;
}

simulated function ToggleZoom()
{
	if ( CameraHeight >= 6000.0f )
		CameraHeight = 3000.0f;
	else if ( CameraHeight < 6000.0f && CameraHeight >= 3000.0f )
		CameraHeight = 2000.0f;
	else if ( CameraHeight < 3000.0f && CameraHeight >= 2000.0f )
		CameraHeight = 1000.0f;
	else
		CameraHeight = 6000.0f;

	MoveStartTime = TimeSeconds;
}

simulated function DrawGBXHud( canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass )
{
	local Mind aMind;
	local AIDebugTracker AITracker;

	aMind = Mind( CurPawn.Controller );
	if ( aMind != None && aMind.AITracker != None )
	{
		AITracker = aMind.AITracker;

		Canvas.Font = Hud.WargameFont;

		if ( bIsTargetMode )
		{
			DrawTargetModeHud( Canvas, nPass, bIsPawnLevelView, AITracker );
		}
		else
		{
			DrawMoveModeHud( Canvas, nPass, bIsPawnLevelView, AITracker );
		}
	}
}

simulated native function DrawMoveModeHud( canvas Canvas, int nPass, bool bIsPawnLevelView, AIDebugTracker AITracker );
simulated native function DrawTargetModeHud( canvas Canvas, int nPass, bool bIsPawnLevelView, AIDebugTracker AITracker );

//---------------------------------------------------------
//	GetLocation
//---------------------------------------------------------
function Vector GetLocation( ActorLite NavPoint )
{
	if ( NavPoint.bIsNavigationPoint )
		return NavigationPoint( NavPoint ).Location;
	else if ( NavPoint.bIsNavigationPointLite )
		return NavigationPointLite( NavPoint ).Location;
}

simulated event Tick( float DeltaTime )
{
	TimeSeconds += DeltaTime;	
}

defaultproperties
{
	XDistMiddleText=250.0
	YDistMiddleText=175.0
	XDistMiddleIcons=250.0
	YDistMiddleIcons=110
	XDistLeftText1=15.0
	YDistLeftText1=440.0
	XDistLeftText2=15.0
	YDistLeftText2=350.0
	XDistLeftText3=15
	YDistLeftText3=460.0
	XDistLeftIcons1=15
	YDistLeftIcons1=380
	XDistLeftIcons2=15
	YDistLeftIcons2=290
	XDistLeftIcons3=15
	YDistLeftIcons3=316
	IconSizeBig=64
	IconSizeMed=45
	IconSizeSmall=28
	TextScaleBig=1.0
	TextScaleMed=1.0
	TextScaleSmall=1.0
	CameraHeight=3000.0
	XDistNodeScore=-10
	YDistNodeScore=-25
	XDistEnemyDist=-10
	YDistEnemyDist=-100
	XDistExposure=-10
	YDistExposure=-45
	CameraMoveTime=4.0
}