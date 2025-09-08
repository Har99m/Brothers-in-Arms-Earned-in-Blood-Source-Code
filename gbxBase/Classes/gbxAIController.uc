class gbxAIController extends AIController
	abstract
	native;


var ActorLite LastVantagePoint;
var float MaxImpactDistance;

struct native export SeePawnStruct
{
	var Pawn Other;
	var float TimeLastSeen;
};

const SEEPAWNMAX = 12;
var SeePawnStruct SeePawnArray[SEEPAWNMAX];  // list of Pawns who I've seen recently

function PostBeginPlay()
{
	Super.PostBeginPlay();
	InitializeEvents();	
}

// Call this function after Possess().
function StartJob( optional EJobType NewJob );

function bool ApproveFlinchRequest()
{
	// Override me.
	return true;
}

function NotifyTargetOrder(Unit targetUnit) {}
function NotifyTargetOrderRemoved() {}
function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags ) {}
function BecomingLeader( Unit ledUnit ) {}
function SetAssignedTarget( Unit newAssignedTarget ) {}
function SetAssignedDestination( Vector newAssignedDestination ) {}
function NewTargetForSpotter( gbxPawn NewTarget ) {}
function BreakOutWholeCrew( optional Pawn InstigatedBy ) {}
function BreakOutJustMe( optional Pawn InstigatedBy ) {}

function bool CanCrewTurret( TurretWeapon TheTurret )
{
	// Override me.
	return true;
}

function GrenadeTossCallBack() {}
function GrenadeTossFromGroundCallBack() {}
function PickupGrenadeFromGroundCallBack() {}

native function InitializeEvents();		// GBX:naj - necessary to register events properly.
native function bool CanSeeOrSuppress( Pawn Other, out Vector SeeLocation, out int bIsHeadShot, out Vector SuppressLocation, out Vector FailLoc, optional int Posture );
native function bool CanSeeOrSuppressFromPoint( Pawn Other, Vector FromLocation, out Vector SeeLocation, out int bIsHeadShot, out Vector SuppressLocation, out Vector FailLoc, optional int Posture );
native function bool HasLineOfSightToNode( ActorLite FromNode, ActorLite ToNode );

function ConsiderPossibleEnemy( Pawn possibleEnemy ) {}

event bool GetLastVantagePoint( out ActorLite VantagePoint )
{
	if ( LastVantagePoint != None )
	{
		VantagePoint = LastVantagePoint;
		return true;
	}
	else
		return false;
}

function CleanUpGrenade( gbxExplosive aGrenade ) {}

function ActorLite GetCoverPoint()
{
	return None;
}

event NavigationPointStolen(ActorLite NavPoint) {}
event VantagePointStolen(ActorLite NavPoint) {}
event CoverPointStolen(ActorLite NavPoint) {}

function NotifyMeleeAnimFinished() {}

function Approaching(Actor Other, Vector OtherMovementDirection) {}

function SetPawnToWatch( Name APawnToWatch );

event bool IsCoveredAtThisNode( ActorLite aNode );

simulated function Unit GetUnit();

simulated function bool GoToDeadGuy( gbxPawn aPawn );

function float GetWeaponReloadRate() { return 1.0; }

function gbxAIController ChangeMind( optional class<gbxAIController> NewMindClass );

function NotifyBeginFiring();
function NotifyStopFiring();
function ReloadTurret();
function NotifyIdleFinished();
function NotifyReloadFinished();
function EnableGrenades( bool bEnabled );
function bool IsFiringFromCover() { return false; }
function DoMeleeLunge();

function bool IsNavigating() { return false; }

function GrenadeHasBeenPlanted(Pawn GrenadePlanter) {}

function NotifyFormationCenterChange();
function NotifyAssaultCommand();

//function SetPlayerAddressingMe( bool bAddressing ) {}

function RespondToPlayerUse() {}
function SetVehicle( gbxSVehicle MyVehicle ) {}  // set the vehicle this pawn is riding in

defaultproperties
{
	MaxImpactDistance=1000.0
}
