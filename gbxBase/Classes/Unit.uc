//=============================================================================
// Container class representing a single fire team.
// Intercepts squad commands, manages unit formation centers, and 
// handles member registration/removal.
//
// Gearbox Software.
//=============================================================================
class Unit extends Actor
	placeable
	native;

enum EUnitTitle
{
	UnitTitleNone,
	UnitTitle01,
	UnitTitle02,
	UnitTitle03,
	UnitTitle04,
	UnitTitle05,
	UnitTitle06,
	UnitTitle07,
	UnitTitle08,
	UnitTitle09,
	UnitTitle10,
	UnitTitle11,
	UnitTitle12,
	UnitTitle13,
	UnitTitle14,
	UnitTitle15,
	UnitTitle16,
	UnitTitle17,
	UnitTitle18,
	UnitTitle19,
	UnitTitle20,
	UnitTitle21,
	MP_GERMANASSAULT,
	MP_GERMANFIRE,
	MP_GERMANSNIPER,
	MP_USASSAULT,
	MP_USFIRE,
	MP_USSNIPER,
	SKR_HARTSOCK,
	SKR_BAKER,
	UnitTitle22,
	UnitDoyle,
	UnitTitle23,
	UnitTitle24,
	UnitTitle25,
};

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
var EUnitType					Job;

var()   EUnitTitle				Title;
var()	Name					SuperUnitName;				// Used to string units together when the level loads.
var		Name					PawnToWatch;
var		Unit					SuperUnit;

var		gbxPawn					Leader;						// The leader of this unit. He must also be in the Members array.
const							MAX_MEMBERS = 3;			
var		gbxPawn					Members[MAX_MEMBERS];
var		gbxPawn					MeleeTargets[MAX_MEMBERS];
var		int						NumMembers;

const							MAX_SUBUNITS = 3;
var		Unit					SubUnits[MAX_SUBUNITS];
var		int						NumSubUnits;
var		bool					bAttachedToSuperUnit;		// Is this unit following it's parent

var()	class<Unit>				NormalSubUnitClass;

var()	bool					bPullPlayerIn;
var()	bool					bMakePlayerLeader;			// If true, bPullPlayerIn is ignored (taken to be true).
var()	bool					bFallInOnStartup;			// Causes this unit to attach to it's super unit when created
var		bool					bLogSelect;
var		bool					bAssaultingTargetUnit;		// If an AssignedTargetUnit is set, and this is set, then this unit is assaulting, not attacking the unit
var		bool					bKnowsAllies;				// Flags whether this Unit knows about all of its allied units yet.
var()	bool					bDontRemoveEmptyUnit;
var		bool					bDontDisplay;

var		Unit					AssignedTargetUnit;			// The unit that members of this unit should try to attack.
var		array<Unit>				AlliedUnits;				// GBX:naj - 6/27/04 - Caching known friendly units to avoid expensive iterator code in UnitControllerAI::IsUnitTargettedByAlly().

var		UnitController			MyUnitController;

var()	Texture					Icon;						// The icon with which to represent this unit in the hub.

var()	string					MyInWorldIconClass;
var()	InWorldUnitIcon			MyInWorldIcon;
var()	Color					MyInWorldIconBaseColor;

var		transient				InWorldOrderIconBase	TargetOrderIcon;

var()	edfindable ActorLite	FormationCenter;
var		ActorLite				PreviousFormationCenter;	// so we know what the previous one was after a 'NotifyFormationCenterChange' order
var		int						FormationYaw;				// direction formation is facing
var		int						PreviousFormationYaw;		// so we know what the previous direction was after a 'NotifyFormationCenterChange' order
var		int						NumMachineGunsInUnit;
var()	float					FormationRadius;
var()	float					MinFormationRadius;
var()	float					MinFormationRadiusCombine;
var()	float					FormationRadiusMemberScale;
var()	float					FormationRadiusMemberScaleCombine;
var()	float					FORMCExpansionSize;
var()	float					MaxFormationRadius;
var()	float					RemainHereCloseEnoughDist;
var()	float					TooFarFromSuperUnitDist;
var		float					TargetOrderTime;
var		float					MachineGunBoldnessMultiplier;
var()	EUnitFormationType		FormationType;
var		array<ActorLite>		FormationPath;				// path that Unit members should stay close to when navigating

var()	byte					bUnitID;
var		byte					bMaxUnitCount;				// Maximum number of guys in this unit that didn't leave voluntarily (e.g. weren't dead when they left)

var		vector					UnitCentroid;
var		vector					DummyThreatLocation;

var()	ESkillLevel				BaseSkillLevel;				// The base skill level of the unit.

var()	class<gbxInspectorPanel>	myInspectorClass;			// HUD inspector class (static)
var 	string		TitleString;				// String displayed when browed in the Oracle camera.

var()	EUnitType				UnitType;

const CLIENT_CENTROID_CALC_INTERVAL = 0.33; //SDJ 05/15/2004: Added for client specific items recalculated with the hud draw.
var float						m_flNextClientRecalcTime;
var float fReinforcementsEffectTimeRemaining;	// How much longer the unit icon will scale on the compass after reinforcing.
var float fReinforcementsEffectDuration;		// How long the unit icon will scale on the compass after reinforcing.
var int   iReplicatedReinforcements;		
var int	  iLastReplicatedReinforcements;

var array<Actor> NotifyOrderTargetActors;		// a list of Actors to be notified when OrderTarget or OrderAssault is issued
var array<Actor> NotifyOrderAssaultActors;		// a list of Actors to be notified when OrderAssault is issued
var array<Actor> NotifyOrderFallInActors;		// a list of Actors to be notified when Fall-in is issued

replication
{
	reliable if( bNetDirty && (Role==ROLE_Authority) )
        MyUnitController, Leader, NumMembers, Members, NumSubUnits, SubUnits, bUnitID, UnitType, bAttachedToSuperUnit, 
		SuperUnit, bMaxUnitCount, iReplicatedReinforcements, MyInWorldIcon, bAssaultingTargetUnit;

	reliable if( bNetInitial && (Role==ROLE_Authority) )
		Title;
}

native function CalculateDummyThreat( ActorLite FORMC );

//--------------------------------------------------------------------
// GetControllingPlayerController
//--------------------------------------------------------------------
simulated function gbxPlayerController GetControllingPlayerController()
{
	local gbxPlayerController PC;

	for( PC = gbxPlayerController(Level.PlayerControllerList); PC != None; PC = gbxPlayerController(PC.nextPlayerController) )
	{
		if (PC.LastPlayerUnit == SuperUnit || PC.LastPlayerUnit == self)
		{
			break;
		}
	}

	return PC;
}

simulated function Tick(float DeltaTime)
{
	//Log( self$ " Unit::Tick() DeltaTime " $DeltaTime$ " iReplicatedReinforcements " $iReplicatedReinforcements$ " iLastReplicatedReinforcements " $iLastReplicatedReinforcements, 'PSV' );
	
	if (iReplicatedReinforcements != iLastReplicatedReinforcements)
	{
		//Log( self$ " Unit::Tick() Activating reinforcements effect!", 'PSV' );
		ActivateReinforcementsEffect( GetControllingPlayerController() );

		iLastReplicatedReinforcements = iReplicatedReinforcements;
	}

	// Tick the time scale if necessary
	if ( fReinforcementsEffectTimeRemaining > 0.0 )
	{
		fReinforcementsEffectTimeRemaining -= DeltaTime;
		fReinforcementsEffectTimeRemaining = FMax( 0.0, fReinforcementsEffectTimeRemaining );
	}
}	

//---------------------------------------------------------
//	LogSelective
//---------------------------------------------------------
// Selective logging function.  Use this in place of Log() wherever possible.
// Using the "logselect" console command at runtime causes only those log messages
// that pertain to an individual pawn to be printed out.
//
function LogSelective( String msg )
{
	local int nMembers, i;

	if ( bLogSelect )
	{ 
		if ( PawnToWatch == '' )
		{
			log( "UNIT: NAJ**** "$Self.Name$" ["$GetStateName()$"]: "$msg, 'naj');
			return;
		}
		else
		if ( PawnToWatch == 'InfantryUSA' && Members[0].IsA( 'InfantryUSA' ) )
		{
			log( "UNIT: NAJ**** InfantryUSA ("$Self.Name$") ["$GetStateName()$"]: "$msg, 'naj' );
			return;
		}
		else
		if ( PawnToWatch == 'InfantryGermany' && Members[0].IsA( 'InfantryGermany' ) )
		{
			log( "UNIT: NAJ**** InfantryGermany ("$Self.Name$") ["$GetStateName()$"]: "$msg, 'naj' );
			return;
		}

		nMembers = NumMembers;
		for( i = 0; i < nMembers; ++i )
		{			
			if ( PawnToWatch == Members[ i ].Name )
			{
				log( "UNIT: NAJ**** "$Members[ i ].Name$" ["$GetStateName()$"]: "$msg, 'naj');
				return;
			}			
		}
	}
}

