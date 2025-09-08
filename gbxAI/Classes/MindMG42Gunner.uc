class MindMG42Gunner extends Mind
	native;

cpptext
{
	virtual float CalculateTargetPriority( FTargetInfo& targetInfo, int ndx, float closestDistance );
	virtual float CalculateExposure( APawn* pFrom, APawn* pTarget );
	virtual DWORD LineOfSightTo(UActorLite *Other, INT bUseLOSFlag=0);
}

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
var gbxPawn	MyAttacker;
var float	CheckTime;
var float	EnemyTooCloseDist;
var float	BreakOutNoMatterWhatDist;
var bool	bFleeGrenade;
var bool	bMountInProgress;
var bool	bMountFailed;

//---------------------------------------------------------
// Possess
//---------------------------------------------------------
function Possess(Pawn aPawn)
{
	local gbxPawn gbxP;

	Super.Possess( aPawn );

	gbxP = gbxPawn( aPawn );
	gbxP.m_bUsingCrouchedCover = false;
	gbxP.m_bCornerFiring = false;
	gbxP.m_bCornerHunkered = false;
	gbxP.m_bCornerPeeking = false;
	gbxP.m_bStandingOverCorner = false;
	gbxP.m_bStandPeeking = false;	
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

//---------------------------------------------------------
//	NotifyKilled
//---------------------------------------------------------
function NotifyKilled(Controller Killer, Controller Killed, Pawn Other)
{	
	if ( Killed == Self )
		BreakOutJustMe();
	
	Super.NotifyKilled(Killer, Killed, Other);
}
	
	
//---------------------------------------------------------
//	StartJob
//---------------------------------------------------------
function StartJob( optional EJobType NewJob )
{
	local float ThinkStart;

	Super.StartJob( NewJob );
	
	bMountFailed = false;
	bMountInProgress = true;
	MountController.DoMountAction( Mount_MountMG42Gunner, GetMountNode(), true, false, class'MG42Callback', WGPawn.Turret.Rotation );	
	
	EnemyTooCloseDist = WGPawn.Turret.EnemyTooCloseDist;

	TimerInterval = Level.AIMaxThinkInterval;
	ThinkStart = 1 + Level.AIGetNextThinkStart();
	SetTimer( ThinkStart, true );

	GotoState( 'AcquiringMG' );
}

function TransitionToCombatReady() {}
function NotifyCombatReady() {}

//---------------------------------------------------------
//	GetMountNode
//---------------------------------------------------------
function ActorLite GetMountNode()
{
	return WGPawn.Turret.GetMountPoint();
}

// Overridden to prevent movement.
function SetDesiredDestination( ActorLite CoverPoint, optional bool bMustLeaveCover ) {}
function bool DecideDestCore( bool bPreferVantage, ActorLite NavPoint, Vector DummyThreatLoc, optional bool bMustLeaveCover ) 
{
	return false;
}

//---------------------------------------------------------
// NotifyTakeHit
//---------------------------------------------------------
function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
{
	MyAttacker = gbxPawn( InstigatedBy );
	Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );

	if (WeapDEMG42_(WGPawn.Turret).bDontDismountUnlessFlanked)
		return;

	BreakOutJustMe( InstigatedBy );
}

//---------------------------------------------------------
// DecideState
//---------------------------------------------------------
function DecideState()
{
}

//---------------------------------------------------------
//	FleeGrenadeAction (FiringFromCover)
//---------------------------------------------------------
function FleeGrenadeAction()
{
	LogSelective( "FleeGrenadeAction()." );
	
	if (WeapDEMG42_(WGPawn.Turret).bDontFleeFromGrenades)
		return;
	
	bFleeGrenade = true;
	BreakOutJustMe();
}

//---------------------------------------------------------
//	PostMindChangeTasks
//---------------------------------------------------------
function PostMindChangeTasks( Mind NewMind ) 
{
	Super.PostMindChangeTasks( NewMind );

	NewMind.StartJob();

	MyAttacker = None;
}

//---------------------------------------------------------
//	ShouldMelee
//---------------------------------------------------------
function bool ShouldMelee()
{
	return false;
}

