class OracleCamera extends Object within gbxPlayerController
	native
	transient;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx

struct native SelectionIcon
{
	var Material		Icon;
	var int				U,V,UL,VL;
};

enum ESelectionIconType
{
	SIT_UNIT_MOVE,
	SIT_UNIT_FIRE,
	SIT_UNIT_TANK,
	SIT_UNIT_US_SOLDIER,
	SIT_UNIT_GERMAN_SOLDIER,
	SIT_BEACON,
	SIT_NONE,
};

enum ESelectionBackType
{
	SBT_US,
	SBT_DE,
	SBT_BEACON,
	SBT_NONE,
};

enum ETargetRank
{
	ET_Player,
	ET_FriendlyUnit,
	ET_KnownEnemyUnit,
	ET_Beacon,
	ET_Invalid
};

var protected gbxPlayerController	MyPlayerController;				// gbxPlayerController this camera is associated with
var protected gbxPawn				MyGbxPawn;
var protected Unit					MyUnit;

var array<Actor>	arrTargets;
var int			iTarget;		// Index to keep track of which unit is currently being viewed

var float		PreOracleFOV;		// Save the FOV that we were at before activating
var() float		FOVNormal;
var() float		FOVLessThanNormal;
var() float		FOVCloseUp;
var() float		FOVUnitFudge;
var() float		FOVLerp;
var() float		MaxFOVTargetDist;
var float		CurrentFOV;
var float		RealTimeBuffer;		// Save universaltimeseconds to calculate real delta time
var float		InitArcOffset;
var float		FooterOffset;
var float		SplitScreenFooterOffset;
var float		ArcVScale;
var float		SplitScreenArcVScale;
var float		CurHudTransTime;
var float		ActivateStartTime;
var float		TargetChangeTime;
var float		IconTransitionDirection;
var float		LastCalcViewTime;				// Used to calculate deltatime in SpecialCalcView
var float		LastaStrafe;					// these need to be saved for SpecialCalcView to be able to use them
var float		LastaForward;

const TIME_ACTIVATE_SECONDS = 1.5;
const TIME_ICON_SLIDE = 0.4;
const ICON_FULL_ALPHA_WINDOW = 35;
const ICON_ZERO_ALPHA_WINDOW = 55;

var bool		bWantOracleCamMode;
var bool		bActivatingUp;
var bool		bDrawHud;
var bool		bActivating;				// If true, the oracle cam is in the middle of activating OR deactivating.
var bool		bZoom;
var bool		bSimplified;				// Multiplayer wants to use a simplified version at the end of the game. 2004-06-24 JWS
var bool		bIsTrainingTextDisplayed;
var bool		bIsTransitioning;
var bool		bIsOccluded;
var bool		bIsInLevel;
var bool		bSitViewStartSoundStarted;
var bool		bFirstPassRotating;

var() Vector	ZenithOffsetCentered;		// Defines the offset from the player's camera to place the oracle cam, assuming no "float"
var Vector		ZenithFloatOffset;
var() float     ZenithOffsetLerp;
var Vector		CurrentZenithOffset;
var Vector		PreviousZenithOffset;

var() float		HudTransitionTime;	// Time it takes to transition HUD elements to full visibility/invisiblity

var() float		MaxOrbitRadius;
var() float		MaxOrbitTheta;
var() float		MaxFloatDistanceZ;
var() float		CameraGroundClearance;

var float		UnitLabelX;
var float		UnitLabelY;
var float		UnitLabelScaleX;
var float		UnitLabelScaleY;
var float		LastTimeSecs;
var float		GroundClearanceBuffer;

var string		SelectionFooterText;
const			ORACLE_HEADER_SCALE = 1.0;
const			ORACLE_FOOTER_SCALE = 0.9;
const			SELECTION_FOOTER_ICON_SCALE_FACTOR = 0.75;

var Cue			SitViewStart;
var Cue			SitViewEnd;
var Cue			SitViewLoop;
var Cue			ClickCue;
var int			iLoopHandle;

var transient gbxInspectorMan		selectionInspector;
var Canvas.CanvasIcon	selectionFooterIcons[6];
var Canvas.CanvasIcon	selectionFooterBacks[3];
var int					selectionFooterIconSize;

const			MAX_AFORWARD = 500;
const			MAX_ASTRAFE = 500;

const			BUTTON_INPUT_THRESH = 0.25;
const			STICK_BUTTON_INTERVAL = 0.5;

const			ARROW_FLASH_LENGTH = 0.15;

var float NextLeftRightButtonTime;
var float NextForwardBackButtonTime;
var float LeftArrowFlashTime;
var float RightArrowFlashTime;
var float ThetaBuffer;
var float MaxThetaRate;
var float ThetaAccelRate;
var float ThetaAccel;
var float MaxFloatRate;
var float FloatAccelRate;
var float FloatAccel;
var float GoalFOV;
var float OcclusionTestInterval;
var float NextOcclusionTestTime;

var float CameraRotSlerpScale;
var float CamSnapAccelRate;

var float CycleTargetFloatTime;
var float CycleTargetTime;
var float CycleTargetStartTime;

var config bool			bUseInspector;
var bool		bInitializedExecution;

var rotator SavedPlayerRotation;
var transient gbxPawn SavedGbxPawn;

var localized string FieldPromotionHeader;
var localized string FieldPromotionFooter;

var Rotator CamRotationalRateMP; // Rotator that defines how fast the camera is allowed to rotate about each axis
var Rotator CamRotationalRate; // Rotator that defines how fast the camera is allowed to rotate about each axis
var Rotator LastCameraRotation;
var Vector LastZenithOffset;
var Vector LastTargetLocation;
var Vector TargetOcclusionExtent;	// Box used for occlusion trace
var Actor	LastTargetActor;

var const int HorizFieldUU;
var const int VertFieldUU;

native function InitExecution();

simulated function bool IsActive()
{
	return bWantOracleCamMode || bActivating;
}

simulated function bool IsSimplified()
{
	return bSimplified;
}

simulated function bool IsInFieldPromotion()
{
	return false;
}

simulated function SetOwnerPlayerController( gbxPlayerController PC )
{
	MyPlayerController = PC;
	if( MyPlayerController == None )
	{
		Warn( self $ ".SetOwnerPlayerController() assigned None gbxPlayerController" );
	}
	else
	{
		MyGbxPawn = gbxPawn( MyPlayerController.Pawn );

		if( MyGbxPawn == None )
		{
			Warn( self $ ".SetOwnerPlayerController( " $ MyPlayerController $ " ) found None gbxPawn." );
		}
		else
		{
			MyUnit = MyGbxPawn.MyUnit;

			if( MyUnit == None )
			{
				Warn( self $ ".SetOwnerPlayerController( " $ MyPlayerController $ " ) found None Unit." );
			}
		}
	}

	log("SetOwnerPlayerController(): MyPlayerController = " $ MyPlayerController $ ", MyGbxPawn = " $ MyGbxPawn $ ", MyUnit = " $ MyUnit, 'MP');
}

simulated function Reactivate(optional bool simplified)
{
	bSimplified = simplified;

	if (bActivating)
	{
		bWantOracleCamMode = true;
		Level.Game.bOracleCamActive = bWantOracleCamMode;
	}
}

simulated function EnterFieldPromotionMode()
{
	//Log( " OracleCamera::EnterFieldPromotionMode()", 'MP' );
	if ( !bInitializedExecution )
	{
		InitExecution();
		bInitializedExecution = true;
	}

	GotoState('FieldPromotion');
}

simulated function LeaveFieldPromotionMode()
{
	//Log( " OracleCamera::LeaveFieldPromotionMode()", 'MP' );
	GotoState('');
}

simulated function ToggleActive(optional bool simplified)
{
	//Log(self $ " OracleCamera::ToggleActive() called", 'BeaconsIcons');

	//if ( Level.NetMode != NM_LISTENSERVER && Level.NetMode != NM_CLIENT )

	if ( Level.GetLocalPlayerController().GameReplicationInfo.GameType != GT_MULTIPLAYER )
	{
		if( bActivating )			// Refuse to toggle when in mid-activation sweep.
		{
			return;
		}
	}

	CameraRotSlerpScale = 1.0f;

	bWantOracleCamMode = !bWantOracleCamMode;
	if ((Level != None) && (Level.Game != None))
		Level.Game.bOracleCamActive = bWantOracleCamMode;		// TODO Get rid of global oracle cam setting, for split screen.

	if( bWantOracleCamMode )
	{
		StartActivate(simplified);
	}
	else
	{
		StartDeactivate();
	}

	log("ToggleActive(): bWantOracleCamMode = " $ bWantOracleCamMode $ ", bActivating = " $ bActivating, 'MP');
}

simulated function ToggleZoom()
{
	// Only works when oracle cam is "stable" -- not when it's absent or in the middle of activating or deactivating.
	if( bWantOracleCamMode && !bActivating )
	{
		bZoom = !bZoom;
	}
}

simulated function Actor GetCamTargetActor()
{
	local Actor TargetActor;

	if( iTarget < 0 || iTarget >= arrTargets.Length )
	{
		iTarget = 0;
		// GBX:PAD: These are really annoying in spectator mode in multiplayer, so lets ditch them.
//		Warn( self $ ".GetCamTargetActor() found iTarget out of range." );
		TargetActor = None;
	}
	else
	{
		TargetActor = arrTargets[ iTarget ];
	}

	return TargetActor;
}

simulated function vector GetCamTargetLocation()
{
	local Vector vecTarget;
	local Actor TargetActor;
	local Unit u;
	local Pawn TargetPawn;

	TargetActor = GetCamTargetActor();

	if( TargetActor == None )
	{
		// GBX:PAD: These are really annoying in spectator mode in multiplayer, so lets ditch them.
//		Warn( "OracleCamera.GetCamTargetLocation() found GetCamTargetActor() == None" );
		vecTarget = MyGbxPawn.Location;
	}

	// Don't use the unit centroid if it's an enemy player unit, because it includes the sub-unit weighting.
	// This causes the focus to be in strange places when you are trying to look at the other player.
	if( TargetActor.IsA('Unit') )
	{
		if( Level.NetMode != NM_StandAlone )
		{
			u = Unit( TargetActor );

			if( u.Members[ 0 ] != None && u.Members[ 0 ].IsA('gbxPlayerPawn') )
			{
				vecTarget = u.Members[ 0 ].Location;
			}
			else
			{
				Unit(TargetActor).CalculateUnitCentroid();
				vecTarget = Unit(TargetActor).GetUnitCentroid();
			}
		}
		else
		{
			vecTarget = Unit(TargetActor).GetUnitCentroid();
		}
	}
	else
	{
		vecTarget = TargetActor.Location;

		TargetPawn = Pawn(TargetActor);

		if (TargetPawn != None)
		{
			if (TargetPawn.bIsCrouched)
				vecTarget = TargetPawn.Location - (vect(0,0,1) * TargetPawn.CrouchHeight) + (vect(0,0,1) * TargetPawn.default.CollisionHeight);

			vecTarget += vect(0,0,1) * (TargetPawn.default.BaseEyeHeight / 2);
		}
	}

	return vecTarget;
}