//---------------------------------------------------------
//	SetPawnToWatch
//---------------------------------------------------------
function SetPawnToWatch( Name APawnToWatch )
{
	if ( APawnToWatch != '' )
	{
		bLogSelect = true;
		Default.bLogSelect = true;
		PawnToWatch = APawnToWatch;		
		Default.PawnToWatch = APawnToWatch;
	}
	else
	{
		bLogSelect = false;
		Default.bLogSelect = false;
	}
}

//---------------------------------------------------------
//	PostBeginPlay
//---------------------------------------------------------
function PostBeginPlay()
{
	local ActorLite closestNavPoint;

	Super.PostBeginPlay();

	if( SuperUnitName != 'None' )
	{
		// Find the SuperUnit.
		foreach DynamicActors( class'Unit', SuperUnit, SuperUnitName )
		{
			break;
		}

		if( SuperUnit != None )
		{
			SuperUnit.AddSubUnit( self );

			if( bFallInOnStartup )
				AttachToSuperUnit();
		}
	}

	if( FormationCenter == None )
	{
		closestNavPoint = GetNearestNavpoint( Location, -1.0f, false, true );

		FormationYaw = 0;  // just assign an arbitrary facing direction
		PreviousFormationYaw = FormationYaw;

		SetFormationCenter( closestNavPoint );
	}

	// Set the title string
	TitleString = class'UnitTypeInfo'.Static.GetUnitTitle( Title );
}


//---------------------------------------------------------
//	FindAlliedUnits
//---------------------------------------------------------
// Cache all units in the world that are on the same team as this one.
// Note: This function is designed to be called lazily by player-controller units, 
// so only player-controlled units will ever populate their AlliedUnits array.  
// AI-controlled units will never call this function.
//
function FindAlliedUnits()
{
	local Unit aUnit;

	// Maybe this unit doesn't even have a leader yet--in which case, how would you know who your allies are?
	if ( Leader == None )
		return;

	foreach DynamicActors( class'Unit', aUnit )
	{
		// Check if this unit has actually been initialized with a leader.  If not, 
		// then there's no way of telling if this unit is actually on our side.  We'll have
		// to come back and run this code again later.
		//		
		if( aUnit != Self && aUnit.Leader != None && aUnit.SameTeamAsUnit( Self ) )
		{
			AlliedUnits[ AlliedUnits.Length ] = aUnit;		// Implicitly adds a new element to the array.
		}
	}

	bKnowsAllies = true;
}

function bool RequestMeleeTarget( gbxPawn Member, gbxPawn Target )
{
	local int ndx, MemberNdx;

	if ( Member == None || Target == None )
		return false;

	for( MemberNdx = 0; MemberNdx < MAX_MEMBERS; ++MemberNdx )
	{
		if ( Members[ MemberNdx ] == Member )
		{
			break;
		}
	}

	if ( MemberNdx < MAX_MEMBERS )
	{
		for( ndx = 0; ndx < MAX_MEMBERS; ++ndx )
		{
			if ( ndx != MemberNdx )
				if ( MeleeTargets[ ndx ] == Target && !MeleeTargets[ ndx ].IsDead() )
					return false;
		}
		
		MeleeTargets[ MemberNdx ] = Target;
		return true;
	}

	return false;
}

function StopMeleeTarget( gbxPawn Member )
{
	local int ndx;

	for( ndx = 0; ndx < MAX_MEMBERS; ++ndx )
	{
		if ( Members[ ndx ] == Member )
		{
			MeleeTargets[ ndx ] = None;
		}
	}
}

//---------------------------------------------------------
//	OrderMove
//---------------------------------------------------------
function OrderMove( ActorLite FORMC, optional bool bAddToQueue )
{
	if( MyUnitController != None )
	{
		MyUnitController.OrderMove( FORMC, bAddToQueue );
	}
	else
	{
		SetFormationCenter( FORMC );
	}

	if( TargetOrderIcon != None )
	{
		TargetOrderIcon.Destroy();
		//TargetOrderIcon = None;
		SetTargetOrderIcon( None );
	}

	bAssaultingTargetUnit = false;  //NAC: added if it is an ordered move, then we need to make sure that this flag is set to false.
}

//---------------------------------------------------------
//	HasTargetOrder
//---------------------------------------------------------
function bool HasTargetOrder( /*out Unit targetUnit*/ )
{
	if ( AssignedTargetUnit != None )
	{
		//targetUnit = AssignedTargetUnit;
		return AssignedTargetUnit.AnyLivingMembers();
	}

	return false;
}

//---------------------------------------------------------
//	IsInTargetUnit
//---------------------------------------------------------
function bool IsInTargetUnit( gbxPawn TestPawn )
{
	return ( TestPawn != None && AssignedTargetUnit != None && TestPawn.MyUnit == AssignedTargetUnit );
}

//---------------------------------------------------------
//	TimeSinceTargetOrderGiven
//---------------------------------------------------------
function float TimeSinceTargetOrderGiven()
{
	local float Result;

	if ( AssignedTargetUnit == None )
		return -1.0f;

	Result = Level.TimeSeconds - TargetOrderTime;
	return FClamp( Result, 0.0, Result );
}

//---------------------------------------------------------
//	NotifyMemberDoingOpBurst
//---------------------------------------------------------
function NotifyMemberDoingOpBurst( gbxPawn aMember )
{
	MyUnitController.NotifyMemberDoingOpBurst( aMember );
}

//---------------------------------------------------------
//	HasFreeOpBurst
//---------------------------------------------------------
function bool HasFreeOpBurst()
{
	return MyUnitController != None && MyUnitController.HasFreeOpBurst();
}

//---------------------------------------------------------
//	OrderTarget
//---------------------------------------------------------
function OrderTarget( Unit targetUnit )
{
	local int index;

	bAssaultingTargetUnit = false;  //if we are doing a targeting order, then we definately are not assaulting

	// notify TriggeredScript about the OrderTarget command...
	for (index=0; index < NotifyOrderTargetActors.Length; index++)
	{
		if (NotifyOrderTargetActors[index] != None)
			NotifyOrderTargetActors[index].Signal(self, 1 /*1 means OrderTarget*/, targetUnit, 0, 0.0);
	}

	if( MyUnitController != None )
	{
		MyUnitController.OrderTarget( targetUnit );
	}
	else
	{
		SetTargetUnit( targetUnit );
	}

	if( TargetOrderIcon != None )
	{
		TargetOrderIcon.Destroy();
		//TargetOrderIcon = None;
		SetTargetOrderIcon( None );
	}
}

//---------------------------------------------------------
//	OrderAssault
//---------------------------------------------------------
function OrderAssault( Unit targetUnit )
{
	local int index;

	bAssaultingTargetUnit = true;

	// notify TriggeredScript about the OrderAssault command...
	for (index=0; index < NotifyOrderAssaultActors.Length; index++)
	{
		if (NotifyOrderTargetActors[index] != None)
			NotifyOrderAssaultActors[index].Signal(self, 2 /*2 means OrderAssault*/, targetUnit, 0, 0.0);
	}
	
	if( MyUnitController != None )
	{
		MyUnitController.OrderAssault( targetUnit );
	}
	
	if( TargetOrderIcon != None )
	{
		TargetOrderIcon.Destroy();
		//TargetOrderIcon = None;
		SetTargetOrderIcon( None );
	}
}

//---------------------------------------------------------
//	OrderFallIn
//---------------------------------------------------------
function OrderFallIn()
{
	local int index;

	// Refuse this order if this unit is empty.
	if( !AnyLivingMembers() )
	{
		return;
	}

	// notify TriggeredScript about the OrderAssault command...
	for (index=0; index < NotifyOrderFallInActors.Length; index++)
	{
		if (NotifyOrderFallInActors[index] != None)
			NotifyOrderFallInActors[index].Signal(self, 3 /*3 means OrderFallIn*/, None, 0, 0.0);
	}

	if( MyUnitController != None )
	{
		MyUnitController.OrderFallIn();
	}
	else
	{
		AttachToSuperUnit();
	}

	if( TargetOrderIcon != None )
	{
		TargetOrderIcon.Destroy();
		//TargetOrderIcon = None;
		SetTargetOrderIcon( None );
	}

	bAssaultingTargetUnit = false;
}

