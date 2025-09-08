class gbxPlayerController extends PlayerController
	native
	config(user);


var() float TeamOrderTraceNear;
var() float TeamOrderTraceFar;
var() float TeamOrderRadius;
var() float MaxTeamOrderTraceHeight;

var	  int	iAddresseeUnit;

var	  float	TimeLastOrder;
var() float TeamOrderRepeatDelay;

var   float NextUnitAttachTime;
var() float HoldUnitSelectToAttachTime;
var() float HoldUnitSelectToAttachAllTime;

var   float NextEnemyUnitSearchTime;
var() float EnemyUnitSearchInterval;
var() float FoundEnemyCosAngleMin;
var() float	EnemyUnitTraceFar;
var() sound ToggleAddresseeUnitSound;
var() sound USReinforcementsArriveSound;
var() sound DEReinforcementsArriveSound;

var globalconfig float NotificationMinRadiusDamage;
var globalconfig float NotificationMinRadiusDeath;


var() float MinPassbyShotDistance;		// The minimum distance at which a shot can have been fired where you can still hear the bullet zip past.

var() float UnitTargetCosAngleMin;
var() float PawnTargetCosAngleMin;

var() bool	bNeverEnemy;
var() bool	bMoveOrderEnabled;
var() bool	bTargetOrderEnabled;
var() bool  bAssaultOrderEnabled;
var() bool	bHideSuppressionIcons;  // so TriggeredScript can show/hide suppression icons without effecting player settings
var   bool	bDisableCrosshair;  // temporarily disable crosshair while mounting stuff

var() globalconfig bool bTargetOrderPawns;

var() config bool	bDisableClientMessages;
var() globalconfig	bool	bNoSuppressionIcons;
var() globalconfig	bool	bEnableAIDebugCam;	// Allow the display of the AI Debug Cam -- NOTE: setting this flag to false does NOT stop the AI Debug Cam from collecting data in the background; to do that you must set LevelInfo's bUseAIDebugCam flag to false.
var() globalconfig	bool	bUseCommandProjector;
var() config bool	bForceSuppressionIcons;
var() config bool	bUseGermanAccent;	// use to set german battle dialogue to german or english with german accent
var() globalconfig	bool	bRemoveWeaponFromHud; // Use to remove displaying weapon ammo from hud.  For use with Logitech LCD's.
var() globalconfig	bool	bUseStickyTargeting;

var bool	bAddressTeamLeaderNextTime;

var() globalconfig	bool	bFriendlyFireIDDisable;
var() globalconfig	bool	bObjectiveMessageDisable;
var() globalconfig	bool	bDisableCombatDesat;

var config bool bDisplayMPMissionHints;

var Cue BulletPassByCue;

var transient InWorldOrderIconBase OrderIcon;
var transient InWorldOrderIconBase PriorMoveOrderIcon;
var transient InWorldOrderIconBase UnitOrderIcon;  //NAC

var float fUpdateOrderIconTime;
var float fStickyOrderIconTime;
var bool bSavedIsAtValidPosition;
var vector SavedOrderLocation;
var transient InWorldAttachTarget SavedFoundAttachTarget;
var transient gbxPawn SavedFoundAttachPawn;
var vector SavedOrderHitNormal;

var float MyNavPointUpdateTime;
var gbxPawn	aDeadPawn;

var input byte
	bUnitSelect, // Command button is pressed
	bPlayerBreak;

//UBI.COM utility variables
var transient byte   StoredAutorizationID[20];
var transient string StoredUbiComUserName;
var transient float  TimeOfUbiComValidationRequest;
var transient gbx_OnlineProfile UbiComOnlineProfile;

var bool FallInIssued;
var bool AllFallInIssued;
var bool bLimitedMode;

var array<Cue> SpeechQueue;
var float SpeechFinishedTime;

var bool bLCDAvailable; // If lcd is connected.
var bool bLCDCheck;

enum EAssaultInterface
{
	ASSAULT_Toggle,
	ASSAULT_FireChord,
	ASSAULT_None
};

var() globalconfig EAssaultInterface AssaultInterface;

enum EOrderType
{
	ORDER_None,
	ORDER_Move,
	ORDER_Target,
	ORDER_Assault,
	ORDER_FallIn,
	ORDER_FallOut
};
var EOrderType TypeLastOrder;

var Unit LastAttackTargetUnit;

/// Oracle camera related variables

var transient OracleCamera	OracleCam;
var transient IAIDebugCamera	AIDebugCam;
var string AIDebugCamClassName;

var protected FieldPromotionFlow	FieldPromotionState;

// PSV: 5/18/2004 Field promotion support
var bool bFieldPromoteAutochoose;
// PSV: 6/24/2004 Keep track of the last unit that was controlled
var Unit LastPlayerUnit;


var gbxBaseFireTeamSpawnController SpawnController;

/// There are a couple of "delayed actions" that need to be flagged and process
enum EDelayedAction
{
	NoAction,
	ReloadAfterZoomOut,
	ZoomInAfterReload,
	ZoomInAfterWeaponSwitch,
	ToggleWeaponAfterZoomOut,
	ToggleWeaponAfterZoomOutAfterFire,
	MeleeAfterZoomOut,
    PutDownWeaponAfterZoomOut,
	PutDownWeaponAfterReload,
	PutDownWeaponAfterMelee
};

var EDelayedAction	PendingDelayedAction;

// These variables specify which package to load command cues from depending on the game conditions:
// Game Mode (Single Player or Multiplayer)
// Which command language is chosen (One or Two)
// In Multiplayer, which character the player is (A or B)
// Single player only supports a single language (the player's native language)
var config string CommandCuePkgSP;

var config string CommandCuePkgSKRA;
var config string CommandCuePkgSKRB;

var config string CommandCuePkgMPUSA;
var config string CommandCuePkgMPUSB;

var config string CommandCuePkgMPDEA;
var config string CommandCuePkgMPDEB;

var Cue		PainCue;

var globalconfig int	nSpectateObjectiveOffset;
var byte	CombatDesaturationAmount;
var float	flLastCombatDesatTime;
var float	m_flNextTargetChange;

const ORDER_TRACE_OFFSET = 300.0f;
const COMBAT_DESAT_INCREMENT = 32;
const COMBAT_DESAT_TIME_SLOT = 5.0f;
const MAX_COMBAT_DESAT = 128;


replication
{
	// Variables the server should send to the client.
	reliable if( bNetDirty && (Role==ROLE_Authority) )
        PendingDelayedAction, LastPlayerUnit;

	// Functions client can call.
	reliable if( Role < ROLE_Authority )
        ServerOrderMove, ServerOrderFallIn, ServerOrderFallOut, ServerOrderTarget, ServerOrderAssault, ServerCallInReinforcements, 
		ServerSetFieldPromoteAutochoose, SendAuthIdToServer, ServerSetOrderAndTime, ServerSpectate;

	// Functions server can call.
	reliable if( Role==ROLE_Authority )
		ClientPawnDied, ClientDoBulletWhiz, ClientSubUnitRemoved, RequestAuthIdFromClient, NotifyClientOfKickout, ClientNotifyPawnDied, ClientNotifyPawnTakingDamage,
		ClientSkirmishEndFieldPromotion;
}


simulated event Destroyed()
{
	Super.Destroyed();
	if (FieldPromotionState != None)
	{
		FieldPromotionState.Shutdown();
		delete(FieldPromotionState);
		FieldPromotionState = None;
	}
}

simulated function string GetCommandPackageName()
{
	local string pkg;
	local PlayerController otherPC;

	if (Level.NetMode == NM_Standalone)
	{
		if( GameReplicationInfo.GameType == GT_SKIRMISH )
			pkg = CommandCuePkgSKRA;
		else
			pkg = CommandCuePkgSP;
	}
	else
	{
		if (PlayerReplicationInfo.Team.TeamIndex == ETeamIdentifier.TEAM_US)
		{
			if (Player.SplitIndex == 0)	// either for player 1 of splitscreen or system link games
			{
				if( GameReplicationInfo.GameType == GT_SKIRMISH )
				{
					if( PlayerReplicationInfo.TeamID > 0 )
						pkg = CommandCuePkgSKRB;
					else
						pkg = CommandCuePkgSKRA;
				}
				else
				{
					pkg = CommandCuePkgMPUSA;
				}
			}
			else
			{
				otherPC = Level.PlayerControllerList;

				for (otherPC = otherPC.nextPlayerController; otherPC != None; otherPC = otherPC.nextPlayerController)
				{
					if (otherPC != self &&
						otherPC.PlayerReplicationInfo != None &&
						otherPC.PlayerReplicationInfo.Team != None &&
						Viewport(otherPC.Player) != None &&
						otherPC.Player.SplitIndex != Player.SplitIndex)
					{
						break;
					}
				}

				if (otherPC != None)
				{			
					if (otherPC.PlayerReplicationInfo.Team.TeamIndex == PlayerReplicationInfo.Team.TeamIndex)
					{
						if( GameReplicationInfo.GameType == GT_SKIRMISH )
							pkg = CommandCuePkgSKRB;
						else
							pkg = CommandCuePkgMPUSB;
					}
					else
					{
						if( GameReplicationInfo.GameType == GT_SKIRMISH )
							pkg = CommandCuePkgSKRA;
						else
							pkg = CommandCuePkgMPUSA;
					}
				}
				else
				{
					if( GameReplicationInfo.GameType == GT_SKIRMISH )
						pkg = CommandCuePkgSKRA;
					else
						pkg = CommandCuePkgMPUSA;
				}
			}
		}
		else if (PlayerReplicationInfo.Team.TeamIndex == ETeamIdentifier.TEAM_German)
		{
			if (Player.SplitIndex == 0)
			{
				pkg = CommandCuePkgMPDEA;
			}
			else
			{
				otherPC = Level.PlayerControllerList;

				for (otherPC = otherPC.nextPlayerController; otherPC != None; otherPC = otherPC.nextPlayerController)
				{
					if (otherPC != self &&
						otherPC.PlayerReplicationInfo != None &&
						otherPC.PlayerReplicationInfo.Team != None &&
						Viewport(otherPC.Player) != None &&
						otherPC.Player.SplitIndex != Player.SplitIndex)
					{
						break;
					}
				}

				if (otherPC != None)
				{			
					if (otherPC.PlayerReplicationInfo.Team.TeamIndex == PlayerReplicationInfo.Team.TeamIndex)
					{
						pkg = CommandCuePkgMPDEB;
					}
					else
					{
						pkg = CommandCuePkgMPDEA;
					}
				}
				else
				{
					pkg = CommandCuePkgMPDEA;
				}
			}
		}
		else
		{
			if( GameReplicationInfo.GameType == GT_SKIRMISH )
				pkg = CommandCuePkgSKRA;
			else
				pkg = CommandCuePkgMPUSA;
		}
	}

	log( "gbxPlayerController::GetCommandPackageName() - GameType=" $ GameReplicationInfo.GameType, 'RSC' );
	log( "gbxPlayerController::GetCommandPackageName() - Package=" $ pkg, 'RSC' );
	return pkg;
}

simulated function LoadCommandCues()
{
	if ( BulletPassByCue == None )
	{
		BulletPassByCue = LoadSound( "IMPACTS.BULLET_PASSBY" );
	}
}

simulated function bool CanFire()
{
    if( IsInOracleCamMode() )
		return false;

	return super.CanFire();
}

function ClientMatchStarting()
{
	Super.ClientMatchStarting();

	LoadCommandCues();
}

function Possess( Pawn aPawn )
{
	local Unit U;

	Super.Possess( aPawn );

	// What unit should I go into?
	foreach DynamicActors( class'Unit', U )
	{
		if( U.bPullPlayerIn || U.bMakePlayerLeader )
		{
			//SDJ 03/12/2004: Give the unit an oportunity to reject this pawn.  Used in MP to limit player's to specific units.
			if (U.AllowPawnToJoin(aPawn))
			{
				// This unit wants me.
				U.AddMember( gbxPawn( aPawn ));

				if( U.bMakePlayerLeader )
				{
					// This unit wants me to be leader.
					U.SetLeader( gbxPawn( aPawn ));
				}

				// PSV: 6/24/2004 Save the unit so we can reference its subunits when the pawn is dead
				LastPlayerUnit = U;
			}
		}
	}

	MyNavPointUpdateTime = Level.TimeSeconds;
}

simulated exec notinship function ToggleClientMessages()
{
	bDisableClientMessages = !bDisableClientMessages;
}

simulated exec notinship function ToggleSuppressionIcons()
{
	bNoSuppressionIcons = !bNoSuppressionIcons;
//	bTargetOrderPawns = bNoSuppressionIcons;

	if( bNoSuppressionIcons )
	{
		ClientMessage("Suppression Icons off");
	}
	else
	{
		ClientMessage("Suppression Icons on");
	}

}

simulated exec notinship function ToggleCommandRing()
{
	bUseCommandProjector = !bUseCommandProjector;

	if( bUseCommandProjector )
	{
		ClientMessage("Command Ring in Projector mode");
	}
	else
	{
		ClientMessage("Command Ring in StaticMesh mode");
	}
}

simulated exec notinship function ToggleAssaultInterface()
{
	if( AssaultInterface == ASSAULT_Toggle )
	{
		AssaultInterface = ASSAULT_FireChord;
		ClientMessage("Assault in Fire Chord mode");
	}
	else
	{
		AssaultInterface = ASSAULT_Toggle;
		ClientMessage("Assault in Toggle mode");
	}
}

simulated function bool ShowUnitIcon( InWorldUnitIcon anIcon )
{
	// Confirm the icon represents a valid unit.
	if( anIcon == None || anIcon.MyUnit == None || !anIcon.MyUnit.AnyLivingMembers() )
	{
		return false;
	}

	// Consider conditions relating to being in OracleCam mode.

	if( OracleCam != None && OracleCam.bWantOracleCamMode )
	{
		// In oracle cam mode.

		// The icon's unit is a subunit of the player's unit (show friendly, owned units).
		if( gbxPawn( Pawn ).MyUnit.IsSubUnit( anIcon.MyUnit ) )
		{
			return true;
		}

		// The icon's unit is a known enemy unit.
		if( gbxPawn( Pawn ).MyUnit.MyUnitController.IsUnitKnown( anIcon.MyUnit ))
		{
			return true;
		}

		// Don't show any other unit icons in oracle cam mode.
		return false;
	}
	else
	{
		// Not in oracle cam mode.

		// Cull out NoSuppressionIcon mode cases.

		if( Level.bNoSuppressionIcons )
		{
			// Suppression icons outlawed in this level.
			return false;
		}

		if (bHideSuppressionIcons)
			return false;

		if( GetbNoSuppressionIcons() )
		{
			// Never show icons with nosuppressionicons and targetorderpawn options.
			if( bTargetOrderPawns )
			{
				return false;
			}
			
			// Only show icons when ordering in no suppression mode.
			if( !IsOrdering() )
			{
				return false;
			}
		}

		// At this point, definitely show the icon if it is being targetted.
		if( anIcon.GetNumAttachedIcons() > 0 )
		{
			return true;
		}

		//SDJ 05/28/2004: Only show the player's unit in oracle cam mode.
		if( anIcon.MyUnit.IsLeaderHumanPlayer() )
		{
			return false;
		}

		// If the unit is known, maybe show it.
		if( gbxPawn( Pawn ).MyUnit.MyUnitController.IsUnitKnown( anIcon.MyUnit ))
		{
			return true;

			/* Preserving this in case we want to go back to the old method of contextually hiding the icons
			// If the player is giving an order, show known units.
			if( IsOrdering() )
			{
				return true;
			}

			// If it is not entirely unsuppressed, or has been unsuppressed for less than a few seconds, show it.
			if( anIcon.MyUnit.MyUnitController.GetUnsuppressionDuration() <= 3.0 )
			{
				return true;
			}
			*/
		}
	}

	return false;
}

simulated function bool ShouldRefuseIconOcclusion( InWorldIcon anIcon )
{
	return IsInOracleCamMode() || IsOrdering() || anIcon.GetNumAttachedIcons() > 0;
}


