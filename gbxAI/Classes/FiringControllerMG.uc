//=============================================================================
// Infantry firing controller that specifically handles behavior when manning 
// machine guns such as the MG42 and the M1919.
//
// Author: Neil Johnson, Gearbox Software.
//=============================================================================
class FiringControllerMG extends FiringControllerInfantry
	native;

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------

var enum EKillZone
{
	KZ_None,
	KZ_ZoneOne,
	KZ_ZoneTwo,
	KZ_ZoneThree,
	KZ_Suppress,
}
KillZone;					// When on turret weapons, the current kill zone.

var Vector					SweepPath;					// Vector from turret weapon to target.
var Vector					SweepStart;					// Turret sweep starting point.
var float					T;							// Parametric t-value used in sweeping the weapon.
var float					SWEEP_END_OFFSET;
var float					SWEEP_START_OFFSET;
var const float				TIMER_DURATION;				// Used with SetTimer().
var const float				SWEEPSTART_OFFSET;			// Offset from the path-start from which to start a sweep.
var const float				OVERSHOOT_OFFSET;			// Offset past the target to go when sweeping.
var const float				SWEEP_ERROR_ZONE3;			// Error-offset when the target is in kill-zone 3.
var int						ShotCount;
var float					OutOfFiringConeNextFireTime;
var	float					OutOfFiringConeVisibleFiringDuration;
var	float					OutOfFiringConeHiddenFiringDuration;

var bool bGunFiring;      //DLEVY
var Pawn DesiredNewTarget; //DLEVY

native function StopWaiting();