//---------------------------------------------------------
//	OrderAllFallIn
//---------------------------------------------------------
function OrderAllFallIn()
{
	if( MyUnitController != None )
	{
		MyUnitController.OrderAllFallIn();
	}
	else
	{
		AttachAllSubUnits();
	}

	if( TargetOrderIcon != None )
	{
		TargetOrderIcon.Destroy();
		//TargetOrderIcon = None;
		SetTargetOrderIcon( None );
	}
}

//---------------------------------------------------------
//	OrderManTurret
//---------------------------------------------------------
function OrderManTurret( TurretWeapon Turret )
{
	if( MyUnitController != None )
	{
		MyUnitController.OrderManTurret( Turret );
	}

	if( TargetOrderIcon != None )
	{
		TargetOrderIcon.Destroy();
		//TargetOrderIcon = None;
		SetTargetOrderIcon( None );
	}
}

//---------------------------------------------------------
//	SetFormationCenterWithMinimalMovement
//---------------------------------------------------------
function SetFormationCenterWithMinimalMovement( vector newCenter, optional bool bThisIsAnOrder )
{
	local ActorLite nearestNav;
	local vector FCLoc;

	if (FormationCenter.bIsNavigationPoint)
		FCLoc = NavigationPoint(FormationCenter).Location;
	else if (FormationCenter.bIsNavigationPointLite)
		FCLoc = NavigationPointLite(FormationCenter).Location;

	if( FormationCenter == None || VSize( newCenter - FCLoc ) > RemainHereCloseEnoughDist )
	{
		nearestNav = GetNearestNavpoint( newCenter, -1.0f, false, true );

		if( nearestNav != None )
		{
			if( bThisIsAnOrder )
			{
				OrderMove( nearestNav );
			}
			else
			{
				SetFormationCenter( nearestNav );
			}
		}
	}
}

//---------------------------------------------------------
//	SetFormationCenterNearCurrentCentroid
//---------------------------------------------------------
function SetFormationCenterNearCurrentCentroid( optional bool bThisIsAnOrder )
{
	// Overrides the unit's existing formation center in order to try to keep the unit basically where it now is.
	// If the formation center is close to where the unit now is, it goes unchanged.
	// Otherwise, the formation center is set to the navpoint nearest the unit centroid.

	SetFormationCenterWithMinimalMovement( GetUnitCentroid(), bThisIsAnOrder );
}

//---------------------------------------------------------
//	Awaken
//---------------------------------------------------------
function Awaken()
{
	local class<UnitController> UnitControllerClass;
	local class<InWorldUnitIcon>	InWorldIconClass;

	CalculateUnitCentroid();

	if ((MyUnitController == None) && (Leader != None))
	{
		if (Leader.IsA('Infantry'))
			UnitControllerClass = class<UnitController>( DynamicLoadObject("gbxAI.UnitControllerAIInfantry", class'Class'));
		else if (Leader.IsA('Tank'))
			UnitControllerClass = class<UnitController>( DynamicLoadObject("gbxAI.UnitControllerAITank", class'Class'));

		if (UnitControllerClass != None)
		{
			MyUnitController = Spawn( UnitControllerClass );
			MyUnitController.Possess( Self );
		}
	}

	// GBX:PAD: It appears that the game type is not set right off the bat in the game, so sometimes a German squad might
	// be spawned in before the GameType field is set, so this check will fail.  Instead, since this is server only, I'm
	// going to check to see that the game actor is actually a WargameSkirmish actor.
//	if ((Level.NetMode == NM_StandAlone) || (Level.GetLocalPlayerController().GameReplicationInfo.GameType == GT_Skirmish))
	if ((Level.NetMode == NM_StandAlone) || (Level.Game.IsA('WargameSkirmish')))
	{
		if( MyInWorldIcon == None && MyInWorldIconClass != "" )
		{
			InWorldIconClass = class<InWorldUnitIcon>( DynamicLoadObject( MyInWorldIconClass, class'Class' ));
			MyInWorldIcon = Spawn( InWorldIconClass,,, GetUnitCentroid() );
			MyInWorldIcon.MyUnit = self;
			MyInWorldIcon.ClockColorUnsuppressed=MyInWorldIconBaseColor;
		}
	}
}

//---------------------------------------------------------
//	GoToSleep
//---------------------------------------------------------
function GoToSleep()
{
	if( MyUnitController != None )
	{
		MyUnitController.Destroy();
		MyUnitController = None;
	}

	if( MyInWorldIcon != None )
	{
		MyInWorldIcon.HideAndDestroy();
		MyInWorldIcon = None;
	}

	if( TargetOrderIcon != None )
	{
		TargetOrderIcon.HideAndDestroy();
		//TargetOrderIcon = None;
		SetTargetOrderIcon( None );
	}

}

//---------------------------------------------------------
//	IsLeaderHumanPlayer
//---------------------------------------------------------
simulated function bool IsLeaderHumanPlayer()
{
	local bool rslt;
	
	rslt = false;
	if (Leader != None)
	{
		if (Level.NetMode != NM_Client)
		{
			rslt = (gbxPlayerController( Leader.Controller ) != None);
		}
		else
		{
			//SDJ 05/29/2004: It sucks, but without replicating controllers the client has no other way to tell if this pawn is a player.
			rslt = Leader.IsA('gbxPlayerPawn');
		}
	}
	
	return rslt;
}

//---------------------------------------------------------
//	SameTeamAs
//---------------------------------------------------------
simulated function bool SameTeamAs( Pawn aPawn )
{
	return Leader == None || Leader.SameTeamAs( aPawn );
}

//---------------------------------------------------------
//	SameTeamAsIgnoreNeutrals
//---------------------------------------------------------
// GBX:naj - Wanted to provide a version of SameTeamAs() that required strong membership, not considering TEAM_None to be on the same team as TEAM_USA.
simulated function bool SameTeamAsIgnoreNeutrals( Pawn aPawn )
{
	return Leader != None && Leader.PawnTeam != TEAM_None && aPawn.PawnTeam != TEAM_None && Leader.SameTeamAs( aPawn );
}

//---------------------------------------------------------
//	SameTeamAsUnit
//---------------------------------------------------------
simulated function bool SameTeamAsUnit( Unit aUnit )
{
	return Leader == None || Leader.SameTeamAs( aUnit.Leader );
}

//---------------------------------------------------------
//	SameTeamAsUnitIgnoreNeutrals
//---------------------------------------------------------
// GBX:naj - Wanted to provide a version of SameTeamAs() that required strong membership, not considering TEAM_None to be on the same team as TEAM_USA.
simulated function bool SameTeamAsUnitIgnoreNeutrals( Unit aUnit )
{
	return Leader != None && Leader.PawnTeam != TEAM_None && aUnit.Leader.PawnTeam != TEAM_None && Leader.SameTeamAs( aUnit.Leader );
}

//---------------------------------------------------------
//	IsUnitKnown
//---------------------------------------------------------
function bool IsUnitKnown( Unit aUnit )
{
	return MyUnitController.IsUnitKnown( aUnit );
}

//---------------------------------------------------------
//	IsAttachedToSuperUnit
//---------------------------------------------------------
simulated function bool IsAttachedToSuperUnit()
{
	return bAttachedToSuperUnit;
}

//---------------------------------------------------------
//	AttachToSuperUnit
//---------------------------------------------------------
function AttachToSuperUnit()
{
	if( SuperUnit != None )
		bAttachedToSuperUnit = true;
}

//---------------------------------------------------------
//	DetachFromSuperUnit
//---------------------------------------------------------
function DetachFromSuperUnit()
{
	bAttachedToSuperUnit = false;
}

//---------------------------------------------------------
//	DetachFromSuperUnitComplete
//---------------------------------------------------------
function AttachToSuperUnitComplete( Unit aSuperUnit )
{
	local	int	nIdx;

	if ((aSuperUnit == None) || (aSuperUnit == SuperUnit) || (aSuperUnit.NumSubUnits == MAX_SUBUNITS))
	{
		return;
	}

	for (nIdx = 0; nIdx < aSuperUnit.NumSubUnits; nIdx++)
	{
		if (aSuperUnit.SubUnits[ nIdx ] == self)
		{
			return;
		}
	}

	if (SuperUnit != None)
	{
		DetachFromSuperUnitComplete();
	}

	aSuperUnit.AddSubUnit( self );

	if( bFallInOnStartup )
		AttachToSuperUnit();
}