simulated function StartActivate(optional bool simplified)
{
	local float DesiredTheta;
	local int i, j;
	local Unit TargetUnit;

	bSimplified = simplified;
	bActivating = true;
	bActivatingUp = true;
	bZoom = false;
	bFirstPassRotating = true;

	SavedPlayerRotation = MyPlayerController.Rotation;
	SavedGbxPawn = MyGbxPawn;

	if (!bSimplified)
	{
		if( SitViewStart == None )
		{
			if ( ( Level.NetMode == NM_ListenServer || Level.NetMode == NM_Client ) && !bSimplified )
				SitViewStart = LoadSound( "UI.SIT_VIEW_START_FAST" );
			else
				SitViewStart = LoadSound( "UI.SIT_VIEW_START" );
		}
		if( SitViewEnd == None )
		{
			if ( ( Level.NetMode == NM_ListenServer || Level.NetMode == NM_Client ) && !bSimplified )
				SitViewEnd = LoadSound( "UI.SIT_VIEW_END_FAST" );
			else
				SitViewEnd = LoadSound( "UI.SIT_VIEW_END" );
		}
		if( SitViewLoop == None )
		{
			SitViewLoop = LoadSound( "UI.SIT_VIEW_LOOP" );
		}
	}

	// PSV: 7/16/2005 No longer needed
	if ( Level.NetMode == NM_StandAlone )
		PauseAllSounds(true, false, true);

	ActivateStartTime = Level.UniversalTimeSeconds;
	LastCalcViewTime = Level.UniversalTimeSeconds;

	// Remember what the distance fade parameters were for the player's current zone.
	gbxHUD(MyPlayerController.MyHUD).ResetInspectors();
	selectionInspector = gbxHUD(MyPlayerController.MyHUD).GetNewInspector();
	selectionInspector.bNoSelfDelete = true;

	// Make sure the FOV is default
	if( MyPlayerController != None )
	{
		PreOracleFOV = MyPlayerController.DesiredFOV;
		MyPlayerController.DesiredFOV = FOVNormal;
		MyPlayerController.bBehindView = true;
		CurrentFOV = FOVNormal;
	}

	CurHudTransTime = 0;

	BuildTargetActorList();

	// turn off alpha fogging on all targets so that they don't fade out because of distance
	for (i=0; i < arrTargets.Length; i++)
	{
		if (Unit(arrTargets[i]) != None)
		{
			TargetUnit = Unit(arrTargets[i]);

			for (j=0; j < TargetUnit.MAX_MEMBERS; j++)
			{
				if (TargetUnit.Members[j] != None)
					TargetUnit.Members[j].bAlphaFogable = false;
			}
		}
		else if (Pawn(arrTargets[i]) != None)
		{
			arrTargets[i].bAlphaFogable = false;
		}
	}

	iTarget = 0;
	SelectSelf();  // always start with self as target (per Brian Martel 8/16/05)

	// If it's not in the list any longer, just use the player.
	// This used to find the closest objective in MP, but we decided we don't really want that behavior any longer 2005-02-07 JWS
	if( iTarget < 0 )
	{
		iTarget = 0;
	}

	OnTargetChanged();

	RealTimeBuffer = 0;

	CurrentZenithOffset = GetDesiredZenithOffset();

	// Setup desaturation effect
	MyPlayerController.BeginCamSituationalAwareness();
	MyPlayerController.SetOraclePause( true );

	// Init the max orbit

	if( Level.m_flSAViewOrbitTheta > 0.0 )
	{
		DesiredTheta = FClamp( Level.m_flSAViewOrbitTheta, 0.0, 180.0 ) * ( Pi / 180.0 );
		MaxOrbitTheta = FMin( DesiredTheta, default.MaxOrbitTheta );
	}

	LastTargetActor = GetCamTargetActor();
	LastTargetLocation = LastTargetActor.Location;

	CameraRotSlerpScale = 1.0f;

	GoalFOV = FOVNormal;
	ResetZenithOffset();

	// Trigger an event for LD's to hook into
	TriggerEvent( 'OracleStart', MyGbxPawn, MyGbxPawn );
}

simulated function StartDeactivate()
{
	local int i, j;
	local Unit TargetUnit;

	bActivating = true;
	bActivatingUp = false;
	bZoom = false;
	bSimplified = false;

	bSitViewStartSoundStarted = false;

	if( MyPlayerController != None)
		MyPlayerController.EndCamSituationalAwareness();

	DeactivateTeamShadows();

	// set alpha fogging on all targets back to their default value
	for (i=0; i < arrTargets.Length; i++)
	{
		if (Unit(arrTargets[i]) != None)
		{
			TargetUnit = Unit(arrTargets[i]);

			for (j=0; j < TargetUnit.MAX_MEMBERS; j++)
			{
				if (TargetUnit.Members[j] != None)
					TargetUnit.Members[j].bAlphaFogable = TargetUnit.Members[j].default.bAlphaFogable;
			}
		}
		else if (Pawn(arrTargets[i]) != None)
		{
			arrTargets[i].bAlphaFogable = arrTargets[i].default.bAlphaFogable;
		}
	}

	ActivateStartTime = Level.UniversalTimeSeconds;

	selectionInspector.bNoSelfDelete = false;
	selectionInspector.Hide();

	if( iLoopHandle != 0 )
	{
		StopSound( iLoopHandle );
		iLoopHandle = 0;
	}

	if (!bSimplified && !IsInFieldPromotion())
	{
		PlaySoundCue( SitViewEnd, SLOT_None,,true );
	}

	// PSV: 7/16/2005 No longer needed
	if ( Level.NetMode == NM_StandAlone )
		UnpauseAllSounds( true );

	GoalFOV =  MyPlayerController.DefaultFOV;
}

simulated function ResetZenithOffset()
{
	ThetaBuffer = 0.0;
	ThetaAccel = 0.0;
	FloatAccel = 0.0;
	ZenithFloatOffset *= vect(0,0,1);
}

simulated function DeactivateImmediately()
{
	bWantOracleCamMode = false;
	Level.Game.bOracleCamActive = false;

	StartDeactivate();

	OnDeactivateFinished();
}

simulated function AddTarget( Actor newTarget )
{
	// Returns true if the "new" target is actually an old one.
	local int ndxTarget;

	ndxTarget = -1;

	if( newTarget != None && !newTarget.bDeleteMe )
	{
		ndxTarget = FindTargetInArray( newTarget );
		if( ndxTarget < 0 )
		{
			// The target really is new. Add it.
			arrTargets.Length = arrTargets.Length + 1;
			ndxTarget = arrTargets.Length - 1;

			if (ndxTarget >= 0)
			{
				arrTargets[ ndxTarget ] = newTarget;
			}

			// GBX:naj - Had to put this here in order to get the S.A. Training stuff to work.
			iTarget = ndxTarget;
		}
	}
}

/* DEPRECATED.
simulated function ETargetRank GetTargetRank( Actor aTarget )
{
	if( gbxBeacons( aTarget ) != None )
	{
		return ET_Beacon;
	}
	else if( Unit( aTarget ) != None )
	{
		if( MyUnit.MyUnitController.IsUnitKnown( Unit( aTarget )))
		{
			return ET_KnownEnemyUnit;
		}
		else if( MyUnit.IsSubUnit( Unit( aTarget ) ))
		{
			return ET_FriendlyUnit;
		}
	}
	else if( aTarget == MyGbxPawn )
	{
		return ET_Player;
	}
	else
	{
		return ET_Invalid;
	}
}
*/

simulated function int GetClosestBeaconIndex()
{
	local int i, bIndex;
	local float bDist, lDist;

	lDist = -1.0f;
	bIndex = -1;

	for( i = 0; i < arrTargets.Length; ++i )
	{
		if( arrTargets[ i ].IsA('gbxBeacons') )
		{
			bDist = VSize( arrTargets[ i ].Location - MyGbxPawn.Location ) ;

			if( bIndex < 0 || lDist < 0.0f || bDist < lDist )
			{
				bIndex = i;
				lDist = bDist;
			}
		}
	}

	return bIndex;
}

simulated function int FindTargetInArray( Actor aTarget )
{
	local int i;

	for( i = 0; i < arrTargets.Length; ++i )
	{
		if( arrTargets[ i ] == aTarget )
		{
			return i;
		}
	}

	return -1;
}

simulated function CleanseTargetActorList()
{
	arrTargets.Length = 0;

/*	local int i;

	for( i = 0; i < arrTargets.Length; ++i )
	{
		if( arrTargets[ i ] == None || arrTargets[ i ].bDeleteMe )
		{
			arrTargets.Remove( i, 1 );
			--i;
		}
	}
*/
}

simulated function BuildTargetActorList()
{
	// Search through all actors finding ones that should be look targets for the oracle camera.
	local gbxBeacons aBeacon;
	local int i, j;
	local gbxPawn aNPCFriendly;
	local ETeamIdentifier myTeam;
	local MultiplayerUnit mpUnit;

	iTarget = 0;

	CleanseTargetActorList();

	// Add the player himself
	AddTarget( MyGbxPawn );
	MyGbxPawn.EnteringTacticalView();

	// Add enabled beacons.
	foreach AllActors( class'gbxBeacons', aBeacon )
	{
		if( !aBeacon.bNotInSAView && aBeacon.bEnabled && aBeacon.VisibleToPlayer(MyPlayerController) && !aBeacon.bExcludeFromOracleCam )
		{
			AddTarget( aBeacon );
		}
	}

	// Single player only needs to add the local player's enemy and friendly units
	if ( Level.NetMode != NM_LISTENSERVER && Level.NetMode != NM_CLIENT )
	{
		if( MyUnit != None )
		{
			// Add enemy units
			for( i = 0; i < MyUnit.MyUnitController.KnownEnemyUnits.Length; ++i )
			{
				if( MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit != None &&
					MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit.AnyLivingMembers() &&
					!MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit.bExcludeFromOracleCam )
				{
					AddTarget( MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit );
					for ( j = 0; j < MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit.GetNumLivingMembers(); j++ )
					{
						MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit.Members[j].EnteringTacticalView();
					}
				}
			}

			// Add friendly units
			for( i = 0; i < MyUnit.MAX_SUBUNITS; ++i )
			{
				if( MyUnit.SubUnits[ i ] != None )
				{
					if ( MyUnit.SubUnits[ i ].AnyLivingMembers() && !MyUnit.SubUnits[ i ].bExcludeFromOracleCam )
					{
						AddTarget( MyUnit.SubUnits[ i ] );
						for ( j = 0; j < MyUnit.SubUnits[ i ].GetNumLivingMembers(); j++ )
						{
							MyUnit.SubUnits[i].Members[j].EnteringTacticalView();
						}
					}
				}
			}

			// Add NPC friendlies/units not already added
			ForEach DynamicActors( class'gbxPawn', aNPCFriendly )
			{
				if( MyGbxPawn.SameTeamAs(aNPCFriendly) && aNPCFriendly.PawnTeam != TEAM_None && !aNPCFriendly.IsDead() && aNPCFriendly != MyGbxPawn && !aNPCFriendly.bExcludeFromOracleCam )
				{
					// If he's in a unit, add the unit.  If not, add the individual.
					if( aNPCFriendly.MyUnit != None  )
					{
						if( FindTargetInArray( aNPCFriendly.MyUnit ) < 0 )
						{
							AddTarget( aNPCFriendly.MyUnit );

							for ( j = 0; j < aNPCFriendly.MyUnit.GetNumLivingMembers(); j++ )
							{
								aNPCFriendly.MyUnit.Members[j].EnteringTacticalView();
							}
						}
					}
					else if( FindTargetInArray( aNPCFriendly ) < 0 )
					{
						AddTarget( aNPCFriendly );
						aNPCFriendly.EnteringTacticalView();
					}
				}
			}
		}
	}
	else
	{
		myTeam = MyGbxPawn.PawnTeam;

		// TODO Add ally enemy units; currently only local player's enemies are added
		if ( MyUnit != None )
		{
			// Add enemy units
			for( i = 0; i < MyUnit.MyUnitController.KnownEnemyUnits.Length; ++i )
			{
				if( MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit != None &&
					MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit.AnyLivingMembers() &&
					!MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit.bExcludeFromOracleCam )
				{
					AddTarget( MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit );
				}
			}
		}

		// Add friendly units
		ForEach DynamicActors(class'MultiplayerUnit', mpUnit)
		{
			if ( mpUnit != MyUnit && !mpUnit.bExcludeFromOracleCam )	// Don't add local player's unit
			{
				if ( mpUnit.AnyLivingMembers() )
				{
					if (mpUnit.SameTeamAsUnit(MyUnit))
					{
						AddTarget( mpUnit );
						for( j = 0; j<mpUnit.MAX_MEMBERS; j++ )
						{
							mpUnit.Members[j].EnteringTacticalView();
						}
					}
				}
			}
		}
	}

	OnTargetChanged();
}

simulated function DeactivateTeamShadows()
{
	local int i, j, len;
	local Unit aUnit;

	len = arrTargets.Length;

	for( i = 0; i < len; ++i )
	{
		if( arrTargets[i].IsA('Unit') )
		{
			aUnit = Unit( arrTargets[i] );

			for ( j = 0; j < aUnit.GetNumLivingMembers(); j++ )
			{
				aUnit.Members[j].LeavingTacticalView();
			}
		}
		else if( arrTargets[i].IsA('gbxPawn') )
		{
			gbxPawn( arrTargets[i] ).LeavingTacticalView();
		}
	}
}

