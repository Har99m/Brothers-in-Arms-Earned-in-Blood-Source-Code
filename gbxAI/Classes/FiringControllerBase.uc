//=============================================================================
// Interface class for all firing controllers.  These classes are responsible 
// for managing weapon firing.  Instances of FiringControllerBase-derived classes
// are owned by Mind.
//
// Author: Neil Johnson, Gearbox Software.
//=============================================================================
class FiringControllerBase extends Actor
	native
	abstract
	notplaceable;

cpptext
{
	UBOOL DoWarningShot( float DistToTarget ) { return ( DistToTarget > MyMind->CombatRadius_NoWarningShots ) && Target->DoWarningShot(); }
	UBOOL DoDeadlock( AgbxPawn* pTarget, float DistToTarget );

#ifndef SHIP
protected:
	void LogSelective( const TCHAR* msg );
#endif
}

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
var gbxPawn					Pawn;						// The Pawn controlled by this firing controller.
var gbxPawn					Target;						// The controller's current target.
var gbxPawn					BlockingFriendly;			// A friendly Pawn who is in the way of this Pawn's shot.
var gbxWeapon				TheWeapon;					// The weapon currently being used by this FiringController.
var Mind					MyMind;						// Mind that possesses the Pawn.
var NavigationController	NavController;				// The aMind's navigation controller.
var bool					bWaitForTimer;				// Flag for use with the Timer() function.
var bool					bWaitForCallback;			// Whether to keep waiting for a callback from the nav. controller.
var bool					bLogSelect;					// DEBUG VAR
var bool					bDontInterruptMe;			// Prevents outsiders from yanking us out of the current state.
var bool					bNoAccuracyAdjust;
var bool					bBurstInterrupted;
var bool					bGoingToAssault;
var config bool				NoShow;
var int						BurstCount;					// Number of bullets to fire (non-turret weapons only)
var int						IsHeadShot;					// Whether SeeLoc refers to a headshot ( 0 == torso shot ).
var float					BurstLength;				// Length (in seconds) of a turret-weapon burst.
var float					PauseTime;					// Time to wait behind cover before shooting again
var float					LastSuccessfulShotTime;
var float					SecondsBeforeKillingBurst;
var float					FFBufferDist;
var float					FFConeThresh;
var float					FFSuperCloseRadius;
var float					FFSuperCloseConeThresh;
var Name					StateInfoLabel;	// Used with DisplayDebug to show the current state subsection.
var Name					PendingStateChange;
var Name					PawnToWatch;		// DEBUG VAR
var String					MyLogSelectName;
var Vector					SeeLoc;				// Location on the target's body at which to shoot.
var Vector					SuppressLoc;		// Location at which to lay down suppressing fire.
var Vector					FailLoc;
var Vector					TargetLastKnownLoc;
var ETargetFailure			TargetFailureCode;
var Range					PauseTime_High_Novice;
var Range					PauseTime_High_Interm;
var Range					PauseTime_High_Advanced;
var Range					PauseTime_High_Veteran;
var Range					PauseTime_Low;							// Pause time in seconds for low suppression when firing from cover.
var Range					PauseTime_HumanControlledSP;			// Pause time in seconds for human-controlled pawns 
var Range					PauseTime_HumanControlledSP_Targeting;	// Pause time in seconds for human-controlled pawns when a Target order is issued (but after the initial op-burst)
var Range					PauseTime_HumanControlledMP;
var Range					PauseTime_HumanControlledMP_Targeting;


