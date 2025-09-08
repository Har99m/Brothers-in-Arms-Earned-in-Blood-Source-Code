//=============================================================================
// AI subcontroller responsible for managing grenade lobbing.  This class is
// owned by the FiringController.
//
// Author: Stephen Palmer, Gearbox Software.
//=============================================================================
class GrenadeFiringController extends Actor;



//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
struct native SGrenadeLobInfo
{
	var gbxPawn	Target;
	var float	TargetPriority; // Priority as reported by the aMind
	var Vector	LobVector;		// Velocity vector to hit target
	var Vector  LobTarget;		// Location where grenade will land, if thrown with LobVector
	var float	LobTime;		// Time it will take to hit the target with the current lob vector
	var float	Effect;			// Measure of the potential effect of throwing a grenade at this target
	var float	Score;			// Aggregate measure to determine if we want to throw a grenade at this target
	var float	LastUpdateTime;	// Last time this target was refreshed
	var float	LastAttackTime; // Last time this target was attacked
	var float	LastLobCalcTime;// Last time the lob vector was calculated for this target

	var Vector	CachedPawnLoc;		// The pawn's location when the last trajectory calculation was made
	var Vector	CachedTargetLoc;	// The target's location when the last trajectory calculation was made
};

////////// API Variables ///////////////////
var float					MaxTargetDeltaZ;		// Target is too high above this value
var float					LobBehindRange;			// Range at which lob error will tend toward overthrowing the target
var float					CeilingAdjust;			// Number of units (positive) to adjust down from ceiling when calculating lob apex
var float					GravityFactor;			// Adjust gravity used in calculating lob vector
var float					LocRecalcDeltaSquared;	// The pawn or the pawn's target must move this far (squared) from their location when the last calculation was done to cause the lob vector to be recalculated
var float					BaseMinScore;			// Minimum score required to be considered a best target (Base)
var float					MinCalcInterval;		// Minimum amount of time that must pass between each Effect/LobVector calculation
var float					LobInfoExpire;			// LobInfo's are considered stale if not refreshed this fast
var float					TimerInterval;			// Interval at which LobInfo array is cleaned
var float					AfterThrowPauseTime;	// Amt of time to pause after actually throwing the grenade.
var float					CookTimeThresh;			// An attack must require this much cookoff time to actually use that state
var int						FacingCheckRotThresh;	// A pawn must be rotated within this number of rot units toward his target for the target to be valid
var bool					bUseLobVectorCache;		// For debugging; turns off caching of lob vector calculations.
var config bool				NoShow;

////////// Lob limits/adjustments (defined by pawn) //////////
var float					MaxTargetRange;		// Maximum distance grenade can be thrown
var range					RangeAccuracyMod;	// Minimum and maximum modifiers applied to accuracy based on target range
var range					LobAccuracyMod;		// Accuracy range, attenuated by suppression level
var float					MaxLobHeight;		// Maximum height allowed to apply to grenade toss
var float					FrustrationFactor;	// Multiple applied to frustration adjustment to target score
var float					MinLobYaw;			// Minimum rotation applied to normal vector from target to pawn where grenade may land
var float					OverthrowFactor;	// Given a perfect throw, offset the destination away from the thrower by this much

////////// Internal variables //////////////
var float					CookTime;			// Time to cook off current grenade
var float					BestTargetMinScore;	// Minimum score required to be considered a best target
var bool					bAttackPending;		// LobInfo array will not be purged while this is true
var bool					bLogSelect;			// DEBUG VAR
var array<SGrenadeLobInfo>	TargetLobInfos;		// Contains necessary data to hit any of our current targets
var gbxPawn					Pawn;				// Pawn that controlls me.
var Name					PawnToWatch;		// DEBUG VAR

var FiringControllerInfantry	MyFiringController;	// Firing controller that owns me


//---------------------------------------------------------
//	LogSelective
//---------------------------------------------------------
// Selective logging function.  Use this in place of Log() wherever possible.
// Using the "logselect" console command at runtime causes only those log messages
// that pertain to an individual pawn to be printed out.
//
function LogSelective( String msg )
{
	if ( bLogSelect )
	{ 
		if ( PawnToWatch == '' || PawnToWatch == Pawn.Name )
			log( "GFC: NAJ**** "$Pawn.Name$" ["$GetStateName()$"]: "$msg, 'naj');
		else
		if ( PawnToWatch == 'InfantryUSA' && Pawn.IsA( 'InfantryUSA' ) )
			log( "GFC: NAJ**** "$Pawn.Name$" ["$GetStateName()$"]: "$msg, 'naj' );
		else
		if ( PawnToWatch == 'InfantryGermany' && Pawn.IsA( 'InfantryGermany' ) )
			log( "GFC: NAJ**** "$Pawn.Name$" ["$GetStateName()$"]: "$msg, 'naj' );
	}
}

