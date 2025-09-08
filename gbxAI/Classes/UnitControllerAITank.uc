//=============================================================================
// Tank Unit AI Controller.  Handles all squad-level AI behavior, which mainly 
// includes the behavior necessary to carry out squad commands (move/target/assault).
//
// Author: Jeff Broome, Gearbox Software.
//=============================================================================
class UnitControllerAITank extends UnitControllerAI;

var int index;
var float PawnToFCenterDist;
var Tank MyTank;

var()	float	MoveoutGestureThreshold;		// Moveout sound and animation will not play if movement order is less than this many units
var()	name	MoveoutGestureSpeech;

var()	float	AssaultHardTargetDistance;  // the ideal distance to be from a 'hard' target (tank or other anti-tank weapon)
var()	float	AssaultSoftTargetDistance;  // the ideal distance to be from a 'soft' target (soft targets = infantry)
var()	float	AssaultDestinationReEvaluateTime;  // how often do we re-evaluate the assault destination location
var()	float	AssaultDestinationReadjustDistance;  // maximum distance re-evaluated NavPoint can be from original assault destination location
var()	bool	bHasSetSuperUnitFormationCenter;
var()	float	IdealAssaultDistance;		// the current ideal distance to be from an assaulted target
var()	float	fCheckAssaultDestTime;

var ActorLite MyAssaultDestination;


simulated function PostBeginPlay()
{
	Super.PostBeginPlay();

	fCheckAssaultDestTime = 0.0f;
}

simulated function Timer()
{
	local int iMyMember;

	Super.Timer();

	if (MyUnit.bAssaultingTargetUnit)
	{
		if (!MyUnit.HasTargetOrder())  // are all members of the Assaulting unit dead?
		{
			Log(name $ ".Timer() - Assaulted Unit is dead, setting FormationCenter to current location...", 'Tank');

			MyUnit.bAssaultingTargetUnit = false;

			// if not assaulting anymore (i.e. assaulted unit is dead), stop where we are...
			MyUnit.FormationCenter = GetNearestNavpoint( MyTank.Location, -1.0f, false, true );

			Log(name $ ".Timer() - new FormationCenter is " $ MyUnit.FormationCenter, 'Tank');

			// MyUnit.OrderMove( MyUnit.FormationCenter );  // NO!!! Don't actually, move, just do same stuff as Unit.OrderMove()...

			if ( MyUnit.TargetOrderIcon != None )
			{
				MyUnit.TargetOrderIcon.Destroy();
				MyUnit.SetTargetOrderIcon( None );
			}

			for( iMyMember = 0; iMyMember < MyUnit.NumMembers; ++iMyMember )
			{
				if ( MyUnit.Members[ iMyMember ].Controller.IsA('TankController') )
				{
					TankController(MyUnit.Members[ iMyMember ].Controller).StopNavigating();
				}
			}
		}
	}
}

function DisableTankControllerPauseMovement()
{
	local int iMyMember;

	for( iMyMember = 0; iMyMember < MyUnit.NumMembers; ++iMyMember )
	{
		if ( MyUnit.Members[ iMyMember ].Controller.IsA('TankController') )
		{
			TankController(MyUnit.Members[ iMyMember ].Controller).bPauseMovement = false;
			TankController(MyUnit.Members[ iMyMember ].Controller).fPauseMovementCheckTime = Level.TimeSeconds + 10.0f;
		}
	}
}

function ExecuteMove( ActorLite FORMC )
{
	local int iMyMember;

	// when OrderMove given while Tank has an Enemy, prevent tank from pausing while
	// on the way to the ordered destination (tank will normally pause to face his target)
	for( iMyMember = 0; iMyMember < MyUnit.NumMembers; ++iMyMember )
	{
		if ( MyUnit.Members[ iMyMember ].Controller.IsA('TankController') )
		{
			// if this tank controller is given a move order while it has an enemy...
			if ( TankController(MyUnit.Members[ iMyMember ].Controller).TankHasEnemy() )
			{
				// don't pause anywhere while navigating towards the destination
				TankController(MyUnit.Members[ iMyMember ].Controller).bDontPause = true;
			}
		}
	}

	MyUnit.SetTargetUnit( None );
	MyUnit.SetFormationCenter( FORMC );
}

