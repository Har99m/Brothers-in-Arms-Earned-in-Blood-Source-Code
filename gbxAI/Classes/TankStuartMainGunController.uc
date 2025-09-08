class TankStuartMainGunController extends TankGunController
	notplaceable;


var()	TankStuart				MyTankStuart;
var()	TankStuartController	MyTankStuartController;

// weapon targeting stuff...
var()	bool	bIsOnTarget;
var()	bool	bIsYawOnTarget;
var()	bool	bIsFiringBurst;		// are we firing a burst at a target?
var()	float	fBurstEndTime;		// time when this burst will end
var()	float	fBurstStartTime;	// time when next burst can start

var()	float	MinBurstLength;		// in seconds
var()	float	MaxBurstLength;		// in seconds
var()	float	MinPauseLength;		// in seconds
var()	float	MaxPauseLength;		// in seconds

var()	float	fEnemySpottedTime;	// when we first saw the enemy
var()	float	fEnemyNoneTime;		// time when enemy was last set to None
var()	float	fResetTurretTime;	// how long after enemy = none to reset turret back to facing fowards
var()	bool	bIsResettingTurret;
var()	bool	bIsPlayerOnTank;
var()	float	fCoaxGunFrustrationDelay;	// how long the coax gun tries firing at an enemy before switching to the main gun
var()	float 	fCoaxGunFrustrationTime;	// time at which the coax gun becomes frustrated

var(Target)	float TargetPriorityScalarInfantryGroup;

var()	bool	bLogPriority;

var		int		AimErrorAIMain, AimErrorAICoax;


function Possess(Tank aPawn, TankController aController)
{
	Log( name $ ".(TankStuartMainGunController).Possess( " $ aPawn.name $ " " $ aController.name $ " )", 'Tank' );

	if (TankStuart(aPawn) == None)
	{
		Log(name $ ".Possess - aPawn (" $ aPawn.name $ ") is NOT a TankStuart!!!");
		return;
	}

	if (TankStuartController(aController) == None)
	{
		Log(name $ ".Possess - aController (" $ aController.name $ ") is NOT a TankStuartController!!!");
		return;
	}

	Super.Possess(aPawn, aController);

	MyTankStuart = TankStuart(aPawn);
	MyTankStuartController = TankStuartController(aController);

	fEnemyNoneTime = 0.0f;
	fEnemySpottedTime = -1.0f;  // enemy not spotted yet
	MyTankStuartController.fRotateToFaceCheckTime = -1.0f;

	bIsPlayerOnTank = false;
}

function Timer()
{
//	Log( name $ ".(TankStuartMainGunController).Timer()", 'Tank' );

	if (MyTankStuartController.bIsInScriptedMode)
	{
		Super.Timer();
		return;
	}

	PeripheralVision = PeripheralVisionWithoutCommander;  // default to vision without tank commander

	if (MyTankStuart != None)
	{
		if (MyTankStuart.bSpawnCommander)  // if tank was spawned without a commander, use same vision as if had a commander...
		{
			PeripheralVision = PeripheralVisionWithCommander;
		}
		else if ((MyTankStuart.CommanderPawn != None) && (MyTankStuart.CommanderPawn.Health > 0) && (!MyTankStuart.CommanderPawn.bHatchClosing))
		{
			PeripheralVision = PeripheralVisionWithCommander;
		}
	}

	Super.Timer();
}

function SeePawn( Pawn Seen )
{
	local Rotator TurretRotation;

//	Log( name $ ".(TankStuartMainGunController-"$MyTank.name$").SeePawn( " $ Seen.name $ " )", 'Tank' );

	if (MyTankController.bNoEnemies)
		return;  // don't target or shoot at any enemies

	if ( MyTankController.bNoTargetPlayer && Seen.IsPlayerPawn() )
		return;  // don't target or shoot at player

	TurretRotation.Pitch = MyTankStuart.Rotation.Pitch;
	TurretRotation.Yaw = (MyTankStuart.Rotation.Yaw - MyTankStuart.TurretYaw) & 65535;
	TurretRotation.Roll = 0;

	if (TankGunControllerCanSee(TurretRotation, Seen))
		ConsiderPossibleEnemy( Seen, true );
}

function HearNoise( float Loudness, Actor NoiseMaker )
{
//	Log( name $ ".(TankStuartMainGunController-"$MyTank.name$").HearNoise( " $ Loudness $ " " $ NoiseMaker.name $ " )", 'Tank' );

	if (MyTankController.bNoEnemies)
		return;  // don't target or shoot at any enemies

	if ( MyTankController.bNoTargetPlayer && Pawn(NoiseMaker).IsPlayerPawn() )
		return;  // don't target or shoot at player

	if( NoiseMaker.IsA( 'Pawn' ))
	{
		// TODO do uncertainty.

		ConsiderPossibleEnemy( Pawn( NoiseMaker ), true );
	}
}

function ConsiderPossibleEnemy( Pawn possibleEnemy, bool bAddToOtherGunController )
{
	Super.ConsiderPossibleEnemy(possibleEnemy, bAddToOtherGunController);

	// make sure the other gun on this tank knows about this possible enemy...
	if ((MyTankStuartController.MyBowGunController != None) && (bAddToOtherGunController))
	{
		MyTankStuartController.MyBowGunController.ConsiderPossibleEnemy(possibleEnemy, false);
	}
}

function bool SetEnemy( Actor newEnemy )
{
	bIsOnTarget = false;
	return Super.SetEnemy( newEnemy );
}

function int FindTargetInBowGunQueue(gbxPawn Target)
{
	local int i;

	if (MyTankStuartController.MyBowGunController == None)
		return -1;

	for (i = 0; i < MyTankStuartController.MyBowGunController.TargetQueue.Length; i++)
	{
		if (MyTankStuartController.MyBowGunController.TargetQueue[i].Target == Target)
			return i;
	}

	return -1;  // not found
}

