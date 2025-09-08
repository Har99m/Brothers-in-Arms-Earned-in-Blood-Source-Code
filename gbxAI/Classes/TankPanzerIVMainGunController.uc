class TankPanzerIVMainGunController extends TankGunController
	notplaceable;


var()	TankPanzerIV			MyTankPanzerIV;
var()	TankPanzerIVController	MyTankPanzerIVController;

// weapon targeting stuff...
var()	bool	bIsOnTarget;
var()	bool	bIsYawOnTarget;

var()	float	fEnemySpottedTime;	// when we first saw the enemy
var()	float	fEnemyNoneTime;		// time when enemy was last set to None
var()	float	fResetTurretTime;	// how long after enemy = none to reset turret back to facing fowards
var()	bool	bIsResettingTurret;

var()	float	fMainGunFireDelay;	// short delay between "on target/ready to fire" and "fire gun"
var()	float	fMainGunFireTime;

var(Target)	float TargetPriorityScalarInfantryGroup;

var()	int		AimErrorAI;
var()	int		AimErrorAINormal;
var()	int		AimErrorAIBefuddled;

var()	bool	bLogPriority;


function Possess(Tank aPawn, TankController aController)
{
	Log( name $ ".(TankPanzerIVMainGunController).Possess( " $ aPawn.name $ " " $ aController.name $ " )", 'Tank' );

	if (TankPanzerIV(aPawn) == None)
	{
		Log(name $ ".Possess - aPawn (" $ aPawn.name $ ") is NOT a TankPanzerIV!!!");
		return;
	}

	if (TankPanzerIVController(aController) == None)
	{
		Log(name $ ".Possess - aController (" $ aController.name $ ") is NOT a TankPanzerIVController!!!");
		return;
	}

	Super.Possess(aPawn, aController);

	MyTankPanzerIV = TankPanzerIV(aPawn);
	MyTankPanzerIVController = TankPanzerIVController(aController);

	fEnemyNoneTime = 0.0f;
	fEnemySpottedTime = -1.0f;  // enemy not spotted yet
	fMainGunFireTime = -1.0f;
}

function Timer()
{
//	Log( name $ ".(TankPanzerIVMainGunController).Timer()", 'Tank' );

	if (MyTankPanzerIVController.bIsInScriptedMode)
	{
		Super.Timer();
		return;
	}

	PeripheralVision = PeripheralVisionWithoutCommander;  // default to vision without tank commander

	if (MyTankPanzerIV != None)
	{
		if (MyTankPanzerIV.bSpawnCommander)  // if tank was spawned without a commander, use same vision as if had a commander...
		{
			PeripheralVision = PeripheralVisionWithCommander;
		}
		else if ((MyTankPanzerIV.CommanderPawn != None) && (MyTankPanzerIV.CommanderPawn.Health > 0) && (!MyTankPanzerIV.CommanderPawn.bHatchClosing))
		{
			PeripheralVision = PeripheralVisionWithCommander;
		}
	}

	if ((MyTankPanzerIVController.BefuddledEndTime > 0.0) && (MyTankPanzerIVController.BefuddledEndTime < Level.TimeSeconds))
	{
		AimErrorAI = AimErrorAIBefuddled;
	}
	else
	{
		AimErrorAI = AimErrorAINormal;
	}

	Super.Timer();
}

function SeePawn( Pawn Seen )
{
	local Rotator TurretRotation;

//	Log( name $ ".(TankPanzerIVMainGunController-"$MyTank.name$").SeePawn( " $ Seen.name $ " )", 'Tank' );

	if (MyTankController.bNoEnemies)
		return;  // don't target or shoot at any enemies

	if ( MyTankController.bNoTargetPlayer && Seen.IsPlayerPawn() )
		return;  // don't target or shoot at player

	TurretRotation.Pitch = MyTankPanzerIV.Rotation.Pitch;
	TurretRotation.Yaw = (MyTankPanzerIV.Rotation.Yaw - MyTankPanzerIV.TurretYaw) & 65535;
	TurretRotation.Roll = 0;

	if (TankGunControllerCanSee(TurretRotation, Seen))
		ConsiderPossibleEnemy( Seen, true );
}