simulated function bool ShouldShowSuppressionClockForUnitIcon( InWorldUnitIcon anIcon )
{
	local bool rslt;

	if (bHideSuppressionIcons)
		return false;
	
	rslt = !GetbNoSuppressionIcons() && !IsInOracleCamMode() && !gbxPawn( Pawn ).MyUnit.SameTeamAsUnit( anIcon.MyUnit );
	
	return rslt;
}

simulated function bool GetbNoSuppressionIcons()
{
	local bool rslt;

	rslt = bNoSuppressionIcons;

	if ((Level.NetMode != NM_StandAlone) && (GameReplicationInfo.GameType != GT_SKIRMISH))
	{
		rslt = true;
	}
	else
	{
		if (GameReplicationInfo.GameType != GT_SKIRMISH)
		{
			if (Level.Game.GameDifficulty == EDifficulty.DIFF_Authentic)
			{
				rslt = true;
			}
		}
	}

	if (bForceSuppressionIcons)
	{
		rslt = false;
	}
	
	return rslt;
}


function ClientMessage( coerce string S, optional Name Type )
{
	if( !bDisableClientMessages )
	{
		Super.ClientMessage( S, Type );
	}
}

simulated function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
{
	local vector NearestPoint;		// The nearest point to the pawn that this trace passed through.
	local float MissDistance;		// How far away from me the bullet passed.
	local float MissDistanceRelative;		// How far away from me the bullet passed, scaled and clamped to (0,1)
	local float ShotOriginDistance;	// How far from me the shot originated.
	local vector TraceNormal;
	local bool	 bDesaturated;

	TraceNormal = Normal( Start - End );

	NearestPoint = End + TraceNormal * (( Pawn.Location - End ) dot TraceNormal );

	MissDistance = VSize( NearestPoint - Pawn.Location ) - Pawn.CollisionRadius;
	MissDistanceRelative =
		FClamp(
			MissDistance / ( gbxPawn( Pawn ).MyBulletListener.CollisionRadius - Pawn.CollisionRadius ),
			0.0, 1.0 );

	ShotOriginDistance = VSize( Start - Pawn.Location );

	if( ShotOriginDistance >= MinPassbyShotDistance )
	{
		if ( Pawn.IsLocallyControlled() )
		{
			DoBulletWhiz( NearestPoint );
		}
		else
		{
			ClientDoBulletWhiz( NearestPoint );
		}
	}
	if (!bDisableCombatDesat)
	{
		if (!(Pawn.bSpecialCalcView) && (Level.Game.GameSpeed == 1.0))
		{
			if (CombatDesaturationAmount > 0)
			{
				bDesaturated = true;
			}
			else
			{
				bDesaturated = false;
			}
			CombatDesaturationAmount = Clamp( CombatDesaturationAmount + COMBAT_DESAT_INCREMENT, 0, MAX_COMBAT_DESAT );
			if (bDesaturated)
			{
				UpdateCamDesaturation( CombatDesaturationAmount );
			}
			else
			{
				BeginCamDesaturation( CombatDesaturationAmount );
			}
			flLastCombatDesatTime = Level.TimeSeconds;
		}
	}
}

simulated function DoBulletWhiz( vector loc )
{
	local BulletPassbyProxy proxy;

	// Create proxy to represent bullet passing.
	proxy = PlaceBulletPassbyProxy( loc );

	// Make noise near the player to represent bullet whizzing past.

	// TODO STEPHEN - Maybe play different sounds depending on MissDistanceRelative. Certainly affect volume.
	if( BulletPassByCue != None )
	{
		proxy.PlaySoundCue( BulletPassByCue, SLOT_None,,,,, );
	}
}

simulated function ClientDoBulletWhiz( vector loc )
{
	DoBulletWhiz( loc );
}

simulated function BulletPassbyProxy PlaceBulletPassbyProxy( vector loc )
{
	// TODO Keep queue of proxies to avoid many spawns/destroys.
	return Spawn( class'BulletPassbyProxy',,, loc );
}

simulated function PlayPainSound()
{
	//Pawn.PlayOwnedSoundCue( PainCue, SLOT_Talk,,,,,true );
	Level.TheAISpeechManager.PlaySpeech(
		Pawn, 
		None,
		'Pain',
		,
		, 
		0.0, 
		, 
		5.0, 
		0.5
	);
}

simulated function NotifyUnitOfVisibleEnemies()
{
	local vector LookVector, TestPawnVector, MyVector, HitLocation, HitNormal;
	local gbxPawn TestPawn;
	local Actor HitActor;
	local float LookTargetDot;
	local gbxPawn Myself;

	Myself = gbxPawn(Pawn);
	if( Myself == None )
		return;

	if( Myself.MyUnit == None )
	{
		return;
	}

	LookVector = Vector( Rotation );
	MyVector = Pawn.Location + Pawn.EyePosition();

	foreach DynamicActors( class'gbxPawn', TestPawn )
	{
		if( TestPawn.MyUnit != None && !TestPawn.SameTeamAs(Pawn) )
		{
			// My unit is already aware of this unit .. go ahead and refresh it.
			if ( Myself.MyUnit.MyUnitController.IsUnitKnown(TestPawn.MyUnit) )
			{
				Myself.MyUnit.MyUnitController.UnitMemberUpdatedTarget( TestPawn );
				continue;
			}

			TestPawnVector = Normal( (TestPawn.Location + TestPawn.EyePosition()) - MyVector );
			LookTargetDot = LookVector dot TestPawnVector;

			if( LookTargetDot >= FoundEnemyCosAngleMin )
			{
				// Found an enemy within our view.  See if it is visible.
				HitActor = Trace( HitLocation, HitNormal, TestPawn.Location + TestPawn.EyePosition(), MyVector, true );

				// If our trace hit the pawn, we can see him
				// GBX:PAD: See if this trace hit nothing since StaticPawn's are not solid, but we still need to
				// test for visibility.
				if( (HitActor == TestPawn) || (HitActor == None) )
				{
					Myself.MyUnit.MyUnitController.UnitMemberUpdatedTarget( TestPawn );
				}
			}
		}
	}
}

function bool SameTeamAs( Controller other )
{
//	Log( Name $ "(" $ Pawn.Name $ ").SameTeamAs()", 'Mind' );

	if( gbxPawn( Pawn ) == None )
	{
		Log( "WARNING: " $ self $ ".SameTeamAs( " $ other $ " ) found gbxPawn( Pawn ) == None.", 'Pawn' );
		return false;
	}
	return gbxPawn( Pawn ).SameTeamAs( other.Pawn );
}

simulated function bool GetOrderInfoAtTrace( out Vector OrderLocation, out InWorldAttachTarget FoundAttachTarget, out gbxPawn FoundAttachPawn, out Vector HitNormal )
{
	// FUNCTION USAGE:
	// If legal order position, returns true; otherwise you should ignore the output parameters.
	// If TargetUnit != None, this is a target order.
	// Else, this is a move order to OrderLocation.

	local Actor HitActor;
	local vector LookVector, TraceStart, TraceEnd, HitLocation, Extents, DeltaNormal, LookGroundLocation;
	local float Dist, distToTargetPawn, bestTargetScore, cosAngle, angA, angR, lookDist;
	local float offsetAtten;
	local Actor AssociatedActor;
	local Unit AssociatedUnit;
	local InWorldAttachTarget anIcon;
	local gbxPawn TestPawn;

	FoundAttachTarget = None;

	LookVector = Vector( Rotation );

	if( Pawn.bIsManningTurret )
	{
		TraceStart = gbxPawn(Pawn).Turret.GetMuzzleLocationWorld();
	}
	else
	{
		TraceStart = Pawn.Location + Pawn.EyePosition();
	}

	// If we're looking at a downward angle, start the trace above our heads so it is easier to place the command ring opposite of a close obstacle
	if( Rotation.Pitch > 49152 )
	{
		// 1. First see how far our raw trace would be
		TraceEnd = TraceStart + ( LookVector * TeamOrderTraceFar );

		HitActor = Trace(
			HitLocation,
			HitNormal,
			TraceEnd,
			TraceStart,
			true			// Do trace against actors
		);

		LookGroundLocation = HitLocation;
		
		// 2. Trace to find the ceiling; reset TraceStart to the ceiling or distance defined in ORDER_TRACE_OFFSET

		if( Pawn.bIsManningTurret )
		{
			offsetAtten = ComputeAttenuation( 0.5, float( Rotation.Pitch - 49152 ) / 16384.0, 1.0 );
		}
		else
		{
			offsetAtten = ComputeAttenuation( 0.75, float( Rotation.Pitch - 49152 ) / 16384.0, 1.0 );
		}

		TraceEnd = TraceStart + vect(0,0,1) * offsetAtten * ORDER_TRACE_OFFSET;

		HitActor = Trace(
			HitLocation,
			HitNormal,
			TraceEnd,
			TraceStart,
			true			// Do trace against actors
		);

		if( HitActor != None )
		{
			TraceStart = HitLocation - vect(0,0,1) * 32.0f;
		}
		else
		{
			TraceStart = TraceEnd;
		}

		// 3. Calculate new LookVector from the new position, based on where the player is looking.
		if( LookGroundLocation != vect(0,0,0) && LookGroundLocation.Z >= Pawn.Location.Z - Pawn.CollisionHeight )
		{
			angR = ( ( Rotation.Pitch - 49152 ) / 182.0444444f /* 65536.0 / 360.0 */ )  * ( 0.01745329f /* Pi / 180 */ );
			angA = Pi / 2 - angR;

			lookDist = ( Pawn.BaseEyeHeight * 2 ) / tan( angA );

			LookGroundLocation = Pawn.Location - ( vect(0,0,1) * Pawn.CollisionHeight ) + Normal( LookVector * vect(1,1,0) ) * lookDist;
		}

		LookVector = Normal( LookGroundLocation - TraceStart );
	}

	TraceEnd = TraceStart + ( LookVector * TeamOrderTraceFar );

	// Determine whether this is a target or move command.
	// If enemies are within a radius of the hit location, it's a target command.

	if( bTargetOrderEnabled )
	{
		bestTargetScore = -1;	// Very wide/bad.

		FoundAttachTarget = None;
		FoundAttachPawn = None;

		if( bTargetOrderPawns )
		{
			HitActor = Trace(
				HitLocation,
				HitNormal,
				TraceEnd,
				TraceStart,
				true			// Do trace against actors
			);

			//NAC+:  Used to return false here, but this kept us from colliding against BSP, added code to make it work with BSP as well.
			if( HitActor == Level )
			{
				// The user is trying to command the selected unit to move to, target, or otherwise interact with
				// the point he is looking at.

				HitActor = Trace(
					HitLocation,
					HitNormal,
					TraceEnd,
					TraceStart,
					false
				);
				if( HitActor != None )
				{
					if( bUseCommandProjector )
					{
						OrderLocation = HitLocation;
						return true;
					}

					//
					// Find a location near the hit point that is big enough for a person.
					//

					Dist = VSize( HitLocation - TraceStart );

					TraceEnd = HitLocation;
					TraceStart = HitLocation - LookVector * FMin( Dist, TeamOrderTraceNear );
					Extents = vect( 1, 1, 1 ) * Pawn.CollisionRadius;

					HitActor = Trace(
						OrderLocation,
						HitNormal,
						TraceEnd,
						TraceStart,
						false,
						Extents
					);

					if( HitActor != None )
					{
						// Trace down to the ground.

						TraceEnd = OrderLocation - vect( 0, 0, 10000 );
						TraceStart = OrderLocation;
						Extents = vect( 1, 1, 1 ) * Pawn.CollisionRadius;

						HitActor = Trace(
							OrderLocation,
							HitNormal,
							TraceEnd,
							TraceStart,
							false,
							Extents
						);

						if( HitActor != None )
						{
							// Now move the order location up a bit.
							OrderLocation.Z += 16;
							return true;
						}
					}
				}
				OrderLocation = Pawn.Location + Pawn.EyePosition() + ( LookVector * TeamOrderTraceFar );

				return false;
			}

			if( HitLocation == vect(0,0,0) )
				HitLocation = TraceEnd;

			// Am I "shooting" an enemy. If so, just use him as the attach pawn immediately.
			TestPawn = gbxPawn( HitActor );
			if( (TestPawn != None) && (!TestPawn.IsDead()) && (TestPawn.MyUnit != None) && (TestPawn.PawnTeam != TEAM_None) && !TestPawn.SameTeamAs(Pawn) )
			{
				FoundAttachPawn = TestPawn;
				OrderLocation = HitLocation;
				return true;
			}
			else 
			{
				FoundAttachPawn = None;
			}

			Dist = VSize( HitLocation - TraceStart );

			foreach DynamicActors( class'gbxPawn', TestPawn )
			{
				if( (!TestPawn.IsDead()) && (TestPawn.MyUnit != None) && (TestPawn.PawnTeam != TEAM_None) && !TestPawn.SameTeamAs(Pawn) )  // Pawn on the enemy team.
				{
					// Is he within a reasonable cone of my view angle?
					DeltaNormal = Normal( TestPawn.Location - TraceStart );
					cosAngle = LookVector dot DeltaNormal;

					if( cosAngle >= PawnTargetCosAngleMin )
					{
						// So far, so good.

						// But is the distance to this guy not ridiculously beyond my hit location?
						distToTargetPawn = VSize( TestPawn.Location - TraceStart );
						if( Dist >= distToTargetPawn - 2000 )
						{
							// This seems like a good pawn to consider. Either my hit location is beyond him or he's less than 50%
							// beyond the hit location.

							// Score him according to cos and dist.
							cosAngle = (( cosAngle - PawnTargetCosAngleMin ) / ( 1.0 - PawnTargetCosAngleMin )) * distToTargetPawn;

							if( cosAngle > bestTargetScore )
							{
								FoundAttachPawn = TestPawn;
								bestTargetScore = cosAngle;
								//FoundAttachTarget =TestPawn.MyUnit.MyInWorldIcon;
							}
						}
					}
				}
			}
			//NAC-

			if( (FoundAttachPawn != None) && (FoundAttachPawn.MyUnit != None) && (FoundAttachPawn.PawnTeam != TEAM_None) && !FoundAttachPawn.SameTeamAs(Pawn) )
			{
				OrderLocation = HitLocation;
				return true;
			}
			else {
				FoundAttachPawn = None;
			}

			foreach DynamicActors( class'InWorldAttachTarget', anIcon )
			{
				AssociatedActor = anIcon.GetAssociatedActor();

				if( AssociatedActor != None )
					AssociatedUnit = Unit( AssociatedActor );

				if( AssociatedUnit != None && anIcon.IsShownInternal() )
				{
					// Is it within angular range (screen space) of my look vector?

					DeltaNormal = Normal( anIcon.Location - TraceStart );

					cosAngle = LookVector dot DeltaNormal;

					if( cosAngle >= UnitTargetCosAngleMin && cosAngle > bestTargetScore )
					{
						// Pick a pawn in this unit (if it is one)
						FoundAttachPawn = AssociatedUnit.Members[0];
						bestTargetScore = cosAngle;
					}
				}
			}

			if( (FoundAttachPawn != None) && (FoundAttachPawn.MyUnit != None) && (FoundAttachPawn.PawnTeam != TEAM_None) && !FoundAttachPawn.SameTeamAs(Pawn) )
			{
				OrderLocation = HitLocation;
				return true;
			}
			else {
				FoundAttachPawn = None;
			}
		}
		else
		{
			foreach DynamicActors( class'InWorldAttachTarget', anIcon )
			{
				AssociatedActor = anIcon.GetAssociatedActor();

				if( AssociatedActor != None && anIcon.IsShownInternal() && anIcon.CanAcceptAttachmentsFrom( Pawn )  )
				{
					// Is it within angular range (screen space) of my look vector?

					DeltaNormal = Normal( anIcon.Location - TraceStart );

					cosAngle = LookVector dot DeltaNormal;

					if( cosAngle >= UnitTargetCosAngleMin && ( FoundAttachTarget == None || cosAngle > bestTargetScore ))
					{
						FoundAttachTarget = anIcon;
						bestTargetScore = cosAngle;
					}
				}
			}

			// Did we find an attach target?
			if( (FoundAttachPawn != None) && (FoundAttachPawn.MyUnit != None) && (FoundAttachPawn.PawnTeam != TEAM_None) && !FoundAttachPawn.SameTeamAs(Pawn) )
			{
				return true;
			}
			else {
				FoundAttachPawn = None;
			}
		}
	}

	// The user is trying to command the selected unit to move to, target, or otherwise interact with
	// the point he is looking at.

	HitActor = Trace(
		HitLocation,
		HitNormal,
		TraceEnd,
		TraceStart,
		false
	);

	if( HitActor != None )
	{
		if( bUseCommandProjector )
        {
		    OrderLocation = HitLocation;
		    return true;
        }

		//
		// Find a location near the hit point that is big enough for a person.
		//

		Dist = VSize( HitLocation - TraceStart );

		TraceEnd = HitLocation;
		TraceStart = HitLocation - LookVector * FMin( Dist, TeamOrderTraceNear );
		Extents = vect( 1, 1, 1 ) * Pawn.CollisionRadius;

		HitActor = Trace(
			OrderLocation,
			HitNormal,
			TraceEnd,
			TraceStart,
			false,
			Extents
		);

		if( HitActor != None )
		{
			// Trace down to the ground.

			TraceEnd = OrderLocation - vect( 0, 0, 10000 );
			TraceStart = OrderLocation;
			Extents = vect( 1, 1, 1 ) * Pawn.CollisionRadius;

			HitActor = Trace(
				OrderLocation,
				HitNormal,
				TraceEnd,
				TraceStart,
				false,
				Extents
			);

			if( HitActor != None )
			{
				// Now move the order location up a bit.
				OrderLocation.Z += 16;
				return true;
			}
		}
	}

/*
		//
		// Find a location near the hit point that is big enough for a person.
		//

		Dist = VSize( HitLocation - TraceStart );

		// Trace back toward the camera some distance, but don't go through obstacles.
		TraceEnd = TraceStart;
		TraceStart = HitLocation;

		Extents = vect( 1, 1, 1 ) * Pawn.CollisionRadius;

		HitActor = Trace(
			OrderLocation,		// Not really getting the order location here.
			HitNormal,
			TraceEnd,
			TraceStart,
			false,
			Extents
		);

		if( HitActor != None )
		{
			Dist = VSize( OrderLocation - TraceStart );

			if( Dist < Pawn.CollisionRadius )
			{
				// Failed to go back very far. The next trace should go forward from some arbitrary distance.
				TraceStart = HitLocation - LookVector * TeamOrderTraceNear;
			}
			else
			{
				TraceStart = OrderLocation;
			}
		}
		else
		{
			// Hit nothing. The next trace should go forward from some arbitrary distance.
			TraceStart = HitLocation - LookVector * TeamOrderTraceNear;
		}

		TraceEnd = HitLocation;

		HitActor = Trace(
			OrderLocation,
			HitNormal,
			TraceEnd,
			TraceStart,
			false,
			Extents
		);

		if( HitActor != None )
		{
			// Trace down to the ground.

			TraceEnd = OrderLocation - vect( 0, 0, 10000 );
			TraceStart = OrderLocation;
			Extents = vect( 1, 1, 0.5 ) * Pawn.CollisionRadius;

			HitActor = Trace(
				OrderLocation,
				HitNormal,
				TraceEnd,
				TraceStart,
				false,
				Extents
			);

			if( HitActor != None )
			{

				// Now move the order location up a bit.
				OrderLocation.Z += 16;
				return true;
			}
		}
	}
*/

	// This order is invalid, but find a place to point at anyway.
	OrderLocation = Pawn.Location + Pawn.EyePosition() + ( LookVector * TeamOrderTraceFar );

	return false;
}

