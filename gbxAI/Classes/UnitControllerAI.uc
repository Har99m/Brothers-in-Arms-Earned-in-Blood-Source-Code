//=============================================================================
// Basic Unit AI Controller.  Handles all squad-level AI behavior, which mainly 
// includes the behavior necessary to carry out squad commands (move/target/assault).
// This class is subclassed by UnitControllerAIInfantry and UnitControllerAITank
// to handle infantry fire teams and tank fire teams, respectively.
//
// Gearbox Software.
//=============================================================================
class UnitControllerAI extends UnitController
	notplaceable
	native;


//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------

struct native GrenadeReportEntry
{
	var gbxPawn		Member;
	var bool		bReported;
	var bool		bIsThrowing;
	var bool		bGrenadeExploded;
};

var array<GrenadeReportEntry> GrenadeReports;

var() float	KnownEnemyUnitsTimeout;	// Number of seconds that must elapse before an enemy unit is 'forgotten'
var() float	KnownEnemyUnitsRefreshInterval; // Number of seconds that must elapse before the KnownEnemyUnits list is cleaned
var   float	NextKnownEnemyUnitsRefresh;

var float TimerInterval;

var float SuppressionLevelAnalog;
var float SuppressionDecayGray_Novice;
var float SuppressionDecayGray_Interm;
var float SuppressionDecayGray_Advanced;
var float SuppressionDecayGray_Veteran;
	
var float SuppressionDecayRed_Novice;
var float SuppressionDecayRed_Interm;
var float SuppressionDecayRed_Advanced;
var float SuppressionDecayRed_Veteran;

var float SuppressionMag_Novice;
var float SuppressionMag_Interm;
var float SuppressionMag_Advanced;
var float SuppressionMag_Veteran;

var() float IconLerpAlpha;
var() float HoverHeight;

var /*const*/ float PlayerShotSuppressionScalar; // Multiplayer wants to tweak these variables so they can't be consts... 2004-06-02 JWS
var /*const*/ float AIShotSuppressionScalar;

var bool	bNoImpactSup, bNoWhizSup;	// GBX:naj - debug variables to disable see-impact suppression and bullet-whiz-by-suppression.

struct native MoveOutMemberData
{
	var gbxPawn Member;
	var float   Distance;
};

var   transient array< MoveOutMemberData > MoveOutSequence;	// The Members re-ordered in sequence of closeness to new FORMC when moving out.

var() float OverallSuppressionScalarPlayer; // Multiplayer wants to tweak player and AI overall independently. 2004-06-02 JWS
var() float OverallSuppressionScalarAI;
var() float SuppressionSeeAllyHit;
var() float SuppressionSeeAllyKilled;
var() float SuppressionSeeImpact;
var() float SuppressionNearbyTrace;
var   float UnsuppressedStartTime;		// The time at which this unit stopped being suppressed at all.

var bool	bAssaultThisTarget;
var bool	bWaitForTimer;
var() float SufficientPursuitVantageRatio;
var() float InsufficientPursuitVantageRatio;

var	float	OpBurstDuration;
var float	TargetOrderOpBurstDuration;
var	float	StopFreeOpBurstTime;

var float MaxImpactDistance;


// State "local" variables
var int iCount;


native function BuildFormationNavPointCache(int NumMembersInRadius);
native function ExpandFormationNavPointCache();
native function int FormationDirection(ActorLite FormationCenter);


//---------------------------------------------------------
//	PostBeginPlay
//---------------------------------------------------------
simulated function PostBeginPlay()
{
	Super.PostBeginPlay();

	// Stagger the KnownEnemyUnitsRefresh calls
	NextKnownEnemyUnitsRefresh = Level.TimeSeconds + FRand() * KnownEnemyUnitsRefreshInterval;

	// Start timer.
	SetTimer( TimerInterval, true );
}

//---------------------------------------------------------
//	NotifyFormationCenterChange
//---------------------------------------------------------
function NotifyFormationCenterChange(int NumMembersInRadius)
{
	if( MyUnit != None && MyUnit.FormationCenter != None )
	{
		// clear out the FormationPath array (remove all elements)...
		MyUnit.FormationPath.Remove( 0, MyUnit.FormationPath.Length );

		BuildFormationNavPointCache(NumMembersInRadius);
	}

	//GotoState( 'MovingOut' );
}

//---------------------------------------------------------
//	NotifyFormationRadiusIncreased
//---------------------------------------------------------
function NotifyFormationRadiusIncreased()
{
	LogSelective( "NotifyFormationRadiusIncreased()." );

	if( MyUnit != None && MyUnit.FormationCenter != None )
	{
		// clear out the FormationPath array (remove all elements)...
		MyUnit.FormationPath.Remove( 0, MyUnit.FormationPath.Length );

		ExpandFormationNavPointCache();
	}
}

//---------------------------------------------------------
//	NotifyTeammatesOfTarget
//---------------------------------------------------------
function NotifyTeammatesOfTarget( gbxPawn Sender, gbxPawn Target )
{
	local int nMembers, i;

	nMembers = MyUnit.NumMembers;
	for( i = 0; i < nMembers; ++i )
	{
		if ( MyUnit.Members[ i ] != Sender && MyUnit.Members[ i ].Controller.IsA('Mind') )
			Mind( MyUnit.Members[ i ].Controller ).NotifyTeammateShootingAtTarget( Sender, Target );
	}
}

function UpdateToSuperUnitFormationCenterIfNecessary()
{
	local int FormationDir;

	if (MyUnit.SuperUnit != None &&
		MyUnit.IsAttachedToSuperUnit() &&
		MyUnit.FormationCenter != MyUnit.SuperUnit.FormationCenter)
	{
		FormationDir = FormationDirection( MyUnit.SuperUnit.FormationCenter );
		MyUnit.SetFormationDirection(FormationDir);
		MyUnit.SetFormationCenter( MyUnit.SuperUnit.FormationCenter );
	}
}


