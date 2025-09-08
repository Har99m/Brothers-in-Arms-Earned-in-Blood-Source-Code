class MindFlakvierlingLoader extends Mind;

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

	BracingAnim = WeapDEFlakvierling( WGPawn.Turret ).GetBracingAnim( WGPawn );

	FiringControllerFlakv( FiringController ).StartLoadingTurret();	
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
		bBracing = false;
		WGPawn.FlushAnimQueueChannel( 0 );
		WGPawn.PlayWaiting();
	}

	//---------------------------------------------------------
	// NotifyBeginFiring (ManningFlakvierling)
	//---------------------------------------------------------
	function NotifyBeginFiring() 
	{
		GotoState( 'BracingSelf' );
	}

	//---------------------------------------------------------
	// Reload (ManningFlakvierling)
	//---------------------------------------------------------
	function ReloadTurret()
	{
		GotoState( 'Reloading' );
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
	// NotifyIdleFinished (ManningFlakvierling)
	//---------------------------------------------------------
	function NotifyIdleFinished() 
	{
		WGPawn.PlayWaiting();
	}

	//---------------------------------------------------------
	// Timer (ManningFlakvierling)
	//---------------------------------------------------------
	function Timer()
	{
		local gbxPawn Gunner;

		Super.Timer();		// Do all of the thinking a normal Mind does...

		// Then, check if we need to leave the weapon.		
		Gunner = WeapDEFlakvierling( WGPawn.Turret ).Gunner;		
		if ( Gunner == None || Gunner.IsDead() )
		{
			WeapDEFlakvierling( WGPawn.Turret ).ForceCrewDismount();
		}		
	}
}

//=========================================================
//	State BracingSelf
//=========================================================
state BracingSelf extends ManningFlakvierling	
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
state TransitionBackToNormal extends ManningFlakvierling
{
	function BeginState() {}
	function EndState() {}

Begin:
	WGPawn.AddAnimToQueue( WGPawn.PawnAnimInfoClass.Static.PawnIdleAnim( WGPawn ), WGPawn.QUEUE_COWER_IDLE_PRIORITY+1, true, false,,, 0.5 );
	//WGPawn.PlayAnim( WGPawn.PawnAnimInfoClass.Static.PawnIdleAnim( WGPawn ), 1.0, 0.5 );
	
	Sleep( 1.0 );
	
	GotoState( 'ManningFlakvierling' );
}

//=========================================================
//	State Reloading
//=========================================================
state Reloading extends ManningFlakvierling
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
			GotoState( 'ManningFlakvierling' );
	}

Begin:
	WGPawn.AddAnimToQueue( WGPawn.PawnAnimInfoClass.Static.PawnReloadAnim( WGPawn ), WGPawn.QUEUE_COWER_IDLE_PRIORITY+2, true, false, true, 1.0, 0.15, class'FlakVReloadCallback' );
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
		Super.BeginState();
		MountController.DoMountAction( Mount_DismountFlakVLoader, None, false, false, class'FlakvierlingCallback', WGPawn.Rotation );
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
	//MyLogSelectName="MINDFLAKVLOADER"
}