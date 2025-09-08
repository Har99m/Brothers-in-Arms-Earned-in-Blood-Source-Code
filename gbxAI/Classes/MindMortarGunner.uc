class MindMortarGunner extends Mind;


//---------------------------------------------------------
// Variables
//---------------------------------------------------------
var Pawn	MyAttacker;
var float	EnemyTooCloseDist;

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

	FiringControllerMortar( FiringController ).StartGunningTurret();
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
	EnemyTooCloseDist = WGPawn.Turret.EnemyTooCloseDist;

	TimerInterval = Level.AIMaxThinkInterval;
	ThinkStart = 1 + Level.AIGetNextThinkStart();
	SetTimer( ThinkStart, true );

	EnemyTooCloseDist = WGPawn.Turret.EnemyTooCloseDist;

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
	//	DecideFacingPolicy (ManningMortar)
	//---------------------------------------------------------
	function DecideFacingPolicy()
	{
		RequestFacingPolicy( FACE_Vector );
	}

	//---------------------------------------------------------
	//	RequestFacingPolicy (ManningMortar)
	//---------------------------------------------------------
	function bool RequestFacingPolicy( EFacingPolicy policy )
	{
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
	// BreakOutJustMe (ManningMortar)
	//---------------------------------------------------------
	function BreakOutJustMe( optional Pawn InstigatedBy )
	{		
		MyAttacker = InstigatedBy;
		GotoState( 'Dismounting' );
	}

	//---------------------------------------------------------
	// Timer (ManningMortar)
	//---------------------------------------------------------
	function Timer()
	{		
		local int i;
		local gbxPawn LeftLoader, RightLoader;
		local WeapDEMortar TheMortar;

		Super.Timer();		// Do all of the thinking a normal Mind does...

		// Then, check if we need to leave the weapon.		
		TheMortar = WeapDEMortar( WGPawn.Turret );
		if ( TheMortar.CurCrewSize > 1 )
		{
			LeftLoader = TheMortar.LeftLoader;
			RightLoader = TheMortar.RightLoader;
			
			if ( TheMortar.CurCrewSize >= 2 && ( LeftLoader == None || LeftLoader.IsDead() ) )
			{
				WGPawn.Turret.ForceCrewDismount();
			}
			else
			if ( TheMortar.CurCrewSize == 3 && ( RightLoader == None || RightLoader.IsDead() ) )
			{
				WGPawn.Turret.ForceCrewDismount();
			}
			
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
		MountController.DoMountAction( Mount_DismountMortarGunner, None, false, false, class'FlakvierlingCallback', WGPawn.Rotation );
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
	MyLogSelectName="MINDMORTARGUNNER"
}