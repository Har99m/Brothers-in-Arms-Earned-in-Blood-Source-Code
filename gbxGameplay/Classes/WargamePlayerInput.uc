//=============================================================================
// WargamePlayerInput
// Object within PlayerController that manages player input.
// only spawned on client
//=============================================================================

class WargamePlayerInput extends PlayerInput within PlayerController
	config(User)
	transient;



const JOY_PEG_THRESHOLD = 0.90;					// Input value where input is considered at maximum extents
const LOOK_ACCELERATION_RATE_COUNT = 5;			// number of sensitivity settings for the UI

var bool bIsPegged;

var float NextTargetUpdateTime;

var Rotator LookAxisAcceleration;						// for accelerating the look axis.  Keeps track of output velocity.
var globalconfig int LookYawAcceleration;				// set by the Options UI
var globalconfig int LookPitchAcceleration;				// set by the Options UI
var globalconfig Range LookYawAccelerationRate[LOOK_ACCELERATION_RATE_COUNT];
var globalconfig Range LookPitchAccelerationRate[LOOK_ACCELERATION_RATE_COUNT];
var globalconfig float LookYawMaxSpeed[LOOK_ACCELERATION_RATE_COUNT];
var globalconfig float LookYawPegSpeed[LOOK_ACCELERATION_RATE_COUNT];
var globalconfig float LookPitchMaxSpeed[LOOK_ACCELERATION_RATE_COUNT];

var globalconfig float LeadAdhesionFactor;				// Modifies the strength of the adhesion effect
var globalconfig float LeadFrictionFactorYaw;			// Modifies the strength of the friction effect (yaw)
var globalconfig float LeadFrictionFactorPitch;			// Modifies the strength of the friction effect (pitch)
var globalconfig float JoyPegMinThreshold;				// Minimum input required to maintain pegged state
var globalconfig float StrafeLookYawDampen;				// Look yaw is slowed by up to this much percentage based on strafe left/right input
var globalconfig float AimAssistTargetUpdateInterval;	// How often to recalculate the best target
var globalconfig bool  bAimAssistRequiresInput;			// Boolean indicated whether or not aim assistance requires some joystick input to be activated

simulated exec notinship function ToggleAimAssist()
{
	bUseAimAssist = !bUseAimAssist;
	if( bUseAimAssist )
	{
		ClientMessage("Aim assist enabled");
	}
	else
	{
		ClientMessage("Aim assist disabled");
	}

}

