class PlayerKnockDownCallback extends PawnAnimExtra;




static function bool BeginAnim( AnimPawn aPawn )
{
	local int	i;
	
	if( gbxPawn( aPawn ) != None )
	{
		gbxPawn( aPawn ).bSpecialCalcView = true;
		gbxPawn( aPawn ).bAttachCamToHead = true;
		gbxPlayerController( aPawn.Controller ).LimitPlayerInput( true );
		gbxPlayerController( aPawn.Controller ).CombatDesaturationAmount = 0;
		gbxPlayerController( aPawn.Controller ).flLastCombatDesatTime = 0.0;
		aPawn.AccelRate = 0.0;

		gbxPawn( aPawn ).StartTraumaSound();
		gbxPawn( aPawn ).BeginTraumaCam();
		for (i = 0; i < aPawn.ExtendedAttachments.Length; i++)
		{
			aPawn.ExtendedDetachment( aPawn.ExtendedAttachments[i].m_AttachedPart );
			aPawn.ExtendedAttachments[i].m_AttachedPart.bHidden = true;
		}
	}

	return true;
}

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterupt )
{
	local int	i;
	
	if( gbxPawn( aPawn ) != None )
	{
		gbxPawn( aPawn ).bSpecialCalcView = false;
		gbxPawn( aPawn ).bAttachCamToHead = false;
		gbxPlayerController( aPawn.Controller ).LimitPlayerInput( false );
		aPawn.accelRate = aPawn.default.AccelRate;
		gbxPawn( aPawn ).EndTraumaCam();

		for (i = 0; i < aPawn.ExtendedAttachments.Length; i++)
		{
			aPawn.ExtendedAttachment( aPawn.ExtendedAttachments[i].m_AttachedPart, aPawn.ExtendedAttachments[i].m_nmSocketName, aPawn.ExtendedAttachments[i].m_nmPartName );
		}
	}

	return true;
}
