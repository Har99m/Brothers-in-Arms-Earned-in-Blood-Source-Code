class MindHalftrackPassenger extends Mind;

var Halftrack MyHalftrack;


//---------------------------------------------------------
//	PostNetBeginPlay
//---------------------------------------------------------
function PostNetBeginPlay()
{
	local float ThinkStart;

	Super.PostNetBeginPlay();

	Level.MessageManager.AddListener( Self );

	FiringController = Spawn( FiringControllerClass );
	FiringController.SetMind( Self );

	TimerInterval = Level.AIMaxThinkInterval;
	ThinkStart = 1 + Level.AIGetNextThinkStart();

	log( Name $ ".PostNetBeginPlay() - Thinking will be delayed " $ ThinkStart $ " sec.", 'Mind' );

	SetTimer( ThinkStart, true );
}

function SetVehicle( gbxSVehicle MyVehicle )
{
	MyHalfTrack = Halftrack(MyVehicle);
}

//---------------------------------------------------------
//	ChangeMind
//---------------------------------------------------------
function gbxAIController ChangeMind( optional class<gbxAIController> NewMindClass )
{
	if ( NewMindClass == None || NewMindClass != Self.Class )
	{
		return Super.ChangeMind( NewMindClass );
	}
	else
	{
		return Self;
	}
}

function Possess(Pawn aPawn)
{
	super.Possess(aPawn);

	Pawn.SetMovementPhysics();
	if (Pawn.Physics != PHYS_Walking)
		Pawn.SetPhysics(PHYS_Falling);

	WGPawn = WargamePawn( aPawn );

	if (FiringController != None)
	{
		FiringController.Possess(aPawn);
	}

	if (NavigationController != None)
	{
		NavigationController.Destroy();
		NavigationController = None;
	}

	// Lock position to the pawn's position
	SetLocation( aPawn.Location );
	SetBase( aPawn );

	fApproachingTime = 0.0;

	GotoState('FiringFromCover');
}

function bool DecideDestElsewhereNew( bool bMustHaveVantage, optional bool bIsRepeat ) { return false; }
function bool DecideDestElsewhere(  optional bool bIsRepeat ) { return false; }
function bool DecideDestAnywhere( optional bool bMustLeaveCover ) { return false; }
function bool DecideDestAnywhereHasVantage() { return false; }
function bool DecideDestApproaching( Actor OtherActor, Vector OtherMovementDirection ) { return false; }
function bool DecideDestAnywhereHasPerfectCover() { return false; }
function bool DecideDestBetterCover( bool bMustHaveVantage, optional bool bIsRepeat ) { return false; }

//---------------------------------------------------------
//	BreakRelaxation
//---------------------------------------------------------
/*
function BreakRelaxation()
{
	bRelaxationBroken = true;
}
*/

//---------------------------------------------------------
//	MindSwitchedFleeGrenade
//---------------------------------------------------------
function MindSwitchedFleeGrenade( Pawn newEnemy, array<gbxExplosive> NewPerceivedGrenades )  
{
}

//---------------------------------------------------------
//	SetEnemy
//---------------------------------------------------------
function bool SetEnemy( Pawn newEnemy )
{
	if ( WGPawn == None )
		return false;

	// Sanity check: Check that the 'enemy' is not actually on your own team!
	if ( newEnemy != None && WGPawn.PawnTeam == newEnemy.PawnTeam )
	{
		log( "ERROR: Pawn "$WGPawn$" cannot set teammate "$newEnemy$" as his enemy!", 'ScriptWarning' );
		return false;
	}

	// Last check: If the "notarget" console command has been entered, don't set human players as enemies.
	if ( newEnemy != None && newEnemy.IsHumanControlled() )
	{
		if ( gbxPlayerController( newEnemy.Controller ).bNeverEnemy )
			return false;
	}

	// If the battle is just starting, set the pawn to fully fatigued.
	if ( Enemy == None && newEnemy != None )
	{
		LogSelective( "Setting enemy "$newEnemy$" for the first time, jogging fatigue." );
		JogFatigue( WGPawn.FatigueJog_Rotation );
	}

	if( newEnemy != Enemy )
	{
		Enemy = newEnemy;
		FiringController.SetTarget( newEnemy );
		// GBX:PAD: Make sure to update the ground speed if these guys change their enemy.  If they have an enemy, we
		// don't want them to limp, but if they don't, they should go back to limping.
		WGPawn.UpdateGroundSpeed();

		return true;
	}
	return false;
}

