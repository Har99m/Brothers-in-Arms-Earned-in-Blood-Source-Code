class MindMortarLoader extends Mind;

//---------------------------------------------------------
// Variables
//---------------------------------------------------------
var Pawn	MyAttacker;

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

	FiringControllerMortar( FiringController ).StartLoadingTurret();	
}

//---------------------------------------------------------
//	StartJob
//---------------------------------------------------------
function StartJob( optional EJobType NewJob )
{
	local float ThinkStart;

	Super.StartJob( NewJob );
	WGPawn.LastWeapon = WGPawn.Weapon;
	WGPawn.CompleteTurretMount( false );

	TimerInterval = Level.AIMaxThinkInterval;
	ThinkStart = 1 + Level.AIGetNextThinkStart();
	SetTimer( ThinkStart, true );

	GotoState( 'ManningMortar' );
}

function TransitionToCombatReady() {}
function NotifyCombatReady() {}

//=========================================================
//	State ManningMortar
//=========================================================
state ManningMortar
{
	//---------------------------------------------------------
	// BreakOutJustMe (ManningMortar)
	//---------------------------------------------------------
	function BreakOutJustMe( optional Pawn InstigatedBy )
	{		
		MyAttacker = InstigatedBy;
		GotoState( 'Dismounting' );
	}

	//---------------------------------------------------------
	//	SeeImpact (ManningMortar)
	//---------------------------------------------------------
	function SeeImpact( Pawn instigator, float impactSeverity, float distance )
	{
		Super.SeeImpact( instigator, impactSeverity, distance );
		
		if ( WeapDEMortar( WGPawn.Turret ).bDismountWhenNearbyImpacts && distance <= WeapDEMortar( WGPawn.Turret ).NoticeBulletImpactsDist )
		{
			WGPawn.Turret.ForceCrewDismount( instigator );
		}
	}

	//---------------------------------------------------------
	//	NotifyNearbyTrace (ManningMortar)
	//---------------------------------------------------------
	function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
	{
		Super.NotifyNearbyTrace( Other, TouchLocation, TouchNormal, End, Start, Extent, TraceFlags );
		
		if ( WeapDEMortar( WGPawn.Turret ).bDismountWhenNearbyWhizzes )
		{
			if ( Other.IsA( 'Weapon' ) )
			{
				WGPawn.Turret.ForceCrewDismount( Pawn( Other ) );
			}
		}
	}

	//---------------------------------------------------------
	//	NotifyTakeHit (ManningMortar)
	//---------------------------------------------------------
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{
		MyAttacker = gbxPawn( instigatedBy );
		Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );
		
		// Is the shot from behind this weapon, or is it within the NoShotProtectionDist?  If so, break out.
		WGPawn.Turret.ForceCrewDismount( InstigatedBy );
	}

	//---------------------------------------------------------
	//	FleeGrenadeAction (ManningMortar)
	//---------------------------------------------------------
	function FleeGrenadeAction()
	{
		WGPawn.Turret.ForceCrewDismount();
	}

	//---------------------------------------------------------
	// Timer (ManningMortar)
	//---------------------------------------------------------
	function Timer()
	{
		local gbxPawn Gunner;

		Super.Timer();		// Do all of the thinking a normal Mind does...

		// Then, check if we need to leave the weapon.		
		Gunner = WeapDEMortar( WGPawn.Turret ).Gunner;		
		if ( Gunner == None || Gunner.IsDead() )
		{
			WGPawn.Turret.ForceCrewDismount();
		}		
	}

Begin:

	WGPawn.PlayWaiting();

	Sleep( 1.0 );
	Goto( 'Begin' );
}

//=========================================================
//	State Dismounting
//=========================================================
state Dismounting
{
	//---------------------------------------------------------
	//	BeginState (Dismounting)
	//---------------------------------------------------------
	function BeginState()
	{
		WGPawn.FlushAnimQueueChannel( 0 );
		MountController.DoMountAction( Mount_DismountMortarLoader, None, false, false, class'FlakvierlingCallback', WGPawn.Rotation );
	}	
}

//---------------------------------------------------------
//	PostMindChangeTasks
//---------------------------------------------------------
function PostMindChangeTasks( Mind NewMind ) 
{
	Super.PostMindChangeTasks( NewMind );

	NewMind.StartJob();
	
	//NewMind.MindSwitched( MyAttacker );		
	MyAttacker = None;
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FiringControllerClass=class'FiringControllerMortar'
	MyLogSelectName="MINDMORTARLOADER"
}