simulated function UpdateTargetActorList()
{
	// Search through all actors finding ones that should be look targets for the oracle camera.
	local int i, len;
	local Actor CurrentTarget, oldTarget;
	//local Unit targetUnit;
	local MultiplayerUnit mpUnit;
	local gbxBeacons aBeacon;
	//local gbxPawn playerPawn;

	CurrentTarget = GetCamTargetActor();
	oldTarget = CurrentTarget;
	len = arrTargets.Length;

    /* Uncomment for debugging...
	for( i = 0; i < len; ++i )
	{
		targetUnit = Unit(arrTargets[i]);

		if ( targetUnit != None )
			Log("OracleCamera::UpdateTargetActorList() [Before update] arrTargets[" $i$ "] = " $targetUnit, 'PSV');
		else if ( gbxBeacons(arrTargets[i]) != None )
		{
			aBeacon = gbxBeacons(arrTargets[i]);
			Log("OracleCamera::UpdateTargetActorList() [Before update] arrTargets[" $i$ "] = " $aBeacon, 'PSV');
		}
		else
		{
			// must be a player
			playerPawn = gbxPawn(arrTargets[i]);
			Log("OracleCamera::UpdateTargetActorList() [Before update] arrTargets[" $i$ "] = " $playerPawn, 'PSV');
		}
	}
    */

	CleanseTargetActorList();

	// Add the player himself
	AddTarget( MyGbxPawn );

	// Add enabled beacons.
	foreach AllActors( class'gbxBeacons', aBeacon )
	{
		if ( MyGbxPawn != None )
		{
			if( !aBeacon.bNotInSAView && aBeacon.bEnabled && aBeacon.VisibleToPlayer(MyPlayerController) )
			{
				AddTarget( aBeacon );
			}
		}
	}

	if( MyUnit != None )
	{
		// Add enemy units
		for( i = 0; i < MyUnit.MyUnitController.KnownEnemyUnits.Length; ++i )
		{
			if( MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit != None &&
				MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit.AnyLivingMembers() )
			{
				AddTarget( MyUnit.MyUnitController.KnownEnemyUnits[ i ].EnemyUnit );
			}
		}
	}

	// Add friendly units
	ForEach DynamicActors(class'MultiplayerUnit', mpUnit)
	{
		if ( mpUnit != MyUnit )	// Don't add local player's unit
		{
			if ( mpUnit.AnyLivingMembers() )
			{
				if (mpUnit.SameTeamAsUnit(MyUnit))
				{
					AddTarget( mpUnit );
				}
			}
		}
	}

	len = arrTargets.Length;

	/* Uncomment for debugging...
        for( i = 0; i < len; ++i )
	{
		targetUnit = Unit(arrTargets[i]);

		if ( targetUnit != None )
			Log("OracleCamera::UpdateTargetActorList() [End update] arrTargets[" $i$ "] = " $targetUnit, 'PSV');
		else if ( gbxBeacons(arrTargets[i]) != None )
		{
			aBeacon = gbxBeacons(arrTargets[i]);
			Log("OracleCamera::UpdateTargetActorList() [End update] arrTargets[" $i$ "] = " $aBeacon, 'PSV');
		}
		else
		{
			// must be a player
			playerPawn = gbxPawn(arrTargets[i]);
			Log("OracleCamera::UpdateTargetActorList() [End update] arrTargets[" $i$ "] = " $playerPawn, 'PSV');
		}
	}
        */

	// Check to see if we need to fix up current target index
	for ( i = 0; i < arrTargets.Length; ++i )
	{
		if ( arrTargets[i] == CurrentTarget )
		{
			if ( i != iTarget )
			{
				iTarget = i;

				UpdateTargetsOpacity();
			}
		}
	}

	// Check to see if the current target no longer valid
	CurrentTarget = GetCamTargetActor();

	// make sure the current target is still in the list
	for ( i = 0; i < arrTargets.Length; ++i )
	{
		if ( arrTargets[i] == oldTarget )
			break;
	}

	if (i == arrTargets.Length)
		CycleNextTarget();

	if ( gbxBeacons(CurrentTarget) != None )
	{
		if ( !gbxBeacons(CurrentTarget).bEnabled )
		{
			// If the beacon we were watching gets disabled, cycle to another target.
			CycleNextTarget();
			//Log("OracleCamera::UpdateTargetActorList CurrentTarget: " $CurrentTarget$ " beacon is no longer enabled, cycling to next target.", 'PSV');
		}
	}
	else if ( Unit(CurrentTarget) != None )
	{
		if ( Unit(CurrentTarget).GetNumLivingMembers() <= 0 )
		{
			// If the unit we were watching gets totally wiped out, cycle to another target.
			CycleNextTarget();
			//Log("OracleCamera::UpdateTargetActorList CurrentTarget: " $CurrentTarget$ " unit is empty, cycling to next target.", 'PSV');
		}
	}
	else if ( gbxPawn(CurrentTarget) != None )
	{
		if ( gbxPawn(CurrentTarget).IsDead() )
		{
			// If the player we were watching gets killed, cycle to another target.
			CycleNextTarget();
			//Log("OracleCamera::UpdateTargetActorList CurrentTarget: " $CurrentTarget$ " player is dead, cycling to next target.", 'PSV');
		}
	}
	else
	{
		// CurrentTarget is no longer valid
		CycleNextTarget();
		//Log("OracleCamera::UpdateTargetActorList CurrentTarget: " $CurrentTarget$ " unit is no longer valid, cycling to next target.", 'PSV');
	}
}

simulated function OnTargetChanged( optional float direction )
{
	local float x, y, r;

	// Click the arrows if necessary

	if( direction < 0.0 )
	{
		LeftArrowFlashTime = Level.UniversalTimeSeconds + ARROW_FLASH_LENGTH;
	}
	else if( direction > 0.0 )
	{
		RightArrowFlashTime = Level.UniversalTimeSeconds + ARROW_FLASH_LENGTH;;
	}

	PlayClickSound();

	// Immediately hide the previous inspector if it's still visible
	if (selectionInspector != None && selectionInspector.IsVisible())
	{
		selectionInspector.Hide();
	}

	SelectionFooterText = GetCamTargetActor().GetHumanReadableName();

	TargetChangeTime = Level.UniversalTimeSeconds;
	IconTransitionDirection = direction;

	// Update opacity values for each item in target list
	UpdateTargetsOpacity();

	bIsTransitioning = true;

	// Reset the offset if we're out of bounds
	r = GetOrbitalRadius();

	CalculateOrbit( r, ThetaBuffer, x, y );

	if( abs( y ) > MaxOrbitRadius || abs( x ) > MaxOrbitRadius )
	{
		ResetZenithOffset();
	}

	CycleTargetStartTime = Level.UniversalTimeSeconds;
}

simulated function UpdateTargetsOpacity( optional float forceValue )
{
	local int itr;
	local gbxHUD myHUD;

	// Pass in forceValue > 0 to force an alpha value. Pass in forceValue < 0 to force an alpha value of 0.0.
	// Pass in forceValue == 0 (the default) to not force a value.

	myHUD = gbxHUD(MyPlayerController.MyHUD);

	// The current target is full opacity, others are 1/3 opaque
	for( itr=0; itr < MyHUD.InWorldIcons.Length; itr++ )
	{
		if ( iTarget >= arrTargets.Length )
		{
			continue;
		}
		if ( arrTargets[iTarget].IsA( 'gbxBeacons' ) )
		{
			if( forceValue != 0 )
			{
				if( forceValue > 0 )
				{
					myHUD.InWorldIcons[itr].fOpacityMultiplier = forceValue;
				}
				else
				{
					myHUD.InWorldIcons[itr].fOpacityMultiplier = 0;
				}
			}
			else
			{
				if ( myHUD.InWorldIcons[itr] == gbxBeacons(arrTargets[iTarget]).MyIcon )
					myHUD.InWorldIcons[itr].fOpacityMultiplier = 1.0;
				else
					myHUD.InWorldIcons[itr].fOpacityMultiplier = 0.33;
			}
		}
		else if ( arrTargets[iTarget].IsA( 'Unit' ) )
		{
			if( forceValue != 0 )
			{
				if( forceValue > 0 )
				{
					myHUD.InWorldIcons[itr].fOpacityMultiplier = forceValue;
				}
				else
				{
					myHUD.InWorldIcons[itr].fOpacityMultiplier = 0;
				}
			}
			else
			{
				if ( myHUD.InWorldIcons[itr] == Unit(arrTargets[iTarget]).MyInWorldIcon )
					myHUD.InWorldIcons[itr].fOpacityMultiplier = 1.0;
				else
					myHUD.InWorldIcons[itr].fOpacityMultiplier = 0.33;
			}
		}
		else
		{
			// Most likely a player...just set all to 1/3 opaque
			if( forceValue != 0 )
			{
				if( forceValue > 0 )
				{
					myHUD.InWorldIcons[itr].fOpacityMultiplier = forceValue;
				}
				else
				{
					myHUD.InWorldIcons[itr].fOpacityMultiplier = 0;
				}
			}
			else
			{
				myHUD.InWorldIcons[itr].fOpacityMultiplier = 0.33;
			}
		}
	}
}

simulated function SelectionInspectorUpdate(gbxHud Hud)
{
	local Actor TargetActor;
	local float showTime;

	if( selectionInspector.myHud == None)
	{
		selectionInspector.myHud = Hud;
	}

	if( !selectionInspector.IsVisible() )
	{
		TargetActor = GetCamTargetActor();

		if( bActivating )
		{
			// If just appearing, go slowly.
			showTime = TIME_ACTIVATE_SECONDS;
		}

		if( gbxPawn( TargetActor ) != None )
		{
			selectionInspector.ShowPanel(TargetActor,gbxPawn( TargetActor ).myInspectorClass,showTime,-1);
		}
		else if( Unit( TargetActor ) != None )
		{
			selectionInspector.ShowPanel(TargetActor,Unit(TargetActor).myInspectorClass,showTime,-1);
		}
		else if( (gbxBeacons( TargetActor ) != None) && ((Level.NetMode == NM_StandAlone) || (Hud.PlayerOwner.GameReplicationInfo.GameType == GT_SKIRMISH)))
		{
			selectionInspector.ShowPanel(TargetActor,class'gbxInspectorBeacon',showTime,-1);
		}
	}
}

simulated function GetUnitFooterIconType(out int footerIcon, out int footerBack, optional Actor TargetActor)
{
	local Unit lUnit;
	local ETeamIdentifier myTeam;	// PSV: 5/24/2004 Added "be-friendly-with-MP" support
	local ESelectionIconType resultIcon;
	local ESelectionBackType resultBack;

	if (TargetActor == None)
		TargetActor = GetCamTargetActor();

	myTeam = MyGbxPawn.PawnTeam;

	if( gbxPawn( TargetActor ) != None )
	{
		if ( myTeam == TEAM_US )
		{
			resultIcon = SIT_UNIT_US_SOLDIER;
			resultBack = SBT_US;
		}
		else
		{
			resultIcon = SIT_UNIT_GERMAN_SOLDIER;
			resultBack = SBT_DE;
		}
	}
	else if( Unit( TargetActor ) != None )
	{
		lUnit = Unit(TargetActor);

		if( !lUnit.AnyLivingMembers() )
		{
			// Everyone in this unit is dead.
			resultIcon = SIT_NONE;
			resultBack = SBT_NONE;
		}
		else if ( lUnit.UnitType == UnitType_Vehicle )
		{
			if (lUnit.SameTeamAsUnit(MyUnit))
			{
				resultIcon = SIT_UNIT_TANK;

				if ( myTeam == TEAM_US )
				{
					resultBack = SBT_US;
				}
				else
				{
					resultBack = SBT_DE;
				}
			}
			else
			{
				if ( myTeam == TEAM_US )
				{
					resultBack = SBT_DE;
				}
				else
				{
					resultBack = SBT_US;
				}
			}
		}
		else
		{
			// TODO empty unit
			if (lUnit.SameTeamAsUnit(MyUnit))
			{
				if (lUnit.UnitType == UnitType_Assault)
				{
					resultIcon = SIT_UNIT_MOVE;
				}
				else
				{
					resultIcon = SIT_UNIT_FIRE;
				}

				// TODO movement type for same-team units
				if ( myTeam == TEAM_US )
				{
					resultBack = SBT_US;
				}
				else
				{
					resultBack = SBT_DE;
				}
			}
			else
			{
				if ( myTeam == TEAM_US )
				{
					resultIcon = SIT_UNIT_GERMAN_SOLDIER;
					resultBack = SBT_DE;
				}
				else
				{
					resultIcon = SIT_UNIT_US_SOLDIER;
					resultBack = SBT_US;
				}
			}
		}
	}
	else if( gbxBeacons( TargetActor ) != None )
	{
		resultIcon = SIT_BEACON;
		resultBack = SBT_BEACON;
	}
	else if( OracleCamLookTarget( TargetActor ) != None )
	{
		resultIcon = SIT_UNIT_US_SOLDIER;
		resultBack = SBT_US;
	}
	else
	{
		resultIcon = SIT_NONE;
		resultBack = SBT_NONE;
	}

	footerIcon = int(resultIcon);
	footerBack = int(resultBack);
}