//---------------------------------------------------------
//	IsNavigating
//---------------------------------------------------------
function bool IsNavigating()
{
	return false;
}

//---------------------------------------------------------
//	SetDesiredDestination
//---------------------------------------------------------
function SetDesiredDestination( ActorLite CoverPoint, optional bool bMustLeaveCover )
{
}

//---------------------------------------------------------
//	FindFarthestDestinationFromVector
//---------------------------------------------------------
function ActorLite FindFarthestDestinationFromVector( vector loc, float radius, optional bool bRequireLOS, optional float cosFrustrumCull )
{
	return None;
}

//---------------------------------------------------------
//	NavigationPointStolen
//---------------------------------------------------------
event NavigationPointStolen(ActorLite NavPoint)
{
}

//---------------------------------------------------------
//	Timer
//---------------------------------------------------------
function Timer()
{
//	Log( Name $ "(" $ Pawn.Name $ ").Timer() ->"$ Level.TimeSeconds, 'Mind' );

	if(TimerRate != TimerInterval)
		SetTimer( TimerInterval, true );
	//SetTimer( TimerInterval, false );

	if (m_fDisableAI)
	{
		return;
	}
	
	if( Pawn == None )
	{
		return;
	}

	UpdateActualAttackLevels();

	// Deal with finished goals and empty queues.
	if( IsTargetDead() )
	{
		RemoveTargetFromQueue( Enemy );
		SetEnemy( None );
	}

	// Occasionally force a re-sort of the target and destination queues by setting their "needs sort" flags.
	if( Level.TimeSeconds > TimeLastTargetSort + ForceTargetSortInterval )
	{
		bTargetQueueNeedsSort = true;
	}

	if ((m_nTargetMode != TargetMode_Normal) && m_fChangeTarget)
	{
		if (m_aTargetPawn == None)
		{
			m_aTargetPawn = Spawn( class'gbxTargetPawn', self,, m_aTarget1.Location, m_aTarget1.Rotation );
			if (m_fTargetVisible)
			{
				m_aTargetPawn.Texture=Texture'Engine.S_PathNode';
				m_aTargetPawn.SetDrawType(DT_Sprite);
			}
		}

		if (m_aTargetPawn != None)
		{
			AddTarget( m_aTargetPawn );
//			SetEnemy( m_aTargetPawn );		
//			m_fChangeTarget = false;
		}
	}

	// Sort queues as necessary.
	if( bTargetQueueNeedsSort )
	{
		PrioritizeTargets();

		// Assign best Target.
		if( ndxEnemyInQueue >= 0 && ndxEnemyInQueue < TargetQueue.Length )
		{
			SetEnemy( TargetQueue[ ndxEnemyInQueue ].Target );
		}
		else
		{
			SetEnemy( None );
		}

		// Assign worst threat.
		if( TargetQueue.Length > 0 )
		{
			FindWorstThreats();
		}
		else
		{
			WorstThreats.Remove( 0, WorstThreats.Length );
		}

		AnnounceTargetPriorities();
	}
	
	if ( !bDontInterruptMe )
	{
		DecideState();

		if( !IsInState('FiringFromCover') )
		{
			DecidePosture();
			DecideWeaponAim();
			DecideMaxSpeed();
			DecideFacingPolicy();
		}

		FiringController.Think(); // SJP: This just passes through to the grenade firing controller right now.
	}
}