event ServerPlayerTick( float DeltaTime )
{
	Super.ServerPlayerTick(DeltaTime);

	UpdateNavPoint();
}

simulated function UpdateCameraEffects( float DeltaTime )
{
	local int playerindex;

	playerindex = 0;

	if (Player != None)
		playerindex = Player.SplitIndex;

	if (CombatDesaturationAmount > 0)
	{
		if ((Level.TimeSeconds - flLastCombatDesatTime) > COMBAT_DESAT_TIME_SLOT)
		{
			CombatDesaturationAmount = max( 0, CombatDesaturationAmount - COMBAT_DESAT_INCREMENT );
			flLastCombatDesatTime = Level.TimeSeconds;
			if (CombatDesaturationAmount == 0)
			{
				// GBX:PAD: I probably need to find a better way to do this, but basically, after the player
				// has gone into desat mode from combat, make sure to turn off the glow effect so that we stay
				// in a subdued lighting for the rest of the level, or until a mapper turns on the glow again.
				Level.CameraEffectManager[playerindex].DefaultCameraMode = CAM_None;
				EndCamDesaturation();
			}
			else
			{
				UpdateCamDesaturation( CombatDesaturationAmount );
			}
		}
	}

	if ( Level.CameraEffectManager[playerindex] != None )
	{
		Level.CameraEffectManager[playerindex].UpdateCameraEffect(DeltaTime);
	}
}

simulated function UpdateSituationalAwarenessCamOverlayAlpha( float DeltaTime, bool bDesaturate )
{
	local int playerindex;
	local CamSituationalAwareness SACam;

	playerindex = 0;

	if (Player != None)
		playerindex = Player.SplitIndex;

	if ( Level.CameraEffectManager[playerindex] != None && Level.CameraEffectManager[playerindex].CurrentCameraEffect != None )
	{

		SACam = CamSituationalAwareness( Level.CameraEffectManager[playerindex].CurrentCameraEffect );

		if( SACam != None )
		{
			SACam.UpdateOverlayAlpha( DeltaTime, bDesaturate );
		}
	}
}

simulated function PlayerTick( float DeltaTime )
{
	local InWorldUnitIcon aUnitIcon;
	local Unit addresseeUnit, victimUnit;
	local Actor AssociatedActor;
	local float DotProduct;
	
	if ((!bFrozen) && (FieldPromotionState != None) && (FieldPromotionState.IsInitialized()))
	{
		FieldPromotionState.PlayerTick( DeltaTime );
	}
	
	Super.PlayerTick( DeltaTime );

	if (Pawn == None)
		return;

	UpdateCameraEffects( DeltaTime );

	// Cancelled order if empty or invalid addressee unit.
	if ( GetAddresseeUnit() == None )
	{
		CancelOrderIcon();
	}

	if( bLButton == 0 && OrderIcon != None && OrderIcon.IsShown() )
	{
		CancelOrderIcon();
	}

	// GBX:PAD: If the player input is in limited mode, don't allow squad commands.
	if (!bLimitedMode && (gbxPawn(Pawn) != None) && gbxPawn(Pawn).MyUnit != None && gbxPawn(Pawn).MyUnit.NumSubUnits > 0 )
	{
		////>SJP: As you hold down bUnitSelect, the selected sub-unit is told to fall in.  If you continue to hold, at the next interval,
		//// all remaining sub-units will be told to fallin.
		if( bUnitSelect == 1 )
		{
			if( NextUnitAttachTime == 0 )
			{
				NextUnitAttachTime = Level.UniversalTimeSeconds + HoldUnitSelectToAttachTime;
			}
			else if( NextUnitAttachTime < Level.UniversalTimeSeconds )
			{
				if( FallInIssued )
				{
					if( !AllFallInIssued )
					{
						OrderFallIn( true );
						AllFallInIssued = true;
					}
				}
				else
				{
					OrderFallIn();
					FallInIssued = true;
				}

				NextUnitAttachTime = Level.UniversalTimeSeconds + HoldUnitSelectToAttachAllTime;
			}
		}
		else
		{
			if( NextUnitAttachTime > Level.UniversalTimeSeconds && !FallInIssued )
			{
				ToggleAddresseeUnit();
			}

			NextUnitAttachTime = 0;
			FallInIssued = false;
			AllFallInIssued = false;
		}
	}
	/////<

	// Manage the queue of speech events for the player's pawn to say.
	//if ( Level.TimeSeconds > SpeechFinishedTime && SpeechQueue.Length > 0 )
	//{
	//	Pawn.PlayOwnedSoundCue( SpeechQueue[ 0 ], SLOT_Talk,,,,, );
	//	SpeechFinishedTime = Level.TimeSeconds + 0.8;
	//	SpeechQueue.Remove( 0, 1 );
	//}

	///  Can we see any enemies?
	if( NextEnemyUnitSearchTime < Level.TimeSeconds )
	{
		NextEnemyUnitSearchTime = Level.TimeSeconds + EnemyUnitSearchInterval;
		NotifyUnitOfVisibleEnemies();
	}

	if( ((gbxPawn(Pawn) != None) && gbxPawn(Pawn).MyUnit != None) && (OrderIcon != None) && OrderIcon.IsShown() )
	{
		// Display all friendly unit icons iff in ordering mode.
		foreach DynamicActors( class'InWorldUnitIcon', aUnitIcon )
		{
			if( aUnitIcon.MyUnit.SameTeamAs( Pawn ))
			{
				aUnitIcon.SetOrderMode( OrderIcon != None && OrderIcon.IsShown() );
			}
		}

		if( OrderIcon != None && OrderIcon.IsShown() )
		{
			// GBX:PAD: Since the Unit ID is a field in the Unit, get that information now to determine which command
			// "icon" to use when directing a fire team.

			addresseeUnit = GetAddresseeUnit();

			if ( addresseeUnit != None)
			{
				if (bUseStickyTargeting)
				{
					if (SavedFoundAttachTarget != None)
					{
						DotProduct = vector(Rotation) dot Normal(SavedFoundAttachTarget.Location - Pawn.Location);
						if (DotProduct > 0.995)
							fUpdateOrderIconTime = Level.UniversalTimeSeconds + 0.1;  // make the targeting icon stick to where it was last
					}

					if (SavedFoundAttachPawn != None)
					{
						DotProduct = vector(Rotation) dot Normal(SavedFoundAttachPawn.Location - Pawn.Location);
						if (DotProduct > 0.995)
							fUpdateOrderIconTime = Level.UniversalTimeSeconds + 0.1;  // make the targeting icon stick to where it was last
					}
				}

				if (((SavedFoundAttachTarget == None) && (SavedFoundAttachPawn == None)) ||
					(fUpdateOrderIconTime <= Level.UniversalTimeSeconds))
				{
					fUpdateOrderIconTime = Level.UniversalTimeSeconds;

					bSavedIsAtValidPosition = GetOrderInfoAtTrace( SavedOrderLocation, SavedFoundAttachTarget, SavedFoundAttachPawn, SavedOrderHitNormal );
				}

				OrderIcon.Update( 
					GetAlliedUnitSlot( addresseeUnit ),
					addresseeUnit.UnitType,
					bSavedIsAtValidPosition,
					SavedOrderLocation,
					SavedFoundAttachTarget,
					SavedFoundAttachPawn,
					SavedOrderHitNormal );

				// Determine whether this is a proposed assault or target order.
				if( AssaultInterface == ASSAULT_Toggle )
				{
					if( SavedFoundAttachTarget != None )
					{
						AssociatedActor = SavedFoundAttachTarget.GetAssociatedActor();
						if ( AssociatedActor.IsA( 'Unit' ) )
						{
							victimUnit = Unit( AssociatedActor );
						}
					}
					else if( (SavedFoundAttachPawn != None) && (SavedFoundAttachPawn.MyUnit != None) && (SavedFoundAttachPawn.PawnTeam != TEAM_None) && !SavedFoundAttachPawn.SameTeamAs(Pawn) )
					{
						// This is a target or assault command.
						victimUnit = SavedFoundAttachPawn.MyUnit;
					}

					if( victimUnit != None )
					{
						OrderIcon.SetAssaulting( addresseeUnit.AssignedTargetUnit == victimUnit && !addresseeUnit.bAssaultingTargetUnit );
					}
					else
					{
						OrderIcon.SetAssaulting( false );
					}
				}
				else
				{
					OrderIcon.SetAssaulting( false );
				}
			}
		}
	}
}

function UpdateNavPoint()
{
	local float distance;
	local ActorLite ClosestNavPoint;
	local bool bStoleNavPoint;
	local bool bSkipThisNavPoint;
	local Pawn NavPointClaimant;
	local gbxPawn OtherPawn;
	local Vector NavPointLoc;
	local gbxAIController OtherController;  // this should usually be 'Mind' but we can't reference from gbxBase
	local vector TempLoc;
	local gbxPawn MyGbxPawn;

	if (MyNavPointUpdateTime < Level.TimeSeconds)  // time to update nearest NavigationPoint to player yet?
	{
		MyNavPointUpdateTime = Level.TimeSeconds + 1.0f;

		distance = 0.0f;

		MyGbxPawn = gbxPawn(Pawn);

		if (MyGbxPawn != None)
		{
			if (MyGbxPawn.MyClaimedNavPoint != None)
			{
				if (MyGbxPawn.MyClaimedNavPoint.bIsNavigationPoint)
					distance = VSizeIgnoreZ(NavigationPoint(MyGbxPawn.MyClaimedNavPoint).Location - MyGbxPawn.Location);
				else if (MyGbxPawn.MyClaimedNavPoint.bIsNavigationPointLite)
					distance = VSizeIgnoreZ(NavigationPointLite(MyGbxPawn.MyClaimedNavPoint).Location - MyGbxPawn.Location);
			}

			// do we not have a NavigationPoint yet, or are we far enough from the previous one yet?
			if ((MyGbxPawn.MyClaimedNavPoint == None) || (distance > 400.0f))
			{
				// Offset upwards 200 units to handle case of player riding on the tank (since the Trace will
				// more than likely fail to "see" the nearest NavPoint when the player is riding the tank)
				// The GetNearestNavpoint function ignores the Z height when finding the nearest Navpoint anyway
				TempLoc = MyGbxPawn.Location + vect(0,0,200.0);

				ClosestNavPoint = GetNearestNavpoint( TempLoc, 4000.0, true, true, true, true, Pawn );

				if ((ClosestNavPoint != None) && (ClosestNavPoint != MyGbxPawn.MyClaimedNavPoint))
				{
					bStoleNavPoint = false;
					bSkipThisNavPoint = false;

					// check if point is already claimed by an AI Pawn...
					NavPointClaimant = None;
					if (ClosestNavPoint.bIsNavigationPoint)
						NavPointClaimant = NavigationPoint(ClosestNavPoint).Claimant;
					else if (ClosestNavPoint.bIsNavigationPointLite)
						NavPointClaimant = NavigationPointLite(ClosestNavPoint).Claimant;

					if (NavPointClaimant != None)
					{
						OtherPawn = gbxPawn(NavPointClaimant);
		
						if (OtherPawn != None)
						{
							if (ClosestNavPoint.bIsNavigationPoint)
								NavPointLoc = NavigationPoint(ClosestNavPoint).Location;
							else if (ClosestNavPoint.bIsNavigationPointLite)
								NavPointLoc = NavigationPointLite(ClosestNavPoint).Location;

							// see if Other Pawn is fairly close to the NavPoint...
							if (VSize(OtherPawn.Location - NavPointLoc) < OtherPawn.CollisionRadius * 4.0)
							{
								// Other Pawn is already at this NavPoint, don't steal it from him (otherwise guys
								// get REAL "jittery" around you when you walk up to them while their standing at
								// a NavigationPoint and they always run away from you).

								bSkipThisNavPoint = true;
							}

							if (!bSkipThisNavPoint)
							{
								// get the other pawn to release his claim on the NavPoint...
								if (ClosestNavPoint == OtherPawn.MyClaimedNavPoint)
								{
									OtherPawn.UnClaimNavPoint();
									bStoleNavPoint = true;
								}
							}
						}

						if (!bSkipThisNavPoint)
						{
							MyGbxPawn.ClaimNavPoint( ClosestNavPoint );

							OtherController = gbxAIController( OtherPawn.Controller );
							if (OtherController != None)
							{
								if (bStoleNavPoint)
									OtherController.NavigationPointStolen( ClosestNavPoint );
							}
						}
					}
					else  // else not already claimed, just claim it...
					{
						MyGbxPawn.ClaimNavPoint( ClosestNavPoint );
					}

					if (!bSkipThisNavPoint)
					{
						if( MyGbxPawn.MyUnit != None && MyGbxPawn.MyUnit.Leader == MyGbxPawn )
						{
							// I'm leading my unit. Set the formation center.
							MyGbxPawn.MyUnit.OrderMove( ClosestNavPoint );
						}
					}
				}
			}
		}
	}
}