//---------------------------------------------------------
//	DetachFromSuperUnitComplete
//---------------------------------------------------------
function DetachFromSuperUnitComplete()
{
	local	int	nIdx, nIdxSubUnit;
	
	if (SuperUnit == None)
	{
		return;
	}
	for (nIdx = 0; nIdx < SuperUnit.NumSubUnits; nIdx++)
	{
		if (SuperUnit.SubUnits[ nIdx ] == self)
		{
			nIdxSubUnit = nIdx;
			break;
		}
	}
	if (nIdx == SuperUnit.NumSubUnits)
	{
		return;
	}
	if (nIdx < (SuperUnit.NumSubUnits - 1))
	{
		for (nIdx = nIdxSubUnit; nIdx < SuperUnit.NumSubUnits; nIdx++)
		{
			SuperUnit.SubUnits[ nIdx ] = SuperUnit.SubUnits[ nIdx + 1 ];
		}
	}
	SuperUnit.SubUnits[ SuperUnit.NumSubUnits - 1 ] = None;
	SuperUnit.NumSubUnits = SuperUnit.NumSubUnits - 1;
	bAttachedToSuperUnit = false;
}

//---------------------------------------------------------
//	AttachAllSubUnits
//---------------------------------------------------------
function AttachAllSubUnits()
{
	local int i;

	for( i = 0; i < MAX_SUBUNITS; ++i )
	{
		if( SubUnits[i] != None )
		{
			if ( (SubUnits[i].MyUnitController == None) || SubUnits[i].MyUnitController.ShouldAttachToSuperUnit() )
			{
				SubUnits[i].AttachToSuperUnit();
			}
		}
	}
}

//---------------------------------------------------------
//	DetachAllSubUnits
//---------------------------------------------------------
function DetachAllSubUnits()
{
	local int i;

	for( i = 0; i < MAX_SUBUNITS; ++i )
	{
		if( SubUnits[i] != None )
		{
			SubUnits[i].DetachFromSuperUnit();
		}
	}
}
//---------------------------------------------------------
//	GetNumLivingMembers
//---------------------------------------------------------
simulated function int GetNumLivingMembers( optional bool bCountSubunitMembers )
{
	local int i, nLiving;

	nLiving = 0;

	for( i = 0; i < NumMembers; i++ )
	{
		if( Members[i] != None && !Members[i].IsDead() )
		{
			++nLiving;
		}
	}

	if( bCountSubunitMembers )
	{
		for( i = 0; i < NumSubUnits; i++ )
		{
			if( SubUnits[ i ] != None )
			{
				nLiving += SubUnits[ i ].GetNumLivingMembers( bCountSubunitMembers );
			}
		}
	}

	return nLiving;
}

//---------------------------------------------------------
//	IsTooFarFromSuperUnit
//---------------------------------------------------------
function bool IsTooFarFromSuperUnit( Vector MemberLoc )
{
	if ( !bAttachedToSuperUnit )
		return false;

	return ( VSize( MemberLoc - SuperUnit.Leader.Location ) > TooFarFromSuperUnitDist );
}

//---------------------------------------------------------
//	AnyLivingMembers
//---------------------------------------------------------
simulated function bool AnyLivingMembers()
{
	return GetNumLivingMembers() > 0;
}

simulated function bool AnyStaticMembers()
{
	local int index;
	
	// find the formation position for this new member...
	for (index = 0; index < NumMembers; index++ )
	{
		if (Members[index] != None)
		{
			if (Members[Index].StaticMesh != None)
				return true;
		}
	}
	return false;
}

//---------------------------------------------------------
//	AddDeadMember
//---------------------------------------------------------
function AddDeadMember()
{
	if (bMaxUnitCount < MAX_MEMBERS)
	{
		bMaxUnitCount = bMaxUnitCount + 1;
	}
}

//---------------------------------------------------------
//	AddMember
//---------------------------------------------------------
function AddMember( gbxPawn newMember )
{
	local int index;
	local int formation_position;
	local int max_formation_position;
	local ActorLite closestNavPoint;

	if( newMember == None )
	{
		Warn( "WARNING: " $ class $ ".AddMember( None ) attempted to add NULL member." );
		return;
	}

	if( Leader != None )
	{
		if (!newMember.SameTeamAs(Leader))
		{
			Warn( "WARNING: Attempting to add a new member on a different team than the Unit's leader: newMember=" $ newMember.name $ ", leader=" $ Leader.name);
			return;
		}
	}

	if( FindMember( newMember ) < 0 )
	{
		if ( numMembers >= MAX_MEMBERS )
		{
			Warn( "WARNING: Attempted to add a new member("$newMember.Tag$") to a full unit. NumMembers = " $ NumMembers $ ", MAX_MEMBERS = " $ MAX_MEMBERS);
			return;
		}
	
		// GBX:PAD: There was a problem where, when guys at a later checkpoint were assigned to the same unit as a
		// previous checkpoint, they would run back to that unit location.  I'm putting this in to force the unit location to
		// update to the location of the first member added to the unit, and to face in his direction.
		if (numMembers == 0)
		{
			SetLocation( newMember.Location );
			closestNavPoint = GetNearestNavpoint( Location, -1.0f, false, true );

			FormationYaw = newMember.Rotation.Yaw;  // just assign an arbitrary facing direction
			PreviousFormationYaw = FormationYaw;

			SetFormationCenter( closestNavPoint );
		}
	
		max_formation_position = -1;

		// find the formation position for this new member...
		for (index = 0; index < NumMembers; index++ )
		{
			if (Members[index] != None)
			{
				formation_position = Members[index].GetFormationPosition();

				if (formation_position > max_formation_position)
					max_formation_position = formation_position;
			}
		}

		newMember.SetFormationPosition(max_formation_position + 1);

		NumMembers = NumMembers + 1;
		if (bMaxUnitCount < MAX_MEMBERS)
		{
			bMaxUnitCount = bMaxUnitCount + 1;
		}
		
		Members[ NumMembers - 1 ] = newMember;

		newMember.MyUnit = self;
	}

	// If no leader yet chosen, force this guy to be leader.
	if( Leader == None )
	{
		SetLeader( newMember );
	}

	// GBX:naj - Now is a good opportunity to find out if this is a U.S. unit.
	// If so, make them the highest possible skill level.
	// Only do this for singleplayer games 2004-04-20 JWS
	// Moved code from PostBeginPlay here 2004-08-25 NAJ
	//
	log( self$ "Unit::AddMember() About to set BaseSkillLevel...", 'MP' );
	if ((Level != None) && ((Level.NetMode == NM_Standalone) || (Level.NetMode != NM_Standalone && Level.Game.IsA('WargameSkirmish'))) )
	{
		// GBX:PAD: I've changed this around a little to use the PawnOnSameTeam check rather than checking against TEAM_US
		// when setting a unit with the map unit skill level.  This should make sure that the "opposing team" in multiplayer
		// will be set correctly.
		if ( Level.Game.IsPawnOnSameTeamAsPlayerByEnum(newMember.PawnTeam) )
		{
			if ( BaseSkillLevel != SKILL_Invincible )
			{
				log( self$ "Unit::AddMember() setting BaseSkillLevel to SKILL_Invincible", 'MP' );
				BaseSkillLevel = SKILL_Invincible;
			}
		}
		else if (Level.bUseLevelUnitSkillLevel)
		{
			log( self$ "Unit::AddMember() setting BaseSkillLevel to Level.BaseUnitSkillLevel: "$Level.BaseUnitSkillLevel, 'MP' );
			BaseSkillLevel = Level.BaseUnitSkillLevel;
		}
	}

	Awaken();

	if( MyUnitController != None )
	{
		MyUnitController.NotifyMemberAdded( newMember );
	}

	// GBX:PAD: Make sure the member being added doesn't need to "slow down the group".
//	PropegateEncumberance();
}