//---------------------------------------------------------
//	SetFacingPolicy
//---------------------------------------------------------
function bool SetFacingPolicy( EFacingPolicy policy )
{
	if ( bDontInterruptMe )
		return false;

	// External classes shouldn't call this directly unless you're really confident you want to override. Use RequestFacingPolicy() instead.
	FacingPolicy = policy;

	return true;
}

//---------------------------------------------------------
//	ImplementFacingPolicy
//---------------------------------------------------------
function ImplementFacingPolicy()
{
	switch( FacingPolicy )
	{
		case FACE_NoChange:
			bRotateToDesired=false;
			break;

		case FACE_Destination:
			bRotateToDesired = true;
			Focus = None;
			break;

		case FACE_Vector:
			bRotateToDesired = true;
			FocalPoint = FacingVector;
			Focus = None;
			break;

		case FACE_Actor:
			bRotateToDesired = true;
			Focus = FacingActor;
			break;

		case FACE_Enemy:
			bRotateToDesired = true;
			Focus = Enemy;
			break;

		default:
			Warn( class $ ".ImplementFacingPolicy(): Unknown facing policy." );
			break;
	}
}

//---------------------------------------------------------
//	Tick
//---------------------------------------------------------
function Tick( float DeltaTime )
{
	local float RecoveryRate;
	local float	flTime, flPct;
	local Vector vecTarget;

	if (m_fDisableAI)
	{
		return;
	}
	
	if( Pawn == None )
	{
		return;
	}

	// Update our pawn.
	if( Pawn != WGPawn )
	{
		WGPawn = WargamePawn( Pawn );
	}
	if( WGPawn == None )
	{
		return;
	}

	if (m_nTargetMode == TargetMode_Sweep)
	{
		flTime = Level.TimeSeconds - m_flLastTargetTime;
		if (flTime > m_flTotalTargetTime)
		{
			m_nTargetDir *= -1;
			m_flLastTargetTime = Level.TimeSeconds;
			flTime = 0.0f;
		}
		
		if (m_nTargetDir > 0)
		{
			flPct = flTime / m_flTotalTargetTime;
		}
		else
		{
			flPct = (m_flTotalTargetTime - flTime) / m_flTotalTargetTime;
		}
		
		if ( m_aTargetPawn != None && m_aTarget1 != None && m_aTarget2 != None )
		{
			vecTarget.X = Lerp( flPct, m_aTarget1.Location.X, m_aTarget2.Location.X );
			vecTarget.Y = Lerp( flPct, m_aTarget1.Location.Y, m_aTarget2.Location.Y );
			vecTarget.Z = Lerp( flPct, m_aTarget1.Location.Z, m_aTarget2.Location.Z );
			
			m_aTargetPawn.SetLocation( vecTarget );
		}
	}
	
	// GBX:naj - TBD: Can I remove this code??
	if( FacingPolicy == FACE_Enemy && Enemy == None )
	{
		SetFacingPolicy( FACE_Destination );
	}
	
	ImplementFacingPolicy();

	RecoveryRate = GetFatigueRecoveryRate();
	DoFatigueRecovery( RecoveryRate, deltaTime );

	Super.Tick( deltaTime );
}

//---------------------------------------------------------
//	AddTarget
//---------------------------------------------------------
function AddTarget( gbxPawn newTarget, optional bool bDefinitelySeeTarget )
{
	local TargetInfo newTargetInfo;
	local int ndxTarget;
	local PerceptionPawnAddedTarget percep;

//	Log(name $ "(" $ Pawn.name $ ").AddTarget(" $ newTarget.name $")");

	if( newTarget == None || newTarget.SameTeamAs( WGPawn ) )
	{
		return;
	}

	if (m_nTargetMode != TargetMode_Normal)
	{
		if (m_fChangeTarget)
		{
			TargetQueue.Remove( 0, TargetQueue.Length );
			m_fChangeTarget = false;
		}
		else
		{
			return;
		}
	}

	newTargetInfo.Target = newTarget;

	// Is this target already in the queue?
	ndxTarget = FindTargetInQueue( newTarget );

	if( ndxTarget < 0 )
	{
		//Log( Name $ "(" $ Pawn.Name $ ").AddTarget( " $ newTarget $ " ) adding target.", 'Mind' );

		// Add the new target to the end of the list.
		TargetQueue.Length = TargetQueue.Length + 1;
		TargetQueue[ TargetQueue.Length - 1 ] = newTargetInfo;

		// TODO remove or reinstate.
//		bTargetQueueNeedsSort = true;

		// Alert my friends about this target.
		percep = new( None ) class'PerceptionPawnAddedTarget'; // GBX:naj - modified 3/11/04
		percep.Target = newTarget;

		WGPawn.PostGBXMessage( percep );
	}
}