// Postprocess the player's input.
event PlayerInput( float DeltaTime )
{
	local float AxisAccelerationRate, absaBaseX, absaLookUp, AimCorrectionAmount, LeadFrictionYaw, LeadFrictionPitch, LeadAdhesion, LeadFraction, FOVScale, FOVScaleYaw, FOVScalePitch, TimeScale;
	local Rotator AngularVelocity;

	// Ignore input if we're playing back a client-side demo.
	if( Outer.bDemoOwner && !Outer.default.bDemoOwner )
		return;

	// Check for Double click move
	// flag transitions
	// DS-BEGIN
	// Clean up some accessed none's
	if( Pawn != None )
	{
		bEdgeForward = (bWasForward ^^ (aBaseY > (Pawn.GroundSpeed * JOY_PEG_THRESHOLD) ));
		bEdgeBack = (bWasBack ^^ (aBaseY < 0));
		bEdgeLeft = (bWasLeft ^^ (aStrafe < 0));
		bEdgeRight = (bWasRight ^^ (aStrafe > 0));
		bWasForward = (aBaseY > (Pawn.GroundSpeed * JOY_PEG_THRESHOLD) );
		bWasBack = (aBaseY < 0);
		bWasLeft = (aStrafe < 0);
		bWasRight = (aStrafe > 0);
	}
	// DS-END

	absaBaseX = abs(aBaseX);

	if ( !bInvertMouse )
		aLookUp = -aLookUp;

	LookYawAcceleration = Clamp(LookYawAcceleration, 0, LOOK_ACCELERATION_RATE_COUNT-1);
	LookPitchAcceleration = Clamp(LookPitchAcceleration, 0, LOOK_ACCELERATION_RATE_COUNT-1);

	
	if( absaBaseX > 0.0 )
	{
		if( absaBaseX > JOY_PEG_THRESHOLD || bIsPegged )
		{
			bIsPegged = true;

			if( absaBaseX <= JoyPegMinThreshold )
			{
				bIsPegged = false;
			}

			AxisAccelerationRate = Lerp( 1.0 - abs((aBaseX * LookYawPegSpeed[LookYawAcceleration]) - LookAxisAcceleration.yaw) / ( LookYawPegSpeed[LookYawAcceleration] * 2 ), LookYawAccelerationRate[LookYawAcceleration].Min, LookYawAccelerationRate[LookYawAcceleration].Max );
			AngularVelocity.yaw = AccelerateAxis( LookAxisAcceleration.yaw, ( aBaseX/absaBaseX ) * LookYawPegSpeed[LookYawAcceleration], AxisAccelerationRate, DeltaTime );
		}
		else
		{
			AxisAccelerationRate = Lerp( 1.0 - abs((aBaseX * LookYawMaxSpeed[LookYawAcceleration]) - LookAxisAcceleration.yaw) / ( LookYawMaxSpeed[LookYawAcceleration] * 2 ), LookYawAccelerationRate[LookYawAcceleration].Min, LookYawAccelerationRate[LookYawAcceleration].Max );
			AngularVelocity.yaw = AccelerateAxis( LookAxisAcceleration.yaw, aBaseX * LookYawMaxSpeed[LookYawAcceleration], AxisAccelerationRate, DeltaTime );
		}

		// Save the old velocity
		LookAxisAcceleration.yaw = AngularVelocity.yaw;
	}
	else
	{
		AngularVelocity.yaw = 0.0;
		LookAxisAcceleration.yaw = 0.0;
	}

	absaLookUp = abs(aLookUp);

	if( absaLookUp > 0.0 )
	{
		AxisAccelerationRate = Lerp( 1.0 - abs((aLookUp * LookPitchMaxSpeed[LookPitchAcceleration]) - LookAxisAcceleration.yaw) / ( LookPitchMaxSpeed[LookPitchAcceleration] * 2 ), LookPitchAccelerationRate[LookPitchAcceleration].Min, LookPitchAccelerationRate[LookPitchAcceleration].Max );
		AngularVelocity.pitch = AccelerateAxis( LookAxisAcceleration.pitch, aLookUp * LookPitchMaxSpeed[LookPitchAcceleration], AxisAccelerationRate, DeltaTime );
		LookAxisAcceleration.pitch = AngularVelocity.pitch;
	}
	else
	{
		AngularVelocity.pitch = 0.0;
		LookAxisAcceleration.pitch = 0.0;
	}

	// Adjust for zooming
	FOVScale = DesiredFOV / DefaultFOV;

	//// GEARBOX: SJP - Aim correction. Calls GetAutoAimTarget, implemented in PlayerController.uc.
	//// parses and applies all of the values in PlayerController.AimAssistParams.
	if( bUseAimAssist )
	{
		// Only update the current target at the specified interval
		if( NextTargetUpdateTime < Level.TimeSeconds )
		{
			NextTargetUpdateTime = Level.TimeSeconds + AimAssistTargetUpdateInterval;
			GetAutoAimTarget( AimAssistParams );
		}

		if( AimAssistParams.FoundTarget != None )
		{
			// Always calculate the target angular velocity
			CalculateTargetAngularVelocity( AimAssistParams );

			if( AimAssistParams.AimStyle == AimAssistStyle.StickToTarget )
			{
				// Correct aim only if the player is not moving and the yaw look input is zero
				if( aBaseX == 0 && aStrafe == 0 && aBaseY == 0 )
				{
					// Only correct yaw axis
					AimCorrectionAmount = AngularVelocity.yaw + AimAssistParams.AimToTargetVector.Z * AimAssistParams.AimAdjustSpeed;

					// Make sure we only move toward the target, not away from it
					if( abs(AimCorrectionAmount) > abs(AngularVelocity.yaw ) )
						AngularVelocity.yaw  = AimCorrectionAmount;
				}
			}
			else if( AimAssistParams.AimStyle == AimAssistStyle.LeadTarget )
			{
				// Modify range for zoom
				AimAssistParams.LeadTargetRange /= FOVScale;
				AimAssistParams.LeadTargetMaxAngle *= FOVScale;

				// Attenuate effect of lead adhesion and friction based on player's angle to target and distance from target
				LeadFraction = ComputeCompositeAttenuation( AimAssistParams.AimToTargetAngle, AimAssistParams.LeadTargetMaxAngle, AimAssistParams.DistanceToTarget, AimAssistParams.LeadTargetRange );

				if( LeadFraction > 0 && ((AngularVelocity.yaw != 0 || AngularVelocity.pitch != 0 || aStrafe != 0 || aBaseY != 0) || !bAimAssistRequiresInput) )
				{
					// 'Adhesion' makes the player's aim adhere to (track) the target
					LeadAdhesion = FClamp( LeadAdhesionFactor * LeadFraction, 0.0, 1.0 );

					// 'Friction' is applied to the player's aim input while he has a target, to slow down his look input
					LeadFrictionYaw = FClamp( 1 - LeadFrictionFactorYaw * LeadFraction, 0.0, 1.0 );
					LeadFrictionPitch = FClamp( 1 - LeadFrictionFactorPitch * LeadFraction, 0.0, 1.0 );

					AngularVelocity.yaw   = LeadAdhesion * AimAssistParams.TargetAngularVelocity.yaw   + LeadFrictionYaw * AngularVelocity.yaw;
					AngularVelocity.pitch = LeadAdhesion * AimAssistParams.TargetAngularVelocity.pitch + LeadFrictionPitch * AngularVelocity.pitch;

					//log("*** SJP: Leading target. LeadLevel: "$LeadFraction$" TAV.yaw: "$AimAssistParams.TargetAngularVelocity.yaw$" TAV.pitch: "$AimAssistParams.TargetAngularVelocity.pitch);
				}
			}
		}
	}

	if( Level.Game != None )
		TimeScale = 1 / Level.Game.GameSpeed;
	else
		TimeScale = 1.0f;

	// These variables are actually used to make the adjustments to the look rotation.  Scaled based on time
	FOVScaleYaw = FOVScale;
	FOVScalePitch = FOVScale;

	if( FOVScale < 0.98 )
	{
		// If zoomed in at all, attenuate yaw rotation substantially.
		FOVScaleYaw = FClamp( FOVScale * FOVScale, 0.1, 0.7 );	// Exponent it and clamp it.
	}

	aTurn = AngularVelocity.yaw * TimeScale * FOVScaleYaw * Lerp( FClamp( (Pawn.GroundSpeed - abs(aStrafe))/ Pawn.GroundSpeed, 0.0, Pawn.GroundSpeed ), StrafeLookYawDampen, 1.0 );
	aLookUp	= AngularVelocity.pitch * TimeScale * FOVScalePitch;
	aForward += aBaseY;

	// Set the max look speed in PlayerController
	Outer.MaxLookYawSpeed = FOVScaleYaw * LookYawMaxSpeed[LookYawAcceleration];
	Outer.MaxLookPitchSpeed = FOVScalePitch * LookPitchMaxSpeed[LookPitchAcceleration];

	// Handle walking.
	HandleWalking();
}