//---------------------------------------------------------
//	OrderTarget
//---------------------------------------------------------
function OrderTarget( Unit targetUnit )
{
	local int iMyMember, iTargetMember;

	Super.OrderTarget(targetUnit);

	// We have to do the same sort of loop that Unit SetTargetUnit() does, but call ConsiderPossibleEnemy
	// instead of SeePlayer, because in the Mind, SeePlayer immediately adds target to the queue, in Tank
	// Controller, SeePlayer will filter the Pawn based on whether the Turret can currently see that Pawn.
	for( iMyMember = 0; iMyMember < MyUnit.NumMembers; ++iMyMember )
	{
		for( iTargetMember = 0; iTargetMember < targetUnit.NumMembers; ++iTargetMember )
		{
			if ( MyUnit.Members[ iMyMember ].Controller.IsA('TankController') )
				TankController(MyUnit.Members[ iMyMember ].Controller).ConsiderPossibleEnemy( targetUnit.Members[ iTargetMember ] );
		}
	}
}

//---------------------------------------------------------
//	OrderAssault
//---------------------------------------------------------
function OrderAssault( Unit targetUnit )
{
	local int iMyMember;

	// when OrderAssault given while Tank has an Enemy, prevent tank from pausing while
	// on the way to the assault destination (tank will normally pause to face his target)
	for( iMyMember = 0; iMyMember < MyUnit.NumMembers; ++iMyMember )
	{
		if ( MyUnit.Members[ iMyMember ].Controller.IsA('TankController') )
		{
			// if this tank controller is given an assault order while it has an enemy...
			if (TankController(MyUnit.Members[ iMyMember ].Controller).Enemy != None)
			{
				// don't pause anywhere while navigating towards the destination
				TankController(MyUnit.Members[ iMyMember ].Controller).bDontPause = true;
			}
		}
	}

	Super.OrderAssault( targetUnit );

	GotoState( 'Assaulting' );		
}

function bool IsPlayerRidingOnTank()
{
	local Controller PC;
	local Tank MyTank;
	local float distance;

	PC = Level.GetLocalPlayerController();

	if ((PC != None) && (PC.Pawn != None))
	{
		MyTank = Tank(MyUnit.Leader);

		if (MyTank != None)
		{
			distance = VSizeIgnoreZ(PC.Pawn.Location - MyTank.Location);

			if ((distance < (MyTank.VehicleCollisionRadius * 1.2f)) && (PC.Pawn.Location.Z > MyTank.Location.Z))
				return true;  // player is too close to tank (riding on it?)
		}
	}

	return false;
}

//---------------------------------------------------------
//	OrderFallIn
//---------------------------------------------------------
function OrderFallIn()
{
	DisableTankControllerPauseMovement();

	StopAssault();

	MyUnit.SetTargetUnit( None );
	MyUnit.AttachToSuperUnit();	
}

//---------------------------------------------------------
//	OrderAllFallIn
//---------------------------------------------------------
function OrderAllFallIn()
{
	DisableTankControllerPauseMovement();

	StopAssault();

	MyUnit.SetTargetUnit( None );
	MyUnit.AttachAllSubUnits();
}

function bool ShouldAttachToSuperUnit()
{
	return true;
}

function UpdateToSuperUnitFormationCenterIfNecessary()
{
	if (MyUnit.SuperUnit != None &&
		MyUnit.IsAttachedToSuperUnit() && !IsPlayerRidingOnTank() &&
		!bHasSetSuperUnitFormationCenter)
	{
		MyUnit.SetFormationCenter( MyUnit.SuperUnit.FormationCenter );
		bHasSetSuperUnitFormationCenter = true;
	}
}

