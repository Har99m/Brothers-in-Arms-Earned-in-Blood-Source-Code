class TankPanzerIVBowGunController extends TankGunController
	notplaceable;


var()	TankPanzerIV			MyTankPanzerIV;
var()	TankPanzerIVController	MyTankPanzerIVController;

// weapon targeting stuff...
var()	bool	bIsOnTarget;
var()	bool	bIsFiringBurst;		// are we firing a burst at a target?
var()	float	fBurstEndTime;		// time when this burst will end
var()	float	fBurstStartTime;	// time when next burst can start

var()	float	MinBurstLength;		// in seconds
var()	float	MaxBurstLength;		// in seconds
var()	float	MinPauseLength;		// in seconds
var()	float	MaxPauseLength;		// in seconds

var()	float	fEnemySpottedTime;	// when we first saw the enemy
var()	float	fEnemyNoneTime;		// time when enemy was last set to None

var(Target)	float BowGunTargetSelectionAngle;  // dot product of bow gun target selection angle
var(Target)	float TargetPriorityScalarBowGunSelectionAngle;
var(Target)	float TargetPriorityScalarBowGunRotationAngle;

var()	int		AimErrorAI;
var()	int		AimErrorAINormal;
var()	int		AimErrorAIBefuddled;

var		bool	bLogPriority;


function Possess(Tank aPawn, TankController aController)
{
	Log( name $ ".(TankPanzerIVBowGunController).Possess( " $ aPawn.name $ " " $ aController.name $ " )", 'Tank' );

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
}

function Timer()
{
//	Log( name $ ".(TankPanzerIVBowGunController).Timer()", 'Tank' );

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
//	Log( name $ ".(TankPanzerIVBowGunController-"$MyTank.name$").SeePawn( " $ Seen.name $ " )", 'Tank' );

	if (MyTankController.bNoEnemies)
		return;  // don't target or shoot at any enemies

	if ( MyTankController.bNoTargetPlayer && Seen.IsPlayerPawn() )
		return;  // don't target or shoot at player

	if (TankGunControllerCanSee(MyTankPanzerIV.Rotation, Seen))
		ConsiderPossibleEnemy( Seen, true );
}

function HearNoise( float Loudness, Actor NoiseMaker )
{
//	Log( name $ ".(TankPanzerIVBowGunController-"$MyTank.name$").HearNoise( " $ Loudness $ " " $ NoiseMaker.name $ " )", 'Tank' );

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
	if ((MyTankPanzerIVController.MyMainGunController != None) && (bAddToOtherGunController))
	{
		MyTankPanzerIVController.MyMainGunController.ConsiderPossibleEnemy(possibleEnemy, false);
	}
}

function bool SetEnemy( Actor newEnemy )
{
	bIsOnTarget = false;
	return Super.SetEnemy( newEnemy );
}

function int FindTargetInMainGunQueue(gbxPawn Target)
{
	local int i;

	if (MyTankPanzerIVController.MyMainGunController == None)
		return -1;

	for (i = 0; i < MyTankPanzerIVController.MyMainGunController.TargetQueue.Length; i++)
	{
		if (MyTankPanzerIVController.MyMainGunController.TargetQueue[i].Target == Target)
			return i;
	}

	return -1;  // not found
}

event AdjustTargetPriority(int index)
{
	local gbxPawn Target;
	local float priority, weights, delta_priority;
	local vector vDir, vForward;
	local float dotTheta;
	local int NearbyTargets;
	local vector BowGunBoneLoc;

	Target = TargetQueue[index].Target;

	// recalculate the priority and weights from the native CalculateTargetPriority() function...
	priority = TargetQueue[index].TargetPriority * TargetQueue[index].TargetTotalWeight;
	weights = TargetQueue[index].TargetTotalWeight;

	// give higher priority to targets that are in the direction that the gun is already facing...
	vDir = Normal(Target.Location - MyTankPanzerIV.Location);
	vForward = Vector(MyTankPanzerIV.Rotation);

	dotTheta = (vDir dot vForward);  // 1.0 to -1.0
	dotTheta = (dotTheta / 2.0) + 0.5;  // 1.0 to 0.0

	delta_priority = dotTheta * TargetPriorityScalarInAimingDirection;
	if (bLogPriority)
		Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " - InAimingDirection priority = " $ delta_priority, 'Tank');
	priority += delta_priority;
	weights += TargetPriorityScalarInAimingDirection;

	// check what type of target this is (or what type of weapon the target is carrying)...

	if (Target.IsA('gbxSVehicle'))  // is this target a vehicle?  If so, MainGunController handles it
	{
		if (bLogPriority)
			Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " is a vehicle", 'Tank');
		TargetQueue[index].bUseCannon = 1;  // use the cannon to fire at this/these target(s)
	}

