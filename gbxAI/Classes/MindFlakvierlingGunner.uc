class MindFlakvierlingGunner extends Mind;

var Actor TargetActor;
var Pawn MyAttacker;
var bool bFleeGrenade;
var bool bIsFiring;
var bool bWaitForTimer;
var float TimerEndTime;
var float EnemyTooCloseDist;

//---------------------------------------------------------
// Possess
//---------------------------------------------------------
function Possess(Pawn aPawn)
{
	Super.Possess( aPawn );

	WGPawn.m_bUsingCrouchedCover = false;
	WGPawn.m_bCornerFiring = false;
	WGPawn.m_bCornerHunkered = false;
	WGPawn.m_bCornerPeeking = false;
	WGPawn.m_bStandingOverCorner = false;
	WGPawn.m_bStandPeeking = false;

	FiringControllerFlakv( FiringController ).StartGunningTurret();
}

//---------------------------------------------------------
//	StartJob
//---------------------------------------------------------
function StartJob( optional EJobType NewJob )
{
	local float ThinkStart;

	Super.StartJob( NewJob );
	WGPawn.CompleteTurretMount( false );
	EnemyTooCloseDist = WGPawn.Turret.EnemyTooCloseDist;

	TimerInterval = Level.AIMaxThinkInterval;
	ThinkStart = 1 + Level.AIGetNextThinkStart();
	SetTimer( ThinkStart, true );

	EnemyTooCloseDist = WGPawn.Turret.EnemyTooCloseDist;

	GotoState( 'ManningFlakvierling' );
}

function TransitionToCombatReady() {}
function NotifyCombatReady() {}

//=========================================================
//	State ManningFlakvierling
//=========================================================
state ManningFlakvierling
{
	//---------------------------------------------------------
	//	BeginState (ManningFlakvierling)
	//---------------------------------------------------------
	function BeginState()
	{
		if ( !bIsFiring )
		{
			WGPawn.FlushAnimQueueChannel( 0 );
			WGPawn.PlayWaiting();
		}
	}

	//---------------------------------------------------------
	//	DecideFacingPolicy (ManningFlakvierling)
	//---------------------------------------------------------
	function DecideFacingPolicy()
	{
		logSelective( "DecideFacingPolicy." );
		RequestFacingPolicy( FACE_Vector );
	}

	//---------------------------------------------------------
	//	RequestFacingPolicy (ManningFlakvierling)
	//---------------------------------------------------------
	function bool RequestFacingPolicy( EFacingPolicy policy )
	{
		logSelective( "RequestFacingPolicy: policy=="$policy );
		if ( policy == FACE_Vector )
		{
			SetFacingPolicy( policy );
			return true;
		}
		else
		{
			return false;
		}
	}

	//---------------------------------------------------------
	// NotifyBeginFiring (ManningFlakvierling)
	//---------------------------------------------------------
	function NotifyBeginFiring()
	{
		bIsFiring = true;
		WGPawn.FlushAnimQueueChannel( 0 );
		WGPawn.AddAnimToQueue( 'Flakv_gunner_fire', 95.0, true, false,,, 0.1 );
	}
	
	//---------------------------------------------------------
	// NotifyStopFiring (ManningFlakvierling)
	//---------------------------------------------------------
	function NotifyStopFiring()
	{
		bIsFiring = false;
		WGPawn.PlayWaiting();
	}

	//---------------------------------------------------------
	// NotifyIdleFinished (ManningFlakvierling)
	//---------------------------------------------------------
	function NotifyIdleFinished() 
	{
		if ( !bIsFiring )
		{
			WGPawn.FlushAnimQueueChannel( 0 );
			WGPawn.PlayWaiting();
		}
	}	

	//---------------------------------------------------------
	//	SetRandomTargetPoint (ManningFlakvierling)
	//---------------------------------------------------------
	function SetRandomTargetPoint()
	{
		local Vector TargetPoint;

		TargetPoint = WGPawn.Location;
		TargetPoint.Z += Rand(10000);

		TargetPoint.X += Rand(10000) - 5000;
		TargetPoint.Y += Rand(10000) - 5000;
		
		FiringControllerFlakv( FiringController ).SetTargetPoint( TargetPoint );
	}

	//---------------------------------------------------------
	//	SeeImpact (ManningFlakvierling)
	//---------------------------------------------------------
	function SeeImpact( Pawn instigator, float impactSeverity, float distance )
	{
		Super.SeeImpact( instigator, impactSeverity, distance );
		WGPawn.Turret.ForceCrewDismount( instigator );
	}

	//---------------------------------------------------------
	//	NotifyNearbyTrace (ManningFlakvierling)
	//---------------------------------------------------------
	function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
	{
		Super.NotifyNearbyTrace( Other, TouchLocation, TouchNormal, End, Start, Extent, TraceFlags );
		WGPawn.Turret.ForceCrewDismount( Pawn( Other ) );
	}

	//---------------------------------------------------------
	//	NotifyTakeHit (ManningFlakvierling)
	//---------------------------------------------------------
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{
		MyAttacker = gbxPawn( instigatedBy );
		Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );
		WGPawn.Turret.ForceCrewDismount( InstigatedBy );
	}

	//---------------------------------------------------------
	//	FleeGrenadeAction (ManningFlakvierling)
	//---------------------------------------------------------
	function FleeGrenadeAction()
	{
		bFleeGrenade = true;
		WGPawn.Turret.ForceCrewDismount();
	}	

	//---------------------------------------------------------
	// BreakOutJustMe (ManningFlakvierling)
	//---------------------------------------------------------
	function BreakOutJustMe( optional Pawn InstigatedBy )
	{		
		MyAttacker = InstigatedBy;
		GotoState( 'Dismounting' );
	}	

	//---------------------------------------------------------
	// SetOneOffTimer (ManningFlakvierling)
	//---------------------------------------------------------
	function SetOneOffTimer( float Duration )
	{
		bWaitForTimer = true;
		TimerEndTime = Level.TimeSeconds + Duration;
	}

	//---------------------------------------------------------
	// Tick (ManningFlakvierling)
	//---------------------------------------------------------
	function Tick( float DeltaTime )
	{
		Super.Tick( DeltaTime );
		
		if ( bWaitForTimer )
		{
			if ( Level.TimeSeconds > TimerEndTime )
			{
				bWaitForTimer = false;
				TimerEndTime = 0.0;
			}
		}
	}

	//---------------------------------------------------------
	// Timer (ManningFlakvierling)
	//---------------------------------------------------------
	function Timer()
	{
		local int i;
		local gbxPawn LeftLoader, RightLoader;

		Super.Timer();		// Do all of the thinking a normal Mind does...

		// Then, check if we need to leave the weapon.
		LeftLoader = WeapDEFlakvierling( WGPawn.Turret ).LeftLoader;		
		RightLoader = WeapDEFlakvierling( WGPawn.Turret ).RightLoader;		

		if ( LeftLoader == None || LeftLoader.IsDead() || RightLoader == None || RightLoader.IsDead() )
		{
			WGPawn.Turret.ForceCrewDismount();
		}

		for ( i=0; i < TargetQueue.Length; ++i )
		{
			if ( TargetQueue[i].bIgnored == 0 )
			{
				if ( TargetQueue[i].TargetDistance <= EnemyTooCloseDist )
				{
					WGPawn.Turret.ForceCrewDismount();
				}
			}
		}
	}