//---------------------------------------------------------
//	LogSelective
//---------------------------------------------------------
// Selective logging function.  Use this in place of Log() wherever possible.
// Using the "logselect" console command at runtime causes only those log messages
// that pertain to an individual pawn to be printed out.
//
function LogSelective( String msg )
{
	if ( bLogSelect )
	{ 
		if ( PawnToWatch == '' || PawnToWatch == Pawn.Name )
			log( MyLogSelectName$": NAJ**** "$Pawn.Name$" ["$GetStateName()$"]: "$msg, 'naj');
		else
		if ( PawnToWatch == 'InfantryUSA' && Pawn.IsA( 'InfantryUSA' ) )
			log( MyLogSelectName$": NAJ**** "$Pawn.Name$" ["$GetStateName()$"]: "$msg, 'naj' );
		else
		if ( PawnToWatch == 'InfantryGermany' && Pawn.IsA( 'InfantryGermany' ) )
			log( MyLogSelectName$": NAJ**** "$Pawn.Name$" ["$GetStateName()$"]: "$msg, 'naj' );
	}
}

function Destroyed()
{
	Pawn = None;  // prevent references to/in destroyed objects
	Target = None;
	BlockingFriendly = None;
	TheWeapon = None;
	MyMind = None;
	NavController = None;

    super.Destroyed();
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
//	EnsureWeaponIsCurrent
//---------------------------------------------------------
// Place code in this function to make sure that TheWeapon is always
// set to the weapon that you want this FiringController to work with.
//
function EnsureWeaponIsCurrent() {}	// Implement me.

function UpdateTargetKnownLocation( optional out float TargetDistance )
{
	if ( Target != None && MyMind != None )
	{
		TargetLastKnownLoc = MyMind.GetLastKnownLocation( Target, TargetDistance );
	}
}

//---------------------------------------------------------
//	Tick
//---------------------------------------------------------
function Tick( float DeltaTime )
{
	Super.Tick( DeltaTime );

	EnsureWeaponIsCurrent();
}

//---------------------------------------------------------
//	SetMind
//---------------------------------------------------------
function SetMind(Mind NewMind)
{
	MyMind = NewMind;
}

//---------------------------------------------------------
//	SetNavController
//---------------------------------------------------------
function SetNavController(NavigationController NewNavController)
{
	NavController = NewNavController;
}

//---------------------------------------------------------
//	Possess
//---------------------------------------------------------
function Possess(Pawn aPawn)
{
	if (aPawn.IsA('gbxPawn'))
	{
		Pawn = gbxPawn(aPawn);
	}
}

//---------------------------------------------------------
//	DontInterruptMe
//---------------------------------------------------------
function DontInterruptMe() {}

//---------------------------------------------------------
//	OKToInterruptMe
//---------------------------------------------------------
function OKToInterruptMe() {}

//---------------------------------------------------------
//	NotifyTargetFailureMind
//---------------------------------------------------------
function NotifyTargetFailureMind( ETargetFailure FailureCode, optional gbxPawn Blocker )
{
	LogSelective( "NotifyTargetFailureMind(): "$FailureCode$" ; bGoingToAssault: "$bGoingToAssault );
	if ( !bGoingToAssault )
	{
		MyMind.NotifyTargetFailure( Target, FailureCode, Blocker );
	}
}

//---------------------------------------------------------
//	ApproveShot
//---------------------------------------------------------
function bool ApproveShot( Rotator AimRotator )
{
	return true;
}

//---------------------------------------------------------
//	ReactToAllyBlocking
//---------------------------------------------------------
function ReactToAllyBlocking( gbxPawn BlockingActor )
{
	// Override/expand in state code.
}

//---------------------------------------------------------
//	CalculateDistToTarget
//---------------------------------------------------------
function float CalculateDistToTarget()
{
	return VSize( TargetLastKnownLoc - Pawn.Location );
}

//---------------------------------------------------------
//	SnapAimRotator
//---------------------------------------------------------
function SnapAimRotator( out Rotator AimRotator, Vector ToTarget )
{
	AimRotator = Rotator( ToTarget );
}

//---------------------------------------------------------
//	DoWarningShot
//---------------------------------------------------------
function bool DoWarningShot( float DistToTarget )
{
	return ( DistToTarget > MyMind.CombatRadius_NoWarningShots ) && Target.DoWarningShot();
}

//---------------------------------------------------------
//	AdjustAimNew
//---------------------------------------------------------
native function Rotator AdjustAimNew( Ammunition Ammo, Vector ProjStart, Rotator AimRotator, optional out int bSkipDoTrace );

//---------------------------------------------------------
//	DoDeadlock
//---------------------------------------------------------
function bool DoDeadlock( float DistToTarget )
{
	// Conditions for doing deadlock:
	// 1) Target is not a player pawn;
	// 2) Target is at a cover point;
	// 3) That cover point provides crouched protection from the shooter.
	// 4) Target is further away than a distance threshold;
	//
	// Results:
	// The shooter misses the target (but not by much!)

	local ActorLite TargetCoverPoint;

	if ( Target.IsHumanControlled() )
	{
		return false;
	}

	if ( Target.IsCoveredFrom( Pawn.Location, TargetCoverPoint ) && DistToTarget >= MyMind.CombatRadius_Deadlock ) 
	{
		return true;
	}

	return false;
}

//---------------------------------------------------------
//	DoPurposefulMiss
//---------------------------------------------------------
event Rotator DoPurposefulMiss( Vector ProjStart, Vector TargetLoc, gbxPawn MissTarget, optional out int bSkipDoTrace )
{
	local Vector ToTarget, TargetFacing, PerpVector, BestMissLoc, NextBestMissLoc;
	local bool bTargetFacingAway, bTargetFacingRight;
	local Rotator TempRot;

	ToTarget = Normal( TargetLoc - ProjStart );

	// Do a purposeful miss.  Here's the logic:
	// If we can only see the target's head, shoot to the right or left of the head.
	// If we can see the target's center-of-mass,
	// shoot at the ground in front of the target's feet.

	// Before we get started, mark this bullet as a "purposeful miss" bullet,
	// which prevents it from causing any damage, should something go wrong and this bullet actually hit someone.
	TheWeapon.SetNoDamageThisBullet();

	// First, find what direction the target is facing.
	if (Target.IsHumanControlled())
	{
		TempRot = Target.Rotation;
		TempRot.Pitch = 0;
		TargetFacing = Vector( TempRot );
		PerpVector = ToTarget cross Vect(0,0,1);

		if ( TargetFacing dot Normal( ToTarget ) > 0 )
			bTargetFacingAway = true;
		if ( TargetFacing dot PerpVector > 0 )
			bTargetFacingRight = true;
	}
	else
	{
		// if Target is not a human player, just pick a random side of Target to fire towards...
		if (Rand(2) == 0)
			bTargetFacingRight = true;
		else
			bTargetFacingRight = false;
	}

	// Get the "fall back" miss location, in case the ideal miss location is unusable.
	NextBestMissLoc = Target.Location;
	NextBestMissLoc.Z += (Target.BaseEyeHeight + 25.0);

	if ( bTargetFacingRight )
		BestMissLoc = TargetLoc + 100.0 * PerpVector;
	else
		BestMissLoc = TargetLoc - 100.0 * PerpVector;

	// Adjust the miss-location upward/downward randomly.
	if ( Rand(2) == 0 )
		BestMissLoc.Z -= Rand(100);
	else
		BestMissLoc.Z += Rand(100);

	// Adjust the miss-location X and Y offset...
	BestMissLoc.X += (FRand() * 100.0) - 50.0;  // offset +/- 50.0 units
	BestMissLoc.Y += (FRand() * 100.0) - 50.0;  // offset +/- 50.0 units

	// Do a last-minute muzzle check on the ideal miss location.
	if ( !ShotHitsPawn( BestMissLoc ) )
	{
		return Rotator( BestMissLoc - ProjStart );
	}
	else
	if ( !ShotHitsPawn( NextBestMissLoc ) )
	{
		return Rotator( NextBestMissLoc - ProjStart );
	}
	else
	{
		// TBD: indicate to caller NOT to do damage.
		bSkipDoTrace = 1;
		return Rotator( NextBestMissLoc - ProjStart );
	}
}

//---------------------------------------------------------
//	ShotHitsPawn
//---------------------------------------------------------
function bool ShotHitsPawn( Vector TargetPos )
{
	local Vector MuzzleLoc, HitLoc, HitNormal, ShotDir;
	local Actor HitActor;

	MuzzleLoc = TheWeapon.GetMuzzleLocationWorld();

	ShotDir = Normal( TargetPos - MuzzleLoc );

	HitActor = Trace( HitLoc, HitNormal, MuzzleLoc + TheWeapon.FireMode[0].MaxRange()*ShotDir, MuzzleLoc, true );

	if ( HitActor != None && HitActor.IsA( 'Infantry' ) )
	{
		return true;
	}
	else
		return false;
}

//---------------------------------------------------------
//	TargetIsOutInOpen
//---------------------------------------------------------
function bool TargetIsOutInOpen( gbxPawn aTarget )
{
	//local bool bTargetIsCovered;
	//local Actor HitActor;
	//local Vector HitLoc, HitNorm;
	//local NavigationPoint NavPoint;
	//local NavigationPointLite NavPointLite;

	// GBX:PAD: I put the following two checks in since either aTarget was null, or the nav point was, which was causing
	// a bunch of accessed none messages in the log files.
	if ( aTarget == None)
	{
		return false;
	}
	
	// An experiment in simplicity:
	return ( MyMind.IsTargetExposed( aTarget ) );
}

//---------------------------------------------------------
//	CheckForOpBurst
//---------------------------------------------------------
function bool CheckForOpBurst() 
{
	return false;
}

//---------------------------------------------------------
//	NotifyDoingOpBurst
//---------------------------------------------------------
function NotifyDoingOpBurst();	// Implement me.

//---------------------------------------------------------
//	SetTarget
//---------------------------------------------------------
function SetTarget( Pawn NewTarget );	// Implement me.

//---------------------------------------------------------
//	SetFrenzied
//---------------------------------------------------------
function SetFrenzied( bool bFrenzied );	// Implement me.

//---------------------------------------------------------
//	FriendlyInTheWay
//---------------------------------------------------------
function bool FriendlyInTheWay( optional out gbxPawn BlockingFriendly )
{
	local bool bResult;
	bResult = FriendlyInTheWayFromLocation( Pawn.Location, BlockingFriendly );

	if ( bResult )
	{
		LogSelective( "FriendlyInTheWay(): "$bResult$" ; Blocker="$BlockingFriendly );
	}
	return bResult;
}

//---------------------------------------------------------
//	FriendlyInTheWayFromLocation
//---------------------------------------------------------
function bool FriendlyInTheWayFromLocation( Vector FromLocation, optional out gbxPawn BlockingFriendly )
{
	local Vector EndTrace, GunVector, ToFriendly;
	local gbxPawn OneFriendly;
	local int index;
	local float Dist, DistToTarget, DotVal;
	local bool bSkipPawn;

	EndTrace = TargetLastKnownLoc;

	GunVector = EndTrace - FromLocation;
	DistToTarget = VSize( GunVector );
	GunVector = Normal( GunVector );

	if ( Pawn == None )
	{
		log("NAJ**** WARNING; "$Self.Name$".FriendlyInTheWayFromLocation called, but FC has no pawn!", 'naj' );
		return false;
	}

	// Compare the dot-product of the gun's aim direction with a vector to each
	// friendly in the map.  If the dot-product is sufficiently large ( near 1.0 ),
	// this means a friendly is in our cone of fire.
	if ((Pawn.MyUnit != None) && (Pawn.MyUnit.IsA('MultiplayerUnit')))
	{
		index = Pawn.GetNextTeammateByTeam( MultiplayerUnit(Pawn.MyUnit).Team, 0, OneFriendly );
	}
	else
	{
		index = Pawn.GetNextTeammateByTeam( Pawn.PawnTeam, 0, OneFriendly );
	}

	//LogSelective( "FriendlyInTheWayFromLocation: OneFriendly: "$OneFriendly );
	while( index != -1 )
	{
		bSkipPawn = false;

		if ( OneFriendly == Pawn || OneFriendly.IsDead() )  // skip check for ourselves and skip check on dead pawns...
			bSkipPawn = true;
		else if ( gbxVehicle(OneFriendly) != None )  // skip check on friendly vehicles (tanks, halftracks, trucks, etc)
			bSkipPawn = true;
		else if ( TankCommanderPawn(OneFriendly) != None )  // skip check on friendly tank commanders
			bSkipPawn = true;

		if ( !bSkipPawn )
		{
			Dist = VSize( OneFriendly.Location - FromLocation );

			// JMW tweaking this for situations I'm coming across in testing:
			if ( Dist < DistToTarget || 		// Friendly in between me and target.
				 Dist - DistToTarget < FFBufferDist	)	// Friendly beyond target; make sure he's *far* beyond the target.
			{
				ToFriendly = OneFriendly.Location - FromLocation;
				ToFriendly = Normal( ToFriendly );

				DotVal = ToFriendly dot GunVector;
				if ( DotVal >= FFConeThresh )
				{
					BlockingFriendly = OneFriendly;
					return true;
				}
				else
				// For pawns that are especially close to the shooter, don't even allow it if
				// the angle to the friendly is less than 60 degrees.
				if ( (DotVal >= FFSuperCloseConeThresh) && (Dist <= FFSuperCloseRadius) )
				{
					BlockingFriendly = OneFriendly;
					return true;
				}
			}
		}

		if ((Pawn.MyUnit != None) && (Pawn.MyUnit.IsA('MultiplayerUnit')))
		{
			index = Pawn.GetNextTeammateByTeam( MultiplayerUnit(Pawn.MyUnit).Team, index, OneFriendly );
		}
		else
		{
			index = Pawn.GetNextTeammateByTeam( Pawn.PawnTeam, index, OneFriendly );
		}
	}

	BlockingFriendly = None;
	return false;
}

//---------------------------------------------------------
//	VantagePointStolen
//---------------------------------------------------------
event VantagePointStolen(ActorLite NavPoint);	// Implement me.

//---------------------------------------------------------
//	SetOneOffTimer
//---------------------------------------------------------
function SetOneOffTimer( float Duration )
{
	if ( Duration <= 0.001f )
	{
		bWaitForTimer = false;
		return;
	}
	else
	{
		bWaitForTimer = true;
		SetTimer( Duration, false );
	}
}

//---------------------------------------------------------
//	TurnOffTimer
//---------------------------------------------------------
function TurnOffTimer()
{
	SetTimer( 0.0, false );
	bWaitForTimer = false;
}

//---------------------------------------------------------
//	DetermineBurstCount
//---------------------------------------------------------
function int DetermineBurstCount()
{
	// TBD: Add logic for Opportunistic Burst that returns the maximum possible 
	// burst size for this weapon.
	local int Min, Max;

	if ( TheWeapon == None )
		return 0;

	TheWeapon.GetBestBurstCount( MyMind.GetSuppressionLevel(), Min, Max );

	return Rand( Max - Min + 1 ) + Min;
}

//---------------------------------------------------------
//	MuzzleHasClearShot
//---------------------------------------------------------
// DO NOT call this function from outside the FiringController.  Call IsMuzzleBlocked() instead.
function bool MuzzleHasClearShot()
{
	local Vector MuzzleLoc, EndLoc, HitLoc, HitNormal;
	local Actor HitActor;
	local bool bSuppressing, bResult;

	// Sanity checks.
	if ( Pawn == None || Pawn.Weapon == None )
	{	
		return false;
	}

	MuzzleLoc = Pawn.Weapon.GetMuzzleLocationWorld();

	if ( SuppressLoc != Vect(0,0,0) )
	{
		bSuppressing = true;
		EndLoc = SuppressLoc;
	}
	else
	{
		bSuppressing = false;
		
		// Always check against the target's head instead of using the SeeLoc.
		// This avoids situations where the rifle is propped up on a wall and the
		// target is relatively close to the shooter, in which case a line check to the
		// target's torso would clip into the wall.
		EndLoc = TargetLastKnownLoc + Target.EyePosition();
	}

	HitActor = Trace( HitLoc, HitNormal, EndLoc, MuzzleLoc, true );

	if ( HitActor == None || HitActor == Target )
		bResult = true;
	else
		bResult = ( VSize( HitLoc - MuzzleLoc ) >= 500 );

	if ( !bResult )
	{
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			MyMind.AITracker.UpdateCSSData( Vect(0,0,0), Vect(0,0,0), HitLoc );
		}

		LogSelective( "MuzzleHasClearShot(): "$bResult );
	}

	return bResult;
}

