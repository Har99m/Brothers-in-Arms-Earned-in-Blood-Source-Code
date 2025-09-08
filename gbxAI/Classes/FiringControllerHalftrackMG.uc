//=============================================================================
// Infantry firing controller that specifically handles behavior when manning 
// the MG42 machine gun on the Halftrack
//=============================================================================
class FiringControllerHalftrackMG extends FiringControllerInfantry
	native;

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------

var enum E_HT_KillZone
{
	HTMG_KZ_None,
	HTMG_KZ_ZoneOne,
	HTMG_KZ_ZoneTwo,
	HTMG_KZ_ZoneThree,
	HTMG_KZ_Suppress,
}
KillZone;					// When on turret weapons, the current kill zone.

var bool			bIsTargetingEnemy;
var bool			bIsSweeping;
var Vector			SweepPath;					// Vector from turret weapon to target.
var Vector			SweepStart;					// Turret sweep starting point.
var float			T;							// Parametric t-value used in sweeping the weapon.

var vector			FacingVector;

var float			SWEEP_END_OFFSET;
var float			SWEEP_START_OFFSET;

var const float		SWEEPSTART_OFFSET;			// Offset from the path-start from which to start a sweep.
var const float		OVERSHOOT_OFFSET;			// Offset past the target to go when sweeping.
var const float		SWEEP_ERROR_ZONE3;			// Error-offset when the target is in kill-zone 3.
var int				ShotCount;

var bool bGunFiring;      //DLEVY
var Pawn DesiredNewTarget; //DLEVY

var Halftrack MyHalftrack;
var WeapDEHalftrackMG42_ MyMG42;

native function StopWaiting();


//---------------------------------------------------------
//	StartManningTurret
//---------------------------------------------------------
function StartManningTurret()
{
	LogSelective( "StartManningTurret." );

	MyMind.SetFacingPolicy( FACE_NoChange );
	FacingVector = Pawn.Location + 1000.0f * vector(Pawn.Rotation);

	bIsTargetingEnemy = false;
	bIsSweeping = false;

	GotoState( 'ManningTurret' );
}

//---------------------------------------------------------
//	EnsureWeaponIsCurrent
//---------------------------------------------------------
function EnsureWeaponIsCurrent()
{
	if ( MyMind == None )
		return;

	if ( Pawn != None && Pawn.Weapon != None && TheWeapon != Pawn.Weapon )
	{		
		TheWeapon = gbxWeapon( Pawn.Weapon );		
	}
}

function int GetRotDiff(int A, int B)
{
	local int comp;

	comp = (A - B) & 65535;
	if (comp > 32768)
		comp -= 65536;

	return comp;
}

