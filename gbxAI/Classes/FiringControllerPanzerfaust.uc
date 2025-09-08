class FiringControllerPanzerfaust extends FiringControllerInfantry;

var float	NextCanFireTime;
var float	FiringInterval;
var bool	bIgnoreSuppression;

//---------------------------------------------------------
// StartUsingPanzerfaust
//---------------------------------------------------------
function StartUsingPanzerfaust()
{
	// TBD: Any panzerfaust-specific logic here?
}

//---------------------------------------------------------
//	TargetNotViable
//---------------------------------------------------------
function bool TargetNotViable( int Posture, out ETargetFailure FailCode, optional out gbxPawn BlockingFriendly )
{
	local bool bResult;

	bResult = Super.TargetNotViable( Posture, FailCode, BlockingFriendly );

	if ( !bResult )
	{
		if ( SeeLoc != Vect( 0,0,0 ) )
		{
			if( TargetOutOfRange() )
			{
				return true;
			}
			else
			{
				return false;		// Direct shot available; ok to use Panzerfaust
			}
		}
		else
		{
			if ( Target.IsA( 'gbxSVehicle' ) )
				return true;	// No direct shot, and target is a tank; save your shot.					
			else
				return false;	// No direct shot available, but ok to do suppression shots on humans.
		}	
	}
	else
		return true;
}

//-----------------------------------------------------
// TargetOutOfRange
//-----------------------------------------------------
function bool TargetOutOfRange()
{
	return VSize( Target.Location - Pawn.Location ) > MyMind.MaxTargetRange;
}

//-----------------------------------------------------
//	CanFireWeapon
//-----------------------------------------------------
function bool CanFireWeapon()
{
	local bool bResult;
	bResult = Super.CanFireWeapon();
	
	bResult = bResult && ( NextCanFireTime <= 0.00001f || Level.TimeSeconds > NextCanFireTime );

	LogSelective( "CanFireWeapon: "$bResult$" ; Level.TimeSeconds=="$Level.TimeSeconds$" ; NextCanFireTime=="$NextCanFireTime );
	return bResult;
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

	// Panzerfaust is a projectile weapon, so the do-trace call is irrelevant.
	bSkipDoTrace = 1;

	if ( Target.IsA( 'gbxSVehicle' ) )
	{
		// Target is a tank/vehicle.
		LogSelective( "Target is a tank or vehicle." );
		if ( !gbxSVehicle( Target ).HasBeenFiredAtByAT( Pawn, TheWeapon ) )
		{
			LogSelective( "First panzerfaust shot at target; doing purposeful miss." );
			AimRotator = PanzerfaustPurposefulMiss( ProjStart, Target.Location, Target );
			
			gbxSVehicle( Target ).SetFiredAtByAT( Pawn, TheWeapon );
			Target.IShotAtYou( Pawn, false );
			return AimRotator;
		}
		else
		{
			// Direct shot at a tank.
			LogSelective( "Lobbing direct shot." );
			Target.IShotAtYou( Pawn, false );
			return AimRotator;
		}		
	}
	else
	{
		AimRotator = PanzerfaustPurposefulMiss( ProjStart, Target.Location, Target );

		// If we're alone in our unit, do one purposeful miss and then prefer to switch to the next best weapon.
		if( Pawn.MyUnit == None || ( Pawn.MyUnit != None && Pawn.MyUnit.GetNumLivingMembers() == 1 ) )
		{
			if( MindPanzerfaust(MyMind) != None )
			{
				MindPanzerfaust(MyMind).SwitchToRifleDist = Pawn.SightRadius;
				MindPanzerfaust(MyMind).SwitchToRifleDistVehiclePriority = Pawn.SightRadius;
			}
		}

		Target.IShotAtYou( Pawn, false );
		return AimRotator;
	}	
}

//---------------------------------------------------------
//	PanzerfaustPurposefulMiss
//---------------------------------------------------------
function Rotator PanzerfaustPurposefulMiss( Vector ProjStart, Vector TargetLoc, gbxPawn MissTarget, optional out int bSkipDoTrace )
{
	local Vector VectToTarget;

	LogSelective( "PanzerfaustPurposefulMiss()." );

	// Shoot way over the target's head.
	VectToTarget = ( TargetLoc + Vect(0,0,200.0) ) - WGPawn.Location;

	return Rotator( VectToTarget );
}

//=========================================================
//	State ConsiderFiringOptions
//=========================================================
state ConsiderFiringOptions
{
	function BeginState()
	{
		LogSelective( "BeginState [FCPanzerFaust]." );
		Super.BeginState();		
	}	

	//-----------------------------------------------------
	//	TargetNotViableFromLocation (ConsiderFiringOptions)
	//-----------------------------------------------------
	function bool TargetNotViableFromLocation( Vector FromLocation, int Posture, out ETargetFailure FailCode, optional out gbxPawn BlockingFriendly )
	{
		local bool bResult;

		bResult = Super.TargetNotViableFromLocation( FromLocation, Posture, FailCode, BlockingFriendly );
		if ( !bResult )
		{
			if ( SeeLoc != Vect( 0,0,0 ) )
			{
				if( TargetOutOfRange() )
					return true;
				else
					return false;		// Direct shot available; ok to use Panzerfaust
			}
			else
			{
				if ( Target.IsA( 'gbxSVehicle' ) )
					return true;	// No direct shot, and target is a tank; save your shot.					
				else
					return false;	// No direct shot available, but ok to do suppression shots on humans.
					
			}			
		}
		else
			return true;
	}
}

function SetNextFireTime()
{
	NextCanFireTime = Level.TimeSeconds + FiringInterval;
}

// Must override global so that state Exposed gets this logic.
function FireBurstWithTimer() 
{
	SetNextFireTime();
	Super.FireBurstWithTimer();
}

state Peeking
{
	function bool ShouldFireThisRound()
	{
		if ( bPermittedToOpBurst || bGoingToAssault || HasTargetOrder() )		
			return true;

		return ( bIgnoreSuppression || MyMind.IsTerrified() || MyMind.GetSuppressionLevel() == SL_UNSUPPRESSED );		 
	}
}

state HunkeredDown
{
	function bool ShouldFireThisRound()
	{
		if ( Threat == None )
			return false;		
		else if ( bPermittedToOpBurst || bGoingToAssault || HasTargetOrder() || IsAtLowCover() )
			return true;

		return ( bIgnoreSuppression || MyMind.IsTerrified() || MyMind.GetSuppressionLevel() == SL_UNSUPPRESSED );	
	}
}

// Must apparently override FireBurstWithTimer for *every* substate of FireUponTarget.
// I don't know why I can't simply override FireUponTarget's version; Unreal ignores my override in such a case...
//
state FireOverWall
{
	function FireBurstWithTimer() 
	{
		SetNextFireTime();
		Super.FireBurstWithTimer();
	}

	function bool ShouldStayUp()
	{
		return false;
	}	
}

state FireOverCorner
{
	function FireBurstWithTimer() 
	{
		SetNextFireTime();
		Super.FireBurstWithTimer();
	}

	function bool ShouldStayUp()
	{
		return false;
	}
}

state FireAroundCorner
{
	function FireBurstWithTimer() 
	{
		SetNextFireTime();
		Super.FireBurstWithTimer();
	}

	function bool ShouldStayUp()
	{
		return false;
	}
}

defaultproperties
{
	MyLogSelectName="FCPANZERFAUST"
	GrenadeFCClass=None
	FiringInterval=10.0
	bHidden=true
	bIgnoreSuppression=true
}