simulated function UnitSelect()
{
	local int i, currentUnit, newTarget;

	if( !bWantOracleCamMode || bActivating || MyGbxPawn == None)
		return;

	// see if the selection is in MyUnit
	currentUnit = -1;
	for (i=0; i<MyUnit.NumSubUnits; i++)
	{
		if (iTarget >= arrTargets.Length)
		{
			continue;
		}
		if (MyUnit.SubUnits[i] == arrTargets[iTarget])
		{
			currentUnit = i;
			break;
		}
	}

	if (currentUnit == -1)
	{
		// not found, just select the first one that's in the list
		for (i=0; i<MyUnit.NumSubUnits; i++)
		{
			newTarget = FindTargetInArray(MyUnit.SubUnits[i]);
			if (newTarget != -1 && iTarget != newTarget )
			{
				iTarget = newTarget;
				OnTargetChanged();
				break;
			}
		}
	}
	else
	{
		// found one, cycle through our units
		i = currentUnit + 1;

		while (true)
		{
			newTarget = FindTargetInArray(MyUnit.SubUnits[i]);
			if (newTarget != -1 && iTarget != newTarget )
			{
				iTarget = newTarget;
				OnTargetChanged();
				break;
			}

			i++;
			if (i >= MyUnit.NumSubUnits)
				i = 0;

			if (i == currentUnit)
				break;
		}
	}

//	MyUnit
}

simulated function SelectObjective()
{
	local int i, start;
	local int num_passes;

	if( !bWantOracleCamMode || bActivating || MyGbxPawn == None )
		return;

	// find the starting point
	i = 0;
	if ((iTarget < arrTargets.Length) && (gbxBeacons(arrTargets[iTarget]) != None))
	{
		i = iTarget + 1;
	}

	start = i;
	num_passes = 0;
	while (true)
	{
		if (gbxBeacons(arrTargets[i]) != None && iTarget != i )
		{
			iTarget = i;
			OnTargetChanged();
			break;
		}

		i++;
		if (i >= arrTargets.Length)
		{
			i = 0;
			num_passes++;

			if (num_passes >= 2)  // not found?
				break;
		}

		if (i == start)
			break;
	}
}

simulated function SelectSelf()
{
	local int i, start;
	local int num_passes;

	if( !bWantOracleCamMode || bActivating || MyGbxPawn == None )
		return;

	// find the starting point
	i = 0;
	if ((iTarget < arrTargets.Length) && (gbxPawn(arrTargets[iTarget]) != None))
	{
		i = iTarget + 1;
	}

	start = i;
	num_passes = 0;
	while (true)
	{
		if (gbxPawn(arrTargets[i]) != None && iTarget != i )
		{
			iTarget = i;
			OnTargetChanged();
			break;
		}

		i++;

		if (i >= arrTargets.Length)
		{
			i = 0;
			num_passes++;

			if (num_passes >= 2)  // not found?
				break;
		}

		if (i == start)
			break;
	}
}

simulated function CycleNextTarget()
{
	if ( Level.NetMode == NM_LISTENSERVER || Level.NetMode == NM_CLIENT )
	{
		if( MyGbxPawn == None)
		{
			return;
		}
	}
	else
	{
		if( !bWantOracleCamMode || bActivating || MyGbxPawn == None)
		{
			return;
		}
	}

	++iTarget;

	if( iTarget >= arrTargets.Length )
	{
		iTarget = 0;
	}

	OnTargetChanged( 1.0 );
}

simulated function CyclePrevTarget()
{
	if ( Level.NetMode == NM_LISTENSERVER || Level.NetMode == NM_CLIENT )
	{
		if( MyGbxPawn == None)
		{
			return;
		}
	}
	else
	{
		if( !bWantOracleCamMode || bActivating || MyGbxPawn == None)
		{
			return;
		}
	}

	--iTarget;

	if( iTarget < 0 )
	{
		iTarget = arrTargets.Length - 1;
	}

	OnTargetChanged( -1.0 );
}

simulated function bool ShouldDrawFooterIcons()
{
	local bool rslt;

	if (!bSimplified)
	{
		rslt = true;
	}
	else
	{
		rslt = false;
	}

	return rslt;
}