function NotifyFormationCenterChange(int NumMembersInRadius)
{
	local bool bIsFORMCTankFriendly;
	local bool bNavTeamCanUse;
	local float distance;
	local gbxPawn Leader;

	if (MyUnit == None)
		return;

	Log(name $ ".NotifyFormationCenterChange() - original FORMC = " $ MyUnit.FormationCenter, 'Tank');

	// each change to the FormationCenter clears this flag, UpdateToSuperUnitFormationCenterIfNecessary() checks this flag and sets it
	bHasSetSuperUnitFormationCenter = false;

	// is this tank attached to a SuperUnit (i.e. is this tank in a "fall-in" state?
	if ((MyUnit.PreviousFormationCenter != None) && MyUnit.IsAttachedToSuperUnit())
	{
		// check if the new formation center is far enough from the old one (so tanks don't keep moving around due to small changes and appear "jittery")
		distance = VSize(GetLocation(MyUnit.PreviousFormationCenter) - GetLocation(MyUnit.FormationCenter));

		if (distance < 1000.0f)  // new formation center not far enough to worry about moving?
		{
			// reset my formation center back to what it was before because Unit has already overridden this...
			MyUnit.FormationCenter = MyUnit.PreviousFormationCenter;
			return;
		}
	}

	Leader = MyUnit.Members[0];

	bIsFORMCTankFriendly = false;

	if (MyUnit.FormationCenter.bIsNavigationPoint)
	{
		bIsFORMCTankFriendly = NavigationPoint(MyUnit.FormationCenter).bTanksCanUse;
		if (NavigationPoint(MyUnit.FormationCenter).TeamNavPoint != NAV_TeamAny)
		{
			if ((Leader.PawnTeam == TEAM_US) &&
				(NavigationPoint(MyUnit.FormationCenter).TeamNavPoint != NAV_TeamUS))
				bNavTeamCanUse = false;
			else if ((Leader.PawnTeam == TEAM_German) &&
					(NavigationPoint(MyUnit.FormationCenter).TeamNavPoint != NAV_TeamGerman))
				bNavTeamCanUse = false;
		}
	}
	else if (MyUnit.FormationCenter.bIsNavigationPointLite)
	{
		bIsFORMCTankFriendly = NavigationPointLite(MyUnit.FormationCenter).bTanksCanUse;
		if (NavigationPointLite(MyUnit.FormationCenter).TeamNavPoint != NAVL_TeamAnyLite)
		{
			if ((Leader.PawnTeam == TEAM_US) &&
				(NavigationPointLite(MyUnit.FormationCenter).TeamNavPoint != NAVL_TeamUSLite))
				bNavTeamCanUse = false;
			else if ((Leader.PawnTeam == TEAM_German) &&
					(NavigationPointLite(MyUnit.FormationCenter).TeamNavPoint != NAVL_TeamGermanLite))
				bNavTeamCanUse = false;
		}
	}

	if (!bIsFORMCTankFriendly || !bNavTeamCanUse)
	{
		if ((MyUnit.Leader != None) && (TankController(MyUnit.Leader.Controller) != None))
		{
			MyUnit.FormationCenter = TankController(MyUnit.Leader.Controller).GetNearestTankFriendlyNavpoint(MyUnit.FormationCenter);
		}
	}

	Super.NotifyFormationCenterChange( NumMembersInRadius );

	GotoState( 'MovingOut' );
}

function ActorLite GetAssaultDestination()
{
	local bool bIsHardTarget;
	local int iTargetMember;
	local ActorLite BestNavPoint;
	local vector UnitFormCLocation;
	local float IdealDistance;
	local float distance;
	local bool bVisible;

	bIsHardTarget = false;

	if (MyUnit.AssignedTargetUnit != None)
	{
		// check if targeted Unit contains any 'hard' targets (tanks, AT weapons, etc.)
		for (iTargetMember = 0; iTargetMember < MyUnit.AssignedTargetUnit.NumMembers; ++iTargetMember)
		{
			if (MyUnit.AssignedTargetUnit.Members[iTargetMember].IsA('Tank'))
			{
				bIsHardTarget = true;
				break;
			}
			else if (gbxWeapon(MyUnit.AssignedTargetUnit.Members[iTargetMember].Weapon) != None)
			{
				if (gbxWeapon(MyUnit.AssignedTargetUnit.Members[iTargetMember].Weapon).bDamagesVehicles)
				{
					bIsHardTarget = true;
					break;
				}
			}
		}

		Log(name $ ".GetAssaultDestination() - bIsHardTarget = " $ bIsHardTarget, 'Tank');

		UnitFormCLocation = GetLocation(MyUnit.AssignedTargetUnit.FormationCenter);

		BestNavPoint = None;

		if ((MyUnit.Leader != None) && (MyUnit.Leader.Controller != None))
		{
			if (bIsHardTarget)
				IdealDistance = AssaultHardTargetDistance;
			else
				IdealDistance = AssaultSoftTargetDistance;

			MyTank = Tank(MyUnit.Leader);

			distance = VSize(UnitFormCLocation - MyTank.Location);

			// if already closer than ideal distance to target...
			if (distance < IdealDistance)
			{
				bVisible = FastTrace(UnitFormCLocation, MyTank.Location, true);  // is target currently visible? (check for VisBlockingVolume)

				if (bVisible)
				{
					Log(name $ ".GetAssaultDestination() - returning None (tank already closer than IdealDistance and target visible)", 'Tank');
					return None;
				}

				IdealDistance = distance;
				Log(name $ ".GetAssaultDestination() - resetting IdealDistance to " $ IdealDistance $ " (tank already closer than IdealDistance, target not visible)", 'Tank');
			}

			IdealAssaultDistance = IdealDistance;

			Log(name $ ".GetAssaultDestination() - IdealDistance = " $ IdealDistance, 'Tank');

			BestNavPoint = TankController(MyUnit.Leader.Controller).GetBestTankDestination(UnitFormCLocation, IdealDistance, 10000.0f);
		}

		Log(name $ ".GetAssaultDestination() - returning " $ BestNavPoint.name, 'Tank');

		return BestNavPoint;
	}
	else
	{
		Log( name $ "<" $ GetStateName() $ ">.GetAssaultDestination() ERROR: called when MyUnit.AssignedTargetUnit == None", 'Unit' );
		return None;
	}
}

