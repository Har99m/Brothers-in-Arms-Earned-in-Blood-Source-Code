//=============================================================================
// Main AI controller for the Pak 88 FuseSetter.
//
// Author: Nick Chinnici 
// Gearbox Software.
//=============================================================================

class MindPAK88FuseSetter extends Mind;

var	Name	BracingAnim;
var Pawn	MyAttacker;
var bool	bBracing, bFleeGrenade;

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
	WGPawn.bIsManning88 = true;

	BracingAnim = WeapDEPAK88_( WGPawn.Turret ).GetBracingAnim( WGPawn );

	FiringControllerPAK88_( FiringController ).StartLoadingTurret();	
}

//---------------------------------------------------------
//	StartJob
//---------------------------------------------------------
function StartJob( optional EJobType NewJob )
{
	local float ThinkStart;

	Super.StartJob( NewJob );
	WGPawn.CompleteTurretMount( false );

	TimerInterval = Level.AIMaxThinkInterval;
	ThinkStart = 1 + Level.AIGetNextThinkStart();
	SetTimer( ThinkStart, true );

	GotoState( 'ManningPak88' );
}

function TransitionToCombatReady() {}
function NotifyCombatReady() {}

//=========================================================
//	State ManningPak88
//=========================================================
state ManningPak88
{	
	//---------------------------------------------------------
	//	BeginState (ManningPak88)
	//---------------------------------------------------------
	function BeginState()
	{
		bBracing = false;
		WGPawn.FlushAnimQueueChannel( 0 );
		WGPawn.PlayWaiting();
	}

	//---------------------------------------------------------
	// NotifyBeginFiring (ManningPak88)
	//---------------------------------------------------------
	function NotifyBeginFiring() 
	{
		GotoState( 'BracingSelf' );
	}

	//---------------------------------------------------------
	// Reload (ManningPak88)
	//---------------------------------------------------------
	function ReloadTurret()
	{
		GotoState( 'Reloading' );
	}	

	//---------------------------------------------------------
	//	SeeImpact (ManningPak88)
	//---------------------------------------------------------
	function SeeImpact( Pawn instigator, float impactSeverity, float distance )
	{
		//Super.SeeImpact( instigator, impactSeverity, distance );
		//WGPawn.Turret.ForceCrewDismount( instigator );
	}

	//---------------------------------------------------------
	//	NotifyNearbyTrace (ManningPak88)
	//---------------------------------------------------------
	function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
	{
		//Super.NotifyNearbyTrace( Other, TouchLocation, TouchNormal, End, Start, Extent, TraceFlags );
		//WGPawn.Turret.ForceCrewDismount( Pawn( Other ) );
	}

	//---------------------------------------------------------
	//	NotifyTakeHit (ManningPak88)
	//---------------------------------------------------------
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{
		MyAttacker = gbxPawn( instigatedBy );
		//Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );
		//WGPawn.Turret.ForceCrewDismount( InstigatedBy );
	}

	//---------------------------------------------------------
	//	FleeGrenadeAction (ManningPak88)
	//---------------------------------------------------------
	function FleeGrenadeAction()
	{
		bFleeGrenade = true;
		WGPawn.Turret.ForceCrewDismount();

	}
	//---------------------------------------------------------
	// BreakOutJustMe (ManningPak88)
	//---------------------------------------------------------
	function BreakOutJustMe( optional Pawn InstigatedBy )
	{		
		MyAttacker = InstigatedBy;
		GotoState( 'Dismounting' );
	}	

	//---------------------------------------------------------
	// NotifyIdleFinished (ManningPak88)
	//---------------------------------------------------------
	function NotifyIdleFinished() 
	{
		WGPawn.PlayWaiting();
	}

	//---------------------------------------------------------
	// Timer (ManningPak88)
	//---------------------------------------------------------
	function Timer()
	{
		local gbxPawn Gunner;

		// Then, check if we need to leave the weapon.		
		Gunner = WeapDEPAK88_( WGPawn.Turret ).Gunner;		
		if ( Gunner == None || Gunner.IsDead() )
		{
			WeapDEPAK88_( WGPawn.Turret ).ForceCrewDismount();
		}		
	}
}