//---------------------------------------------------------
//	PostBeginPlay
//---------------------------------------------------------
function PostBeginPlay()
{
	Super.PostBeginPlay();
	ResetMinScore();
}

//---------------------------------------------------------
//	SetFiringController
//---------------------------------------------------------
function SetFiringController( FiringControllerInfantry NewFC )
{
	MyFiringController = NewFC;
}

//---------------------------------------------------------
//	Possess
//---------------------------------------------------------
function Possess( gbxPawn aPawn )
{
	Pawn = aPawn;

	// Load lob adjustment variables from pawn
	RangeAccuracyMod	= Pawn.G_RangeAccuracyMod;
	LobAccuracyMod		= Pawn.G_LobAccuracyMod;
	MaxTargetRange		= Pawn.G_MaxTargetRange;
	MaxLobHeight		= Pawn.G_MaxLobHeight;
	FrustrationFactor	= Pawn.G_FrustrationFactor;
	MinLobYaw			= Pawn.G_MinLobYaw;
	OverthrowFactor		= Pawn.G_OverthrowFactor;
}

//---------------------------------------------------------
//	PrepareForDestroy
//---------------------------------------------------------
function PrepareForDestroy()
{
	GotoState( 'WaitingForDestruction' );
}

//---------------------------------------------------------
//	MinScore functions
//---------------------------------------------------------
function ResetMinScore()
{
	BestTargetMinScore = BaseMinScore;
}

function AdjustMinScore( float adjAmount )
{
	BestTargetMinScore = FMax( 0.0, BestTargetMinScore + adjAmount );
}

function SetBaseMinScore( float newBase )
{
	BaseMinScore = FMax( 0.0, newBase );
}

function float GetMinScore()
{
	return BestTargetMinScore;
}

//---------------------------------------------------------
//	NotifyTargeting
//---------------------------------------------------------
function NotifyTargeting()
{
	LogSelective( "NotifyTargeting." );
	/* TBD
	local int i;

	// Set all your attack times to 0 in order to make them attractive.

	for( i = 0; i < TargetLobInfos.Length; ++i )
	{
		TargetLobInfos[ i ].LastAttackTime = 0.0;
	}
	*/
}

//---------------------------------------------------------
//	LobVectorIsStale
//---------------------------------------------------------
function bool LobVectorIsStale( int idx )
{
	return (
			VSizeSquared( Pawn.Location - TargetLobInfos[ idx ].CachedPawnLoc ) > LocRecalcDeltaSquared ||
			VSizeSquared( TargetLobInfos[ idx ].Target.Location - TargetLobInfos[ idx ].CachedTargetLoc ) > LocRecalcDeltaSquared ||
			TargetLobInfos[ idx ].LastAttackTime > TargetLobInfos[ idx ].LastLobCalcTime ||
			TargetLobInfos[ idx ].LastLobCalcTime == 0.0
			);
}