function HearNoise( float Loudness, Actor NoiseMaker )
{
//	Log( name $ ".(TankPanzerIVMainGunController-"$MyTank.name$").HearNoise( " $ Loudness $ " " $ NoiseMaker.name $ " )", 'Tank' );

	if (MyTankController.bNoEnemies)
		return;  // don't target or shoot at any enemies

	if ( MyTankController.bNoTargetPlayer && Pawn(NoiseMaker).IsPlayerPawn() )
		return;  // don't target or shoot at player

	if( NoiseMaker.IsA( 'Pawn' ))
	{
		// TODO do uncertainty.
		if ( MyTankController.bNoTargetPlayer && Pawn(NoiseMaker).IsPlayerPawn() )
			return;  // don't target or shoot at player

		ConsiderPossibleEnemy( Pawn( NoiseMaker ), true );
	}
}

function ConsiderPossibleEnemy( Pawn possibleEnemy, bool bAddToOtherGunController )
{
	Super.ConsiderPossibleEnemy(possibleEnemy, bAddToOtherGunController);

	// make sure the other gun on this tank knows about this possible enemy...
	if ((MyTankPanzerIVController.MyBowGunController != None) && (bAddToOtherGunController))
	{
		MyTankPanzerIVController.MyBowGunController.ConsiderPossibleEnemy(possibleEnemy, false);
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

	if (MyTankPanzerIVController.MyBowGunController == None)
		return -1;

	for (i = 0; i < MyTankPanzerIVController.MyBowGunController.TargetQueue.Length; i++)
	{
		if (MyTankPanzerIVController.MyBowGunController.TargetQueue[i].Target == Target)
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
	vDir = Normal(Target.Location - MyTankPanzerIV.Location);
	MainGunRot.Pitch = (MyTankPanzerIV.Rotation.Pitch + MyTankPanzerIV.MainGunPitch) & 65535;
	MainGunRot.Yaw = (MyTankPanzerIV.Rotation.Yaw - MyTankPanzerIV.TurretYaw) & 65535;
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
//		if (Target.Weapon.IsA('USBazooka'))
//		{
//			if (bLogPriority)
//				Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " is a soldier carrying an anti-tank weapon", 'Tank');
//			TargetQueue[index].bUseCannon = 1;  // use the cannon to fire at this/these target(s)
//		}
//	}

	if ((Target.IsA('Infantry')) && (MyTankPanzerIVController.MyBowGunController != None))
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
			vDir = Normal(Target.Location - MyTankPanzerIV.Location);
			vForward = Vector(MyTankPanzerIV.Rotation);
			dotTheta = vDir dot vForward;

			if (dotTheta > MyTankPanzerIVController.MyBowGunController.BowGunTargetSelectionAngle)
			{
				if (!MyTankPanzerIVController.bIsNavigating)
				{
					// give lower priority to targets that are within the bow gun's selection angle
					delta_priority = dotTheta * (1.0 - MyTankPanzerIVController.MyBowGunController.TargetPriorityScalarBowGunSelectionAngle);
					if (bLogPriority)
						Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " - BowGunSelectionAngle priority = " $ delta_priority, 'Tank');
					priority += delta_priority;
					weights += (1.0 - MyTankPanzerIVController.MyBowGunController.TargetPriorityScalarBowGunSelectionAngle);
				}
				else
				{
					BowGunBoneLoc = MyTankPanzerIV.GetBoneCoords( MyTankPanzerIV.BowGunBoneName ).origin;

					vDir = Normal(Target.Location - BowGunBoneLoc);
					vForward = Vector(MyTankPanzerIV.Rotation);

					dotTheta = cos((MyTankPanzerIV.BowGunRotateMax / 180.0) * 3.14159);

					if ((vDir dot vForward) > dotTheta)
					{
						// give lower priority to targets that are within the bow gun's rotation angle
						delta_priority = dotTheta * (1.0 - MyTankPanzerIVController.MyBowGunController.TargetPriorityScalarBowGunRotationAngle);
						if (bLogPriority)
							Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " - BowGunRotationAngle priority = " $ delta_priority, 'Tank');
						priority += delta_priority;
						weights += (1.0 - MyTankPanzerIVController.MyBowGunController.TargetPriorityScalarBowGunRotationAngle);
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

	TurretRotation.Pitch = MyTankPanzerIV.Rotation.Pitch + MyTankPanzerIV.MainGunPitch;
	TurretRotation.Yaw = MyTankPanzerIV.Rotation.Yaw - MyTankPanzerIV.TurretYaw;
	TurretRotation.Roll = 0;

	return vector(TurretRotation);
}

function Tick( float deltaTime )
{
	local int IsHeadShot;
	local vector SuppressLoc, FailLoc;
	local bool bCanSeePawn, bHatchClosed;
	local vector TargetAimLoc;
	local vector aim_offset;
	local float ReactionTimeDelta;
	local float distance;

	Super.Tick( deltaTime );

	if (MyTankPanzerIVController == None)
		return;

	if (Enemy == None)
	{
		if (MyTankPanzerIVController.MainGunTarget != None)
		{
			fEnemyNoneTime = Level.TimeSeconds;

			MyTankPanzerIVController.MainGunTarget = None;
			MyTankPanzerIVController.bRotateToFaceEnemy = false;
			MyTankPanzerIVController.EnemyRotateToFace = None;
		}
	}
	else
	{
		if ((!MyTankPanzerIVController.bIsInScriptedMode) &&
			((fEnemySpottedTime < 0) || (MyTankPanzerIVController.MainGunTarget != Enemy)))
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

			MyTankPanzerIVController.MainGunTarget = Enemy;

			// does the tank need to rotate it's front to face this enemy (armor stronger at front)?
			if (Enemy.IsA('gbxSVehicle'))
			{
				MyTankPanzerIVController.bRotateToFaceEnemy = true;
				MyTankPanzerIVController.EnemyRotateToFace = Enemy;
			}
			else
			{
				if (Enemy.IsA('gbxPawn') && (gbxPawn(Enemy).MyUnit != None) && (gbxPawn(Enemy).MyUnit == MyTank.MyUnit.AssignedTargetUnit))
				{
					MyTankPanzerIVController.bRotateToFaceEnemy = true;
					MyTankPanzerIVController.EnemyRotateToFace = Enemy;
				}
				else
				{
					MyTankPanzerIVController.bRotateToFaceEnemy = false;
					MyTankPanzerIVController.EnemyRotateToFace = None;
				}
			}
		}
	}

	if ((MyTankPanzerIVController.bRotateToFaceEnemy) && (MyTankPanzerIVController.EnemyRotateToFace != None))
	{
		if (!MyTankPanzerIVController.bIsInScriptedMode)
		{
			bCanSeePawn = MyTankController.CanSeeOrSuppress(Pawn(MyTankPanzerIVController.MainGunTarget), SeeLoc, IsHeadShot, SuppressLoc, FailLoc);
		}
		else
		{
			bCanSeePawn = true;
			SeeLoc = MyTankPanzerIVController.EnemyRotateToFace.Location;
		}

		// is main gun target visible?, if so, rotate front armor to face target...
		if ((bCanSeePawn) &&
			((SeeLoc.X != 0.0) && (SeeLoc.Y != 0.0) && (SeeLoc.Z != 0.0)))
		{
			// don't need to do this if navigating, the TankController navigation code will do this for us...
			if (!MyTankPanzerIVController.bIsNavigating)
			{
				MyTankPanzerIVController.RotateTowardTarget(MyTankPanzerIVController.EnemyRotateToFace);
			}
		}
	}

	if (MyTankPanzerIVController.MainGunTarget != None)
	{
		bIsResettingTurret = false;

		if ((fGunReactionTime < Level.TimeSeconds) &&
			(MyTankPanzerIVController.GetStateName() != 'Hunting') &&
			(MyTankPanzerIVController.GetStateName() != 'GrenadePlanted') &&
			(MyTankPanzerIVController.GetStateName() != 'Panicked'))
		{
			if (!MyTankPanzerIVController.bIsInScriptedMode)
			{
				bCanSeePawn = MyTankController.CanSeeOrSuppress(Pawn(MyTankPanzerIVController.MainGunTarget), SeeLoc, IsHeadShot, SuppressLoc, FailLoc);
			}
			else
			{
				bCanSeePawn = true;
				SeeLoc = MyTankPanzerIVController.MainGunTarget.Location;
			}

			if (bCanSeePawn)
			{
				if (MyTankPanzerIVController.MainGunTarget.IsA( 'Infantry' ))  // is target an infantry soldier?
				{
					// aim for the feet...
					aim_offset = vect(0,0,0);
					aim_offset.Z = MyTankPanzerIVController.MainGunTarget.CollisionHeight;
					TargetAimLoc = SeeLoc - aim_offset;
				}
				else
				{
					// aim slightly below the center (Location) of target...
					aim_offset = vect(0,0,0);
					aim_offset.Z = MyTankPanzerIVController.MainGunTarget.CollisionHeight / 2.0f;
					TargetAimLoc = SeeLoc - aim_offset;
				}

				if ((SeeLoc.X == 0.0) && (SeeLoc.Y == 0.0) && (SeeLoc.Z == 0.0))
				{
//					TargetAimLoc = SuppressLoc;
					TargetAimLoc = TargetQueue[ndxEnemyInQueue].LastKnownLocation;
				}

				TrackMainGunTarget(DeltaTime, TargetAimLoc);  // track using the turret and the main gun

				if ((bIsOnTarget) && (MyTankPanzerIV.fMainGunReFireTime < Level.TimeSeconds) && (fMainGunFireTime < 0))
				{
					fMainGunFireTime = Level.TimeSeconds + fMainGunFireDelay;
				}
				else if (bIsYawOnTarget)
				{
					distance = VSize(MyTankPanzerIVController.MainGunTarget.Location - MyTankPanzerIV.Location);
					if ((distance < MyTankPanzerIV.VehicleCollisionRadius * 3.0) &&
						(MyTankPanzerIV.fMainGunReFireTime < Level.TimeSeconds) && (fMainGunFireTime < 0))
					{
						fMainGunFireTime = Level.TimeSeconds + fMainGunFireDelay;
					}
				}
			}
			else
			{
				fMainGunFireTime = -1.0;  // can't see the enemy
			}

			if (!MyTankPanzerIVController.bIsInScriptedMode)
			{
				bHatchClosed = true;  // assume true until known otherwise...
				if ((MyTankPanzerIV != None) && (MyTankPanzerIV.CommanderPawn != None) &&
					(MyTankPanzerIV.CommanderPawn.Health > 0))
				{
					bHatchClosed = MyTankPanzerIV.CommanderPawn.bHatchFullyClosed;
				}

				// time to fire the main gun yet?
				if ((bHatchClosed) && (fMainGunFireTime > 0.0) && (fMainGunFireTime < Level.TimeSeconds))
				{
					MyTankPanzerIV.fMainGunReFireTime = Level.TimeSeconds + MyTankPanzerIV.fMainGunReFireDelay + (FRand() * 2.0);
	
					FireMainGun(false);

					fMainGunFireTime = -1.0;
				}
			}
		}
	}
	else
	{
		// no current target...
		bIsOnTarget = false;
		fEnemySpottedTime = -1.0f;
		fMainGunFireTime = -1.0;

		// have we not seen an enemy in a while?
		if ((!bIsResettingTurret) && ((fEnemyNoneTime + fResetTurretTime) < Level.TimeSeconds) &&
			(!MyTankPanzerIVController.bIsInScriptedMode) &&
			((MyTankPanzerIV.TurretYaw != 0) || (MyTankPanzerIV.MainGunPitch != 0)))
		{
			if ((MyTankPanzerIVController.GetStateName() != 'Hunting') &&
				(MyTankPanzerIVController.GetStateName() != 'GrenadePlanted') &&
				(MyTankPanzerIVController.GetStateName() != 'Panicked'))
			{
				Log(name $ "(TankPanzerIVMainGunController).Tick() - setting bIsResettingTurret = true", 'Tank');
				bIsResettingTurret = true;  // start rotating the turret back to the forwards position
			}
		}

		if (bIsResettingTurret)
			bIsResettingTurret = ResetTurret(DeltaTime);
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

	if (MyTankPanzerIV == None)
		return false;

	// convert TurretYaw and MainGunPitch to world space...
	WorldTurretYaw = (MyTankPanzerIV.Rotation.Yaw - MyTankPanzerIV.TurretYaw) & 65535;
	WorldMainGunPitch = (MyTankPanzerIV.Rotation.Pitch + MyTankPanzerIV.MainGunPitch) & 65535;

	YawRate = (MyTankPanzerIV.TurretRotationSpeed * DeltaTime / 360.0) * 65536;
	PitchRate = (MyTankPanzerIV.MainGunRotationSpeed * DeltaTime / 360.0) * 65536;

	WorldTurretYaw = GetNewRotation(WorldTurretYaw, MyTankPanzerIV.Rotation.Yaw, int(YawRate));
	WorldMainGunPitch = GetNewRotation(WorldMainGunPitch, MyTankPanzerIV.Rotation.Pitch, int(PitchRate));

	// convert TurretYaw and MainGunPitch back to local space...
	MyTankPanzerIV.TurretYaw = (MyTankPanzerIV.Rotation.Yaw - WorldTurretYaw) & 65535;
	MyTankPanzerIV.MainGunPitch = (WorldMainGunPitch - MyTankPanzerIV.Rotation.Pitch) & 65535;

	TurretRot.Pitch = 0;
	TurretRot.Yaw = MyTankPanzerIV.TurretYaw;
	TurretRot.Roll = 0;

	MyTankPanzerIV.SetBoneRotation(MyTankPanzerIV.TurretBoneName, TurretRot, 0, 1.0);

	MainGunRot.Pitch = 0;
	MainGunRot.Yaw = 0;
	MainGunRot.Roll = MyTankPanzerIV.MainGunPitch;

	MyTankPanzerIV.SetBoneRotation(MyTankPanzerIV.MainGunBoneName, MainGunRot, 0, 1.0);

	if ((MyTankPanzerIV.TurretYaw == 0) && (MyTankPanzerIV.MainGunPitch == 0))
	{
		Log(name $ "(TankPanzerIVMainGunController).ResetTurret() - rotation done, returning false", 'Tank');
		return false;  // finished rotating
	}

	return true;
}

function TrackMainGunTarget(float DeltaTime, vector TargetAimLoc)
{
	local int WorldTurretYaw;
	local int WorldMainGunPitch;
	local vector MainGunBoneLoc;
	local rotator RotToTarget;
	local float YawRate, PitchRate;
	local int MaxPitchUp, MaxPitchDown;
	local rotator TurretRot;
	local rotator MainGunRot;
	local int PitchDiff, YawDiff;

	if (MyTankPanzerIV == None)
		return;

	// convert TurretYaw and MainGunPitch to world space...
	WorldTurretYaw = (MyTankPanzerIV.Rotation.Yaw - MyTankPanzerIV.TurretYaw) & 65535;
	WorldMainGunPitch = (MyTankPanzerIV.Rotation.Pitch + MyTankPanzerIV.MainGunPitch) & 65535;

	MainGunBoneLoc = MyTankPanzerIV.GetBoneCoords( MyTankPanzerIV.MainGunBoneName ).origin;
	RotToTarget = rotator(TargetAimLoc - MainGunBoneLoc);

	YawRate = (MyTankPanzerIV.TurretRotationSpeed * DeltaTime / 360.0) * 65536;
	PitchRate = (MyTankPanzerIV.MainGunRotationSpeed * DeltaTime / 360.0) * 65536;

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

	if (YawDiff < 500)
	{
		bIsYawOnTarget = true;
	}

	// convert TurretYaw and MainGunPitch back to local space...
	MyTankPanzerIV.TurretYaw = (MyTankPanzerIV.Rotation.Yaw - WorldTurretYaw) & 65535;
	MyTankPanzerIV.MainGunPitch = (WorldMainGunPitch - MyTankPanzerIV.Rotation.Pitch) & 65535;

	MaxPitchUp = int((MyTankPanzerIV.MainGunUpwardFireArc / 360.0) * 65536.0);
	MaxPitchDown = int((MyTankPanzerIV.MainGunDownwardFireArc / 360.0) * 65536.0);

	if (MyTankPanzerIV.MainGunPitch > 32767)
		MyTankPanzerIV.MainGunPitch = MyTankPanzerIV.MainGunPitch - 65536;

	MyTankPanzerIV.MainGunPitch = Clamp(MyTankPanzerIV.MainGunPitch, -MaxPitchDown, MaxPitchUp);

	// for cases where gun has reached max pitch up/down, fire if yaw is on target and pitch is within 10 degrees of target...
	if ((YawDiff < 500) && ((MyTankPanzerIV.MainGunPitch == -MaxPitchDown) || (MyTankPanzerIV.MainGunPitch == MaxPitchUp)) &&
		(PitchDiff < 1820))
	{
		bIsOnTarget = true;  // gun is "on target", start shooting
	}

	TurretRot.Pitch = 0;
	TurretRot.Yaw = MyTankPanzerIV.TurretYaw;
	TurretRot.Roll = 0;

	MyTankPanzerIV.SetBoneRotation(MyTankPanzerIV.TurretBoneName, TurretRot, 0, 1.0);

	MainGunRot.Pitch = 0;
	MainGunRot.Yaw = 0;
	MainGunRot.Roll = MyTankPanzerIV.MainGunPitch;

	MyTankPanzerIV.SetBoneRotation(MyTankPanzerIV.MainGunBoneName, MainGunRot, 0, 1.0);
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
				MyTankPanzerIV.MainGunFireMode.bIgnoreDamageThisBullet = true;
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
		MyTankPanzerIV.MainGunFireMode.bIgnoreDamageThisBullet = false;

	MainGunLoc = MyTankPanzerIV.GetTagCoords( MyTankPanzerIV.MainGunMuzzleBoneName ).origin;

	MainGunRot.Pitch = MyTankPanzerIV.MainGunPitch;
	MainGunRot.Yaw = -MyTankPanzerIV.TurretYaw;
	MainGunRot.Roll = 0;

	MainGunRot = MyTankPanzerIV.Rotation + MainGunRot;

    GetAxes(MainGunRot,RotX,RotY,RotZ);

	MainGunLoc = MainGunLoc + MyTankPanzerIV.MainGunEmitterOffset.X * RotX + MyTankPanzerIV.MainGunEmitterOffset.Y * RotY + MyTankPanzerIV.MainGunEmitterOffset.Z * RotZ;

	MainGunRot.Pitch = 0;  // ignore main gun pitch for main gun smoke and dust emitter
	MainGunRot.Yaw = -MyTankPanzerIV.TurretYaw;
	MainGunRot.Roll = 0;

	MainGunRot = MyTankPanzerIV.Rotation + MainGunRot;

	// spawn main gun smoke and dust emitter...
	spawn(MyTankPanzerIV.MainGunSmokeEmitterClass, None,, MainGunLoc, MainGunRot);

	AimErrorLocal = AimErrorAI;

	AdjustedAim = MyTankPanzerIV.AdjustAimMainGun();

	ApplyAccuracy( AdjustedAim, AimErrorLocal );

	AdjustedAim = AdjustAimNewTankShell(MyTankPanzerIV.MainGunAmmo, MainGunLoc, AdjustedAim, MyTankPanzerIV.MainGunFireMode, bSkipDoTrace);

	// spawn main gun muzzle flash emitter...
	spawn(MyTankPanzerIV.MainGunFlashEmitterClass, None,, MainGunLoc, AdjustedAim);

	if (MyTankPanzerIV.MainGunFireMode.bIgnoreDamageThisBullet)
	{
		Log(name $ ".FireMainGun - bIgnoreDamageThisBullet was True, doing no damage", 'Tank');
		bDoNoDamage = true;
	}

	TankShell = Spawn( class'gbxTankShell', MyTankPanzerIV,, MainGunLoc, AdjustedAim );
	TankShell.Instigator = MyTankPanzerIV;

	if (bDoNoDamage)
		TankShell.Damage = 0.0f;

	MyTankPanzerIV.PlaySoundCue( MyTankPanzerIV.MainGunFireSound, SLOT_NONE, TransientSoundVolume,,,,false);

	MyTankPanzerIV.PlayMainGunFiringAnim(MyTankPanzerIV.TurretYaw);
}


defaultproperties
{
	TimerInterval=0.2

	PeripheralVisionWithCommander=-0.0  // +/- 90 degrees (180 degrees total)
	PeripheralVisionWithoutCommander=0.2588  // +/- 75 degrees (150 degrees total)

	bIsOnTarget=false

	fResetTurretTime=5.0  // if no enemy, start resetting the turret after 5.0 seconds
	fMainGunFireDelay=0.5  // how long to wait after main gun is "on target" before firing

	TargetPriorityScalarInfantryGroup=0.8

	bLogPriority=false

	AimErrorAI=400
	AimErrorAINormal=400
	AimErrorAIBefuddled=800

	ReactionTimeMin=4.0
	ReactionTimeMax=6.0
	ReactionTimeMinEasy=5.0
	ReactionTimeMaxEasy=7.0
	ReactionTimeMinNormal=4.0
	ReactionTimeMaxNormal=6.0
	ReactionTimeMinHard=3.0
	ReactionTimeMaxHard=4.0
	ReactionTimeMinAuthentic=2.0
	ReactionTimeMaxAuthentic=3.0

	PurposefulMissTimeStart=30.0
	PurposefulMissTimeBonus=5.0
	PurposefulMissTimeMax=45.0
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

	TargetForgetTimeLong=10.0f
	TargetForgetTimeShort=10.0f
}