//---------------------------------------------------------
//	Timer
//---------------------------------------------------------
simulated function Timer()
{
	Super.Timer();

	if( bDeleteMe || MyUnit == None )
	{
		return;
	}

	MyUnit.CalculateUnitCentroid();

	UpdatePursuit();

	if(TimerRate != TimerInterval)
		SetTimer( TimerInterval, true );
}

//---------------------------------------------------------
//	Tick
//---------------------------------------------------------
simulated function Tick( float DeltaTime )
{
	local Vector loc, unitCentroid;

	if( bDeleteMe || MyUnit == None )
	{
		return;
	}

	UpdateMoveOrderQueue();


	if( (MyUnit.NumMembers == 0) && (MyUnit.NumSubUnits == 0) && (MyUnit.MyInWorldIcon != None) )
	{
		// This unit is inert. Just make sure the icon is hidden and do nothing else.
		MyUnit.MyInWorldIcon.Hide();
		return;
	}

	// Update AssignedTargetUnit
	if( MyUnit.AssignedTargetUnit != None && !MyUnit.AssignedTargetUnit.AnyLivingMembers() )
	{
		// Dis-assign this dead unit.
		MyUnit.SetTargetUnit( None );
	}

	Super.Tick( DeltaTime );

	TickSuppression( DeltaTime ); //SDJ 05/27/2004: Moved this to it's own, not simulated function.

	// Update the unit's in-world icon.

	if( MyUnit.MyInWorldIcon != None && MyUnit.MyInWorldIcon.IsShown() )
	{
		MyUnit.CalculateUnitCentroid();
		unitCentroid = MyUnit.GetUnitCentroid() + vect( 0, 0, 1 ) * HoverHeight;

		loc = MyUnit.MyInWorldIcon.Location;

		loc.X = Lerp( IconLerpAlpha, loc.X, unitCentroid.X );
		loc.Y = Lerp( IconLerpAlpha, loc.Y, unitCentroid.Y );
		loc.Z = Lerp( IconLerpAlpha, loc.Z, unitCentroid.Z );

		MyUnit.MyInWorldIcon.SetLocation( loc );

		// Change suppression indicator.		
		TickSuppressionIndicator(); //SDJ 05/27/2004: Moved this to it's own, not simulated function.
	}
	else
	{
		//SDJ 05/27/2004: The server needs to tick the indicator whether its shown or not so appropriate values can be replicated.
		if (((Level.NetMode == NM_DedicatedServer) || (Level.NetMode == NM_ListenServer)) && (Level.Game.GameReplicationInfo.GameType == GT_SKIRMISH))
		{
			TickSuppressionIndicator();
		}
	}

	/// Update the unit's location, if we're attached to our SuperUnit
	UpdateToSuperUnitFormationCenterIfNecessary();

	// Refresh the KnownEnemyUnits list
	if( NextKnownEnemyUnitsRefresh < Level.TimeSeconds )
	{
		RefreshKnownEnemyUnits();
		NextKnownEnemyUnitsRefresh = Level.TimeSeconds + KnownEnemyUnitsRefreshInterval;
	}
}

function TickSuppression( float DeltaTime )
{
	local float OldSuppressionLevel, suppressionDecay;
	local int nMembers, i;
	
	suppressionDecay = GetSuppressionDecayRate();

	// Decay suppression.

	OldSuppressionLevel = SuppressionLevelAnalog;

	SuppressionLevelAnalog -= suppressionDecay * DeltaTime;
	SuppressionLevelAnalog = FClamp( SuppressionLevelAnalog, 0, 2 );

	// GBX:naj - Check if we've become unsuppressed this tick.
	if ( OldSuppressionLevel >= 1.0 && SuppressionLevelAnalog < 1.0 )
	{
		SuppressionLevelAnalog = 0.0;

		// Rally members.
		nMembers = MyUnit.NumMembers;
		for( i = 0; i < nMembers; ++i )
		{
			if (MyUnit.Members[ i ].Controller.IsA('Mind'))
				Mind( MyUnit.Members[ i ].Controller ).NotifyRally();
		}
	}

	if ( OldSuppressionLevel > 0 && SuppressionLevelAnalog < 0.0001 )
	{
		// We have gone from some suppression to none.
		UnsuppressedStartTime = Level.TimeSeconds;
	}		
}

function TickSuppressionIndicator()
{
	if ( GetSuppressionLevelAnalog() >= 1.0 )
	{
		MyUnit.MyInWorldIcon.ClockPercentage = GetSuppressionLevelAnalog() * 100.0 - 100.0;
		MyUnit.MyInWorldIcon.SetSuppressed( true );
	}
	else
	{
		MyUnit.MyInWorldIcon.ClockPercentage = GetSuppressionLevelAnalog() * 100.0;
		MyUnit.MyInWorldIcon.SetSuppressed( false );
		MyUnit.MyInWorldIcon.ClockPercentage = FClamp( MyUnit.MyInWorldIcon.ClockPercentage, 0.0, 100.0 );
	}		
	
	if (int(MyUnit.MyInWorldIcon.ClockPercentage) != MyUnit.MyInWorldIcon.ReplicatedClockPercentage)
	{
		MyUnit.MyInWorldIcon.ReplicatedClockPercentage = MyUnit.MyInWorldIcon.ClockPercentage;
	}
}