exec simulated function CancelOrderIcon()
{
	if (bLimitedMode)
		return;

	if( OrderIcon != None )
	{
		OrderIcon.DetachFromParent();
		OrderIcon.bDestroyWhenNextHidden = true;
		OrderIcon.Hide();
		OrderIcon = None;
	}
}

exec simulated function ShowInWorldOrderIcon()
{
	if (bLimitedMode)
		return;
		
	if ( Level.Pauser == PlayerReplicationInfo ) // Dont change view while paused.
		return;
		
	// Can't order in SA view.
	if( IsInOracleCamMode() )
	{
		return;
	}

	// Make sure the player isn't pushing this button too quickly.
	if( TimeLastOrder + TeamOrderRepeatDelay > Level.TimeSeconds )
	{
		// The button is being pushed pretty fast after the last order was given. Is this illegal?
		if( AssaultInterface != ASSAULT_Toggle || TypeLastOrder == ORDER_Move || TypeLastOrder == ORDER_FallIn || TypeLastOrder == ORDER_FallOut )
		{
			// Yes, it's illegal. Bail out.
			return;
		}
	}

	if( GetAddresseeUnit() != None )
	{
		if( OrderIcon == None )
		{
			// Create the order icon.
			if( bUseCommandProjector )
			{
				OrderIcon = Spawn( class'InWorldOrderIconB', Pawn );
			}
			else
			{
				OrderIcon = Spawn( class'InWorldOrderIcon', Pawn );
			}
			OrderIcon.SetPlayerOwner(self);
			OrderIcon.SetOwner(Pawn);
		}
		
		if ( OrderIcon != None )
		{
			OrderIcon.SetOwner(Pawn);
			OrderIcon.Show();
		}
	}
}

simulated function bool IsOrdering()
{
	return OrderIcon != None;
}

simulated function OrderAttack( Unit VictimUnit, optional bool bForceAssault )
{
	local Unit addresseeUnit;

	if( AssaultInterface == ASSAULT_Toggle )
	{
		addresseeUnit = GetAddresseeUnit();

		if( bForceAssault || ( addresseeUnit.AssignedTargetUnit == VictimUnit && !addresseeUnit.bAssaultingTargetUnit ))
		{
			OrderAssault( VictimUnit );
		}
		else
		{
			OrderTarget( VictimUnit );
		}
	}
	else if( bForceAssault )
	{
		OrderAssault( VictimUnit );
	}
	else
	{
		OrderTarget( VictimUnit );
	}

	LastAttackTargetUnit = VictimUnit;
}

exec simulated function TeamOrder( optional bool bForceAssaultIfAttack )
{
	local Actor AssociatedActor;

	if (bLimitedMode || OrderIcon == None )
		return;

	if( GetAddresseeUnit() == None )
	{
		return;
	}

	if( bSavedIsAtValidPosition )	
	{
		OrderIcon.Execute();

		if( SavedFoundAttachTarget != None )
		{
			AssociatedActor = SavedFoundAttachTarget.GetAssociatedActor();
			if ( AssociatedActor.IsA( 'Unit' ) )
			{
				OrderAttack( Unit( AssociatedActor ), bForceAssaultIfAttack );
			}
			/*
			else if ( AssociatedActor.IsA( 'TurretWeapon' ) )
			{
				// TBD: Man this turret weapon.
				OrderManTurret( TurretWeapon( AssociatedActor ) );
			}
			*/
		}
		else if( SavedFoundAttachPawn != None )
		{
			// This is a target or assault command.
			OrderAttack( SavedFoundAttachPawn.MyUnit, bForceAssaultIfAttack );

			// Kill this icon automatically when it is next hidden.
			OrderIcon.bDestroyWhenNextHidden = true;
		}
		else
		{
			if (bMoveOrderEnabled)
			{
				// This is a move command.
				OrderMove( SavedOrderLocation );
			}

			// Kill this icon automatically when it is next hidden.
			OrderIcon.bDestroyWhenNextHidden = true;

			// Kill the old OrderIcon.
			if( PriorMoveOrderIcon != None )
			{
				PriorMoveOrderIcon.Destroy();
			}

			PriorMoveOrderIcon = OrderIcon;
		}

		// Order successfully given.
		TimeLastOrder = Level.TimeSeconds;
	}
	else
	{
		// Cancel.
		OrderIcon.bDestroyWhenNextHidden = true;
		OrderIcon.Hide();
	}

	OrderIcon = None;
}

simulated exec notinship function NoTarget()
{
	bNeverEnemy = !bNeverEnemy;
}

/////////////////////////////////////////////////////////////////////////////////////////////
// SQUAD COMMAND ////////////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////////////////////////

function BecomingLeader( Unit ledUnit )
{
	// This is called to notify the controller that its pawn is becoming the leader of
	// the ledUnit.

	//
	// Set up the unit for player leadership.
	//

	// One of the subsequent fire teams, if any, become the addressee unit.
	iAddresseeUnit = 0;
}

function Unit GetPlayerLedUnit()
{
	local Unit aUnit;

	if (gbxPawn(Pawn) == None)
		return None;

	aUnit = gbxPawn( Pawn ).MyUnit;

	// Returns the unit, if any, that this player is the leader of.
	if( aUnit != None &&
		aUnit.Leader == Pawn )
	{
//		Log( class $ ".GetPlayerLedUnit() returning " $ MyUnit );
		return aUnit;
	}
	else
	{
//		Log( class $ ".GetPlayerLedUnit() returning None." );
		return None;
	}
}

function QueueSpeech( Cue NextQueue )
{
	SpeechQueue.Length = SpeechQueue.Length + 1;
	SpeechQueue[ SpeechQueue.Length - 1 ] = NextQueue;
}

function ClearSpeechQueue()
{
	SpeechQueue.Remove( 0, SpeechQueue.Length );
}

simulated function ClientSubUnitRemoved(int RemovedSubUnitIndex)
{
	if (Level.NetMode == NM_Client)
	{
		if (iAddresseeUnit >= RemovedSubUnitIndex && iAddresseeUnit > 0)
		{
			iAddresseeUnit--;
		}
	}
}

simulated exec function ToggleAddresseeUnit()
{
	local Unit ledUnit;
	local int oldAUnit;
	
	ledUnit = GetPlayerLedUnit();
	oldAUnit = iAddresseeUnit;

	if( ledUnit != None )
	{
		++iAddresseeUnit;
		if( iAddresseeUnit >= ledUnit.NumSubUnits )
			iAddresseeUnit = 0;

		while (!(ledUnit.SubUnits[iAddresseeUnit].AnyLivingMembers()) && iAddresseeUnit < ledUnit.NumSubUnits)
		{
			iAddresseeUnit++;		
		}
		if( iAddresseeUnit >= ledUnit.NumSubUnits )
			iAddresseeUnit = 0;

		if( oldAUnit != iAddresseeUnit )
		{
			DisplayUnitPawnInfo( iAddresseeUnit );
			HideUnitPawnInfo( oldAUnit );

			// Change sound to A_Interface.Buttons.Situational_View - Only play sound if something happens.
			PlaySound( ToggleAddresseeUnitSound, SLOT_Interact, 1.0, false );
		}


		bAddressTeamLeaderNextTime = true;
	}
}

simulated function DisplayUnitPawnInfo( int subUnitIdx )
{
	local int i;
	local Unit ledUnit;

	ledUnit = GetPlayerLedUnit();

	if( ledUnit == None )
		return;

	for( i = 0; i < ledUnit.SubUnits[ subUnitIdx ].GetNumLivingMembers(); i++ )
	{
		if( Level.TimeSeconds - ledUnit.SubUnits[ subUnitIdx ].Members[ i ].m_flLastDisplayPawnInfo > 1.0f )
		{
			ledUnit.SubUnits[ subUnitIdx ].Members[ i ].m_flLastDisplayPawnInfo = Level.TimeSeconds + 0.5f;
			ledUnit.SubUnits[ subUnitIdx ].Members[ i ].bPawnInfoIconOnly = true;
		}
	}
}

simulated function HideUnitPawnInfo( int subUnitIdx )
{
	local int i;
	local Unit ledUnit;

	ledUnit = GetPlayerLedUnit();

	if( ledUnit == None )
		return;

	for( i = 0; i < ledUnit.SubUnits[ subUnitIdx ].GetNumLivingMembers(); i++ )
	{
		if( ledUnit.SubUnits[ subUnitIdx ].Members[ i ].bPawnInfoIconOnly )
			ledUnit.SubUnits[ subUnitIdx ].Members[ i ].m_flLastDisplayPawnInfo = -1;
	}
}

simulated function byte GetAlliedUnitSlot( Unit aUnit )
{
	local Unit ledUnit;
	local byte iSlot;

	ledUnit = GetPlayerLedUnit();

	if( ledUnit != None )
	{
		for( iSlot = 0; iSlot < ledUnit.NumSubUnits; ++iSlot )
		{
			if( ledUnit.SubUnits[ iSlot ] == aUnit )
			{
				return iSlot;
			}
		}
	}
	return -1;
}

simulated exec function FallInInput()
{
	if (bLimitedMode || IsInAIDebugMode() || IsInOracleCamMode() )
		return;

	OrderFallIn();
}

simulated exec function FallOutInput()
{
	if (bLimitedMode || IsInAIDebugMode() || IsInOracleCamMode() )
		return;

	OrderFallOut();
}

simulated exec function SelectFireTeam()
{
	local int  nCurUnitIdx, nUseUnitIdx, nOtherUnitIdx, nVehicleUnitIdx;
	local Unit ledUnit, tempUnit;	

	ledUnit = GetPlayerLedUnit();
	
	if( (ledUnit != None) && (ledUnit.NumSubUnits > 0) )
	{
		nCurUnitIdx = 0;
		nOtherUnitIdx = -1;
		nUseUnitIdx = -1;
		nVehicleUnitIdx = -1;
		
		do
		{
			tempUnit = ledUnit.SubUnits[ nCurUnitIdx ];
			if (tempUnit==None)
				return;

			if (tempUnit.UnitType == EUnitType.UnitType_Base)
			{
				if (nUseUnitIdx >= 0)
				{
					nOtherUnitIdx = nCurUnitIdx;
				}
				else
				{
					nUseUnitIdx = nCurUnitIdx;
				}
			}
			else if ( tempUnit.UnitType == EUnitType.UnitType_Assault )
			{
				if (nOtherUnitIdx >= 0)
				{
					nUseUnitIdx = nOtherUnitIdx;
					nOtherUnitIdx = nCurUnitIdx;
				}
				else
				{
					nOtherUnitIdx = nCurUnitIdx;
				}
			}
			else if (tempUnit.UnitType == EUnitType.UnitType_Vehicle)
			{
				if (nVehicleUnitIdx >= 0)
				{
					nUseUnitIdx = nVehicleUnitIdx;
					nVehicleUnitIdx = nCurUnitIdx;
				}
				else
				{
					nVehicleUnitIdx = nCurUnitIdx;
				}
			}

			nCurUnitIdx++;
		}
		until (nCurUnitIdx >= ledUnit.NumSubUnits);

		if (nUseUnitIdx >= 0)
		{
			if ((nVehicleUnitIdx >= 0) && (nOtherUnitIdx == -1))
			{
				nOtherUnitIdx = nVehicleUnitIdx;
			}
		}
		else
		{
			if (nVehicleUnitIdx >= 0)
			{
				nUseUnitIdx = nVehicleUnitIdx;
			}
		}
		if (nUseUnitIdx >= 0 && ledUnit.SubUnits[ nUseUnitIdx ].AnyLivingMembers() )
		{
			iAddresseeUnit = nUseUnitIdx;			
			DisplayUnitPawnInfo( iAddresseeUnit );

			if( nOtherUnitIdx >= 0 )
			{
				HideUnitPawnInfo( nOtherUnitIdx );
			}
		}
	}	
}

simulated exec function SelectAssaultTeam()
{
	local int  nCurUnitIdx, nUseUnitIdx, nOtherUnitIdx, nVehicleUnitIdx;
	local Unit ledUnit, tempUnit;

	ledUnit = GetPlayerLedUnit();
	
	if( (ledUnit != None) && (ledUnit.NumSubUnits > 0) )
	{
		nCurUnitIdx = 0;
		nOtherUnitIdx = -1;
		nUseUnitIdx = -1;
		nVehicleUnitIdx = -1;
		
		do
		{
			tempUnit = ledUnit.SubUnits[ nCurUnitIdx ];
			if (tempUnit==None)
				return;

			if (tempUnit.UnitType == EUnitType.UnitType_Assault)
			{
				if (nUseUnitIdx >= 0)
				{
					nOtherUnitIdx = nUseUnitIdx;
					nUseUnitIdx = nCurUnitIdx;
				}
				else
				{
					nUseUnitIdx = nCurUnitIdx;
				}
			}
			else if ( tempUnit.UnitType == EUnitType.UnitType_Base )
			{
				if (nOtherUnitIdx >= 0)
				{
					nUseUnitIdx = nCurUnitIdx;
				}
				else
				{
					nOtherUnitIdx = nCurUnitIdx;
				}
			}
			else if (tempUnit.UnitType == EUnitType.UnitType_Vehicle)
			{
				if (nVehicleUnitIdx >= 0)
				{
					nUseUnitIdx = nCurUnitIdx;
				}
				else
				{
					nVehicleUnitIdx = nCurUnitIdx;
				}
			}

			nCurUnitIdx++;
		}
		until (nCurUnitIdx >= ledUnit.NumSubUnits);

		if (nUseUnitIdx >= 0)
		{
			if ((nVehicleUnitIdx >= 0) && (nOtherUnitIdx == -1))
			{
				nOtherUnitIdx = nVehicleUnitIdx;
			}
		}
		else
		{
			if (nVehicleUnitIdx >= 0)
			{
				nUseUnitIdx = nVehicleUnitIdx;
			}
		}
		if (nUseUnitIdx >= 0 && ledUnit.SubUnits[ nUseUnitIdx ].AnyLivingMembers() )
		{
			iAddresseeUnit = nUseUnitIdx;			
			DisplayUnitPawnInfo( iAddresseeUnit );

			if( nOtherUnitIdx >= 0 )
			{
				HideUnitPawnInfo( nOtherUnitIdx );
			}
		}
	}
}

simulated exec notinship function BuzzView()
{
	gbxPawn(Pawn).DoBuzzView();
}

simulated function bool IsUnderPlayerCommand( gbxPawn aPawn )
{
	local Unit ledUnit;
	ledUnit = GetPlayerLedUnit();

	if( ledUnit != None )
	{
		return ledUnit.IsPawnWithinUnit( aPawn );
	}
}

simulated function Unit GetAddresseeUnit()
{
	local Unit ledUnit;

	ledUnit = GetPlayerLedUnit();

	if( ledUnit != None && ledUnit.NumSubUnits > 0 )
	{
		// Bit of a hack to fix Bug #14941.  When a checkpoint is loaded after
		// one fireteam has died, that unit is added but is empty.
		// There seems to be no real good spot to check for that. So I did it here.
		while (!(ledUnit.SubUnits[iAddresseeUnit].AnyLivingMembers()) && iAddresseeUnit < ledUnit.NumSubUnits)
		{
			iAddresseeUnit++;		
		}
		if (iAddresseeUnit >= ledUnit.NumSubUnits)
			iAddresseeUnit = 0;

		// Verify this unit is actually "real".
		if( ledUnit.SubUnits[ iAddresseeUnit ].AnyLivingMembers() )
		{
			return ledUnit.SubUnits[ iAddresseeUnit ];
		}
		else
		{
			return None;
		}
	}

	return None;
}