//---------------------------------------------------------
//	RequestPawnToCrouch
//---------------------------------------------------------
function RequestPawnToCrouch() {}

//---------------------------------------------------------
// Stub functions - implemented in states
//
function MountOrDismountFinished( bool bSuccess, EMountAction MountAction ) 
{
	log("NAJ**** "$Self.Name$" WARNING!!!!!!! Function MountOrDismountFinished called outside of DismountingMG state.", 'naj' );
	
	bMountInProgress = false;
	
	if ( !bSuccess )
	{
		bMountFailed = true;
	}
}
function BreakOutJustMe( optional Pawn InstigatedBy )		{}
function PrioritizeTargets()	{}	// Inherited from Mind.

//=========================================================
//	State AcquiringMG
//=========================================================
state AcquiringMG
{
	//---------------------------------------------------------
	//	StartJob
	//---------------------------------------------------------
	function StartJob( optional EJobType NewJob )
	{
		if ( !bMountInProgress && bMountFailed )
		{
			bMountFailed = false;
			bMountInProgress = true;
			MountController.DoMountAction( Mount_MountMG42Gunner, GetMountNode(), true, false, class'MG42Callback', WGPawn.Turret.Rotation );
		}
	}

	//---------------------------------------------------------
	//	MountOrDismountFinished
	//---------------------------------------------------------
	function MountOrDismountFinished( bool bSuccess, EMountAction MountAction ) 
	{
		bMountInProgress = false;

		if ( bSuccess )
		{
			FiringController.StartManningTurret();
			GotoState( 'ManningMG' );
		}
		else
		{
			bMountFailed = true;
		}
	}
}

