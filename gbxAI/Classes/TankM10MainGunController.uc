class TankM10MainGunController extends TankGunController
	notplaceable;


var()	TankM10_			MyTankM10_;
var()	TankM10Controller	MyTankM10Controller;

// weapon targeting stuff...
var()	bool	bIsOnTarget;
var()	bool	bIsYawOnTarget;

var()	float	fEnemySpottedTime;	// when we first saw the enemy
var()	float	fEnemyNoneTime;		// time when enemy was last set to None
var()	float	fResetTurretTime;	// how long after enemy = none to reset turret back to facing fowards
var()	bool	bIsResettingTurret;
var()	bool	bIsPlayerOnTank;

var(Target)	float TargetPriorityScalarInfantryGroup;

var()	bool	bLogPriority;

var		int		AimErrorAIMain, AimErrorAICoax;


function Possess(Tank aPawn, TankController aController)
{
	Log( name $ ".(TankM10MainGunController).Possess( " $ aPawn.name $ " " $ aController.name $ " )", 'Tank' );

	if (TankM10_(aPawn) == None)
	{
		Log(name $ ".Possess - aPawn (" $ aPawn.name $ ") is NOT a TankM10!!!");
		return;
	}

	if (TankM10Controller(aController) == None)
	{
		Log(name $ ".Possess - aController (" $ aController.name $ ") is NOT a TankM10Controller!!!");
		return;
	}

	Super.Possess(aPawn, aController);

	MyTankM10_ = TankM10_(aPawn);
	MyTankM10Controller = TankM10Controller(aController);

	fEnemyNoneTime = 0.0f;
	fEnemySpottedTime = -1.0f;  // enemy not spotted yet
	MyTankM10Controller.fRotateToFaceCheckTime = -1.0f;

	bIsPlayerOnTank = false;
}

function Timer()
{
//	Log( name $ ".(TankM10MainGunController).Timer()", 'Tank' );

	if (MyTankM10Controller.bIsInScriptedMode)
	{
		Super.Timer();
		return;
	}

	PeripheralVision = PeripheralVisionWithoutCommander;  // default to vision without tank commander

	if (MyTankM10_ != None)
	{
		if (!MyTankM10_.bSpawnCommander)  // if tank was spawned without a commander, use same vision as if had a commander...
		{
			PeripheralVision = PeripheralVisionWithCommander;
		}
		else if ((MyTankM10_.CommanderPawn != None) && (MyTankM10_.CommanderPawn.Health > 0) && (!MyTankM10_.CommanderPawn.bHatchClosing))
		{
			PeripheralVision = PeripheralVisionWithCommander;
		}
	}

	Super.Timer();
}

function SeePawn( Pawn Seen )
{
	local Rotator TurretRotation;

//	Log( name $ ".(TankM10MainGunController-"$MyTank.name$").SeePawn( " $ Seen.name $ " )", 'Tank' );

	if (MyTankController.bNoEnemies)
		return;  // don't target or shoot at any enemies

	if ( MyTankController.bNoTargetPlayer && Seen.IsPlayerPawn() )
		return;  // don't target or shoot at player

	TurretRotation.Pitch = MyTankM10_.Rotation.Pitch;
	TurretRotation.Yaw = (MyTankM10_.Rotation.Yaw - MyTankM10_.TurretYaw) & 65535;
	TurretRotation.Roll = 0;

	if (TankGunControllerCanSee(TurretRotation, Seen))
		ConsiderPossibleEnemy( Seen, true );
}