simulated function DrawGBXHud( canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass )
{
	local float RealDeltaTime;
	local float TransDelta;
	local float xPos, yPos, xArPos, yArPos, xArRotPos, yArRotPos, XL, YL, fIconScale, flScreenScaleX, flScreenScaleY;
	local int nNumIconsToDraw, nNumIconsRight, nNumIconsLeft, nCurrentIcon, footerIcon, footerBack;
	local float flHudTransitionTime, IconTransitionProportion, IconXSpacing, IconEdgeness;
	local float normalIconAlpha;
	local gbxBeacons beacon;

	if( Hud.bIsSplitScreen )
	{
		flScreenScaleX = Hud.flSplitScreenScale;
		flScreenScaleY = Hud.flSplitScreenScale;
	}
	else
	{
		flScreenScaleX = Hud.flMinScaleX;
		flScreenScaleY = Hud.flMinScaleY;
	}

	if( RealTimeBuffer == 0.0 )
		RealTimeBuffer = Level.UniversalTimeSeconds;

	if( Level.NetMode == NM_ListenServer || Level.NetMode == NM_Client )
		flHudTransitionTime = (HudTransitionTime/3.0);
	else
		flHudTransitionTime = HudTransitionTime;

	RealDeltaTime = Level.UniversalTimeSeconds - RealTimeBuffer;
	RealTimeBuffer = Level.UniversalTimeSeconds;

	if( bActivatingUp )
		CurHudTransTime = FMin(CurHudTransTime + RealDeltaTime, flHudTransitionTime);
	else
		CurHudTransTime = FMax(CurHudTransTime - RealDeltaTime, 0.0);

	TransDelta = CurHudTransTime / flHudTransitionTime;

	if( (!bActivatingUp && TransDelta == 0.0) || (bActivatingUp && TransDelta == 3.0) )
		bDrawHud = false;
	else
		bDrawHud = true;

	if (nPass == 0)
	{
		Canvas.SetDrawColor( 0, 0, 0, Lerp(TransDelta,1,127) );
		Canvas.SetPos(Canvas.ClipX - (64 * Hud.ScaleX),0);

		Canvas.DrawTile(material't_interface_mb.hud.pause_grime', 64 * Hud.ScaleX, Canvas.ClipY, 0, 0, 64, 256);

		Canvas.SetPos(0,0);
		Canvas.DrawTile(material't_interface_mb.hud.pause_grime', 64 * Hud.ScaleX, Canvas.ClipY, 64, 0, -64, 256);

		Canvas.SetDrawColor(0,0,0,204);

		if( !Hud.bIsSplitScreen )
		{
			Canvas.SetPos(0, Lerp(TransDelta, Canvas.ClipY - InitArcOffset, Canvas.ClipY - 64 * Hud.ScaleY * ArcVScale) );
			Canvas.DrawTile(material't_interface_mb.hud.pause_arc', Canvas.ClipX, 64 * Hud.ScaleY * ArcVScale, 1, 1, 512, 64);

			Canvas.SetPos(0, Lerp(TransDelta, Canvas.ClipY - InitArcOffset, Canvas.ClipY - 64 * Hud.ScaleY * ArcVScale) );
			Canvas.DrawTileRotated(material't_interface_mb.hud.pause_arc', Canvas.ClipX, 64 * Hud.ScaleY * ArcVScale, 1, 1, 512, 64, Canvas.ClipX/2, Canvas.ClipY/2, Rot(0,32768,0) );
		}
		else
		{
			if (Canvas.SafeOffY > 0)
			{
				Canvas.SetPos(0, 0);
				Canvas.DrawTile(material't_interface_mb.hud.pause_arc', Canvas.ClipX, Canvas.SafeOffY, 1, 64, 512, -32);
			}

			Canvas.SetPos(0, Canvas.SafeOffY);
			Canvas.DrawTile(material't_interface_mb.hud.pause_arc', Canvas.ClipX, 64 * Hud.ScaleY * SplitScreenArcVScale, 1, 64, 512, -64);

			// GBX:PAD: This is a bit weird, but here's the deal.  In a horizontal split screen, the safe zone offset
			// of the top of the screen will be 0, thus making SafeOffY zero, but the safe zone on the bottom is figured
			// by the fact that the safesize is less than the window clip area.  This should work out nicely.
			Canvas.SetPos(0, Canvas.SafeOffY + Canvas.SafeSizeY );
			Canvas.DrawTile(material't_interface_mb.hud.pause_arc', Canvas.ClipX, Canvas.ClipY - (Canvas.SafeOffY + Canvas.SafeSizeY), 1, 33, 512, 64);
			Canvas.SetPos(0, (Canvas.SafeOffY + Canvas.SafeSizeY) - (64 * Hud.ScaleY * SplitScreenArcVScale) );
			Canvas.DrawTile(material't_interface_mb.hud.pause_arc', Canvas.ClipX, 64 * Hud.ScaleY * SplitScreenArcVScale, 1, 1, 512, 64);
		}

		// draw the selection footer icon(s)
		if ( TransDelta == 1.0 && ShouldDrawFooterIcons() )
		{
			// How far through the icons "slide" transition are we?
			IconTransitionProportion = FClamp(( Level.UniversalTimeSeconds - TargetChangeTime ) / TIME_ICON_SLIDE, 0.0, 1.0 );
			IconTransitionProportion = Sin( IconTransitionProportion * PI * 0.5 );

			IconXSpacing = (12+selectionFooterIconSize)*flScreenScaleX;

			Canvas.SetDrawColor(255, 255, 255, 255);
			Canvas.Font = Hud.WargameFont;
			Canvas.StrLen( "W", XL, YL, ORACLE_FOOTER_SCALE*flScreenScaleX, ORACLE_FOOTER_SCALE*flScreenScaleY );

			nNumIconsRight = (arrTargets.Length-1) / 2;
			nNumIconsLeft = (arrTargets.Length-1) - nNumIconsRight;

			// first, draw the current icon
			if( IconTransitionDirection != 0 )
			{
				fIconScale = SELECTION_FOOTER_ICON_SCALE_FACTOR + IconTransitionProportion * ( 1.0 - SELECTION_FOOTER_ICON_SCALE_FACTOR );
			}
			else
			{
				fIconScale = 1.0;
			}
			nCurrentIcon = iTarget;

			if( !Hud.bIsSplitScreen )
			{
				xPos = Canvas.ClipX / 2 + ( IconTransitionDirection * ( 1.0 - IconTransitionProportion ) * IconXSpacing );
				yPos = Canvas.ClipY - ( FooterOffset * Hud.ScaleY ) - YL - 0.5 * selectionFooterIconSize * flScreenScaleY;
			}
			else
			{
				xPos = Canvas.ClipX / 2 + ( IconTransitionDirection * ( 1.0 - IconTransitionProportion ) * IconXSpacing );
				yPos = Canvas.SafeOffY + Canvas.SafeSizeY - ( SplitScreenFooterOffset * Hud.ScaleY ) - YL - 0.5 * selectionFooterIconSize * flScreenScaleY;
			}

			// Draw a custom texture for gbxbeacons
			beacon = gbxBeacons( arrTargets[nCurrentIcon] );
			if (beacon != None && beacon.CustomTexture.Icon != None )
			{
				Canvas.DrawCanvasIcon(	xPos, yPos,
									flScreenScaleX*fIconScale,
									flScreenScaleY*fIconScale,
									beacon.CustomTexture);
			}
			else // Drawn normally
			{
				GetUnitFooterIconType(footerIcon, footerBack, arrTargets[nCurrentIcon]);
				Canvas.DrawCanvasIconComposite(	xPos, yPos,
								flScreenScaleX*fIconScale,
								flScreenScaleY*fIconScale,
								selectionFooterIcons[footerIcon],
								selectionFooterBacks[footerBack] );

			}
			// Draw the selection arrows

			xArPos = Canvas.ClipX / 2 - 10.5 * flScreenScaleX;
			yArPos = yPos - 3.25 * selectionFooterIconSize * flScreenScaleY - 7 * flScreenScaleY;
			xArRotPos = Canvas.ClipX / 2;
			yArRotPos = yPos;

			if( RightArrowFlashTime > Level.UniversalTimeSeconds )
			{
				Canvas.SetDrawColor( 255, 255, 255, 255 );
			}
			else
			{
				Canvas.DrawColor = Hud.WhiteColor;
				Canvas.DrawColor.A = 127;
			}

			Canvas.SetPos( xArPos, yArPos );

			Canvas.DrawTileRotated( material't_interface_mb.hud.interface_comp',
								21 * flScreenScaleX, 14 * flScreenScaleY,
								52, 208, 21, 14,
								xArRotPos, yArRotPos, Rot(0,16384,0) );

			if( LeftArrowFlashTime > Level.UniversalTimeSeconds )
			{
				Canvas.SetDrawColor( 255, 255, 255, 255 );
			}
			else
			{
				Canvas.DrawColor = Hud.WhiteColor;
				Canvas.DrawColor.A = 127;
			}

			Canvas.SetPos( xArPos, yArPos );

			Canvas.DrawTileRotated( material't_interface_mb.hud.interface_comp',
								21 * flScreenScaleX, 14 * flScreenScaleY,
								52, 208, 21, 14,
								xArRotPos, yArRotPos, Rot(0,-16384,0) );


			// draw the icons to the right
			nNumIconsToDraw = nNumIconsRight;
			nCurrentIcon = iTarget + 1;
			if (nCurrentIcon >= arrTargets.Length)
				nCurrentIcon = 0;

			// Scale down the icon that was just previously central.
			if( IconTransitionDirection < 0 )	// Was it on the right?
			{
				fIconScale = SELECTION_FOOTER_ICON_SCALE_FACTOR + ( 1.0 - IconTransitionProportion ) * ( 1.0 - SELECTION_FOOTER_ICON_SCALE_FACTOR );
			}
			else
			{
				fIconScale = SELECTION_FOOTER_ICON_SCALE_FACTOR;
			}

			while(nNumIconsToDraw > 0)
			{
				// get the new position, scale
				fIconScale *= SELECTION_FOOTER_ICON_SCALE_FACTOR;
				xPos += IconXSpacing;

				// Alpha out icons near the edge.
				IconEdgeness = 1.0 - FClamp( ( Abs( xPos - Canvas.ClipX / 2 ) - ICON_FULL_ALPHA_WINDOW * flScreenScaleX ) / ( ICON_ZERO_ALPHA_WINDOW * flScreenScaleX ), 0.0, 1.0 );

				// Draw a custom texture for gbxbeacons
				beacon = gbxBeacons( arrTargets[nCurrentIcon] );
				if (beacon != None && beacon.CustomTexture.Icon != None )
				{
					normalIconAlpha = beacon.CustomTexture.DrawColor.A;
					beacon.CustomTexture.Drawcolor.A = IconEdgeness * 255;

					Canvas.DrawCanvasIcon(	xPos, yPos,
										flScreenScaleX*fIconScale,
										flScreenScaleY*fIconScale,
										beacon.CustomTexture);

					beacon.CustomTexture.DrawColor.A = normalIconAlpha;
				}
				else // Drawn normally
				{

					GetUnitFooterIconType(footerIcon, footerBack, arrTargets[nCurrentIcon]);

					selectionFooterIcons[footerIcon].DrawColor.A = IconEdgeness * 255;
					selectionFooterBacks[footerBack].DrawColor.A = IconEdgeness * 255;

					Canvas.DrawCanvasIconComposite(	xPos, yPos,
										flScreenScaleX*fIconScale,
										flScreenScaleY*fIconScale,
										selectionFooterIcons[footerIcon],
										selectionFooterBacks[footerBack] );

					selectionFooterIcons[footerIcon].DrawColor.A = default.selectionFooterIcons[footerIcon].DrawColor.A;
					selectionFooterBacks[footerBack].DrawColor.A = default.selectionFooterBacks[footerBack].DrawColor.A;
				}

				if( nNumIconsToDraw < nNumIconsRight )
				{
					fIconScale = SELECTION_FOOTER_ICON_SCALE_FACTOR;
				}
				else
				{
					fIconScale *= SELECTION_FOOTER_ICON_SCALE_FACTOR;
				}

				nNumIconsToDraw--;
				nCurrentIcon++;
				if (nCurrentIcon >= arrTargets.Length)
					nCurrentIcon = 0;

			}

			// draw the ones to the left

			nNumIconsToDraw = nNumIconsLeft;
			nCurrentIcon = iTarget - 1;
			if (nCurrentIcon < 0)
				nCurrentIcon = arrTargets.Length - 1;

			if( !Hud.bIsSplitScreen )
			{
				xPos = Canvas.ClipX / 2 + ( IconTransitionDirection * ( 1.0 - IconTransitionProportion ) * IconXSpacing );
				yPos = Canvas.ClipY - ( FooterOffset * Hud.ScaleY ) - YL - 0.5 * selectionFooterIconSize*flScreenScaleY;
			}
			else
			{
				xPos = Canvas.ClipX / 2 + ( IconTransitionDirection * ( 1.0 - IconTransitionProportion ) * IconXSpacing );
				yPos = Canvas.SafeOffY + Canvas.SafeSizeY - ( SplitScreenFooterOffset * Hud.ScaleY ) - YL - 0.5 * selectionFooterIconSize * flScreenScaleY;
			}

			// Scale down the icon that was just previously central.
			if( IconTransitionDirection > 0 )	// Was it on the left?
			{
				fIconScale = SELECTION_FOOTER_ICON_SCALE_FACTOR + ( 1.0 - IconTransitionProportion ) * ( 1.0 - SELECTION_FOOTER_ICON_SCALE_FACTOR );
			}
			else
			{
				fIconScale = SELECTION_FOOTER_ICON_SCALE_FACTOR;
			}

			while(nNumIconsToDraw > 0)
			{
				// compute new position, scale
				xPos -= IconXSpacing;

				IconEdgeness = 1.0 - FClamp( ( Abs( xPos - Canvas.ClipX / 2 ) - ICON_FULL_ALPHA_WINDOW * flScreenScaleX ) / ( ICON_ZERO_ALPHA_WINDOW * flScreenScaleX ), 0.0, 1.0 );

				// Draw a custom texture for gbxbeacons
				beacon = gbxBeacons( arrTargets[nCurrentIcon] );
				if (beacon != None && beacon.CustomTexture.Icon != None )
				{
					normalIconAlpha = beacon.CustomTexture.DrawColor.A;
					beacon.CustomTexture.DrawColor.A = IconEdgeness * 255;

					Canvas.DrawCanvasIcon(	xPos, yPos,
										flScreenScaleX*fIconScale,
										flScreenScaleY*fIconScale,
										beacon.CustomTexture);

					beacon.CustomTexture.DrawColor.A = normalIconAlpha;
				}
				else // Drawn normally
				{
					GetUnitFooterIconType(footerIcon, footerBack, arrTargets[nCurrentIcon]);

					selectionFooterIcons[footerIcon].DrawColor.A = IconEdgeness * 255;
					selectionFooterBacks[footerBack].DrawColor.A = IconEdgeness * 255;

					Canvas.DrawCanvasIconComposite(	xPos, yPos,
										flScreenScaleX*fIconScale,
										flScreenScaleY*fIconScale,
										selectionFooterIcons[footerIcon], selectionFooterBacks[footerBack] );

					selectionFooterIcons[footerIcon].DrawColor.A = default.selectionFooterIcons[footerIcon].DrawColor.A;
					selectionFooterBacks[footerBack].DrawColor.A = default.selectionFooterBacks[footerBack].DrawColor.A;
				}

				if( nNumIconsToDraw < nNumIconsLeft )
				{
					fIconScale = SELECTION_FOOTER_ICON_SCALE_FACTOR;
				}
				else
				{
					fIconScale *= SELECTION_FOOTER_ICON_SCALE_FACTOR;
				}

				nNumIconsToDraw--;
				nCurrentIcon--;
				if (nCurrentIcon < 0)
					nCurrentIcon = arrTargets.Length - 1;
			}
		}
	}

	if (bUseInspector && !bSimplified && bWantOracleCamMode )
	{
		SelectionInspectorUpdate(Hud);
	}

	// draw the header, footer and inspector when fully shown
	if ( TransDelta == 1.0 && !bSimplified )
	{
		if (nPass == 1)
		{
			Canvas.Style = ERenderStyle.STY_Alpha;
			Canvas.DrawColor = Hud.WhiteColor;

			if (!bIsTrainingTextDisplayed)
			{
				if( !Hud.bIsSplitScreen || ( Hud.bIsSplitScreen && Canvas.SafeOffY > 0.0 ) )
				{
					// Draw the level title
					Canvas.Font = Hud.WargameFont2;
					Canvas.StrLen( GetHeaderText(), XL, YL, ORACLE_HEADER_SCALE*flScreenScaleX, ORACLE_HEADER_SCALE*flScreenScaleY );
					Canvas.SetPos( Canvas.SafeOffX + ((Canvas.SafeSizeX - XL) / 2), max( Canvas.SafeOffY, 40 * Hud.ScaleY ) );
					Canvas.DrawText( GetHeaderText(), false, flScreenScaleX * ORACLE_HEADER_SCALE, flScreenScaleY * ORACLE_HEADER_SCALE );
				}
			}

			// draw the selection footer
			Canvas.Font = Hud.WargameFont;
			Canvas.StrLen( GetFooterText(), XL, YL, ORACLE_FOOTER_SCALE * flScreenScaleX, ORACLE_FOOTER_SCALE * flScreenScaleY );

			if( !Hud.bIsSplitScreen )
			{
				Canvas.SetPos( ((Canvas.ClipX - XL) / 2), Canvas.ClipY - ( FooterOffset * Hud.ScaleY ) - YL );
				Canvas.DrawText( GetFooterText(), false, flScreenScaleX * ORACLE_FOOTER_SCALE, flScreenScaleY * ORACLE_FOOTER_SCALE );
			}
			else
			{
				Canvas.SetPos( ((Canvas.ClipX - XL) / 2), Canvas.SafeOffY + Canvas.SafeSizeY - ( SplitScreenFooterOffset * Hud.ScaleY ) - YL );
				Canvas.DrawText( GetFooterText(), false, flScreenScaleX * ORACLE_FOOTER_SCALE, flScreenScaleY * ORACLE_FOOTER_SCALE );
			}
		}
	}
}

simulated function string GetHeaderText()
{
	return Level.Title;
}

simulated function string GetFooterText()
{
	return SelectionFooterText;
}

simulated function float GetOrbitalRadius()
{
	local vector CamTargetLocation2D, MyLocation2D, ZOffset2D;

	CamTargetLocation2D = GetCamTargetLocation() * vect(1,1,0);
	MyLocation2D = MyGbxPawn.Location * vect(1,1,0);
	ZOffset2D = ( GetZenithOffsetCentered() >> GetCoarseTargetRotation() ) * vect(1,1,0);

	return VSize( CamTargetLocation2D - MyLocation2D - ZOffset2D );
}