//---------------------------------------------------------
//	GetSuppressionDecayRate
//---------------------------------------------------------
function float GetSuppressionDecayRate()
{
	//Log( " UnitControllerAI::GetSuppressionDecayRate() MyUnit.Leader.PawnTeam="$MyUnit.Leader.PawnTeam$ " MyUnit.BaseSkillLevel="$MyUnit.BaseSkillLevel, 'MP' );

	// Use different decay rate for suppression < 1.0 vs. > 1.0.
	// Also, more highly skilled units have faster decay rates.
	if ( SuppressionLevelAnalog < 1.0 )
	{
		switch( MyUnit.BaseSkillLevel )
		{
			case SKILL_Novice:
				return SuppressionDecayRed_Novice;
			case SKILL_Intermediate:
				return SuppressionDecayRed_Interm;
			case SKILL_Advanced:
				return SuppressionDecayRed_Advanced;
			case SKILL_Veteran:
			case SKILL_Invincible:	// Actually, invincible units shouldn't even get suppressed!
				return SuppressionDecayRed_Veteran;			
		}
	}
	else
	{
		switch( MyUnit.BaseSkillLevel )
		{
			case SKILL_Novice:
				return SuppressionDecayGray_Novice;
			case SKILL_Intermediate:
				return SuppressionDecayGray_Interm;
			case SKILL_Advanced:
				return SuppressionDecayGray_Advanced;
			case SKILL_Veteran:
			case SKILL_Invincible:	// Actually, invincible units shouldn't even get suppressed!
				return SuppressionDecayGray_Veteran;
		}	
	}
}

//---------------------------------------------------------
//	GetUnsuppressionDuration
//---------------------------------------------------------
function float GetUnsuppressionDuration()
{
	if( GetSuppressionLevelAnalog() > 0 )
	{
		return 0.0;
	}
	else
	{
		return Level.TimeSeconds - UnsuppressedStartTime;
	}
}

//---------------------------------------------------------
//	UnitMemberUpdatedTarget
//---------------------------------------------------------
simulated function UnitMemberUpdatedTarget( gbxPawn NewTarget )
{
	local int i;
	local bool RefreshedUnit;
	local KnownEnemyUnitEntry NewEntry;

	if( NewTarget.MyUnit != None )
	{
		for( i = 0; i < KnownEnemyUnits.Length; ++i )
		{
			// Refresh the timestamp if we already know about this unit
			if( NewTarget.MyUnit == KnownEnemyUnits[i].EnemyUnit )
			{
				KnownEnemyUnits[i].TimeStamp = Level.TimeSeconds;
				RefreshedUnit = true;
			}
		}

		// Add this pawn's unit if it wasn't refreshed
		if( !RefreshedUnit )
		{
			NewEntry.EnemyUnit = NewTarget.MyUnit;
			NewEntry.TimeStamp = Level.TimeSeconds;

			KnownEnemyUnits.Length = KnownEnemyUnits.Length + 1;
			KnownEnemyUnits[ KnownEnemyUnits.Length - 1 ] = NewEntry;
		}

		// If we have a SuperUnit, send it the same notification
		if( MyUnit.SuperUnit != None )
			MyUnit.SuperUnit.MyUnitController.UnitMemberUpdatedTarget( NewTarget );
	}
}

//---------------------------------------------------------
//	RefreshKnownEnemyUnits
//---------------------------------------------------------
simulated function RefreshKnownEnemyUnits()
{
	local int i;

	for( i = 0; i < KnownEnemyUnits.Length; ++i )
	{
		if( (Level.TimeSeconds - KnownEnemyUnits[i].TimeStamp) > KnownEnemyUnitsTimeout || !KnownEnemyUnits[i].EnemyUnit.AnyLivingMembers() )
		{
			// Remove this index
			KnownEnemyUnits.Remove( i, 1 );

			// Restart the function
			RefreshKnownEnemyUnits();

			// Break after the recursive call returns so we don't try to access the stale array
			break;
		}
	}
}

//---------------------------------------------------------
//	NotifyMemberAdded
//---------------------------------------------------------
function NotifyMemberAdded( gbxPawn newMember )
{
	if (newMember.Controller.IsA('Mind'))
	{
		if( Mind( newMember.Controller ) != None )
		{
			Mind( newMember.Controller ).NotifyFormationCenterChange();
		}
	}

	// update the size of the FormationCenterCache to include size for new member...
	NotifyFormationCenterChange(MyUnit.NumMembers);
}

//---------------------------------------------------------
//	IsUnitKnown
//---------------------------------------------------------
simulated function bool IsUnitKnown( Unit TestUnit )
{
	local int i;

	for( i = 0; i < KnownEnemyUnits.Length; ++i )
	{
		if( KnownEnemyUnits[i].EnemyUnit == TestUnit )
		{
			return true;
		}
	}

	return false;
}

//---------------------------------------------------------
//	IsUnitTargettedByAlly
//---------------------------------------------------------
function bool IsUnitTargettedByAlly( Unit TestUnit )
{
	local Unit aUnit;
	local int ndx;

	// Am I targetting this unit?
	if( MyUnit.AssignedTargetUnit == TestUnit )
	{
		return true;
	}

	// If I haven't built my ally catch yet, build it.
	if ( !MyUnit.bKnowsAllies )
	{
		MyUnit.FindAlliedUnits();
	}

	// Iterate over our allied units, checking if any have TestUnit targetted.
	for( ndx = 0; ndx < MyUnit.AlliedUnits.Length; ++ndx )
	{
		aUnit = MyUnit.AlliedUnits[ ndx ];
		if ( aUnit.AssignedTargetUnit == TestUnit )
		{
			return true;
		}
	}

	return false;
}

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// COMMAND ////////////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////

//---------------------------------------------------------
//	BreakRelaxation
//---------------------------------------------------------
/*
function BreakRelaxation()
{
	local int i, nMembers;

	nMembers = MyUnit.NumMembers;
	for( i=0; i < nMembers; ++i )
	{
		if (MyUnit.Members[ i ].Controller.IsA('Mind'))
			Mind( MyUnit.Members[ i ].Controller ).BreakRelaxation();
	}
}
*/