function gbxAIController GetAddresseeLeaderController()
{
	local Unit addresseeUnit;

	addresseeUnit = GetAddresseeUnit();

	if( addresseeUnit != None && addresseeUnit.Leader != None && addresseeUnit.Leader.Controller != None )
	{
		return gbxAIController( addresseeUnit.Leader.Controller );
	}
	else
	{
		return None;
	}
}

simulated function MaybeAddressLeaderByName( Unit ledUnit )
{
//	local Cue PlayerSayingLeaderName;
	local String strLeader;
	local Name nameLeader;
	local gbxPawn PlayerPawn;
	local int dot;

	if ( bAddressTeamLeaderNextTime && Level.NetMode == NM_Standalone )
	{
		//PlayerSayingLeaderName = ledUnit.Leader.GetCuePlayerSayingMyName();
		strLeader = ledUnit.Leader.VoiceType.GetStringPlayerSayingMyName();

		if ( /*PlayerSayingLeaderName != None ||*/ strLeader != "" )
		{
			//QueueSpeech( PlayerSayingLeaderName );
			PlayerPawn = gbxPawn( ledUnit.GetControllingPlayerController().Pawn );
			dot = InStr( strLeader, "." );
			nameLeader = PlayerPawn.VoiceType.GetGroupFromSoundName( Right( strLeader, Len(strLeader)-dot-1 ) );
			log( "gbxPlayerController::MaybeAddressLeaderByName() - FindNameFromString( " $ strLeader $ ") returned " $ nameLeader, 'RSC' );
			if( nameLeader != '' )
			{
				log( "gbxPlayerController::MaybeAddressLeaderByName() - PlaySpeech( " $ PlayerPawn $ ", " $ ledUnit.Leader $ ", " $ nameLeader $ ")", 'RSC' );
				Level.TheAISpeechManager.PlaySpeech( 
					PlayerPawn, 
					ledUnit.Leader, 
					nameLeader,
					,
					, 
					0.0, 
					, 
					5.0, 
					1.0
				);
			}
		}
	}

	bAddressTeamLeaderNextTime = false;
}

simulated function OrderMove( Vector dest )
{
	local Unit ledUnit;
	local Name nameCommand;
	local gbxPawn PlayerPawn;
	local float delay;
	delay=0.0;

	if ( Level.Pauser == PlayerReplicationInfo ) // Dont change view while paused.
		return;

	ledUnit = GetAddresseeUnit();
	if( ledUnit != None )
	{
		// Play first person move out animation
		if (Pawn.Weapon.CanPlaySignalAnim())
			Pawn.Weapon.PlayAnim('signal_moveout', 1.0, 0.0);
		
		if( bAddressTeamLeaderNextTime && Level.NetMode == NM_Standalone && ( !ledUnit.Leader.IsTank() && !ledUnit.Leader.IsTankCommander() ) )
		{
			delay = 1.0;
		}

		ClearSpeechQueue();
		MaybeAddressLeaderByName( ledUnit );

		if ( ledUnit.HasVehicles() )
		{
			//QueueSpeech( CommandCueMoveTank );
			nameCommand = 'MoveTank';
		}
		else
		{
			//QueueSpeech( CommandCueMove );
			nameCommand = 'MoveGeneric';
		}
		
		// play the command
		PlayerPawn = gbxPawn( ledUnit.GetControllingPlayerController().Pawn );
		log( "gbxPlayerController::OrderMove() - VoiceType=" $ PlayerPawn.VoiceType, 'RSC' );
		log( "gbxPlayerController::OrderMove() - PlaySpeech( " $ ledUnit.GetControllingPlayerController().Pawn $ ", " $ ledUnit.Leader $ ", " $ nameCommand $ ")", 'RSC' );
		Level.TheAISpeechManager.PlaySpeech( 
			ledUnit.GetControllingPlayerController().Pawn, 
			ledUnit.Leader, 
			nameCommand,
			,
			, 
			delay, 
			, 
			5.0, 
			0.0
		);

		ServerOrderMove(dest, iAddresseeUnit);
		ledUnit.ClientClearTargetOrderIcon();
		ledUnit.ClientSetTargetUnit_Hack( None );

		TypeLastOrder = ORDER_Move;
		if ( Role < ROLE_Authority ) // Update order information to server
			ServerSetOrderAndTime( TypeLastOrder );
	}
}

function ServerOrderMove( Vector dest, int addresseeUnit )
{
	local Unit ledUnit;
	local ActorLite navPoint;

//	Log( class $ ".ServerOrderMove( " $ dest $ " )" );

	ledUnit = GetPlayerLedUnit();
	if( ledUnit != None )
	{
		if((addresseeUnit >= 0) && (addresseeUnit < ledUnit.NumSubUnits))
		{
			ledUnit = ledUnit.SubUnits[ addresseeUnit ];
		}
		else
		{
			ledUnit = None;
		}
	}

	if( ledUnit != None )
	{
		// Detach the unit from my unit
		ledUnit.DetachFromSuperUnit();

		// Find nearest navpoint to dest.
		navPoint = GetNearestNavpoint( dest, -1.0, false, true, false, false );

		ledUnit.OrderMove( navPoint );

		// Detach any pre-existing target order icon.
		// TODO
	}
}

simulated function OrderTarget( Unit targetUnit )
{
	local Unit ledUnit;
	//local Cue  cueTarget;
	local Name nameCommand;
	local float delay;
	delay=0.0;
	
	if ( Level.Pauser == PlayerReplicationInfo ) // Dont change view while paused.
		return;

	ledUnit = GetAddresseeUnit();
	ledUnit.SetTargetOrderIcon(None);  //NAC changed this to call new set target order icon function
	// Ensure this unit isn't already targetting the enemy.
	if( ledUnit != None )
	{
		OrderIcon.ShowRing(false);
		OrderIcon.SetAssaulting( false );

	// GBX:PAD: Got rid of this since the current way of toggling the attack vs assault state means that we might
	// constantly rotate through states on this target.
//		if( ledUnit.AssignedTargetUnit != targetUnit )
//		{
			// Play first person action animation
			if (Pawn.Weapon.CanPlaySignalAnim())
				Pawn.Weapon.PlayAnim('signal_action_front', 1.0, 0.0);
			
			if( targetUnit.HasVehicles() )
			{
				//cueTarget = CommandCueTargetTank;
				nameCommand = 'AttackTank';
			}
			else if( targetUnit.HasArtillery() )
			{
				//cueTarget = CommandCueTargetArtillery;
				nameCommand = 'AttackArtillery';
			}
			else if( targetUnit.HasMachineGun() )
			{
				//cueTarget = CommandCueTargetMG;
				nameCommand = 'AttackMG42';
			}
			else if( targetUnit.HasMortar() )
			{
				//cueTarget = CommandCueTargetMortar;
				nameCommand = 'AttackMortar';
			}
			else
			{
				//cueTarget = CommandCueTarget;
				nameCommand = 'AttackGeneric';
			}

			if( bAddressTeamLeaderNextTime && Level.NetMode == NM_Standalone && ( !ledUnit.Leader.IsTank() && !ledUnit.Leader.IsTankCommander() ) )
				delay=1.0;

			ClearSpeechQueue();
			MaybeAddressLeaderByName( ledUnit );
			//QueueSpeech( cueTarget );	

			// play the command
			log( "gbxPlayerController::OrderTarget() - PlaySpeech( " $ ledUnit.GetControllingPlayerController().Pawn $ ", " $ ledUnit.Leader $ ", " $ nameCommand $ ")", 'RSC' );
			Level.TheAISpeechManager.PlaySpeech( 
				ledUnit.GetControllingPlayerController().Pawn, 
				ledUnit.Leader, 
				nameCommand,
				,
				, 
				delay, 
				, 
				5.0, 
				0.0 
			);		

			ServerOrderTarget( targetUnit, iAddresseeUnit);
			ledUnit.ClientClearTargetOrderIcon();
//		}
			if (UnitOrderIcon==None){
				UnitOrderIcon = Spawn( class'InWorldOrderIcon', Pawn );
			}

		//ledUnit.TargetOrderIcon = OrderIcon;
		ledUnit.ClientSetTargetUnit_Hack( targetUnit );
		ledUnit.SetTargetOrderIcon( UnitOrderIcon ); //NAC changed this to call new set target order icon function

		TypeLastOrder = ORDER_Target;
		if ( Role < ROLE_Authority ) // Update order information to server
			ServerSetOrderAndTime( TypeLastOrder );
	}
	else
	{
		// Bogus order. Kill the icon to attach.
		OrderIcon.bDestroyWhenNextHidden = true;
		OrderIcon.Hide();
		OrderIcon = None;
	}
}

function ServerOrderTarget( Unit targetUnit, int addresseeUnit )
{
	local Unit ledUnit;
		
	ledUnit = GetPlayerLedUnit();
	if( ledUnit != None )
	{
		if((addresseeUnit >= 0) && (addresseeUnit < ledUnit.NumSubUnits))
		{
			ledUnit = ledUnit.SubUnits[ addresseeUnit ];
		}
		else
		{
			ledUnit = None;
		}
	}

	if (ledUnit != None)
	{
		ledUnit.OrderTarget( targetUnit );
	}
}

simulated function OrderAssault( Unit targetUnit )
{
	local Unit ledUnit;
	//local Cue AssaultCue;
	local Name nameCommand;
	local float delay;
	delay=0.0;
	
	if ( Level.Pauser == PlayerReplicationInfo ) // Dont change view while paused.
		return;
		
	ledUnit = GetAddresseeUnit();

	if( ledUnit != None )
	{
		OrderIcon.ShowRing(false);
		ledUnit.SetTargetOrderIcon(None);  //NAC changed this to call new set target order icon function
		OrderIcon.SetAssaulting( true );

		// Play first person action animation
		if (Pawn.Weapon.CanPlaySignalAnim())
			Pawn.Weapon.PlayAnim('signal_action_front', 1.0, 0.0);
		
		if( bAddressTeamLeaderNextTime && Level.NetMode == NM_Standalone && ( !ledUnit.Leader.IsTank() && !ledUnit.Leader.IsTankCommander() ) )
			delay=1.0;

		ClearSpeechQueue();
		MaybeAddressLeaderByName( ledUnit );

		if( targetUnit.HasVehicles() )
		{
			//AssaultCue = CommandCueAssaultTank;
			nameCommand = 'AssaultTank';
		}
		else if( targetUnit.HasArtillery() )
		{
			//AssaultCue = CommandCueAssaultArtillery;
			nameCommand = 'AssaultArtillery';
		}
		//else if( targetUnit.HasMachineGun() && ledUnit.HasVehicles()) //NAC:  added check for assualting an MG with a tank in the unit
		//{
		//	//AssaultCue = CommandCueAssaultMGTank;
		//	nameCommand = 'TankAssaultMG';
		//}
		else if( targetUnit.HasMachineGun() )
		{
			//AssaultCue = CommandCueAssaultMG;
			nameCommand = 'AssaultMG42';
		} 
		else if( targetUnit.HasMortar() )
		{
			//AssaultCue = CommandCueAssaultMortar;
			nameCommand = 'AssaultMortar';
		}
		else
		{
			//AssaultCue = CommandCueAssault;
			nameCommand = 'AssaultGeneric';
		}

		//QueueSpeech( AssaultCue );
		// play the command
		log( "gbxPlayerController::OrderAssault() - PlaySpeech( " $ ledUnit.GetControllingPlayerController().Pawn $ ", " $ ledUnit.Leader $ ", " $ nameCommand $ ")", 'RSC' );
		Level.TheAISpeechManager.PlaySpeech( 
			ledUnit.GetControllingPlayerController().Pawn, 
			ledUnit.Leader, 
			nameCommand,
			,
			, 
			delay, 
			, 
			5.0, 
			0.0
		);

		ServerOrderAssault( targetUnit, iAddresseeUnit );
		ledUnit.ClientClearTargetOrderIcon();	
		//ledUnit.TargetOrderIcon = OrderIcon;
		ledUnit.ClientSetTargetUnit_Hack( targetUnit );
		ledUnit.SetTargetOrderIcon( OrderIcon ); //NAC changed this to call new set target order icon function

		TypeLastOrder = ORDER_Assault;
		if ( Role < ROLE_Authority ) // Update order information to server
			ServerSetOrderAndTime( TypeLastOrder );
	}
	else
	{
		// Bogus order.  Kill the icon to attach.
	}
}

function ServerOrderAssault( Unit targetUnit, int addresseeUnit )
{
	local Unit ledUnit;

			
	ledUnit = GetPlayerLedUnit();
	if( ledUnit != None )
	{
		if((addresseeUnit >= 0) && (addresseeUnit < ledUnit.NumSubUnits))
		{
			ledUnit = ledUnit.SubUnits[ addresseeUnit ];
		}
		else
		{
			ledUnit = None;
		}
	}

	if (ledUnit != None)
	{
		ledUnit.OrderAssault( targetUnit );
	}
	else
	{
		// Bogus order.  Kill the icon to attach.
	}
}

/*
function OrderManTurret( TurretWeapon Turret )
{
	local Unit ledUnit;

	ledUnit = GetAddresseeUnit();

	if( ledUnit != None )
	{
		ledUnit.OrderManTurret( Turret );
		//ledUnit.TargetOrderIcon = OrderIcon;
		ledUnit.SetTargetOrderIcon( OrderIcon );
	}
}
*/

simulated function OrderFallIn( optional bool AllSubUnits )
{
	local Unit ledUnit;	
	local int i;
	local float delay;
	delay=0.0;
	
	if ( Level.Pauser == PlayerReplicationInfo ) // Dont change view while paused.
		return;

	if( AllSubUnits )
	{	
		ledUnit = GetPlayerLedUnit();

		if( ledUnit != None ){
			//loop through all of the sub units and set their order icon to none because all are falling in
			for (i=0;i<ledUnit.NumSubUnits;i++){
				ledUnit.SubUnits[ i ].SetTargetOrderIcon(None);
			}				
		}
		ServerOrderFallIn(0,AllSubUnits);
	}
	else
	{
		ledUnit = GetAddresseeUnit();
		// Make sure we have a Unit to give orders to	
		if(ledUnit != None)
		{						
			// If the pawn has a weapon, play first person action animation
			if( Pawn.Weapon != None && Pawn.Weapon.CanPlaySignalAnim())
				Pawn.Weapon.PlayAnim('signal_rally', 1.0, 0.0);

			if( bAddressTeamLeaderNextTime && Level.NetMode == NM_Standalone && ( !ledUnit.Leader.IsTank() && !ledUnit.Leader.IsTankCommander() ) )
				delay=1.0;

			ClearSpeechQueue();	
			MaybeAddressLeaderByName( ledUnit );
			//QueueSpeech( CommandCueFallIn );
		
			// play the command
			log( "gbxPlayerController::OrderFallIn() - PlaySpeech( " $ ledUnit.GetControllingPlayerController().Pawn $ ", " $ ledUnit.Leader $ ", FallIn )", 'RSC' );
			Level.TheAISpeechManager.PlaySpeech( 
				ledUnit.GetControllingPlayerController().Pawn, 
				ledUnit.Leader, 
				'FallIn',
				,
				, 
				delay, 
				, 
				5.0, 
				0.0
			);

			ledUnit.SetTargetOrderIcon(None); //NAC:set his target icon to none
		}
		
		ServerOrderFallIn(iAddresseeUnit, AllSubUnits);		// -BB If the LedUnit is None, should we send this to the server?
		ledUnit.ClientSetTargetUnit_Hack( None );
		TypeLastOrder = ORDER_FallIn;
		if ( Role < ROLE_Authority ) // Update order information to server
			ServerSetOrderAndTime( TypeLastOrder );
	}
}

