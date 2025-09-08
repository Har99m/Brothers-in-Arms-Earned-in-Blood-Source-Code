class MindPak36Gunner extends Mind
	native;

//---------------------------------------------------------
// Variables
//---------------------------------------------------------
var Pawn	MyAttacker;
var bool	bFleeGrenade;
var float	PriorityCutoffDot;
var float	EnemyTooCloseDist;

cpptext
{
	virtual float CalculateTargetPriority( FTargetInfo& targetInfo, int ndx, float closestDistance );
}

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

	FiringControllerPak36_( FiringController ).StartGunningTurret();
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

	GotoState( 'ManningPak' );
}

function TransitionToCombatReady() {}
function NotifyCombatReady() {}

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
//	State ManningPak
//=========================================================
state ManningPak
{
	//---------------------------------------------------------
	//	DecideFacingPolicy (ManningPak)
	//---------------------------------------------------------
	function DecideFacingPolicy()
	{
		RequestFacingPolicy( FACE_Vector );
	}

	//---------------------------------------------------------
	//	RequestFacingPolicy (ManningPak)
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
	//	SeeImpact (ManningPak)
	//---------------------------------------------------------
	function SeeImpact( Pawn instigator, float impactSeverity, float distance )
	{
		Super.SeeImpact( instigator, impactSeverity, distance );
		
		// Is the shot from behind this weapon, or is it within the NoShotProtectionDist?  If so, break out.
		if ( ShouldIDismount( instigator.Location ) )
		{
			WGPawn.Turret.ForceCrewDismount( instigator );
		}
	}

	//---------------------------------------------------------
	//	NotifyNearbyTrace (ManningPak)
	//---------------------------------------------------------
	function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
	{
		Super.NotifyNearbyTrace( Other, TouchLocation, TouchNormal, End, Start, Extent, TraceFlags );
		
		// Is the shot from behind this weapon, or is it within the NoShotProtectionDist?  If so, break out.
		if ( Other.IsA( 'Weapon' ) )
		{
			if ( Other.Instigator != None && ShouldIDismount( Other.Instigator.Location ) )
			{
				WGPawn.Turret.ForceCrewDismount( Pawn( Other ) );
			}
		}
	}

	//---------------------------------------------------------
	//	NotifyTakeHit (ManningPak)
	//---------------------------------------------------------
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{
		MyAttacker = gbxPawn( instigatedBy );
		Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );
		
		// Is the shot from behind this weapon, or is it within the NoShotProtectionDist?  If so, break out.
		WGPawn.Turret.ForceCrewDismount( InstigatedBy );
	}

	//---------------------------------------------------------
	//	NotifyTargetFailure (ManningPak)
	//---------------------------------------------------------
	function NotifyTargetFailure( Pawn Target, optional ETargetFailure FailCode, optional gbxPawn TheBlocker )
	{
		RelegateEnemy();
	}

	//---------------------------------------------------------
	//	ShouldIDismount (ManningPak)
	//---------------------------------------------------------
	function bool ShouldIDismount( Vector InstigatorLoc )
	{
		local float DotVal;

		DotVal = Vector( WGPawn.Turret.Rotation ) Dot Normal( InstigatorLoc - WGPawn.Turret.Location );
		if ( DotVal < 0.7071 )
		{		
			return true;
		}
		else if ( VSize( InstigatorLoc - WGPawn.Location ) < WGPawn.Turret.NoShotProtectionDist )
		{
			return true;
		}
		else
		{
			return false;
		}
	}

	//---------------------------------------------------------
	//	FleeGrenadeAction (ManningPak)
	//---------------------------------------------------------
	function FleeGrenadeAction()
	{
		bFleeGrenade = true;
		WGPawn.Turret.ForceCrewDismount( PerceivedGrenades[ PerceivedGrenades.Length - 1 ].Instigator );
	}


	//---------------------------------------------------------
	// BreakOutJustMe (ManningPak)
	//---------------------------------------------------------
	function BreakOutJustMe( optional Pawn InstigatedBy )
	{		
		MyAttacker = InstigatedBy;
		GotoState( 'Dismounting' );
	}

	//---------------------------------------------------------
	// Timer (ManningPak)
	//---------------------------------------------------------
	function Timer()
	{
		local int i;
		local gbxPawn Loader;

		Super.Timer();		// Do all of the thinking a normal Mind does...

		// Then, check if we need to leave the weapon.
		Loader = WeapDEPak36_( WGPawn.Turret ).Loader;		
		if ( Loader == None || Loader.IsDead() )
		{
			WeapDEPak36_( WGPawn.Turret ).ForceCrewDismount();
		}	

		for ( i=0; i < TargetQueue.Length; ++i )
		{
			if ( TargetQueue[i].bIgnored == 0 )
			{
				if ( TargetQueue[i].TargetDistance <= EnemyTooCloseDist )
				{
					WeapDEPak36_( WGPawn.Turret ).ForceCrewDismount();
				}
			}
		}
	}
}


//=========================================================
//	State PickingUpAndMovingPak
//=========================================================
state PickingUpAndMovingPak
{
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
		MountController.DoMountAction( Mount_DismountPak36Gunner, None, false, false, class'FlakvierlingCallback', WGPawn.Rotation );
	}	
}

simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FiringControllerClass=class'FiringControllerPak36_'
	MyLogSelectName="MINDPAK36GUNNER"
	//PriorityCutoffDot=0.9659
	PriorityCutoffDot=0.9239
}