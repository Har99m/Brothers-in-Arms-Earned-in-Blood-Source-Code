//=============================================================================
// Infantry Unit AI Controller.  Handles all squad-level AI behavior, which mainly 
// includes the behavior necessary to carry out squad commands (move/target/assault).
//
// Author: Jeff Wofford, Gearbox Software.
//=============================================================================
class UnitControllerAIInfantry extends UnitControllerAI
	native;

cpptext
{
	virtual UBOOL IsBerserk();
}

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
struct native GrenadeAttackCacheEntry
{
	var Vector			AttackLocation;
	var float			LastAttackTime;
};

var private bool LeaderDoMoveGesture;
var private gbxPawn ClosestPawnToFCenter;
var private float ClosestPawnToFCenterDist, PawnToFCenterDist;

// Grenade attack management
var array< GrenadeAttackCacheEntry > GrenadeAttackCache;
var bool	bStartReportingGrenades;
var() float	MinGrenadeAttackInterval;		// Minimum amount of time to wait between grenade attacks
var() float MinLocalGrenadeAttackInterval;	// Minimum amount of time to wait between grenade attacks in a particular location
var() float	GrenadeAttackLocationDelta;		// Distance from an attack location considered unique
var	  int   LastGrenadeAttackTime;			// Cache entry for last grenade attack

var() float MoveoutGestureThreshold;		// Moveout sound and animation will not play if movement order is less than this many units
var() name	MoveoutGestureAnim;
var() name	OnMeGestureAnim;
var() name	AttackGestureAnim;
var() name	AssaultGestureAnim;
var() name	RushEnemyGestureAnim;

var() name	MoveoutGestureSpeech;
var() name	OnMeGestureSpeech;
var() name	AcknowledgeOrderSpeech;
var() name	AcknowledgeTargetOrderSpeech;
var() name	AttackGestureSpeech;
var() name	AssaultOrderSpeech;
var() name	FallInOrderSpeech;

//var float	NextCoveringFireSpeakTime;
//var float	CoveringFireSpeakInterval;

var float	TerrifiedStartTime;
var float	TerrifiedDuration;
var float	BerserkStartTime;
var float	BerserkDuration;

//---------------------------------------------------------
//	OrderTarget
//---------------------------------------------------------
function OrderTarget( Unit targetUnit )
{
	Super.OrderTarget(targetUnit);

	// Have the leader obey the order.
	if ( !MyUnit.Leader.IsHumanControlled() )
	{
		if (Level.Game.bHoldFire && (MyUnit.Leader.PawnTeam == TEAM_US))  // is this game configured to hold fire?...
		{
			Level.Game.fHoldFireTime = Level.TimeSeconds;  // let 'em have it!
		}

		if ( MyUnit.GetNumLivingMembers() > 1 )
		{
			Level.TheAISpeechManager.PlaySpeech( 
				MyUnit.Leader, 
				MyUnit.SuperUnit.Leader,	// hoping this is the player
				'OrderAttack',
				,
				, 
				1.0, 
				MyUnit, 
				5.0, 
				0.5
			);
		}
		else
		{
			Level.TheAISpeechManager.PlaySpeech( 
				MyUnit.Leader, 
				MyUnit.SuperUnit.Leader,	// hoping this is the player
				'OrderResponse'
				,
				,
				, 
				2.0, 
				MyUnit, 
				5.0, 
				0.5
			);
		}
	}

	// Have the other members acknowledge the leader.
	FollowersAcknowledgeOrder( AcknowledgeTargetOrderSpeech, 4.0, 7.0, MyUnit );

	//NextCoveringFireSpeakTime = Level.TimeSeconds + CoveringFireSpeakInterval;
	ResetGrenadeAttackTimes();
}