simulated function OrderFallOut( optional bool AllSubUnits )
{
	local Unit ledUnit;
	local Name nameCommand;
	local float delay;
	delay=0;

	if ( Level.Pauser == PlayerReplicationInfo ) // Do not allow fall out while paused.
		return;

	if( AllSubUnits )
	{
		ServerOrderFallOut(0,AllSubUnits);
	}
	else
	{
		ledUnit = GetAddresseeUnit();
		// Make sure we have a Unit to give orders to	
		if( ledUnit != None )
		{		
			// If the pawn has a weapon, play first person action animation
			if (Pawn.Weapon != None && Pawn.Weapon.CanPlaySignalAnim())
				Pawn.Weapon.PlayAnim('signal_rally', 1.0, 0.0);

			if( bAddressTeamLeaderNextTime && Level.NetMode == NM_Standalone && ( !ledUnit.Leader.IsTank() && !ledUnit.Leader.IsTankCommander() ) )
				delay=1.0;

			ClearSpeechQueue();
			MaybeAddressLeaderByName( ledUnit );

			// play the command
			log( "gbxPlayerController::OrderFallOut() - PlaySpeech( " $ ledUnit.GetControllingPlayerController().Pawn $ ", " $ ledUnit.Leader $ ", " $ nameCommand $ ")", 'RSC' );
			if( ledUnit.HasVehicles() && Level.NetMode == NM_Standalone )
			{
				Level.TheAISpeechManager.PlaySpeech( 
					ledUnit.GetControllingPlayerController().Pawn, 
					ledUnit.Leader, 
					'TankFallOut',
					,
					, 
					delay, 
					, 
					5.0, 
					0.0
				);	
			}
			else
			{
				Level.TheAISpeechManager.PlaySpeech( 
					ledUnit.GetControllingPlayerController().Pawn, 
					ledUnit.Leader, 
					'FallOut',
					,
					, 
					delay, 
					, 
					5.0, 
					0.0
				);	
			}
		}

		ServerOrderFallOut(iAddresseeUnit, AllSubUnits);
		TypeLastOrder = ORDER_FallOut;
		if ( Role < ROLE_Authority ) // Update order information to server
			ServerSetOrderAndTime( TypeLastOrder );
	}
}

function ServerOrderFallIn( int addresseeUnit, optional bool AllSubUnits )
{
	local Unit ledUnit;

	if( AllSubUnits )
	{
		ledUnit = GetPlayerLedUnit();
		ledUnit.OrderAllFallIn();
	}
	else
	{
		ledUnit = GetPlayerLedUnit();
		if( ledUnit != None )
		{
			if((addresseeUnit >= 0) && (addresseeUnit < ledUnit.NumSubUnits) && ledUnit.SubUnits[ addresseeUnit ].AnyLivingMembers() )
			{
				ledUnit = ledUnit.SubUnits[ addresseeUnit ];
			}
			else
			{
				ledUnit = None;
			}
		}

		if (ledUnit != None)
		{
			ledUnit.OrderFallIn();
		}
	}
}

function ServerOrderFallOut( int addresseeUnit, optional bool AllSubUnits )
{
	local Unit	ledUnit;
	local int	i;
		
	if( AllSubUnits )
	{
		ledUnit = GetPlayerLedUnit();
		for( i = 0; i < ledUnit.NumSubUnits; i++ )
		{
			ledUnit.SubUnits[ i ].DetachFromSuperUnit();
		}
	}
	else
	{
		ledUnit = GetPlayerLedUnit();
		if( ledUnit != None )
		{
			if((addresseeUnit >= 0) && (addresseeUnit < ledUnit.NumSubUnits) && ledUnit.SubUnits[ addresseeUnit ].AnyLivingMembers())
			{
				ledUnit = ledUnit.SubUnits[ addresseeUnit ];
			}
			else
			{
				ledUnit = None;
			}
		}

		if (ledUnit != None)
		{
			ledUnit.DetachFromSuperUnit();
		}
	}
}


function ServerSetOrderAndTime(EOrderType order)
{
	TypeLastOrder = order;
	TimeLastOrder = Level.TimeSeconds;
}


function Restart()
{
	local name LastStartSpotEvent;

	Super.Restart();
	Level.Game.SetGameSpeed(1.0);
	aDeadPawn = None;

	if (Pawn.LastStartSpot != None)
		LastStartSpotEvent = Pawn.LastStartSpot.Event;

	if (SpawnController == None)
	{
		ForEach DynamicActors( class'gbxBaseFireTeamSpawnController', SpawnController, LastStartSpotEvent )
		{
			break;
		}
	}

	if (CombatDesaturationAmount > 0)
	{
		CombatDesaturationAmount = 1;
		flLastCombatDesatTime = Level.TimeSeconds + COMBAT_DESAT_TIME_SLOT + 0.1;
	}
}

function CalcBehindView(out vector CameraLocation, out rotator CameraRotation, float Dist)
{
	local gbxPawn gbxP;

	gbxP = gbxPawn( Pawn );

	if ( (gbxP != None) && (gbxP.Turret != None && ( gbxP.bHasStartedMountAnim || gbxP.bIsManningTurret )) )
	{
		//gbxP.Turret.CalcBehindView( CameraLocation, CameraRotation, Dist );
	}
	else
		Super.CalcBehindView( CameraLocation, CameraRotation, Dist );
}

native function bool CanSeeOrSuppress( Pawn Other, out Vector SeeLocation, out int bIsHeadShot, out Vector SuppressLocation, out Vector FailLoc, optional int Posture );
native function bool CanSeeOrSuppressFromPoint( Pawn Other, Vector FromLocation, out Vector SeeLocation, out int bIsHeadShot, out Vector SuppressLocation, out Vector FailLoc, optional int Posture );
native function float GetTargetExposureToMeNative( Pawn Target );

// unpossessed a pawn (because pawn was killed)
function PawnDied(Pawn P)
{
	local gbxPawn deadGbxPawn;
	
	// Remove any use messages from the HUD
	P.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -1);  

    ClientPawnDied();

	Super.PawnDied(P);

	//SDJ 05/17/2004: Remove the pawn from their unit when they die.
	if (gbxPawn(P) != None)
	{
		deadGbxPawn = gbxPawn(P);
		if (deadGbxPawn.MyUnit != None)
		{
			deadGbxPawn.MyUnit.RemoveMember(deadGbxPawn);
		}
	}

	if (Level.Game.IsA('WargameSinglePlayer') && gbxPawn(P) != None)
	{
		bBehindView = false;
		log(self$".PawnDied( "$P$" )", 'Pawn');
		P.bSpecialCalcView = true;
		gbxPawn(P).bInBodyDeathCam = true;
		aDeadPawn = gbxPawn(P);

		EnableSoundCategory( ESoundCategory.SC_AMBIENT,	false, 6.0 );	
		EnableSoundCategory( ESoundCategory.SC_CINEMATIC, false, 6.0 );
		EnableSoundCategory( ESoundCategory.SC_SOUNDFX,	false, 6.0 );
	}
	else if ( Level.Game.IsA('WargameMultiplayer') )
	{
		// PSV: 5/17/2004 No longer go to Dead state, go to field promoting 
		//Log("PlayerController::PawnDied() GotoState FieldPromoting", 'PSV');
		if (GameReplicationInfo.GameType == GT_Skirmish)
		{
			GotoState('SkirmishDeathView');
		}
		else
		{
			GotoState('FieldPromoting');
		}
	}
}

simulated function ClientNotifyPawnDied( gbxPawn deadPawn )
{
	NotifyPawnDied( deadPawn );
}

simulated function NotifyPawnDied( gbxPawn deadPawn )
{
	// Called when any pawn in the game gets killed.

	if( (deadPawn == Pawn) || (deadPawn == None) )
	{
		return;
	}

	// Show inspector for friendly pawns who die.
	if( NotificationMinRadiusDeath >= 0 && NotificationMinRadiusDeath <= VSize( deadPawn.Location - Pawn.Location ) &&
		!IsInOracleCamMode() && IsUnderPlayerCommand( deadPawn ))
	{
		gbxHUD(MyHUD).DisplayPawnDeathInspector( deadPawn );
	}
}

simulated function ClientNotifyPawnTakingDamage( gbxPawn hurtPawn )
{
	// Called when any pawn in the game gets hurt and hasn't notified in a while.

	if ( (hurtPawn == Pawn) || (hurtPawn == None) )
	{
		return;
	}

	// Show inspector for friendly pawns who die.
	if( NotificationMinRadiusDamage >= 0 && NotificationMinRadiusDamage <= VSize( hurtPawn.Location - Pawn.Location ) &&
		!IsInOracleCamMode() && IsUnderPlayerCommand( hurtPawn ))
	{
		gbxHUD(MyHUD).DisplayPawnDamagedInspector( hurtPawn );
	}
}

function ClientPawnDied()
{
	local int playerindex;

	if( OrderIcon != None && OrderIcon.IsShown() )
	{
		CancelOrderIcon();
	}

	// PSV: 5/26/2004 If we're in tactical view, pull us out.
	// The flag below is only set in MP.
	if ( bInOracleCameraMP )
	{
		// Not no mo' you aint sucka!
		ClientDeactivateOracleImmediately();

		playerindex = Player.SplitIndex;
	    Level.CameraEffectManager[playerindex].RestoreDefaultEffect();
	}
}

simulated event PlayerCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation )
{
	// Tatical cam mode.
	if ( IsInOracleCamMode() )
	{
		if( OracleCam.SpecialCalcView( ViewActor, CameraLocation, CameraRotation ))
		{
			return;
		}
	}

	// AI Debugging Mode.
	if ( IsInAIDebugMode() )
	{
		if ( AIDebugCam.SpecialCalcView( ViewActor, CameraLocation, CameraRotation ))
		{
			return;
		}
	}

	if( aDeadPawn != None && aDeadPawn.bSpecialCalcView )
	{
		aDeadPawn.SpecialCalcView( ViewActor, CameraLocation, CameraRotation );
		return;
	}

	Super.PlayerCalcView( ViewActor, CameraLocation, CameraRotation );
}

state GameEnded
{
	function BeginState()
	{
		Super.BeginState();

		gbxHUD(MyHUD).bForceDrawLocalMessages = true;

		// Only local players should get OracleCamera activated: Bug 12226
		if (Viewport(Player) != None)
		{
			ActivateSimplifiedOracle();
		}
	}

	function EndState()
	{
		Super.EndState();

		gbxHUD(MyHUD).bForceDrawLocalMessages = false;
	}
}

// This state override is solely for the purpose of providing an overridden PlayerMove,
// which is solely for the purpose of preventing player movement while mounting turret weapons.
state PlayerWalking
{
	function PlayerMove( float DeltaTime )
	{
		local vector NewAccel;
		local eDoubleClickDir DoubleClickMove;
		local rotator OldRotation, ViewRotation;
		local bool	bSaveJump;

		if ( Pawn == None ||
			( Pawn != None && !( Pawn.bIsManningTurret || gbxPawn(Pawn).bHasStartedMountAnim ) ) )
			Super.PlayerMove( DeltaTime );
		else
		{
			// Update rotation only.

			ViewRotation = Rotation;

			SetRotation(ViewRotation);
			OldRotation = Rotation;
			UpdateRotation(DeltaTime, 1);
			bDoubleJump = false;

			if ( bPressedJump && Pawn.CannotJumpNow() )
			{
				bSaveJump = true;
				bPressedJump = false;
			}
			else
				bSaveJump = false;

			if ( Role < ROLE_Authority ) // then save this move and replicate it
				ReplicateMove(DeltaTime, NewAccel, DoubleClickMove, OldRotation - Rotation);
			else
				ProcessMove(DeltaTime, NewAccel, DoubleClickMove, OldRotation - Rotation);
			bPressedJump = bSaveJump;
		}
	}
}

// Hook for zoom in/out function in WargamePlayerController
exec function ChangeView( int nFirstPerson );

// Hook for LimtPlayerInput in WargamePlayerController
simulated function LimitPlayerInput( bool bLimited );

// Hook for heavy trauma effect in WargamePlayerController
exec function DoHeavyTrauma();

simulated function EnableHeavyTrauma( bool bEnabled );	// Implement in WargamePlayerController

exec simulated function EnableHighDynamicRange( optional bool setDefault )
{
    local int playerindex;

	playerindex = 0;
	if (Player != None)
	    playerindex = Player.SplitIndex;
    
	Level.CameraEffectManager[playerindex].SetCameraEffect(CAM_HighDynamicRange, setDefault);
}

exec simulated function EnableBlur( optional bool setDefault )
{
    local int playerindex;

	playerindex = 0;
	if (Player != None)
	    playerindex = Player.SplitIndex;

	Level.CameraEffectManager[playerindex].SetCameraEffect(CAM_Blur, setDefault);
}

exec simulated function EnableCamRenderTarget( optional bool setDefault )
{
    local int playerindex;

	playerindex = 0;
	if (Player != None)
	    playerindex = Player.SplitIndex;
    
	Level.CameraEffectManager[playerindex].SetCameraEffect(CAM_Default , setDefault);
}

/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// TACTICAL VIEW ////////////////////////////////////////////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

simulated exec function ActivateOracle()
{
	local int m;

	if (Level.TimeSeconds < 1.0f)
	{
		return;
	}
	
	if ((gbxHUD(MyHUD) != None) && (gbxHUD(MyHUD).m_nHelpOverlay > 0))
	{
		return;
	}
	
	// Dont enter oracle cam when game is paused
	if(Level.Pauser != None)
	{
		return;
	}
	
	// This is pretty bad, but no real good way around this.
	// We do not want to enter SA view while there is a cam motion blur active.
	if (Level.CameraEffectManager[Player.SplitIndex].CamMotionBlurEffect == Level.CameraEffectManager[Player.SplitIndex].CurrentCameraEffect
	&& Level.CameraEffectManager[Player.SplitIndex].CamMotionBlurEffect.bFade)
	{
		return;
	}
	
	
	// Create the oracle camera if it doesn't exist yet
	if( OracleCam == None )
	{
		if( Level.IsXbox() )
		{
			OracleCam = new( Self ) class'OracleCameraXbox';
		}
		else
		{
			OracleCam = new( Self ) class'OracleCamera';
		}
	}

	// Bug 1853: Don't let the player close OracleCam when the game is ending
	if ( OracleCam.IsActive() && OracleCam.IsSimplified())
	{
		return;
	}

	if( OracleCam != None )
	{
		OracleCam.SetOwnerPlayerController( self );
	}
	else
	{
		log("ERROR: "$self$" unable to initialize Oracle Camera.");
		return;
	}

//DLEVY 1/15/05 stop weapon firing when Activate OracleCam
	for ( m = 0; m < Pawn.Weapon.NUM_FIRE_MODES; m++)
    {
        if (Pawn.Weapon.FireModeClass[m] != None)
        {
			if (Pawn.Weapon.FireMode[m].bIsFiring)
                Pawn.Weapon.StopFire(m);
        }
    }
//end DLEVY

	if (Pawn.Weapon != None)
	{
		// notify the Weapon that OracleCam (SA View) is being activated/deactivated)...
		Pawn.Weapon.ActivateOracle();
	}

	OracleCam.ToggleActive();
}

simulated function ActivateSimplifiedOracle()
{
	if ((gbxHUD(MyHUD) != None) && (gbxHUD(MyHUD).m_nHelpOverlay > 0))
	{
		return;
	}
	
	// Create the oracle camera if it doesn't exist yet
	if( OracleCam == None )
	{
		if( Level.IsXbox() )
		{
			OracleCam = new( Self ) class'OracleCameraXbox';
		}
		else
		{
			OracleCam = new( Self ) class'OracleCamera';
		}
	}

	if( OracleCam != None )
	{
		OracleCam.SetOwnerPlayerController( self );
	}
	else
	{
		return;
	}

	if ( OracleCam.IsActive() )
	{
		OracleCam.Reactivate(true);
	}
	else
	{
		OracleCam.ToggleActive(true);
	}
}

function DeactivateOracleImmediately()
{
	OracleCam.DeactivateImmediately();
}

simulated function ClientDeactivateOracleImmediately()
{
	OracleCam.DeactivateImmediately();
}

