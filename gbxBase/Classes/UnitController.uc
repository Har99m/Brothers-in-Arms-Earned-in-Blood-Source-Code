//=============================================================================
// Abstract base class of Unit AI Controllers.  These controllers handle all
// squad-level behavior, which mainly includes the behavior necessary to 
// carry out squad commands (move/target/assault).
//
// Gearbox Software.
//=============================================================================
class UnitController extends Actor
	notplaceable
	native
	abstract;


cpptext
{
	virtual FLOAT GetSuppressionLevelAnalog() { return 0.0f; }
	virtual BYTE GetSuppressionLevel() { return 0; }
	virtual UBOOL IsBerserk() { return 0; }
}

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
struct native KnownEnemyUnitEntry
{
	var Unit	EnemyUnit;
	var float	TimeStamp;
};

var Unit MyUnit;
var array< KnownEnemyUnitEntry > KnownEnemyUnits;

struct native NavPointCacheEntry
{
	var ActorLite		NavPoint;
	var float			DistanceLinear;
	var bool			bCanSeeFormationCenter;
};

var array< NavPointCacheEntry > FormationNavPointCache;

var array< ActorLite > OrderMoveQueue;	// Queue of move orders.
var bool	bLogSelect;
var Name	PawnToWatch;

var() int	FearCostIncrease;
var() float FearCostRadius;
var float	SuppressionSway;		// GBX:naj - (0.0 to 1.0): Power of suppression shots to affect the average suppression direction.
var Vector	AverageSuppressionDir;	// GBX:naj - Keep track of the average direction to the source of our suppression.

replication
{
	reliable if( bNetDirty && (Role==ROLE_Authority) )
        MyUnit;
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
			log( "UNITCONTROLLER: NAJ**** "$Self.Name$" ["$GetStateName()$"]: "$msg, 'naj');
			return;
		}
		else
		if ( PawnToWatch == 'InfantryUSA' && MyUnit.Members[0].IsA( 'InfantryUSA' ) )
		{
			log( "UNITCONTROLLER: NAJ**** InfantryUSA ("$Self.Name$") ["$GetStateName()$"]: "$msg, 'naj' );
			return;
		}
		else
		if ( PawnToWatch == 'InfantryGermany' && MyUnit.Members[0].IsA( 'InfantryGermany' ) )
		{
			log( "UNITCONTROLLER: NAJ**** InfantryGermany ("$Self.Name$") ["$GetStateName()$"]: "$msg, 'naj' );
			return;
		}

		nMembers = MyUnit.NumMembers;
		for( i = 0; i < nMembers; ++i )
		{			
			if ( PawnToWatch == MyUnit.Members[ i ].Name )
			{
				log( "UNITCONTROLLER: NAJ**** "$MyUnit.Members[ i ].Name$" ["$GetStateName()$"]: "$msg, 'naj');
				return;
			}			
		}
	}
}

//---------------------------------------------------------
//	Possess
//---------------------------------------------------------
function Possess( Unit aUnit )
{
	// Unpossess my current unit.
	if( MyUnit != None )
	{
		MyUnit.PossessedBy( None );
	}

	if( aUnit != None )
	{
		// Let the unit's old controller know to let go.
		if( aUnit.MyUnitController != None )
		{
			aUnit.MyUnitController.Possess( None );
		}

		// Possess the new unit.
		aUnit.PossessedBy( Self );
	}

	MyUnit = aUnit;

	// build an initial FormationNavPointCache...
	NotifyFormationCenterChange(1);
}

//---------------------------------------------------------
//	GetSuppressionLevel
//---------------------------------------------------------
// Overridden in UnitControllerAI to provide actual behavior.
function ESuppressionLevel GetSuppressionLevel()
{
	return SL_UNSUPPRESSED;
}

//---------------------------------------------------------
//	GetSuppressionLevelAnalog
//---------------------------------------------------------
// Overridden in UnitControllerAI to provide actual behavior.
function float GetSuppressionLevelAnalog()
{
	return 0.0;
}

function ResetSuppressionLevelAnalog()
{
}
//---------------------------------------------------------
//	GetUnsuppressionDuration
//---------------------------------------------------------
function float GetUnsuppressionDuration()
{
	return 0.0;
}

//---------------------------------------------------------
//	NotifyFormationCenterChange
//---------------------------------------------------------
function NotifyFormationCenterChange( int NumMembersInRadius )
{
}