//---------------------------------------------------------
//	OrderFallIn
//---------------------------------------------------------
function OrderFallIn()
{
	Super.OrderFallIn();

	// Have the leader obey the order.
	if ( !MyUnit.Leader.IsHumanControlled() )
	{
		if ( MyUnit.GetNumLivingMembers() > 1 )
		{
			Level.TheAISpeechManager.PlaySpeech( 
				MyUnit.Leader, 
				MyUnit.SuperUnit.Leader,	// hoping this is the player
				'OrderFallIn',
				,
				, 
				1.00, 
				MyUnit, 
				5.0, 
				0.5
			);
		}
		else
		{
			Level.TheAISpeechManager.PlaySpeech( 
				MyUnit.Leader, 
				MyUnit.SuperUnit.Leader,	// hoping this is the player
				'OrderResponse',
				,
				, 
				2.00, 
				MyUnit, 
				5.0, 
				0.5
			);
		}
	}

	// Have the other members acknowledge the leader.
	FollowersAcknowledgeOrder( AcknowledgeOrderSpeech, 4.0, 7.0, MyUnit );

	//NextCoveringFireSpeakTime = 0.0;
}

//---------------------------------------------------------
//	OrderAssault
//---------------------------------------------------------
function OrderAssault( Unit targetUnit )
{
	Super.OrderAssault( targetUnit );

	// Have the leader obey the order.
	if ( !MyUnit.Leader.IsHumanControlled() )
	{
		if (Level.Game.bHoldFire && (MyUnit.Leader.PawnTeam == TEAM_US))  // is this game configured to hold fire?...
		{
			Level.Game.fHoldFireTime = Level.TimeSeconds;  // let 'em have it!
		}

		if ( MyUnit.GetNumLivingMembers() > 1 )
		{
			Level.TheAISpeechManager.PlaySpeech( 
				MyUnit.Leader, 
				MyUnit.SuperUnit.Leader,	// hoping this is the player
				'OrderAssault',
				,
				, 
				1.00, 
				MyUnit, 
				5.0, 
				0.5
			);
		}
		else
		{
			Level.TheAISpeechManager.PlaySpeech( 
				MyUnit.Leader, 
				MyUnit.SuperUnit.Leader,	// hoping this is the player
				'OrderResponse',
				,
				, 
				2.00, 
				MyUnit, 
				5.0, 
				0.5
			);
		}
	}

	// Have the other members acknowledge the leader.
	FollowersAcknowledgeOrder( AcknowledgeOrderSpeech, 4.0, 7.0, MyUnit );

	//NextCoveringFireSpeakTime = 0.0;

	// Let the enemy know he's being assaulted.
	targetUnit.MyUnitController.NotifyBeingAssaulted( MyUnit );

	GoBerserk();

	GotoState( 'Assaulting' );
}

//---------------------------------------------------------
//	OrderMove
//---------------------------------------------------------
function OrderMove( ActorLite FORMC, optional bool bAddToQueue )
{
	Super.OrderMove( FORMC, bAddToQueue );

	if ( MyUnit != None && MyUnit.Leader != None )
	{
		if ( !MyUnit.Leader.IsHumanControlled() )
		{
			if ( MyUnit.GetNumLivingMembers() > 1 )
			{
				Level.TheAISpeechManager.PlaySpeech( 
					MyUnit.Leader, 
					MyUnit.SuperUnit.Leader,	// hoping this is the player
					'OrderMove',
					,
					, 
					1.0, 
					MyUnit, 
					3.0, 
					0.5
				);
			}
			else
			{
				Level.TheAISpeechManager.PlaySpeech( 
					MyUnit.Leader, 
					MyUnit.SuperUnit.Leader,	// hoping this is the player
					'OrderResponse',
					,
					, 
					2.0, 
					MyUnit, 
					3.0, 
					0.5
				);
			}
		}

		// Have the other members acknowledge the order.
		FollowersAcknowledgeOrder( AcknowledgeOrderSpeech, 3.0, 5.0, MyUnit );

		//NextCoveringFireSpeakTime = 0.0;
	}
}