//---------------------------------------------------------
//	RemoveMember
//---------------------------------------------------------
function RemoveMember( gbxPawn Member )
{
	local int ndx;
	local int index;
	local int formation_position, member_position;

	ndx = FindMember( Member );

	if( ndx >= 0 )
	{
		// shuffle all remaining formation positions up 1 or 2 slots (depending on current formation)...

		if (Member != Leader)  // leader being removed is handled separately
		{
			if (FormationType == Formation_Column)
			{
				formation_position = Member.GetFormationPosition();

				// shuffle all members up in the formation up 1 position...
				for (index = 0; index < NumMembers; index++ )
				{
					if (Members[index] != None)
					{
						member_position = Members[index].GetFormationPosition();

						// is this member higher in the formation?
						if (member_position > formation_position)
						{
							Members[index].SetFormationPosition(member_position - 1);
						}
					}
				}
			}
			else if ((FormationType == Formation_Line) || (FormationType ==	Formation_Wedge) ||
					 (FormationType == Formation_Vee))
			{
				formation_position = Member.GetFormationPosition();

				// shuffle the members on the same side of leader up in the formation...
				for (index = 0; index < NumMembers; index++ )
				{
					if (Members[index] != None)
					{
						member_position = Members[index].GetFormationPosition();

						// is this member higher in the formation and on the same side of leader?
						if ((member_position > formation_position) &&
							((formation_position % 2) == (member_position % 2)))
						{
							Members[index].SetFormationPosition(member_position - 2);
						}
					}
				}
			}
		}

		Member.MyUnit = None;
		RemoveMemberFromArray( ndx );
	}

	// Tell the super unit to remove me if I've become empty
	if( NumSubUnits == 0 && NumMembers == 0 && SuperUnit != None && !bDontRemoveEmptyUnit)
	{
		if (Level.Game.GameReplicationInfo.GameType == GT_Multiplayer)
		{
			bMaxUnitCount = 0;
		}
		SuperUnit.RemoveSubUnit( self );
		GoToSleep();
	}

	if( Member == Leader )
	{
		Leader = None;
		PickNewLeader();
	}

	// GBX:PAD: Make sure the member that was removed wasn't "slowing down the group".
//	PropegateEncumberance();
}

//---------------------------------------------------------
//	RemoveMemberFromArray
//---------------------------------------------------------
function RemoveMemberFromArray( int indexToRemove )
{
	local int i;
	
	if ((indexToRemove >= 0) && (indexToRemove < MAX_MEMBERS))
	{	
		Members[indexToRemove] = None;
		for( i = indexToRemove + 1; i < NumMembers; ++i )
		{
			Members[ i - 1 ] = Members[ i ];
			Members[ i ] = None;
		}
		
		NumMembers--;
	}
}

//---------------------------------------------------------
//	PickNewLeader
//---------------------------------------------------------
function PickNewLeader()
{
	local gbxPawn newLeader;
	local int index;
	local int formation_position, member_position;
	local float OneRank, MaxRank;
	
	if( Leader == None && NumMembers > 0 )
	{
		// GBX:naj - modified to pick the new leader based on his rank (See bug 7714).
		MaxRank = -1.0f;
		for ( index = 0; index < NumMembers; index++ )
		{
			if (Members[index] != None)
			{
				OneRank = Members[index].GetCharacterRank();
				if ( OneRank > MaxRank )
				{
					MaxRank = OneRank;
					newLeader = Members[index];
				}
			}
		}

		if (FormationType == Formation_Column)
		{
			// get the new leader's current formation position...
			formation_position = newLeader.GetFormationPosition();

			newLeader.SetFormationPosition(0);

			// shuffle all members up in the formation up 1 position...
			for (index = 0; index < NumMembers; index++ )
			{
				if (Members[index] != None)
				{
					member_position = Members[index].GetFormationPosition();

					// is this member higher in the formation?
					if (member_position > formation_position)
					{
						Members[index].SetFormationPosition(member_position - 1);
					}
				}
			}
		}
		else if ((FormationType == Formation_Line) || (FormationType ==	Formation_Wedge) ||
			 (FormationType == Formation_Vee))
		{
			// get the new leader's current formation position...
			formation_position = newLeader.GetFormationPosition();

			newLeader.SetFormationPosition(0);

			// shuffle the members on the same side as new leader up in the formation...
			for (index = 0; index < NumMembers; index++ )
			{
				if (Members[index] != None)
				{
					member_position = Members[index].GetFormationPosition();

					// is this member higher in the formation and on the same side of leader?
					if ((member_position > formation_position) &&
						((formation_position % 2) == (member_position % 2)))
					{
						Members[index].SetFormationPosition(member_position - 2);
					}
				}
			}
		}

		SetLeader( newLeader );
	}
}

//---------------------------------------------------------
//	SetLeader
//---------------------------------------------------------
function SetLeader( gbxPawn newLeader )
{
	local int index;
	local int formation_position;
	local int max_formation_position;

	if( newLeader == None )
	{
		Log( "WARNING: " $ class $ ".SetLeader( None ) attempted to set NULL leader.", 'Unit' );
		return;
	}

	if (newLeader == Leader)
		return;  // trying to set the leader to the pawn who's already the leader

	newLeader.SetFormationPosition(0);  // new leader will be in position 0

	// is there already a leader (and it's not me)?
	if (Leader != None)
	{
		max_formation_position = -1;

		// find the max formation position...
		for (index = 0; index < NumMembers; index++ )
		{
			if (Members[index] != None)
			{
				formation_position = Members[index].GetFormationPosition();

				if (formation_position > max_formation_position)
					max_formation_position = formation_position;
			}
		}

		Leader.SetFormationPosition(max_formation_position + 1);
	}

	Leader = newLeader;

	AddMember( newLeader );	// This is conditional, so won't add anything if leader is already a member.

	Leader.BecomingLeader( self );
}

//---------------------------------------------------------
//	SetFormationCenter
//---------------------------------------------------------
function SetFormationCenter( ActorLite navPoint )
{
	local Unit OtherUnit;
	local float distance;
	local int NumMembersInRadius;
	local vector OtherUnitFCLoc;
	local vector UnitFCLoc;
	local int i;

	if ((FormationCenter != navPoint) && (navPoint != None))
	{
		NumMembersInRadius = NumMembers;

		// save the previous formation center and direction before overwriting it...
		PreviousFormationCenter = FormationCenter;

		FormationCenter = navPoint;

		// set the size of my FormationRadius based on number of members in my unit...
		FormationRadius = MinFormationRadius + (NumMembers * FormationRadiusMemberScale);

		// if this unit gets within FormationRadius of another unit, increase this unit's FormationRadius...
		ForEach DynamicActors( class'Unit', OtherUnit )
		{
			if ((OtherUnit != self) && SameTeamAsUnit(OtherUnit))
			{
				if (OtherUnit.FormationCenter != None)
				{
					if (OtherUnit.FormationCenter.bIsNavigationPoint)
						OtherUnitFCLoc = NavigationPoint(OtherUnit.FormationCenter).Location;
					else if (OtherUnit.FormationCenter.bIsNavigationPointLite)
						OtherUnitFCLoc = NavigationPointLite(OtherUnit.FormationCenter).Location;

					if (FormationCenter.bIsNavigationPoint)
						UnitFCLoc = NavigationPoint(FormationCenter).Location;
					else if (FormationCenter.bIsNavigationPointLite)
						UnitFCLoc = NavigationPointLite(FormationCenter).Location;

					distance = VSize(OtherUnitFCLoc- UnitFCLoc);

					if ((distance < FormationRadius) || (distance < OtherUnit.FormationRadius))
					{
						NumMembersInRadius = NumMembers + OtherUnit.NumMembers;
						FormationRadius = MinFormationRadiusCombine + (NumMembersInRadius * FormationRadiusMemberScaleCombine);
					}
				}
			}
		}

		CalculateDummyThreat( navPoint );
		
		if( MyUnitController != None )
		{
			MyUnitController.NotifyFormationCenterChange(NumMembersInRadius);
		}

		// notify any attached subunits that the formation center has changed...
		for ( i = 0; i < MAX_SUBUNITS; ++i )
		{
			if ( (SubUnits[i] != None) && SubUnits[i].IsAttachedToSuperUnit() )
			{
				if (SubUnits[i].MyUnitController != None)
				{
					SubUnits[i].MyUnitController.NotifyFormationCenterChange(NumMembersInRadius);
				}
			}
		}
	}
}

//---------------------------------------------------------
//	ExpandFormationRadius
//---------------------------------------------------------
function bool ExpandFormationRadius()
{
	LogSelective( "ExpandFormationRadius()." );

	if ( FormationRadius >= MaxFormationRadius )
	{
		LogSelective( "ExpandFormationRadius(): FormationRadius "$FormationRadius$" is already maxed out.  Returning false." );
		return false;
	}
	else
	{		
		FormationRadius = Clamp( FormationRadius + FORMCExpansionSize, 0, MaxFormationRadius );
		LogSelective( "ExpandFormationRadius(): FormationRadius has been expanded to "$FormationRadius$"." );
		MyUnitController.NotifyFormationRadiusIncreased();
		return true;
	}
}