function float AccelerateAxis( float OldAxisVelocity, float CurrentAxisVelocity, float Rate, float DeltaTime )
{
	local float NewVelocity;
	local float NewVelocityDirection;

	// Immediately stop if the input velocity is zero
	if( abs(CurrentAxisVelocity) < 0.00001 )
	{
		return 0.0;
	}
	else
	{
		Rate = Rate * Abs(CurrentAxisVelocity);	// Rate of acceleration increases in conjunction with input velocity
		NewVelocityDirection = CurrentAxisVelocity / Abs(CurrentAxisVelocity);
		NewVelocity = NewVelocityDirection * FMin( Abs(CurrentAxisVelocity), Abs(OldAxisVelocity) + (Rate * DeltaTime) );
	}

	return NewVelocity;
}

defaultproperties
{
     DoubleClickTime=0.280000
	 LookAxisAcceleration = (yaw=0,pitch=0,roll=0)
	 JoyPegMinThreshold=0.9
	 bAimAssistRequiresInput = true
	 LeadAdhesionFactor = 0.7
	 LeadFrictionFactorYaw = 0.6
	 LeadFrictionFactorPitch = 0.6
	 StrafeLookYawDampen = 1.0
	 AimAssistTargetUpdateInterval = 0.25

	 LookYawAcceleration=2
	 LookPitchAcceleration=2

	 LookYawPegSpeed(0) = 40960
	 LookYawPegSpeed(1) = 45056
	 LookYawPegSpeed(2) = 49152
	 LookYawPegSpeed(3) = 53248
	 LookYawPegSpeed(4) = 57344

	 LookYawMaxSpeed(0) = 20480
	 LookYawMaxSpeed(1) = 22528
	 LookYawMaxSpeed(2) = 24576
	 LookYawMaxSpeed(3) = 26624
	 LookYawMaxSpeed(4) = 28672

	 LookPitchMaxSpeed(0) = 6144
	 LookPitchMaxSpeed(1) = 7168
	 LookPitchMaxSpeed(2) = 8192
	 LookPitchMaxSpeed(3) = 9216
	 LookPitchMaxSpeed(4) = 10240

	 LookYawAccelerationRate(0) = (Min=0.2,Max=1.5)
	 LookYawAccelerationRate(1) = (Min=0.5,Max=2.0)
	 LookYawAccelerationRate(2) = (Min=0.9,Max=2.8)
	 LookYawAccelerationRate(3) = (Min=2.0,Max=3.2)
	 LookYawAccelerationRate(4) = (Min=3.0,Max=3.6)

	 LookPitchAccelerationRate(0) = (Min=1.7,Max=2.2)
	 LookPitchAccelerationRate(1) = (Min=2.1,Max=2.6)
	 LookPitchAccelerationRate(2) = (Min=2.5,Max=3.0)
	 LookPitchAccelerationRate(3) = (Min=2.9,Max=3.4)
	 LookPitchAccelerationRate(4) = (Min=3.3,Max=3.8)
}
