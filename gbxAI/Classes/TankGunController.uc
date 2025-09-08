class TankGunController extends Actor
	notplaceable
	native;


var()	Tank			MyTank;
var()	TankController	MyTankController;

// stuff from Engine\Classes\Controller.uc
var()	Actor	Enemy;
var()	float	PeripheralVision;	// current peripheral vision setting
var()	float	PeripheralVisionWithCommander;	// cosine of +/- angle used for seeing enemies
var()	float	PeripheralVisionWithoutCommander;	// cosine of +/- angle used for seeing enemies

var()	float	TimerInterval;  // how often this Controller will "think"

// Perception ////////////////////////////////////////////////////////
var() float	TargetForgetDist;		// Under certain conditions, forget about a target if he's traveled this far since last we saw him.
var() float	TargetForgetTimeLong,
			TargetForgetTimeShort;		// Two timer variables representing the time that it takes to for
var() float	DistractionForgetfulness;	// The amount per think-tick to subtract a target's LastContactTime if I'm distracted by other enemies.

// stuff from FiringController...
var()	bool	bNoAccuracyAdjust;
var()	int		UnitSkillMod_Novice;		// Firing accuracy modifier tied to the novice skill level.
var()	int		UnitSkillMod_Interm;		// Firing accuracy modifier tied to the intermediate skill level.
var()	int		UnitSkillMod_Advanced;		// Firing accuracy modifier tied to the advanced skill level.
var()	int		UnitSkillMod_Veteran;		// Firing accuracy modifier tied to the veteran skill level.
var()	int		UnitSkillMod_Invincible;	// Firing accuracy modifier for U.S. squads.
var()	gbxPawn	BlockingFriendly;			// A friendly Pawn who is in the way of this Pawn's shot.
var()	vector	SeeLoc;						// Location on the target's body at which to shoot.
var const float	FFConeThresh;
var const float	FFSuperCloseRadius;
var()	float	FFBufferDist;

var()	bool	bDoesPurposefulMiss;		// US Tanks don't do purposeful miss with MainGun (on non-hard targets, i.e. infantry)
var()	float	BulletDoNoDamageRange;		// Enemies beyond this distance will take no damage from tank machine guns
var()	float	MainGunDoNoDamageRange;		// Enemies beyond this distance will take no damage from tank shells

// enemy targeting stuff...
struct native export TankTargetInfo
{
	var gbxPawn		Target;

	var byte		bIgnored;				// bool's are BAD for arrays of structs in UnrealScript!!!
	var float		TargetPriority;
	var float		ActualAttackLevel;		// How much is this target actually shooting at me?
	var float		DistractionLevel;		// How much is this target distracting me?
	var float		RelegationTime;
	var float		LastCSSTime;			// The last time this target was checked for CSS exposure.
	var float		LastEvaluationTime;		// The last time this target was evaluated at all.
	var float		LastContactTime;		// The last time I had contact with this target, either seeing it or being shot at by it.
	var vector		LastKnownLocation;
	var byte		bHasSetFirstHiddenLocation;
	var vector		FirstHiddenLocation;	// set as soon as Target becomes hidden (used with LastKnownLocation to get movement direction)

	var float		TargetDistance;
	var float		TargetExposureToMe;
	var float		MyExposureToTarget;
	var float		TargetViewRating;

	var float		TargetPriorityDistance;
	var float		TargetPriorityAttackLevel;
	var float		TargetPriorityWeaponRating;
	var float		TargetPriorityInAssignedUnit;
	var float		TargetPriorityAlreadyTargetted;
	var float		TargetPriorityHumanPlayer;
	var float		TargetPriorityTargetExposureToMe;
	var float		TargetPriorityMyExposureToTarget;
	var float		TargetPriorityViewRating;
	var float		TargetTotalWeight;

	var byte		bUseCannon;		// False (0) by default, if True (1) use cannon to fire at target (group of soldiers) CAN'T USE bool HERE!!! Stupid Unreal struct serialize shit
	var byte		bHasDonePurposefulMiss;
	var byte		bIsHardTarget;			// is this a Tank or other 'hard' target?
	var float		PurposefulMissTimeStarted;	// when the purposeful miss timing started (so we can check for max bonus extended)
	var float		PurposefulMissTimeExpires;	// when the purposeful miss timing will end (can be extended by bonus)
	var vector		PurposefulMissTimeRechargeLoc;  // last location when purposeful miss Expires was set
};

var(Target) array< TankTargetInfo > TargetQueue;
var(Target) bool bTargetQueueNeedsSort;
var(Target) int		ndxEnemyInQueue;		// The index of Enemy in TargetQueue, as of the last PrioritizeTargets call.

var(Target) float TimeLastTargetSort;
var(Target) float ForceTargetSortInterval;

var(Target) float TargetEvaluationIntervalFar;
var(Target) float TargetCSSIntervalMedium;
var(Target) float TargetRangeMedium;
var(Target) float TargetRangeFar;

var(Target) float TargetForgetTime;						// The time it takes for an AI character to forget about a target it hasn't seen or been shot at by.
var(Target) float MaxTargetRange;						// TODO probably should come from weapon.
var(Target) float TargetPriorityScalarDistance;
var(Target) float TargetPriorityScalarAttackLevel;
var(Target) float TargetPriorityScalarWeaponRating;
var(Target) float TargetPriorityScalarAlreadyTargetted;
var(Target) float TargetPriorityScalarTargetExposureToMe;
var(Target) float TargetPriorityScalarMyExposureToTarget;
var(Target) float TargetPriorityScalarInAssignedUnit;
var(Target) float TargetPriorityScalarHumanPlayer;
var(Target) float TargetPriorityScalarViewRating;
var(Target)	float TargetPriorityScalarInAimingDirection;
var(Target) float TargetPriorityScalarEnemyVehicle;

var(Target) float RelegationDuration;
var(Target) float AttackLevelDecay;
var(Target) float DistractionLevelDecay;

var(Target)	float NearbyInfantryTargetDistance;	// how close other Infantry Targets are to be considered "near by"

var(Target)	float TargetRelegateCheckTime;	// how long to wait before checking target again if we ignore them
var(Target) float MaxImpactDistance;