//---------------------------------------------------------
//	CalculateLobVector
//---------------------------------------------------------
function bool CalculateLobVector( vector vDest, out vector LobVector, out float LobTime )
{
	local Vector vMidPoint, vApex, OutVector;
	local Vector HitLocation, HitNormal;
	local Actor HitActor;
	local float Gravity, distance1, distance2, time1, time2;

	//log( "*****SJP: "$Pawn$" CalculateLobVector to "$vDest$" from "$Pawn.Location, 'SJP' );
	
	// Mid point between ourselves and the target
	vMidPoint = Pawn.Location + ( vDest - Pawn.Location ) * 0.5;

	// Find the ceiling at the midpoint (if any)
	Trace( HitLocation, HitNormal, vMidPoint + ( Vect(0,0,1) * MaxLobHeight ), Pawn.Location, false );

	if( HitLocation != Vect(0,0,0) )
	{
		vMidPoint = HitLocation - ( Vect(0,0,1) * CeilingAdjust );
	}
	else
	{
		// We're probably outside.  Attenuate the lob height by the target distance.
		vMidPoint.Z += FMax(2.0 * Pawn.BaseEyeHeight, ( VSize(Pawn.Location - vDest) / MaxTargetRange ) * MaxLobHeight);
	}

	if( vMidPoint.Z < Pawn.Location.Z || vMidPoint.Z < vDest.Z )
	{
		//log( "****SJP: "$Pawn$" CalculateLobVector failed because the lob arc height was below myself or the target." );
		return false;
	}

	// How high should the grenade travel to reach the apex?
	distance1 = vMidPoint.Z - Pawn.Location.Z;
	distance2 = vMidPoint.Z - vDest.Z;

	// Gravity is defined by the physics volume, and multiplied by our internal factor
	Gravity = Abs(PhysicsVolume.Gravity.Z) * GravityFactor;

	// How long will it take for the grenade to travel this distance?
	time1 = sqrt( (2.0 * distance1) / Gravity );
	time2 = sqrt( (2.0 * distance2) / Gravity );

	if( time1 < 0.25 )
	{
		//log( "****SJP: "$Pawn$" CalculateLobVector failed because the target is too close to me", 'SJP' );
		// too close
		return false;
	}

	// Lateral velocity needed to get there in time
	OutVector = ( vDest - Pawn.Location ) / ( time1 + time2 );

	// Vertical velocity needed to get there in time
	OutVector.Z = Gravity * time1;

	// Time for sanity check.  Trace to the apex from start and end position to make sure we won't hit anything along the way
	vApex = Pawn.Location + OutVector * time1;
	vApex.Z = vMidPoint.Z;

	// Trace from pawn to apex
	HitActor = Trace( HitLocation, HitNormal, vApex, Pawn.Location, true );
	if( HitActor != None )
	{
		//log( "****SJP: "$Pawn$" CalculateLobVector failed because something is blocking the lob.", 'SJP' );
		// We hit something in the way, fail.
		return false;
	}

	// Trace from target to apex
	HitActor = Trace( HitLocation, HitNormal, vApex, vDest + (Vect(0,0,1) * 128.0), true );
	if( HitActor != None && !HitActor.IsA('Pawn') )
	{
		//log( "****SJP: "$Pawn$" CalculateLobVector failed because something is blocking the lob.", 'SJP' );
		// We hit something other than a pawn in the way, fail.
		return false;
	}

	LobVector = OutVector;
	LobTime = time1 + time2;

	log( "****SJP: "$Pawn$" CalculateLobVector success!", 'SJP' );
	return true;
}