//---------------------------------------------------------
//	SetFormationDirection
//---------------------------------------------------------
function SetFormationDirection(int FormationDir)
{
	PreviousFormationYaw = FormationYaw;  // save the current direction as previous direction
	FormationYaw = FormationDir;
}

//---------------------------------------------------------
//	SetTargetUnit
//---------------------------------------------------------
simulated function SetTargetUnit( Unit targetUnit )
{
	local int i;

	if (Role < ROLE_Authority)
	{
		ClientSetTargetUnit_Hack( targetUnit );
		return;
	}

	if ( AssignedTargetUnit != None && targetUnit == None )
	{
		AssignedTargetUnit.NotifyUnTargetedBy( Self );

		for( i = 0; i < NumMembers; ++i )
		{
			if ( Members[ i ].Controller.IsA('gbxAIController'))
				gbxAIController( Members[ i ].Controller ).NotifyTargetOrderRemoved();
		}
	}

	AssignedTargetUnit = targetUnit;
	TargetOrderTime = Level.TimeSeconds;
}

simulated function ClientSetTargetUnit_Hack( Unit targetUnit )
{
	local gbxPlayerController PC;
	
	if ( Role < ROLE_Authority )
	{
		PC = GetControllingPlayerController();
		if ( PC != None && PC.GameReplicationInfo.GameType == GT_SKIRMISH )
		{
			if ( AssignedTargetUnit != None && targetUnit == None )
			{
				AssignedTargetUnit.NotifyUnTargetedBy( Self );
			}

			AssignedTargetUnit = targetUnit;
			TargetOrderTime = Level.TimeSeconds;
		}
	}
}


simulated function SetTargetOrderIcon( InWorldOrderIconBase NewOrderIcon )
{
	TargetOrderIcon = NewOrderIcon; 
	if ( TargetOrderIcon != None )
	{
		if ( AssignedTargetUnit != None )
		{
			AssignedTargetUnit.NotifyTargetedBy( Self );
		}
	}	
	else
	{
		if (AssignedTargetUnit!=None)
		{
			AssignedTargetUnit.NotifyUnTargetedBy(Self);
		}
	}
}

simulated function NotifyTargetedBy( Unit TargetingUnit )
{
	if (MyInWorldIcon != None)
	{
		MyInWorldIcon.setTargeted(TargetingUnit);
/*		if (TargetingUnit.bAssaultingTargetUnit)
			MyInWorldIcon.bUnderAssault=true;
		else
			MyInWorldIcon.bUnderAssault=false;
*/	
	}
}

simulated function NotifyUnTargetedBy( Unit TargetingUnit )
{
	if (MyInWorldIcon != None)
	{
		MyInWorldIcon.setUntargeted(TargetingUnit);
	}
}


//---------------------------------------------------------
//	FindMember
//---------------------------------------------------------
function int FindMember( gbxPawn possibleMember )
{
	local int i;
	for( i = 0; i < NumMembers; ++i )
	{
		if( Members[ i ] == possibleMember )
		{
			return i;
		}
	}
	return -1;
}

//---------------------------------------------------------
//	IsPawnWithinUnit
//---------------------------------------------------------
simulated function bool IsPawnWithinUnit( gbxPawn possibleSubordinate )
{
	// Returns true if the given pawn is within this unit or a subunit.

	local int i;
	for( i = 0; i < NumMembers; ++i )
	{
		if( (Members[ i ] == possibleSubordinate) || (Members[ i ].ContainsPawn(possibleSubordinate)) )
		{
			return true;
		}
	}

	for( i = 0; i < NumSubUnits; ++i )
	{
		if( SubUnits[ i ] != None && SubUnits[ i ].IsPawnWithinUnit( possibleSubordinate ))
		{
			return true;
		}
	}

	return false;
}

//---------------------------------------------------------
//	IsSubUnit
//---------------------------------------------------------
simulated function bool IsSubUnit( Unit aUnit )
{
	local int i;

	if( aUnit == None )
	{
		return false;
	}

	if( NumSubUnits > MAX_SUBUNITS )
	{
		Warn( "WARNING: " $ class $ ".IsSubUnit( " $ aUnit $ " ) failed: too many sub-units." );
	}

	for( i = 0; i < NumSubUnits; ++i )
	{
		if( SubUnits[ i ] == aUnit )
		{
			return true;
		}
		else if( SubUnits[ i ] != None && SubUnits[ i ].IsSubUnit( aUnit ))
		{
			return true;
		}
	}

	return false;
}

//---------------------------------------------------------
//	AddSubUnit
//---------------------------------------------------------
function AddSubUnit( Unit subUnit )
{
	if( NumSubUnits >= MAX_SUBUNITS )
	{
		Warn( "WARNING: " $ class $ ".AddSubUnit( " $ subUnit $ " ) failed: too many sub-units." );
	}
	else
	{
		SubUnits[ NumSubUnits ] = subUnit;
		++NumSubUnits;

		subUnit.SuperUnit = self;
		Awaken();
	}
}

//---------------------------------------------------------
//	RemoveSubUnit
//---------------------------------------------------------
function RemoveSubUnit( Unit subUnit )
{
	local int i;
	local bool bCopyDown;
	local gbxPlayerController PC;

	bCopyDown = false;

	PC = GetControllingPlayerController();

	for( i = 0; i < NumSubUnits; ++i )
	{
		if( SubUnits[ i ] == subUnit )
		{
			bCopyDown = true;
			SubUnits[ i ].SuperUnit = None;
			SubUnits[ i ] = None;

			PC.ClientSubUnitRemoved(i);

			// Adjust the player's addressee unit if necessary
			if( PC != None && PC.iAddresseeUnit > 0 && PC.iAddresseeUnit >= i )
				--PC.iAddresseeUnit;
		}
		else if( bCopyDown )
		{
			SubUnits[ i - 1 ] = SubUnits[ i ];
			SubUnits[ i ] = None;
		}
	}

	if( bCopyDown )
	{
		// The removal did actually take place.
		--NumSubUnits;
	}

	if( NumSubUnits == 0 && NumMembers == 0 )
	{
		GoToSleep();
	}
}

//---------------------------------------------------------
//	MoveMembersFromUnit
//---------------------------------------------------------
function MoveMembersFromUnit( Unit otherUnit, optional int nMembersToMove, optional bool bSkipLeader )
{
	local int i;

	// Moves nMembersToMove (0 means "all") from otherUnit to this unit, except the leader if requested.

	for( i = 0; i < otherUnit.NumMembers; ++i )
	{
		if( !bSkipLeader || otherUnit.Members[ i ] != otherUnit.Leader )
		{
			AddMember( otherUnit.Members[ i ] );
			otherUnit.RemoveMemberFromArray( i );
			--i;
			--nMembersToMove;

			if( nMembersToMove == 0 )
			{
				break;
			}
		}
	}
}

//---------------------------------------------------------
//	PromoteSubUnit
//---------------------------------------------------------
function PromoteSubUnit( int iSubUnit )
{
	// Move the index-specified subunit up into the members list and get rid of the unit.

	SubUnits[ iSubUnit ].PromoteAllSubUnits();
	MoveMembersFromUnit( SubUnits[ iSubUnit ],, false );
	RemoveSubUnit( SubUnits[ iSubUnit ] );
}

//---------------------------------------------------------
//	PromoteAllSubUnits
//---------------------------------------------------------
function PromoteAllSubUnits()
{
	// Recursively moves the members of all sub-units into this unit.

	local int i;

	for( i = 0; i < NumSubUnits; ++i )
	{
		SubUnits[ i ].PromoteAllSubUnits();
		MoveMembersFromUnit( SubUnits[ i ],, false );
		RemoveSubUnit( SubUnits[ i ] );
	}
}

//---------------------------------------------------------
//	DemoteMembersToNewSubUnit
//---------------------------------------------------------
function DemoteMembersToNewSubUnit()
{
	// Remove all members except the leader to a newly created sub unit.

	local Unit newSubUnit;

	if( NumSubUnits >= MAX_SUBUNITS )
	{
		Log( "WARNING: " $ class $ ".DemoteMembersToNewSubUnit() failed: too many sub-units." );
	}
	else
	{
		newSubUnit = Spawn( NormalSubUnitClass );

		newSubUnit.MoveMembersFromUnit( Self,, true );

		AddSubUnit( newSubUnit );
	}
}