//---------------------------------------------------------
//	NotifyFormationCenterChange
//---------------------------------------------------------
function NotifyFormationCenterChange(int NumMembersInRadius)
{
	Super.NotifyFormationCenterChange( NumMembersInRadius );
	GotoState( 'MovingOut' );
}


//---------------------------------------------------------
//	Timer
//---------------------------------------------------------
simulated function Timer()
{
	local int x, antiVehicleIndex;
	//local float Delay;	
	local bool /*bCantHitTargetUnit, */bHaveAntiVehicleDude;

	Super.Timer();

	// Decide whether to tell the player that we can't hit our assigned target unit.
	/*
	if ( MyUnit.HasTargetOrder() && MyUnit.TimeSinceTargetOrderGiven() > 6.0 )
	{
		bCantHitTargetUnit = true;

		// Logic: Look at each of the unit's members.  If he has been shooting well at a member of the target unit,
		// then do nothing.  Otherwise, our guys are having trouble shooting at the assigned target unit.
		for ( x=0; x < MyUnit.NumMembers; ++x )
		{
			if ( MyUnit.Members[x].Controller != None && MyUnit.Members[x].Controller.IsA( 'Mind' ) )
			{
				if ( !Mind( MyUnit.Members[x].Controller).HasHadVantageProblems() )
				{
					// Has this member shot at an enemy in the assigned unit in the last 10 seconds?
					// If so, then we aren't having problems obeying this order.
					if ( Level.TimeSeconds <= ( Mind( MyUnit.Members[x].Controller ).GetTimeLastShotAtAssignedUnit() + 20.0f ) )
					{
						bCantHitTargetUnit = false;
						break;
					}
				}				
			}
		}

		if ( bCantHitTargetUnit )
		{
			// Pick a member at random to deliver the bad news that we can't hit anyone.
			Level.TheAISpeechManager.PlaySpeech( MyUnit.Members[ Rand( MyUnit.NumMembers ) ], 'CantHitTarget',,, Delay, MyUnit, 3.0, 15.0 );
		}
	}
	*/

	// If unit is op-bursting due to a target order, make sure they routinely say lines like, "Keep up the fire!"
	// If unit has only one member, though, don't do this--most of the lines assume multiple members.
	/*
	if (	NextCoveringFireSpeakTime > 0 && Level.TimeSeconds > NextCoveringFireSpeakTime && 
			MyUnit.NumMembers > 1 && MyUnit.HasTargetOrder() && HasFreeOpBurst() )
	{
		Delay = 0.0;
		for ( x=0; x < MyUnit.NumMembers; ++x )
		{
			if ( MyUnit.Members[x] != MyUnit.Leader )
			{
				Level.TheAISpeechManager.PlaySpeech( MyUnit.Members[x], 'CoveringFire',,, Delay, MyUnit, 3.0, 0.5);
				Delay += 0.5;
			}
		}

		NextCoveringFireSpeakTime = Level.TimeSeconds + CoveringFireSpeakInterval;
	}
	*/

	antiVehicleIndex = -1;
	bHaveAntiVehicleDude = false;

	// Make sure at least one member with an anti-vehicle weapon is told to prioritize vehicle targets, if he's not alone.
	if( MyUnit.GetNumLivingMembers() > 1 )
	{
		for ( x=0; x < MyUnit.NumMembers; ++x )
		{
			if( !MyUnit.Members[x].IsDead() && MyUnit.Members[x].Weapon != None && gbxWeapon(MyUnit.Members[x].Weapon) != None && gbxWeapon(MyUnit.Members[x].Weapon).bDamagesVehicles )
			{
				if( MyUnit.Members[x].bPrioritizeVehicles )
				{
					bHaveAntiVehicleDude = true;
					break;
				}
				else
				{
					if( antiVehicleIndex < 0 )
					{
						// Remember the first member that has one of these weapons
						antiVehicleIndex = x;
					}
				}
			}
		}

		if( !bHaveAntiVehicleDude && antiVehicleIndex >= 0 )
		{
			MyUnit.Members[antiVehicleIndex].bPrioritizeVehicles = true;
		}
	}
	else if( MyUnit.GetNumLivingMembers() == 1 )
	{
		MyUnit.Members[0].bPrioritizeVehicles = false;
	}
}

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// GRENADE ATTACK MANAGEMENT /////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////