event AdjustTargetPriority(int index)
{
	local gbxPawn Target;
	local float priority, weights, delta_priority;
	local vector vDir, vForward;
	local rotator MainGunRot;
	local float dotTheta;
	local int NearbyTargets;
	local vector BowGunBoneLoc;

	Target = TargetQueue[index].Target;

	// recalculate the priority and weights from the native CalculateTargetPriority() function...
	priority = TargetQueue[index].TargetPriority * TargetQueue[index].TargetTotalWeight;
	weights = TargetQueue[index].TargetTotalWeight;

	// give higher priority to targets that are in the direction that the gun is already facing...
	vDir = Normal(Target.Location - MyTankStuart.Location);
	MainGunRot.Pitch = (MyTankStuart.Rotation.Pitch + MyTankStuart.MainGunPitch) & 65535;
	MainGunRot.Yaw = (MyTankStuart.Rotation.Yaw - MyTankStuart.TurretYaw) & 65535;
	MainGunRot.Roll = 0;
	vForward = Vector(MainGunRot);

	dotTheta = (vDir dot vForward);  // 1.0 to -1.0
	dotTheta = (dotTheta / 2.0) + 0.5;  // 1.0 to 0.0

	delta_priority = dotTheta * TargetPriorityScalarInAimingDirection;
	if (bLogPriority)
		Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " - InAimingDirection priority = " $ delta_priority, 'Tank');
	priority += delta_priority;
	weights += TargetPriorityScalarInAimingDirection;

	// check what type of target this is (or what type of weapon the target is carrying)...

	if (Target.IsA('gbxSVehicle'))  // is this target a vehicle?
	{
		// give higher priority to enemy vehicles (tanks, trucks, jeeps, etc)...
		delta_priority = TargetPriorityScalarEnemyVehicle;
		if (bLogPriority)
			Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " - EnemyVehicle priority = " $ delta_priority, 'Tank');
		priority += delta_priority;
		weights += TargetPriorityScalarEnemyVehicle;
		TargetQueue[index].bUseCannon = 1;  // use the cannon to fire at this/these target(s)
	}

//	if (Target.IsA('MachineGun'))
//	{
//		if (bLogPriority)
//			Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " is a manned machine gun", 'Tank');
//		TargetQueue[index].bUseCannon = 1;  // use the cannon to fire at this/these target(s)
//	}

//	if (Target.IsA('Infantry'))
//	{
//		// check what weapon this infantry soldier is carrying...
//		if (Target.Weapon.IsA('PatherFist'))
//		{
//			if (bLogPriority)
//				Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " is a soldier carrying an anti-tank weapon", 'Tank');
//			TargetQueue[index].bUseCannon = 1;  // use the cannon to fire at this/these target(s)
//		}
//	}

	if ((Target.IsA('Infantry')) && (MyTankStuartController.MyBowGunController != None))
	{
		// check to see if this infantry target is close to at least 2 other infantry targets...
		NearbyTargets = GetNumberOfNearbyInfantryTargets(Target);

		if (NearbyTargets >= 2)
		{
			// give higher priority to infantry targets that are in groups of 3 or more
			delta_priority = TargetPriorityScalarInfantryGroup;
			if (bLogPriority)
				Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " - InfantryGroup priority = " $ delta_priority, 'Tank');
			priority += delta_priority;
			weights += TargetPriorityScalarInfantryGroup;
			TargetQueue[index].bUseCannon = 1;  // use the cannon to fire at this/these target(s)
		}
		else  // otherwise, infantry target is close to no more than 1 other infantry target...
		{
			// check to see if this target is inside the BowGunTargetSelectionAngle for the bow gun...
			vDir = Normal(Target.Location - MyTankStuart.Location);
			vForward = Vector(MyTankStuart.Rotation);
			dotTheta = vDir dot vForward;

			if (dotTheta > MyTankStuartController.MyBowGunController.BowGunTargetSelectionAngle)
			{
				if (!MyTankStuartController.bIsNavigating)
				{
					// give lower priority to targets that are within the bow gun's selection angle
					delta_priority = dotTheta * (1.0 - MyTankStuartController.MyBowGunController.TargetPriorityScalarBowGunSelectionAngle);
					if (bLogPriority)
						Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " - BowGunSelectionAngle priority = " $ delta_priority, 'Tank');
					priority += delta_priority;
					weights += (1.0 - MyTankStuartController.MyBowGunController.TargetPriorityScalarBowGunSelectionAngle);
				}
				else
				{
					BowGunBoneLoc = MyTankStuart.GetBoneCoords( MyTankStuart.BowGunBoneName ).origin;

					vDir = Normal(Target.Location - BowGunBoneLoc);
					vForward = Vector(MyTankStuart.Rotation);

					dotTheta = cos((MyTankStuart.BowGunRotateMax / 180.0) * 3.14159);

					if ((vDir dot vForward) > dotTheta)
					{
						// give lower priority to targets that are within the bow gun's rotation angle
						delta_priority = dotTheta * (1.0 - MyTankStuartController.MyBowGunController.TargetPriorityScalarBowGunRotationAngle);
						if (bLogPriority)
							Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " - BowGunRotationAngle priority = " $ delta_priority, 'Tank');
						priority += delta_priority;
						weights += (1.0 - MyTankStuartController.MyBowGunController.TargetPriorityScalarBowGunRotationAngle);
					}
				}
			}
		}
	}

	priority = FClamp(priority, 0.0, priority);
	TargetQueue[index].TargetTotalWeight = weights;
	TargetQueue[index].TargetPriority = priority / weights;

	if (bLogPriority)
		Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " - final priority = " $ TargetQueue[index].TargetPriority, 'Tank');
}