//---------------------------------------------------------
//	Think
//---------------------------------------------------------
function Think();		// Implement me.

//---------------------------------------------------------
//	GetPauseTime
//---------------------------------------------------------
function float GetPauseTime()
{
	// Pause ONLY if the pawn is firing an automatic weapon (such as a Thompson)
	if ( TheWeapon == None )
		return 0.0;

	return TheWeapon.GetPauseTimeExposed();
}

//---------------------------------------------------------
//	FireBurstWithTimer
//---------------------------------------------------------
function FireBurstWithTimer()
{
	SetOneOffTimer( 7.0 );		// Wait no longer than 7 seconds for the burst to finish.
	LastSuccessfulShotTime = Level.TimeSeconds;
	
	bBurstInterrupted = false;
	Pawn.FireWeaponBurst( BurstCount );
}

//---------------------------------------------------------
//	IsWeaponFiring
//---------------------------------------------------------
function bool IsWeaponFiring()
{
	return	Pawn.IsWeaponFiring() && 
			bWaitForTimer && 
			(Level.TimeSeconds - LastSuccessfulShotTime) < SecondsBeforeKillingBurst;
}

//---------------------------------------------------------
//	NotifyTakeHit
//---------------------------------------------------------
function NotifyTakeHit( Pawn InstigatedBy, Vector HitLocation );	// Implement me.