//---------------------------------------------------------
//	NotifyFormationRadiusIncreased
//---------------------------------------------------------
function NotifyFormationRadiusIncreased()
{
}

//---------------------------------------------------------
//	NotifyTeammatesOfTarget
//---------------------------------------------------------
function NotifyTeammatesOfTarget( gbxPawn Sender, gbxPawn Target )
{
}

//---------------------------------------------------------
//	NotifyStoppingAssault
//---------------------------------------------------------
function NotifyStoppingAssault()
{
}

//---------------------------------------------------------
//	UnitMemberUpdatedTarget
//---------------------------------------------------------
function UnitMemberUpdatedTarget( gbxPawn NewTarget )
{
}

//---------------------------------------------------------
//	RefreshKnownEnemyUnits
//---------------------------------------------------------
function RefreshKnownEnemyUnits()
{
}

//---------------------------------------------------------
//	NotifyMemberAdded
//---------------------------------------------------------
function NotifyMemberAdded( gbxPawn newMember )
{
}

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// COMMAND ////////////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////

//---------------------------------------------------------
//	BreakRelaxation
//---------------------------------------------------------
function BreakRelaxation() {}

//---------------------------------------------------------
//	OrderMove
//---------------------------------------------------------
function OrderMove( ActorLite FORMC, optional bool bAddToQueue )
{
	LogSelective( "OrderMove: FORMC=="$FORMC );

	if( FORMC == None )
	{
		return;
	}

	//Log( Self $ ".OrderMove( " $ FORMC $ ", " $ bAddToQueue $ " )", 'jmw' );

	if( !bAddToQueue )
	{
		// Just execute the move immediately.

		// Empty the move order queue, if it isn't already empty.
		OrderMoveQueue.Length = 0;

		ExecuteMove( FORMC );
	}
	else
	{
		AddMoveToQueue( FORMC );
	}
}

//---------------------------------------------------------
//	AddMoveToQueue
//---------------------------------------------------------
function AddMoveToQueue( ActorLite FORMC )
{
	if( FORMC == None )
	{
		return;
	}

	OrderMoveQueue.Length = OrderMoveQueue.Length + 1;
	OrderMoveQueue[ OrderMoveQueue.Length - 1 ] = FORMC;
}

//---------------------------------------------------------
//	IsCurrentMoveComplete
//---------------------------------------------------------
function bool IsCurrentMoveComplete()
{
	local int i, nMembers, nMembersCloseToFORMC;
	local float memberDistFromFORMC;
	local gbxPawn aPawn;

	nMembers = MyUnit.NumMembers;

	nMembersCloseToFORMC = 0;

	for( i = 0; i < nMembers; ++i )
	{
		// Is this member already at his chosen navpoint within the FORM?
		aPawn = MyUnit.Members[i];

		if (MyUnit.FormationCenter.bIsNavigationPoint)
		{
			memberDistFromFORMC = VSizeSquared( aPawn.Location - NavigationPoint( MyUnit.FormationCenter ).Location);
		}
		else if (MyUnit.FormationCenter.bIsNavigationPointLite)
		{
			memberDistFromFORMC = VSizeSquared( aPawn.Location - NavigationPointLite( MyUnit.FormationCenter ).Location);
		}

		if( memberDistFromFORMC <= MyUnit.FormationRadius * MyUnit.FormationRadius * 4 )
		{
			++nMembersCloseToFORMC;
		}
	}

	// Are at least half of the members close to the FORMC?
	return float( nMembersCloseToFORMC ) / nMembers >= 0.5;
}

//---------------------------------------------------------
//	ExecuteQueuedMove
//---------------------------------------------------------
function ExecuteQueuedMove()
{
	if( OrderMoveQueue.Length > 0 )
	{
		ExecuteMove( OrderMoveQueue[ 0 ] );
	}
}

//---------------------------------------------------------
//	UpdateMoveOrderQueue
//---------------------------------------------------------
function UpdateMoveOrderQueue()
{
	// Maintain the move order queue.	// TODO this doesn't really need to be called every tick, but the timer interval of 1 second is too slow a response time. Needs somewhere in between.
	// If there is a move queued up and the current move is essentially "done" (as defined by IsCurrentMoveComplete()), then execute the next queued move order.
	if( OrderMoveQueue.Length > 0 && IsCurrentMoveComplete() )
	{
		if( MyUnit.FormationCenter == OrderMoveQueue[ 0 ] )
		{
			OrderMoveQueue.Remove( 0, 1 );		// Pop the existing move order.
		}
		ExecuteQueuedMove();
	}
}