function ReassignTargets()
{
	local int index;
	local float bestPriority;

	if (ndxEnemyInQueue < 0)  // no targets in queue?
		return;

	ndxEnemyInQueue = -1;
	bestPriority = 0.0f;

	for (index = 0; index < TargetQueue.Length; index++)
	{
		if (TargetQueue[index].RelegationTime > Level.TimeSeconds)
			continue;

		if ((ndxEnemyInQueue == -1) || (TargetQueue[index].TargetPriority > bestPriority))
		{
			ndxEnemyInQueue = index;
			bestPriority = TargetQueue[index].TargetPriority;
		}
	}
}

event vector GetGunControllerRotation()
{
	local Rotator TurretRotation;

	TurretRotation.Pitch = MyTankStuart.Rotation.Pitch + MyTankStuart.MainGunPitch;
	TurretRotation.Yaw = MyTankStuart.Rotation.Yaw - MyTankStuart.TurretYaw;
	TurretRotation.Roll = 0;

	return vector(TurretRotation);
}

function Tick( float deltaTime )
{
	local vector CoaxGunLoc;
	local rotator CoaxGunRot;
	local int IsHeadShot;
	local vector SuppressLoc, FailLoc;
	local bool bCanSeePawn, bHatchClosed;
	local vector TargetAimLoc;
	local vector aim_offset;
	local float ReactionTimeDelta;
	local float distance;
	local bool bOnTarget;

	Super.Tick( deltaTime );

	if (MyTankStuartController == None)
		return;

	if (MyTankStuart.WeapUSStuart30calMachineGun != None)
	{
		if (MyTankStuart.WeapUSStuart30calMachineGun.IsInUse() && !bIsPlayerOnTank)
		{
			bIsPlayerOnTank = true;

			bIsResettingTurret = true;
		}
	}

	if (bIsPlayerOnTank)
	{
		bIsPlayerOnTank = MyTankStuart.WeapUSStuart30calMachineGun.IsInUse() || MyTankStuart.IsPlayerOnTank();
	}

	if (Enemy == None)
	{
		if ((MyTankStuartController.MainGunTarget != None) ||
			(MyTankStuartController.CoaxGunTarget != None))
		{
			fEnemyNoneTime = Level.TimeSeconds;

			MyTankStuartController.MainGunTarget = None;
			MyTankStuartController.CoaxGunTarget = None;
			MyTankStuartController.bRotateToFaceEnemy = false;
			MyTankStuartController.EnemyRotateToFace = None;
			MyTankStuartController.fRotateToFaceCheckTime = -1.0f;
		}
	}
	else if ((!MyTankStuartController.bIsInScriptedMode) &&
			 (Enemy.IsA('gbxSVehicle') || ((ndxEnemyInQueue >= 0) && (TargetQueue[ndxEnemyInQueue].bUseCannon == 1))))
	{
		if ((fEnemySpottedTime < 0) || (MyTankStuartController.MainGunTarget != Enemy))
		{
			fEnemySpottedTime = Level.TimeSeconds;

			// have we NOT seen a target within the last 5 seconds?
			if (fGunReactionTime + 5.0 < Level.TimeSeconds)
			{
				// long reaction time, tank is not quite as aware...
				ReactionTimeDelta = ReactionTimeMax - ReactionTimeMin;
				fGunReactionTime = Level.TimeSeconds + ReactionTimeMin + (FRand() * ReactionTimeDelta);
			}
			else
			{
				// short reaction time, tank recently had an enemy and is more aware...
				fGunReactionTime = Level.TimeSeconds + 0.5 + (FRand() * 0.5f);
			}

			Log(name $ ".Tick() - MainGun Enemy " $ Enemy.name $ " spotted at " $ Level.TimeSeconds $ "  reaction time = " $ fGunReactionTime, 'Tank');

			MyTankStuartController.MainGunTarget = Enemy;
			MyTankStuartController.CoaxGunTarget = None;

			MyTankStuartController.fRotateToFaceCheckTime = Level.TimeSeconds;
		}
	}
	else
	{
		if ((!MyTankStuartController.bIsInScriptedMode) &&
			((fEnemySpottedTime < 0) || (MyTankStuartController.CoaxGunTarget != Enemy)))
		{
			fEnemySpottedTime = Level.TimeSeconds;

			// have we NOT seen a target within the last 5 seconds?
			if (fGunReactionTime + 5.0 < Level.TimeSeconds)
			{
				// long reaction time, tank is not quite as aware...
				ReactionTimeDelta = ReactionTimeMax - ReactionTimeMin;
				fGunReactionTime = Level.TimeSeconds + ReactionTimeMin + (FRand() * ReactionTimeDelta);
			}
			else
			{
				// short reaction time, tank recently had an enemy and is more aware...
				fGunReactionTime = Level.TimeSeconds + 0.5 + (FRand() * 0.5f);
			}

			fCoaxGunFrustrationTime = fGunReactionTime + fCoaxGunFrustrationDelay + (FRand() * 2.0);

			Log(name $ ".Tick() - CoaxGun Enemy " $ Enemy.name $ " spotted at " $ Level.TimeSeconds $ "  reaction time = " $ fGunReactionTime, 'Tank');

			MyTankStuartController.CoaxGunTarget = Enemy;
			MyTankStuartController.MainGunTarget = None;
			MyTankStuartController.bRotateToFaceEnemy = false;
			MyTankStuartController.EnemyRotateToFace = Enemy;
		}
	}

	// periodically, check to see if tank should stop here and rotate to face enemy (stronger armor at front of tank)...
	if ((MyTankStuartController.fRotateToFaceCheckTime >= 0.0) && (MyTankStuartController.fRotateToFaceCheckTime <= Level.TimeSeconds))
	{
		MyTankStuartController.fRotateToFaceCheckTime = Level.TimeSeconds + 2.0f;

		// do we currently have an enemy, are we not in scripted mode, and is this enemy a 'hard' target (something that damages tanks)?...
		if ((Enemy != None) && (!MyTankStuartController.bIsInScriptedMode) &&
			 ((ndxEnemyInQueue >= 0) && (TargetQueue[ndxEnemyInQueue].bIsHardTarget == 1)))
		{
			// is this enemy a Pawn in a Unit that I've been told to assault?
			if (Enemy.IsA('gbxPawn') && (gbxPawn(Enemy).MyUnit != None) &&
				(gbxPawn(Enemy).MyUnit == MyTank.MyUnit.AssignedTargetUnit) && UnitControllerAI(MyTank.MyUnit.MyUnitController).bAssaultThisTarget)
			{
				distance = VSize(MyTank.Location - Enemy.Location);
				if (distance <= UnitControllerAITank(MyTank.MyUnit.MyUnitController).IdealAssaultDistance)
				{
					// only stop and turn to face enemy if we are already inside the assault radius...
					MyTankStuartController.bRotateToFaceEnemy = true;
					MyTankStuartController.EnemyRotateToFace = Enemy;
				}
			}
			else
			{
				// else, for all other cases, rotate to face this enemy (when distance is less than RotateToFaceDistance)
				MyTankStuartController.bRotateToFaceEnemy = true;
				MyTankStuartController.EnemyRotateToFace = Enemy;
			}
		}
	}

	if ((MyTankStuartController.bRotateToFaceEnemy) && (MyTankStuartController.EnemyRotateToFace != None))
	{
		if (!MyTankStuartController.bIsInScriptedMode)
		{
			bCanSeePawn = MyTankController.CanSeeOrSuppress(Pawn(MyTankStuartController.MainGunTarget), SeeLoc, IsHeadShot, SuppressLoc, FailLoc);
		}
		else
		{
			bCanSeePawn = true;
			SeeLoc = MyTankStuartController.EnemyRotateToFace.Location;
		}

		// is main gun target visible?, if so, rotate front armor to face target...
		if ((bCanSeePawn) &&
			((SeeLoc.X != 0.0) && (SeeLoc.Y != 0.0) && (SeeLoc.Z != 0.0)))
		{
			// don't need to do this if navigating, the TankController navigation code will do this for us...
			if (!MyTankStuartController.bIsNavigating)
			{
				MyTankStuartController.RotateTowardTarget(MyTankStuartController.EnemyRotateToFace);
			}
		}
	}

	if (MyTankStuartController.MainGunTarget != None)
	{
		if (!bIsPlayerOnTank)
			bIsResettingTurret = false;

		if (fGunReactionTime < Level.TimeSeconds)
		{
			if (!MyTankStuartController.bIsInScriptedMode)
			{
				bCanSeePawn = MyTankController.CanSeeOrSuppress(Pawn(MyTankStuartController.MainGunTarget), SeeLoc, IsHeadShot, SuppressLoc, FailLoc);
			}
			else
			{
				bCanSeePawn = true;
				SeeLoc = MyTankStuartController.MainGunTarget.Location;
			}

			if (bCanSeePawn)
			{
				if (MyTankStuartController.MainGunTarget.IsA( 'Infantry' ))  // is target an infantry soldier?
				{
					// aim for the feet...
					aim_offset = vect(0,0,0);
					aim_offset.Z = MyTankStuartController.MainGunTarget.CollisionHeight;
					TargetAimLoc = SeeLoc - aim_offset;
				}
				else
				{
					// aim slightly below the center (Location) of target...
					aim_offset = vect(0,0,0);
					aim_offset.Z = MyTankStuartController.MainGunTarget.CollisionHeight / 2.0f;
					TargetAimLoc = SeeLoc - aim_offset;
				}

				if ((SeeLoc.X == 0.0) && (SeeLoc.Y == 0.0) && (SeeLoc.Z == 0.0))
				{
//					TargetAimLoc = SuppressLoc;
					TargetAimLoc = TargetQueue[ndxEnemyInQueue].LastKnownLocation;
				}

				TrackMainGunTarget(deltaTime, TargetAimLoc, false);  // track using the turret and the main gun

				if (!MyTankStuartController.bIsInScriptedMode)
				{
					bHatchClosed = true;  // assume true until known otherwise...
					if ((MyTankStuart != None) && (MyTankStuart.CommanderPawn != None) &&
						(MyTankStuart.CommanderPawn.Health > 0))
					{
						bHatchClosed = MyTankStuart.CommanderPawn.bHatchFullyClosed;
					}

					if (bIsPlayerOnTank)
						bOnTarget = bIsYawOnTarget;  // more forgiving if player is riding on tank
					else
						bOnTarget = bIsOnTarget;

					if ((bOnTarget) && (bHatchClosed) && (MyTankStuart.fMainGunReFireTime < Level.TimeSeconds))
					{
						MyTankStuart.fMainGunReFireTime = Level.TimeSeconds + MyTankStuart.fMainGunReFireDelay + (FRand() * 2.0);
	
						FireMainGun(false);
					}
					else if (bIsYawOnTarget)
					{
						distance = VSize(MyTankStuartController.MainGunTarget.Location - MyTankStuart.Location);
						if ((distance < MyTankStuart.VehicleCollisionRadius * 3.0) &&
							(bHatchClosed) && (MyTankStuart.fMainGunReFireTime < Level.TimeSeconds))
						{
							MyTankStuart.fMainGunReFireTime = Level.TimeSeconds + MyTankStuart.fMainGunReFireDelay + (FRand() * 2.0);
	
							FireMainGun(false);
						}
					}
				}
			}
		}
	}
	else if (MyTankStuartController.CoaxGunTarget != None)
	{
		if (!bIsPlayerOnTank)
			bIsResettingTurret = false;

		if (fGunReactionTime < Level.TimeSeconds)
		{
			bCanSeePawn = MyTankController.CanSeeOrSuppress(Pawn(MyTankStuartController.CoaxGunTarget), SeeLoc, IsHeadShot, SuppressLoc, FailLoc);

			if (bCanSeePawn)
			{
				TargetAimLoc = SeeLoc;

				if ((SeeLoc.X == 0.0) && (SeeLoc.Y == 0.0) && (SeeLoc.Z == 0.0))
				{
//					TargetAimLoc = SuppressLoc;
					TargetAimLoc = TargetQueue[ndxEnemyInQueue].LastKnownLocation;
				}

				TrackMainGunTarget(deltaTime, TargetAimLoc, true);  // track using the turret and coax machine gun
	
				// are we on target AND not firing a burst AND time to start a new burst?
				if ((bIsOnTarget) && (!bIsFiringBurst) && (fBurstStartTime < Level.TimeSeconds))
				{
					// is it time to switch to the main gun (is the coax gun "frustrated")?
					if ((fCoaxGunFrustrationTime) < Level.TimeSeconds)
					{
						bHatchClosed = true;  // assume true until known otherwise...
						if ((MyTankStuart != None) && (MyTankStuart.CommanderPawn != None) &&
							(MyTankStuart.CommanderPawn.Health > 0))
						{
							bHatchClosed = MyTankStuart.CommanderPawn.bHatchFullyClosed;
						}

						if ((bIsOnTarget) && (bHatchClosed) && (MyTankStuart.fMainGunReFireTime < Level.TimeSeconds))
						{
							MyTankStuart.fMainGunReFireTime = Level.TimeSeconds + MyTankStuart.fMainGunReFireDelay + (FRand() * 2.0);
	
							FireMainGun(false);
	
							// reset the coax gun frustration time...
							fCoaxGunFrustrationTime = Level.TimeSeconds + fCoaxGunFrustrationDelay + (FRand() * 2.0);

							// don't start firing the coax gun again for a little while after firing the main gun...
							fBurstStartTime = Level.TimeSeconds + MinPauseLength + FRand() * 1.0;
						}
					}
					else
					{
						CoaxGunLoc = MyTankStuart.GetTagCoords( MyTankStuart.CoaxGunMuzzleBoneName ).origin;

						CoaxGunRot.Pitch = MyTankStuart.Rotation.Pitch + MyTankStuart.MainGunPitch;
						CoaxGunRot.Yaw = MyTankStuart.Rotation.Yaw - MyTankStuart.TurretYaw;
						CoaxGunRot.Roll = 0;

						// see if we can shoot at what we're aiming at without hitting teammates...
						if (ApproveShot(CoaxGunLoc, CoaxGunRot))
						{
							bIsFiringBurst = true;
							MyTankStuart.CoaxGunSoundHandle = MyTankStuart.PlaySoundCue( MyTankStuart.CoaxGunFireLoopSound, SLOT_NONE, TransientSoundVolume,,,,false);
	
							fBurstEndTime = Level.TimeSeconds + MinBurstLength + (FRand() * (MaxBurstLength - MinBurstLength));
							fBurstStartTime = fBurstEndTime + MinPauseLength + (FRand() * (MaxPauseLength - MinPauseLength));
						}
						else
						{
							// try firing again after 0.5 - 2.5 seconds...
							fBurstStartTime = Level.TimeSeconds + 0.5 + (FRand() * 2.0);
						}
					}
				}
			}
		}
	}
	else
	{
		// no current target...
		bIsOnTarget = false;
		fEnemySpottedTime = -1.0f;

		// have we not seen an enemy in a while?
		if ((!bIsResettingTurret) && ((fEnemyNoneTime + fResetTurretTime) < Level.TimeSeconds) &&
			(!MyTankStuartController.bIsInScriptedMode) &&
			((MyTankStuart.TurretYaw != 0) || (MyTankStuart.MainGunPitch != 0)))
		{
			Log(name $ "(TankStuartMainGunController).Tick() - setting bIsResettingTurret = true", 'Tank');
			bIsResettingTurret = true;  // start rotating the turret back to the forwards position
		}
	}

	if (bIsResettingTurret)
	{
		bIsResettingTurret = ResetTurret(deltaTime);

		if (!bIsResettingTurret && MyTankStuart.WeapUSStuart30calMachineGun.bCameraIsPaused)
		{
			MyTankStuart.WeapUSStuart30calMachineGun.bCameraIsPaused = false;
			MyTankStuart.WeapUSStuart30calMachineGun.MountStartStamp = MyTankStuart.WeapUSStuart30calMachineGun.MountStartStamp +
						 (Level.TimeSeconds - MyTankStuart.WeapUSStuart30calMachineGun.CameraPausedTime);
			MyTankStuart.WeapUSStuart30calMachineGun.MyGunner.ResumeAnim();
		}
	}

	if (bIsFiringBurst)
	{
		bCanSeePawn = MyTankController.CanSeeOrSuppress(Pawn(MyTankStuartController.CoaxGunTarget), SeeLoc, IsHeadShot, SuppressLoc, FailLoc);

		if (bCanSeePawn)
		{
			TargetAimLoc = SeeLoc;

			if ((SeeLoc.X == 0.0) && (SeeLoc.Y == 0.0) && (SeeLoc.Z == 0.0))
			{
//				TargetAimLoc = SuppressLoc;
				TargetAimLoc = TargetQueue[ndxEnemyInQueue].LastKnownLocation;
			}

			TrackMainGunTarget(deltaTime, TargetAimLoc, true);  // track using the turret and coax machine gun
		}

		if (fBurstEndTime < Level.TimeSeconds)  // has the burst ended?
		{
			bIsFiringBurst = false;
			MyTankStuart.StopSound( MyTankStuart.CoaxGunSoundHandle );
			MyTankStuart.PlaySoundCue( MyTankStuart.CoaxGunFireOnceSound, SLOT_NONE, TransientSoundVolume,,,,false);
		}
		else
		{
			if (MyTankStuart.fCoaxGunReFireTime < Level.Timeseconds)
			{
				FireCoaxGun(false);
			}
		}
	}
}