var(Target)	float fGunReactionTime;
var(Target)	float ReactionTimeMin;
var(Target) float ReactionTimeMax;
var(Target)	float ReactionTimeMinEasy;
var(Target) float ReactionTimeMaxEasy;
var(Target)	float ReactionTimeMinNormal;
var(Target) float ReactionTimeMaxNormal;
var(Target)	float ReactionTimeMinHard;
var(Target) float ReactionTimeMaxHard;
var(Target)	float ReactionTimeMinAuthentic;
var(Target) float ReactionTimeMaxAuthentic;

var(Target) float PurposefulMissTimeStart;	// how many seconds of purposeful miss time this gun controller starts with (for 'hard' targets)
var(Target) float PurposefulMissTimeBonus;	// how many additional seconds of purposeful miss time is given for targets moving around
var(Target) float PurposefulMissTimeMax;	// max amount of purposeful miss time give to any one target
var(Target) float PurposefulMissTimeStartEasy;
var(Target) float PurposefulMissTimeBonusEasy;
var(Target) float PurposefulMissTimeMaxEasy;
var(Target) float PurposefulMissTimeStartNormal;
var(Target) float PurposefulMissTimeBonusNormal;
var(Target) float PurposefulMissTimeMaxNormal;
var(Target) float PurposefulMissTimeStartHard;
var(Target) float PurposefulMissTimeBonusHard;
var(Target) float PurposefulMissTimeMaxHard;
var(Target) float PurposefulMissTimeStartAuthentic;
var(Target) float PurposefulMissTimeBonusAuthentic;
var(Target) float PurposefulMissTimeMaxAuthentic;

var(Target) float PurposefulMissRechargeDistance;


// threats...
var() array< TankTargetInfo > WorstThreats;
var() array< Vector > ThreatLocations;
const MAX_WORST_THREATS = 3;


native function PrioritizeTargets();
native function int FindTargetInQueue( Actor potentialTarget );
native function bool TankGunControllerCanSee( Rotator ControllerRotation, Pawn Other );
native function float GetTargetExposureToTankNative( Pawn Target );


function Possess(Tank aPawn, TankController aController)
{
	Log( name $ ".(TankGunController).Possess( " $ aPawn.name $ " " $ aController.name $ " )", 'Tank' );

	MyTank = aPawn;
	MyTankController = aController;

	if (Level.DifficultyLevel == DIFF_Easy)
	{
		Log(name $ ".Possess() - Using EASY skill settings...", 'Tank');
		ReactionTimeMin = ReactionTimeMinEasy;
		ReactionTimeMax = ReactionTimeMaxEasy;
		PurposefulMissTimeStart = PurposefulMissTimeStartEasy;
		PurposefulMissTimeBonus = PurposefulMissTimeBonusEasy;
		PurposefulMissTimeMax = PurposefulMissTimeMaxEasy;
	}
	else if (Level.DifficultyLevel == DIFF_Normal)
	{
		Log(name $ ".Possess() - Using NORMAL skill settings...", 'Tank');
		ReactionTimeMin = ReactionTimeMinNormal;
		ReactionTimeMax = ReactionTimeMaxNormal;
		PurposefulMissTimeStart = PurposefulMissTimeStartNormal;
		PurposefulMissTimeBonus = PurposefulMissTimeBonusNormal;
		PurposefulMissTimeMax = PurposefulMissTimeMaxNormal;
	}
	else if (Level.DifficultyLevel == DIFF_Hard)
	{
		Log(name $ ".Possess() - Using HARD skill settings...", 'Tank');
		ReactionTimeMin = ReactionTimeMinHard;
		ReactionTimeMax = ReactionTimeMaxHard;
		PurposefulMissTimeStart = PurposefulMissTimeStartHard;
		PurposefulMissTimeBonus = PurposefulMissTimeBonusHard;
		PurposefulMissTimeMax = PurposefulMissTimeMaxHard;
	}
	else if (Level.DifficultyLevel == DIFF_Authentic)
	{
		Log(name $ ".Possess() - Using AUTHENTIC skill settings...", 'Tank');
		ReactionTimeMin = ReactionTimeMinAuthentic;
		ReactionTimeMax = ReactionTimeMaxAuthentic;
		PurposefulMissTimeStart = PurposefulMissTimeStartAuthentic;
		PurposefulMissTimeBonus = PurposefulMissTimeBonusAuthentic;
		PurposefulMissTimeMax = PurposefulMissTimeMaxAuthentic;
	}

	SetTimer( TimerInterval, true );
}

function Timer()
{
	local int index;
	local float distance;

//	Log( name $ ".(TankGunController).Timer() - Level.TimeSeconds = " $ Level.TimeSeconds, 'Tank' );

	UpdateActualAttackLevels();

	// Deal with finished goals and empty queues.
	if ( (Enemy != None) && IsTargetDead() )
	{
		RemoveTargetFromQueue( Enemy );
		SetEnemy( None );
	}

	// Occasionally force a re-sort of the target and destination queues by setting their "needs sort" flags.
	if ( Level.TimeSeconds > TimeLastTargetSort + ForceTargetSortInterval )
	{
		bTargetQueueNeedsSort = true;
	}

	// Sort queues as necessary.
	if (( bTargetQueueNeedsSort ) && (!MyTankController.bIsInScriptedMode))
	{
		PrioritizeTargets();

		ReassignTargets();

		// Assign best Target.
		if ( ndxEnemyInQueue >= 0 && ndxEnemyInQueue < TargetQueue.Length )
		{
			SetEnemy( TargetQueue[ ndxEnemyInQueue ].Target );

			if ((TargetQueue[ndxEnemyInQueue].bIsHardTarget == 1) &&
				(TargetQueue[ndxEnemyInQueue].PurposefulMissTimeStarted == 0.0))
			{
				// initialize purposeful miss stuff...
				TargetQueue[ndxEnemyInQueue].PurposefulMissTimeStarted = Level.TimeSeconds;
				TargetQueue[ndxEnemyInQueue].PurposefulMissTimeExpires = Level.TimeSeconds + PurposefulMissTimeStart;
				TargetQueue[ndxEnemyInQueue].PurposefulMissTimeRechargeLoc = TargetQueue[ ndxEnemyInQueue ].Target.Location;
			}

			// make sure the tank controller knows about the enemy, and enemy is recently visible...
			if ((MyTankController != None) &&
				(TargetQueue[ ndxEnemyInQueue ].LastContactTime + TargetForgetTimeShort > Level.TimeSeconds))
			{
				MyTankController.SeeEnemy();
			}
		}
		else if (Enemy != None)
		{
			SetEnemy( None );
		}

		// Assign worst threat.
		if ( TargetQueue.Length > 0 )
		{
			FindWorstThreats();
		}
		else
		{
			WorstThreats.Remove( 0, WorstThreats.Length );
		}

		AnnounceTargetPriorities();
	}

	// check if any targets need the PurposefulMissExpires time extended...
	for (index = 0; index < TargetQueue.Length; index++)
	{
		if ((TargetQueue[index].bIsHardTarget == 1) &&
			(TargetQueue[index].PurposefulMissTimeStarted > 0.0) &&
			(TargetQueue[index].PurposefulMissTimeExpires < Level.TimeSeconds))
		{
			// is the possible new expire time less than the max allowed time?
			if ((TargetQueue[index].PurposefulMissTimeExpires + PurposefulMissTimeBonus) <=
				(TargetQueue[index].PurposefulMissTimeStarted + PurposefulMissTimeMax))
			{
				// check if target has moved far enough for a bonus...
				distance = VSize(TargetQueue[index].Target.Location - TargetQueue[index].PurposefulMissTimeRechargeLoc);
				if (distance > PurposefulMissRechargeDistance)
				{
					TargetQueue[index].PurposefulMissTimeExpires += PurposefulMissTimeBonus;
					TargetQueue[index].PurposefulMissTimeRechargeLoc = TargetQueue[index].Target.Location;
					Log(name $ ".Timer() - Giving Target = " $ TargetQueue[index].Target.name $ " additional purposefull miss time bonus of " $ PurposefulMissTimeBonus $ " seconds.", 'Tank');
					Log(name $ ".Timer() - new expire time = " $ TargetQueue[index].PurposefulMissTimeExpires $ "  purposefull miss duration = " $ TargetQueue[index].PurposefulMissTimeExpires - TargetQueue[index].PurposefulMissTimeStarted, 'Tank');
				}
			}
		}
	}
}

