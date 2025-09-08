class TankMarderMainGunController extends TankGunController
	notplaceable;


var()	TankMarder			MyTankMarder;
var()	TankMarderController	MyTankMarderController;

// weapon targeting stuff...
var()	bool	bIsOnTarget;
var()	bool	bIsYawOnTarget;

var()	float	fEnemySpottedTime;	// when we first saw the enemy
var()	float	fEnemyNoneTime;		// time when enemy was last set to None
var()	float	fResetMainGunTime;	// how long after enemy = none to reset turret back to facing fowards
var()	bool	bIsResettingMainGun;

var()	float	fMainGunFireDelay;	// short delay between "on target/ready to fire" and "fire gun"
var()	float	fMainGunFireTime;

var(Target)	float TargetPriorityScalarInfantryGroup;

var()	int		AimErrorAI;
var()	int		AimErrorAINormal;
var()	int		AimErrorAIBefuddled;

var()	bool	bLogPriority;


function Possess(Tank aPawn, TankController aController)
{
	Log( name $ ".(TankMarderMainGunController).Possess( " $ aPawn.name $ " " $ aController.name $ " )", 'Tank' );

	if (TankMarder(aPawn) == None)
	{
		Log(name $ ".Possess - aPawn (" $ aPawn.name $ ") is NOT a TankMarder!!!");
		return;
	}

	if (TankMarderController(aController) == None)
	{
		Log(name $ ".Possess - aController (" $ aController.name $ ") is NOT a TankMarderController!!!");
		return;
	}

	Super.Possess(aPawn, aController);

	MyTankMarder = TankMarder(aPawn);
	MyTankMarderController = TankMarderController(aController);

	fEnemyNoneTime = 0.0f;
	fEnemySpottedTime = -1.0f;  // enemy not spotted yet
	fMainGunFireTime = -1.0f;
}

function Timer()
{
//	Log( name $ ".(TankMarderMainGunController).Timer()", 'Tank' );

	if (MyTankMarderController.bIsInScriptedMode)
	{
		Super.Timer();
		return;
	}

	PeripheralVision = PeripheralVisionWithoutCommander;  // default to vision without tank commander

	if (MyTankMarder != None)
	{
		if (!MyTankMarder.bSpawnCommander)  // if tank was spawned without a commander, use same vision as if had a commander...
		{
			PeripheralVision = PeripheralVisionWithCommander;
		}
		else if ((MyTankMarder.CommanderPawn != None) && (MyTankMarder.CommanderPawn.Health > 0))
		{
			PeripheralVision = PeripheralVisionWithCommander;
		}
	}

	if ((MyTankMarderController.BefuddledEndTime > 0.0) && (MyTankMarderController.BefuddledEndTime < Level.TimeSeconds))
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
	local Rotator GunRotation;

//	Log( name $ ".(TankMarderMainGunController-"$MyTank.name$").SeePawn( " $ Seen.name $ " )", 'Tank' );

	if (MyTankController.bNoEnemies)
		return;  // don't target or shoot at any enemies

	if ( MyTankController.bNoTargetPlayer && Seen.IsPlayerPawn() )
		return;  // don't target or shoot at player

	GunRotation.Pitch = MyTankMarder.Rotation.Pitch;
	GunRotation.Yaw = MyTankMarder.Rotation.Yaw;
	GunRotation.Roll = 0;

	if (TankGunControllerCanSee(GunRotation, Seen))
		ConsiderPossibleEnemy( Seen, true );
}