function int GetNewRotation(int current, int desired, int rate)
{
	local int result;

	result = current & 65535;
	current = result;
	desired = desired & 65535;

	if (current > desired)
	{
		if (current - desired < 32768)
			result -= Min((current - desired), abs(rate));
		else
			result += Min((desired + 65536 - current), abs(rate));
	}
	else
	{
		if (desired - current < 32768)
			result += Min((desired - current), abs(rate));
		else
			result -= Min((current + 65536 - desired), abs(rate));
	}

	return (result & 65535);
}

function bool ResetTurret(float DeltaTime)
{
	local int WorldTurretYaw;
	local int WorldMainGunPitch;
	local float YawRate, PitchRate;
	local rotator TurretRot;
	local rotator MainGunRot;

	if (MyTankStuart == None)
		return false;

	// convert TurretYaw and MainGunPitch to world space...
	WorldTurretYaw = (MyTankStuart.Rotation.Yaw - MyTankStuart.TurretYaw) & 65535;
	WorldMainGunPitch = (MyTankStuart.Rotation.Pitch + MyTankStuart.MainGunPitch) & 65535;

	YawRate = (MyTankStuart.TurretRotationSpeed * DeltaTime / 360.0) * 65536;
	PitchRate = (MyTankStuart.MainGunRotationSpeed * DeltaTime / 360.0) * 65536;

	WorldTurretYaw = GetNewRotation(WorldTurretYaw, MyTankStuart.Rotation.Yaw, int(YawRate));
	WorldMainGunPitch = GetNewRotation(WorldMainGunPitch, MyTankStuart.Rotation.Pitch, int(PitchRate));

	// convert TurretYaw and MainGunPitch back to local space...
	MyTankStuart.TurretYaw = (MyTankStuart.Rotation.Yaw - WorldTurretYaw) & 65535;
	MyTankStuart.MainGunPitch = (WorldMainGunPitch - MyTankStuart.Rotation.Pitch) & 65535;

	TurretRot.Pitch = 0;
	TurretRot.Yaw = MyTankStuart.TurretYaw;
	TurretRot.Roll = 0;

	MyTankStuart.SetBoneRotation(MyTankStuart.TurretBoneName, TurretRot, 0, 1.0);

	MainGunRot.Pitch = 0;
	MainGunRot.Yaw = 0;
	MainGunRot.Roll = MyTankStuart.MainGunPitch;

	MyTankStuart.SetBoneRotation(MyTankStuart.MainGunBoneName, MainGunRot, 0, 1.0);

	if ((MyTankStuart.TurretYaw == 0) && (MyTankStuart.MainGunPitch == 0))
	{
		Log(name $ "(TankStuartMainGunController).ResetTurret() - rotation done, returning false", 'Tank');
		return false;  // finished rotating
	}

	return true;
}