function HearNoise( float Loudness, Actor NoiseMaker )
{
//	Log( name $ ".(TankM10MainGunController-"$MyTank.name$").HearNoise( " $ Loudness $ " " $ NoiseMaker.name $ " )", 'Tank' );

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
	vDir = Normal(Target.Location - MyTankM10_.Location);
	MainGunRot.Pitch = (MyTankM10_.Rotation.Pitch + MyTankM10_.MainGunPitch) & 65535;
	MainGunRot.Yaw = (MyTankM10_.Rotation.Yaw - MyTankM10_.TurretYaw) & 65535;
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

	TurretRotation.Pitch = MyTankM10_.Rotation.Pitch + MyTankM10_.MainGunPitch;
	TurretRotation.Yaw = MyTankM10_.Rotation.Yaw - MyTankM10_.TurretYaw;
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
	local bool bOnTarget;

	Super.Tick( deltaTime );

	if (MyTankM10Controller == None)
		return;

	if (MyTankM10_.WeapUSM10_50calMachineGun != None)
	{
		if (MyTankM10_.WeapUSM10_50calMachineGun.IsInUse() && !bIsPlayerOnTank)
		{
			bIsPlayerOnTank = true;

			bIsResettingTurret = true;
		}
	}

	if (bIsPlayerOnTank)
	{
		bIsPlayerOnTank = MyTankM10_.WeapUSM10_50calMachineGun.IsInUse() || MyTankM10_.IsPlayerOnTank();
	}

	if (Enemy == None)
	{
		if (MyTankM10Controller.MainGunTarget != None)
		{
			fEnemyNoneTime = Level.TimeSeconds;

			MyTankM10Controller.MainGunTarget = None;
			MyTankM10Controller.bRotateToFaceEnemy = false;
			MyTankM10Controller.EnemyRotateToFace = None;
			MyTankM10Controller.fRotateToFaceCheckTime = -1.0f;
		}
	}
	else
	{
		if ((!MyTankM10Controller.bIsInScriptedMode) &&
			((fEnemySpottedTime < 0) || (MyTankM10Controller.MainGunTarget != Enemy)))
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

			MyTankM10Controller.MainGunTarget = Enemy;

			// does the tank need to rotate it's front to face this enemy (armor stronger at front)?
			if (Enemy.IsA('gbxSVehicle'))
			{
				MyTankM10Controller.bRotateToFaceEnemy = true;
				MyTankM10Controller.EnemyRotateToFace = Enemy;
				MyTankM10Controller.fRotateToFaceCheckTime = Level.TimeSeconds;
			}
			else
			{
				if (Enemy.IsA('gbxPawn') && (gbxPawn(Enemy).MyUnit != None) && (gbxPawn(Enemy).MyUnit == MyTank.MyUnit.AssignedTargetUnit))
				{
					MyTankM10Controller.bRotateToFaceEnemy = true;
					MyTankM10Controller.EnemyRotateToFace = Enemy;
					MyTankM10Controller.fRotateToFaceCheckTime = Level.TimeSeconds;
				}
				else
				{
					MyTankM10Controller.bRotateToFaceEnemy = false;
					MyTankM10Controller.EnemyRotateToFace = None;
					MyTankM10Controller.fRotateToFaceCheckTime = Level.TimeSeconds;
				}
			}
		}
	}

	if ((MyTankM10Controller.bRotateToFaceEnemy) && (MyTankM10Controller.EnemyRotateToFace != None))
	{
		if (!MyTankM10Controller.bIsInScriptedMode)
		{
			bCanSeePawn = MyTankController.CanSeeOrSuppress(Pawn(MyTankM10Controller.MainGunTarget), SeeLoc, IsHeadShot, SuppressLoc, FailLoc);
		}
		else
		{
			bCanSeePawn = true;
			SeeLoc = MyTankM10Controller.EnemyRotateToFace.Location;
		}

		// is main gun target visible?, if so, rotate front armor to face target...
		if ((bCanSeePawn) &&
			((SeeLoc.X != 0.0) && (SeeLoc.Y != 0.0) && (SeeLoc.Z != 0.0)))
		{
			// don't need to do this if navigating, the TankController navigation code will do this for us...
			if (!MyTankM10Controller.bIsNavigating)
			{
				MyTankM10Controller.RotateTowardTarget(MyTankM10Controller.EnemyRotateToFace);
			}
		}
	}

	if (MyTankM10Controller.MainGunTarget != None)
	{
		if (!bIsPlayerOnTank)
			bIsResettingTurret = false;

		if (fGunReactionTime < Level.TimeSeconds)
		{
			if (!MyTankM10Controller.bIsInScriptedMode)
			{
				bCanSeePawn = MyTankController.CanSeeOrSuppress(Pawn(MyTankM10Controller.MainGunTarget), SeeLoc, IsHeadShot, SuppressLoc, FailLoc);
			}
			else
			{
				bCanSeePawn = true;
				SeeLoc = MyTankM10Controller.MainGunTarget.Location;
			}

			if (bCanSeePawn)
			{
				if (MyTankM10Controller.MainGunTarget.IsA( 'Infantry' ))  // is target an infantry soldier?
				{
					// aim for the feet...
					aim_offset = vect(0,0,0);
					aim_offset.Z = MyTankM10Controller.MainGunTarget.CollisionHeight;
					TargetAimLoc = SeeLoc - aim_offset;
				}
				else
				{
					// aim slightly below the center (Location) of target...
					aim_offset = vect(0,0,0);
					aim_offset.Z = MyTankM10Controller.MainGunTarget.CollisionHeight / 2.0f;
					TargetAimLoc = SeeLoc - aim_offset;
				}

				if ((SeeLoc.X == 0.0) && (SeeLoc.Y == 0.0) && (SeeLoc.Z == 0.0))
				{
//					TargetAimLoc = SuppressLoc;
					TargetAimLoc = TargetQueue[ndxEnemyInQueue].LastKnownLocation;
				}

				TrackMainGunTarget(deltaTime, TargetAimLoc);  // track using the turret and the main gun

				if (!MyTankM10Controller.bIsInScriptedMode)
				{
					bHatchClosed = true;  // assume true until known otherwise...
					if ((MyTankM10_ != None) && (MyTankM10_.CommanderPawn != None) &&
						(MyTankM10_.CommanderPawn.Health > 0))
					{
						bHatchClosed = MyTankM10_.CommanderPawn.bHatchFullyClosed;
					}

					if (bIsPlayerOnTank)
						bOnTarget = bIsYawOnTarget;  // more forgiving if player is riding on tank
					else
						bOnTarget = bIsOnTarget;

					if ((bOnTarget) && (bHatchClosed) && (MyTankM10_.fMainGunReFireTime < Level.TimeSeconds))
					{
						MyTankM10_.fMainGunReFireTime = Level.TimeSeconds + MyTankM10_.fMainGunReFireDelay + (FRand() * 2.0);
	
						FireMainGun(false);
					}
					else if (bIsYawOnTarget)
					{
						distance = VSize(MyTankM10Controller.MainGunTarget.Location - MyTankM10_.Location);
						if ((distance < MyTankM10_.VehicleCollisionRadius * 3.0) &&
							(bHatchClosed) && (MyTankM10_.fMainGunReFireTime < Level.TimeSeconds))
						{
							MyTankM10_.fMainGunReFireTime = Level.TimeSeconds + MyTankM10_.fMainGunReFireDelay + (FRand() * 2.0);
	
							FireMainGun(false);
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
			(!MyTankM10Controller.bIsInScriptedMode) &&
			((MyTankM10_.TurretYaw != 0) || (MyTankM10_.MainGunPitch != 0)))
		{
			Log(name $ "(TankM10MainGunController).Tick() - setting bIsResettingTurret = true", 'Tank');
			bIsResettingTurret = true;  // start rotating the turret back to the forwards position
		}
	}

	if (bIsResettingTurret)
	{
		bIsResettingTurret = ResetTurret(deltaTime);

		if (!bIsResettingTurret && MyTankM10_.WeapUSM10_50calMachineGun.bCameraIsPaused)
		{
			MyTankM10_.WeapUSM10_50calMachineGun.bCameraIsPaused = false;
			MyTankM10_.WeapUSM10_50calMachineGun.MountStartStamp = MyTankM10_.WeapUSM10_50calMachineGun.MountStartStamp +
						 (Level.TimeSeconds - MyTankM10_.WeapUSM10_50calMachineGun.CameraPausedTime);
			MyTankM10_.WeapUSM10_50calMachineGun.MyGunner.ResumeAnim();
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

	if (MyTankM10_ == None)
		return false;

	// convert TurretYaw and MainGunPitch to world space...
	WorldTurretYaw = (MyTankM10_.Rotation.Yaw - MyTankM10_.TurretYaw) & 65535;
	WorldMainGunPitch = (MyTankM10_.Rotation.Pitch + MyTankM10_.MainGunPitch) & 65535;

	YawRate = (MyTankM10_.TurretRotationSpeed * DeltaTime / 360.0) * 65536;
	PitchRate = (MyTankM10_.MainGunRotationSpeed * DeltaTime / 360.0) * 65536;

	WorldTurretYaw = GetNewRotation(WorldTurretYaw, MyTankM10_.Rotation.Yaw, int(YawRate));
	WorldMainGunPitch = GetNewRotation(WorldMainGunPitch, MyTankM10_.Rotation.Pitch, int(PitchRate));

	// convert TurretYaw and MainGunPitch back to local space...
	MyTankM10_.TurretYaw = (MyTankM10_.Rotation.Yaw - WorldTurretYaw) & 65535;
	MyTankM10_.MainGunPitch = (WorldMainGunPitch - MyTankM10_.Rotation.Pitch) & 65535;

	TurretRot.Pitch = MyTankM10_.TurretYaw;
	TurretRot.Yaw = 0;
	TurretRot.Roll = 0;

	MyTankM10_.SetBoneRotation(MyTankM10_.TurretBoneName, TurretRot, 0, 1.0);

	MainGunRot.Pitch = 0;
	MainGunRot.Yaw = -MyTankM10_.MainGunPitch;
	MainGunRot.Roll = 0;

	MyTankM10_.SetBoneRotation(MyTankM10_.MainGunBoneName, MainGunRot, 0, 1.0);

	if ((MyTankM10_.TurretYaw == 0) && (MyTankM10_.MainGunPitch == 0))
	{
		Log(name $ "(TankM10MainGunController).ResetTurret() - rotation done, returning false", 'Tank');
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

	if (MyTankM10_ == None)
		return;

	// convert TurretYaw and MainGunPitch to world space...
	WorldTurretYaw = (MyTankM10_.Rotation.Yaw - MyTankM10_.TurretYaw) & 65535;
	WorldMainGunPitch = (MyTankM10_.Rotation.Pitch + MyTankM10_.MainGunPitch) & 65535;

	MainGunBoneLoc = MyTankM10_.GetBoneCoords( MyTankM10_.MainGunBoneName ).origin;
	RotToTarget = rotator(TargetAimLoc - MainGunBoneLoc);

	if (bIsPlayerOnTank)
		YawRate = 0;
	else
		YawRate = (MyTankM10_.TurretRotationSpeed * DeltaTime / 360.0) * 65536;

	PitchRate = (MyTankM10_.MainGunRotationSpeed * DeltaTime / 360.0) * 65536;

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
			MyTankM10Controller.RotateTowardTarget(MyTankM10Controller.MainGunTarget, true);
		}
	}

	// convert TurretYaw and MainGunPitch back to local space...
	MyTankM10_.TurretYaw = (MyTankM10_.Rotation.Yaw - WorldTurretYaw) & 65535;
	MyTankM10_.MainGunPitch = (WorldMainGunPitch - MyTankM10_.Rotation.Pitch) & 65535;

	MaxPitchUp = int((MyTankM10_.MainGunUpwardFireArc / 360.0) * 65536.0);
	MaxPitchDown = int((MyTankM10_.MainGunDownwardFireArc / 360.0) * 65536.0);

	if (MyTankM10_.MainGunPitch > 32767)
		MyTankM10_.MainGunPitch = MyTankM10_.MainGunPitch - 65536;

	MyTankM10_.MainGunPitch = Clamp(MyTankM10_.MainGunPitch, -MaxPitchDown, MaxPitchUp);

	// for cases where gun has reached max pitch up/down, fire if yaw is on target and pitch is within 10 degrees of target...
	if ((YawDiff < 500) && ((MyTankM10_.MainGunPitch == -MaxPitchDown) || (MyTankM10_.MainGunPitch == MaxPitchUp)) &&
		(PitchDiff < 1820))
	{
		bIsOnTarget = true;  // gun is "on target", start shooting
	}

	TurretRot.Pitch = MyTankM10_.TurretYaw;
	TurretRot.Yaw = 0;
	TurretRot.Roll = 0;

	MyTankM10_.SetBoneRotation(MyTankM10_.TurretBoneName, TurretRot, 0, 1.0);

	MainGunRot.Pitch = 0;
	MainGunRot.Yaw = -MyTankM10_.MainGunPitch;
	MainGunRot.Roll = 0;

	MyTankM10_.SetBoneRotation(MyTankM10_.MainGunBoneName, MainGunRot, 0, 1.0);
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
				MyTankM10_.MainGunFireMode.bIgnoreDamageThisBullet = true;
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
		MyTankM10_.MainGunFireMode.bIgnoreDamageThisBullet = false;

	MainGunLoc = MyTankM10_.GetTagCoords( MyTankM10_.MainGunMuzzleBoneName ).origin;

	MainGunRot.Pitch = MyTankM10_.MainGunPitch;
	MainGunRot.Yaw = -MyTankM10_.TurretYaw;
	MainGunRot.Roll = 0;

	MainGunRot = MyTankM10_.Rotation + MainGunRot;

    GetAxes(MainGunRot,RotX,RotY,RotZ);

	MainGunLoc = MainGunLoc + MyTankM10_.MainGunEmitterOffset.X * RotX + MyTankM10_.MainGunEmitterOffset.Y * RotY + MyTankM10_.MainGunEmitterOffset.Z * RotZ;

	MainGunRot.Pitch = 0;  // ignore main gun pitch for main gun smoke and dust emitter
	MainGunRot.Yaw = -MyTankM10_.TurretYaw;
	MainGunRot.Roll = 0;

	MainGunRot = MyTankM10_.Rotation + MainGunRot;

	// spawn main gun smoke and dust emitter...
	spawn(MyTankM10_.MainGunSmokeEmitterClass, None,, MainGunLoc, MainGunRot);

	AimErrorLocal = AimErrorAIMain;

	AdjustedAim = MyTankM10_.AdjustAimMainGun();

	ApplyAccuracy( AdjustedAim, AimErrorAIMain );

	AdjustedAim = AdjustAimNewTankShell(MyTankM10_.MainGunAmmo, MainGunLoc, AdjustedAim, MyTankM10_.MainGunFireMode, bSkipDoTrace);

	// spawn main gun muzzle flash emitter...
	spawn(MyTankM10_.MainGunFlashEmitterClass, None,, MainGunLoc, AdjustedAim);

	if (MyTankM10_.MainGunFireMode.bIgnoreDamageThisBullet)
	{
		Log(name $ ".FireMainGun - bIgnoreDamageThisBullet was True, doing no damage", 'Tank');
		bDoNoDamage = true;
	}

	TankShell = Spawn( class'gbxTankShell', MyTankM10_,, MainGunLoc, AdjustedAim );
	TankShell.Instigator = MyTankM10_;
	if (bDoNoDamage)
		TankShell.Damage = 0.0f;

	MyTankM10_.PlaySoundCue( MyTankM10_.MainGunFireSound, SLOT_NONE, TransientSoundVolume,,,,false);

	MyTankM10_.PlayMainGunFiringAnim(MyTankM10_.TurretYaw);

	if (MyTankM10_.M10LoaderPawn != None)
		MyTankM10_.M10LoaderPawn.GotoState('FireThenReload');
}


defaultproperties
{
	PeripheralVisionWithCommander=-0.7071  // +/- 135 degrees (270 degrees total)
	PeripheralVisionWithoutCommander=0.0  // +/- 90 degrees (180 degrees total)

	bIsOnTarget=false

	fResetTurretTime=5.0  // if no enemy, start resetting the turret after 5.0 seconds

	TargetPriorityScalarInfantryGroup=0.8

	bLogPriority=false

	AimErrorAIMain=50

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