//---------------------------------------------------------
//	GetGrenadeAttackCacheIndex
//---------------------------------------------------------
function int GetGrenadeAttackCacheIndex( Vector AttackLocation )
{
	local int i;

	for( i = 0; i < GrenadeAttackCache.Length; i++ )
	{
		if( VSize(GrenadeAttackCache[i].AttackLocation - AttackLocation) < GrenadeAttackLocationDelta )
			return i;
	}

	return -1;
}

//---------------------------------------------------------
//	AddGrenadeAttackCacheEntry
//---------------------------------------------------------
function int AddGrenadeAttackCacheEntry( Vector AttackLocation )
{
	local int nIndex;

	GrenadeAttackCache.Length = GrenadeAttackCache.Length + 1;

	nIndex = GrenadeAttackCache.Length - 1;
	GrenadeAttackCache[ nIndex ].AttackLocation = AttackLocation;
	GrenadeAttackCache[ nIndex ].LastAttackTime = Level.TimeSeconds;

	return nIndex;
}

//---------------------------------------------------------
//	CleanGrenadeAttackCache
//---------------------------------------------------------
function bool CleanGrenadeAttackCache()
{
	local int i;

	for( i = 0; i < GrenadeAttackCache.Length; i++ )
	{
		if( Level.TimeSeconds - GrenadeAttackCache[i].LastAttackTime > MinLocalGrenadeAttackInterval )
		{
			GrenadeAttackCache.Remove( i, 1 );
			return true;
		}
	}
}

//---------------------------------------------------------
//	IsAnyGrenadeAttackAllowed
//---------------------------------------------------------
function bool IsAnyGrenadeAttackAllowed()
{
	//LogSelective( "IsAnyGrenadeAttackAllowed(): "$(Level.TimeSeconds - LastGrenadeAttackTime >= MinGrenadeAttackInterval) );
	//return ( Level.TimeSeconds - LastGrenadeAttackTime >= MinGrenadeAttackInterval );
	return ( LastGrenadeAttackTime == 0.0 || 
			( Level.TimeSeconds - LastGrenadeAttackTime ) >= MinGrenadeAttackInterval );
}

//---------------------------------------------------------
//	IsGrenadeAttackAllowed
//---------------------------------------------------------
function bool IsGrenadeAttackAllowed( Vector TargetLocation )
{
	local int AttackIndex;

	// Clean the cache first
	while( CleanGrenadeAttackCache() );

	// Check global time first
	if( Level.TimeSeconds - LastGrenadeAttackTime < MinGrenadeAttackInterval )
	{
		return false;
	}

	AttackIndex = GetGrenadeAttackCacheIndex( TargetLocation );

	// New entry
	if( AttackIndex < 0 )
	{
		// set global entry
		AddGrenadeAttackCacheEntry( TargetLocation );
		LastGrenadeAttackTime = Level.TimeSeconds;
		return true;
	}

	// Check local time
	if( Level.TimeSeconds - GrenadeAttackCache[ AttackIndex ].LastAttackTime > MinLocalGrenadeAttackInterval )
	{
		GrenadeAttackCache[ AttackIndex ].LastAttackTime = Level.TimeSeconds;
		GrenadeAttackCache[ AttackIndex ].AttackLocation = TargetLocation;
		LastGrenadeAttackTime = Level.TimeSeconds;
		return true;
	}

	return false;
}

//---------------------------------------------------------
//	ResetGrenadeAttackTimes
//---------------------------------------------------------
// Force the pawn to throw a grenade, even if he just did already.
function ResetGrenadeAttackTimes()
{
	local int i;

	LastGrenadeAttackTime = 0.0;

	for( i = 0; i < GrenadeAttackCache.Length; i++ )
	{
		GrenadeAttackCache[ i ].LastAttackTime = 0.0;
	}
}