function TrackMainGunTarget(float DeltaTime, vector TargetAimLoc, bool bUseCoax)
{
	local int WorldTurretYaw;
	local int WorldMainGunPitch;
	local vector MainGunBoneLoc, CoaxGunBoneLoc;
	local rotator RotToTarget;
	local float YawRate, PitchRate;
	local int MaxPitchUp, MaxPitchDown;
	local rotator TurretRot;
	local rotator MainGunRot;
	local int PitchDiff, YawDiff;

	if (MyTankStuart == None)
		return;

	// convert TurretYaw and MainGunPitch to world space...
	WorldTurretYaw = (MyTankStuart.Rotation.Yaw - MyTankStuart.TurretYaw) & 65535;
	WorldMainGunPitch = (MyTankStuart.Rotation.Pitch + MyTankStuart.MainGunPitch) & 65535;

	if (!bUseCoax)
	{
		MainGunBoneLoc = MyTankStuart.GetBoneCoords( MyTankStuart.MainGunBoneName ).origin;
		RotToTarget = rotator(TargetAimLoc - MainGunBoneLoc);
	}
	else
	{
		CoaxGunBoneLoc = MyTankStuart.GetTagCoords( MyTankStuart.CoaxGunBoneName ).origin;
		RotToTarget = rotator(TargetAimLoc - CoaxGunBoneLoc);
	}

	if (bIsPlayerOnTank)
		YawRate = 0;
	else
		YawRate = (MyTankStuart.TurretRotationSpeed * DeltaTime / 360.0) * 65536;

	PitchRate = (MyTankStuart.MainGunRotationSpeed * DeltaTime / 360.0) * 65536;

	WorldTurretYaw = GetNewRotation(WorldTurretYaw, RotToTarget.Yaw, int(YawRate));
	WorldMainGunPitch = GetNewRotation(WorldMainGunPitch, RotToTarget.Pitch, int(PitchRate));

	PitchDiff = abs((WorldMainGunPitch & 65535) - (RotToTarget.Pitch & 65535));
	if (PitchDiff > 32768)
		PitchDiff = 65536 - PitchDiff;

	YawDiff = abs((WorldTurretYaw & 65535) - (RotToTarget.Yaw & 65535));
	if (YawDiff > 32768)
		YawDiff = 65536 - YawDiff;

	bIsOnTarget = false;  // assume not on target until known otherwise
	bIsYawOnTarget = false;

	// is the gun aimed close enough to the target?
	if ((YawDiff < 500) && (PitchDiff < 500))
	{
		bIsOnTarget = true;  // gun is "on target", start shooting
	}

	if (YawDiff < 800)
	{
		bIsYawOnTarget = true;
	}

	if (bIsPlayerOnTank)
	{
		// does the tank need to rotate to aim the main gun at the enemy?...
		if (YawDiff >= 500)
		{
			// request the tank to rotate towards the target...
			if (!bUseCoax)
				MyTankStuartController.RotateTowardTarget(MyTankStuartController.MainGunTarget, true);
			else
				MyTankStuartController.RotateTowardLocation(TargetAimLoc, true);
		}
	}

	// convert TurretYaw and MainGunPitch back to local space...
	MyTankStuart.TurretYaw = (MyTankStuart.Rotation.Yaw - WorldTurretYaw) & 65535;
	MyTankStuart.MainGunPitch = (WorldMainGunPitch - MyTankStuart.Rotation.Pitch) & 65535;

	MaxPitchUp = int((MyTankStuart.MainGunUpwardFireArc / 360.0) * 65536.0);
	MaxPitchDown = int((MyTankStuart.MainGunDownwardFireArc / 360.0) * 65536.0);

	if (MyTankStuart.MainGunPitch > 32767)
		MyTankStuart.MainGunPitch = MyTankStuart.MainGunPitch - 65536;

	MyTankStuart.MainGunPitch = Clamp(MyTankStuart.MainGunPitch, -MaxPitchDown, MaxPitchUp);

	// for cases where gun has reached max pitch up/down, fire if yaw is on target and pitch is within 10 degrees of target...
	if ((YawDiff < 500) && ((MyTankStuart.MainGunPitch == -MaxPitchDown) || (MyTankStuart.MainGunPitch == MaxPitchUp)) &&
		(PitchDiff < 1820))
	{
		bIsOnTarget = true;  // gun is "on target", start shooting
	}

	TurretRot.Pitch = 0;
	TurretRot.Yaw = MyTankStuart.TurretYaw;
	TurretRot.Roll = 0;

	MyTankStuart.SetBoneRotation(MyTankStuart.TurretBoneName, TurretRot, 0, 1.0);

	MainGunRot.Pitch = 0;
	MainGunRot.Yaw = 0;
	MainGunRot.Roll = MyTankStuart.MainGunPitch;

	MyTankStuart.SetBoneRotation(MyTankStuart.MainGunBoneName, MainGunRot, 0, 1.0);
}