//---------------------------------------------------------
//	RemoveTargetFromQueue
//---------------------------------------------------------
function RemoveTargetFromQueue( Pawn aTarget )
{
	local int ndxTarget;

	ndxTarget = FindTargetInQueue( aTarget );

	if( ndxTarget >= 0 )
	{
		TargetQueue.Remove( ndxTarget, 1 );
	}
}

//---------------------------------------------------------
//	ShouldMelee
//---------------------------------------------------------
function bool ShouldMelee()
{
	return false;
}

//---------------------------------------------------------
//	ShouldFrenzy
//---------------------------------------------------------
function bool ShouldFrenzy()
{
	return false;
}

//---------------------------------------------------------
//	ShouldAssault
//---------------------------------------------------------
function bool ShouldAssault()
{
	return false;
}

//---------------------------------------------------------
//	NotifyTargetOrder
//---------------------------------------------------------
function NotifyTargetOrder(Unit targetUnit)
{
	LogSelective( "NotifyTargeting." );

	// Think now, possibly ahead of schedule.
	Timer();
	
	FiringController.NotifyTargeting();
}

//---------------------------------------------------------
//	NotifyPrepareAssault
//---------------------------------------------------------
function NotifyPrepareAssault( bool bWaitToRush )
{
}

//---------------------------------------------------------
//	SeeGrenade
//---------------------------------------------------------
function SeeGrenade( gbxExplosive Grenade, bool msgFromGrenade )
{
}

//---------------------------------------------------------
//	FleeGrenadeAction
//---------------------------------------------------------
function FleeGrenadeAction()
{
}

//---------------------------------------------------------
//	SeeImpact
//---------------------------------------------------------
function SeeImpact( Pawn instigator, float impactSeverity, float distance )
{
	local int ndx;

	if(!Pawn.SameTeamAs( Instigator ))
	{
		ConsiderPossibleEnemy( instigator );

		// Note that this guy actually attacked me.
		ndx = FindTargetInQueue( Instigator );
		if( ndx >= 0 )
		{
			TargetQueue[ ndx ].ActualAttackLevel += 0.2;
			TargetQueue[ ndx ].LastContactTime = Level.TimeSeconds;
		}
	}
}

//---------------------------------------------------------
//	SeePawnDied
//---------------------------------------------------------
function SeePawnDied( Pawn Seen )
{
}

//---------------------------------------------------------
//	SeePawnHit
//---------------------------------------------------------
function SeePawnHit( Pawn Seen )
{
}

