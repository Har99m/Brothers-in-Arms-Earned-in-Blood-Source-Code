//=============================================================================
// Infantry firing controller that specifically handles behavior when manning 
// Flakvierling anti-aircraft guns.
//
// Author: Neil Johnson, Gearbox Software.
//=============================================================================
class FiringControllerFlakV extends FiringControllerInfantry;

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
var		float		TIMER_DURATION;

//---------------------------------------------------------
//	StartGunningTurret
//---------------------------------------------------------
function StartGunningTurret()
{
	LogSelective( "StartGunningTurret." );
	GotoState( 'GunningTurret' );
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
//	SetTargetPoint
//---------------------------------------------------------
function SetTargetPoint( Vector NewTargetPoint )
{
	MyMind.FacingVector = NewTargetPoint;
}

//---------------------------------------------------------
//	EnsureWeaponIsCurrent
//---------------------------------------------------------
function EnsureWeaponIsCurrent()
{
	if ( TheWeapon == None && WGPawn.Turret != None && WGPawn.Turret.IsA( 'WeapDEFlakvierling' ) )
	{		
		TheWeapon = WGPawn.Turret;
	}
}

//=========================================================
//	State GunningTurret
//=========================================================
state GunningTurret
{	
	//---------------------------------------------------------
	//	BeginState (GunningTurret)
	//---------------------------------------------------------
	function BeginState()
	{
		Super.BeginState();
		MyMind.SetFacingPolicy( FACE_Vector );
		SetTimer(TIMER_DURATION, true);
	}	

	//---------------------------------------------------------
	//	ApproveShot (GunningTurret)
	//---------------------------------------------------------
	function bool ApproveShot( Rotator AimRotator )
	{
		return true;
	}

	//---------------------------------------------------------
	//	CloseEnoughToFire (GunningTurret)
	//---------------------------------------------------------
	function bool CloseEnoughToFire()
	{
		local Rotator TempRot;
		local Vector ToTargetNorm, FacingVectNorm;
		local float TheDot;

		ToTargetNorm = Normal( MyMind.FacingVector - WGPawn.Location );
		TempRot = WeapDEFlakVierling( TheWeapon ).GetFireRotation();

		FacingVectNorm = Vector( TempRot );
		TheDot = FacingVectNorm dot ToTargetNorm;

		//log( "TheDot: "$TheDot, 'naj' );
		return ( TheDot >= 0.85 );
	}	

//-----------------------------------------
Begin:		// state GunningTurret
//-----------------------------------------
	
	if ( CloseEnoughToFire() )
	{
		WGPawn.StartFiringWeapon();		
	}
	else
	{
		WGPawn.StopFiringWeapon();
	}	

	Sleep( 1.0 );
	Goto( 'Begin' );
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
	MyLogSelectName="FCFLAKV"
	TIMER_DURATION=0.75
}