//---------------------------------------------------------
//	FollowersAcknowledgeOrder
//---------------------------------------------------------	
function FollowersAcknowledgeOrder( name SpeechName, float BaseDelay, float WaitTime, Object Regarding )
{
	local int x;
	local float Delay;

	Delay = BaseDelay;
	for ( x=0; x < MyUnit.NumMembers; ++x )
	{
		if ( MyUnit.Members[x] != MyUnit.Leader )
		{
			Level.TheAISpeechManager.PlaySpeech( 
				MyUnit.Members[x], 
				MyUnit.SuperUnit.Leader,	// hoping this is the player
				SpeechName,
				,
				, 
				Delay, 
				Regarding, 
				WaitTime, 
				0.5
			);
			Delay += 0.5;
		}
	}
}


//---------------------------------------------------------
//	Terror and response to being assaulted.
//---------------------------------------------------------	
function NotifyBeingAssaulted( Unit AssaultingUnit )
{
	// When a unit is assaulted, if it is suppressed it becomes "terrified" for a few seconds.
	if( GetSuppressionLevel() == SL_SUPPRESSED )
	{
		BecomeTerrified();
	}
}

function BecomeTerrified()
{
	// MP pawns do not become terrified.
	if ( Level.UseMPStyleFatigue() )
		return;

	if( !IsTerrified() )
	{
		TerrifiedStartTime = Level.TimeSeconds;
	}
}

function bool IsTerrified()
{
	// MP pawns do not become terrified.
	if ( Level.UseMPStyleFatigue() )
		return false;

	if( GetSuppressionLevel() == SL_SUPPRESSED && TerrifiedStartTime > 0 && Level.TimeSeconds - TerrifiedStartTime <= TerrifiedDuration )
	{
		return true;
	}
}

function GoBerserk()
{
	if( !IsBerserk() )
	{
		BerserkStartTime = Level.TimeSeconds;
	}
}

function bool IsBerserk()
{
	if( BerserkStartTime > 0 && Level.TimeSeconds - BerserkStartTime <= BerserkDuration )
	{
		return true;
	}
	else
	{
		return false;
	}
}


///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// UNIT STATES ////////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////