//	if (!bAssignToMainGun && Target.IsA('MachineGun'))
//	{
//		if (bLogPriority)
//			Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " is a manned machine gun", 'Tank');
//		TargetQueue[index].bUseCannon = 1;  // use the cannon to fire at this/these target(s)
//	}

//	if (!bAssignToMainGun && Target.IsA('Infantry'))
//	{
//		// check what weapon this infantry soldier is carrying...
//		if (Target.Weapon.IsA('PatherFist'))
//		{
//			if (bLogPriority)
//				Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " is a soldier carrying an anti-tank weapon", 'Tank');
//			TargetQueue[index].bUseCannon = 1;  // use the cannon to fire at this/these target(s)
//		}
//	}

	if ((Target.IsA('Infantry')) && (MyTankPanzerIVController.MyMainGunController != None))
	{
		// check to see if this infantry target is close to at least 2 other infantry targets...
		NearbyTargets = GetNumberOfNearbyInfantryTargets(Target);

		if (NearbyTargets >= 2)
		{
			// give lower priority to infantry targets that are in groups of 3 or more
			delta_priority = 1.0 - MyTankPanzerIVController.MyMainGunController.TargetPriorityScalarInfantryGroup;
			if (bLogPriority)
				Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " - InfantryGroup priority = " $ delta_priority, 'Tank');
			priority += delta_priority;
			weights += (1.0 - MyTankPanzerIVController.MyMainGunController.TargetPriorityScalarInfantryGroup);
		}
		else  // otherwise, infantry target is close to no more than 1 other infantry target...
		{
			// check to see if this target is inside the BowGunTargetSelectionAngle for the bow gun...
			vDir = Normal(Target.Location - MyTankPanzerIV.Location);
			vForward = Vector(MyTankPanzerIV.Rotation);
			dotTheta = vDir dot vForward;

			if (dotTheta > BowGunTargetSelectionAngle)
			{
				if (!MyTankPanzerIVController.bIsNavigating)
				{
					// give higher priority to targets that are within the bow gun's selection angle
					delta_priority = dotTheta * TargetPriorityScalarBowGunSelectionAngle;
					if (bLogPriority)
						Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " - BowGunSelectionAngle priority = " $ delta_priority, 'Tank');
					priority += delta_priority;
					weights += TargetPriorityScalarBowGunSelectionAngle;
				}
				else
				{
					BowGunBoneLoc = MyTankPanzerIV.GetBoneCoords( MyTankPanzerIV.BowGunBoneName ).origin;

					vDir = Normal(Target.Location - BowGunBoneLoc);
					vForward = Vector(MyTankPanzerIV.Rotation);

					dotTheta = cos((MyTankPanzerIV.BowGunRotateMax / 180.0) * 3.14159);

					if ((vDir dot vForward) > dotTheta)
					{
						// give higher priority to targets that are within the bow gun's rotation angle
						delta_priority = dotTheta * MyTankPanzerIVController.MyBowGunController.TargetPriorityScalarBowGunRotationAngle;
						if (bLogPriority)
							Log(name $ ".AdjustTargetPriority: Target " $ Target.name $ " - BowGunRotationAngle priority = " $ delta_priority, 'Tank');
						priority += delta_priority;
						weights += MyTankPanzerIVController.MyBowGunController.TargetPriorityScalarBowGunRotationAngle;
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
	return vector(MyTankPanzerIV.Rotation);
}

function Tick( float deltaTime )
{
	local vector BowGunLoc;
	local rotator BowGunRot;
	local int IsHeadShot;
	local vector SuppressLoc, FailLoc;
	local bool bCanSeePawn;
	local vector TargetAimLoc;
	local Actor RotateTarget;
	local float ReactionTimeDelta;

	Super.Tick( deltaTime );

	if (MyTankPanzerIVController == None)
		return;

	if (Enemy == None)
	{
		if (MyTankPanzerIVController.BowGunTarget != None)
		{
			fEnemyNoneTime = Level.TimeSeconds;

			MyTankPanzerIVController.BowGunTarget = None;
		}
	}
	else
	{
		if ((fEnemySpottedTime < 0) || (MyTankPanzerIVController.BowGunTarget != Enemy))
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

			Log(name $ ".Tick() - BowGun Enemy " $ Enemy.name $ " spotted at " $ Level.TimeSeconds $ "  reaction time = " $ fGunReactionTime, 'Tank');

			MyTankPanzerIVController.BowGunTarget = Enemy;
		}
	}

	if (MyTankPanzerIVController.BowGunTarget != None)
	{
		if ((fGunReactionTime < Level.TimeSeconds) &&
			(MyTankPanzerIVController.GetStateName() != 'Hunting') &&
			(MyTankPanzerIVController.GetStateName() != 'GrenadePlanted') &&
			(MyTankPanzerIVController.GetStateName() != 'Panicked'))
		{
			bCanSeePawn = MyTankController.CanSeeOrSuppress(Pawn(MyTankPanzerIVController.BowGunTarget), SeeLoc, IsHeadShot, SuppressLoc, FailLoc);

			if (bCanSeePawn)
			{
				TargetAimLoc = SeeLoc;
				RotateTarget = MyTankPanzerIVController.BowGunTarget;

				if ((SeeLoc.X == 0.0) && (SeeLoc.Y == 0.0) && (SeeLoc.Z == 0.0))
				{
//					TargetAimLoc = SuppressLoc;
					TargetAimLoc = TargetQueue[ndxEnemyInQueue].LastKnownLocation;
					RotateTarget = None;  // don't rotate to track target since we can't see him
				}

				TrackBowGunTarget(DeltaTime, TargetAimLoc, RotateTarget);  // track using the bow machine gun

				// are we on target AND not firing a burst AND time to start a new burst?
				if ((bIsOnTarget) && (!bIsFiringBurst) && (fBurstStartTime < Level.TimeSeconds))
				{
					BowGunLoc = MyTankPanzerIV.GetTagCoords( MyTankPanzerIV.BowGunMuzzleBoneName ).origin;
					BowGunRot = MyTankPanzerIV.Rotation - MyTankPanzerIV.BowGunRotation;

					// see if we can shoot at what we're aiming at without hitting teammates...
					if (ApproveShot(BowGunLoc, BowGunRot))
					{
						bIsFiringBurst = true;
						MyTankPanzerIV.BowGunSoundHandle = MyTankPanzerIV.PlaySoundCue( MyTankPanzerIV.BowGunFireLoopSound, SLOT_NONE, TransientSoundVolume,,,,false);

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
	else
	{
		// no current target...
		bIsOnTarget = false;
		fEnemySpottedTime = -1.0f;
	}

	if (bIsFiringBurst)
	{
		if (fBurstEndTime < Level.TimeSeconds)  // has the burst ended?
		{
			bIsFiringBurst = false;
			MyTankPanzerIV.StopSound( MyTankPanzerIV.BowGunSoundHandle );
			MyTankPanzerIV.PlaySoundCue( MyTankPanzerIV.BowGunFireOnceSound, SLOT_NONE, TransientSoundVolume,,,,false);
		}
		else
		{
			if (MyTankPanzerIV.fBowGunReFireTime < Level.Timeseconds)
			{
				FireBowGun(false);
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

function TrackBowGunTarget(float DeltaTime, vector TargetAimLoc, Actor RotateTarget)
{
	local rotator WorldBowGunRot;
	local vector BowGunBoneLoc;
	local rotator RotToTarget;
	local float AdjustRate;
	local rotator BowGunRot;
	local int MaxRot, MinRot;
	local int PitchDiff, YawDiff;

	if ((MyTankPanzerIV == None) || (MyTankPanzerIVController.BowGunTarget == None))
		return;

	// convert BowGunRotation to world space...
	WorldBowGunRot.Pitch = (MyTankPanzerIV.Rotation.Pitch - MyTankPanzerIV.BowGunRotation.Pitch) & 65535;
	WorldBowGunRot.Yaw = (MyTankPanzerIV.Rotation.Yaw - MyTankPanzerIV.BowGunRotation.Yaw) & 65535;
	WorldBowGunRot.Roll = 0;

	BowGunBoneLoc = MyTankPanzerIV.GetBoneCoords( MyTankPanzerIV.BowGunBoneName ).origin;
	RotToTarget = rotator(TargetAimLoc - BowGunBoneLoc);

	AdjustRate = (MyTankPanzerIV.BowGunRotationSpeed * DeltaTime / 360.0) * 65536;

	WorldBowGunRot.Pitch = GetNewRotation(WorldBowGunRot.Pitch, RotToTarget.Pitch, int(AdjustRate));
	WorldBowGunRot.Yaw = GetNewRotation(WorldBowGunRot.Yaw, RotToTarget.Yaw, int(AdjustRate));

	PitchDiff = abs((WorldBowGunRot.Pitch & 65535) - (RotToTarget.Pitch & 65535));
	if (PitchDiff > 32768)
		PitchDiff = 65536 - PitchDiff;

	YawDiff = abs((WorldBowGunRot.Yaw & 65535) - (RotToTarget.Yaw & 65535));
	if (YawDiff > 32768)
		YawDiff = 65536 - YawDiff;

	bIsOnTarget = false;  // assume not on target until known otherwise

	// is the bow machine gun aimed close enough to the target?
	if ((YawDiff < 500) && (PitchDiff < 500))
	{
		bIsOnTarget = true;  // bow gun is "on target", start shooting
	}

	// convert BowGunRotation back to local space...
	MyTankPanzerIV.BowGunRotation.Pitch = (MyTankPanzerIV.Rotation.Pitch - WorldBowGunRot.Pitch) & 65535;
	MyTankPanzerIV.BowGunRotation.Yaw = (MyTankPanzerIV.Rotation.Yaw - WorldBowGunRot.Yaw) & 65535;
	MyTankPanzerIV.BowGunRotation.Roll = 0;

	if (MyTankPanzerIV.BowGunRotation.Pitch > 32767)
		MyTankPanzerIV.BowGunRotation.Pitch = MyTankPanzerIV.BowGunRotation.Pitch - 65536;
	if (MyTankPanzerIV.BowGunRotation.Yaw > 32767)
		MyTankPanzerIV.BowGunRotation.Yaw = MyTankPanzerIV.BowGunRotation.Yaw - 65536;

	MaxRot = int((MyTankPanzerIV.BowGunRotateMax / 360.0) * 65536.0);
	MinRot = int((-MyTankPanzerIV.BowGunRotateMax / 360.0) * 65536.0);

	MyTankPanzerIV.BowGunRotation.Pitch = Clamp(MyTankPanzerIV.BowGunRotation.Pitch, MinRot, MaxRot);
	MyTankPanzerIV.BowGunRotation.Yaw = Clamp(MyTankPanzerIV.BowGunRotation.Yaw, MinRot, MaxRot);

	// is bow machine gun at horizontal limit of rotation range?
	if ((MyTankPanzerIV.BowGunRotation.Yaw == MinRot) ||
		(MyTankPanzerIV.BowGunRotation.Yaw == MaxRot))
	{
		if (!MyTankPanzerIVController.bIsRotating)  // is the tank not currently rotating towards the target?
		{
			// request the tank to rotate towards the target...
			if (RotateTarget != None)
				MyTankPanzerIVController.RotateTowardTarget(RotateTarget);
			else
				MyTankPanzerIVController.RotateTowardLocation(TargetAimLoc);
		}
	}

	BowGunRot.Pitch = MyTankPanzerIV.BowGunRotation.Yaw;
	BowGunRot.Yaw = MyTankPanzerIV.BowGunRotation.Pitch;
	BowGunRot.Roll = 0;

	MyTankPanzerIV.SetBoneRotation(MyTankPanzerIV.BowGunBoneName, BowGunRot, 0, 1.0);
}

function FireBowGun(bool bDoNoDamage)
{
	local vector BowGunLoc;
	local rotator BowGunRot;
	local vector RotX, RotY, RotZ;
	local int AimErrorLocal;
	local rotator AdjustedAim;
	local int bSkipDoTrace;
	local Emitter MuzzleFlash;

	if (MyTankPanzerIV.BowGunFireMode != None)
	{
		MyTankPanzerIV.fBowGunReFireTime = Level.TimeSeconds + MyTankPanzerIV.fBowGunReFireDelay;

		BowGunLoc = MyTankPanzerIV.GetTagCoords( MyTankPanzerIV.BowGunMuzzleBoneName ).origin;

		BowGunRot = MyTankPanzerIV.Rotation - MyTankPanzerIV.BowGunRotation;

	    GetAxes(BowGunRot,RotX,RotY,RotZ);

		BowGunLoc = BowGunLoc + MyTankPanzerIV.BowGunEmitterOffset.X * RotX + MyTankPanzerIV.BowGunEmitterOffset.Y * RotY + MyTankPanzerIV.BowGunEmitterOffset.Z * RotZ;

		MyTankPanzerIV.Owner.MakeNoise(1.0);

		AimErrorLocal = AimErrorAI;

		AdjustedAim = MyTankPanzerIV.AdjustAimBowGun();

		// give TankGunController a chance to adjust the aim...
		if (MyTankPanzerIVController.bIsNavigating)
			AimErrorLocal += 100;

		ApplyAccuracy( AdjustedAim, AimErrorLocal );

		AdjustedAim = AdjustAimNewBullet(MyTankPanzerIV.BowGunAmmo, BowGunLoc, AdjustedAim, MyTankPanzerIV.BowGunFireMode, bSkipDoTrace);

		if (bDoNoDamage)
			MyTankPanzerIV.BowGunFireMode.SetNoDamageThisBullet();

		MyTankPanzerIV.BowGunFireMode.DoTrace(BowGunLoc, AdjustedAim);

		MyTankPanzerIV.BowGunTracerCount++;

		if ( MyTankPanzerIV.BowGunTracerCount >= MyTankPanzerIV.BowGunTracerFrequency )
		{
			MyTankPanzerIV.BowGunTracerCount = 0;

			// Emit a tracer
			if( (MyTankPanzerIV.BowGunTracerEmitter != None) )
				MyTankPanzerIV.BowGunTracerEmitter.TriggerEmitters( BowGunLoc, AdjustedAim );
		}

		MuzzleFlash = MyTankPanzerIV.BowGunFireMode.GetMuzzleFlash();

		MuzzleFlash.SetLocation(BowGunLoc);
		MuzzleFlash.SetRotation(BowGunRot);

		if ( MuzzleFlash.IsA( 'gbxMuzzleFlash' ) )
			gbxMuzzleFlash(MuzzleFlash).ShowMuzzleFlash();
	}
}


defaultproperties
{
	TimerInterval=0.2

	bIsOnTarget=false
	bIsFiringBurst=false

	MinBurstLength=2.0
	MaxBurstLength=3.5
	MinPauseLength=1.0
	MaxPauseLength=2.0

	BowGunTargetSelectionAngle=0.0  // cosine of 90 degrees

	TargetPriorityScalarBowGunSelectionAngle=0.75
	TargetPriorityScalarBowGunRotationAngle=0.9

	AimErrorAI=800
	AimErrorAINormal=800
	AimErrorAIBefuddled=1200

	ReactionTimeMin=1.0
	ReactionTimeMax=1.5
	ReactionTimeMinEasy=2.0
	ReactionTimeMaxEasy=3.0
	ReactionTimeMinNormal=1.0
	ReactionTimeMaxNormal=1.5
	ReactionTimeMinHard=0.7
	ReactionTimeMaxHard=1.0
	ReactionTimeMinAuthentic=0.5
	ReactionTimeMaxAuthentic=0.7

	TargetForgetTimeLong=10.0f
	TargetForgetTimeShort=10.0f
}