//---------------------------------------------------------
//	TacticalSplit
//---------------------------------------------------------
function TacticalSplit( optional bool bSkipLeader )
{
	// Split this unit into sub-teams for tactical purposes.
	// Derived classes will no doubt override this function for greater tactical intelligence.

	// Arbitrarily put 30% (no less than 1 member) of the members into one sub unit,
	// 70% (no less than 1 member) into the other.

	local int nMembers, nMembersTeamA, nMembersTeamB;
	local Unit teamA, teamB;

	nMembers = NumMembers;
	if( bSkipLeader )
	{
		--nMembers;
	}

	// Can't do the split unless this unit has no subunits, and has enough members.
	if( NumSubUnits == 0 && nMembers >= 2 )
	{
		nMembersTeamA = Max( int( nMembers * 0.3 ), 1 );
		nMembersTeamB = Max( int( nMembers * 0.7 ), 1 );

		teamA = Spawn( NormalSubUnitClass );
		teamB = Spawn( NormalSubUnitClass );

		teamA.MoveMembersFromUnit( Self, nMembersTeamA, bSkipLeader );
		teamB.MoveMembersFromUnit( Self, nMembersTeamB, bSkipLeader );

		AddSubUnit( teamA );
		AddSubUnit( teamB );
	}
}

//---------------------------------------------------------
//	GetUnitCentroid
//---------------------------------------------------------
simulated function vector GetUnitCentroid()
{
	local Vector vecCentroid;	

	vecCentroid = UnitCentroid;

	if ((Role > ROLE_None) && (Role < ROLE_Authority))
	{
		if (m_flNextClientRecalcTime < Level.TimeSeconds)
		{
			//SDJ 05/15/2004: This is the only way a client recalculates a unit's centroid.
			CalculateUnitCentroid();
			m_flNextClientRecalcTime = Level.TimeSeconds + CLIENT_CENTROID_CALC_INTERVAL;
		}
	}
	
	return vecCentroid;
}

//---------------------------------------------------------
//	CalculateUnitCentroid
//---------------------------------------------------------
simulated function int CalculateUnitCentroid()
{
	local int i, totalWeight;
	local vector newUnitCentroid;

	totalWeight = 0;

	// Find subunit centroids.
	for( i = 0; i < NumSubUnits; ++i )
	{
		if( SubUnits[ i ] == None )
		{
			continue;
		}

		totalWeight += SubUnits[ i ].CalculateUnitCentroid();
		newUnitCentroid += SubUnits[ i ].GetUnitCentroid();
	}

	// Add member positions.
	for( i = 0; i < NumMembers; ++i )
	{
		if( Members[ i ] == None )
		{
			continue;
		}

		newUnitCentroid += Members[ i ].GetLocationAsIfStanding();
		++totalWeight;
	}

	if( totalWeight > 0 )
	{
		// Only update the unit centroid iff there are some members. Otherwise leave it where it was.
		newUnitCentroid /= totalWeight;
		UnitCentroid = newUnitCentroid;
	}

	return totalWeight;
}

//---------------------------------------------------------
//	GetUnitLeaderPosition
//---------------------------------------------------------
function vector GetUnitLeaderPosition()
{
	if( Leader != None )
	{
		return Leader.Location;
	}
	else
	{
		Log( name $ ".GetUnitLeaderPosition() called when Leader == None.", 'Unit' );
		return vect(0,0,0);
	}
}

//---------------------------------------------------------
//	PossessedBy
//---------------------------------------------------------
function PossessedBy( UnitController aUnitController )
{
	MyUnitController = aUnitController;
}

//---------------------------------------------------------
//	Destroyed
//---------------------------------------------------------
function Destroyed()
{
	local Controller C;
	local PlayerController PC;
	local gbxHUD myHUD;

	// remove this inspector from all HUDs (could be split screen on Xbox)...
	for ( C=Level.ControllerList; C!=None; C=C.NextController )
	{
		PC = PlayerController(C);
		if (PC != None)
		{
			myHUD = gbxHUD(PC.myHUD);

			if (myHUD != None)
			{
				MyHUD.RemoveInspector(self);
			}
		}
	}

	NotifyOrderTargetActors.Length = 0;
	NotifyOrderAssaultActors.Length = 0;
	NotifyOrderFallInActors.Length = 0;

	if( MyUnitController != None )
	{
		MyUnitController.Destroy();
	}

	if( MyInWorldIcon != None )
	{
		MyInWorldIcon.HideAndDestroy();
	}

	if( TargetOrderIcon != None )
	{
		TargetOrderIcon.HideAndDestroy();
	}

	Super.Destroyed();
}

//---------------------------------------------------------
//	ReceiveGBXMessage
//---------------------------------------------------------
function bool ReceiveGBXMessage( gbxMessage msg )
{
	local gbxMessageUnitMove move;
	local gbxMessageUnitTarget target;
	local Unit aUnit;

	move = gbxMessageUnitMove( msg );

	if( move != None )
	{
		OrderMove( move.MoveLocation );
	}
	else
	{
		target = gbxMessageUnitTarget( msg );
		if( target != None )
		{
			// Find the unit specified by the message.
			foreach DynamicActors( class'Unit', aUnit, target.TargetUnitTag )
			{
				break;
			}

			OrderTarget( aUnit );
		}
	}

	return false;	// Not storing this message away.
}

//---------------------------------------------------------
//	GetUnitEffectiveness
//---------------------------------------------------------
simulated function int GetUnitEffectiveness()
{
	local int	nHealth, nMemberHealth, i;

	if ((NumMembers <= 0) || (bMaxUnitCount == 0))
		return 0;

	nHealth = 0;
	for( i = 0; i < NumMembers; ++i )
	{
		nMemberHealth = 100.0 * (float(Members[i].Health) / float(Members[i].Default.Health));
		if (nMemberHealth >= 80)
			nHealth += 3;
		else if (nMemberHealth >= 50)
			nHealth += 2;
		else if (nMemberHealth >= 30)
			nHealth += 1;
	}

	nHealth = nHealth / bMaxUnitCount;

	return nHealth;
}

//---------------------------------------------------------
//	PropegateEncumberance
//---------------------------------------------------------
// GBX:PAD: Propegate the encumberance of the slowest unit member to all other unit members.  This will get called when
// any unit member switches weapons, or when a new character is assigned to or removed from the unit.
simulated function PropegateEncumberance()
{
	local int	i;
	local float	flMaxEncumberance;
	local bool	fCanSprint;

	if ((NumMembers <= 0) || (bMaxUnitCount == 0))
		return;

	flMaxEncumberance = 1.0;
	fCanSprint = true;
	for( i = 0; i < NumMembers; ++i )
	{
		if (Members[i].Weapon != None)
		{
			if (Members[i].Weapon.m_flEncumberance < flMaxEncumberance)
				flMaxEncumberance = Members[i].Weapon.m_flEncumberance;
		
			if (fCanSprint && (Members[i].Weapon.m_fCanSprint == false))
				fCanSprint = false;
		}
	}

	for( i = 0; i < NumMembers; ++i )
	{
		Members[i].m_flEncumberance = flMaxEncumberance;
		Members[i].m_fCanSprint = fCanSprint;
	}
}

//---------------------------------------------------------
//	MemberGainedMachineGun
//---------------------------------------------------------
function MemberGainedMachineGun( gbxPawn Member )
{
	NumMachineGunsInUnit++;
}

//---------------------------------------------------------
//	MemberLostMachineGun
//---------------------------------------------------------
function MemberLostMachineGun( gbxPawn Member )
{
	NumMachineGunsInUnit--;
}

//---------------------------------------------------------
//	HasVehicles
//---------------------------------------------------------
simulated function bool HasVehicles()
{
	local int i;

	for( i = 0; i < NumMembers; ++i )
	{
		if( Members[ i ].IsA( 'gbxSVehicle' ))
		{
			return true;
		}
	}

	return false;
}

//---------------------------------------------------------
//	HasMachineGun
//---------------------------------------------------------
simulated function bool HasMachineGun()
{
	return ( NumMachineGunsInUnit > 0 );
}

//---------------------------------------------------------
//	HasMortar
//---------------------------------------------------------
simulated function bool HasMortar()
{
	local int i;

	for( i = 0; i < NumMembers; ++i )
	{
		if( Members[ i ].bIsManningTurret && Members[ i ].Turret.IsMortar() )
		{
			return true;
		}
	}

	return false;
}

//---------------------------------------------------------
//	HasArtillery
//---------------------------------------------------------
simulated function bool HasArtillery()
{
	local int i;

	for( i = 0; i < NumMembers; ++i )
	{
		if( Members[ i ].bIsManningTurret && Members[ i ].Turret.IsAntiTank() ||
			Members[ i ].bIsManningTurret && Members[ i ].Turret.IsAntiAir() ||
			Members[ i ].bIsManningTurret && Members[ i ].Turret.IsMortar() ||
			Members[ i ].bIsManning88 && Members[ i ].Turret.IsPak88() )
		{
			return true;
		}
	}

	return false;
}