function Tick(float DeltaTime)
{
	local rotator FacingRot;
	local int YawDiff, PitchDiff;
	local int ndx;
	local vector EnemyLoc;

	super.Tick(DeltaTime);

	if (MyMind == None)
		return;

	if (MyHalftrack == None)
	{
		MyHalftrack = MindHalftrackMG42Gunner(MyMind).MyHalftrack;
	}

	if (MyMG42 == None)
	{
		MyMG42 = MindHalftrackMG42Gunner(MyMind).MyHalftrack.MyMG;
	}

	if (bIsTargetingEnemy)
	{
		// Face the Enemy himself if he is visible.  Otherwise, face his last known location.			
		ndx = MyMind.FindTargetInQueue( MyMind.Enemy );

		if ( ndx > -1 )
		{
			if ( MyMind.TargetQueue[ ndx ].TargetExposureToMe > 0.25 )
			{
				EnemyLoc = MyMind.Enemy.Location;
			}
			else
			{
				EnemyLoc = MyMind.TargetQueue[ ndx ].LastKnownLocation;
			}
		}
		else
		{
			EnemyLoc = MyMind.Enemy.Location;
		}

		FacingVector = EnemyLoc;
	}
	else if (bIsSweeping)
	{
		FacingVector = SweepStart + T * SweepPath;

		// Update the t-value.
		T += DeltaTime;

		if ( T > 1.0)
		{
			T = 0.0;
			bIsSweeping = false;
		}
	}

	// convert FacingVector to a rotator...
	FacingRot = rotator(FacingVector - Pawn.Location);

	// Restrict the yaw to the cone of fire.
	//RotDelta = PreviousHalftrackRotation - FacingRot;  // delta is negative change since previous frame

	//FacingRot.Pitch = (FacingRot.Pitch + RotDelta.Pitch) & 65535;
	//FacingRot.Yaw = (FacingRot.Yaw + RotDelta.Yaw) & 65535;
	//FacingRot.Roll = 0;  // always reset the roll to 0 to make the iron sights view "level"

	//PreviousHalftrackRotation = MyHalftrack.Rotation;

	// Yaw.
	YawDiff = GetRotDiff(FacingRot.Yaw, MyHalftrack.Rotation.Yaw);
	if (YawDiff > MyMG42.HorizFieldUU)
		FacingRot.Yaw = (MyHalftrack.Rotation.Yaw + MyMG42.HorizFieldUU) & 65535;
	else if (YawDiff < -MyMG42.HorizFieldUU)
		FacingRot.Yaw = (MyHalftrack.Rotation.Yaw - MyMG42.HorizFieldUU) & 65535;

	// Pitch.
	PitchDiff = GetRotDiff(FacingRot.Pitch, MyHalftrack.Rotation.Pitch);
	if (PitchDiff > MyMG42.VertFieldUU)
		FacingRot.Pitch = (MyHalftrack.Rotation.Pitch + MyMG42.VertFieldUU) & 65535;
	else if (PitchDiff < -MyMG42.VertFieldUU)
		FacingRot.Pitch = (MyHalftrack.Rotation.Pitch - MyMG42.VertFieldUU) & 65535;

	FacingVector = Pawn.Location + 1000.0f * vector(FacingRot);

	MyMind.SetRotation(FacingRot);
	MyMG42.FaceRotation(FacingRot);
}

//---------------------------------------------------------
//	CalcKillZone
//---------------------------------------------------------
function E_HT_KillZone CalcKillZone( float DistToTarget )
{
	//local float DistToTarget;
	local bool bCSSResult;

	// First things first.  Is the target even in our visibility cone?
	if ( !Pawn.Turret.PointIsInMyConeOfFire( Target.Location ) )
		return HTMG_KZ_None;

	// Don't calculate a sweep path if the target is under cover.
	// Check for suppression.
	bCSSResult = MyMind.CanSeeOrSuppressFromPoint( Target, TheWeapon.GetMuzzleLocationWorld(), SeeLoc, IsHeadShot, SuppressLoc, FailLoc ); 

	if ( SuppressLoc != Vect(0,0,0 ) )
	{
		return HTMG_KZ_Suppress;
	}
	
	if ( DistToTarget < 0 )
	{
		// Error: target wasn't found in the Mind's TargetQueue, but we need to keep moving here.  Calculate the distance directly.
		DistToTarget = VSizeIgnoreZ( Target.Location - Pawn.Location );
	}

	if ( DistToTarget < Pawn.Turret.Zone1OuterRadius )
	{
		LogSelective( "Zone 1..." );
		return HTMG_KZ_ZoneOne;
	}
	else if ( DistToTarget < Pawn.Turret.Zone2OuterRadius )
	{
		LogSelective( "Zone 2..." );
		return HTMG_KZ_ZoneTwo;
	}
	else if ( DistToTarget < Pawn.Turret.Zone3OuterRadius )
	{
		LogSelective( "Zone 3..." );
		return HTMG_KZ_ZoneThree;
	}
	else
	{
		LogSelective( "Zone NoZone..." );
		return HTMG_KZ_None;
	}
}