function Rotator AdjustAimNewTankShell( Ammunition Ammo, Vector ProjStart, Rotator AimRotator, InstantFire MyInstantFire, optional out int bSkipDoTrace )
{
	local float DistToTarget;
	local int index;
	local bool bCheckNoDamage;

	// check if the enemy is not a tank...
	if ((Enemy != None) && (!Enemy.IsA('Tank')))
	{
		bCheckNoDamage = false; // assume false until known otherwise

		index = FindTargetInQueue( Enemy );

		// check if the enemy is a "hard" target (Pak36 gunner, Panzerfaust soldier, etc)...
		if ( (index >= 0) && (TargetQueue[index].bIsHardTarget == 1) )
			bCheckNoDamage = true;

		// check if the enemy is manning a machine gun...
		if ( !bCheckNoDamage && (gbxPawn(Enemy) != None) && (gbxPawn(Enemy).bIsManningTurret) )
			bCheckNoDamage = true;

		if (bCheckNoDamage)
		{
			DistToTarget = VSize( Enemy.Location - MyTank.Location );

			// Is this a deadlock situation?
			if ( DistToTarget > MainGunDoNoDamageRange )
			{
				MyTankStuart.MainGunFireMode.bIgnoreDamageThisBullet = true;
			}
		}
	}

	return Super.AdjustAimNewTankShell(Ammo, ProjStart, AimRotator, MyInstantFire, bSkipDoTrace);
}