//---------------------------------------------------------
//	NotifyNearbyTrace
//---------------------------------------------------------
function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
{
	local int ndx;
	local vector NearestPoint;		// The nearest point to the pawn that this trace passed through.
	local float MissDistance;		// How far away from me the bullet passed.
	local float MissDistanceRelative;		// How far away from me the bullet passed, scaled and clamped to (0,1)
	local vector TraceNormal;

//	Log( Name $ "(" $ Pawn.Name $ ").NotifyNearbyTrace( " $ Other $ ", ... )", 'Mind' );

	// Ensure the shot came from an enemy.
	if( Pawn.SameTeamAs( Other.Instigator ))
	{
		return;
	}

	TraceNormal = Normal( Start - End );

	NearestPoint = End + TraceNormal * (( Pawn.Location - End ) dot TraceNormal );

	MissDistance = VSize( NearestPoint - Pawn.Location ) - Pawn.CollisionRadius;
	MissDistanceRelative =
		FClamp(
			MissDistance / ( gbxPawn( Pawn ).MyBulletListener.CollisionRadius - Pawn.CollisionRadius ),
			0.0, 1.0 );

	ConsiderPossibleEnemy( Other.Instigator );

	// Note that this guy actually attacked me.
	ndx = FindTargetInQueue( Other.Instigator );
	if( ndx >= 0 )
	{
		TargetQueue[ ndx ].ActualAttackLevel += 0.2;
		TargetQueue[ ndx ].LastContactTime = Level.TimeSeconds;
	}

	// Notify the unit that a bullet nearly missed me!
	if( WGPawn.MyUnit != None && UnitControllerAI( WGPawn.MyUnit.MyUnitController ) != None )
	{
		UnitControllerAI( WGPawn.MyUnit.MyUnitController ).MemberSawNearbyBullet( Other.Instigator, MissDistanceRelative );
	}
}

function MaybePlayReactToBulletsAnim( float MissDistanceRelative )
{
}

//---------------------------------------------------------
//	FaceAwayFromWalls
//---------------------------------------------------------
function FaceAwayFromWalls()
{
}

//---------------------------------------------------------
//	FaceTowardWalls
//---------------------------------------------------------
function FaceTowardWalls()
{
}

//---------------------------------------------------------
//	GrenadesOKAtThisRange
//---------------------------------------------------------
function bool GrenadesOKAtThisRange( float Dist )
{
	return false;
}

//---------------------------------------------------------
//	Approaching
//---------------------------------------------------------
// This function is called by tanks and other heavy vehicles that
// can potentially squash the Pawn if he doesn't move out the way.
function Approaching(Actor Other, Vector OtherMovementDirection)
{
}

function MountOrDismountFinished( bool bSuccess, EMountAction MountAction ) 
{
	log("**** "$Self.Name$" WARNING!!!!!!! Function MountOrDismountFinished called outside of state code." );
}

function Trigger( actor Other, Pawn EventInstigator )
{
	local vector PlayerLoc;
	local vector vPlayer;  // vector from vehicle toward player
	local vector vRotation;  // vector in the direction vehicle is facing
	local vector vCross;
	local rotator NewRot;

	WGPawn.bUseCustomDeathAnim = false;
	WGPawn.bDontDropWeapon = false;

	WGPawn.bHardAttach = false;
	SetBase(None);

	WGPawn.Controller.bGodMode = true;  // dismounting Pawns can't be killed until dismount is finished

	WGPawn.StartGoingToStand( true );

	if (FiringController != None)
	{
		FiringController.Destroy();
		FiringController = None;
	}

	// determine whether to dismount on the Left or Right side of the vehicle (on the opposite side from the player)...

	PlayerLoc = Level.GetLocalPlayerController().Pawn.Location;
	vPlayer = PlayerLoc - Location;
	vRotation = vector(MyHalfTrack.Rotation);
	vCross = vRotation cross vPlayer;
	if (vCross.Z > 0)
	{
		NewRot = MyHalfTrack.Rotation;
		NewRot.Yaw = (NewRot.Yaw + 49152) & 65535;  // dismount to the Left side
	}
	else
	{
		NewRot = MyHalfTrack.Rotation;
		NewRot.Yaw = (NewRot.Yaw + 16384) & 65535;  // dismount to the Right side
	}

	MountController.DoMountAction( Mount_DismountHalftrackPassenger, None, false, true, class'MountHalftrackPassengerCallback', NewRot );

	GotoState( 'DismountingHalftrack' );
}


/////////////////////////////////////////////////////////////////////////
// States
/////////////////////////////////////////////////////////////////////////