//=========================================================
//	State ManningTurret
//=========================================================
state ManningTurret
{			
	function BeginState()
	{
		Pawn.bPhysicsAnimUpdate = false;
	}

	function EndState()
	{
		Pawn.bPhysicsAnimUpdate = true;
	}

	//---------------------------------------------------------
	//	Think
	//---------------------------------------------------------
	function Think()
	{
		// GBX:naj - Now calculating the killzone every think-cycle instead at the beginning of every burst.
		// This makes MG gunners more responsive to enemies crossing from one killzone into another.
		// If the target has crossed into a new kill zone, reset the state code.
		local E_HT_KillZone NewKillZone;
		local float TargetDistance;

		UpdateTargetKnownLocation( TargetDistance );
		NewKillZone = CalcKillZone( TargetDistance );

		if ( NewKillZone != KillZone )
		{
			KillZone = NewKillZone;
			GotoState('ManningTurret', 'ChangingTarget');
		}	
		else
		{
			KillZone = NewKillZone;
		}
	}

	//---------------------------------------------------------
	//	SetTarget
	//---------------------------------------------------------
	function SetTarget( Pawn NewTarget )
	{ 
	//start DLEVY 1/7/05

	// fix for bug #7254. 
	// Problem was that when player went behind MG
	// while it was firing a teammates in front of it,
	// it could retarget the player in the middle of the burst due to Mind.SetEnemy 
	// and circumvent the check which prevents shooting at targets outside of cone
	// for a a very very short time, but since the MG bullets are instakill only one hit is needed
	// To resolve this I have added a check to this FiringControllerMG.SetTarget()
	// where if it is called while the gun is actively firing in Zone1
	// we stop the gun from firing before changing the Target

		DesiredNewTarget = NewTarget;
		if (bGunFiring )
		{
			GotoState('ManningTurret', 'ChangingTarget');
			return;
		}
	//end DLEVY 1/7/05

		if ( NewTarget == Target )
			return;

		Target = gbxPawn( NewTarget );
		Threat = Target;

		FrustrationLevel = 0.0;
		NewTargetTimeStamp = Level.TimeSeconds;	
		GotoState('ManningTurret', 'Begin');  //DLEVY 1/6/05
	}

	//---------------------------------------------------------
	//	GetTraceExtents (ManningTurret)
	//---------------------------------------------------------
	function GetTraceExtents( out Vector StartTrace, out Vector EndTrace )
	{
		StartTrace = Pawn.Weapon.GetMuzzleLocationWorld();
		EndTrace = Pawn.Weapon.GetMuzzleLocationWorld() + (Vect(10000,0,0) >> Pawn.Weapon.Rotation);
	}

	//---------------------------------------------------------
	//	FriendlyInTheWayFromLocation (ManningTurret)
	//---------------------------------------------------------
	function bool FriendlyInTheWayFromLocation( Vector FromLocation, optional out gbxPawn BlockingFriendly )
	{
		return false;		
	}

	//---------------------------------------------------------
	//	CalculateDistToTarget (ManningTurret)
	//---------------------------------------------------------
	function float CalculateDistToTarget()
	{
		return VSizeIgnoreZ( TargetLastKnownLoc - Pawn.Location );
	}	

	//---------------------------------------------------------
	//	CalculateSweepPath (ManningTurret)
	//---------------------------------------------------------
	function CalculateSweepPath( E_HT_KillZone KillZone )
	{
		local Vector SkyPoint, SkyPointTemp, FireDir, EndPos, HitNorm, X,Y,Z;
		local int RandomDir;

		SkyPoint = TargetLastKnownLoc + Vect(0,0,1000.0);	// Wayyy up in the sky above the target.

		FireDir = TargetLastKnownLoc - Pawn.Turret.Location;
		FireDir.Z = 0;
		FireDir = Normal( FireDir );

		// If the target is higher in elevation, use the target's
		// head as the end point.
		if ( TargetLastKnownLoc.Z > ( Pawn.Location.Z + 100.0 ) )
		{
			// Gunner is below the target in elevation.
			EndPos = TargetLastKnownLoc + Target.EyePosition();
			SweepStart = Pawn.Turret.Location;
		}
		else
		{
			// Gunner is up in the air above target.
			SkyPointTemp = SkyPoint + SWEEP_END_OFFSET * FireDir;
			Trace( EndPos, HitNorm, SkyPointTemp + Vect(0,0,-2000), SkyPointTemp );

			SkyPointTemp = SkyPoint - SWEEP_START_OFFSET * FireDir;
			Trace( SweepStart, HitNorm, SkyPointTemp + Vect(0,0,-2000), SkyPointTemp );
		}

		if ( KillZone == HTMG_KZ_Suppress )
		{
			EndPos = SuppressLoc;
		}
		

		SweepPath = EndPos - SweepStart;

		// If in the third (outermost) killzone,
		// adjust the root path by an over-correction offset.
		if ( KillZone == HTMG_KZ_ZoneThree )
		{
			if (Rand(2) == 0)
				RandomDir = 1;
			else
				RandomDir = -1;

			GetAxes(Pawn.Turret.Rotation, X,Y,Z);
			SweepPath += SWEEP_ERROR_ZONE3 * RandomDir * Y;
		}
	}

	//---------------------------------------------------------
	//	GetPauseTime (ManningTurret)
	//---------------------------------------------------------
	function float GetPauseTime()
	{
		local float Min, Max;

		if ( Pawn.Turret == None )
			return 0.0;

		if ( Pawn.Turret.bIgnoreSuppression )
		{
			Pawn.Turret.GetBestPauseTime( SL_UNSUPPRESSED, Min, Max );
		}
		else
		{
			Pawn.Turret.GetBestPauseTime( MyMind.GetSuppressionLevel(), Min, Max );
		}

		return RandRange( Min, Max );
	}

	//---------------------------------------------------------
	//	ApproveShot
	//---------------------------------------------------------
	function bool ApproveShot( Rotator AimRotator )
	{
		return true;
	}

	//---------------------------------------------------------
	//	AdjustAimNew (ManningTurret)
	//---------------------------------------------------------
	function Rotator AdjustAimNew( Ammunition Ammo, Vector ProjStart, Rotator AimRotator, optional out int bSkipDoTrace )
	{		
		local Actor HitActor;
		local float DistToTarget, RepelBulletsCutoffDist;
		local bool bDoWarningShot, bShotWouldCollide, bMissOnPurpose;
		local Vector HitLoc, HitNormal, MuzzleLoc;

		MuzzleLoc = TheWeapon.GetMuzzleLocationWorld();

		if ( KillZone == HTMG_KZ_ZoneOne )
		{
			// Shoot right at the target's head half of the time.
			if ( ShotCount++ % 2 == 0 )
				AimRotator = Rotator( ( Target.Location + Target.EyePosition() ) - MuzzleLoc );
			else
				AimRotator = Rotator( Target.Location - MuzzleLoc );
		}
		else
		{
			MyMind.ApplyAccuracy( AimRotator, 50 );

			if ( KillZone == HTMG_KZ_ZoneThree || KillZone == HTMG_KZ_Suppress )
			{
				TheWeapon.SetNoDamageThisBullet();	// Suppression shots should not damage anyone.
			}
			else
			{
				//DistToTarget = CalculateDistToTarget();	

				HitActor = Trace( HitLoc, HitNormal, ProjStart + TheWeapon.FireMode[0].MaxRange() * Vector(AimRotator), ProjStart, true );
				if ( HitActor != None && HitActor.IsA( 'Infantry' ) )
				{		
					if ( HitActor == Target )
					{
						LogSelective( "Shot would normally hit the target." );
						bShotWouldCollide = true;
					}
					else
					{
						LogSelective( "Shot wouldn't hit target, but it would hit "$HitActor.Name$" instead." );
						bMissOnPurpose = true;		// The shot would hit somebody else; miss him on purpose.
					}
				}

				// Does our target repel bullets magically?
				if ( Target.RepelsBullets( RepelBulletsCutoffDist ) )
				{
					if ( RepelBulletsCutoffDist < 0.00001f || DistToTarget > RepelBulletsCutoffDist )
					{
						LogSelective( "Target magically repels bullets!" );
						TheWeapon.SetNoDamageThisBullet();
						bMissOnPurpose = true;
					}
				}

				// Should our target get the "deadlock" bonus?
				if ( !bMissOnPurpose && DoDeadlock( DistToTarget ) )
				{
					LogSelective( "Giving target deadlock bonus." );
					TheWeapon.SetNoDamageThisBullet();
					bMissOnPurpose = bShotWouldCollide;
				}

				// Determine whether or not to the "warning shot" screen effect.  The shot must otherwise have hit the target.
				bDoWarningShot = bShotWouldCollide && DoWarningShot( DistToTarget );

				if ( bDoWarningShot )
				{
					bMissOnPurpose = true;
					LogSelective( "Doing warning shot." );
				}

				// If we must miss the target on purpose, calculate a trajectory that will not hit him.
				if ( bMissOnPurpose )
				{
					LogSelective( "Doing purposeful miss." );
					AimRotator = DoPurposefulMiss( ProjStart, Target.Location, Target, bSkipDoTrace );
				}
			}

		}

		MyMind.NotifyPawnIsShooting();
		Target.IShotAtYou( Pawn, false );
		return AimRotator;
	}

	//---------------------------------------------------------
	//	SetFrenzied (ManningTurret)
	//---------------------------------------------------------
	function SetFrenzied( bool bFrenzied )
	{
		log("NAJ**** ERROR: SetFrenzied() called in the ManningTurret state.", 'naj');
	}

	//---------------------------------------------------------
	//	NotifyRally (ManningTurret)
	//---------------------------------------------------------
	function NotifyRally()
	{
		StopWaiting();
	}

	//---------------------------------------------------------
	//	DetermineBurstLength (ManningTurret)
	//---------------------------------------------------------
	function float DetermineBurstLength()
	{
		local float Min, Max;

		if ( Pawn.Turret.bIgnoreSuppression )
		{
			Pawn.Turret.GetBestBurstLength( SL_UNSUPPRESSED, Min, Max );
		}
		else
		{
			Pawn.Turret.GetBestBurstLength( MyMind.GetSuppressionLevel(), Min, Max );
		}

		return RandRange( Min, Max );
	}

	//---------------------------------------------------------
	//	SetRandomFacingVector (ManningTurret)
	//---------------------------------------------------------
	function SetRandomFacingVector()
	{
		local Rotator ForwardRot;
		
		// Only do this once in a while.
		if ( Rand( 100 ) > 50 )
			return;

		ForwardRot = Rotator( Pawn.Turret.GetBaseVector() );
		
		if ( Rand( 2 ) == 0 )
		{
			ForwardRot.Yaw += Rand( 6000 );
		}
		else
		{
			ForwardRot.Yaw -= Rand( 6000 );
		}

		if ( Rand( 2 ) == 0 )
		{
			ForwardRot.Pitch += Rand( 500 );
		}
		else
		{
			ForwardRot.Pitch -= Rand( 500 );
		}

		FacingVector = Pawn.Location + 1000.0 * Vector( ForwardRot );
	}


//-----------------------------------------
Begin:		// state ManningTurret
//-----------------------------------------
	bGunFiring = false; //DLEVY

	if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
	{
		MyMind.AITracker.StartNewFiringCycle( true );
	}

	// Verify that a target exists.
	if ( Target == None || Target.IsDead() )
	{
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			MyMind.AITracker.AddFiringFactor( Firing_TargetDead );
		}
		Sleep( 1.0 );
		Goto( 'Begin' );
	}

	if ( !Pawn.Turret.IsEnabled() )
	{
		Sleep( 1.0 );
		Goto( 'Begin' );
	}

	//T = 0.0;	// Uncomment this line to make each burst to start a new sweep.

	//UpdateTargetKnownLocation();
	//KillZone = CalcKillZone();

	if (KillZone != HTMG_KZ_ZoneOne )
	{
		CalculateSweepPath( KillZone );
	}
	
	switch ( KillZone )
	{
	case HTMG_KZ_None:
		Goto( 'NoZone' );
		break;
	case HTMG_KZ_ZoneOne:
		Goto( 'Zone1' );
		break;
	case HTMG_KZ_ZoneTwo:
		Goto( 'Zone2' );
		break;
	case HTMG_KZ_ZoneThree:
		Goto( 'Zone3' );
		break;
	case HTMG_KZ_Suppress:
		Goto( 'SuppressingFire' );
		break;
	}	