//---------------------------------------------------------
//	GetHumanReadableName
//---------------------------------------------------------
simulated function String GetHumanReadableName()
{
	if ( TitleString == "" )
		return Super.GetHumanReadableName();
	return TitleString;
}

//---------------------------------------------------------
//	AllowPawnToJoin
//---------------------------------------------------------
//SDJ 03/12/2004: Interface giving the unit an oportunity to reject a pawn.  Used in MP to limit player's to specific units.
function bool AllowPawnToJoin(Pawn pawn)
{
	return true;
}

//---------------------------------------------------------
//	DoSuppressionGrenade
//---------------------------------------------------------
function DoSuppressionGrenade()
{
	MyUnitController.DoSuppressionGrenade();
}

//---------------------------------------------------------
//	DoGradedSuppressionGrenade
//---------------------------------------------------------
function DoGradedSuppressionGrenade( float Intensity )
{
	MyUnitController.DoGradedSuppressionGrenade( Intensity );
}

//---------------------------------------------------------
//	NotifyGrenadeExploded
//---------------------------------------------------------
function NotifyGrenadeExploded( Pawn Thrower )
{
	if ( MyUnitController != None )
	{
		MyUnitController.NotifyGrenadeExploded( gbxPawn( Thrower ) );
	}
}

//---------------------------------------------------------
//	ClientClearTargetOrderIcon
//---------------------------------------------------------
simulated function ClientClearTargetOrderIcon()
{
	if (Role < ROLE_Authority)
	{
		if( TargetOrderIcon != None )
		{
			TargetOrderIcon.Destroy();
			TargetOrderIcon = None;
		}
	}
}

// For MP hud reinforcement effects 
simulated function ActivateReinforcementsEffect( gbxPlayerController PC )
{
	local MultiplayerUnit mpUnit;
	mpUnit = MultiplayerUnit(self);

	// Make sure we only activate this for the controller who owns this guy
	if ( PC.PlayerReplicationInfo != None )
	{
		if ( (mpUnit.Team == PC.PlayerReplicationInfo.Team.TeamIndex) && 
			 (mpUnit.TeamMemberId == PC.PlayerReplicationInfo.TeamID) )
		{
			// We care about this unit so do what you came to do...	
			// Reset timer
			fReinforcementsEffectTimeRemaining = fReinforcementsEffectDuration;

			// Play sound
			PC.ActivateReinforcementsEffect();
		}
	}
}

simulated function float GetReinforcementsEffectTimeRemaining()
{
	return fReinforcementsEffectTimeRemaining;
}

simulated function float GetReinforcementsEffectDuration()
{
	return fReinforcementsEffectDuration;
}

function bool TryToStealTeammatesNavPoint( gbxPawn aMember, out gbxPawn Teammate, out ActorLite NewNavPoint )
{
	if ( MyUnitController != None )
		return MyUnitController.TryToStealTeammatesNavPoint( aMember, Teammate, NewNavPoint );
	else
		return false;
}

function KillMembers(bool processSubUnits)
{
	local int i;

	if (processSubUnits)
	{
		for( i = NumSubUnits-1; i >= 0; --i )
		{
			if (SubUnits[i] != None)
			{
				SubUnits[i].KillMembers(false);
			}
		}
	}

	// Do it backwards to avoid leaving a guy behind
	for( i = NumMembers-1; i >= 0; --i )
	{
		Members[i].KilledBy(Members[i]);
	}
}

function NotifyTeammatesOfTarget( gbxPawn Sender, gbxPawn Target )
{
	MyUnitController.NotifyTeammatesOfTarget( Sender, Target );
}

function float GetBoldnessModifier()
{
	// TBD: If any of our members have an MG42 or similar machine gun, this causes them to feel "bolder," and less suppressible.
	if ( HasMachineGun() )
		return MachineGunBoldnessMultiplier;
	else
		return 1.0;
}

function SpawnPerceptionPlayerHit( gbxPawn PlayerPawn )
{
	if ( MyUnitController != None )
		MyUnitController.SpawnPerceptionPlayerHit( PlayerPawn );
}

function SpawnPerceptionPlayerWarningShot( gbxPawn PlayerPawn )
{
	if ( MyUnitController != None )
		MyUnitController.SpawnPerceptionPlayerWarningShot( PlayerPawn );
}

simulated function UnitReplicationInfo GetUnitReplicationInfo()
{
	return None;
}

simulated event string GetUnitTypeName()
{
	return class'UnitTypeInfo'.Static.GetUnitTypeName( UnitType );
}

function SetFearCost( gbxPawn Member, int FearCostIndex )
{
	If ( MyUnitController != None )
		MyUnitController.SetFearCost( Member, FearCostIndex );
}

function AddNotifyOrderTarget(Actor Other)
{
	NotifyOrderTargetActors.Length = NotifyOrderTargetActors.Length + 1;

	NotifyOrderTargetActors[NotifyOrderTargetActors.Length - 1] = Other;
}

function RemoveNotifyOrderTarget(Actor Other)
{
	local int i;

	// find this Actor in the list and remove it...
	for (i = 0; i < NotifyOrderTargetActors.Length; i++)
	{
		if (NotifyOrderTargetActors[i] == Other)
		{
			NotifyOrderTargetActors.Remove(i, 1);
		}
	}
}

function AddNotifyOrderAssault(Actor Other)
{
	NotifyOrderAssaultActors.Length = NotifyOrderAssaultActors.Length + 1;

	NotifyOrderAssaultActors[NotifyOrderAssaultActors.Length - 1] = Other;
}

function RemoveNotifyOrderAssault(Actor Other)
{
	local int i;

	// find this Actor in the list and remove it...
	for (i = 0; i < NotifyOrderAssaultActors.Length; i++)
	{
		if (NotifyOrderAssaultActors[i] == Other)
		{
			NotifyOrderAssaultActors.Remove(i, 1);
		}
	}
}

function AddNotifyOrderFallIn(Actor Other)
{
	NotifyOrderFallInActors.Length = NotifyOrderFallInActors.Length + 1;

	NotifyOrderFallInActors[NotifyOrderFallInActors.Length - 1] = Other;
}

function RemoveNotifyOrderFallIn(Actor Other)
{
	local int i;

	// find this Actor in the list and remove it...
	for (i = 0; i < NotifyOrderFallInActors.Length; i++)
	{
		if (NotifyOrderFallInActors[i] == Other)
		{
			NotifyOrderFallInActors.Remove(i, 1);
		}
	}
}


//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	bHidden=true
	bStatic=false
	bBlockNonZeroExtentTraces=false
	bBlockZeroExtentTraces=false
	bHardAttach=true
	Texture=Texture'Engine.S_Unit'
	DrawScale=1
	
	NumMembers=0

	NumSubUnits=0
	NormalSubUnitClass=class'Unit'

	MyInWorldIconClass="gbxBase.InWorldUnitIcon"

	FormationType=Formation_Wedge
	FormationRadius=700.0
	MinFormationRadius=400.0  // miniumum size of FormationRadius
	FormationRadiusMemberScale=50.0  // amount to add to MinFormationRadius per unit member (min + X*scale)
	MinFormationRadiusCombine=500.0  // miniumum size of FormationRadius when near another unit
	FormationRadiusMemberScaleCombine=100.0  // amount to add to min per unit member when near another unit
	FORMCExpansionSize=300.0
	MaxFormationRadius=1000.0

	bAttachedToSuperUnit=false
	bDontRemoveEmptyUnit=false

	TooFarFromSuperUnitDist=1100

	MyInWorldIconBaseColor=(R=255,B=0,G=0,A=192)

	bMaxUnitCount = 0; //SDJ 05/15/2004: Assigning to MAX_MEMBERS doesn't seem to work?

	RemainHereCloseEnoughDist=40

	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy

	myInspectorClass=class'gbxInspectorUnit'
	m_flNextClientRecalcTime=0
	fReinforcementsEffectTimeRemaining = 0.0
	fReinforcementsEffectDuration = 1.0
	iReplicatedReinforcements=0
	iLastReplicatedReinforcements=0

	MachineGunBoldnessMultiplier=0.3
	
	bSkipActorPropertyReplication=true
	bOnlyDirtyReplication=true

	Title=UnitTitleNone	
}