//---------------------------------------------------------
//	UpdatePursuit
//---------------------------------------------------------
function UpdatePursuit()
{
	// do nothing here
}

//=========================================================
//	State MovingOut
//=========================================================
state MovingOut
{
//-----------------------------------------
Begin:		// ( state MovingOut )
//-----------------------------------------
	Log(name $ ".state MovingOut() - Begin:", 'Tank');

	// ****************************************************
	// Play any necessary Tank commander animations here!!!
	// ****************************************************

	if (MyUnit.FormationCenter.bIsNavigationPoint)
		PawnToFCenterDist = VSize(MyUnit.Leader.Location - NavigationPoint(MyUnit.FormationCenter).Location);
	else if (MyUnit.FormationCenter.bIsNavigationPointLite)
		PawnToFCenterDist = VSize(MyUnit.Leader.Location - NavigationPointLite(MyUnit.FormationCenter).Location);

	if (PawnToFCenterDist > MoveoutGestureThreshold && !MyUnit.IsAttachedToSuperUnit())
	{
		MyTank = Tank(MyUnit.Leader);
		if ((MyTank != None) && (MyTank.CommanderPawn != None))
		{
			// make sure tank commander isn't buttoned up or dead...
			if ((!MyTank.CommanderPawn.bHatchClosing) && (MyTank.CommanderPawn.Health > 0))
			{
				Level.TheAISpeechManager.PlaySpeech( 
					MyUnit.Leader, 
					MyUnit.SuperUnit.Leader,	// hoping this is the player
					MoveoutGestureSpeech,
					,
					,
					0.0,
					,
					5.0,
					2.0
				);
				MyTank.CommanderPawn.PlayMoveOutAnim();
			}
		}
	}

	for ( index = 0; index < MyUnit.NumMembers; ++index )
	{
		TankController( MyUnit.Members[index].Controller ).NotifyFormationCenterChange();
	}
}


//=========================================================
//	State Assaulting
//=========================================================
state Assaulting
{

//-----------------------------------------
Begin:		// ( state Assaulting )
//-----------------------------------------
	Log(name $ ".state Assaulting() - Begin:", 'Tank');

	// ****************************************************
	// Play any necessary Tank commander animations here!!!
	// ****************************************************

	bAssaultThisTarget = true;

	MyAssaultDestination = GetAssaultDestination();
	Log(name $ ".state Assaulting() - MyAssaultDestination = " $ MyAssaultDestination.name, 'Tank');

	if (MyAssaultDestination != None)
	{
		// This WON'T ever come back because SetFormationCenter will cause NotifyFormationCenter() change to get called which switches to State MovingOut
		MyUnit.SetFormationCenter( MyAssaultDestination );
	}

	GotoState( '' );  // SHOULD NEVER GET HERE!!!
}


defaultproperties
{
	MoveoutGestureThreshold=1024.0
	MoveoutGestureSpeech=ActionMove

	AssaultHardTargetDistance=3000.0
	AssaultSoftTargetDistance=800.0
	AssaultDestinationReEvaluateTime=5.0
	AssaultDestinationReadjustDistance=2000.0
}