simulated function rotator GetCoarseTargetRotation()
{
	local vector targetDelta;

	targetDelta = GetCamTargetLocation() - MyGbxPawn.Location;
	targetDelta.Z = 0;

	if( VSizeSquared( targetDelta ) < 0.0001 )
	{
		return MyGbxPawn.Rotation;
	}

	return rotator( targetDelta );
}

simulated function vector GetZenithOffsetCentered()
{
	return ZenithOffsetCentered;
}

simulated function vector GetDesiredZenithOffset()
{
	return ( GetZenithOffsetCentered() + ZenithFloatOffset ) >> GetCoarseTargetRotation();
}

simulated function vector GetZenithOffset( float DeltaTime )
{
	local vector Offset;
	Offset = CurrentZenithOffset + ( GetDesiredZenithOffset() - CurrentZenithOffset ) * ZenithOffsetLerp * DeltaTime * FClamp( (Level.UniversalTimeSeconds - CycleTargetStartTime) / CycleTargetFloatTime, 0.0, 1.0 );
	return Offset;
}

simulated function bool IsPlayerLookingAtHisPawn()
{
	local bool rslt;

	if( MyPlayerController == None || MyPlayerController.ViewTarget != MyGbxPawn )		// TODO not sure how this applies for oracle cam
	{
		rslt = false;
	}
	else
	{
		rslt = true;
	}

	return rslt;
}

simulated function bool SpecialCalcView( out actor ViewActor, out vector CameraLocation, out rotator CameraRotation )
{
	local float	DeltaTime;

	if( Level.UniversalTimeSeconds - LastTimeSecs < 0.00001 )
		return true;

	// skip if the player is not looking at us
	if( !IsPlayerLookingAtHisPawn() )		// TODO not sure how this applies for oracle cam
	{
		return false;
	}

	ViewActor = MyPlayerController;
	DeltaTime = Level.UniversalTimeSeconds - LastCalcViewTime;
	LastCalcViewTime = Level.UniversalTimeSeconds;

	if( bWantOracleCamMode )
	{
		if( bActivating )
		{
			UpdateViewActivating( DeltaTime, CameraLocation, CameraRotation );
		}
		else
		{
			UpdateViewZenith( DeltaTime, CameraLocation, CameraRotation );
		}

		LastTimeSecs = Level.UniversalTimeSeconds;

		return true;
	}
	else
	{
		if( bActivating )
		{
			UpdateViewDeactivating( DeltaTime,CameraLocation, CameraRotation );
			LastTimeSecs = Level.UniversalTimeSeconds;
			return true;
		}
		else
		{
			return false;
		}
	}
}

simulated function UpdateViewActivating( float DeltaTime, out vector CameraLocation, out rotator CameraRotation )
{
	local vector CamStartLocation, ZenithOffset;
	local float	TimePct, TimeCurved;
	local float timeActivateSeconds;

	CamStartLocation = MyGbxPawn.Location + MyGbxPawn.EyePosition();
	timeActivateSeconds = TIME_ACTIVATE_SECONDS;

	// Camera zooming up
	if ( ( Level.NetMode == NM_ListenServer || Level.NetMode == NM_Client ) && !bSimplified )
		timeActivateSeconds = (TIME_ACTIVATE_SECONDS/3.0);

	TimePct = FClamp( (Level.UniversalTimeSeconds - ActivateStartTime) / timeActivateSeconds, 0, 1 );

	TimeCurved = sin( TimePct * PI * 0.5 );

	// Slow the game down while activating.
/*	if ( Level.NetMode != NM_LISTENSERVER && Level.NetMode != NM_CLIENT )
	{
		Level.TimeDilation = Lerp( TimeCurved, 1.0, 0.0 );
	}
*/

	ZenithOffset = GetZenithOffset( DeltaTime );

	CameraLocation.X = Lerp( TimeCurved, CamStartLocation.X, CamStartLocation.X + ZenithOffset.X );
	CameraLocation.Y = Lerp( TimeCurved, CamStartLocation.Y, CamStartLocation.Y + ZenithOffset.Y );
	CameraLocation.Z = Lerp( TimeCurved, CamStartLocation.Z, CamStartLocation.Z + ZenithOffset.Z );

	// We need a little time after the start of activation before we play the start sound, or it gets paused.

	if (!bSimplified && !bSitViewStartSoundStarted && !IsInFieldPromotion())
	{
		if( ActivateStartTime + 0.1 < Level.UniversalTimeSeconds)
		{
			PlaySoundCue( SitViewStart, SLOT_None,,true );
			bSitViewStartSoundStarted = true;
		}
	}


	// Are we done activating?
	if( ActivateStartTime + timeActivateSeconds < Level.UniversalTimeSeconds)
	{
		bActivating = false;

/*		if (MyPlayerController != None)
		{
			MyPlayerController.SetOraclePause( true );
		}
*/
		// Play the loop sound.
		if (!bSimplified && !IsInFieldPromotion())
		{
			iLoopHandle = PlaySoundCue( SitViewLoop, SLOT_Misc,,true );
		}
	}

	if( GetCamTargetLocation() != MyGbxPawn.Location )
	{
		CameraRotation = RotSlerp( rotator( GetCamTargetLocation() - CameraLocation ), MyPlayerController.GetViewRotation(), TimeCurved );
	}
	else
	{
		CameraRotation = rotator( ( MyGbxPawn.Location + ( MyGbxPawn.EyePosition() * ( 1.0 - TimeCurved ) ) + Vector( MyPlayerController.GetViewRotation() ) * (CamStartLocation.Z + ZenithOffset.Z - CameraLocation.Z) * ( 1.0 - TimeCurved ) ) - CameraLocation );
	}

	LastCameraRotation = CameraRotation;

	MyPlayerController.SetRotation(CameraRotation);

	UpdateCameraEffects( DeltaTime );
}

function int GetRotDiff(int A, int B)
{
	local int comp;

	comp = (A - B) & 65535;
	if (comp > 32768)
		comp -= 65536;

	return comp;
}

simulated function UpdateViewZenith( float DeltaTime, out vector CameraLocation, out rotator CameraRotation )
{
	local vector CamStartLocation,CamTarget, ZenithOffset, HitLocation, HitNormal, PlaneNormal, P1, P2, PlaneOrigin;
	local Actor TargetActor, HitActor;
	local float Slerpy, CalcFov, CosAngle, DistToGround;
	local Quat PreQuat, PostQuat, FinalQuat;
	local int m;
	local Unit tUnit;
	local rotator TargetRotation, ControllerRot;
	local int PitchDiff, YawDiff;
	local float MoveDist;
	local float DotProduct;

	// Camera at the zenith.

	if (MyGbxPawn.bIsCrouched)
		CamStartLocation = MyGbxPawn.Location - (vect(0,0,1) * MyGbxPawn.CrouchHeight) + (vect(0,0,1) * MyGbxPawn.default.CollisionHeight);
	else
		CamStartLocation = MyGbxPawn.Location;

	TargetActor = GetCamTargetActor();

	if( TargetActor == None )
	{
		CycleNextTarget();
	}

	CamTarget = GetCamTargetLocation();

	ZenithOffset = GetZenithOffset( DeltaTime );

	CameraLocation.X = CamStartLocation.X + ZenithOffset.X;
	CameraLocation.Y = CamStartLocation.Y + ZenithOffset.Y;
	CameraLocation.Z = CamStartLocation.Z + ZenithOffset.Z;

	// Keep the camera a minimum distance off of the ground

	HitActor = Trace( HitLocation, HitNormal, CameraLocation - vect(0,0,1) * 10000.0, CameraLocation, false );

	if( HitActor != None )
	{
		if ( HitActor.IsA( 'TerrainInfo' ) )
		{
			DistToGround = VSize( CameraLocation - HitLocation );

			if( DistToGround < CameraGroundClearance )
			{
				GroundClearanceBuffer += CameraGroundClearance - DistToGround;
				ZenithFloatOffset.Z += CameraGroundClearance - DistToGround;
			}
			else if( GroundClearanceBuffer > 0 )
			{
				ZenithFloatOffset.Z -= FMin( DistToGround - CameraGroundClearance, GroundClearanceBuffer );
				GroundClearanceBuffer -= FMin( DistToGround - CameraGroundClearance, GroundClearanceBuffer );
			}
		}

		bIsInLevel = true;
	}
	else
	{
		// We hit nothing, therefore we have already fallen through the level somehow.  Let's find the floor again
		HitActor = Trace( HitLocation, HitNormal, CameraLocation, CameraLocation + vect(0,0,1) * 10000.0, false );

		if( HitLocation != vect(0,0,0) )
		{
			ZenithFloatOffset.Z = FClamp( HitLocation.Z - GetZenithOffsetCentered().Z + CameraGroundClearance, MaxFloatDistanceZ, -MaxFloatDistanceZ );
		}
		else
		{
			// As a last resort, reset the float offset
			// ZenithFloatOffset.Z = 0.0;
		}

		bIsInLevel = false;
	}

	if( TargetActor != LastTargetActor )
	{
		// Find the point in space where the camera was last looking.  If not on a target specifically, assume a point somewhere
		// on the flat plane where the last target was located.
		// the line between the two.

		// Define two points that make a line from the curent camera location to some far off point in space in the direction of the camera rotation
		P1 = CameraLocation;
		P2 = CameraLocation + Vector( LastCameraRotation ) * 1000000.0;

		PlaneNormal = vect( 0, 0, 1 );
		PlaneOrigin = LastTargetActor.Location;

		LastTargetLocation = P1 + ( P2 - P1 ) * (((PlaneOrigin - P1) dot PlaneNormal) / ((P2 - P1) dot PlaneNormal));

		LastTargetActor = TargetActor;
	}

	if( bIsTransitioning )
	{
		Slerpy = SmoothTime( FClamp( ( Level.UniversalTimeSeconds - CycleTargetStartTime ) / CycleTargetTime, 0.0, 1.0 ) );

		PreQuat = QuatFromRotator( Rotator(LastTargetLocation - CameraLocation) );
		FinalQuat = QuatFromRotator( Rotator(CamTarget - CameraLocation) );
		PostQuat = QuatSlerp( PreQuat, FinalQuat, Sqrt( Slerpy ) );

		CameraRotation = QuatToRotator( PostQuat );

		MyPlayerController.SetRotation( CameraRotation );

		if( Slerpy >= 1.0 )
		{
			bIsTransitioning = false;

			CameraRotSlerpScale = 0.0f;
		}
	}
	else
	{
		TargetRotation = Rotator(CamTarget - CameraLocation);
		ControllerRot = MyPlayerController.Rotation;

		MoveDist = VSize(CurrentZenithOffset - PreviousZenithOffset);  // how much has the camera moved in the last frame?

		// is there any key/button input to rotate camera around target or is camera still in motion?
		if ((abs(LastaStrafe) > 0.0f) || (abs(LastaForward) > 0.0f) || (MoveDist > 1.0f))
		{
			if (bFirstPassRotating)
			{
				bFirstPassRotating = false;

				PitchDiff = GetRotDiff(ControllerRot.Pitch, TargetRotation.Pitch);
				YawDiff = GetRotDiff(ControllerRot.Yaw, TargetRotation.Yaw);

				// if already looking at target, keep PlayerController rotation nailed to target
				if ((abs(PitchDiff) < 1000) && (abs(YawDiff) < 1000))
					CameraRotSlerpScale = 0.5f;
			}

			CameraRotSlerpScale = FClamp( CameraRotSlerpScale + (CamSnapAccelRate * DeltaTime), 0.0f, 1.0f );

			PreQuat = QuatFromRotator( ControllerRot );
			FinalQuat = QuatFromRotator( TargetRotation );
			PostQuat = QuatSlerp( PreQuat, FinalQuat, CameraRotSlerpScale );

			ControllerRot = QuatToRotator( PostQuat );
		}
		else
		{
			// Restrict Pitch
			PitchDiff = GetRotDiff(ControllerRot.Pitch, TargetRotation.Pitch);
			if (PitchDiff > VertFieldUU)
				ControllerRot.Pitch = (TargetRotation.Pitch + VertFieldUU) & 65535;
			else if (PitchDiff < -VertFieldUU)
				ControllerRot.Pitch = (TargetRotation.Pitch - VertFieldUU) & 65535;

			// Restrict Yaw
			YawDiff = GetRotDiff(ControllerRot.Yaw, TargetRotation.Yaw);
			if (YawDiff > HorizFieldUU)
				ControllerRot.Yaw = (TargetRotation.Yaw + HorizFieldUU) & 65535;
			else if (YawDiff < -HorizFieldUU)
				ControllerRot.Yaw = (TargetRotation.Yaw - HorizFieldUU) & 65535;

			CameraRotSlerpScale = 0.0f;

			bFirstPassRotating = true;
		}

		CameraRotation = ControllerRot;

		MyPlayerController.SetRotation( CameraRotation );
	}

	LastCameraRotation = CameraRotation;
	PreviousZenithOffset = CurrentZenithOffset;

	// check dot product between CameraRotation and Target direction...
	DotProduct = Normal(CamTarget - CameraLocation) dot Vector( CameraRotation );

	if ((!bZoom && (DotProduct > 0.992)) || (bZoom && (DotProduct > 0.995)))
	{
		// Check for camera obstruction
		if( Level.UniversalTimeseconds >= NextOcclusionTestTime )
		{
			HitActor = Trace( HitLocation, HitNormal, CameraLocation, CamTarget, true, TargetOcclusionExtent );

			if( HitActor != None )
			{
				bIsOccluded = true;
			}
			else
			{
				bIsOccluded = false;
			}

			NextOcclusionTestTime = Level.UniversalTimeSeconds + OcclusionTestInterval;
		}

		if( bIsOccluded )
		{
			MyPlayerController.UpdateSituationalAwarenessCamOverlayAlpha( DeltaTime, true );
		}
		else
		{
			MyPlayerController.UpdateSituationalAwarenessCamOverlayAlpha( DeltaTime, false );
		}
	}
	else
	{
		MyPlayerController.UpdateSituationalAwarenessCamOverlayAlpha( DeltaTime, false );  // no overlay if not looking directly at target
	}

	// FOV changes.
	if( bZoom )
	{
		CalcFov = 0.0;

		if( TargetActor.IsA('Unit') )
		{
			tUnit = Unit( TargetActor );

			for( m = 0; m < tUnit.MAX_MEMBERS; m++ )
			{
				if( tUnit.Members[ m ] == None )
					continue;

				CosAngle = Normal( tUnit.Members[ m ].Location - CameraLocation ) dot Vector( CameraRotation );

				if( CosAngle <= 1.0 )
				{
					CalcFov = FMax( CalcFov, ACos( CosAngle ) * ( 180 / Pi ) * 2.0 + FOVUnitFudge );
				}
			}
		}
		else
		{
			CosAngle = Normal( TargetActor.Location - CameraLocation ) dot Vector( CameraRotation );

			if( CosAngle <= 1.0 )
			{
				CalcFov = FMax( CalcFov, ACos( CosAngle ) * ( 180 / Pi ) * 2.0 );
			}
		}

		GoalFov = FClamp( CalcFov, FOVCloseUp, FOVLessThanNormal );
	}
	else
	{
		GoalFOV = FOVNormal;
	}
}