//=========================================================
//	State ManningMG
//=========================================================
state ManningMG
{
	//---------------------------------------------------------
	// BeginState
	//---------------------------------------------------------
	function BeginState()
	{
		Super.BeginState();
		WGPawn.bDoTorsoTwist = false;
	}

	//---------------------------------------------------------
	// BreakOutJustMe
	//---------------------------------------------------------
	function BreakOutJustMe( optional Pawn InstigatedBy )
	{
		// Use 180-degree dismount if the attacker is behind me.  Otherwise, face forward when dismounting.
		if ( InstigatedBy != None && 
			( Normal( InstigatedBy.Location - WGPawn.Turret.Location ) dot Vector( WGPawn.Turret.Rotation ) <= 0.0 ) )
		{
			MountController.DoMountAction( Mount_DismountMG42GunnerTurn, GetMountNode(), false, false, class'MG42Callback', WGPawn.Rotation );			
		}
		else
		{
			MountController.DoMountAction( Mount_DismountMG42Gunner, GetMountNode(), false, false, class'MG42Callback', WGPawn.Rotation );
		}

		SetFlagValue( IveBeenFlanked, true );
		SpeakWeveBeenFlanked();

		GotoState( 'DismountingMG' );
	}

	//---------------------------------------------------------
	//	ShouldIDismount
	//---------------------------------------------------------
	function bool ShouldIDismount( Pawn Instigator )
	{
		return !Instigator.SameTeamAs( WGPawn ) && !WGPawn.Turret.PointIsInMyConeOfFire( Instigator.Location );
	}

	//---------------------------------------------------------
	//	SeeImpact
	//---------------------------------------------------------
	function SeeImpact( Pawn instigator, float impactSeverity, float distance )
	{
		Super.SeeImpact( instigator, impactSeverity, distance );
		
		if ( ShouldIDismount( instigator ) )
		{
			if (WeapDEMG42_(WGPawn.Turret).bDontDismountUnlessFlanked)
				return;

			BreakOutJustMe( instigator );
		}
	}

	//---------------------------------------------------------
	//	NotifyNearbyTrace
	//---------------------------------------------------------
	function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
	{
		Super.NotifyNearbyTrace( Other, TouchLocation, TouchNormal, End, Start, Extent, TraceFlags );
		
		if ( Other.IsA( 'Weapon' ) || Other.IsA( 'WeaponFire' ) )
		{
			if (WeapDEMG42_(WGPawn.Turret).bDontDismountUnlessFlanked)
				return;

			if ( Other.Instigator != None && ShouldIDismount( Other.Instigator ) )
			{
				BreakOutJustMe( Other.Instigator );
			}
		}
	}

	//---------------------------------------------------------
	// NotifyTargetFailure
	//---------------------------------------------------------
	function NotifyTargetFailure( Pawn Target, optional ETargetFailure FailCode, optional gbxPawn TheBlocker )
	{
		Super.NotifyTargetFailure( Target, FailCode, TheBlocker );

		if (WeapDEMG42_(WGPawn.Turret).bDontDismountUnlessFlanked)
			return;

		if ( FailCode == FAIL_NoVantage )
		{
			if ( !WGPawn.Turret.TargetIsInMyConeOfFire( gbxPawn( Target ) ) )
			{
				if ( VSizeIgnoreZ( Target.Location - WGPawn.Turret.Location ) <= EnemyTooCloseDist )
				{
					BreakOutJustMe( Target );
				}
			}
		}
	}

	//---------------------------------------------------------
	// PrioritizeTargets
	//---------------------------------------------------------
	function PrioritizeTargets()
	{
		Super.PrioritizeTargets();
	}

	//---------------------------------------------------------
	// Timer
	//---------------------------------------------------------
	function Timer()
	{
		local int i, iLastEnemy;
		local bool bAtLeastOneEnemyInForwardCone, bAtLeastOneEnemyCanShootMe;

		for ( i=0; i < TargetQueue.Length; ++i )
		{
			if ( TargetQueue[i].bIgnored == 0 )
			{
				if ( !bAtLeastOneEnemyInForwardCone )
				{
					bAtLeastOneEnemyInForwardCone = WGPawn.Turret.TargetIsInMyConeOfFire( TargetQueue[i].Target );
				}

				if ( !bAtLeastOneEnemyCanShootMe )
				{
					bAtLeastOneEnemyCanShootMe = ( TargetQueue[i].MyExposureToTarget > 0 );

					if( bAtLeastOneEnemyCanShootMe )
						iLastEnemy = i;
				}

				if ( TargetQueue[i].TargetDistance <= BreakOutNoMatterWhatDist ||
					( TargetQueue[i].TargetDistance <= EnemyTooCloseDist && !WGPawn.Turret.TargetIsInMyConeOfFire( TargetQueue[i].Target ) ) )
				{
					BreakOutJustMe( TargetQueue[i].Target );
				}
			}
		}

		if ( !bAtLeastOneEnemyInForwardCone && bAtLeastOneEnemyCanShootMe )
		{
			if ( !WeapDEMG42_(WGPawn.Turret).bDontDismountUnlessFlanked )
			{
				BreakOutJustMe( TargetQueue[ iLastEnemy ].Target );
			}
		}

		Super.Timer();		
	}
}

//=========================================================
//	State DismountingMG
//=========================================================
state DismountingMG
{
	//---------------------------------------------------------
	//	MountOrDismountFinished
	//---------------------------------------------------------
	function MountOrDismountFinished( bool bSuccess, EMountAction MountAction ) 
	{
		ChangeMind();
	}
}
	
simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	Super.DisplayDebug( Canvas, YL, YPos );

	if ( FiringController != None )
	{
		FiringController.DisplayDebug( Canvas, YL, YPos );
	}

	// TEST
	//Canvas.DrawTile3D(Texture't_interface_mb.debug.FC_Bullseye', WeapDEMG42_( WGPawn.Turret ).GetMuzzleLocationWorld(), 32, 32, 0, 0, 32, 32);
}

simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FiringControllerClass=class'FiringControllerMG'
	CheckTime=0.0

	TargetPriorityScalarDistance=5.0
	TargetPriorityScalarSurprisedBy=1.0			// Surprise is not as important as distance.
	TargetPriorityScalarAlreadyTargetted=0.0	// MG42 gunners cover a lots of targets and shouldn't linger on any one.

	MyLogSelectName="MINDMG42GUNNER"
	
	BreakOutNoMatterWhatDist=250.0;
}