//---------------------------------------------------------
//	CalculateTarget
//---------------------------------------------------------
function bool CalculateTarget( int idx )
{
	local Vector LobSideVector, vDest,HitLocation,HitNormal, LobNormal;
	local float LobError, TargetRange, RangeError, SupError, ClampedSupLevel;
	local Rotator LobRotator;
	local Actor HitActor;

//	if(idx<0 || idx > TargetLobInfos.Length || TargetLobInfos.Length == 0)
//		return false;

	// We might not have to recalculate this lob vector
	if( bUseLobVectorCache && !LobVectorIsStale( idx ) )
	{
		if( TargetLobInfos[ idx ].LobVector != vect(0,0,0) )
			return true;
		else
			return false;
	}

	// Save the pawn and target's absolute location
	TargetLobInfos[ idx ].CachedPawnLoc = Pawn.Location;
	TargetLobInfos[ idx ].CachedTargetLoc = TargetLobInfos[ idx ].Target.Location;

	// Ensure target is not too high
	if( TargetLobInfos[ idx ].Target.Location.Z - Pawn.Location.Z > MaxTargetDeltaZ )
	{
		TargetLobInfos[ idx ].LobVector = vect(0,0,0);
		return false;
	}

	// Make sure target is within range
    TargetRange = VSize( Pawn.Location - TargetLobInfos[ idx ].Target.Location );

	if( TargetRange > MaxTargetRange )
		return false;

	RangeError = Lerp( TargetRange / MaxTargetRange, RangeAccuracyMod.Min, RangeAccuracyMod.Max );	

	// GBX:naj - modified 3/2/04 - Suppression now goes from 0 to 2 instead of 0 to 1.
	//SupError = Lerp( Pawn.MyUnit.MyUnitController.GetSuppressionLevelAnalog(), LobAccuracyMod.Min, LobAccuracyMod.Max );
	ClampedSupLevel = FClamp( Pawn.MyUnit.MyUnitController.GetSuppressionLevelAnalog(), 0.0, 1.0 );
	SupError = Lerp( ClampedSupLevel, LobAccuracyMod.Min, LobAccuracyMod.Max );

	// Distance from the target the grenade will land
	LobError = ( RangeError * SupError );

	//log("NAJ**** CalculateLobVector(): "$Pawn.Name$" TargetRange: "$TargetRange$" Min: "$LobAccuracyMod.Min$" ; Max: "$LobAccuracyMod.Max$" SupError: "$SupError$" ; LobError: "$LobError, 'naj' );
	// Direction from the target the grenade will land
	
	LobRotator = Rot(0,1,0) * RandRange( MinLobYaw, 65535 - MinLobYaw );

	// LobSideVector determines which "side" of the target the grenade will land on ... toward the front if far away, behind if very close
	if( TargetRange - LobError  < LobBehindRange )
	{
		LobSideVector = Normal( Pawn.Location - TargetLobInfos[ idx ].Target.Location  );
	}
	else
	{
		LobSideVector = Normal( TargetLobInfos[ idx ].Target.Location - Pawn.Location  );
	}

	// Final landing spot is the target's location plus the LobSideVector rotated around LobRotator, LobError units away from the target
	vDest = TargetLobInfos[ idx ].Target.Location + (LobSideVector >> LobRotator) * LobError;
	vDest = VDest + OverthrowFactor * Normal( TargetLobInfos[ idx ].Target.Location - Pawn.Location  );

	log("***SJP: "$Pawn$" RangeError: "$RangeError$"  SupError: "$SupError$" Vector: "$vDest - TargetLobInfos[ idx ].Target.Location, 'SJP');

	if( CalculateLobVector( vDest, TargetLobInfos[ idx ].LobVector, TargetLobInfos[ idx ].LobTime ) )
	{
		// Save the lob destination
		TargetLobInfos[ idx ].LobTarget = vDest;

		// Save calc time
		TargetLobInfos[ idx ].LastLobCalcTime = Level.TimeSeconds;

		//NAC: do a quick trace to see if we throw it in the direction of lob vector, will it hit an object and bounce back at us. 
		LobNormal =Normal( TargetLobInfos[ idx ].LobVector);
		vDest = (Pawn.Location + Pawn.EyeHeight * vect(0,0,1));
		HitActor = Trace(HitLocation,HitNormal,vDest+(LobNormal * 250),vDest,true);
		if (HitActor != None)
		{
			TargetLobInfos[ idx ].LobVector = vect(0,0,0);
			return false;
		}
		//NAC-

		log( "*****SJP: "$Pawn$" Calculation successful. LobVector: "$TargetLobInfos[ idx ].LobVector$" LobTime:"$TargetLobInfos[ idx ].LobTime, 'SJP' );
		return true;
	}

	return false;
}

//---------------------------------------------------------
//	CalculateEffect
//---------------------------------------------------------
function float CalculateEffect( vector TargetLocation, float DamageRadius )
{
	local gbxPawn Victim;
	local float vDamage, tDist, Effect;

	// reset the effect level
	Effect = 0.0;

	// For now we'll judge effectiveness by the relative potential damage. + for enemies, - for friendlies
	foreach RadiusActors( class'gbxPawn', Victim, DamageRadius, TargetLocation )
	{
		//LogSelective( "CalculateEffect(): Victim="$Victim );
		// Line check to see if the target will be hurt
		if( FastTrace( Victim.Location, TargetLocation ) )
		{
			tDist = VSize(Victim.Location - TargetLocation);
			vDamage = ( 1 - FMax( 0,(tDist - Victim.CollisionRadius)/DamageRadius ) ) * Victim.Health;

			//LogSelective( "CalculateEffect(): vDamage="$vDamage );

			//log("***SJP: "$Pawn$" might hit "$Victim$" with grenade (tdist is "$tDist$").  Damage modifier is "$vDamage, 'SJP');

			if( Victim.SameTeamAs( Pawn ) )
			{
				// Big penalty for hurting teammates
				//LogSelective( "CalculateEffect(): Choosing "$TargetLobInfos[ idx ].Target.Name$" will hurt teammates." );
				vDamage = -10000;
			}

			Effect += vDamage;
		}
	}

	return Effect;
}

