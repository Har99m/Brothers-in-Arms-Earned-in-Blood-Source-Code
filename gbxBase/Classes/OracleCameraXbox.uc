class OracleCameraXbox extends OracleCamera;

simulated function ProcessInput( float DeltaTime, out float Theta, out float VerticalFloat )
{
	/*
		Process L/R & F/B button 
		This must be done first!  It could possibly modify ThetaBuffer, which we need up to date for the theta calculation.
	*/

	// Theta

	Theta = ThetaBuffer + FClamp( aStrafe / MAX_ASTRAFE, -1.0, 1.0 ) * MaxThetaRate * DeltaTime;

	// Vertical float

	VerticalFloat += FClamp( aForward / MAX_AFORWARD, -1.0, 1.0 ) * FloatAccelRate * DeltaTime;
	VerticalFloat = FClamp( VerticalFloat, MaxFloatDistanceZ, -MaxFloatDistanceZ );

	// update the PlayerController so that it will rotate based on input controls (mouse/joystick)
	UpdatePlayerControllerRotation(DeltaTime);

	LastaStrafe = aStrafe;
	LastaForward = aForward;
}

defaultproperties
{
	ZenithOffsetLerp=5.0
	MaxThetaRate=1.57
	ThetaAccelRate = 3.1415
	MaxFloatRate = 5000
	FloatAccelRate = 5000
	MaxOrbitTheta=3.2/// 1.74532 // About 100 degrees. Set to a little larger than Pi for a full orbit!
	CycleTargetTime=1.25
}