//=========================================================
//	State MovingOut
//=========================================================
state MovingOut
{

	//---------------------------------------------------------
	//	CalculateMoveOutSequence (MovingOut)
	//---------------------------------------------------------	
	function bool CalculateMoveOutSequence()
	{
		local bool bAtLeastOneMoving;
		local int i;

		MoveOutSequence.Length = MyUnit.NumMembers;

		for( i = 0; i < MyUnit.NumMembers; ++i )
		{
			MoveOutSequence[i].Member = MyUnit.Members[i];

			// Reject dead or null members.
			if( MyUnit.Members[i] == None || MyUnit.Members[i].bDeleteMe )
				continue;

			// How far is this member from the new formation center?
			if (MyUnit.FormationCenter.bIsNavigationPoint)
				PawnToFCenterDist = VSize(MyUnit.Members[i].Location - NavigationPoint(MyUnit.FormationCenter).Location);
			else if (MyUnit.FormationCenter.bIsNavigationPointLite)
				PawnToFCenterDist = VSize(MyUnit.Members[i].Location - NavigationPointLite(MyUnit.FormationCenter).Location);

			MoveOutSequence[i].Distance = PawnToFCenterDist;

			// Find the closest member to the new location
			if(  PawnToFCenterDist < ClosestPawnToFCenterDist || ClosestPawnToFCenterDist < 0  )
			{
				ClosestPawnToFCenter = MyUnit.Members[i];
				ClosestPawnToFCenterDist = PawnToFCenterDist;
			}

			// At least one member must be outside of the threshold for the leader to gesture.  Don't gesture if we're
			// attached to our Super Unit (we're just following).
			if( PawnToFCenterDist > MoveoutGestureThreshold && !MyUnit.IsAttachedToSuperUnit() )
			{
				bAtLeastOneMoving = true;
			}
		}

		return bAtLeastOneMoving;
	}

	//---------------------------------------------------------
	//	PlayLeaderGesture (MovingOut)
	//---------------------------------------------------------	
	function bool PlayLeaderGesture()
	{
		// If the leader is closest, he will use the "On Me!" gesture.  Otherwise, the "Move Out!" gesture
		if( ClosestPawnToFCenter == MyUnit.Leader )
		{
			return WargamePawn(MyUnit.Leader).PlayGestureAnim( OnMeGestureAnim, true );
		}
		else
		{
			return WargamePawn(MyUnit.Leader).PlayGestureAnim( MoveoutGestureAnim, true );
		}
	}	

	//---------------------------------------------------------
	//	MoveOutOneMember (MovingOut)
	//---------------------------------------------------------	
	function bool MoveOutOneMember( out int MemberToMove )
	{
		local gbxPawn aMember;

		MemberToMove = GetSmallestDistItemInMoveOutSequence();		// TODO Nasty O(N^2) sort algorithm.

		if ( MemberToMove < 0 )
		{
			return false;
		}

		aMember = MoveOutSequence[ MemberToMove ].Member;
		
		if ( aMember != None && aMember.Controller != None )
		{
			if ( aMember.Controller.IsA('gbxAIController') )
			{
				gbxAIController( aMember.Controller ).NotifyFormationCenterChange();
			}
		}

		return true;
	}

//-----------------------------------------
Begin:		// ( state MovingOut )
//-----------------------------------------

	// Initialize not-so-local variables
	ClosestPawnToFCenter = None;
	ClosestPawnToFCenterDist = -1.0;

	// Find the order in which members will move out.
	LeaderDoMoveGesture = CalculateMoveOutSequence();

	Sleep( 0.25 );  // slight delay before leader begins rotating

	// Should the leader gesture?  Start rotating the leader in the desired movement direction...
	if( MyUnit.NumMembers > 1 && LeaderDoMoveGesture && WargamePawn(MyUnit.Leader) != None )
	{
		if (Mind(MyUnit.Leader.Controller) != None)
		{
			Mind(MyUnit.Leader.Controller).FacingVector = GetLocation(MyUnit.FormationCenter);
			Mind(MyUnit.Leader.Controller).SetFacingPolicy(FACE_Vector);
		}
	}

	// Wait for player to finish signalling.
	Sleep( 0.50 );

	// Should the leader gesture?
	if( MyUnit.NumMembers > 1 && LeaderDoMoveGesture && WargamePawn(MyUnit.Leader) != None )
	{
		if ( PlayLeaderGesture() )
		{			
			// Allow unit leader to finish giving assault command
			Sleep( 1.5 );
		}
	}	

	// Send each unit member to new navpoints within a radius of the new formation center, in order of proximity to new FORMC.
	while( MoveOutSequence.Length > 0 )
	{
		if ( MoveOutOneMember( iCount ) )
		{
			Sleep( RandRange( 0.25, 0.75 ));
			MoveOutSequence.Remove( iCount, 1 );
		}		
	}

	GotoState('');
}

//---------------------------------------------------------
//	StopAssault
//---------------------------------------------------------	
function StopAssault()
{
	local int i;

	Super.StopAssault();

	if ( GetAssaultDestination() == MyUnit.FormationCenter )
	{
		MyUnit.SetFormationCenter( MyUnit.PreviousFormationCenter );
		
		for( i = 0; i < MyUnit.NumMembers; ++i )
		{
			Mind( MyUnit.Members[i].Controller ).NotifyFormationCenterChange();
		}
	}
}