//---------------------------------------------------------
//	ExecuteMove
//---------------------------------------------------------
function ExecuteMove( ActorLite FORMC )
{
	local int FormationDir;	

	LogSelective( "ExecuteMove: FORMC="$FORMC );

	if( FORMC == None )
	{
		return;
	}

	StopAssault();

	MyUnit.SetTargetUnit( None );
	FormationDir = FormationDirection( FORMC );
	MyUnit.SetFormationDirection(FormationDir);
	MyUnit.SetFormationCenter( FORMC );

	/*
	if ( MyUnit.SuperUnit != None )
		MyUnit.SuperUnit.NotifyBreakRelaxation();
	*/
}

//---------------------------------------------------------
//	NotifyMemberDoingOpBurst
//---------------------------------------------------------
function NotifyMemberDoingOpBurst( gbxPawn aMember )
{
	local int i, nMembers;
	
	// Singleplayer: No op-bursts if suppressed.
	if ( ( !Level.UseMPStyleFatigue() ) && GetSuppressionLevel() == SL_SUPPRESSED )
	{
		StopFreeOpBurstTime = 0.0f;
		return;
	}

	StopFreeOpBurstTime = Level.TimeSeconds + OpBurstDuration;

	nMembers = MyUnit.NumMembers;
	for( i = 0; i < nMembers; ++i )
	{
		if ( MyUnit.Members[i] != aMember && MyUnit.Members[ i ].Controller.IsA('Mind'))
		{
			Mind( MyUnit.Members[ i ].Controller ).NotifyDoingOpBurst();
		}
	}
}

//---------------------------------------------------------
//	HasFreeOpBurst
//---------------------------------------------------------
function bool HasFreeOpBurst() 
{ 
	// Singleplayer: No op-bursts if suppressed.
	if ( ( !Level.UseMPStyleFatigue() ) && GetSuppressionLevel() == SL_SUPPRESSED )
		StopFreeOpBurstTime = 0.0f;

	return ( Level.TimeSeconds < StopFreeOpBurstTime );
}

//---------------------------------------------------------
//	OrderMove
//---------------------------------------------------------
function OrderMove( ActorLite FORMC, optional bool bAddToQueue )
{
	AverageSuppressionDir = Vect(0,0,0);
	Super.OrderMove( FORMC, bAddToQueue );
	StopFreeOpBurstTime = 0.0;
}

//---------------------------------------------------------
//	OrderTarget
//---------------------------------------------------------
function OrderTarget( Unit targetUnit )
{
	local int i, nMembers;
	local Mind aMind;
	local TankController TC;

	LogSelective( "OrderTarget." );

	StopAssault();

	MyUnit.DetachFromSuperUnit();			// OrderTarget implies Fall Out.
	MyUnit.SetTargetUnit( targetUnit );

	StopFreeOpBurstTime = Level.TimeSeconds + TargetOrderOpBurstDuration;

	// notify all the members of this Unit that a TargetOrder has been issued...
	nMembers = MyUnit.NumMembers;
	for( i = 0; i < nMembers; ++i )
	{
		if (MyUnit.Members[ i ].Controller.IsA('Mind'))
		{
			aMind = Mind( MyUnit.Members[ i ].Controller );
			aMind.NotifyTargetOrder( targetUnit );
			aMind.NotifyDoingOpBurst();
		}
		else if (MyUnit.Members[ i ].Controller.IsA('TankController'))
		{
			TC = TankController( MyUnit.Members[ i ].Controller );
			TC.NotifyTargetOrder( targetUnit );
		}
	}

	UpdatePursuit();
}

//---------------------------------------------------------
//	OrderAssault
//---------------------------------------------------------
function OrderAssault( Unit targetUnit )
{
	local int i, nMembers;
	local Mind aMind;
	local TankController TC;

	LogSelective( "OrderAssault." );

	MyUnit.DetachFromSuperUnit();			// OrderTarget implies Fall Out.
	MyUnit.SetTargetUnit( targetUnit );

	// notify all the members of this Unit that am AssaultOrder has been issued...
	nMembers = MyUnit.NumMembers;
	for( i = 0; i < nMembers; ++i )
	{
		if (MyUnit.Members[ i ].Controller.IsA('Mind'))
		{
			aMind = Mind( MyUnit.Members[ i ].Controller );
			aMind.NotifyAssaultOrder( targetUnit );
		}
		else if (MyUnit.Members[ i ].Controller.IsA('TankController'))
		{
			TC = TankController( MyUnit.Members[ i ].Controller );
			TC.NotifyAssaultOrder( targetUnit );
		}
	}
}

//---------------------------------------------------------
//	DebugFinishAssault
//---------------------------------------------------------
// Debug; remove when Assault logic is complete.
function DebugFinishAssault()
{
	LogSelective( "DebugFinishAssault." );

	if ( MyUnit.AssignedTargetUnit != None ) 
	{
		bAssaultThisTarget = true;
		UpdatePursuit();
	}
}

//---------------------------------------------------------
//	OrderFallIn
//---------------------------------------------------------
function OrderFallIn()
{
	StopAssault();

	//bAllowPursuit = false;
	MyUnit.SetTargetUnit( None );
	MyUnit.AttachToSuperUnit();	

	/*
	if ( MyUnit.SuperUnit != None )
		MyUnit.SuperUnit.NotifyBreakRelaxation();
	*/
}

//---------------------------------------------------------
//	OrderAllFallIn
//---------------------------------------------------------
function OrderAllFallIn()
{
	StopAssault();

	//bAllowPursuit = false;
	MyUnit.SetTargetUnit( None );
	MyUnit.AttachAllSubUnits();

	/*
	if ( MyUnit.SuperUnit != None )
		MyUnit.SuperUnit.NotifyBreakRelaxation();
	*/
}

