class FiringControllerHalftrack extends FiringControllerInfantry;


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

function StartFiringFromCover( Pawn NewTarget )
{
	GotoState( 'FiringFromCover' );
}


state Exposed
{
}

state FFCBase
{
	function bool IsAtLowCover()
	{
		LogSelective( "IsAtLowCover(): returning true" );
		return true;
	}
}

state FiringFromCover
{
	function bool DoMountAction()
	{
		MyMind.RequestPawnToCrouch();
		bMountSuccessful = true;
		return true;
	}
}

state HunkeredDown
{
	function BeginState()
	{
		Super.BeginState();
		MyMind.RequestPawnToCrouch();
	}

	function bool IsAtLowCover()
	{
		LogSelective( "IsAtLowCover(): returning true" );
		return true;
	}

	function bool IsNearCoverPoint() 
	{
		LogSelective( "IsNearCoverPoint(): returning true" );
		return true; 
	}

	function bool ShouldPeekThisRound()
	{
		LogSelective( "ShouldPeekThisRound(): returning true" );
		return false;
	}

	function bool TargetingFailed()
	{
		if( TargetNotViable( GetCurrentPosture(), TargetFailureCode, BlockingFriendly ) )
		{
			// Was the shot blocked from a crouched posture?  If so, try it from the standing posture?
			if ( GetCurrentPosture() == 1 && ( TargetFailureCode == FAIL_MuzzleBlocked || TargetFailureCode == FAIL_NoVantage ) )
			{
				if ( TargetNotViable( 2, TargetFailureCode, BlockingFriendly ) )
				{
					// Blocked even from a standing posture.
					return true;
				}
				else
				{
					// We DO have a shot if we stand up.  Do it.
					MyMind.RequestPawnToStand();
					return false;
				}
			}
			else
			{
				// Either we're standing or targeting failed for some reason other than the shot was blocked.
				return true;
			}
		}
	}


Begin:
	StateInfoLabel='Begin_Exposed';

	if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
	{
		MyMind.AITracker.StartNewFiringCycle( true );
	}
	
	if ( TheWeapon == None )
	{
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	// Do we need to reload?
	if ( TheWeapon.NeedsToReload() )
	{		
		// Crouch down first if not moving.
		if ( !MyMind.IsNavigating() && !WGPawn.bIsCrouched )
		{
			MyMind.RequestPawnToCrouch();
			while( WGPawn.IsTransitioning() )
				Sleep( 0.1 );		
		}

		TheWeapon.EnableReload();

		while( TheWeapon.IsReloading() )
			Sleep( 0.1 );
	}

	if ( !CanFireWeapon() )
	{
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	StateInfoLabel='Exposed_2';

    // Verify that a target exists.
	if ( Target == None || Target.IsDead() )
	{
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			MyMind.AITracker.AddFiringFactor( Firing_TargetDead );
		}
						
		Goto( 'BackToBegin' );
	}

	// Update our knowledge about the target's location.
	UpdateTargetKnownLocation();

	WGPawn.SetWeaponAimedState( WAS_Sighted );
		
	LogSelective( "Checking for opburst..." );
	if ( CheckForOpBurst() && !MyMind.HasFreeOpBurst() )	// Don't send a message if the Unit already knows about it.
	{
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			MyMind.AITracker.AddFiringFactor( Firing_OpBurst );
		}
		// TBD: Notify teammates that I'm firing an op-burst.
		SendOpBurstMessage();
	}

	LogSelective( "Determing target viability of "$Target.Name$"..." );
	if ( TargetingFailed() )
	{
		LogSelective( "Targeting failed for "$Target.Name$"." );
		NotifyTargetFailureMind( TargetFailureCode, BlockingFriendly );

		if ( WGPawn.IsWeaponFiring() )
			WGPawn.StopFiringWeapon();
		StateInfoLabel='Target_Not_Viable';
		
		Goto( 'BackToBegin' );
	}

	bLockFacingPolicy = true;	// Don't allow the Mind to change the facing policy while FC is trying to shoot.
	MyMind.RequestFacingPolicy( FACE_Enemy );

	MyMind.SetAimingAtTarget( Target );
	
	StateInfoLabel='Trying_To_Aim';
	LogSelective( "Trying to aim..." );

	StateInfoLabel='Trying_To_Aim_2';

	// Determine the burst length based on the current suppression level of this pawn's unit.
	BurstCount = DetermineBurstCount();

	if ( true/*bIsFrenzied*/ || WGPawn.IsAimingAtTarget() )
	{
		StateInfoLabel='WaitingForBurst';
		LogSelective( "Targeting succeeded, firing at "$Target.Name$"..." );

		if ( BurstCount > 0 )
		{
			MyMind.NotifyPreparingToFire( true, Target );

			TheWeapon.DisableReload();	// Disable reload because when the clip runs out, we want the pawn to crouch first before reloading.
			FireBurstWithTimer();
			while ( IsWeaponFiring() )
				Sleep( 0.1 );

			WGPawn.StopFiringWeapon();

			MyMind.NotifyPreparingToFire( false );
		}

		StateInfoLabel='BurstFinished';
	}
	else
	{
		//log("NAJ**** Pawn is not aiming at target.", 'naj');
		if ( MyMind.bUseAIDebugging && MyMind.AITracker != None )
		{
			MyMind.AITracker.AddFiringFactor( Firing_CantAim );
		}
	}	

//-----------------------------------------
BackToBegin:
//-----------------------------------------
	PauseTime = GetPauseTime();
	SetOneOffTimer( PauseTime );
	while( bWaitForTimer && !bSuspendForWallClimb )
		Sleep(0.2);

	Sleep( 0.1 );

	Goto( 'Begin' );
}

state ConsiderFiringOptions
{
	function bool HasShotAroundCorner()
	{
		return false;
	}
}

state FireOverWall
{
	function PositionSelf()
	{
		MyMind.RequestPawnToCrouch();
		MyMind.RequestFacingPolicy( FACE_Enemy );
	}

	function bool CanThrowGrenade( float DistToTarget )
	{
		return false;
	}

	function bool CanShootAtTarget() 
	{
		return true;
	}
}

state GoBackToCover
{
	function bool ReturnToCover() 
	{
		return true;
	}

	function bool ReturningToCover() 
	{
		return false;
	}
}


//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
//	bLogSelect=true
	FFConeThresh=0.974  // 13 degrees
	FFSuperCloseRadius=100.0
	FFSuperCloseConeThresh=0.866  // 30 degrees
	FFBufferDist=250.0

}