function FireMainGun(bool bDoNoDamage)
{
	local vector MainGunLoc;
	local rotator MainGunRot;
	local vector RotX, RotY, RotZ;
	local int AimErrorLocal;
	local rotator AdjustedAim;
	local int bSkipDoTrace;
	local gbxTankShell TankShell;

	if (!bDoNoDamage)
		MyTankStuart.MainGunFireMode.bIgnoreDamageThisBullet = false;

	MainGunLoc = MyTankStuart.GetTagCoords( MyTankStuart.MainGunMuzzleBoneName ).origin;

	MainGunRot.Pitch = MyTankStuart.MainGunPitch;
	MainGunRot.Yaw = -MyTankStuart.TurretYaw;
	MainGunRot.Roll = 0;

	MainGunRot = MyTankStuart.Rotation + MainGunRot;

    GetAxes(MainGunRot,RotX,RotY,RotZ);

	MainGunLoc = MainGunLoc + MyTankStuart.MainGunEmitterOffset.X * RotX + MyTankStuart.MainGunEmitterOffset.Y * RotY + MyTankStuart.MainGunEmitterOffset.Z * RotZ;

	MainGunRot.Pitch = 0;  // ignore main gun pitch for main gun smoke and dust emitter
	MainGunRot.Yaw = -MyTankStuart.TurretYaw;
	MainGunRot.Roll = 0;

	MainGunRot = MyTankStuart.Rotation + MainGunRot;

	// spawn main gun smoke and dust emitter...
	spawn(MyTankStuart.MainGunSmokeEmitterClass, None,, MainGunLoc, MainGunRot);

	AimErrorLocal = AimErrorAIMain;

	AdjustedAim = MyTankStuart.AdjustAimMainGun();

	ApplyAccuracy( AdjustedAim, AimErrorLocal );

	AdjustedAim = AdjustAimNewTankShell(MyTankStuart.MainGunAmmo, MainGunLoc, AdjustedAim, MyTankStuart.MainGunFireMode, bSkipDoTrace);

	// spawn main gun muzzle flash emitter...
	spawn(MyTankStuart.MainGunFlashEmitterClass, None,, MainGunLoc, AdjustedAim);

	if (MyTankStuart.MainGunFireMode.bIgnoreDamageThisBullet)
	{
		Log(name $ ".FireMainGun - bIgnoreDamageThisBullet was True, doing no damage", 'Tank');
		bDoNoDamage = true;
	}

	TankShell = Spawn( class'gbxTankShell', MyTankStuart,, MainGunLoc, AdjustedAim );
	TankShell.Instigator = MyTankStuart;
	if (bDoNoDamage)
		TankShell.Damage = 0;

	MyTankStuart.PlaySoundCue( MyTankStuart.MainGunFireSound, SLOT_NONE, TransientSoundVolume,,,,false);

	MyTankStuart.PlayMainGunFiringAnim(MyTankStuart.TurretYaw);
}