auto state Relaxed
{
	//---------------------------------------------------------
	//	BeginState (Relaxed)
	//---------------------------------------------------------
	function BeginState()
	{
		if ( Pawn != None )
		{
			Super.BeginState();
		}
		
		SetFlagValue( IveBeenFlanked, false );
	}

	//---------------------------------------------------------
	//	DecideWeaponAim (Relaxed)
	//---------------------------------------------------------
	function DecideWeaponAim()
	{
		// GBX:PAD: Ensure that WGPawn exists since otherwise it dumps a bunch of accessed none messages in the log files.
		if (WGPawn == None)
		{
			return;
		}
		
		// When transitioning from combat to relaxed mode, look nervous for the first 15 seconds or so.
		WGPawn.SetWeaponAimedState( WAS_CombatRelaxed );		
	}

	//---------------------------------------------------------
	//	DecideMaxSpeed (Relaxed)
	//---------------------------------------------------------
	function DecideMaxSpeed()
	{
		// GBX:PAD: Ensure that WGPawn exists since otherwise it dumps a bunch of accessed none messages in the log files.
		if (WGPawn == None)
		{
			return;
		}
		WGPawn.SetMaxAllowedSpeed( SL_Running );
	}

	//---------------------------------------------------------
	//	DecidePosture (Relaxed)
	//---------------------------------------------------------
	function DecidePosture()
	{
	}

	//---------------------------------------------------------
	//	DecideFacingPolicy (Relaxed)
	//---------------------------------------------------------
	function DecideFacingPolicy()
	{
	}

	//---------------------------------------------------------
	//	RequestFacingPolicy (Relaxed)
	//---------------------------------------------------------
	function bool RequestFacingPolicy( EFacingPolicy policy )
	{
		// Deny FP requests in this state.
		return false;
	}

	//---------------------------------------------------------
	//	IsStateSticky (Relaxed)
	//---------------------------------------------------------
	function bool IsStateSticky()
	{
		return false;
	}

	//---------------------------------------------------------
	//	ManeuverComplete (Relaxed)
	//---------------------------------------------------------
	function ManeuverComplete()
	{
	}

	//---------------------------------------------------------
	//	DecideState (Relaxed)
	//---------------------------------------------------------
	function DecideState()
	{
		if( IsStateSticky() )
		{
			return;
		}

		if( IsInCombat() )
		{
			GotoState( 'InCombat' );			// Warning: Do not put any new code after this GotoState().
		}
	}
	
	//---------------------------------------------------------
	//	NotifyFormationCenterChange (Relaxed)
	//---------------------------------------------------------
	function NotifyFormationCenterChange()
	{
	}
}