simulated function float SmoothTime( float t )
{
	local float curveStart, curveEnd, curveRange, traveledBit, doubleT, variableT;

	curveStart = 3 * Pi / 2;
	curveEnd = Pi / 2;
	curveRange = curveEnd - curveStart;
	traveledBit = ( t * curveRange ) + curveStart;
	doubleT = Sin( traveledBit );
	variableT = ( doubleT + 1.0 ) * 0.5;

	return variableT;
}

simulated function UpdateViewDeactivating( float DeltaTime, out vector CameraLocation, out rotator CameraRotation )
{
	// Camera zooming down.
	local vector CamStartLocation, ZenithOffset;
	local float TimePct, TimeCurved;
	local float timeActivateSeconds;

	CamStartLocation = MyGbxPawn.Location + MyGbxPawn.EyePosition();

	timeActivateSeconds = TIME_ACTIVATE_SECONDS;
	if ( ( Level.NetMode == NM_ListenServer || Level.NetMode == NM_Client ) && !bSimplified )
		timeActivateSeconds = (TIME_ACTIVATE_SECONDS/3.0);

	TimePct = FClamp( (timeActivateSeconds - (Level.UniversalTimeSeconds - ActivateStartTime)) / timeActivateSeconds, 0, 1 );
	TimeCurved = sin( TimePct * PI * 0.5 );

	// Speed the game up while activating in.
/*	if ( Level.NetMode != NM_LISTENSERVER && Level.NetMode != NM_CLIENT )
	{
		Level.TimeDilation = Lerp( TimeCurved, 1.0, 0.0 );
	}
*/

	ZenithOffset = GetZenithOffset( DeltaTime );

	CameraLocation.X = Lerp( TimeCurved, CamStartLocation.X, CamStartLocation.X + ZenithOffset.X );
	CameraLocation.Y = Lerp( TimeCurved, CamStartLocation.Y, CamStartLocation.Y + ZenithOffset.Y );
	CameraLocation.Z = Lerp( TimeCurved, CamStartLocation.Z, CamStartLocation.Z + ZenithOffset.Z );

	// Rotate camera to face the target location on the way down,
	// OR if the target location is right below us, lift our view up to point straight by the time we hit the bottom

	if( GetCamTargetLocation() != MyGbxPawn.Location )
	{
		CameraRotation = RotSlerp( rotator( GetCamTargetLocation() - CameraLocation ), MyPlayerController.GetViewRotation(), TimeCurved );
	}
	else
	{
		CameraRotation = rotator( ( MyGbxPawn.Location + ( MyGbxPawn.EyePosition() * ( 1.0 - TimeCurved ) ) + Vector( MyPlayerController.GetViewRotation() ) * (CamStartLocation.Z + ZenithOffset.Z - CameraLocation.Z) * ( 1.0 - TimeCurved ) ) - CameraLocation );
	}

	// Check for end of deactivation time.
	if (ActivateStartTime + timeActivateSeconds < Level.UniversalTimeSeconds)
	{
		// Finished deactivating.

		bActivating = false;

		OnDeactivateFinished();
	}

	UpdateCameraEffects( DeltaTime );
}

simulated event Tick( float DeltaTime )
{
	local float TargetDist;
	local float r, t, x, y, z;
	local vector PawnLocation;

	if( !IsActive() )
	{
		return;
	}

	if (MyGbxPawn.bIsCrouched)
		PawnLocation = MyGbxPawn.Location - (vect(0,0,1) * MyGbxPawn.CrouchHeight) + (vect(0,0,1) * MyGbxPawn.default.CollisionHeight);
	else
		PawnLocation = MyGbxPawn.Location;

	TargetDist = VSize( GetCamTargetLocation() - ( PawnLocation + GetZenithOffsetCentered() ));

	if( !bActivating )
	{
		z = ZenithFloatOffset.Z;

		if (!bIsInLobby && !bIsInDebriefing)  // don't allow movement or camera rotation while in Lobby or Debriefing
			ProcessInput( DeltaTime, t, z );

		// Only update the Z offset if the ground clearance is ok, or if the user wants to increase their height
		if( z - ZenithFloatOffset.Z > 0.0 )
		{
			GroundClearanceBuffer = 0.0;
		}

		if( GroundClearanceBuffer < 0.00001 )
		{
			ZenithFloatOffset.Z = z;
		}

		/* Orbit around the camera target */

		// Clamp theta
		t = FClamp( t, -MaxOrbitTheta, MaxOrbitTheta );


		// Wrap theta
		if( t >= Pi )
		{
			t = -Pi;
		}
		else if( t <= -Pi )
		{
			t = Pi;
		}

		// Calculate orbit
		r = GetOrbitalRadius();

		if( r > 0.0 )
		{
			CalculateOrbit( r, t, x, y );

			ZenithFloatOffset.X = x;
			ZenithFloatOffset.Y = y;
			ThetaBuffer = t;
		}
	}
	else
	{
		ZenithFloatOffset = vect(0,0,0);
	}

	CurrentZenithOffset = GetZenithOffset( DeltaTime );

	CurrentFOV = Lerp( FOVLerp * DeltaTime, CurrentFOV, GoalFOV );
	MyPlayerController.DesiredFOV = CurrentFOV;
	MyPlayerController.FOVAngle = MyPlayerController.DesiredFOV;

	// PSV: 5/28/2004 In MP, we need to constantly refresh our friendly target list.
	if ( Level.NetMode == NM_LISTENSERVER || Level.NetMode == NM_CLIENT )
	{
		UpdateTargetActorList();
	}
}

simulated function CalculateOrbit( float radius, float theta, out float x, out float y )
{
	if( radius > 0.0 )
	{
		x = radius - radius * Cos( theta );
		y = radius * Sin( theta );
	}
}

simulated function float CalculateTheta( float radius, float x, float y )
{
	local float theta;

	if( radius > 0.0 )
	{
		if ( x <= radius )
		{
			theta = ASin( y / radius );
		}
		else
		{
			theta = ACos( (radius - x)/radius );

			if( y < 0.0 && x > radius )
			{
				theta *= -1;
			}
		}
	}

	return theta;
}

simulated function UpdatePlayerControllerRotation(float DeltaTime)
{
	local rotator ViewRotation;

	ViewRotation = MyPlayerController.Rotation;
	MyPlayerController.DesiredRotation = ViewRotation; //save old rotation

	MyPlayerController.TurnTarget = None;
	MyPlayerController.bRotateToDesired = false;
	MyPlayerController.bSetTurnRot = false;

	ViewRotation.Yaw += DeltaTime * MyPlayerController.aTurn;
	ViewRotation.Pitch += DeltaTime * MyPlayerController.aLookUp;

	ViewRotation.Pitch = ViewRotation.Pitch & 65535;
	ViewRotation.Yaw = ViewRotation.Yaw & 65535;

	MyPlayerController.SetRotation(ViewRotation);
}

simulated function ProcessInput( float DeltaTime, out float Theta, out float VerticalFloat )
{
	local float PCYawInputVal, PCVertInputVal;

	if( abs(aStrafe) > 0.00001f )
	{
		PCYawInputVal = aStrafe / abs( aStrafe );
	}

	if( abs(aForward) > 0.00001f )
	{
		PCVertInputVal = aForward / abs( aForward );
	}

	// Theta

	if( abs( PCYawInputVal ) > 0.000001 )
	{
		if( ( PCYawInputVal > 0 && ThetaAccel < 0 ) || ( PCYawInputVal < 0 && ThetaAccel > 0 ) )
		{
			ThetaAccel = 0;
		}

		ThetaAccel = FClamp( ThetaAccel + PCYawInputVal * ThetaAccelRate * DeltaTime, -MaxThetaRate, MaxThetaRate );
	}
	else
	{
		if( ThetaAccel > 0 )
		{
			ThetaAccel = FMax( 0.0, ThetaAccel - ThetaAccelRate * 3.0 * DeltaTime );
		}
		else if( ThetaAccel < 0 )
		{
			ThetaAccel = Fmin( 0.0, ThetaAccel + ThetaAccelRate * DeltaTime );
		}
	}

	Theta = ThetaBuffer + ThetaAccel * DeltaTime;

	// Vertical float

	if( abs( PCVertInputVal ) > 0.000001 )
	{
		if( ( PCVertInputVal > 0 && FloatAccel < 0 ) || ( PCVertInputVal < 0 && FloatAccel > 0 ) )
		{
			FloatAccel = 0;
		}

		FloatAccel = FClamp( FloatAccel + PCVertInputVal * FloatAccelRate * DeltaTime, -MaxFloatRate, MaxFloatRate );
	}
	else
	{
		if( FloatAccel > 0 )
		{
			FloatAccel = FMax( 0.0, FloatAccel - FloatAccelRate * 3.0 * DeltaTime );
		}
		else if( FloatAccel < 0 )
		{
			FloatAccel = Fmin( 0.0, FloatAccel + FloatAccelRate * DeltaTime );
		}
	}

	VerticalFloat = FClamp( VerticalFloat + FloatAccel * DeltaTime, MaxFloatDistanceZ, -MaxFloatDistanceZ );

	// update the PlayerController so that it will rotate based on input controls (mouse/joystick)
	UpdatePlayerControllerRotation(DeltaTime);

	LastaStrafe = aStrafe;
	LastaForward = aForward;
}