simulated function bool IsInOracleCamMode()
{
	return OracleCam != None && OracleCam.IsActive();
}

simulated exec function OracleCamUnitSelect()
{
	if( IsInOracleCamMode() && !OracleCam.IsSimplified() )
	{
		OracleCam.UnitSelect();
	}
}

simulated exec function OracleCamTargetObjective()
{
	if( IsInOracleCamMode() && !OracleCam.IsSimplified() )
	{
		OracleCam.SelectObjective();
	}
}

simulated exec function OracleCamTargetSelf()
{
	if( IsInOracleCamMode() && !OracleCam.IsSimplified() )
	{
		OracleCam.SelectSelf();
	}
}

simulated exec function NextOracleCamTarget()
{
	if( IsInOracleCamMode() && !OracleCam.IsSimplified() )
	{
		OracleCam.CycleNextTarget();
	}
}

simulated exec function PrevOracleCamTarget()
{
	if( IsInOracleCamMode() && !OracleCam.IsSimplified() )
	{
		OracleCam.CyclePrevTarget();
	}
}

simulated exec function ToggleOracleZoom()
{
	if( IsInOracleCamMode() && !OracleCam.IsSimplified() )
	{
		OracleCam.ToggleZoom();
	}
}

simulated exec function ResetOracleCamOffset()
{
	if( IsInOracleCamMode() && !OracleCam.IsSimplified() )
	{
		OracleCam.ResetZenithOffset();
		OracleCam.CycleTargetStartTime = Level.UniversalTimeSeconds;
	}
}

simulated function bool IsInAIDebugMode()
{
	return ( Level.bUseAIDebugCam && AIDebugCam != None && AIDebugCam.IsActive() );
}

simulated function bool DoAssaultIfFire()
{
	if (!bAssaultOrderEnabled)
		return false;

	return AssaultInterface == ASSAULT_FireChord && OrderIcon != None && ( OrderIcon.TargetIcon != None || OrderIcon.TargetPawn != None );
}

simulated function bool AllowFire()
{
	// Don't allow fire if about to assault-on-fire,
	// or if we just assaulted.
	return !DoAssaultIfFire() &&
		( Level.TimeSeconds - TimeLastOrder > 0.5 || TypeLastOrder != ORDER_Assault );
}

exec function Fire( optional float F )
{
	if (gbxVehicle(Pawn) != None)  // player pressing Fire while in vehicle?
	{
		gbxVehicle(Pawn).Fire();
		return;
	}
	else if( DoAssaultIfFire() )
	{
		TeamOrder( true );	// Force an assault.
	}
	else
	{
		CancelOrderIcon();

		//DLEVY 1/15/05 dont allow weapons to fire when in player in Oracle cam mode. Previously weapons 
		//were prevented from firing in oraclecam mode because they were not being ticked when game was paused
		//this did not stop the MGs however.
		if (!IsInOracleCamMode())
		{
			Super.Fire( F );
		}
		
	}
}

// The player wants to alternate-fire.
exec function AltFire( optional float F )
{
	if (gbxVehicle(Pawn) != None)  // player pressing Fire while in vehicle?
	{
		gbxVehicle(Pawn).AltFire();
		return;
	}

	Super.AltFire( F );
}

simulated function BeginCamDesaturation( optional byte DesaturationAmount )
{
    local int playerindex;

	playerindex = 0;
	if (Player != None)
	    playerindex = Player.SplitIndex;

    Level.CameraEffectManager[playerindex].SetCameraEffect(CAM_Desaturation);
    
    // Initialize the saturation
    Level.CameraEffectManager[playerindex].CamDesaturationEffect.GlobalColor.A = 0;
    Level.CameraEffectManager[playerindex].CamDesaturationEffect.MaxDesaturation = DesaturationAmount;
    
    // Start the transition
    Level.CameraEffectManager[playerindex].CamDesaturationEffect.bDesaturate = true;
    Level.CameraEffectManager[playerindex].CamDesaturationEffect.bDesaturateUpdate = true;
    Level.CameraEffectManager[playerindex].CamDesaturationEffect.SaturationStartTime = Level.UniversalTimeSeconds;
}

simulated function UpdateCamDesaturation( byte DesaturationAmount )
{
    local int playerindex;

	playerindex = 0;
	if (Player != None)
	    playerindex = Player.SplitIndex;

    Level.CameraEffectManager[playerindex].CamDesaturationEffect.MaxDesaturation = DesaturationAmount;
    
    // Start the transition
    Level.CameraEffectManager[playerindex].CamDesaturationEffect.SaturationStartTime = Level.UniversalTimeSeconds;
}

simulated function EndCamDesaturation()
{
    local int playerindex;

	playerindex = 0;
	if (Player != None)
	    playerindex = Player.SplitIndex;

    Level.CameraEffectManager[playerindex].CamDesaturationEffect.bDesaturate = false;
    Level.CameraEffectManager[playerindex].CamDesaturationEffect.bDesaturateUpdate = false;
    Level.CameraEffectManager[playerindex].CamDesaturationEffect.SaturationStartTime = Level.UniversalTimeSeconds;
}

simulated function BeginCamSituationalAwareness()
{
    local int playerindex;

	playerindex = 0;
	if (Player != None)
	    playerindex = Player.SplitIndex;
    
	if (Level.CameraEffectManager[playerindex].CurrentCameraMode == CAM_OldMovie)  //NAC: If we are in old movie mode, we dont need to do all the saturation effects.
		Level.CameraEffectManager[playerindex].SetCameraEffect(CAM_SituationalAwareness);
	else
	{
                Level.CameraEffectManager[playerindex].SetCameraEffect(CAM_SituationalAwareness);
	        Level.CameraEffectManager[playerindex].CamSituationalAwarenessEffect.GlobalColor.A = 0;
                // Start the transition
                Level.CameraEffectManager[playerindex].CamSituationalAwarenessEffect.bDesaturate = true;
                Level.CameraEffectManager[playerindex].CamSituationalAwarenessEffect.SaturationStartTime = Level.UniversalTimeSeconds;
        }
}

simulated function EndCamSituationalAwareness()
{
    local int playerindex;

	playerindex = 0;
	if (Player != None)
	    playerindex = Player.SplitIndex;

    Level.CameraEffectManager[playerindex].CamSituationalAwarenessEffect.bDesaturate = false;
    Level.CameraEffectManager[playerindex].CamSituationalAwarenessEffect.SaturationStartTime = Level.UniversalTimeSeconds;
}

simulated function OracleCamDeactivated()
{	
	bBehindView = Pawn != None && Pawn.bIsManningTurret;
}

/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// AI DEBUGGING  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

exec notinship function EnableAIDebugCam()
{
	bEnableAIDebugCam = true;
}

exec notinship function DisableAIDebugCam()
{
	bEnableAIDebugCam = false;
}

simulated exec notinship function ActivateAIDebugCam()
{
	local class<IAIDebugCamera> AIDebugCameraClass;
	if ( !Level.bUseAIDebugCam || !bEnableAIDebugCam )
		return;

	if ( AIDebugCam == None )
	{
		AIDebugCameraClass = class<IAIDebugCamera>( DynamicLoadObject( AIDebugCamClassName, class'Class' ) );
		AIDebugCam = new( None ) AIDebugCameraClass;
		AIDebugCam.LoadResources();
		AIDebugCam.SetOwnerPlayerController( Self );
	}

	AIDebugCam.ToggleActive();
}

simulated exec notinship function AIDebugCamToggleMode()
{
	if ( IsInAIDebugMode() )
		AIDebugCam.ToggleMode();
}

simulated exec notinship function AIDebugCamToggleTeam() 
{
	if ( IsInAIDebugMode() )
		AIDebugCam.ToggleTeam();
}

simulated exec notinship function AIDebugCamToggleUnit()
{
	if ( IsInAIDebugMode() )
		AIDebugCam.ToggleUnit();
}

simulated exec notinship function AIDebugCamTogglePawn() 
{
	if ( IsInAIDebugMode() )
		AIDebugCam.TogglePawn();
}

simulated exec notinship function AIDebugCamToggleEnemy()
{
	if ( IsInAIDebugMode() )
		AIDebugCam.ToggleEnemy();
}

simulated exec notinship function AIDebugCamTogglePause()
{
	if ( IsInAIDebugMode() )
	{
		AIDebugCam.TogglePause();
	}
}

simulated exec notinship function AIDebugCamClose()
{
	if ( IsInAIDebugMode() )
		AIDebugCam.ToggleActive();
}

simulated exec notinship function PrevAIDebugCamTarget()
{
	if ( IsInAIDebugMode() )
		AIDebugCam.PrevNodeOrEnemy();
}

simulated exec notinship function NextAIDebugCamTarget()
{
	if ( IsInAIDebugMode() )
		AIDebugCam.NextNodeOrEnemy();
}

simulated exec notinship function AIDebugCamToggleZoom()
{
	if ( IsInAIDebugMode() )
		AIDebugCam.ToggleZoom();
}

simulated function Tick( float DeltaTime )
{
	Super.Tick( DeltaTime );
}


////////////////////////

// PSV: 5/17/2004 New field promotion state
//		Mix between Dead and Spectating state
state FieldPromoting
{
ignores SeePlayer, HearNoise, KilledBy, SwitchWeapon, NextWeapon, PrevWeapon, OracleCamTargetObjective, OracleCamTargetSelf, Fire;

	function PlayerTick( float DeltaTime )
	{
		Global.PlayerTick( DeltaTime );
	}

	function ThrowWeapon()
	{
	}

	function bool IsDead()
	{
		return true;
	}

	function bool IsSpectating()
	{
		return false;
	}

	function bool IsFieldPromoting()
	{
		return true;
	}

	function bool IsViewingDeadBody()
	{
		if (FieldPromotionState == None)
		{
			return true;
		}
		
		return FieldPromotionState.IsViewingDeadBody();
	}

	function ServerReStartPlayer()
	{
		// From Controller.uc
		if ( Level.NetMode == NM_Client )
			return;
		Log("PlayerController::State FieldPromoting RestartPlayer()", 'PSV');
		Level.Game.RestartPlayer(self);
	}

    exec function FieldPromoteSelect( optional float F )
	{
		if (!bFrozen && (FieldPromotionState != None))
		{
			FieldPromotionState.FieldPromoteSelect( F );
		}
	}

	exec function FieldPromoteChoose( optional float F )
	{
		// Skirmish mode doesn't support field promotoion
		if ( GameReplicationInfo != None && GameReplicationInfo.GameType == GT_SKIRMISH )
			return;

 		if (!bFrozen && (FieldPromotionState != None))
		{
			FieldPromotionState.FieldPromoteChoose( F );
		}
	}

    function ServerMove
	(
		float TimeStamp,
		vector Accel,
		vector ClientLoc,
		bool NewbRun,
		bool NewbDuck,
		bool NewbJumpStatus,
        bool NewbDoubleJump,
		eDoubleClickDir DoubleClickMove,
		byte ClientRoll,
		int View,
		optional byte OldTimeDelta,
		optional int OldAccel
	)
	{
		Global.ServerMove(
					TimeStamp,
					Accel,
					ClientLoc,
					false,
					false,
					false,
                    false,
					DoubleClickMove,
					ClientRoll,
					View);
	}

    function PlayerMove(float DeltaTime)
	{
		if ( !bFrozen )
		{
			if ( bPressedJump )
			{
				Fire(0);
				bPressedJump = false;
			}
		}
        else if ( (TimerRate <= 0.0) || (TimerRate > 1.0) )
			bFrozen = false;

		ViewShake(DeltaTime);
		ViewFlash(DeltaTime);
	}

    function FindGoodView()
	{
		local vector cameraLoc;
		local rotator cameraRot, ViewRotation;
		local int tries, besttry;
		local float bestdist, newdist;
		local int startYaw;
		local actor ViewActor;

		////log("Find good death scene view");
		ViewRotation = Rotation;
		ViewRotation.Pitch = 56000;
		tries = 0;
		besttry = 0;
		bestdist = 0.0;
		startYaw = ViewRotation.Yaw;

		for (tries=0; tries<16; tries++)
		{
			cameraLoc = ViewTarget.Location;
			SetRotation(ViewRotation);
			PlayerCalcView(ViewActor, cameraLoc, cameraRot);
			newdist = VSize(cameraLoc - ViewTarget.Location);
			if (newdist > bestdist)
			{
				bestdist = newdist;
				besttry = tries;
			}
			ViewRotation.Yaw += 4096;
		}

		ViewRotation.Yaw = startYaw + besttry * 4096;
		SetRotation(ViewRotation);
	}

    function Timer()
    {
        if (!bFrozen)
            return;

        bFrozen = false;
        bPressedJump = false;
    }

    function BeginState()
    {
		log("FieldPromotion BeginState()", 'MP');
		
		if ( FieldPromotionState == None )
		{
			FieldPromotionState = new( Self ) class'FieldPromotionFlow';
		}
		FieldPromotionState.Initialize(self);
		
		// From Dead
		if ( (Pawn != None) && (Pawn.Controller == self) )
			Pawn.Controller = None;
		EndZoom();
		FOVAngle = 63.0;  // DesiredFOV
		Pawn = None;
		Enemy = None;
		bBehindView = true;
		bFrozen = true;
		bJumpStatus = false;
		bPressedJump = false;
        bBlockCloseCamera = true;
		bValidBehindCamera = false;
		FindGoodView();
        SetTimer(1.0, false);
		CleanOutSavedMoves();

		// From Spectating
		bCollideWorld = true;

		// New code
		ServerSetFieldPromoteAutochoose(true);
		bFieldPromoteAutochoose = true;
    }

    function EndState()
    {
		log("FieldPromotion EndState(): Pawn = " $ Pawn $ ", ViewTarget = " $ ViewTarget, 'MP');
		
		// From Dead
		bBlockCloseCamera = false;
		CleanOutSavedMoves();
		Velocity = vect(0,0,0);
		Acceleration = vect(0,0,0);
        if ( !PlayerReplicationInfo.bOutOfLives )
			bBehindView = false;
		bPressedJump = false;
		myHUD.bShowScores = false;

		// From Spectating
		PlayerReplicationInfo.bIsSpectator = false;
		bCollideWorld = false;
    }

Begin:
    Sleep(1.0);
}

function ServerSpectate()
{
	if( Level.Game.MaxPlayers <= 1 )
		return;

	GotoState('Spectating');
	
	ClientGotoState('Spectating', 'Begin');
    bBehindView = true;
    ServerViewNextPlayer();
}

////////////////////////