//=========================================================
//	State InCombat
//=========================================================
state InCombat
{
	// In this state, we're trying to get under cover as quickly as possible.
	// Later, if we have a target we'll try to attack the target from cover.

	//---------------------------------------------------------
	//	BeginState (InCombat)
	//---------------------------------------------------------
	function BeginState()
	{
		if ( WGPawn.MyUnit == None )
		{
			log( "******** ERROR: ("$Self.Name$") Pawn "$WGPawn.Name$" has not been assigned a unit!" );
		}

		Global.BeginState();
		LastLookedForCoverTime = Level.TimeSeconds + ForceLookForCover;

		DecideFacingPolicy();	// GBX:naj - added 2/9/04
	}

	//---------------------------------------------------------
	//	EndState (InCombat)
	//---------------------------------------------------------
	function EndState()
	{
		Global.EndState();
	}

	//---------------------------------------------------------
	//	DecideWeaponAim (InCombat)
	//---------------------------------------------------------
	function DecideWeaponAim()
	{
		// GBX:naj - let the FiringController decide this.		
	}

	//---------------------------------------------------------
	//	DecideMaxSpeed (InCombat)
	//---------------------------------------------------------
	function DecideMaxSpeed()
	{
		// TBD: If I have been ordered to fall in,
		// check if I am so far away from the super unit that I should sprint
		// to keep up.
		if ( WGPawn.MyUnit.bAttachedToSuperUnit )
		{
			if ( WGPawn.MyUnit.IsTooFarFromSuperUnit( WGPawn.Location ) )
			{
				LogSelective( "DecideMaxSpeed: Too far from super-unit." );
				WGPawn.SetMaxAllowedSpeed( SL_Sprinting );
			}
		}
		else
		{
			WGPawn.SetMaxAllowedSpeed( SL_Running );
		}
	}

	//---------------------------------------------------------
	//	NotifyFormationCenterChange (InCombat)
	//---------------------------------------------------------
	function NotifyFormationCenterChange()
	{
	}

	//---------------------------------------------------------
	//	NotifyTargetFailure (InCombat)
	//---------------------------------------------------------
	function NotifyTargetFailure( Pawn Target, optional ETargetFailure FailCode, optional gbxPawn TheBlocker )
	{
	}

	//---------------------------------------------------------
	//	DecidePosture (InCombat)
	//---------------------------------------------------------
	function DecidePosture()
	{		
	}

	//---------------------------------------------------------
	//	DecideFacingPolicy (InCombat)
	//---------------------------------------------------------
	function DecideFacingPolicy()
	{
		// Let the FiringController decide facing policy in this state.
	}

	//---------------------------------------------------------
	//	CoverPointStolen (InCombat)
	//---------------------------------------------------------
	event CoverPointStolen(ActorLite NavPoint)
	{
	}
	
	//---------------------------------------------------------
	//	NotifyTakeHit (InCombat)
	//---------------------------------------------------------
	// When shot and not currently moving to a destination, by god, get a new destination.
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{
		Global.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );
	}

	//---------------------------------------------------------
	//	TestForReverseCornerMount (InCombat)
	//---------------------------------------------------------
	function bool TestForReverseCornerMount( out Vector FiringLocation )
	{
		return false;
	}

	//---------------------------------------------------------
	//	SetDesiredDestination (InCombat)
	//---------------------------------------------------------
	function SetDesiredDestination( ActorLite CoverPoint, optional bool bMustLeaveCover )
	{
	}

	//---------------------------------------------------------
	//	RequestFacingPolicy (InCombat)
	//---------------------------------------------------------
	function bool RequestFacingPolicy( EFacingPolicy policy )
	{
		// TEST: ALLOW THE FC TO DETERMINE FACING POLICY.
		return Global.RequestFacingPolicy( policy );
		// Deny FP requests in this state.
		//return false;
	}

	//---------------------------------------------------------
	//	SetEnemy (InCombat)
	//---------------------------------------------------------
	function bool SetEnemy( Pawn newEnemy )
	{
		// GBX:naj - WARNING! This function is a ticking time bomb.  It returns a bool but contains a GotoState().
		local bool bChanged;
		bChanged = Global.SetEnemy( newEnemy );

		return bChanged;
	}

	//---------------------------------------------------------
	//	ManeuverComplete (InCombat)
	//---------------------------------------------------------
	function ManeuverComplete()
	{
		Global.ManeuverComplete();

		LogSelective( "ManeuverComplete().  Considering going into FFC." );
	}

	//---------------------------------------------------------
	//	DecideState (InCombat)
	//---------------------------------------------------------
	function DecideState()
	{
		if( IsStateSticky() )
		{
			return;
		}

		if( !IsInCombat() )
		{
			//LastSawCombatTime = Level.TimeSeconds;
			GotoState( 'Relaxed' );
		}
	}

	//---------------------------------------------------------
	//	Timer (InCombat)
	//---------------------------------------------------------
	function Timer()
	{
		Global.Timer();
	}	
}

