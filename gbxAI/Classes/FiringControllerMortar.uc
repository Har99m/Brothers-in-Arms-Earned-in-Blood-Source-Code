class FiringControllerMortar extends FiringControllerInfantry;

var WeapDEMortar	TheMortar;
var int				ShotsRemaining;

const QUEUE_ADJUST_PRIORITY	= 95;
const QUEUE_IDLE_PRIORITY = 90;

//---------------------------------------------------------
//	StartGunningTurret
//---------------------------------------------------------
function StartGunningTurret()
{
	LogSelective( "StartGunningTurret." );
	GotoState( 'Idling' );
}

//---------------------------------------------------------
//	StartLoadingTurret
//---------------------------------------------------------
function StartLoadingTurret()
{
	LogSelective( "StartLoadingTurret." );
	GotoState( 'LoadingTurret' );
}

//---------------------------------------------------------
//	EnsureWeaponIsCurrent
//---------------------------------------------------------
function EnsureWeaponIsCurrent()
{
	if ( TheWeapon == None && WGPawn.Turret != None && WGPawn.Turret.IsA( 'WeapDEMortar' ) )
	{		
		TheWeapon = WGPawn.Turret;
		TheMortar = WeapDEMortar( TheWeapon );
	}
}

//---------------------------------------------------------
//	SetTarget
//---------------------------------------------------------
// The Target var is irrelevant in this FC subclass.
function SetTarget( Pawn NewTarget ) {}

//=========================================================
//	State Idling
//=========================================================
state Idling
{	
	function BeginState()
	{
		WGPawn.PlayWaiting();		
	}

Begin:
	if ( TheMortar != None && TheMortar.Target != None && TheMortar.ReadyToShoot() )
	{
		GotoState( 'Aiming' );
	}
	else
	{
		Sleep( 1.0 );
		Goto( 'Begin' );
	}
	
}

//=========================================================
//	State WaitingBetweenShots
//=========================================================
state WaitingBetweenShots
{
	function BeginState()
	{
		WGPawn.AddAnimToQueue( 'de_mortar_gunner_idle_3', QUEUE_IDLE_PRIORITY, false, true, false, 1.0, 6.0, class'PawnAnimRandomIdleCallback' );
		
		if ( TheMortar != None )
			SetTimer( TheMortar.TimeBetweenShots, false );
		else
			SetTimer( 1.0, false );
	}

	function Timer()
	{
		if ( TheMortar != None && TheMortar.Target != None && TheMortar.ClipAmt > 0 )
		{
			if ( TheMortar.ReadyToShoot() )
				GotoState( 'Aiming' );
			else
				SetTimer( 1.0, false );
		}
		else
		{
			GotoState( 'Idling' );
		}
	}
}

//=========================================================
//	State Aiming
//=========================================================
state Aiming
{
	function BeginState()	
	{	
		if ( !WGPawn.bHidden && !TheMortar.IndependentFireMode() )
		{
			WGPawn.FlushAnimQueueChannel( 0 );
			WGPawn.AddAnimToQueue( 'de_mortar_gunner_idle_3', QUEUE_ADJUST_PRIORITY, false, false,,, 0.15 );		
			SetTimer( 2.0, false );
		}
		else
		{
			WGPawn.FireWeaponBurst( 1 );
			GotoState( 'WaitingBetweenShots' );
		}
	}

	function Timer()
	{
		WGPawn.FireWeaponBurst( 1 );
		GotoState( 'WaitingBetweenShots' );
	}
}

//=========================================================
//	State LoadingTurret
//=========================================================
state LoadingTurret
{
	// This state essentially does nothing, because the loader
	// never actually has to fire the gun.
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	MyLogSelectName="FCMORTAR"
}