//---------------------------------------------------------
//	OrderManTurret
//---------------------------------------------------------
function OrderManTurret( TurretWeapon Turret )
{
	// TBD: Find the closest pawn to the turret and force him to claim the turret.  
	// Give everyone else in the unit a new FORMC around the turret.

	// If the turret has magically been claimed by someone else, check if that someone is an enemy.
	// If so, target the enemy.  If that someone else is a friendly squad, simply ignore the order.


	// TEMP
	OrderMove( Turret.GetMountPoint() );
}

//---------------------------------------------------------
//	StopAssault
//---------------------------------------------------------
function StopAssault()
{
	local int i, nMembers;

	bAssaultThisTarget = false;

	nMembers = MyUnit.NumMembers;
	for( i = 0; i < nMembers; ++i )
	{
		if (MyUnit.Members[ i ].Controller.IsA('Mind'))
		{
			if (Mind( MyUnit.Members[ i ].Controller ) != None)
				Mind( MyUnit.Members[ i ].Controller ).StopAssault();
		}
	}	
}

//---------------------------------------------------------
//	NotifyStoppingAssault
//---------------------------------------------------------
// Called by Mind
function NotifyStoppingAssault()
{
	bAssaultThisTarget = false;	// Don't need to tell the Minds about it, because they've figured it out for themselves.
}

//---------------------------------------------------------
//	WantsToAssault
//---------------------------------------------------------
function bool WantsToAssault()
{
	if ( bAssaultThisTarget )
	{
		if ( MyUnit.AssignedTargetUnit == None || MyUnit.AssignedTargetUnit.GetNumLivingMembers() == 0 )
		{
			bAssaultThisTarget = false;
		}
	}

	return bAssaultThisTarget;
}

//---------------------------------------------------------
//	WantsToTarget
//---------------------------------------------------------
function bool WantsToTarget()
{
	return MyUnit != None && MyUnit.AssignedTargetUnit != None;
}

//---------------------------------------------------------
//	GetAssaultDestination
//---------------------------------------------------------
function ActorLite GetAssaultDestination()
{
	// Assault destination is always the target unit's formation center.
	if( MyUnit.AssignedTargetUnit != None )
	{
		LogSelective( "GetAssaultDestination: New FORMC will the Assigned Target Unit's FORMC: "$MyUnit.AssignedTargetUnit.FormationCenter );
		return MyUnit.AssignedTargetUnit.FormationCenter;
	}
	else
	{
		LogSelective( "GetAssaultDestination: No more Assigned target unit.  Returning None." );
		return None;
	}
}

//---------------------------------------------------------
//	UpdatePursuit
//---------------------------------------------------------
function UpdatePursuit()
{
	if ( WantsToAssault() )
	{
		// Assault the pursued unit.
		MyUnit.SetFormationCenter( GetAssaultDestination() );
	}
	else if ( WantsToTarget() )
	{
		// TBD
	}	
}

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// SUPPRESSION ////////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////

//---------------------------------------------------------
//	ReceiveMemberMessage
//---------------------------------------------------------
function bool ReceiveMemberMessage( gbxMessage msg, float distanceMessageFromMember )
{	
	HandleMemberMessage( msg, distanceMessageFromMember );
	return false;
}

//---------------------------------------------------------
//	HandleMemberMessage
//---------------------------------------------------------
function HandleMemberMessage( gbxMessage msg, float distanceMessageFromMember )
{
	if( msg.IsA( 'Perception' ))
	{
		Perception( msg ).AffectUnit( MyUnit, distanceMessageFromMember );
	}
}

//---------------------------------------------------------
//	MemberSawImpact
//---------------------------------------------------------
function MemberSawImpact( Pawn instigator, float impactDistance, float impactSeverity )
{
	local float PlayerMultiplier;
	local float SkillMultiplier, WeapMultiplier;
	//Log( self$ " UnitControllerAI::MemberSawImpact() instigator="$instigator$" SuppressionSeeImpact="$SuppressionSeeImpact$"MyUnit.GetBoldnessModifier()="$MyUnit.GetBoldnessModifier(), 'MP' );

	if (instigator == None)
		return;

	// Human players suppress slightly better than AI pawns.
	if ( instigator.IsHumanControlled() )
		PlayerMultiplier = PlayerShotSuppressionScalar;
	else
		PlayerMultiplier = AIShotSuppressionScalar; // Multiplayer wants to tweak player and AI overall independently. 2004-06-02 JWS

	//Log( self$ " UnitControllerAI::MemberSawImpact() PlayerMultiplier="$PlayerMultiplier, 'MP' );

	if( !MyUnit.SameTeamAs( instigator ))
	{
		if (( !bNoImpactSup ) )
		{
			if ( gbxWeapon(instigator.Weapon) != None )
				WeapMultiplier = gbxWeapon( instigator.Weapon ).GetSuppressionMultiplier();
			else
				WeapMultiplier = 1.0;

			//Log( self$ " UnitControllerAI::MemberSawImpact() WeapMultiplier="$WeapMultiplier, 'MP' );
				
			if ( WargamePawn(instigator) != None )
				SkillMultiplier = GetSkillMultiplier( WargamePawn( instigator ) );
			else
				SkillMultiplier = 1.0;

			//Log( self$ " UnitControllerAI::MemberSawImpact() SkillMultiplier="$SkillMultiplier, 'MP' );

		AddSuppression(
			instigator,
			1.0 //1.0 - FClamp( impactDistance / class'PerceptionImpact'.default.BroadcastRadius, 0.0, 1.0 ))
			* SuppressionSeeImpact
			* PlayerMultiplier
			* SkillMultiplier 
			* WeapMultiplier 
			* MyUnit.GetBoldnessModifier() );
		}

		if ((instigator.Controller != None) && (instigator.Controller.bIsHumanPlayer))
		{
			Level.NumShotsSuppression += 1;
		}
		else if (Level.Game.IsPawnOnSameTeamAsPlayer(instigator))
		{
			Level.NumAIShotsSuppression += 1;
		}
	}
}