//=========================================================
//	State BracingSelf
//=========================================================
state BracingSelf extends ManningPak88	
{
	//---------------------------------------------------------
	//	BeginState (BracingSelf)
	//---------------------------------------------------------
	function BeginState()
	{
		bBracing = true;
	}
	
	function EndState() {}

	function NotifyBeginFiring() {}

	//---------------------------------------------------------
	//	NotifyStopFiring (BracingSelf)
	//---------------------------------------------------------
	function NotifyStopFiring() 
	{
		GotoState( 'TransitionBackToNormal' );
	}

Begin:
	WGPawn.AddAnimToQueue( BracingAnim, WGPawn.QUEUE_COWER_IDLE_PRIORITY, false, true,,, 0.2 );

	Sleep( 0.5 );
	Goto( 'Begin' );
}

//=========================================================
//	State TransitionBackToNormal
//=========================================================
state TransitionBackToNormal extends ManningPak88
{
	function BeginState() {}
	function EndState() {}

Begin:
	WGPawn.AddAnimToQueue( WGPawn.PawnAnimInfoClass.Static.PawnIdleAnim( WGPawn ), WGPawn.QUEUE_COWER_IDLE_PRIORITY+1, true, false,,, 0.5 );
	//WGPawn.PlayAnim( WGPawn.PawnAnimInfoClass.Static.PawnIdleAnim( WGPawn ), 1.0, 0.5 );
	
	Sleep( 1.0 );
	
	GotoState( 'ManningPak88' );
}

//=========================================================
//	State Reloading
//=========================================================
state Reloading extends ManningPak88
{
	function BeginState() {}
	function EndState() {}

	//---------------------------------------------------------
	// NotifyReloadFinished (Reloading)
	//---------------------------------------------------------
	function NotifyReloadFinished()
	{
		if ( bBracing )
			GotoState( 'BracingSelf' );
		else
			GotoState( 'ManningPak88' );
	}

Begin:
	WGPawn.AddAnimToQueue( WGPawn.PawnAnimInfoClass.Static.PawnReloadAnim( WGPawn ), WGPawn.QUEUE_COWER_IDLE_PRIORITY+2, true, false, true, 1.0, 0.15, class'FlakVReloadCallback' );
}


//=========================================================
//	State Scripted
//=========================================================
state Scripted
{
	//---------------------------------------------------------
	//	BeginState (Scripted)
	//---------------------------------------------------------
	function BeginState()
	{
		bBracing = true;
	}
	
	function EndState() {}

	function NotifyBeginFiring() {
		WGPawn.FlushAnimQueueChannel( 0,,true );
		WGPawn.AddAnimToQueue( 'de_88_fuse_setter_sets_fuse', WGPawn.QUEUE_COWER_IDLE_PRIORITY, false, true,,, 0.2 );
	}

	//---------------------------------------------------------
	//	NotifyStopFiring (Scripted)
	//---------------------------------------------------------
	function NotifyStopFiring() 
	{
		GotoState( 'TransitionBackToNormal' );
	}

Begin:
	WGPawn.AddAnimToQueue( WGPawn.PawnAnimInfoClass.Static.PawnIdleAnim( WGPawn ), WGPawn.QUEUE_COWER_IDLE_PRIORITY, false, true,,, 1.0 );
	Sleep( 10.0 );
	Goto( 'Begin' );
}



//=========================================================
//	State Dismounting
//=========================================================
state Dismounting extends ManningPak88
{
	//---------------------------------------------------------
	//	BeginState (Dismounting)
	//---------------------------------------------------------
	function BeginState()
	{
		Super.BeginState();
		MountController.DoMountAction( Mount_DismountPak88FuseSetter, None, false, false, class'FlakvierlingCallback', WGPawn.Rotation );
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
}

simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FiringControllerClass=class'FiringControllerPAK88_'
}