//-----------------------------------------
NoZone:	// Too far away to hit!
//-----------------------------------------
	StateInfoLabel = 'NoZone';

	TargetFailureCode = FAIL_NoVantage;
	NotifyTargetFailureMind( TargetFailureCode );

	SetRandomFacingVector();

	Pawn.StopFiringWeapon();
	Sleep( 0.5 );
	Goto( 'Begin' );

//-----------------------------------------
SuppressingFire:
//-----------------------------------------
	StateInfoLabel = 'SuppressingFire';

	bIsSweeping = false;

	FacingVector = SuppressLoc;

	BurstLength = DetermineBurstLength();

	Pawn.StartFiringWeapon();
	Sleep( BurstLength );
	Pawn.StopFiringWeapon();

	PauseTime = GetPauseTime();
	Sleep( PauseTime );


	Goto('Begin');

//-----------------------------------------
Zone1:	// Draw a direct bead on the target
//-----------------------------------------
	StateInfoLabel = 'Zone1';
	TheWeapon.SetInstaKill( true );
	
	bIsSweeping = false;
	bIsTargetingEnemy = true;

	BurstLength = DetermineBurstLength();

	if ( TargetNotViableFromLocation( TheWeapon.GetMuzzleLocationWorld(), -1, TargetFailureCode, BlockingFriendly ) )
	{
		NotifyTargetFailureMind( TargetFailureCode, BlockingFriendly );
		Pawn.StopFiringWeapon();
		Sleep( 0.5 );
		Goto( 'Begin' );
	}
	
	Pawn.StartFiringWeapon();
	bGunFiring = true;   //DLEVY flag so dont allow target changes in Zone1 while gun firing

	Sleep( BurstLength );
	Pawn.StopFiringWeapon();

	//PauseTime = GetPauseTime();
	//Sleep( PauseTime );
	Sleep( 0.1 );

	TheWeapon.SetInstaKill( false );

	bGunFiring = false;   //DLEVY allow target changes again
	Goto('Begin');