//---------------------------------------------------------
//	MemberSawNearbyBullet
//---------------------------------------------------------
function MemberSawNearbyBullet( Pawn instigator, float missDistanceRelative )
{
	local float PlayerMultiplier;
	local float SkillMultiplier, WeapMultiplier;
	//Log( " UnitControllerAI::MemberSawNearbyBullet()", 'MP' );

	//Log( self$ " UnitControllerAI::MemberSawNearbyBullet() instigator="$instigator$" SuppressionNearbyTrace="$SuppressionNearbyTrace$"MyUnit.GetBoldnessModifier()="$MyUnit.GetBoldnessModifier(), 'MP' );

	if (instigator == None)
		return;

	// Human players suppress slightly better than AI pawns.
	if ( instigator.IsHumanControlled() )
		PlayerMultiplier = PlayerShotSuppressionScalar;
	else
		PlayerMultiplier = 1.0;

	//Log( self$ " UnitControllerAI::MemberSawNearbyBullet() PlayerMultiplier="$PlayerMultiplier, 'MP' );

	if( !MyUnit.SameTeamAs( instigator ))
	{
		// TODO might be reported by multiple members.

		// Get nervous about bullets zipping past.
				
		// GBX:naj - Take weapon strengths into account.
		if ( !bNoWhizSup )
		{
			if ( gbxWeapon(instigator.Weapon) != None )
				WeapMultiplier = gbxWeapon( instigator.Weapon ).GetSuppressionMultiplier();
			else
				WeapMultiplier = 1.0;
	
			//Log( self$ " UnitControllerAI::MemberSawNearbyBullet() WeapMultiplier="$WeapMultiplier, 'MP' );

			if ( WargamePawn(instigator) != None )
				SkillMultiplier = GetSkillMultiplier( WargamePawn( instigator ) );
			else
				SkillMultiplier = 1.0;

			//Log( self$ " UnitControllerAI::MemberSawNearbyBullet() SkillMultiplier="$SkillMultiplier, 'MP' );

			AddSuppression( instigator, 
				SuppressionNearbyTrace 
				* WeapMultiplier
				* PlayerMultiplier
				* SkillMultiplier
				* MyUnit.GetBoldnessModifier() 
				//* (1.0 - missDistanceRelative)
				);

			if ((instigator.Controller != None) && (instigator.Controller.bIsHumanPlayer))
			{
				Level.NumShotsSuppression += 1;
			}
			else if (Level.Game.IsPawnOnSameTeamAsPlayer(instigator))
			{
				Level.NumAIShotsSuppression += 1;
			}
		}
	}
}

//---------------------------------------------------------
//	MemberSurprisedByAttacker
//---------------------------------------------------------
event MemberSurprisedByAttacker( gbxPawn instigator, gbxPawn Notifier )
{
	local int nMembers, i;

	// Tell every Mind to set their LastContactTime for this pawn to now.
	nMembers = MyUnit.NumMembers;
	for( i = 0; i < nMembers; ++i )
	{
		if (MyUnit.Members[ i ].Controller.IsA('Mind'))
			Mind( MyUnit.Members[ i ].Controller ).NotifySurpriseAttack( instigator, Notifier );
	}
}

//---------------------------------------------------------
//	GetSkillMultiplier
//---------------------------------------------------------
function float GetSkillMultiplier( WargamePawn Opponent )
{
	local int SkillDiff;

	// Human attackers always do full suppression.  No more, no less.
	if ( Opponent.IsHumanControlled() )
	{
		return 1.0;
	}

	// Get the skill levels of the two units.  Reward an advantage in skill
	// with a larger multiplier.  Equally skilled units see no bonus on either side.
	if ( Opponent != None )
	{
		if ( MyUnit.BaseSkillLevel != Opponent.MyUnit.BaseSkillLevel )
		{
			SkillDiff = Opponent.MyUnit.BaseSkillLevel - MyUnit.BaseSkillLevel;
			switch( SkillDiff )
			{
				case 4:
					return SuppressionMag_Novice;
				case 3:
					return SuppressionMag_Interm;
				case 2:
					return SuppressionMag_Advanced;
				case 1:
					return SuppressionMag_Veteran;
				default:
					return 1.0;				
			}
		}
	}

	return 1.0;
}

//---------------------------------------------------------
//	MemberSawPawnHit
//---------------------------------------------------------
function MemberSawPawnHit( Pawn PawnHit )
{
	//Log( self$ " UnitControllerAI::MemberSawPawnHit() PawnHit="$PawnHit$" SuppressionSeeAllyHit="$SuppressionSeeAllyHit$"MyUnit.GetBoldnessModifier()="$MyUnit.GetBoldnessModifier(), 'MP' );

	if( MyUnit.SameTeamAs( PawnHit ))
	{
		AddSuppression( None, SuppressionSeeAllyHit * MyUnit.GetBoldnessModifier() );
	}
}

//---------------------------------------------------------
//	MemberSawPawnDie
//---------------------------------------------------------
function MemberSawPawnDie( Pawn PawnDied )
{
	//Log( self$ " UnitControllerAI::MemberSawPawnDie() PawnDied="$PawnDied$" SuppressionSeeAllyKilled="$SuppressionSeeAllyKilled$"MyUnit.GetBoldnessModifier()="$MyUnit.GetBoldnessModifier(), 'MP' );

	if( MyUnit.SameTeamAs( PawnDied ))
	{
		// A friend died.
		AddSuppression( None, SuppressionSeeAllyKilled * MyUnit.GetBoldnessModifier() );
	}
}