//---------------------------------------------------------
//	ScoreTarget
//---------------------------------------------------------
function ScoreTarget( int idx )
{
	// TODO: get the damage radius from the grenade in my inventory
	TargetLobInfos[ idx ].Effect = CalculateEffect( TargetLobInfos[ idx ].Target.Location + (Vect(0,0,1) * 64.0), 600.0 );
	
	// Update score
	if( TargetLobInfos[ idx ].Effect > 0.0 )
	{
		//LogSelective( "CalculateEffect(): TargetPriority="$TargetLobInfos[ idx ].TargetPriority$" ; Effect: "$TargetLobInfos[ idx ].Effect );
		TargetLobInfos[ idx ].Score = TargetLobInfos[ idx ].TargetPriority * TargetLobInfos[ idx ].Effect;

		// If this is the target my firing controller is shooting at, include the frustration level in the calculations
		if( MyFiringController.Target == TargetLobInfos[ idx ].Target )
		{
			TargetLobInfos[ idx ].Score *= (1.0 + MyFiringController.FrustrationLevel) * FrustrationFactor;
		}
	}
	else
	{
		TargetLobInfos[ idx ].Score = 0.0;
	}
}

//---------------------------------------------------------
//	RefreshTarget
//---------------------------------------------------------
function RefreshTarget( gbxPawn rTarget, float TargetPriority )
{
	local int i;
	local bool bNewTarget;
	local SGrenadeLobInfo NewLobInfo;

	bNewTarget = true;

	for( i = 0; i < TargetLobInfos.Length; ++i )
	{
		if( TargetLobInfos[i].Target == rTarget && !TargetIsStale(i) )
		{
			TargetLobInfos[i].TargetPriority = TargetPriority;

			if( Level.TimeSeconds - TargetLobInfos[i].LastUpdateTime > MinCalcInterval )
			{
				TargetLobInfos[i].LastUpdateTime = Level.TimeSeconds;
				ScoreTarget( i );
			}

			bNewTarget = false;
			break;
		}
	}

	if( bNewTarget && VSizeSquared(rTarget.Location - Pawn.Location) < MaxTargetRange * MaxTargetRange )
	{
		NewLobInfo.Target = rTarget;
		NewLobInfo.TargetPriority = TargetPriority;
		NewLobInfo.LastUpdateTime = Level.TimeSeconds;

		TargetLobInfos.Length = TargetLobInfos.Length + 1;
		TargetLobInfos[ TargetLobInfos.Length - 1 ] = NewLobInfo;

		ScoreTarget( TargetLobInfos.Length - 1 );
	}
}

//---------------------------------------------------------
//	CleanTargetList
//---------------------------------------------------------
function CleanTargetList()
{
	local int i;
	local bool bQuit;

	do
	{
		bQuit = true;

		for( i = 0; i < TargetLobInfos.Length; ++i )
		{
			if( TargetIsStale(i) )
			{
				TargetLobInfos.Remove( i, 1 );
				bQuit = false;
				break;
			}
		}
	} until(bQuit);
}

//---------------------------------------------------------
//	TargetIsStale
//---------------------------------------------------------
function bool TargetIsStale( int idx )
{
	return	TargetLobInfos[ idx ].Target == None ||
			TargetLobInfos[ idx ].Target.IsDead() ||
			Level.TimeSeconds - TargetLobInfos[ idx ].LastUpdateTime > LobInfoExpire ||
			VSizeSquared(TargetLobInfos[ idx ].Target.Location - Pawn.Location) > MaxTargetRange * MaxTargetRange;
}

//---------------------------------------------------------
//	WantsToThrowGrenade
//---------------------------------------------------------
// GBX:naj - added 3/12/04
function bool WantsToThrowGrenade( out int BestIndex )
{
	if ( CanThrowGrenade() )
	{
		return GetAttackTargetIndex( BestIndex );
	}
	else
	{
		LogSelective( "WantsToThrowGrenade(): can't (false)." );
		return false;
	}
}