state FiringFromCover
{
	function DecideState() {}
	function RequestStopFiringFromCover() {}
	function LeaveFiringFromCover( name newState, optional ActorLite NewDestination ) {}
	function NotifyTargetFailure( Pawn Target, optional ETargetFailure FailCode, optional gbxPawn TheBlocker ) {}
	function bool CoverNoLongerValid() { return false; }

	//---------------------------------------------------------
	//	SetEnemy (FiringFromCover)
	//---------------------------------------------------------
	function bool SetEnemy( Pawn newEnemy )
	{
		// GBX:naj - WARNING! This function is a ticking time bomb.  It returns a bool but contains a GotoState().
		local bool bChanged;
		bChanged = Global.SetEnemy( newEnemy );

		return bChanged;
	}

	//---------------------------------------------------------
	//	NotifyTakeHit (FiringFromCover)
	//---------------------------------------------------------
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{		
		Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );
	}

	function Timer()
	{
		Global.Timer();
	}
}

state DismountingHalftrack
{
	//---------------------------------------------------------
	//	MountOrDismountFinished
	//---------------------------------------------------------
	function MountOrDismountFinished( bool bSuccess, EMountAction MountAction ) 
	{
		WGPawn.Controller.bGodMode = false;

		WGPawn.SetCollisionSize(WGPawn.default.CollisionRadius, WGPawn.default.CollisionHeight);

		ChangeMind();
	}
}


/// MANEUVER RELATED ///////////////////////////////////////////////////

//---------------------------------------------------------
//	IsAtDesiredDestination
//---------------------------------------------------------
/*
function bool IsAtDesiredDestination()
{
	return true;
}
*/

//---------------------------------------------------------
//	IsCloseToCoverPoint
//---------------------------------------------------------
function bool IsCloseToCoverPoint()
{
	return true;
}

//---------------------------------------------------------
//	VantagePointStolen
//---------------------------------------------------------
event VantagePointStolen(ActorLite NavPoint)
{
}
/*
//---------------------------------------------------------
//	RequestPawnToStand
//---------------------------------------------------------
function RequestPawnToStand()
{
}

//---------------------------------------------------------
//	RequestPawnToCrouch
//---------------------------------------------------------
function RequestPawnToCrouch()
{
}
*/
//---------------------------------------------------------
//	FindCoverFromGrenade
//---------------------------------------------------------
function FindCoverFromGrenade( int iGrenade, optional bool bForcePanic )
{
}

//---------------------------------------------------------
//	TossBackGrenade
//---------------------------------------------------------
function TossBackGrenade( int iGrenade, vector returnVector, optional vector faceVector )
{
}

//---------------------------------------------------------
//	GrenadeTossFromGroundCallBack
//---------------------------------------------------------
function GrenadeTossFromGroundCallBack()
{
}

//---------------------------------------------------------
//	PickupGrenadeFromGroundCallBack
//---------------------------------------------------------
function PickupGrenadeFromGroundCallBack()
{
}

//---------------------------------------------------------
//	IsGrenadeDangerous
//---------------------------------------------------------
function bool IsGrenadeDangerous( gbxExplosive Grenade )
{
	return false;
}

//---------------------------------------------------------
//	MostDangerousGrenadeIndex
//---------------------------------------------------------
function int MostDangerousGrenadeIndex()
{
	return -1;
}

//---------------------------------------------------------
//	CanCrewTurret
//---------------------------------------------------------
function bool CanCrewTurret( TurretWeapon TheTurret )
{
	return false;
}

//---------------------------------------------------------
//	NotifyPawnIsShooting
//---------------------------------------------------------
function NotifyPawnIsShooting()
{
	// Clear the target-failure information, because clearly nothing is hindering our shot.
	TimeLastBlockedByFriendly = 0.0;
	TimeLastNoHadVantage = 0.0;
	BlockingFriendly = None;
}

//=========================================================
// Default Properties
//=========================================================
defaultproperties
{
	MyLogSelectName="MINDHALFTRACKPASSENGER"
	bHidden=true

	bIsPlayer=true
	TimerInterval=0.5

	NavigationControllerClass=None
	FiringControllerClass=class'FiringControllerHalftrack'

//	bLogSelect=true
}