//---------------------------------------------------------
//	ExecuteMove
//---------------------------------------------------------
function ExecuteMove( ActorLite FORMC )
{
//	Log( Self $ ".ExecuteMove( " $ FORMC $ " )", 'jmw' );
}

//---------------------------------------------------------
//	OrderTarget
//---------------------------------------------------------
function OrderTarget( Unit targetUnit )
{
}

//---------------------------------------------------------
//	OrderAssault
//---------------------------------------------------------
function OrderAssault( Unit targetUnit )
{
}

//---------------------------------------------------------
//	DebugFinishAssault
//---------------------------------------------------------
function DebugFinishAssault();	// Debug; remove when Assault logic is complete.

//---------------------------------------------------------
//	OrderFallIn
//---------------------------------------------------------
function OrderFallIn()
{
}

//---------------------------------------------------------
//	OrderAllFallIn
//---------------------------------------------------------
function OrderAllFallIn()
{
}

function bool ShouldAttachToSuperUnit()
{
	// ShouldAttachToSuperUnit is called by Unit.AttachAllSubUnits(), give the UnitController a chance to prevent this (player's riding on tank)
	return true;
}

//---------------------------------------------------------
//	OrderManTurret
//---------------------------------------------------------
function OrderManTurret( TurretWeapon Turret )
{
	// GBX:naj - This feature will probably not make it into the game.
}

//---------------------------------------------------------
//	IsUnitKnown
//---------------------------------------------------------
function bool IsUnitKnown( Unit TestUnit )
{
	return false;
}

//---------------------------------------------------------
//	IsUnitTargettedByAlly
//---------------------------------------------------------
function bool IsUnitTargettedByAlly( Unit TestUnit )
{
	return false;
}

//---------------------------------------------------------
//	IsAnyGrenadeAttackAllowed
//---------------------------------------------------------
function bool IsAnyGrenadeAttackAllowed()
{
	return false;
}

//---------------------------------------------------------
//	MemberThrowingGrenade
//---------------------------------------------------------
function MemberThrowingGrenade( gbxPawn aMember, bool bIsThrowing );

//---------------------------------------------------------
//	NotifyGrenadeExploded
//---------------------------------------------------------
function NotifyGrenadeExploded( gbxPawn Thrower );

//---------------------------------------------------------
//	IsGrenadeAttackAllowed
//---------------------------------------------------------
// Unit members will ask permission to attack a target with a grenade
function bool IsGrenadeAttackAllowed( Vector AttackLocation )
{
	return false;
}

//---------------------------------------------------------
//	DoSuppressionGrenade
//---------------------------------------------------------
function DoSuppressionGrenade() {}


//---------------------------------------------------------
//	DoFleeTNT
//---------------------------------------------------------
function DoFleeTNT(gbxExplosive Tnt) {}

//---------------------------------------------------------
//	TNTResumeCombat
//---------------------------------------------------------
function TNTResumeCombat(){}

//---------------------------------------------------------
//	DoGradedSuppressionGrenade
//---------------------------------------------------------
function DoGradedSuppressionGrenade( float Intensity ) {}

function bool IsAssaulting( optional Unit AssaultedUnit );
	// Pass AssaultedUnit==None to determine whether any unit is being assaulted by this team.

function NotifyBeingAssaulted( Unit AssaultingUnit );

function bool TryToStealTeammatesNavPoint( gbxPawn aMember, out gbxPawn Teammate, out ActorLite NewNavPoint ) { return false; }

function NotifyMemberDoingOpBurst( gbxPawn aMember );

function bool HasFreeOpBurst() { return false; }

function SpawnPerceptionPlayerHit( gbxPawn PlayerPawn );
function SpawnPerceptionPlayerWarningShot( gbxPawn PlayerPawn );

function bool IsTerrified() { return false; }
function bool PawnIsOnUnitFlank( gbxPawn ThePawn ) { return false; }

event MemberSurprisedByAttacker( gbxPawn instigator, gbxPawn Notifier );


native function SetFearCost( gbxPawn Member, int FearCostIndex );

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	bHidden=true
	bStatic=false
	
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy

	FearCostIncrease=800.0
	FearCostRadius=300.0
}