//=========================================================
//	State Assaulting
//=========================================================
state Assaulting extends MovingOut
{	
	//---------------------------------------------------------
	//	PlayLeaderGesture (Assaulting)
	//---------------------------------------------------------	
	function bool PlayLeaderGesture()
	{
		if ( !MyUnit.Leader.IsHumanControlled() )
		{
			Level.TheAISpeechManager.PlaySpeech( 
				MyUnit.Leader,
				MyUnit.SuperUnit.Leader,
				'Moving',
				,
				, 
				0.2, 
				MyUnit, 
				3.0, 
				0.5
			);
			return Mind( MyUnit.Leader.Controller ).RequestPlayGesture( AssaultGestureAnim, true );
		}		
		
		return false;
	}

	//---------------------------------------------------------
	//	CancelLeaderGesture (Assaulting)
	//---------------------------------------------------------	
	function CancelLeaderGesture()
	{
		Mind( MyUnit.Leader.Controller ).RequestPlayGesture( '', false );
	}

	//---------------------------------------------------------
	//	PlayLeaderGestureRushTarget (Assaulting)
	//---------------------------------------------------------	
	function bool PlayLeaderGestureRushTarget()
	{
		if ( !MyUnit.Leader.IsHumanControlled() )
		{
			Level.TheAISpeechManager.PlaySpeech( 
				MyUnit.Leader,	
				MyUnit.SuperUnit.Leader,
				'OrderAssault',
				,
				, 
				0.2, 
				MyUnit, 
				3.0, 
				0.5
			);
			return Mind( MyUnit.Leader.Controller ).RequestPlayGesture( RushEnemyGestureAnim, true );
		}

		return false;
	}

	//---------------------------------------------------------
	//	NotifyFormationCenterChange (Assaulting)
	//---------------------------------------------------------	
	function NotifyFormationCenterChange(int NumMembersInRadius)
	{
		if( MyUnit != None && MyUnit.FormationCenter != None )
		{
			// clear out the FormationPath array (remove all elements)...
			MyUnit.FormationPath.Remove( 0, MyUnit.FormationPath.Length );

			BuildFormationNavPointCache(NumMembersInRadius);
		}
	}

	//---------------------------------------------------------
	//	InitGrenadeReports (Assaulting)
	//---------------------------------------------------------	
	function InitGrenadeReports()
	{
		local int i, j;
		local bool bAddEntry;
		local int idx;

		GrenadeReports.Remove( 0, GrenadeReports.Length );

		// First, check if the grenade reports array needs to have new entries added.
		for( i = 0; i < MyUnit.NumMembers; ++i )
		{
			bAddEntry = true;
						
			for ( j = 0; j < GrenadeReports.Length; ++j )
			{
				if ( GrenadeReports[j].Member == MyUnit.Members[i] && !MyUnit.Members[i].IsDead() )
				{
					// This member already in the Grenade Reports list.
					bAddEntry = false;
					break;
				}
			}

			if ( bAddEntry )
			{
				idx = GrenadeReports.Length;
				GrenadeReports.Length = GrenadeReports.Length + 1;	// Implicitly adds new element to the array
				GrenadeReports[ idx ].Member = MyUnit.Members[i];				
			}
		}

		// Finally, prepare all entries for a new Assault session.
		for ( j = 0; j < GrenadeReports.Length; ++j )
		{
			GrenadeReports[ j ].bReported = false;
			GrenadeReports[ j ].bIsThrowing = false;
			GrenadeReports[ j ].bGrenadeExploded = false;
		}
	}

	//---------------------------------------------------------
	//	MoveOutOneMember (MovingOut)
	//---------------------------------------------------------	
	function bool MoveOutOneMember( out int MemberToMove )
	{
		local gbxPawn aMember;

		MemberToMove = GetSmallestDistItemInMoveOutSequence();		// TODO Nasty O(N^2) sort algorithm.

		if ( MemberToMove < 0 )
		{
			return false;
		}

		aMember = MoveOutSequence[ MemberToMove ].Member;
		
		if ( aMember != None && aMember.Controller != None )
		{
			if ( aMember.Controller.IsA('gbxAIController') )
			{
				gbxAIController( aMember.Controller ).NotifyAssaultCommand();
			}
		}

		return true;
	}

	//---------------------------------------------------------
	//	SetOneOffTimer (Assaulting)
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
	//	Timer (Assaulting)
	//---------------------------------------------------------	
	// Handle "one-off" timer requests.
	simulated function Timer()
	{
		if ( bWaitForTimer )
		{
			LogSelective( "Timer." );
			bWaitForTimer = false;
			
			if(TimerRate != TimerInterval)
				SetTimer( TimerInterval, true );
			//SetTimer( TimerInterval, false );
		}
		else
		{
			Super.Timer();
		}
	}

	//---------------------------------------------------------
	//	StopAssault (Assaulting)
	//---------------------------------------------------------	
	function StopAssault()
	{
		Super.StopAssault();

		CancelLeaderGesture();

		GotoState( '' );
	}

//-----------------------------------------
Begin:		// ( state Assaulting )
//-----------------------------------------

	// Wait for player to finish signalling.
	LogSelective( "<statecode>: waiting for player to finish signalling." );
	Sleep( 0.75 );

	// Should the leader gesture?
	if( MyUnit.NumMembers > 1 && WargamePawn(MyUnit.Leader) != None )
	{		
		LogSelective( "<statecode>: Attempting to make the leader gesture." );
		PlayLeaderGesture();		
	}

	// Rush the enemy.
	LogSelective( "<statecode>: Setting new formation center." );

	bAssaultThisTarget = true;
	MyUnit.SetFormationCenter( GetAssaultDestination() );	// Will call my NotifyFormationCenterChange() function indirectly.

	CalculateMoveOutSequence();
	
	while( MoveOutSequence.Length > 0 )
	{
		if ( MoveOutOneMember( iCount ) )
		{
			MoveOutSequence.Remove( iCount, 1 );
		}		
	}

	GotoState( '' );
}