//-----------------------------------------
Zone2:	// Sweep the ground in front of target,
		// eventually hitting him.
//-----------------------------------------
//-----------------------------------------
Zone3:	// Sweep the ground in front of target,
		// but don't hit him.
//-----------------------------------------
	StateInfoLabel = 'Zone2_or_3';

	bIsTargetingEnemy = false;
	bIsSweeping = true;

	BurstLength = DetermineBurstLength();

	if ( TargetNotViableFromLocation( TheWeapon.GetMuzzleLocationWorld(), -1, TargetFailureCode, BlockingFriendly ) )
	{
		NotifyTargetFailureMind( TargetFailureCode, BlockingFriendly );
		Pawn.StopFiringWeapon();
		Sleep( 0.5 );
		Goto( 'Begin' );
	}

	Pawn.StartFiringWeapon();
	Sleep( BurstLength );
	Pawn.StopFiringWeapon();

	bIsSweeping = false;

	PauseTime = GetPauseTime();
	Sleep( PauseTime );
	Goto('Begin');

ChangingTarget:					//DLEVY new state for handling  changing targets while firing
	StateInfoLabel = 'ChangingTarget';
	Pawn.StopFiringWeapon();
	Sleep(0.1);
	bGunFiring = false;
	
	if ( DesiredNewTarget != None )
		SetTarget(DesiredNewTarget);

	Goto('Begin');
}

simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	Super.DisplayDebug( Canvas, YL, YPos );
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	MyLogSelectName="FCHTMG42"

	SWEEPSTART_OFFSET=0.5
	OVERSHOOT_OFFSET=0.4
	SWEEP_ERROR_ZONE3=100.0
	SWEEP_END_OFFSET=10.0
	SWEEP_START_OFFSET=1000.0
}