//---------------------------------------------------------
//	AddSuppression
//---------------------------------------------------------
function AddSuppression( Pawn suppressionInstigator, float Amount )
{
	local float OldSuppression;
	local int nMembers, i;
	local bool humanInstigator;
	local Vector VectToInstigator;
	//Log( self$" UnitControllerAI::AddSuppression() MyUnit.NumMembers="$MyUnit.NumMembers$" MyUnit.BaseSkillLevel="$MyUnit.BaseSkillLevel, 'MP' );

	if( Amount > 0 && MyUnit.NumMembers > 0 && MyUnit.BaseSkillLevel != SKILL_Invincible )
	{
		if( suppressionInstigator != None && suppressionInstigator.IsHumanControlled() )
		{
			humanInstigator = true;
		}
		else
		{
			humanInstigator = false;
		}

		//Log( self$" UnitControllerAI::AddSuppression() humanInstigator="$humanInstigator$ " RawAmount="$Amount, 'MP' );

		if (humanInstigator)
		{
			Amount *= OverallSuppressionScalarPlayer;
		}
		else
		{
			Amount *= OverallSuppressionScalarAI;
		}

		// Suppression is reduced according to the number of members in this unit.
		Amount /= MyUnit.NumMembers;

		//Log( self$" UnitControllerAI::AddSuppression() humanInstigator="$humanInstigator$ " FinalAmount="$Amount, 'MP' );

		OldSuppression = SuppressionLevelAnalog;
		SuppressionLevelAnalog += Amount;


		if ( MyUnit.FormationCenter != None && suppressionInstigator != None )
		{
			VectToInstigator = suppressionInstigator.Location - GetLocation( MyUnit.FormationCenter );
			if ( AverageSuppressionDir.X < 0.0000001f && AverageSuppressionDir.Y < 0.0000001f && AverageSuppressionDir.Z < 0.0000001f )
				AverageSuppressionDir = VectToInstigator;
			else
				AverageSuppressionDir += ( Amount * SuppressionSway * ( VectToInstigator - AverageSuppressionDir ) );
		}
		SuppressionLevelAnalog = FClamp( SuppressionLevelAnalog, 0, 2 );

		// If this is the/a player, flash the indicator.
		if( humanInstigator && MyUnit.MyInWorldIcon != None)
		{
			MyUnit.MyInWorldIcon.FlashPlayerSuppression( Amount );
		}

		// Add this corresponding amount of suppression as fatigue to the AI so that you can "disorient" them by suppressing
		// fire.
		nMembers = MyUnit.NumMembers;
		for( i = 0; i < nMembers; ++i )
		{
			if (MyUnit.Members[ i ].Controller.IsA('Mind') && ( !Level.UseMPStyleFatigue() ) )
			{
				Mind( MyUnit.Members[ i ].Controller ).JogFatigue( WargamePawn( MyUnit.Members[ i ] ).FatigueJog_Suppression );
			}
		}
			
		// GBX:naj - If the unit has just now become suppressed, push their suppression level all the way to 200%.
		if ( OldSuppression < 1.0 && SuppressionLevelAnalog >= 1.0 )
		{
			SuppressionLevelAnalog = 2.0;
			
			// Notify members of suppression.
			nMembers = MyUnit.NumMembers;
			for( i = 0; i < nMembers; ++i )
			{
				if (MyUnit.Members[ i ].Controller.IsA('Mind'))
					Mind( MyUnit.Members[ i ].Controller ).NotifySuppressed();
			}
		}		
	}
}

//---------------------------------------------------------
//	PawnIsOnUnitFlank
//---------------------------------------------------------
function bool PawnIsOnUnitFlank( gbxPawn ThePawn ) 
{ 
	local Vector ToPawn;

	if ( MyUnit.FormationCenter != None && VSizeSquared( AverageSuppressionDir ) > 0.000001f )
	{
		ToPawn = Normal( ThePawn.Location - GetLocation( MyUnit.FormationCenter ) );
		return ( ToPawn dot Normal( AverageSuppressionDir ) <= 0.2588f ) ;
	}
	else
	{
		return false;
	}
}

//---------------------------------------------------------
//	DoSuppressionGrenade
//---------------------------------------------------------
function DoSuppressionGrenade()
{
	AddSuppression( None, 3.0 );
}


//---------------------------------------------------------
//	DoFleeTNT
//---------------------------------------------------------
//NAC: function added to tell members of my unit to flee TNT while in Multiplayer
function DoFleeTNT(gbxExplosive Tnt)
{
	local int i, nMembers;
	local MultiplayerUnit mpUnit;
	
	// Notify members of the TNT
	ForEach DynamicActors(class'MultiplayerUnit', mpUnit)
	{
		if ( mpUnit != MyUnit )	// Don't add local player's unit
		{
			if ( mpUnit.AnyLivingMembers() )
			{
				if (mpUnit.SameTeamAsUnit(MyUnit))
				{
					//now get the number of members in this unit
					nMembers = mpUnit.NumMembers;
					//loop through the unit and tell each mind to flee
					for( i = 0; i < nMembers; ++i )
					{
						if (mpUnit.Members[ i ].Controller.IsA('Mind'))
						{	
							Mind( mpUnit.Members[ i ].Controller ).SeeTNT(TNT);
						}
					}
				}
			}
		}
	}


}