function bool TryToStealTeammatesNavPoint( gbxPawn aMember, out gbxPawn Teammate, out ActorLite NewNavPoint ) 
{
	local int i;

	if ( aMember == None )
		return false;

	for( i = 0; i < MyUnit.NumMembers; ++i )
	{		
		Teammate = MyUnit.Members[i];
		if ( Teammate != None && Teammate != aMember && Teammate.MyClaimedNavPoint != None )
		{
			if ( aMember.HasBetterWeaponThan( Teammate ) )
			{
				if ( Teammate.Controller != None && Teammate.Controller.IsA( 'Mind' ) )
				{
					if ( !Mind( Teammate.Controller ).IsNavigating() && Mind( Teammate.Controller ).HasBeenShootingWell() )
					{
						NewNavPoint = Teammate.MyClaimedNavPoint;
						Teammate.UnClaimNavPoint();						
						aMember.ClaimNavPoint( NewNavPoint );

						Mind( Teammate.Controller ).NavigationPointStolen( NewNavPoint );

						return true;
					}
				}
			}
		}
	}

	NewNavPoint = None;
	Teammate = None;
	return false;
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	MinGrenadeAttackInterval=5.0
	MinLocalGrenadeAttackInterval=10.0
	GrenadeAttackLocationDelta=512.0

	MoveoutGestureThreshold=1024.0
	
	MoveoutGestureAnim=standing_gesture_move	
	OnMeGestureAnim=standing_gesture_move
	AttackGestureAnim=standing_gesture_target
	AssaultGestureAnim=standing_gesture_fire
	RushEnemyGestureAnim=standing_gesture_move
	
	MoveoutGestureSpeech=MoveOutLeader
	OnMeGestureSpeech=MoveOutLeader		
	AcknowledgeOrderSpeech=OrderResponse
	AcknowledgeTargetOrderSpeech=TargetOrderResponse
	AttackGestureSpeech=TargetOrderLeader
	AssaultOrderSpeech=AssaultLeader
	FallInOrderSpeech=MoveOutLeader

	TerrifiedDuration=10.0
	BerserkDuration=6.0
}