//---------------------------------------------------------
//	NotifyTargeting
//---------------------------------------------------------
function NotifyTargeting()
{
	LogSelective( "NotifyTargeting." );
}

//---------------------------------------------------------
//	NotifyStopTargeting
//---------------------------------------------------------
function NotifyStopTargeting()
{
	LogSelective( "NotifyStopTargeting." );
}

//---------------------------------------------------------
//	NotifyPrepareAssault
//---------------------------------------------------------
function NotifyPrepareAssault()
{
	TheWeapon.FireMode[0].StartBerserk();
	bGoingToAssault = true;
}

//---------------------------------------------------------
//	NotifyStopAssaulting
//---------------------------------------------------------
function NotifyStopAssaulting()
{
	if ( TheWeapon != None && TheWeapon.FireMode[0] != None )
		TheWeapon.FireMode[0].StopBerserk();

	bGoingToAssault = false;
}

//---------------------------------------------------------
//	NotifySuppressed
//---------------------------------------------------------
function NotifySuppressed();	// Implement me.

//---------------------------------------------------------
//	NotifyRally
//---------------------------------------------------------
function NotifyRally();		// Implement me.

//---------------------------------------------------------
//	MountFinished
//---------------------------------------------------------
function MountFinished( bool bSuccess, EMountAction MountAction ) {}

//---------------------------------------------------------
//	MissShotAgainstAssaulter
//---------------------------------------------------------
event bool MissShotAgainstAssaulter()
{
	return false;	// Override in subclass.
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	DrawType=DT_None
	bHidden=true

	SecondsBeforeKillingBurst=2.0
	FFConeThresh=0.974
	FFSuperCloseRadius=100.0
	FFSuperCloseConeThresh=0.5
	FFBufferDist=250.0	//1500.0

	bLogSelect=false;
	MyLogSelectName="FCBASE"

	noshow=true
}