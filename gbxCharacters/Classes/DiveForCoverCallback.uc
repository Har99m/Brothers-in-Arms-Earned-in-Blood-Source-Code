class DiveForCoverCallback extends PawnAnimExtra;



static function bool BeginAnim( AnimPawn aPawn );

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterupt )
{
	local Vector DiveOffsetStanding;
	local Vector DiveOffsetCrouched;
	local Vector DiveOffset;
	local Rotator DiveRotationStanding;
	local Rotator DiveRotationCrouched;
	local Rotator DiveRotation;

	DiveOffsetStanding=Vect(297.049,-1.905,0.0);
	DiveOffsetCrouched=Vect(243.662,-0.368,0.0);
	DiveRotationStanding=Rot(0,16929,0);
	DiveRotationCrouched=Rot(0,17293,0);

	aPawn.log("****SJP: Pawn dived, updating rotation and location.", 'SJP' );

	if( WargamePawn( aPawn ) != None )
	{
		DiveOffset = aPawn.GetBoneCoords('Bip01').Origin - aPawn.Location;
		DiveRotation = aPawn.Rotation;

		if( aPawn.bIsCrouched )
		{
			DiveRotation.Yaw += DiveRotationCrouched.Yaw & 65535;
			aPawn.SetLocation( aPawn.Location + DiveOffset );
		}
		else
		{
			DiveRotation.Yaw += DiveRotationStanding.Yaw & 65535;
			aPawn.SetLocation( aPawn.Location + DiveOffset );
		}

		aPawn.SetRotation( DiveRotation );

		WargamePawn( aPawn ).PlayWaiting();

		return true;
	}

	return false;
}