//---------------------------------------------------------
//	CanThrowGrenade
//---------------------------------------------------------
// GBX:naj - added 3/12/04
function bool CanThrowGrenade()
{
	if ( Pawn == None || Pawn.MyUnit == None || Pawn.MyUnit.MyUnitController == None )
	{
		LogSelective( "CanThrowGrenade(): can't because pawn, unit, or unitcontroller is None (false)." );
		return false;
	}
	else
	{
		return ( !bAttackPending && Pawn.MyUnit.MyUnitController.IsAnyGrenadeAttackAllowed() );
	}
}

//---------------------------------------------------------
//	GetAttackTargetIndex
//---------------------------------------------------------
function bool GetAttackTargetIndex( out int BestIndex )
{
	LogSelective( "GetAttackTargetIndex()." );

	// Make sure the fire mode says we can fire
	if( Pawn == None || Pawn.Weapon == None || Pawn.Weapon.FireMode[0] == None || !Pawn.Weapon.FireMode[1].AllowFire() )
	{
		//!ABORT!
		LogSelective( "GetAttackTargetIndex(): aborting (false)." );
		bAttackPending = false;
		return false;
	}

	BestIndex = GetBestTargetIndex( true );

	if( BestIndex < 0 )
	{
		LogSelective( "GetAttackTargetIndex(): BestIndex < 0." );
		return false;
	}

	bAttackPending = true;

	LogSelective( "GetAttackTargetIndex(): returning true for BestIndex "$BestIndex );
	return true;
}
//---------------------------------------------------------
//	GetBestTargetIndex
//---------------------------------------------------------
function int GetBestTargetIndex( bool StrictRules )
{
	local int i, BestIndex;

	BestIndex = -1;

	// For now, just return the entry with the highest score that is above the minimum
	for( i = 0; i < TargetLobInfos.Length; ++i )
	{
		if( TargetLobInfos[i].Target.IsDead() )
			continue;

		// Loose rules first: things only we care about internally to GrenadeFiringController

		if( !(TargetLobInfos[i].Score > BestTargetMinScore && 
			(BestIndex < 0 || TargetLobInfos[i].Score > TargetLobInfos[BestIndex].Score) &&
			Pawn.IsFacingRotator( Rotator(TargetLobInfos[ i ].Target.Location - Pawn.Location), FacingCheckRotThresh ))
		)
			continue;

		if( StrictRules )
		{
			if(	!(MyFiringController.GrenadesAllowedAgainstTarget( TargetLobInfos[ i ].Target ) &&
				Pawn.MyUnit.MyUnitController.IsGrenadeAttackAllowed( TargetLobInfos[ i ].Target.Location ))
			)
				continue;
		}

		BestIndex = i;

	}

	return BestIndex;
}

//---------------------------------------------------------
//	AttackTargetIndex
//---------------------------------------------------------
function bool AttackTargetIndex( int i )
{
	local bool LobVectorCalculated;

//	Perf_Begin("+++SJP: CalculateLobVector");
	LobVectorCalculated = CalculateTarget(i);
//	Perf_End();

	//if( LobVectorCalculated && Pawn.MyUnit.MyUnitController.IsGrenadeAttackAllowed( TargetLobInfos[ i ].Target.Location ) )	
	if( LobVectorCalculated )	
	{
		// Make sure the fire mode says we can fire
		if( !Pawn.Weapon.FireMode[1].AllowFire() )
		{
			//!ABORT!
			bAttackPending = false;
			return false;
		}

		// Set the throw vector on the grenade
		UsableHandGrenade( Pawn.SecondaryWeapon ).ThrowVector = TargetLobInfos[ i ].LobVector;

		// Set the cook off time
		CookTime = FMax(0.0, UsableHandGrenade( Pawn.SecondaryWeapon ).GrenadeClass.default.FuseTimeMin + UsableHandGrenade( Pawn.SecondaryWeapon ).default.FuseStartDelay - TargetLobInfos[ i ].LobTime);

		if( CookTime > CookTimeThresh )
			Pawn.m_bCookingGrenade = true;

		// Begin the fire sequence, after setting m_bCookingGrenade, so the animations will play correctly
		Pawn.Weapon.FireMode[1].ModeDoFire();

		// Now go to the cooking off state if we need to, otherwise return as usual
		if( Pawn.m_bCookingGrenade )
		{
			GotoState('CookingGrenade');
		}
		else
		{
			GotoState('HasThrownGrenade');
		}

		// Save the last attack time for the lob calculation cache
		TargetLobInfos[ i ].LastAttackTime = Level.TimeSeconds;

		return true;
	}

	bAttackPending = false;

	return false;
}

