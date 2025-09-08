//=============================================================================
// Infantry firing controller that specifically handles behavior when manning 
// Pak 36 Anti-Tank guns.
//
// Author: Neil Johnson, Gearbox Software.
//=============================================================================
class FiringControllerPak36_ extends FiringControllerInfantry;

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
var		float		TIMER_DURATION;
var		float		OutOfViewDot, CloseEnoughToFireDot;
var		float		InfantryZOffset;
var const float		AfterShotDelayTime;
var		Vector		TankZAdjust;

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
	if ( MyMind != None )
	{
		MyMind.FacingVector = NewTargetPoint;
	}
}

//---------------------------------------------------------
//	EnsureWeaponIsCurrent
//---------------------------------------------------------
function EnsureWeaponIsCurrent()
{
	if ( TheWeapon == None && WGPawn.Turret != None && WGPawn.Turret.IsA( 'WeapDEPak36_' ) )
	{		
		TheWeapon = WGPawn.Turret;
	}
}
//---------------------------------------------------------
//	AdjustAimNew
//---------------------------------------------------------
function Rotator AdjustAimNew( Ammunition Ammo, Vector ProjStart, Rotator AimRotator, optional out int bSkipDoTrace )
{
	// Sanity checks.
	if ( bNoAccuracyAdjust || Pawn == None || Target == None || TheWeapon == None || MyMind == None )
	{
		MyMind.NotifyPawnIsShooting();
		Target.IShotAtYou( Pawn, false );
		return AimRotator;
	}

	LogSelective( "AdjustAimNew: Target=="$Target.Name );

	// This is a projectile weapon, so the do-trace call is irrelevant.
	bSkipDoTrace = 1;

	if ( Target.IsA( 'gbxSVehicle' ) )
	{
		// Target is a tank/vehicle.
		LogSelective( "Target is a tank or vehicle." );
		if ( !gbxSVehicle( Target ).HasBeenFiredAtByAT( Pawn, TheWeapon ) && !WeapDEPak36_( TheWeapon ).TargetIsInKillZone( Target ) )
		{
			LogSelective( "First AT shot at target; doing purposeful miss." );
			AimRotator = ATPurposefulMiss( ProjStart, Target.Location, Target );
			
			gbxSVehicle( Target ).SetFiredAtByAT( Pawn, TheWeapon );
			Target.IShotAtYou( Pawn, false );
			return AimRotator;
		}
		else
		{
			// Direct shot at a tank.
			LogSelective( "Lobbing direct shot." );
			Target.IShotAtYou( Pawn, false );

			// Slight adjustment upwards to account for the fact that tanks have no collision box near their treads.
			AimRotator = Rotator( (Target.Location + TankZAdjust) - ProjStart );
			return AimRotator;
		}		
	}
	else
	{
		LogSelective( "Target is infantry; doing purposeful miss." );
		AimRotator = ATPurposefulMiss( ProjStart, Target.Location, Target );
		
		Target.IShotAtYou( Pawn, false );
		return AimRotator;
	}	
}


//---------------------------------------------------------
//	ATPurposefulMiss
//---------------------------------------------------------
function Rotator ATPurposefulMiss( Vector ProjStart, Vector TargetLoc, gbxPawn MissTarget, optional out int bSkipDoTrace )
{
	local Vector VectToTarget;

	LogSelective( "ATPurposefulMiss()." );

	// Shoot way over the target's head.
	VectToTarget = ( TargetLoc + Vect(0,0,200.0) ) - WGPawn.Location;

	return Rotator( VectToTarget );
}


//=========================================================
//	State GunningTurret
//=========================================================
state GunningTurret
{
	//---------------------------------------------------------
	//	ApproveShot (GunningTurret)
	//---------------------------------------------------------
	function bool ApproveShot( Rotator AimRotator )
	{
		return true;
	}

	//---------------------------------------------------------
	//	TargetOutOfView (GunningTurret)
	//---------------------------------------------------------
	function bool TargetOutOfView()
	{
		local float TheDot;
		local Vector SeeLoc, SuppressLoc, FailLoc;
		local int IsHeadShot;

		if ( Target == None )
			return false;

		TheDot = Normal( MyMind.FacingVector - TheWeapon.Location ) dot Vector( TheWeapon.Rotation );

		LogSelective( "TargetOutOfView: TheDot: "$TheDot );

		if ( TheDot < OutOfViewDot )
			return true;
		
		if ( MyMind.CanSeeOrSuppressFromPoint( Target, TheWeapon.GetMuzzleLocationWorld(), SeeLoc, IsHeadShot, SuppressLoc, FailLoc, 1 ) &&
			SeeLoc != Vect(0,0,0) )
			return false;
		else
			return true;
	}

	//---------------------------------------------------------
	//	CloseEnoughToFire (GunningTurret)
	//---------------------------------------------------------
	function bool CloseEnoughToFire()
	{
		local Rotator TempRot;
		local Vector ToTargetNorm, FacingVectNorm;
		local float TheDot, DistToTarget;

		if ( Target == None )
			return false;

		ToTargetNorm = Normal( MyMind.FacingVector - TheWeapon.Location );
		TempRot = WeapDEPak36_( TheWeapon ).GetFireRotation();

		FacingVectNorm = Vector( TempRot );
		TheDot = FacingVectNorm dot ToTargetNorm;

		DistToTarget = VSize( Target.Location - TheWeapon.Location );

		LogSelective( "CloseEnoughToFire: TheDot: "$TheDot );
		return ( TheDot >= CloseEnoughToFireDot && DistToTarget <= WeapDEPak36_( TheWeapon ).MaxFiringDist );
	}

	
	//---------------------------------------------------------
	//	Tick (GunningTurret)
	//---------------------------------------------------------
	function Tick( float DeltaTime )
	{
		Super.Tick( DeltaTime );

		if ( Target != None )
		{
			SetTargetPoint( Target.Location );
		}
	}

//-----------------------------------------
Begin:		// state GunningTurret
//-----------------------------------------
	
	if ( TargetOutOfView() )
	{
		WGPawn.StopFiringWeapon();
		NotifyTargetFailureMind( FAIL_NoVantage, None );		
	}
	else
	if ( CloseEnoughToFire() )
	{
		WGPawn.FireWeaponBurst( 1 );
		Sleep( AfterShotDelayTime );
	}
	else
	{
		WGPawn.StopFiringWeapon();
	}

	Sleep( 0.5 );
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
	MyLogSelectName="FCPAK36"
	TIMER_DURATION=0.75
	OutOfViewDot=0.9659
	//OutOfViewDot=0.9239
	CloseEnoughToFireDot=0.99
	InfantryZOffset=20.0

	AfterShotDelayTime=7.0
	TankZAdjust=Vect(0,0,40)
}