function FireCoaxGun(bool bDoNoDamage)
{
	local vector CoaxGunLoc;
	local rotator CoaxGunRot;
	local vector RotX, RotY, RotZ;
	local int AimErrorLocal;
	local rotator AdjustedAim;
	local int bSkipDoTrace;
	local Emitter MuzzleFlash;

	if (MyTankStuart.CoaxGunFireMode != None)
	{
		MyTankStuart.fCoaxGunReFireTime = Level.TimeSeconds + MyTankStuart.fCoaxGunReFireDelay;

		CoaxGunLoc = MyTankStuart.GetTagCoords( MyTankStuart.CoaxGunMuzzleBoneName ).origin;

		CoaxGunRot.Pitch = MyTankStuart.Rotation.Pitch + MyTankStuart.MainGunPitch;
		CoaxGunRot.Yaw = MyTankStuart.Rotation.Yaw - MyTankStuart.TurretYaw;
		CoaxGunRot.Roll = 0;

	    GetAxes(CoaxGunRot,RotX,RotY,RotZ);

		CoaxGunLoc = CoaxGunLoc + MyTankStuart.CoaxGunEmitterOffset.X * RotX + MyTankStuart.CoaxGunEmitterOffset.Y * RotY + MyTankStuart.CoaxGunEmitterOffset.Z * RotZ;

		MyTankStuart.Owner.MakeNoise(1.0);

		AimErrorLocal = AimErrorAICoax;

		AdjustedAim = MyTankStuart.AdjustAimCoaxGun();

		ApplyAccuracy( AdjustedAim, AimErrorLocal );

		AdjustedAim = AdjustAimNewBullet(MyTankStuart.CoaxGunAmmo, CoaxGunLoc, AdjustedAim, MyTankStuart.CoaxGunFireMode, bSkipDoTrace);

		if (bDoNoDamage)
			MyTankStuart.CoaxGunFireMode.SetNoDamageThisBullet();

		MyTankStuart.CoaxGunFireMode.DoTrace(CoaxGunLoc, AdjustedAim);

		MyTankStuart.CoaxGunTracerCount++;

		if ( MyTankStuart.CoaxGunTracerCount >= MyTankStuart.CoaxGunTracerFrequency )
		{
			MyTankStuart.CoaxGunTracerCount = 0;

			// Emit a tracer
			if( (MyTankStuart.CoaxGunTracerEmitter != None) )
				MyTankStuart.CoaxGunTracerEmitter.TriggerEmitters( CoaxGunLoc, AdjustedAim );
		}

		MuzzleFlash = MyTankStuart.CoaxGunFireMode.GetMuzzleFlash();

		MuzzleFlash.SetLocation(CoaxGunLoc);
		MuzzleFlash.SetRotation(CoaxGunRot);

		if ( MuzzleFlash.IsA( 'gbxMuzzleFlash' ) )
			gbxMuzzleFlash(MuzzleFlash).ShowMuzzleFlash();
	}
}

defaultproperties
{
	PeripheralVisionWithCommander=-0.7071  // +/- 135 degrees (270 degrees total)
	PeripheralVisionWithoutCommander=0.0  // +/- 90 degrees (180 degrees total)

	bIsOnTarget=false
	bIsFiringBurst=false

	MinBurstLength=2.0
	MaxBurstLength=3.5
	MinPauseLength=1.0
	MaxPauseLength=2.0

	fResetTurretTime=5.0  // if no enemy, start resetting the turret after 5.0 seconds
	fCoaxGunFrustrationDelay=10.0

	TargetPriorityScalarInfantryGroup=0.8

	bLogPriority=false

	AimErrorAIMain=50
	AimErrorAICoax=300

	BulletDoNoDamageRange=5000.0

	bDoesPurposefulMiss=false

	TargetForgetTimeLong=30.0f
	TargetForgetTimeShort=15.0f

	ReactionTimeMin=0.2
	ReactionTimeMax=0.5
	ReactionTimeMinEasy=0.2
	ReactionTimeMaxEasy=0.5
	ReactionTimeMinNormal=0.2
	ReactionTimeMaxNormal=0.5
	ReactionTimeMinHard=0.5
	ReactionTimeMaxHard=1.0
	ReactionTimeMinAuthentic=2.0
	ReactionTimeMaxAuthentic=3.0

	PurposefulMissTimeStart=20.0
	PurposefulMissTimeBonus=5.0
	PurposefulMissTimeMax=30.0
	PurposefulMissTimeStartEasy=10.0
	PurposefulMissTimeBonusEasy=5.0
	PurposefulMissTimeMaxEasy=20.0
	PurposefulMissTimeStartNormal=15.0
	PurposefulMissTimeBonusNormal=5.0
	PurposefulMissTimeMaxNormal=20.0
	PurposefulMissTimeStartHard=20.0
	PurposefulMissTimeBonusHard=5.0
	PurposefulMissTimeMaxHard=30.0
	PurposefulMissTimeStartAuthentic=20.0
	PurposefulMissTimeBonusAuthentic=5.0
	PurposefulMissTimeMaxAuthentic=30.0
}