//---------------------------------------------------------
//	StartManningTurret
//---------------------------------------------------------
function StartManningTurret()
{
	LogSelective( "StartManningTurret." );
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

//---------------------------------------------------------
//	CalcKillZone
//---------------------------------------------------------
function EKillZone CalcKillZone( float DistToTarget )
{
	//local float DistToTarget;
	local bool bCSSResult;

	// First things first.  Is the target even in our visibility cone?
        // PSV: 6/20/2005 Prevent accessed None spammage
	if ( Target == None || !Pawn.Turret.PointIsInMyConeOfFire( Target.Location ) )
	{
		return KZ_None;
	}

	// Don't calculate a sweep path if the target is under cover.
	// Check for suppression.
	bCSSResult = MyMind.CanSeeOrSuppressFromPoint( Target, TheWeapon.GetMuzzleLocationWorld(), SeeLoc, IsHeadShot, SuppressLoc, FailLoc ); 

	if ( SuppressLoc != Vect(0,0,0 ) && DistToTarget < Pawn.Turret.Zone3OuterRadius)  //NAC: added distance check so that gun doesn't fire suppression at rediculous distances.
	{
		return KZ_Suppress;
	}
	
	if ( DistToTarget < 0 )
	{
		// Error: target wasn't found in the Mind's TargetQueue, but we need to keep moving here.  Calculate the distance directly.
		DistToTarget = VSizeIgnoreZ( Target.Location - Pawn.Location );
	}

	if ( DistToTarget < Pawn.Turret.Zone1OuterRadius )
	{
		LogSelective( "Zone 1..." );
		return KZ_ZoneOne;
	}
	else if ( DistToTarget < Pawn.Turret.Zone2OuterRadius )
	{
		LogSelective( "Zone 2..." );
		return KZ_ZoneTwo;
	}
	else if ( DistToTarget < Pawn.Turret.Zone3OuterRadius )
	{
		LogSelective( "Zone 3..." );
		return KZ_ZoneThree;
	}
	else
	{
		LogSelective( "Zone NoZone..." );
		return KZ_None;
	}
}

//=========================================================
//	State ManningTurret
//=========================================================
state ManningTurret
{			
	//---------------------------------------------------------
	//	Think
	//---------------------------------------------------------
	function Think()
	{
		// GBX:naj - Now calculating the killzone every think-cycle instead at the beginning of every burst.
		// This makes MG gunners more responsive to enemies crossing from one killzone into another.
		// If the target has crossed into a new kill zone, reset the state code.
		local EKillZone NewKillZone;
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
			log("DLEVY************ SetTarget()Requested While Weapon is Firing. Stopping Firing ***************",'dlevy');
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
	function CalculateSweepPath( EKillZone KillZone )
	{
		local Vector  EndPos, X,Y,Z; //SkyPoint, SkyPointTemp, FireDir, HitNorm,
		local int RandomDir;

		//log( self$ " FiringControllerMG::CalculateSweepPath()", 'MP' );

		//SkyPoint = TargetLastKnownLoc + Vect(0,0,1000.0);	// Wayyy up in the sky above the target.

		//FireDir = TargetLastKnownLoc - Pawn.Turret.Location;
		//FireDir.Z = 0;
		//FireDir = Normal( FireDir );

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
			//SkyPointTemp = SkyPoint + SWEEP_END_OFFSET * FireDir;
			//Trace( EndPos, HitNorm, SkyPointTemp + Vect(0,0,-2000), SkyPointTemp );

			//SkyPointTemp = SkyPoint - SWEEP_START_OFFSET * FireDir;
			//Trace( SweepStart, HitNorm, SkyPointTemp + Vect(0,0,-2000), SkyPointTemp );


			EndPos = TargetLastKnownLoc;// + Target.EyePosition()  *  Vect(1,1,0.0005);
			EndPos.Z *= 0.25;
			SweepStart = Pawn.Turret.Location;
		}

		if ( KillZone == KZ_Suppress )
		{
			EndPos = SuppressLoc;
		}
		

		SweepPath = EndPos - SweepStart;

		// If in the third (outermost) killzone,
		// adjust the root path by an over-correction offset.
		if ( KillZone == KZ_ZoneThree )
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
	//	Timer (ManningTurret)
	//---------------------------------------------------------
	function Timer()
	{
		MyMind.FacingVector = SweepStart + T * SweepPath;

		// Update the t-value.
		T += TIMER_DURATION;

		if ( T > 1.0)
		{
			T = 0.0;
			SetTimer(0.0, false);
		}
	}

	//---------------------------------------------------------
	//	ApproveShot
	//---------------------------------------------------------
	function bool ApproveShot( Rotator AimRotator )
	{
		local bool bResult;
		local int ndx;
		local bool bVisible;
		local float blindFiringDuration, timeRemaining;
		//log( self$" FiringControllerMG::ApproveShot() TargetLastKnownLoc="$TargetLastKnownLoc$ " AimRotator="$AimRotator, 'MP' );

		bResult = false;

		// Sanity check.
		if ( TheWeapon == None || WGPawn == None || Target == None )
		{
			return false;
		}	

		// Are we done firing out of our fire cone?
			//log( self$" FiringControllerMG::ApproveShot() Level.TimeSeconds="$Level.TimeSeconds$" < OutOfFiringConeNextFireTime="$OutOfFiringConeNextFireTime$" so returning!", 'MP' );

			// Don't approve the shot unless the shooter is pointing at least marginally close to the target.
			if ( !bIsFrenzied && !bGoingToAssault )
			{
				//log( self$" FiringControllerMG::ApproveShot() !bIsFrenzied && !bGoingToAssault", 'MP' );
				if ( !IsTargetInMyFireCone(TargetLastKnownLoc) )
				{
					//log( self$" FiringControllerInfantry::ApproveShot() ApproveShotCutoffDot failed for target's last know location!", 'MP' );
					LogSelective( "ApproveShot: dot-product check failed." );
					return false;
				}
				else
				{
					// Now make sure that we didn't pass because we haven't been updating TargetLastKnownLoc
					if ( !IsTargetInMyFireCone(Target.Location) )
					{
						//log( self$" FiringControllerInfantry::ApproveShot() ApproveShotCutoffDot failed for target's real location!", 'MP' );
						LogSelective( "ApproveShot: dot-product check failed." );
						
						ndx = MyMind.FindTargetInQueue( Target );
						bVisible = (MyMind.TargetQueue[ ndx ].TargetExposureToMe >= 0.5 && MyMind.TargetQueue[ ndx ].TargetOutOfViewRating <= 0.5);

						if ( bVisible )
							blindFiringDuration = OutOfFiringConeVisibleFiringDuration;
						else
							blindFiringDuration = OutOfFiringConeHiddenFiringDuration;
	
						//log( self$" FiringControllerInfantry::ApproveShot() bVisible="$bVisible$" blindFiringDuration="$blindFiringDuration, 'MP' );

						// Is it ok to keep firing at the target's last known location?
						if ( (OutOfFiringConeNextFireTime + blindFiringDuration) <= Level.TimeSeconds )
						{
							//log( self$" FiringControllerInfantry::ApproveShot() We've fired enough at the target's last known location, giving up now.", 'MP' );
							return false;
						}
						else
						{
							// It's ok to fire at the target's last known location for now
							timeRemaining = (OutOfFiringConeNextFireTime + blindFiringDuration) - Level.TimeSeconds;
							//log( self$" FiringControllerInfantry::ApproveShot() Failed cone of fire check, but keep firing at the target's last known location.  timeRemaining="$timeRemaining, 'MP' );
						}
					}
					else
					{
						OutOfFiringConeNextFireTime = Level.TimeSeconds;
					}
				}
			}

			// If friendly was in the way, tell the system somehow
			// so it can say "Watch out!" and lift fire.
			if ( FriendlyInTheWay( BlockingFriendly ) )
			{
				ReactToAllyBlocking( BlockingFriendly );
				bResult = false;		
			}
			else if ( !MuzzleHasClearShot() )
			{
				TargetFailureCode = FAIL_MuzzleBlocked;
				NotifyTargetFailureMind( TargetFailureCode );
				bResult = false;		
			}
			else
			{
				//log( self$" FiringControllerMG::ApproveShot() Else case!", 'MP' );
				
				// Do CSS() here as opposed to in AdjustAimNew() so that it doesn't get called too often for
				// automatic weapons like the Thompson and MP40.
				ndx = MyMind.FindTargetInQueue( Target );
				bVisible = (MyMind.TargetQueue[ ndx ].TargetExposureToMe >= 0.5 && MyMind.TargetQueue[ ndx ].TargetOutOfViewRating <= 0.5);

				if ( bVisible )
					blindFiringDuration = OutOfFiringConeVisibleFiringDuration;
				else
					blindFiringDuration = OutOfFiringConeHiddenFiringDuration;

				if ( (OutOfFiringConeNextFireTime + blindFiringDuration) > Level.TimeSeconds )
				{
					//log( self$" FiringControllerMG::ApproveShot() (OutOfFiringConeNextFireTime + blindFiringDuration) > Level.TimeSeconds, calling CanSeeOrSuppress()", 'MP' );
					bResult = MyMind.CanSeeOrSuppressFromPoint( Target, TheWeapon.GetMuzzleLocationWorld(), SeeLoc, IsHeadShot, SuppressLoc, FailLoc ); 
				}

				//log( self$" FiringControllerMG::ApproveShot() 2: bResult="$bResult, 'MP' );
				
				if ( !bResult && MyMind.bUseAIDebugging && MyMind.AITracker != None )
				{			
					MyMind.AITracker.AddFiringFactor( Firing_CantSeeOrSuppress );
				}
			}

			if ( bResult )
			{
				LastSuccessfulShotTime = Level.TimeSeconds;
			}
			else
			{
				bBurstInterrupted = true;
			}

		return bResult;
	}

	function bool IsTargetInMyFireCone(Vector TargetLoc)
	{
		local bool bResult;
		local Vector Vect1, Vect2;

		bResult = false;
		
		if ( Target != None )
		{
			Vect1 = Vector( WGPawn.TorsoViewRotation() );
			Vect1.Z = 0;
			Vect2 = TargetLoc - WGPawn.Location;
			Vect2.Z = 0;

			if ( Normal( Vect1 ) dot Normal( Vect2 ) >= ApproveShotCutoffDot )
				bResult = true;
		}

		//Log( self$" FiringControllerMG::InMyFireConeUsingRealLocation() bResult="$bResult, 'MP' );

		return bResult;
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

		//Log( self$" FiringControllerMG::AdjustAimNew() KillZone="$KillZone, 'MP' );

		MuzzleLoc = TheWeapon.GetMuzzleLocationWorld();

		if ( KillZone == KZ_ZoneOne )
		{
			//Log( self$" FiringControllerMG::AdjustAimNew() KZ_ZoneOne", 'MP' );
			
			// PSV: 6/20/2005	Fixing bug where player runs past MG, which prevents any updates to TargetLastKnownLoc.
			//			If the player is not exposed to the shooter, shoot at TargetLastKnownLoc, otherwise, shoot at his real location.
			if ( IsTargetInMyFireCone(Target.Location) )
			{
				//Log( self$" FiringControllerMG::AdjustAimNew() Target is in my cone of fire so using real location!", 'MP' );
				// Shoot right at the target's head half of the time.
				if ( ShotCount++ % 2 == 0 )
					AimRotator = Rotator( ( Target.Location + Target.EyePosition() ) - MuzzleLoc );
				else
					AimRotator = Rotator( Target.Location - MuzzleLoc );
			}
			else
			{
				//Log( self$" FiringControllerMG::AdjustAimNew() Target is NOT in my cone of fire so using last known location!", 'MP' );
				// Shoot right at the target's head half of the time.
				if ( ShotCount++ % 2 == 0 )
					AimRotator = Rotator( ( TargetLastKnownLoc + Target.EyePosition() ) - MuzzleLoc );
				else
					AimRotator = Rotator( TargetLastKnownLoc - MuzzleLoc );
			}
		}
		else
		{
			//Log( self$" FiringControllerMG::AdjustAimNew() NOT KZ_ZoneOne", 'MP' );
			
			MyMind.ApplyAccuracy( AimRotator, 50 );

			if ( KillZone == KZ_ZoneThree || KillZone == KZ_Suppress )
			{
				//Log( self$" FiringControllerMG::AdjustAimNew() KZ_ZoneThree or KZ_Suppress", 'MP' );

				TheWeapon.SetNoDamageThisBullet();	// Suppression shots should not damage anyone.
			}
			else
			{
				//Log( self$" FiringControllerMG::AdjustAimNew() Else case!", 'MP' );
				//DistToTarget = CalculateDistToTarget();	

				HitActor = Trace( HitLoc, HitNormal, ProjStart + TheWeapon.FireMode[0].MaxRange() * Vector(AimRotator), ProjStart, true );

				//Log( " FiringControllerMG::AdjustAimNew() HitActor="$HitActor, 'MP' );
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

		//log( self$ " FiringControllerMG::DeteremineBurstLength() Pawn.Turret.bIgnoreSuppression="$Pawn.Turret.bIgnoreSuppression, 'MP' );

		if ( Pawn.Turret.bIgnoreSuppression )
		{
			Pawn.Turret.GetBestBurstLength( SL_UNSUPPRESSED, Min, Max );
		}
		else
		{
			Pawn.Turret.GetBestBurstLength( MyMind.GetSuppressionLevel(), Min, Max );
		}

		//log( self$ " FiringControllerMG::DeteremineBurstLength() Min="$Min$" Max="$Max, 'MP' );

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

		MyMind.FacingVector = Pawn.Location + 1000.0 * Vector( ForwardRot );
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

	if (KillZone != KZ_ZoneOne )
	{
		CalculateSweepPath( KillZone );
	}
	
	switch ( KillZone )
	{
	case KZ_None:
		Goto( 'NoZone' );
		break;
	case KZ_ZoneOne:
		Goto( 'Zone1' );
		break;
	case KZ_ZoneTwo:
		Goto( 'Zone2' );
		break;
	case KZ_ZoneThree:
		Goto( 'Zone3' );
		break;
	case KZ_Suppress:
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

	SetTimer(0.0, false);

	MyMind.FacingVector = SuppressLoc;

	BurstLength = DetermineBurstLength();

	//log( self$ " FiringControllerMG::ManningTurret::SuppressingFire goto, about to call pawn.startfiringweapon() BurstLength="$BurstLength, 'MP' );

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
	
	SetTimer(0.0, false);

	MyMind.SetFacingPolicy( FACE_Enemy );

	BurstLength = DetermineBurstLength();

	if ( TargetNotViableFromLocation( TheWeapon.GetMuzzleLocationWorld(), -1, TargetFailureCode, BlockingFriendly )
		|| !ApproveShot(Pawn.TorsoViewRotation() ) )
	{
		NotifyTargetFailureMind( TargetFailureCode, BlockingFriendly );
		Pawn.StopFiringWeapon();
		Sleep( 0.5 );
		Goto( 'Begin' );
	}
	
	//log( self$ " FiringControllerMG::ManningTurret::Zone1 goto, about to call pawn.startfiringweapon()", 'MP' );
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

	MyMind.SetFacingPolicy( FACE_Vector );

	SetTimer(TIMER_DURATION, true);

	BurstLength = DetermineBurstLength();

	if ( TargetNotViableFromLocation( TheWeapon.GetMuzzleLocationWorld(), -1, TargetFailureCode, BlockingFriendly ) 
              || !ApproveShot(Pawn.TorsoViewRotation() ) )
	{
		NotifyTargetFailureMind( TargetFailureCode, BlockingFriendly );
		Pawn.StopFiringWeapon();
		Sleep( 0.5 );
		Goto( 'Begin' );
	}
	//log( self$ " FiringControllerMG::ManningTurret::Zone3 goto, about to call pawn.startfiringweapon() BurstLength="$BurstLength, 'MP' );
	Pawn.StartFiringWeapon();
	Sleep( BurstLength );
	//log( self$ " FiringControllerMG::ManningTurret::Zone3 goto, about to call pawn.stopfiringweapon() BurstLength="$BurstLength, 'MP' );
	Pawn.StopFiringWeapon();

	SetTimer(0.0, false);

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
	MyLogSelectName="FCMG42"

	TIMER_DURATION=0.05
	SWEEPSTART_OFFSET=0.5
	OVERSHOOT_OFFSET=0.4
	SWEEP_ERROR_ZONE3=100.0
	SWEEP_END_OFFSET=10.0
	SWEEP_START_OFFSET=1000.0
        
        OutOfFiringConeHiddenFiringDuration = 20.0f
	OutOfFiringConeVisibleFiringDuration = 5.0f
}