// PAD: 5/17/2004 New skirmish death view state
//		Mix between Dead and Spectating state
state SkirmishDeathView
{
ignores SeePlayer, HearNoise, KilledBy, SwitchWeapon, NextWeapon, PrevWeapon, OracleCamTargetObjective, OracleCamTargetSelf, Fire;

	function PlayerTick( float DeltaTime )
	{
		Global.PlayerTick( DeltaTime );
	}

	function ThrowWeapon()
	{
	}

	function bool IsDead()
	{
		return true;
	}

	function bool IsSpectating()
	{
		return false;
	}

	function bool IsFieldPromoting()
	{
		return false;
	}

	function bool IsViewingDeadBody()
	{
		return true;
	}

	function ServerReStartPlayer()
	{
		// From Controller.uc
		if ( Level.NetMode == NM_Client )
			return;
		Log("PlayerController::State FieldPromoting RestartPlayer()", 'PSV');
		Level.Game.RestartPlayer(self);
	}

    exec function FieldPromoteSelect( optional float F )
	{
		if ( bFrozen )
		{
			if ( (TimerRate <= 0.0) || (TimerRate > 1.0) )
				bFrozen = false;
			return;
		}
		ServerSpectate();
	}

	exec function FieldPromoteChoose( optional float F )
	{
	}

    function ServerMove
	(
		float TimeStamp,
		vector Accel,
		vector ClientLoc,
		bool NewbRun,
		bool NewbDuck,
		bool NewbJumpStatus,
        bool NewbDoubleJump,
		eDoubleClickDir DoubleClickMove,
		byte ClientRoll,
		int View,
		optional byte OldTimeDelta,
		optional int OldAccel
	)
	{
		Global.ServerMove(
					TimeStamp,
					Accel,
					ClientLoc,
					false,
					false,
					false,
                    false,
					DoubleClickMove,
					ClientRoll,
					View);
	}

    function PlayerMove(float DeltaTime)
	{
		local vector X,Y,Z;
		local rotator ViewRotation;

		if ( !bFrozen )
		{
			if ( bPressedJump )
			{
				Fire(0);
				bPressedJump = false;
			}
			GetAxes(Rotation,X,Y,Z);
			// Update view rotation.
			ViewRotation = Rotation;
			ViewRotation.Yaw += 2.0 * DeltaTime * aTurn;
			ViewRotation.Pitch += 2.0 * DeltaTime * aLookUp;
			ViewRotation.Pitch = ViewRotation.Pitch & 65535;

            if((ViewRotation.Pitch > 18000) && (ViewRotation.Pitch < 49152)) 	 
            { 	                         
                If (aLookUp > 0) 	 
					ViewRotation.Pitch = 18000; 	 
                else 	 
					ViewRotation.Pitch = 49152; 	 
            }


			SetRotation(ViewRotation);
			if ( Role < ROLE_Authority ) // then save this move and replicate it
				ReplicateMove(DeltaTime, vect(0,0,0), DCLICK_None, rot(0,0,0));
		}
        else if ( (TimerRate <= 0.0) || (TimerRate > 1.0) )
			bFrozen = false;

		ViewShake(DeltaTime);
		ViewFlash(DeltaTime);
	}

    function FindGoodView()
	{
		local vector cameraLoc;
		local rotator cameraRot, ViewRotation;
		local int tries, besttry;
		local float bestdist, newdist;
		local int startYaw;
		local actor ViewActor;

		////log("Find good death scene view");
		ViewRotation = Rotation;
		ViewRotation.Pitch = 56000;
		tries = 0;
		besttry = 0;
		bestdist = 0.0;
		startYaw = ViewRotation.Yaw;

		for (tries=0; tries<16; tries++)
		{
			cameraLoc = ViewTarget.Location;
			SetRotation(ViewRotation);
			PlayerCalcView(ViewActor, cameraLoc, cameraRot);
			newdist = VSize(cameraLoc - ViewTarget.Location);
			if (newdist > bestdist)
			{
				bestdist = newdist;
				besttry = tries;
			}
			ViewRotation.Yaw += 4096;
		}

		ViewRotation.Yaw = startYaw + besttry * 4096;
		SetRotation(ViewRotation);
	}

    function Timer()
    {
        if (!bFrozen)
            return;

        bFrozen = false;
        bPressedJump = false;
    }

    function BeginState()
    {
		log("SkirmishDeathView BeginState()", 'MP');
		
		// From Dead
		if ( (Pawn != None) && (Pawn.Controller == self) )
			Pawn.Controller = None;
		EndZoom();
		FOVAngle = 63.0;  // DesiredFOV
		Pawn = None;
		Enemy = None;
		bBehindView = true;
		bFrozen = true;
		bJumpStatus = false;
		bPressedJump = false;
        bBlockCloseCamera = true;
		bValidBehindCamera = false;
		FindGoodView();
        SetTimer(1.0, false);
		CleanOutSavedMoves();

		// From Spectating
		bCollideWorld = true;
    }

    function EndState()
    {
		log("SkirmishDeathView EndState(): Pawn = " $ Pawn $ ", ViewTarget = " $ ViewTarget, 'MP');
		
		// From Dead
		bBlockCloseCamera = false;
		CleanOutSavedMoves();
		Velocity = vect(0,0,0);
		Acceleration = vect(0,0,0);
        if ( !PlayerReplicationInfo.bOutOfLives )
			bBehindView = false;
		bPressedJump = false;
		myHUD.bShowScores = false;

		// From Spectating
		PlayerReplicationInfo.bIsSpectator = false;
		bCollideWorld = false;
    }

Begin:
    Sleep(1.0);
}

simulated function ActivateFieldPromotionOracle()
{
	log(self $ " gbxPlayerController::ActivateFieldPromotionOracle()", 'MP');

	if ((gbxHUD(MyHUD) != None) && (gbxHUD(MyHUD).m_nHelpOverlay > 0))
	{
		return;
	}
	
	// Create the oracle camera if it doesn't exist yet
	if( OracleCam == None )
	{
		if( Level.IsXbox() )
		{
			OracleCam = new( Self ) class'OracleCameraXbox';
		}
		else
		{
			OracleCam = new( Self ) class'OracleCamera';
		}
	}

	if( OracleCam != None )
	{
		if (!OracleCam.IsActive())
		{
			OracleCam.EnterFieldPromotionMode();
		}
	
		OracleCam.SetOwnerPlayerController( self );
	}
	else
	{
		log("ERROR: "$self$" unable to initialize Oracle Camera.");
		return;
	}
	
	OracleCam.ToggleActive();
}

event ServerSetFieldPromoteAutochoose(bool B)
{
	Log("ServerSetFieldPromoteAutochoose: "$B, 'PSV');
	bFieldPromoteAutochoose = B;
}

simulated exec function CallInReinforcements()
{
	local bool bReinforcementsAllowed;
	local MultiplayerUnit mpUnit;

	bReinforcementsAllowed = false;
	
	if (!IsInOracleCamMode())
	{
		//Log( self$ " gbxPlayerController::CallInReinforcements()", 'PSV');
		mpUnit = MultiplayerUnit( gbxPawn(Pawn).MyUnit );
		if ( mpUnit != None )
		{
			//Log( self$ " gbxPlayerController::CallInReinforcements() NumSubUnits: " $mpUnit.NumSubUnits, 'PSV');
			// Do a really crappy check to see if we already have 2 or more subunits in which case we 
			// know it's not possible.  
			if ( mpUnit.NumSubUnits < 2 )
			{
				//Log( self$ " gbxPlayerController::CallInReinforcements() mpUnit: " $mpUnit$ " has less then two members.", 'PSV');
				bReinforcementsAllowed = true;
			}
		}
	}

	if ( bReinforcementsAllowed )
	{
		// We passed our own check, so ask server to call in reinforcements
		//Log( self$ " gbxPlayerController::CallInReinforcements() Ask server to be reinforced", 'PSV');	
		ServerCallInReinforcements();
	}
}

// Client calls this function to bring in reinforcements after preliminary check on the client.
function ServerCallInReinforcements()
{
	//Log( self$ " gbxPlayerController::ServerCallInReinforcements()", 'PSV');

	// Call function in WargameMultiplayer to handle everything...
	Level.Game.CallInReinforcements( self );
}

// For MP hud reinforcement effects 
simulated function ActivateReinforcementsEffect()
{
	if (GameReplicationInfo.GameType != GT_Skirmish)
	{
		//Log( self$ " gbxPlayerController::ActivateReinforcementsEffect() ReinforcementsArriveSound " $ReinforcementsArriveSound, 'PSV');
		ReceiveLocalizedMessage(class'MPGameMessages', 0);
	}

	if (Viewport(Player) != None)
	{
		if (PlayerReplicationInfo.Team != None && ETeamIdentifier(PlayerReplicationInfo.Team.TeamIndex) == TEAM_US)
		{
			PlaySound( USReinforcementsArriveSound, SLOT_Interact, 1.0, false );
		}
		else if (PlayerReplicationInfo.Team != None && ETeamIdentifier(PlayerReplicationInfo.Team.TeamIndex) == TEAM_German)
		{
			PlaySound( DEReinforcementsArriveSound, SLOT_Interact, 1.0, false );
		}
	}
}

simulated function OnSpectatingBegin()
{
	if (IsInOracleCamMode())
	{
		DeactivateOracleImmediately();
	}

	if ((FieldPromotionState != None) && FieldPromotionState.IsInitialized())
	{
		FieldPromotionState.Shutdown();
	}
}

function SkirmishEndFieldPromotion()
{
	SetInitialState();
	ClientSkirmishEndFieldPromotion();
}

simulated function ClientSkirmishEndFieldPromotion()
{
	SetInitialState();
}

simulated function bool AttachBombToTarget(Pawn User);

function CreateHudBloodEffect( Vector vecdir, int numParticles );

simulated function bool TestForUseTargetHit( Actor TestTarget, Vector TestHitLoc, Vector TestHitNormal );
simulated function PlantBombOnTarget( gbxExplosive aBomb );

simulated function ResetClientView();

//------------------------------------------------------------------------------
// UBI.COM Server Validation Functions
//------------------------------------------------------------------------------
event PreClientTravel()
{
    //###+ lbouchard    
    if ( Level.NetMode==NM_Client)
	{
        // It's very important for the clients connected to the server
        // to inform ubi.com that they are leaving, so that the 
        // server will create a fresh connection for them 
        // when they rejoin on the new instance
        log("Inform ubi.com that we are leaving the server");
		class'GameService.GameService'.static.LeaveServer();	
	}
    //###-
    
    Super.PreClientTravel();
    
}

//Replicated to client
event RequestAuthIdFromClient()
{
	local string component;
	local string result;
	local int i;
	
	result = "";
	
	class'GameService.GameService'.static.GetAuthorizationID(StoredAutorizationID);
	class'GameService.GameService'.static.GetUserName(StoredUbiComUserName);
	
	for(i=0;i<20;i++)
	{
		component = string(StoredAutorizationID[i]);
		while (len(component) < 3)
			component = "0" $ component;
		result = result $ component;
	}
	
	SendAuthIdToServer(result, StoredUbiComUserName);
}

//Replicated to server
event SendAuthIdToServer(string sAuthID, string sUbiComLogin)
{
	local int i;
	local string component;
	for (i=0;i<20;i++)
	{
		component = mid(sAuthID, i*3, 3);
		StoredAutorizationID[i] = byte(component);
	}
	StoredUbiComUserName = sUbiComLogin;
	TimeOfUbiComValidationRequest = -1;
	//log("LAPSUSX : SendAuthIdToServer received " $ StoredUbiComUserName @ StoredAutorizationID[0]  @ StoredAutorizationID[1] @ StoredAutorizationID[2] @ StoredAutorizationID[3]);
	
    PlayerReplicationInfo.Ubicomname=sUbiComLogin;
}

//Replicated to client
event NotifyClientOfKickout()
{
	NativeNotifyClientOfKickout();
}

function gbx_OnlineProfile GetUbiComOnlineProfile()
{
    //log("LAPSUSR: GetUbiComOnlineProfile() " $ UbiComOnlineProfile);
    if (UbiComOnlineProfile == None)
    {
        UbiComOnlineProfile = Spawn(class'gbx_OnlineProfile');
       	UbiComOnlineProfile.BeginPlay();
    	UbiComOnlineProfile.PostBeginPlay();
        //log("LAPSUSR: GetUbiComOnlineProfile() CREATING NEW " $ UbiComOnlineProfile);
    }
    
    return UbiComOnlineProfile;
}

event TeamMessage( PlayerReplicationInfo PRI, coerce string S, name Type  )
{
	local Class<LocalMessage> MessageClass;

	if ( myHUD != None )
	    myHUD.Message( PRI, S, Type );

	switch (Type)
	{
		case 'Say':
			MessageClass = class'SayMessagePlus';
			break;
		case 'TeamSay':
			MessageClass = class'TeamSayMessagePlus';
			break;
		default:
			MessageClass = None;
	}

    if ( (MessageClass != None) && (PRI != None) )
	{
		// Don't munge the name into the message yet, so that the GUI can do as it sees fit
		GetGUIController().ChatMessageReceived(PRI, S);
 		
		S = MessageClass.static.AssembleString(myHUD, 0, PRI, S);
	}

    Player.Console.Message( S, 6.0 );
}

native function NativeNotifyClientOfKickout();

simulated function bool DisableCrosshair()
{
	if (bDisableCrosshair)
		return true;

	return super.DisableCrosshair();
}

function ServerServer( string Msg )
{
	local gbxPawn SomeGbxPawn;
	local MultiplayerUnit mpUnit;

	if ((Msg ~= "mp_switchteam") || (Msg ~= "mp_switchteams"))
	{
		SomeGbxPawn = gbxPawn(Pawn);

		if (SomeGbxPawn != None)
		{
			mpUnit = MultiplayerUnit(SomeGbxPawn.MyUnit);

			if (mpUnit != None)
			{
				if (mpUnit.Team == TEAM_US)
				{
					SomeGbxPawn.PawnTeam = TEAM_German;
					mpUnit.Team = TEAM_German;
				}
				else
				{
					SomeGbxPawn.PawnTeam = TEAM_US;
					mpUnit.Team = TEAM_US;
				}
			}
		}

		return;
	}

	super.ServerServer(Msg);
}

simulated function EndZoomLocal()
{
	bZooming = false;
	DesiredFOV = DefaultFOV;
}

function bool RemoveWeaponFromHud()
{
	if (!bLCDCheck)
	{
		bLCDCheck = true;
		bLCDAvailable = ConsoleCommand("LCD_AVAILABLE") ~= "TRUE";
	}
	
	if (!bLCDAvailable)
		return false;
	
	return bRemoveWeaponFromHud;
}


function ServerViewNextPlayer()
{
	if (m_flNextTargetChange > Level.TimeSeconds)
	{
		return;
	}
	m_flNextTargetChange = Level.TimeSeconds + 0.5;
	
	Super.ServerViewNextPlayer();
}
	
defaultproperties
{
	bHidden=true
    FovAngle=+00070.000000
	LocalMessageClass=class'LocalMessage'

	iAddresseeUnit=0
	TeamOrderTraceNear=1000.0
	TeamOrderTraceFar=30000.0
	TeamOrderRadius=1024
	MaxTeamOrderTraceHeight=512
	TeamOrderRepeatDelay=0.2

	MinPassbyShotDistance=400

	UnitTargetCosAngleMin=0.997
	PawnTargetCosAngleMin=0.997
	FoundEnemyCosAngleMin=0.850
	bTargetOrderPawns=true

	HoldUnitSelectToAttachTime=0.75
	HoldUnitSelectToAttachAllTime=1.50

	EnemyUnitSearchInterval = 2;
	EnemyUnitTraceFar = 10000.0;

	ToggleAddresseeUnitSound=Sound'UI.CLICK'
	USReinforcementsArriveSound=Sound'MP_MISC.REINFORCEMENTS_ALLIES'
	DEReinforcementsArriveSound=Sound'MP_MISC.REINFORCEMENTS_ENEMY'

	bMoveOrderEnabled=true
	bTargetOrderEnabled=true
	bAssaultOrderEnabled=true
	bHideSuppressionIcons=false
	bUseGermanAccent=false

	CameraDist=+32.0	// PSV: 6/16/2004 Changed from 9 units for MP field promotion...doesn't seem to affect anything in SP
	bFieldPromoteAutochoose = true

	bAlwaysTick=true		// gbxPlayerController needs to be ticked all the time, for oracle cam support.
	AIDebugCamClassName="gbxAI.AIDebugCamera"	
	AssaultInterface=ASSAULT_None
	MinHitWall=1.0f

	NotificationMinRadiusDamage=0
	NotificationMinRadiusDeath=0

	bAddressTeamLeaderNextTime=true

	bDisplayMPMissionHints=false  // defaults to false for now because the current hint display mechanism isn't so great... 2004-12-16 JWS
	
	FieldPromotionState=None

	CommandCuePkgSP = "BD_HARTSOCK"

	CommandCuePkgSKRA = "BD_HARTSOCK"
	CommandCuePkgSKRB = "BD_BAKER"

	CommandCuePkgMPUSA = "BD_HARTSOCK"
	CommandCuePkgMPUSB = "BD_BAKER"

	CommandCuePkgMPDEA = "BD_CMD_GER_A"
	CommandCuePkgMPDEB = "BD_CMD_GER_B"

	bRemoveWeaponFromHud = false
	bLCDAvailable = false;
	bLCDCheck = false;
	
	nSpectateObjectiveOffset=-20
}