function HearNoise( float Loudness, Actor NoiseMaker )
{
//	Log( name $ ".(TankMarderMainGunController-"$MyTank.name$").HearNoise( " $ Loudness $ " " $ NoiseMaker.name $ " )", 'Tank' );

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

function bool SetEnemy( Actor newEnemy )
{
	bIsOnTarget = false;
	return Super.SetEnemy( newEnemy );
}

event AdjustTargetPriority(int index)
{
	local gbxPawn Target;
	local float priority, weights, delta_priority;
	local vector vDir, vForward;
	local rotator MainGunRot;
	local float dotTheta;
	local int NearbyTargets;

	Target = TargetQueue[index].Target;

	// recalculate the priority and weights from the native CalculateTargetPriority() function...
	priority = TargetQueue[index].TargetPriority * TargetQueue[index].TargetTotalWeight;
	weights = TargetQueue[index].TargetTotalWeight;

	// give higher priority to targets that are in the direction that the gun is already facing...
	vDir = Normal(Target.Location - MyTankMarder.Location);
	MainGunRot.Pitch = (MyTankMarder.Rotation.Pitch + MyTankMarder.MainGunPitch) & 65535;
	MainGunRot.Yaw = MyTankMarder.Rotation.Yaw & 65535;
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

	if (Target.IsA('Infantry'))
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
	local gbxPawn Target;
	local float bestPriority;

	if (ndxEnemyInQueue < 0)  // no targets in queue?
		return;

	for (index = 0; index < TargetQueue.Length; index++)
	{
		Target = TargetQueue[index].Target;
	}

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
	local Rotator GunRotation;

	GunRotation.Pitch = MyTankMarder.Rotation.Pitch + MyTankMarder.MainGunPitch;
	GunRotation.Yaw = MyTankMarder.Rotation.Yaw;
	GunRotation.Roll = 0;

	return vector(GunRotation);
}

function Tick( float deltaTime )
{
	local int IsHeadShot;
	local vector SuppressLoc, FailLoc;
	local bool bCanSeePawn;
	local vector TargetAimLoc;
	local vector aim_offset;
	local float ReactionTimeDelta;
	local float distance;

	Super.Tick( deltaTime );

	if (MyTankMarderController == None)
		return;

	if (Enemy == None)
	{
		if (MyTankMarderController.MainGunTarget != None)
		{
			fEnemyNoneTime = Level.TimeSeconds;

			MyTankMarderController.MainGunTarget = None;
			MyTankMarderController.bRotateToFaceEnemy = false;
			MyTankMarderController.EnemyRotateToFace = None;
		}
	}
	else
	{
		if ((!MyTankMarderController.bIsInScriptedMode) &&
			((fEnemySpottedTime < 0) || (MyTankMarderController.MainGunTarget != Enemy)))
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

			MyTankMarderController.MainGunTarget = Enemy;

			// does the tank need to rotate it's front to face this enemy (armor stronger at front)?
			if (Enemy.IsA('gbxSVehicle'))
			{
				MyTankMarderController.bRotateToFaceEnemy = true;
				MyTankMarderController.EnemyRotateToFace = Enemy;
			}
			else
			{
				MyTankMarderController.bRotateToFaceEnemy = false;
				MyTankMarderController.EnemyRotateToFace = None;
			}
		}
	}

	if ((MyTankMarderController.bRotateToFaceEnemy) && (MyTankMarderController.EnemyRotateToFace != None))
	{
		if (!MyTankMarderController.bIsInScriptedMode)
		{
			bCanSeePawn = MyTankController.CanSeeOrSuppress(Pawn(MyTankMarderController.MainGunTarget), SeeLoc, IsHeadShot, SuppressLoc, FailLoc);
		}
		else
		{
			bCanSeePawn = true;
			SeeLoc = MyTankMarderController.EnemyRotateToFace.Location;
		}

		// is main gun target visible?, if so, rotate front armor to face target...
		if ((bCanSeePawn) &&
			((SeeLoc.X != 0.0) && (SeeLoc.Y != 0.0) && (SeeLoc.Z != 0.0)))
		{
			// don't need to do this if navigating, the TankController navigation code will do this for us...
			if (!MyTankMarderController.bIsNavigating)
			{
				MyTankMarderController.RotateTowardTarget(MyTankMarderController.EnemyRotateToFace);
			}
		}
	}

	if (MyTankMarderController.MainGunTarget != None)
	{
		bIsResettingMainGun = false;

		if ((fGunReactionTime < Level.TimeSeconds) &&
			(MyTankMarderController.GetStateName() != 'Hunting') &&
			(MyTankMarderController.GetStateName() != 'GrenadePlanted') &&
			(MyTankMarderController.GetStateName() != 'Panicked'))
		{
			if (!MyTankMarderController.bIsInScriptedMode)
			{
				bCanSeePawn = MyTankController.CanSeeOrSuppress(Pawn(MyTankMarderController.MainGunTarget), SeeLoc, IsHeadShot, SuppressLoc, FailLoc);
			}
			else
			{
				bCanSeePawn = true;
				SeeLoc = MyTankMarderController.MainGunTarget.Location;
			}

			if (bCanSeePawn)
			{
				if (MyTankMarderController.MainGunTarget.IsA( 'Infantry' ))  // is target an infantry soldier?
				{
					// aim for the feet...
					aim_offset = vect(0,0,0);
					aim_offset.Z = MyTankMarderController.MainGunTarget.CollisionHeight;
					TargetAimLoc = SeeLoc - aim_offset;
				}
				else
				{
					// aim slightly below the center (Location) of target...
					aim_offset = vect(0,0,0);
					aim_offset.Z = MyTankMarderController.MainGunTarget.CollisionHeight / 2.0f;
					TargetAimLoc = SeeLoc - aim_offset;
				}

				if ((SeeLoc.X == 0.0) && (SeeLoc.Y == 0.0) && (SeeLoc.Z == 0.0))
				{
//					TargetAimLoc = SuppressLoc;
					TargetAimLoc = TargetQueue[ndxEnemyInQueue].LastKnownLocation;
				}

				TrackMainGunTarget(DeltaTime, TargetAimLoc, true);  // track using the main gun
	
				if ((bIsOnTarget) && (MyTankMarder.fMainGunReFireTime < Level.TimeSeconds) && (fMainGunFireTime < 0))
				{
					fMainGunFireTime = Level.TimeSeconds + fMainGunFireDelay;
				}
				else
				{
					distance = VSize(MyTankMarderController.MainGunTarget.Location - MyTankMarder.Location);
					if ((distance < MyTankMarder.VehicleCollisionRadius * 3.0) &&
						(MyTankMarder.fMainGunReFireTime < Level.TimeSeconds) && (fMainGunFireTime < 0))
					{
						fMainGunFireTime = Level.TimeSeconds + fMainGunFireDelay;
					}
				}
			}
			else
			{
				fMainGunFireTime = -1.0;  // can't see the 
			}

			if (!MyTankMarderController.bIsInScriptedMode)
			{
				// time to fire the main gun yet?
				if ((fMainGunFireTime > 0.0) && (fMainGunFireTime < Level.TimeSeconds))
				{
					MyTankMarder.fMainGunReFireTime = Level.TimeSeconds + MyTankMarder.fMainGunReFireDelay + (FRand() * 2.0);
	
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
		if ((!bIsResettingMainGun) && ((fEnemyNoneTime + fResetMainGunTime) < Level.TimeSeconds) &&
			(!MyTankMarderController.bIsInScriptedMode) &&
			(MyTankMarder.MainGunPitch != 0))
		{
			if ((MyTankMarderController.GetStateName() != 'Hunting') &&
				(MyTankMarderController.GetStateName() != 'GrenadePlanted') &&
				(MyTankMarderController.GetStateName() != 'Panicked'))
			{
				Log(name $ "(TankMarderMainGunController).Tick() - setting bIsResettingMainGun = true", 'Tank');
				bIsResettingMainGun = true;  // start rotating the turret back to the forwards position
			}
		}

		if (bIsResettingMainGun)
			bIsResettingMainGun = ResetMainGun(DeltaTime);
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

function bool ResetMainGun(float DeltaTime)
{
	local int WorldMainGunPitch;
	local float PitchRate;
	local rotator MainGunRot;

	if (MyTankMarder == None)
		return false;

	// convert TurretYaw and MainGunPitch to world space...
	WorldMainGunPitch = (MyTankMarder.Rotation.Pitch + MyTankMarder.MainGunPitch) & 65535;

	PitchRate = (MyTankMarder.MainGunRotationSpeed * DeltaTime / 360.0) * 65536;

	WorldMainGunPitch = GetNewRotation(WorldMainGunPitch, MyTankMarder.Rotation.Pitch, int(PitchRate));

	// convert MainGunPitch back to local space...
	MyTankMarder.MainGunPitch = (WorldMainGunPitch - MyTankMarder.Rotation.Pitch) & 65535;

	MainGunRot.Pitch = 0;
	MainGunRot.Yaw = MyTankMarder.MainGunPitch;
	MainGunRot.Roll = 0;

	MyTankMarder.SetBoneRotation(MyTankMarder.MainGunBoneName, MainGunRot, 0, 1.0);

	if (MyTankMarder.MainGunPitch == 0)
	{
		Log(name $ "(TankMarderMainGunController).ResetMainGun() - rotation done, returning false", 'Tank');
		return false;  // finished rotating
	}

	return true;
}

function TrackMainGunTarget(float DeltaTime, vector TargetAimLoc, optional bool bUseMainGunTarget)
{
	local int WorldMainGunPitch;
	local vector MainGunBoneLoc;
	local rotator RotToTarget;
	local float PitchRate;
	local int MaxPitchUp, MaxPitchDown;
	local rotator MainGunRot;
	local int PitchDiff, YawDiff;

	if (MyTankMarder == None)
		return;

	// convert MainGunPitch to world space...
	WorldMainGunPitch = (MyTankMarder.Rotation.Pitch + MyTankMarder.MainGunPitch) & 65535;

	MainGunBoneLoc = MyTankMarder.GetBoneCoords( MyTankMarder.MainGunBoneName ).origin;
	RotToTarget = rotator(TargetAimLoc - MainGunBoneLoc);

	PitchRate = (MyTankMarder.MainGunRotationSpeed * DeltaTime / 360.0) * 65536;

	WorldMainGunPitch = GetNewRotation(WorldMainGunPitch, RotToTarget.Pitch, int(PitchRate));

	PitchDiff = abs((WorldMainGunPitch & 65535) - (RotToTarget.Pitch & 65535));
	if (PitchDiff > 32768)
		PitchDiff = 65536 - PitchDiff;

	YawDiff = abs((MyTankMarder.Rotation.Yaw & 65535) - (RotToTarget.Yaw & 65535));
	if (YawDiff > 32768)
		YawDiff = 65536 - YawDiff;

	bIsOnTarget = false;  // assume not on target until known otherwise
	bIsYawOnTarget = false;

	// is the gun aimed close enough to the target?
	if ((YawDiff < 800) && (PitchDiff < 600))
	{
		bIsOnTarget = true;  // gun is "on target", start shooting
	}

	if (YawDiff < 800)
	{
		bIsYawOnTarget = true;
	}

	// does the tank need to rotate to aim the main gun at the enemy?...
	if (YawDiff >= 800)
	{
		if (!MyTankMarderController.bIsRotating)  // is the tank not currently rotating towards the target?
		{
			// request the tank to rotate towards the target...
			if (bUseMainGunTarget)
				MyTankMarderController.RotateTowardTarget(MyTankMarderController.MainGunTarget);
			else
				MyTankMarderController.RotateTowardLocation(TargetAimLoc);
		}
	}

	// convert MainGunPitch back to local space...
	MyTankMarder.MainGunPitch = (WorldMainGunPitch - MyTankMarder.Rotation.Pitch) & 65535;

	MaxPitchUp = int((MyTankMarder.MainGunUpwardFireArc / 360.0) * 65536.0);
	MaxPitchDown = int((MyTankMarder.MainGunDownwardFireArc / 360.0) * 65536.0);

	if (MyTankMarder.MainGunPitch > 32767)
		MyTankMarder.MainGunPitch = MyTankMarder.MainGunPitch - 65536;

	MyTankMarder.MainGunPitch = Clamp(MyTankMarder.MainGunPitch, -MaxPitchDown, MaxPitchUp);

	// for cases where gun has reached max pitch up/down, fire if yaw is on target and pitch is within 10 degrees of target...
	if ((YawDiff < 800) && ((MyTankMarder.MainGunPitch == -MaxPitchDown) || (MyTankMarder.MainGunPitch == MaxPitchUp)) &&
		(PitchDiff < 1820))
	{
		bIsOnTarget = true;  // gun is "on target", start shooting
	}

	MainGunRot.Pitch = 0;
	MainGunRot.Yaw = MyTankMarder.MainGunPitch;
	MainGunRot.Roll = 0;

	MyTankMarder.SetBoneRotation(MyTankMarder.MainGunBoneName, MainGunRot, 0, 1.0);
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
				MyTankMarder.MainGunFireMode.bIgnoreDamageThisBullet = true;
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
		MyTankMarder.MainGunFireMode.bIgnoreDamageThisBullet = false;

	MainGunLoc = MyTankMarder.GetTagCoords( MyTankMarder.MainGunMuzzleBoneName ).origin;

	MainGunRot.Pitch = MyTankMarder.MainGunPitch;
	MainGunRot.Yaw = 0;
	MainGunRot.Roll = 0;

	MainGunRot = MyTankMarder.Rotation + MainGunRot;

    GetAxes(MainGunRot,RotX,RotY,RotZ);

	MainGunLoc = MainGunLoc + MyTankMarder.MainGunEmitterOffset.X * RotX + MyTankMarder.MainGunEmitterOffset.Y * RotY + MyTankMarder.MainGunEmitterOffset.Z * RotZ;

	MainGunRot.Pitch = 0;  // ignore main gun pitch for main gun smoke and dust emitter
	MainGunRot.Yaw = 0;
	MainGunRot.Roll = 0;

	MainGunRot = MyTankMarder.Rotation + MainGunRot;

	// spawn main gun smoke and dust emitter...
	spawn(MyTankMarder.MainGunSmokeEmitterClass, None,, MainGunLoc, MainGunRot);

	AimErrorLocal = AimErrorAI;

	AdjustedAim = MyTankMarder.AdjustAimMainGun();

	ApplyAccuracy( AdjustedAim, AimErrorLocal );

	AdjustedAim = AdjustAimNewTankShell(MyTankMarder.MainGunAmmo, MainGunLoc, AdjustedAim, MyTankMarder.MainGunFireMode, bSkipDoTrace);

	// spawn main gun muzzle flash emitter...
	spawn(MyTankMarder.MainGunFlashEmitterClass, None,, MainGunLoc, AdjustedAim);

	if (MyTankMarder.MainGunFireMode.bIgnoreDamageThisBullet)
	{
		Log(name $ ".FireMainGun - bIgnoreDamageThisBullet was True, doing no damage", 'Tank');
		bDoNoDamage = true;
	}

	TankShell = Spawn( class'gbxTankShell', MyTankMarder,, MainGunLoc, AdjustedAim );
	TankShell.Instigator = MyTankMarder;

	if (bDoNoDamage)
		TankShell.Damage = 0.0f;

	MyTankMarder.PlaySoundCue( MyTankMarder.MainGunFireSound, SLOT_NONE, TransientSoundVolume,,,,false);

	MyTankMarder.PlayMainGunFiringAnim(0);
}


defaultproperties
{
	TimerInterval=0.2

	PeripheralVisionWithCommander=-0.0  // +/- 90 degrees (180 degrees total)
	PeripheralVisionWithoutCommander=0.2588  // +/- 75 degrees (150 degrees total)

	bIsOnTarget=false

	fResetMainGunTime=5.0  // if no enemy, start resetting the turret after 5.0 seconds
	fMainGunFireDelay=0.25  // how long to wait after main gun is "on target" before firing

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