function bool ShouldTankPause()
{
	local UnitControllerAITank UCAITank;
	local float distance, min_distance;
	local vector HitLoc, HitNormal, VecStart, VecEnd, Extent;
	local Actor HitActor;

	if ((MyTankController != None) && MyTankController.bDontPause)
		return false;

	if ((Enemy != None) && (MyTank != None) && (MyTank.MyUnit != None) && (MyTank.MyUnit.MyUnitController != None))
	{
		UCAITank = UnitControllerAITank(MyTank.MyUnit.MyUnitController);

		// are we assaulting a unit?
		if ( MyTank.MyUnit.bAssaultingTargetUnit )
			min_distance = UCAITank.IdealAssaultDistance;
		else if ( TargetQueue[ ndxEnemyInQueue ].bIsHardTarget == 1 )
			min_distance = UCAITank.AssaultHardTargetDistance * 1.5f;
		else
			min_distance = UCAITank.AssaultSoftTargetDistance * 4.0f;

		// are we within the ideal assault distance from the enemy?
		distance = VSize(Enemy.Location - MyTank.Location);
		if ( distance <= min_distance )
		{
			// offset the starting positions up slightly so we don't collide with terrain...
			VecStart = MyTank.Location;
			VecStart.Z += MyTank.VehicleCollisionHeight * 0.5f;
			VecEnd = Enemy.Location;
			VecEnd.Z += Enemy.CollisionHeight * 0.5f;

			// use the Extent of the enemy (since Infantry guys are smaller and could be behind cover or between trees)
			Extent = Enemy.GetCollisionExtent() * 0.75;

			// can we clearly hit the enemy from where we are?
			HitActor = Trace( HitLoc, HitNormal, Enemy.Location, MyTank.Location, true, Extent,,,,, MyTank );

			if ( HitActor == Enemy )
			{
				return true;
			}
		}
	}

	return false;
}

function bool IsInCombat()
{
	return TargetQueue.Length > 0;
}

function bool IsValidEnemy( Pawn aPawn )
{
	local bool bIsValidEnemy;

	bIsValidEnemy = (
		aPawn != None &&
		aPawn.Health > 0 &&
		!MyTank.SameTeamAs( aPawn ) &&
		!( aPawn.Controller.IsA( 'WargamePlayerController') && WargamePlayerController( aPawn.Controller ).bNeverEnemy )
	);
//	Log(name $ ".IsValidEnemy( " $ aPawn $ " ) - returning " $ bIsValidEnemy, 'Tank');

	return bIsValidEnemy;
}

function ConsiderPossibleEnemy( Pawn possibleEnemy, bool bAddToOtherGunController )
{
//	Log( name $ ".(TankGunController-"$MyTank.name$").ConsiderPossibleEnemy( " $ possibleEnemy.name $ " )", 'Tank' );

	if( gbxPawn( possibleEnemy ) != None && IsValidEnemy( possibleEnemy ))
	{
		AddTarget( gbxPawn( possibleEnemy ));
	}
}

