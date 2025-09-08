//=============================================================================
// PawnAnimReloadCallback
//
//	This is a wrapper for BeginState and EndState functionality for an animation a pawn is running
//  It handles setting and resetting states related to reloading a weapon.
//
//=============================================================================
class PawnAnimReloadCallback extends PawnAnimExtra;



static function bool BeginAnim( AnimPawn aPawn )
{
	if ( aPawn.IsA( 'gbxPawn' ) )
	{
		gbxPawn(aPawn).StartThirdPersonReload();
		gbxPawn(aPawn).m_fWeaponRightHand = false;
		aPawn.Weapon.AttachToPawn( aPawn );
		return true;
	}

	return false;
}

static function bool EndAnim( AnimPawn aPawn, bool fNoStart, bool fInterrupt )
{
	if ( aPawn.IsA( 'gbxPawn' ) )
	{
		gbxPawn(aPawn).StopThirdPersonReload();
	}

	if ( aPawn != None && aPawn.IsA( 'gbxPawn' ) && aPawn.Weapon != None )
	{
		gbxPawn(aPawn).m_fWeaponRightHand = true;
		// don't initialize the weapon attachment since this had to have already been done for a reload to happen		
		aPawn.Weapon.AttachToPawn( aPawn, true );

		// TEMPORARY HACK: Weapon reloads are dependent on the viewmodel animation, which may be much longer than the 3rd person animation.
		// This means that AI-controlled pawns often appear to do nothing for several seconds while they wait for their (invisible) viewmodel
		// animation to finish playing.
		// So, for AI-controlled pawns in singleplayer, use the 3rd person reload animation to actually reload the weapon.
		//
		//if ( !aPawn.Level.Game.IsA( 'WargameMultiplayer' ) && !aPawn.IsHumanControlled() )
		if ( !aPawn.IsHumanControlled() )
		{
			aPawn.Weapon.ClientState = WS_ReadyToFire;
			aPawn.Weapon.PlayIdle();
			aPawn.Weapon.ReloadClip();
		}
		// END HACK

		return true;
	}

	return false;
}