//-----------------------------------------
Begin:		// state ManningFlakvierling
//-----------------------------------------
	if ( WGPawn.Turret != None )
	{
		if ( WeapDEFlakvierling( WGPawn.Turret ).GetTargetActor() != None )
		{
			TargetActor = WeapDEFlakvierling( WGPawn.Turret ).GetTargetActor();
			FiringControllerFlakv( FiringController ).SetTargetPoint( TargetActor.Location );
			Sleep( 0.2 );
		}
		else
		{
			SetRandomTargetPoint();			
			SetOneOffTimer( 10.0 );
			while ( bWaitForTimer && WeapDEFlakvierling( WGPawn.Turret ).GetTargetActor() == None )
				Sleep( 0.2 );
		}
	}
	else
	{	
		Sleep( 1.0 );
	}


	Goto( 'Begin' );
}

//=========================================================
//	State Dismounting
//=========================================================
state Dismounting extends ManningFlakvierling
{	
	//---------------------------------------------------------
	//	BeginState (Dismounting)
	//---------------------------------------------------------
	function BeginState()
	{		
		MountController.DoMountAction( Mount_DismountFlakVGunner, None, false, false, class'FlakvierlingCallback', WGPawn.Rotation );
	}

	//---------------------------------------------------------
	//	PostMindChangeTasks
	//---------------------------------------------------------
	function PostMindChangeTasks( Mind NewMind ) 
	{
		Super.PostMindChangeTasks( NewMind );

		NewMind.StartJob();
		
		/*
		if ( bFleeGrenade )
			NewMind.MindSwitchedFleeGrenade( MyAttacker, PerceivedGrenades );		
		else
			NewMind.MindSwitched( MyAttacker );		
		*/

		MyAttacker = None;
	}
}

simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FiringControllerClass=class'FiringControllerFlakV'
	MyLogSelectName="MINDFLAKVGUNNER"
}