//---------------------------------------------------------
//	TNTResumeCombat
//---------------------------------------------------------
//NAC: function added to tell members of my unit to go back to combat state and forget about TNT
function TNTResumeCombat()
{
	local int i, nMembers;
	local MultiplayerUnit mpUnit;
	
	// Notify members of the TNT
	ForEach DynamicActors(class'MultiplayerUnit', mpUnit)
	{
		if ( mpUnit != MyUnit )	// Don't add local player's unit
		{
			if ( mpUnit.AnyLivingMembers() )
			{
				if (mpUnit.SameTeamAsUnit(MyUnit))
				{
					//now get the number of members in this unit
					nMembers = mpUnit.NumMembers;
					//loop through the unit and tell each mind to flee
					for( i = 0; i < nMembers; ++i )
					{
						if (mpUnit.Members[ i ].Controller.IsA('Mind'))
						{	
							Mind( mpUnit.Members[ i ].Controller ).CleanTNT();
							Mind( mpUnit.Members[ i ].Controller ).GoToState('InCombat');

						}
					}
				}
			}
		}
	}


}

//---------------------------------------------------------
//	DoGradedSuppressionGrenade
//---------------------------------------------------------
function DoGradedSuppressionGrenade( float Intensity ) 
{
	//Log( " UnitControllerAI::DoGradedSuppressionGrenade() Intensity="$Intensity, 'MP' );
	AddSuppression( None, 2.0f * Intensity );
}

//---------------------------------------------------------
//	GetSuppressionLevel
//---------------------------------------------------------
function ESuppressionLevel GetSuppressionLevel()
{
	if( SuppressionLevelAnalog < 1.0 )
	{
		return SL_UNSUPPRESSED;
	}
	else
	{
		return SL_SUPPRESSED;
	}
}

//---------------------------------------------------------
//	GetSuppressionLevelAnalog
//---------------------------------------------------------
function float GetSuppressionLevelAnalog()
{
	return SuppressionLevelAnalog;
}

function ResetSuppressionLevelAnalog()
{
	SuppressionLevelAnalog = 0.0;
}
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// COMMON STATE-OVERRIDE FUNCTIONS ////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////

//---------------------------------------------------------
//	BeginState
//---------------------------------------------------------
function BeginState()
{
//	Log( name $ "<" $ GetStateName() $ ">.BeginState()", 'Unit' );
}

//---------------------------------------------------------
//	EndState
//---------------------------------------------------------
function EndState()
{
//	Log( name $ "<" $ GetStateName() $ ">.EndState()", 'Unit' );
}

//---------------------------------------------------------
//	GetSmallestDistItemInMoveOutSequence
//---------------------------------------------------------
function int GetSmallestDistItemInMoveOutSequence()
{
	local int i;
	local float smallestDist;
	local int iSmallestItem;

	iSmallestItem = -1;

	for( i = 0; i < MoveOutSequence.Length; ++i )
	{
		if( iSmallestItem < 0 || MoveOutSequence[ i ].Distance < smallestDist )
		{
			smallestDist = MoveOutSequence[ i ].Distance;
			iSmallestItem = i;
		}
	}

	return iSmallestItem;
}

//---------------------------------------------------------
//	SpawnPerceptionPlayerHit
//---------------------------------------------------------
function SpawnPerceptionPlayerHit( gbxPawn PlayerPawn )
{
	local PerceptionPawnHit percep;
	percep = new( None ) class'PerceptionPawnHit';
	percep.PawnHit = PlayerPawn;
	PlayerPawn.PostGBXMessage( percep );
}

//---------------------------------------------------------
//	SpawnPerceptionPlayerWarningShot
//---------------------------------------------------------
function SpawnPerceptionPlayerWarningShot( gbxPawn PlayerPawn )
{
	local PerceptionPawnHit percep;
	percep = new( None ) class'PerceptionPawnHit';
	percep.PawnHit = PlayerPawn;
	percep.bWarningShot = true;
	PlayerPawn.PostGBXMessage( percep );
}


function bool IsAssaulting( optional Unit AssaultedUnit )
{
	return WantsToAssault() && ( AssaultedUnit == None || AssaultedUnit == MyUnit.AssignedTargetUnit );
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	bHidden=true
	bStatic=false
	TimerInterval=1.0

	SuppressionDecayGray_Novice=0.10
	SuppressionDecayGray_Interm=0.15
	SuppressionDecayGray_Advanced=0.25
	SuppressionDecayGray_Veteran=0.22
	
	SuppressionDecayRed_Novice=0.12
	SuppressionDecayRed_Interm=0.23
	SuppressionDecayRed_Advanced=0.35
	SuppressionDecayRed_Veteran=0.45

	SuppressionMag_Novice=1.0	// Difficulty manager will set these values properly.
	SuppressionMag_Interm=1.0
	SuppressionMag_Advanced=1.0
	SuppressionMag_Veteran=1.0

	IconLerpAlpha=0.1		

	KnownEnemyUnitsRefreshInterval = 10.0;
	KnownEnemyUnitsTimeout = 30.0;

	MaxImpactDistance=1000

	SuppressionSeeAllyHit=0.5
	SuppressionSeeAllyKilled=2  //DLEVY 1/4/05 Change from 1.0 so get max supression when Ally killed 
	SuppressionSeeImpact=0.125
	SuppressionNearbyTrace=0.1

	OverallSuppressionScalarPlayer=0.6 // Multiplayer wants to tweak player and AI overall independently 2004-06-02 JWS
	OverallSuppressionScalarAI=0.4

	SufficientPursuitVantageRatio=0.50
	InsufficientPursuitVantageRatio=0.34

	HoverHeight=120

	PlayerShotSuppressionScalar=0.9		// was 1.6
	AIShotSuppressionScalar=1.0
	
	OpBurstDuration=3.0
	TargetOrderOpBurstDuration=20.0

	SuppressionSway=0.75
}