//---------------------------------------------------------
//	GrenadeTossCallback
//---------------------------------------------------------
function GrenadeTossCallBack()
{
	Pawn.Weapon.FireMode[1].FireProjectile();
}

//---------------------------------------------------------
//	GrenadeTossFromGroundCallBack
//---------------------------------------------------------
function GrenadeTossFromGroundCallBack()
{
	local int i;
	local gbxGrenade Gren;

	for( i = 0; i < Pawn.Attached.Length; i++ )
	{
		if( Pawn.Attached[ i ].IsA('gbxGrenade') )
		{
			Gren = gbxGrenade( Pawn.Attached[ i ] );

			Gren.ThrowGrenade();
			break;
		}
	}
}

//---------------------------------------------------------
//	Think
//---------------------------------------------------------
function Think()
{
	if( !bAttackPending )
	{
		// Clean up the target list
		CleanTargetList();
	}

	//SetTimer( TimerInterval, false );
}

//---------------------------------------------------------
//	State CookingGrenade

state CookingGrenade
{
	ignores AttackTargetIndex;

	function BeginState()
	{
		SetTimer( CookTime, false );
	}

	function Timer()
	{
		WargamePawn( Pawn ).PlayThrow(1);
		GotoState( 'HasThrownGrenade' );
	}
}

//---------------------------------------------------------
//	State HasThrownGrenade

state HasThrownGrenade
{
	function BeginState()
	{
		SetTimer( AfterThrowPauseTime, false );
	}

	function EndState()
	{
		SetTimer( TimerInterval, false );
		bAttackPending = false;
	}

	function Timer()
	{
		GotoState('');
	}
}

//---------------------------------------------------------
//	DisplayDebug
//---------------------------------------------------------
simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	local int i;

	Canvas.DrawColor.R = 255;
	Canvas.DrawColor.G = 0;
	Canvas.DrawColor.B = 255;
	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("GRENADEFIRINGCONTROLLER: "$Self.name, false);

	if ( !NoShow )
	{
		YPos += YL;
		Canvas.SetPos(4,YPos);
		Canvas.DrawText("STATE: "$GetStateName(), false, 0.9, 0.9);

		YPos += YL;
		Canvas.SetPos(4,YPos);
		Canvas.DrawText("ATTACK PENDING: "$bAttackPending, false, 0.9, 0.9);		
		
		YPos += YL;
		Canvas.SetPos(4,YPos);
		Canvas.DrawText("TARGET LOB SCORES:  BaseMin="$BestTargetMinScore);

		for( i = 0; i < TargetLobInfos.Length; ++i )
		{
			YPos += YL;
			Canvas.SetPos(4,YPos);
			Canvas.DrawText( TargetLobInfos[i].Target.Name$" : "$TargetLobInfos[i].Score );
		}
	}
}

//=========================================================
//	State WaitingForDestruction
//=========================================================
state WaitingForDestruction
{
	function bool CalculateLobVector( vector vDest, out vector LobVector, out float LobTime ) { return false; }
	function bool CalculateTarget( int idx ) { return false; }
	function float CalculateEffect( vector TargetLocation, float DamageRadius ) { return 0.0; }
	function ScoreTarget( int idx ) {}
	function RefreshTarget( gbxPawn rTarget, float TargetPriority ) {}
	function bool WantsToThrowGrenade( out int BestIndex ) { return false; }
	function bool CanThrowGrenade() { return false; }
	function bool GetAttackTargetIndex( out int BestIndex ) { return false; }
	function int GetBestTargetIndex( bool StrictRules ) { return -1; }
	function bool AttackTargetIndex( int i ) { return false; }
	function Think() {}
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	MinCalcInterval=2.0
	TimerInterval=5.0
	LobInfoExpire=120.0
	BaseMinScore=25.0
	LocRecalcDeltaSquared=16384.0 // 128 units
	CookTimeThresh=999.0 /// Disable cooking off for now.  It's there and it works, though!
	bUseLobVectorCache=true
	FacingCheckRotThresh=4000
	MaxTargetDeltaZ=1024.0
	CeilingAdjust=32.0
	GravityFactor=0.45
	LobBehindRange=368.0
	AfterThrowPauseTime=2.0
	bHidden=true
	NoShow=true
	bLogSelect=false;

	RemoteRole=ROLE_None
}