simulated function StickButtonLeft()
{
	CyclePrevTarget();
}

simulated function StickButtonRight()
{
	CycleNextTarget();
}

simulated function StickButtonForward()
{
	SelectObjective();
}

simulated function StickButtonBack()
{
	SelectSelf();
}

simulated function PlayClickSound()
{
	if( bActivating )
		return;

	if( ClickCue == None )
	{
		ClickCue = LoadSound( "UI.CLICK" );
	}

	if( ClickCue != None )
	{
		PlaySoundCue( ClickCue, SLOT_Interface );
	}
}

simulated function OnDeactivateFinished()
{
	if( MyPlayerController != None)
	{
		MyPlayerController.SetOraclePause( false );
		MyPlayerController.DesiredFOV = PreOracleFOV;
		MyPlayerController.EndCamDesaturation();

		if (!MyPlayerController.IsDead() && !MyGbxPawn.bIsManningTurret)
		{
			MyPlayerController.bBehindView = false;
		}

		// if we are going back into the body of the same pawn we came out of when SA was activated, restore original controller rotation...
		if (SavedGbxPawn == MyGbxPawn)
			MyPlayerController.SetRotation(SavedPlayerRotation);
		else  // otherwise, we must have promoted to a new body in multiplayer, so set the controller's rotation to the new pawn's rotation...
			MyPlayerController.SetRotation(GetCamTargetActor().Rotation);
	}

	UpdateTargetsOpacity( 1.0 );		// Force all icons to have their normal opacity.

	// Trigger an event for LD's to hook into
	TriggerEvent( 'OracleEnd', MyGbxPawn, MyGbxPawn );
}


state FieldPromotion
{
	function BeginState()
	{
		log(self $ " OracleCamera::BeginState() FieldPromotion", 'MP');
		MyGbxPawn = None;
	}

	function EndState()
	{
		log(self $ " OracleCamera::EndState() FieldPromotion", 'MP');
		MyGbxPawn = None;
	}

	simulated function bool IsInFieldPromotion()
	{
		return true;
	}

	function SetOwnerPlayerController( gbxPlayerController PC )
	{
		local gbxPawn PreviousGbxPawn;

		PreviousGbxPawn = MyGbxPawn;
		MyPlayerController = PC;

		if( MyPlayerController == None )
		{
			Warn( self $ ".SetOwnerPlayerController() assigned None gbxPlayerController" );
		}
		else
		{
			MyGbxPawn = gbxPawn( MyPlayerController.Pawn );
			if( MyGbxPawn == None )
			{
				MyGbxPawn = gbxPawn( MyPlayerController.ViewTarget );
				if (MyGbxPawn == None)
				{
					MyGbxPawn = PreviousGbxPawn;
				}
			}

			if (MyGbxPawn != PreviousGbxPawn)
			{
				log(self $ " OracleCamera::SetOwnerPlayerController() FieldPromotion: MyGbxPawn changed from = " $ PreviousGbxPawn $ ", to = " $ MyGbxPawn, 'MP');
				OnTargetChanged();
			}

			if( MyGbxPawn == None )
			{
				Warn( self $ ".SetOwnerPlayerController( " $ MyPlayerController $ " ) found None gbxPawn." );
			}
			else
			{
				MyUnit = MyGbxPawn.MyUnit;

				if( MyUnit == None )
				{
					Warn( self $ ".SetOwnerPlayerController( " $ MyPlayerController $ " ) found None Unit." );
				}
			}
		}
	}

	function BuildTargetActorList()
	{
		iTarget = 0;
		CleanseTargetActorList();

		SetTeamShadows(true);
	}

	function UpdateTargetActorList()
	{
	}

	simulated function Actor GetCamTargetActor()
	{
		return MyGbxPawn;
	}

	simulated function OnTargetChanged( optional float direction )
	{
		PlayClickSound();

		// Immediately hide the previous inspector if it's still visible
		if (selectionInspector != None && selectionInspector.IsVisible())
		{
			selectionInspector.Hide();
		}
	}

	function bool IsPlayerLookingAtHisPawn()
	{
		return true;
	}

	function bool ShouldDrawFooterIcons()
	{
		return false;
	}

	function string GetHeaderText()
	{
		return FieldPromotionHeader;
	}

	function string GetFooterText()
	{
		return FieldPromotionFooter;
	}

	function CycleNextTarget()
	{
		log(self $ " OracleCamera::CycleNextTarget() FieldPromotion: MyGbxPawn = " $ MyGbxPawn $ ", TargetActor = " $ GetCamTargetActor(), 'MP');

		if( bWantOracleCamMode && !bActivating )
		{
			ServerViewNextPlayer();
		}
	}

	function CyclePrevTarget()
	{
		if( bWantOracleCamMode && !bActivating )
		{
			ServerViewPreviousPlayer();
		}
	}

	function DeactivateTeamShadows()
	{
		SetTeamShadows(false);
	}

	function SetTeamShadows(bool shadowState)
	{
		local int j;
		local ETeamIdentifier myTeam;
		local MultiplayerUnit mpUnit;

		myTeam = MyGbxPawn.PawnTeam;

		// Add friendly soldiers
		ForEach DynamicActors(class'MultiplayerUnit', mpUnit)
		{
			if ( mpUnit.AnyLivingMembers() )
			{
				if (mpUnit.SameTeamAsUnit(MyUnit))
				{
					for( j = 0; j<mpUnit.NumMembers; j++ )
					{
						if (shadowState == true)
						{
							mpUnit.Members[j].EnteringTacticalView();
						}
						else
						{
							mpUnit.Members[j].LeavingTacticalView();
						}
					}
				}
			}
		}
	}

	simulated function UpdateViewDeactivating( float DeltaTime, out vector CameraLocation, out rotator CameraRotation )
	{
		MyPlayerController.bBehindView = true;

		Global.UpdateViewDeactivating( DeltaTime, CameraLocation, CameraRotation );
	}

	simulated function OnDeactivateFinished()
	{
		Global.OnDeactivateFinished();

		bActivating = false;
		GotoState('');
	}
}

// Return true if AngleA is to the 'Right' of AngleB
function bool AngleSubtract( int AngleA, int AngleB, out int AngleDiff )
{
	local bool bDidSubtract;
	local bool bIsNegative;

	AngleDiff = AngleA - AngleB;

	bIsNegative = ( AngleDiff < 0 );

	AngleDiff = Abs( AngleDiff );

	if ( AngleDiff > 32768 )
	{
		AngleDiff = 65536 - AngleDiff;
		bDidSubtract = true;
	}

	if ( ( bDidSubtract && bIsNegative ) || ( !bDidSubtract && !bIsNegative ) )
	{
		return true;
	}

	return false;
}

function rotator RotSlerp( Rotator rotA, Rotator rotB, float slerp )
{
	local int angleDiff;
	local rotator outRot;

	rotA.pitch = rotA.pitch & 65535;
	rotB.pitch = rotB.pitch & 65535;
	rotA.yaw = rotA.yaw & 65535;
	rotB.yaw = rotB.yaw & 65535;

	if( AngleSubtract( rotA.pitch, rotB.pitch, angleDiff ) )
	{
		outRot.pitch = rotB.pitch + angleDiff * slerp;
	}
	else
	{
		outRot.pitch = rotB.pitch - angleDiff * slerp;
	}

	if( AngleSubtract( rotA.yaw, rotB.yaw, angleDiff ) )
	{
		outRot.yaw = rotB.yaw + angleDiff * slerp;
	}
	else
	{
		outRot.yaw = rotB.yaw - angleDiff * slerp;
	}

	return outRot;
}

defaultproperties
{
	ZenithOffsetCentered=(X=-2000,Y=0,Z=2250.0)
	ZenithOffsetLerp=5.0
	FOVLerp=8.0
	MaxFOVTargetDist=4000
	TargetOcclusionExtent=(X=50,Y=50,Z=50)

	MaxOrbitRadius=6000
	MaxFloatDistanceZ=-2000

	HudTransitionTime=1.5
	InitArcOffset=48.0
	SplitScreenArcVScale=1.5
	ArcVScale=1.5

	FOVCloseUp=10
	FOVNormal=40
	FOVLessThanNormal=30
	FOVUnitFudge=2.0

	UnitLabelX=230
	UnitLabelY=390
	UnitLabelScaleX=.8
	UnitLabelScaleY=.8

	selectionFooterIcons[0]=(Icon=Texture't_interface_mb.hud.interface_comp',U=132,V=93,UL=40,VL=36,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.7,ScaleY=0.7,PivotU=0.5,PivotV=0.5)	// SIT_UNIT_MOVE (icon_team_move)
	selectionFooterIcons[1]=(Icon=Texture't_interface_mb.hud.interface_comp',U=214,V=105,UL=40,VL=24,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.6,ScaleY=0.6,PivotU=0.5,PivotV=0.5)	// SIT_UNIT_FIRE (icon_team_fire)
	selectionFooterIcons[2]=(Icon=Texture't_interface_mb.hud.interface_comp',U=176,V=106,UL=40,VL=23,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.7,ScaleY=0.7,PivotU=0.5,PivotV=0.5)	// SIT_UNIT_TANK (icon_team_tank)
	selectionFooterIcons[3]=(Icon=Texture't_interface_mb.hud.interface_comp',U=276,V=99,UL=29,VL=29,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)	// SIT_UNIT_US_SOLDIER (icon_us_star)
	selectionFooterIcons[4]=(Icon=Texture't_interface_mb.hud.interface_comp',U=305,V=99,UL=29,VL=29,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)	// SIT_UNIT_GERMAN_SOLDIER (icon_de_cross)
	selectionFooterIcons[5]=(Icon=Texture't_interface_mb.hud.interface_comp',U=94,V=100,UL=40,VL=29,DrawColor=(R=0,G=0,B=0,A=255),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)	// SIT_BEACON (icon_obj_primary)

	selectionFooterBacks[0]=(Icon=Texture't_interface_mb.hud.interface_comp',U=192,V=131,UL=46,VL=46,DrawColor=(R=88,G=108,B=47,A=255),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)	// SIT_BACK_US (bg_unit)
	selectionFooterBacks[1]=(Icon=Texture't_interface_mb.hud.interface_comp',U=192,V=131,UL=46,VL=46,DrawColor=(R=181,G=56,B=41,A=255),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)	// SIT_BACK_DE (bg_unit)
	selectionFooterBacks[2]=(Icon=Texture't_interface_mb.hud.interface_comp',U=238,V=131,UL=46,VL=46,DrawColor=(R=217,G=173,B=46,A=255),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)	// SIT_BACK_BEACON (bg_objective)

	selectionFooterIconSize=32
	bUseInspector=true
	bInitializedExecution=false
	bIsTrainingTextDisplayed=false

	FieldPromotionHeader="Field Promotion"
	FieldPromotionFooter="Select Soldier To Promote"

	FooterOffset=36.0
	SplitScreenFooterOffset=8.0
	CamRotationalRate=(pitch=3,yaw=6,roll=0)
	CamRotationalRateMP=(pitch=10,yaw=18,roll=0)
	ThetaBuffer=0
	MaxThetaRate=2.5
	ThetaAccel = 0
	ThetaAccelRate = 3.1415
	MaxFloatRate = 5000
	FloatAccelRate = 20000
	MaxOrbitTheta=3.2/// 1.74532 // About 100 degrees. Set to a little larger than Pi for a full orbit!
	CycleTargetTime=1.5
	CycleTargetFloatTime=0.5
	OcclusionTestInterval=0.25
	CameraGroundClearance=160.0

	HorizFieldUU=10922  // +/-60 degrees = 120 degrees range
	VertFieldUU=4096  // +/-45 degrees = 90 degrees range

	CamSnapAccelRate=2.0
}