function NotifyTakeHit(Pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
{
	local int ndx;
//	Log( name $ ".(TankGunController-"$MyTank.name$").NotifyTakeHit( " $ InstigatedBy.name $ " " $ Damage $ " " $ damageType.name $ " )", 'Tank' );

	// Might need to resort targets to prioritize the guy who just shot me.
	bTargetQueueNeedsSort = true;

	ConsiderPossibleEnemy( InstigatedBy, true );

	// Note that this guy actually attacked me.
	ndx = FindTargetInQueue( InstigatedBy );
	if( ndx >= 0 )
	{
		TargetQueue[ ndx ].ActualAttackLevel += 1.0;
		TargetQueue[ ndx ].DistractionLevel = 1.0;
		TargetQueue[ ndx ].LastContactTime = Level.TimeSeconds;
		TargetQueue[ ndx ].LastKnownLocation = InstigatedBy.Location;
	}
}

function SeePawn( Pawn Seen )
{
//	Log( name $ ".(TankGunController-"$MyTank.name$").SeePawn( " $ Seen.name $ " )", 'Tank' );

	ConsiderPossibleEnemy( Seen, true );
}

function SeePawnKilled( Pawn Seen, Pawn Killer )
{
//	Log( name $ ".(TankGunController-"$MyTank.name$").SeePawnKilled( " $ Seen.name $ " )", 'Tank' );

	// Seeing your friends get killed.
	ConsiderPossibleEnemy( Killer, true );
}

function SeePawnHit( Pawn Seen )
{
//	Log( name $ ".(TankGunController-"$MyTank.name$").SeePawnHit( " $ Seen.name $ " )", 'Tank' );
}

function HearNoise( float Loudness, Actor NoiseMaker )
{
//	Log( name $ ".(TankGunController-"$MyTank.name$").HearNoise( " $ Loudness $ " " $ NoiseMaker.name $ " )", 'Tank' );

	if( NoiseMaker.IsA( 'Pawn' ))
	{
		// TODO do uncertainty.

		SeePawn( Pawn( NoiseMaker ));
	}
}

function SeePlayer( Pawn Seen )
{
//	Log( name $ ".(TankGunController-"$MyTank.name$").SeePlayer( " $ Seen.name $ " )", 'Tank' );

	SeePawn( Seen );
}

function SeeExplosion( Pawn Instigator )
{
	// override this in the derived classes
//	Log( name $ "(" $ Pawn.name $ ").SeeExplosion( " $ Seen.name $ " )", 'Tank' );

	// Seeing shit get blown up.
	ConsiderPossibleEnemy( Instigator, true );
}



function bool IsTargetDead()
{
	if (Pawn(Enemy) != None)
		return ((Enemy == None) || Pawn(Enemy).IsDead());
	else
		return (Enemy == None);
}

function bool SetEnemy( Actor newEnemy )
{
	if ( newEnemy != Enemy )
	{
		Enemy = newEnemy;
		return true;
	}

	return false;
}

function int GetNumberOfNearbyInfantryTargets(gbxPawn Target)
{
	local int i;
	local float distance;
	local int num_found;

	num_found = 0;

	for (i = 0; i < TargetQueue.Length; i++)
	{
		if ((TargetQueue[i].Target != Target) && (TargetQueue[i].Target.IsA('Infantry')))
		{
			distance = VSize(TargetQueue[i].Target.Location - Target.Location);

			if (distance <= NearbyInfantryTargetDistance)
			{
				num_found++;
			}
		}
	}

	return num_found;
}

event AdjustTargetPriority(int index)
{
	// Allow the UnrealScript class to adjust the priority of the Target AFTER all
	// the native code calculations are done.  This allows the script code to
	// adjust the priority up or down based on other factors that are specific to
	// each unique class of TankGunController.
}

function ReassignTargets()
{
	// Allow the UnrealScript class to reassign targets from one gun controller to
	// another gun controller on the same tank.  This allows specific targets to be
	// assigned to specific types of guns (machine guns vs. main gun cannon).
}

function AnnounceTargetPriorities()
{
	local int i;
	local UnitControllerAI UnitConAI;

	if ( MyTank.MyUnit != None )
	{
		UnitConAI = UnitControllerAI(MyTank.MyUnit.MyUnitController);
	}

	for( i = 0; i < TargetQueue.Length; ++i )
	{
		if ( UnitConAI != None )
		{
			UnitConAI.UnitMemberUpdatedTarget( TargetQueue[ i ].Target );
		}
	}
}

function AddTarget( gbxPawn newTarget )
{
	local TankTargetInfo newTargetInfo;
	local int ndxTarget;
	local PerceptionPawnAddedTarget percep;

//	Log( name $ ".(TankGunController-"$MyTank.name$").AddTarget( " $ newTarget.name $ " )", 'Tank' );

	if( newTarget == None )
		return;

	newTargetInfo.Target = newTarget;

	// Is this target already in the queue?
	ndxTarget = FindTargetInQueue( newTarget );

	if( ndxTarget < 0 )
	{
		Log( name $ ".(TankGunController-"$MyTank.name$").AddTarget( " $ newTarget.name $ " ) - adding new target", 'Tank' );

		if ((MyTank != None) && (MyTank.CommanderPawn != None))
		{
			// make sure the tank commander pawn knows about the enemy...
			MyTank.CommanderPawn.SeeEnemy();
		}

		// Add the new target to the end of the list.
		TargetQueue.Length = TargetQueue.Length + 1;
		TargetQueue[ TargetQueue.Length - 1 ] = newTargetInfo;

		ndxTarget = TargetQueue.Length - 1;

		TargetQueue[ndxTarget].bIgnored = 0;
		TargetQueue[ndxTarget].bHasSetFirstHiddenLocation = 0;
		TargetQueue[ndxTarget].bUseCannon = 0;
		TargetQueue[ndxTarget].bHasDonePurposefulMiss = 0;
		TargetQueue[ndxTarget].bIsHardTarget = 0;  // assume false until known otherwise
		if (newTarget.IsA('Tank'))
		{
			TargetQueue[ndxTarget].bIsHardTarget = 1;
		}
		else if (gbxWeapon(newTarget.Weapon) != None)
		{
			if (gbxWeapon(newTarget.Weapon).bDamagesVehicles)
			{
				TargetQueue[ndxTarget].bIsHardTarget = 1;
			}
		}
		TargetQueue[ndxTarget].PurposefulMissTimeStarted = 0.0f;

		SetContactedTarget(ndxTarget);

		bTargetQueueNeedsSort = true;

		// Alert my friends about this target.
		percep = new( Level.Outer ) class'PerceptionPawnAddedTarget';
		percep.Target = newTarget;

		PostGBXMessage( percep );
	}
	else
	{
		// We already know about this target, but update our contact time for him in case he has been ignored.
		SetContactedTarget( ndxTarget );
	}
}

function RemoveTargetFromQueue( Actor aTarget )
{
	local int ndxTarget;

	ndxTarget = FindTargetInQueue( aTarget );

	if ( ndxTarget >= 0 )
	{
//		Log( name $ ".(TankGunController-"$MyTank.name$").RemoveTargetFromQueue( " $ aTarget.name $ " )", 'Tank' );
		TargetQueue.Remove( ndxTarget, 1 );
	}
}

function FindWorstThreats()
{
	local int i;

	// Scan the queue for the targets with the highest priority.

	WorstThreats.Remove( 0, WorstThreats.Length );

	for ( i = 0; i < TargetQueue.Length; i++ )
	{
		// Try to add this as a worst threat.
		AddWorstThreat( i );
	}

	ThreatLocations.Length = WorstThreats.Length;
	for ( i = 0; i < WorstThreats.Length; i++ )
	{
		ThreatLocations[ i ] = WorstThreats[ i ].Target.Location;
	}
}

function AddWorstThreat( int ndxTarget )
{
	local int i;

	// Don't add targets that are marked "ignore me."
	if ( TargetQueue[ ndxTarget ].bIgnored == 1 )
		return;

	// Find which worst threat this target is even worser than. (sic)
	for ( i = WorstThreats.Length - 1; i >= 0; i-- )
	{
		if( WorstThreats[ i ].TargetPriority > TargetQueue[ ndxTarget ].TargetPriority )
		{
			// This worst threat is worse than the target. If the target is to be added, it will
			// have to be added after this.
			break;
		}
	}

	i++;

	// Don't add this threat off the back end of the array's limit, but do add it if it's in the middle or if the array isn't too long yet.
	if( WorstThreats.Length < MAX_WORST_THREATS || i < ( WorstThreats.Length - 1 ))
	{
		WorstThreats.Insert( i, 1 );
		WorstThreats[ i ] = TargetQueue[ ndxTarget ];
	}

	// Truncate any extra threats so the array doesn't get too long.
	if( WorstThreats.Length > MAX_WORST_THREATS )
	{
		WorstThreats.Remove( MAX_WORST_THREATS, WorstThreats.Length - MAX_WORST_THREATS );
	}
}

event float GetExposureToTarget( Pawn aThreat )
{
	local Vector seeLoc, suppressLoc, failLoc;
	local int isHeadShot;

	if( aThreat == None || aThreat.IsDead() )
	{
		Log( name $ ".(TankGunController-"$MyTank.name$").GetExposureToTarget( " $ aThreat.name $ " )  ERROR: checked none or dead target.", 'Tank' );
		return 0.0;
	}

	if( !aThreat.Controller.CanSeeOrSuppress( MyTank, seeLoc, isHeadShot, suppressLoc, failLoc, 2 ))		// He should assume he is standing
	{
		return 0.0;
	}
	else if( VSize( seeLoc ) > 0.001 )
	{
		return 1.0;
	}
	else
	{
		// Suppression only.
		return 0.5;
	}
}

event float GetTargetExposureToMe( Pawn aThreat )
{
	return GetTargetExposureToTankNative( aThreat );
}

event vector GetGunControllerRotation()
{
	// this function should be overridden in the child classes...
	Log(name $ ".GetGunControllerRotation() - YOU FORGOT TO OVERRIDE THIS FUNCTION!!!");
	return vect(0,0,0);
}


//---------------------------------------------------------
//	GetUnitSkillModified
//---------------------------------------------------------
function int GetUnitSkillModifier( Unit theUnit )
{
	if (theUnit == None)
		return 0;

	switch ( theUnit.BaseSkillLevel )
	{
		case SKILL_Novice:
			return UnitSkillMod_Novice;
		case SKILL_Intermediate:
			return UnitSkillMod_Interm;
		case SKILL_Advanced:
			return UnitSkillMod_Advanced;
		case SKILL_Veteran:
			return UnitSkillMod_Veteran;
		case SKILL_Invincible:
			return UnitSkillMod_Invincible;
		default:
			return 0;
	}
}

//---------------------------------------------------------
//	FriendlyInTheWayFromLocation
//---------------------------------------------------------
function bool FriendlyInTheWayFromLocation( Vector FromLocation, optional out gbxPawn BlockingFriendly )
{
	local Vector EndTrace, GunVector, ToFriendly;
	local gbxPawn OneFriendly;
	local int index;
	local float Dist, DistToTarget, DotVal;

	EndTrace = Enemy.Location;

	GunVector = EndTrace - FromLocation;
	DistToTarget = VSizeIgnoreZ( GunVector );
	GunVector.Z = 0;
	GunVector = Normal( GunVector );

	// Compare the dot-product of the gun's aim direction with a vector to each
	// friendly in the map.  If the dot-product is sufficiently large ( near 1.0 ),
	// this means a friendly is in our cone of fire.
	if ((MyTank.MyUnit != None) && (MyTank.MyUnit.IsA('MultiplayerUnit')))
	{
		index = MyTank.GetNextTeammateByTeam( MultiplayerUnit(MyTank.MyUnit).Team, 0, OneFriendly );
	}
	else
	{
		index = MyTank.GetNextTeammateByTeam( MyTank.PawnTeam, 0, OneFriendly );
	}

	while( index != -1 )
	{
		if ((OneFriendly != MyTank) && !OneFriendly.IsDead() &&
			!OneFriendly.IsA('TankCommanderPawn') && !OneFriendly.IsA('TankCommanderPawnHitCylinder'))
		{
			Dist = VSizeIgnoreZ( OneFriendly.Location - FromLocation );

			// JMW tweaking this for situations I'm coming across in testing:
			if ( Dist < DistToTarget || 		// Friendly in between me and target.
				 Dist - DistToTarget < FFBufferDist	)	// Friendly beyond target; make sure he's *far* beyond the target.
			{
				ToFriendly = OneFriendly.Location - FromLocation;
				ToFriendly.Z = 0;
				ToFriendly = Normal( ToFriendly );

				DotVal = ToFriendly dot GunVector;
				if ( DotVal >= FFConeThresh )
				{
					BlockingFriendly = OneFriendly;
					return true;
				}
				else
				// For pawns that are especially close to the shooter, don't even allow it if
				// the angle to the friendly is less than 60 degrees.
				if ( DotVal >= 0.5 && Dist <= FFSuperCloseRadius )
				{
					BlockingFriendly = OneFriendly;
					return true;
				}
			}
		}

		if ((MyTank.MyUnit != None) && (MyTank.MyUnit.IsA('MultiplayerUnit')))
		{
			index = MyTank.GetNextTeammateByTeam( MultiplayerUnit(MyTank.MyUnit).Team, index, OneFriendly );
		}
		else
		{
			index = MyTank.GetNextTeammateByTeam( MyTank.PawnTeam, index, OneFriendly );
		}
	}

	BlockingFriendly = None;
	return false;
}

//---------------------------------------------------------
//	FriendlyInTheWay
//---------------------------------------------------------
function bool FriendlyInTheWay( optional out gbxPawn BlockingFriendly )
{
	return FriendlyInTheWayFromLocation( MyTank.Location, BlockingFriendly );
}

function bool HasClearShot(Vector StartLoc)
{
	local Vector EndLoc, HitLoc, HitNormal;
	local Actor HitActor;

	// If any level geometry or static meshes block this trace,
	// return false, otherwise return true;

	// Always check against the target's head instead of using the SeeLoc.
	// This avoids situations where the rifle is propped up on a wall and the
	// target is relatively close to the shooter, in which case a line check to the
	// target's torso would clip into the wall.
	if (Pawn(Enemy) != None)
		EndLoc = Enemy.Location + Pawn(Enemy).EyePosition();
	else
		EndLoc = Enemy.Location;

	HitActor = Trace( HitLoc, HitNormal, EndLoc, StartLoc, false );

	if ((HitActor == None) || (HitActor == Enemy))
		return true;
	else if (VSize( HitLoc - StartLoc ) >= 500)  // bullet would go at least 500 units?
		return true;

	return false;
}

//---------------------------------------------------------
//	ApproveShot
//---------------------------------------------------------
function bool ApproveShot( Vector StartLoc, Rotator AimRotator )
{
	local bool bApproved;
	local int IsHeadShot;
	local vector SuppressLoc, FailLoc;

	bApproved = ( !FriendlyInTheWay( BlockingFriendly ) && HasClearShot(StartLoc) );

	if (( bApproved ) && (Pawn(Enemy) != None))
	{
		// Do CSS() here as opposed to in AdjustAimNew() so that it doesn't get called too often
		MyTankController.CanSeeOrSuppress( Pawn(Enemy), SeeLoc, IsHeadShot, SuppressLoc, FailLoc );
	}

	return bApproved;
}

// Apply our final error value to the aim-rotator to determine
// where the shot will actually travel.
function ApplyAccuracy( out Rotator AimRotator, int FinalError )
{
	local Vector NewAimVect;
	local Rotator NewAimRot, NewAimRot2;

	// Use "polar coordinates" to determine the new aim rotator:
	// Pitch the input rotator upwards some random amount (always positive),
	// then roll the resulting rotator around some random amount (0 to 360 degrees).
	// The resulting vector will fall somewhere within a circle centered around the
	// starting rotator and having a radius of FinalError.
	//
	NewAimRot.Pitch += FRand() * FinalError;
	NewAimRot2.Roll = FRand() * 65535;

	NewAimVect = Vector( NewAimRot ) >> NewAimRot2;
	AimRotator = Rotator( NewAimVect >> AimRotator );	
}

//---------------------------------------------------------
//	DoDeadlock
//---------------------------------------------------------
function bool DoDeadlock( float DistToTarget )
{
	// Conditions for doing deadlock:
	// 1) Target is not a player pawn;
	// 2) Target is at a cover point;
	// 3) That cover point provides crouched protection from the shooter.
	// 4) Target is further away than a distance threshold;
	//
	// Results:
	// The shooter misses the target (but not by much!)

	local ActorLite TargetCoverPoint;

	if (Pawn(Enemy) != None)
	{
		if ( Pawn(Enemy).IsHumanControlled() )
		{
			return false;
		}
	}

	if (gbxPawn(Enemy) == None)
		return false;

	// (2) && (3)
	if ( gbxPawn(Enemy).IsCoveredFrom( MyTank.Location, TargetCoverPoint ) )
	{
		// (4)
		if ( DistToTarget >= MyTankController.CombatRadius_Deadlock )
		{
			return true;
		}
	}

	return false;
}

//---------------------------------------------------------
//	ShotHitsPawn
//---------------------------------------------------------
function bool ShotHitsPawn( Vector TargetPos, Vector StartPos, float Range )
{
	local Vector HitLoc, HitNormal, ShotDir;
	local Actor HitActor;

	ShotDir = Normal( TargetPos - StartPos );

	HitActor = Trace( HitLoc, HitNormal, StartPos + (Range * ShotDir), StartPos, true,,,,,, MyTank );

	if ( HitActor != None && HitActor.IsA('Pawn') )
	{
		return true;
	}
	else
		return false;
}

//---------------------------------------------------------
//	DoPurposefulMiss
//---------------------------------------------------------
function Rotator DoPurposefulMissBullet( Vector ProjStart, Vector TargetLoc, gbxPawn MissTarget, InstantFire MyInstantFire, optional out int bSkipDoTrace )
{
	local Vector ToTarget, TargetFacing, PerpVector, BestMissLoc, NextBestMissLoc;
	local bool bTargetFacingAway, bTargetFacingRight;
	local Rotator TempRot;

	ToTarget = Normal( TargetLoc - ProjStart );

	// Do a purposeful miss.  Here's the logic:
	// If we can only see the target's head, shoot to the right or left of the head.
	// If we can see the target's center-of-mass,
	// shoot at the ground in front of the target's feet.

	// Before we get started, mark this bullet as a "purposeful miss" bullet,
	// which prevents it from causing any damage, should something go wrong and this bullet actually hit someone.
	if (MyInstantFire != None)
		MyInstantFire.SetNoDamageThisBullet();

	// First, find what direction the target is facing.
	if (Pawn(Enemy) != None)
	{
		if (Pawn(Enemy).IsHumanControlled())
		{
			TempRot = Enemy.Rotation;
			TempRot.Pitch = 0;
			TargetFacing = Vector( TempRot );
			PerpVector = ToTarget cross Vect(0,0,1);

			if ( TargetFacing dot Normal( ToTarget ) > 0 )
				bTargetFacingAway = true;
			if ( TargetFacing dot PerpVector > 0 )
				bTargetFacingRight = true;
		}
		else
		{
			if (Rand(2) == 0)
				bTargetFacingRight = true;
			else
				bTargetFacingRight = false;
		}
	}

	// Get the "fall back" miss location, in case the ideal miss location is unusable.
	NextBestMissLoc = Enemy.Location;
	if (Pawn(Enemy) != None)
		NextBestMissLoc.Z += (Pawn(Enemy).BaseEyeHeight + 25.0);

	if ( bTargetFacingRight )
		BestMissLoc = TargetLoc + 100.0 * PerpVector;
	else
		BestMissLoc = TargetLoc - 100.0 * PerpVector;

	// Adjust the miss-location upward/downward randomly.
	if ( Rand(2) == 0 )
		BestMissLoc.Z -= Rand(100);
	else
		BestMissLoc.Z += Rand(100);

	// Adjust the miss-location X and Y offset...
	BestMissLoc.X += (FRand() * 100.0) - 50.0;  // offset +/- 50.0 units
	BestMissLoc.Y += (FRand() * 100.0) - 50.0;  // offset +/- 50.0 units

	// Do a last-minute muzzle check on the ideal miss location.
	if ( !ShotHitsPawn( BestMissLoc, ProjStart, MyInstantFire.MaxRange() ) )
	{
		return Rotator( BestMissLoc - ProjStart );
	}
	else
	if ( !ShotHitsPawn( NextBestMissLoc, ProjStart, MyInstantFire.MaxRange() ) )
	{
		return Rotator( NextBestMissLoc - ProjStart );
	}
	else
	{
		// TBD: indicate to caller NOT to do damage.
		bSkipDoTrace = 1;
		return Rotator( NextBestMissLoc - ProjStart );
	}
}

function Rotator DeadlockPurposefulMissBullet( Vector ProjStart, Vector TargetLoc, gbxPawn MissTarget, InstantFire MyInstantFire, optional out int bSkipDoTrace )
{
	return DoPurposefulMissBullet( ProjStart, TargetLoc, MissTarget, MyInstantFire, bSkipDoTrace );
}

function Rotator IntendedTargetPurposefulMissBullet( Vector ProjStart, Vector TargetLoc, gbxPawn MissTarget, InstantFire MyInstantFire, optional out int bSkipDoTrace )
{
	return DoPurposefulMissBullet( ProjStart, TargetLoc, MissTarget, MyInstantFire, bSkipDoTrace );
}

function Rotator AdjustAimNewBullet( Ammunition Ammo, Vector ProjStart, Rotator AimRotator, InstantFire MyInstantFire, optional out int bSkipDoTrace )
{
	local float DistToTarget;
	local Vector HitLoc, HitNormal;
	local Actor HitActor;
	local rotator NewAimRotator;

	if ( bNoAccuracyAdjust )
		return AimRotator;

	if (Enemy == None)
		return AimRotator;

	DistToTarget = VSize( Enemy.Location - MyTank.Location );

	// Is this a deadlock situation or does the target have any "lucky chances?"
	// If so, miss the target on purpose.
	if ( (DistToTarget > BulletDoNoDamageRange) || DoDeadlock( DistToTarget ) )
	{
		if (gbxPawn(Enemy) != None)
		{
			NewAimRotator = DeadlockPurposefulMissBullet( ProjStart, Enemy.Location, gbxPawn(Enemy), MyInstantFire, bSkipDoTrace );
		}
	}
	else if ( DistToTarget > MyTankController.CombatRadius_Deadlock )
	{
		// No deadlock; no chances left; but make sure that the shot will hit its intended target!
		// If it hits anyone else, miss on purpose anyway!
		if (MyInstantFire != None)
		{
			HitActor = Trace( HitLoc, HitNormal, ProjStart + MyInstantFire.MaxRange() * Vector(AimRotator), ProjStart, true,,,,,, MyTank );
			if ( (HitActor != None) && (HitActor != Enemy) && HitActor.IsA( 'Infantry' ) )
			{
				if (gbxPawn(Enemy) != None)
				{
					NewAimRotator = IntendedTargetPurposefulMissBullet( ProjStart, Enemy.Location, gbxPawn(Enemy), MyInstantFire, bSkipDoTrace );
				}
			}
		}
	}

	// Inform the target that we shot at him (so he can timestamp his luck system).
	if ( gbxPawn(Enemy) != None )
		gbxPawn(Enemy).IShotAtYou( MyTank, false );

	// if adjusted aim is more than 15 degrees off from original aim, return original aim rotator...
	if (Vector(NewAimRotator) dot Vector(AimRotator) < 0.9659)
	{
		NewAimRotator = AimRotator;
	}

	return NewAimRotator;
}

function Rotator DoPurposefulMissTankShell( Vector ProjStart, Vector TargetLoc, gbxPawn MissTarget, InstantFire MyInstantFire, optional out int bSkipDoTrace )
{
	local float DistToTarget;
	local float percent;
	local vector VectToTarget;
	local vector VectEnemySide;
	local vector MissLocation;

	DistToTarget = VSize( Enemy.Location - MyTank.Location );

	if (DistToTarget < 800.0)  // are we VERY close to the target?
	{
		// Shoot way over the target's head.
		VectToTarget = ( TargetLoc + Vect(0,0,200.0) ) - MyTank.Location;
	}
	else
	{
		VectToTarget = Normal(TargetLoc - MyTank.Location);
		VectEnemySide = VectToTarget cross vect(0,0,1);

		percent = FRand();

		// randomly choose in front, to the left or to the right of target...
		if (percent < 0.2)
			MissLocation = TargetLoc - (VectToTarget * (400.0 + FRand() * 200.0));  // in front of target
		else if (percent < 0.6)
			MissLocation = TargetLoc + (VectEnemySide * (600.0 + FRand() * 400.0));  // to the side
		else
			MissLocation = TargetLoc - (VectEnemySide * (600.0 + FRand() * 400.0));  // to the other side

		// adjust randomly forward/backward
		MissLocation = MissLocation - (VectToTarget * (150.0 - FRand() * 300.0));

		// adjust Z location downward so that we're sure we hit the ground near target...
		MissLocation.Z -= MyTank.VehicleCollisionHeight * 2.0;

		VectToTarget = MissLocation - MyTank.Location;
	}

	return Rotator( VectToTarget );
}

function Rotator AdjustAimNewTankShell( Ammunition Ammo, Vector ProjStart, Rotator AimRotator, InstantFire MyInstantFire, optional out int bSkipDoTrace )
{
	local int index;

//	Log( name $ ".(TankGunController-"$MyTank.name$").AdjustAimNewTankShell()", 'Tank' );

	if ( bNoAccuracyAdjust )
		return AimRotator;

	if (Enemy == None)
		return AimRotator;

	index = FindTargetInQueue( Enemy );

	if (index < 0)
		return AimRotator;  // target not found in queue?, just return the given aim rotator

	// should we do a purposeful miss and not hit the target?...
	if (bDoesPurposefulMiss && (TargetQueue[index].bHasDonePurposefulMiss == 0))
	{
		AimRotator = DoPurposefulMissTankShell( ProjStart, Enemy.Location, gbxPawn(Enemy), MyInstantFire, bSkipDoTrace );

		TargetQueue[index].bHasDonePurposefulMiss = 1;  // we have now done a purposeful miss
	}
	else if ((TargetQueue[index].bIsHardTarget == 1) && (TargetQueue[index].PurposefulMissTimeExpires > Level.TimeSeconds))
	{
		AimRotator = DoPurposefulMissTankShell( ProjStart, Enemy.Location, gbxPawn(Enemy), MyInstantFire, bSkipDoTrace );
	}

	// Inform the target that we shot at him (so he can timestamp his luck system).
	if ( gbxPawn(Enemy) != None )
		gbxPawn(Enemy).IShotAtYou( MyTank, false );

	return AimRotator;
}

//---------------------------------------------------------
//	UpdateActualAttackLevels
//---------------------------------------------------------
function UpdateActualAttackLevels()
{
	local int i;

	for( i = 0; i < TargetQueue.Length; ++i )
	{
		TargetQueue[ i ].ActualAttackLevel = FClamp( TargetQueue[ i ].ActualAttackLevel - AttackLevelDecay, 0, 1 );
		TargetQueue[ i ].DistractionLevel = FClamp( TargetQueue[ i ].DistractionLevel - DistractionLevelDecay, 0, 1 );
	}
}

event SetContactedTarget(int ndxTarget)
{
//	Log(name $ ".SetContactedTarget() - ndxTarget = " $ ndxTarget $ "  time = " $ Level.TimeSeconds, 'Tank');

	if ( TargetQueue[ ndxTarget ].bIgnored != 0 )
	{
		// was being ignored, but not ignored anymore
		TargetQueue[ ndxTarget ].bIgnored = 0;

		MyTankController.SeeEnemy();  // a target has been seen
	}

	TargetQueue[ ndxTarget ].LastContactTime = Level.TimeSeconds;

	if (TargetQueue[ ndxTarget].Target != None)
		TargetQueue[ ndxTarget ].LastKnownLocation = TargetQueue[ ndxTarget ].Target.Location;
	else
		TargetQueue[ ndxTarget ].LastKnownLocation = vect(0,0,0);

	TargetQueue[ ndxTarget ].bHasSetFirstHiddenLocation = 0;

	MyTankController.SetContactedTarget();
}

function bool EnemiesAreRecentlyVisible()
{
	return !NoEnemiesVisibleForAWhile();
}

function bool NoEnemiesVisibleForAWhile()
{
	local int index;

	if (Enemy != None)
		return false;

	for (index = 0; index < TargetQueue.Length; index++)
	{
		// have we contacted (seen) a target in a little while?
		if (((TargetQueue[index].LastContactTime + TargetForgetTimeShort) > Level.TimeSeconds) &&
			(TargetQueue[index].bIgnored == 0))
			return false;  // someone is recently visible, return false
	}

	return true;
}

function gbxPawn GetHuntingEnemy(out vector LastKnownLocation, out vector FirstHiddenLocation)
{
	local gbxPawn BestHuntingEnemy;
	local float BestTargetPriority;
	local int index;

	BestHuntingEnemy = None;
	BestTargetPriority = -1.0;

	for (index = 0; index < TargetQueue.Length; index++)
	{
		// is this target being ignored?
		if (TargetQueue[index].bIgnored != 0)
		{
			if ((BestHuntingEnemy == None) || (TargetQueue[index].TargetPriority > BestTargetPriority))
			{
				BestHuntingEnemy = TargetQueue[index].Target;
				BestTargetPriority = TargetQueue[index].TargetPriority;
				LastKnownLocation = TargetQueue[index].LastKnownLocation;
				FirstHiddenLocation = TargetQueue[index].FirstHiddenLocation;
			}
		}
	}

	return BestHuntingEnemy;
}

defaultproperties
{
	bHidden=true
	bCollideWorld=false
	bCollideWhenPlacing=false

	TimerInterval=0.2

	PeripheralVision=0.0  // +/- 90 degrees (180 degrees total)
	PeripheralVisionWithCommander=0.0  // +/- 90 degrees (180 degrees total)
	PeripheralVisionWithoutCommander=0.5  // +/- 60 degrees (120 degrees total)

	ForceTargetSortInterval=0.2

	MaxTargetRange=10000.0

	TargetForgetDist=1000.0f
	TargetForgetTimeLong=15.0f
	TargetForgetTimeShort=10.0f
	DistractionForgetfulness=1.5f

	TargetPriorityScalarDistance			=0.5
	TargetPriorityScalarAttackLevel			=0.1
	TargetPriorityScalarWeaponRating		=0.1
	TargetPriorityScalarAlreadyTargetted	=0.1
	TargetPriorityScalarTargetExposureToMe	=0.6
	TargetPriorityScalarMyExposureToTarget	=0.4
	TargetPriorityScalarInAssignedUnit		=0.75
	TargetPriorityScalarHumanPlayer			=0.01
	TargetPriorityScalarViewRating			=2.0
	TargetPriorityScalarInAimingDirection	=0.8
	TargetPriorityScalarEnemyVehicle		=5.0

	AttackLevelDecay=0.03
	DistractionLevelDecay=0.1667	

	TargetRelegateCheckTime=1.0
	MaxImpactDistance=1000.0

	RelegationDuration=10.0
	NearbyInfantryTargetDistance=1000.0

	bDoesPurposefulMiss=true
	BulletDoNoDamageRange=2000.0
	MainGunDoNoDamageRange=3500.0

	TargetEvaluationIntervalFar=6.0
	TargetCSSIntervalMedium=3.0
	TargetRangeMedium=2.0
	TargetRangeFar=4.0

	UnitSkillMod_Novice=0
	UnitSkillMod_Interm=10
	UnitSkillMod_Advanced=20
	UnitSkillMod_Veteran=30
	UnitSkillMod_Invincible=30

	FFSuperCloseRadius=100.0
	FFConeThresh=0.974
	FFBufferDist=1500.0

	ReactionTimeMin=10.0
	ReactionTimeMax=12.0
	ReactionTimeMinEasy=10.0
	ReactionTimeMaxEasy=12.0
	ReactionTimeMinNormal=7.0
	ReactionTimeMaxNormal=8.0
	ReactionTimeMinHard=5.0
	ReactionTimeMaxHard=6.0
	ReactionTimeMinAuthentic=3.0
	ReactionTimeMaxAuthentic=4.0

	PurposefulMissTimeStart=45.0
	PurposefulMissTimeBonus=5.0
	PurposefulMissTimeMax=60.0
	PurposefulMissTimeStartEasy=45.0
	PurposefulMissTimeBonusEasy=5.0
	PurposefulMissTimeMaxEasy=60.0
	PurposefulMissTimeStartNormal=30.0
	PurposefulMissTimeBonusNormal=5.0
	PurposefulMissTimeMaxNormal=45.0
	PurposefulMissTimeStartHard=20.0
	PurposefulMissTimeBonusHard=5.0
	PurposefulMissTimeMaxHard=30.0
	PurposefulMissTimeStartAuthentic=15.0
	PurposefulMissTimeBonusAuthentic=5.0
	PurposefulMissTimeMaxAuthentic=20.0

	PurposefulMissRechargeDistance=400.0
}
