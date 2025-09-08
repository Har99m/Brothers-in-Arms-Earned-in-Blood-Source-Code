class MindPak36Loader extends Mind;

//---------------------------------------------------------
//	Variables
//---------------------------------------------------------
var Pawn MyAttacker;
var bool bFleeGrenade;
var float LastReloadedTime;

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

	FiringControllerPak36_( FiringController ).StartLoadingTurret();	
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
	
	GotoState( 'ManningPak' );
}

function TransitionToCombatReady() {}
function NotifyCombatReady() {}

//---------------------------------------------------------
//	StartJob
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
	// ReloadTurret (ManningPak)
	//---------------------------------------------------------
	function ReloadTurret()
	{
		GotoState( 'Reloading' );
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
	// Timer (ManningPak)
	//---------------------------------------------------------
	function Timer()
	{
		local gbxPawn Gunner;

		Super.Timer();		// Do all of the thinking a normal Mind does...

		// Then, check if we need to leave the weapon.		
		Gunner = WeapDEPak36_( WGPawn.Turret ).Gunner;		
		if ( Gunner == None || Gunner.IsDead() )
		{
			WeapDEPak36_( WGPawn.Turret ).ForceCrewDismount();
		}		
	}


Begin:

	WGPawn.PlayWaiting();

	Sleep( 1.0 );
	Goto( 'Begin' );
}

//=========================================================
//	State DelayBetweenShots
//=========================================================
/*
state DelayBetweenShots extends ManningPak
{
	//---------------------------------------------------------
	// BeginState (DelayBetweenShots)
	//---------------------------------------------------------
	function BeginState() 
	{		
		LastReloadedTime = Level.TimeSeconds;
		LogSelective( "DelayBetweenShots.BeginState(): LastReloadedTime=="$LastReloadedTime );
	}
	
	//---------------------------------------------------------
	// EndState (DelayBetweenShots)
	//---------------------------------------------------------
	function EndState() 
	{
		LogSelective( "DelayBetweenShots.EndState()." );
		LastReloadedTime = 0.0;
	}

	//---------------------------------------------------------
	// Tick (DelayBetweenShots)
	//---------------------------------------------------------
	function Tick( float DeltaTime )
	{
		Super.Tick( DeltaTime );
		
		if ( LastReloadedTime > 0.0 && Level.TimeSeconds > ( LastReloadedTime + AfterShotDelayTime ) )
			GotoState( 'ManningPak' );
	}

	function ReloadTurret() {}
}
*/

//=========================================================
//	State Reloading
//=========================================================
state Reloading extends ManningPak
{
	function BeginState() {}
	function EndState() {}

	//---------------------------------------------------------
	// NotifyReloadFinished (Reloading)
	//---------------------------------------------------------
	function NotifyReloadFinished()
	{
		GotoState( 'ManningPak' );
	}

Begin:
	WGPawn.PlayReloadTurret();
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
		MountController.DoMountAction( Mount_DismountPak36Loader, None, false, false, class'FlakvierlingCallback', WGPawn.Rotation );
	}	
}

simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FiringControllerClass=class'FiringControllerPak36_'
	MyLogSelectName="MINDPAK36LOADER"	
}