//=============================================================================
// ItemPawnAnimInfo
//
//	This contains a class for storing the specific animation names a pawn must
//	run for the various actions that are dependant on the type of weapon a pawn
//	is carrying
//
//=============================================================================
class ItemPawnAnimInfo extends Info;



var		name	FireStandingSighted;
var		name	FireStandingWallFacing;
var		name	FireStandingWallFacingUrban;

var		name	FireCrouchedSighted;
var		name	FireCornerStandingLeft;
var		name	FireCornerStandingRight;
var		name	FireCornerCrouchedLeft;
var		name	FireCornerCrouchedRight;

var		name	FireCornerStandingLeftUrban;
var		name	FireCornerStandingRightUrban;

var		name	CycleStanding;
var		name	CycleCrouched;
var		name	CycleCrouchedCornerFiringLeft;
var		name	CycleCrouchedCornerFiringRight;

var		name	TurnLeftRelaxed;
var		name	TurnRightRelaxed;
var		name	TurnLeftCombatRelaxed;
var		name	TurnRightCombatRelaxed;
var		name	TurnLeftSighted;
var		name	TurnRightSighted;

var		name	WalkingForwardRelaxed;
var		name	WalkingForwardSighted;
var		name	WalkingForwardLimpLeft;
var		name	WalkingForwardLimpRight;
var		name	WalkingLeftRelaxed;
var		name	WalkingLeftSighted;
var		name	WalkingRightRelaxed;
var		name	WalkingRightSighted;
var		name	WalkingBackRelaxed;
var		name	WalkingBackSighted;

var		name	RunningForwardRelaxed;
var		name	RunningForwardSighted;
var		name	RunningForwardLimpLeft;
var		name	RunningForwardLimpRight;
var		name	RunningLeftRelaxed;
var		name	RunningLeftSighted;
var		name	RunningRightRelaxed;
var		name	RunningRightSighted;
var		name	RunningBackRelaxed;
var		name	RunningBackSighted;

var		name	StandingSprint;

var		name	CrouchedTurnLeftSighted;
var		name	CrouchedTurnRightSighted;

var		name	CrouchedCreepForwardRelaxed;
var		name	CrouchedCreepForwardSighted;
var		name	CrouchedCreepLeftRelaxed;
var		name	CrouchedCreepLeftSighted;
var		name	CrouchedCreepRightRelaxed;
var		name	CrouchedCreepRightSighted;
var		name	CrouchedCreepBackRelaxed;
var		name	CrouchedCreepBackSighted;

var		name	CrouchedSprint;

var		array<name>	MeleeAttack;

var 	name	ReloadStanding;
var		name	ReloadCrouched;
var		name	ReloadWallFacingCrouched;
var		name	ReloadWallFacingCrouchedLeft;
var		name	ReloadWallFacingCrouchedRight;
var		name	ReloadWallFacingStandingLeft;
var		name	ReloadWallFacingStandingRight;
var		name	ReloadCoverUrban;

var 	name	DeployStanding;
var		name	DeployCrouched;

var 	name	HolsterStanding;
var		name	HolsterCrouched;

var		array<name>	FlinchStanding;
var		array<name>	FlinchCrouched;

var		array<name>	IdleStandingNoCombat;
var		array<name>	IdleStandingAlert;
var		array<name>	IdleStandingSighted;
var		name	IdleStandingWallLeanPeekLeft;
var		name	IdleStandingWallLeanPeekRight;
var		name	IdleStandingWallLeanFireLeft;
var		name	IdleStandingWallLeanFireRight;
var		name	IdleStandingWallLeanFireLeftUrban;
var		name	IdleStandingWallLeanFireRightUrban;
var		array<name>	IdleStandingWallLeanLeft;
var		array<name>	IdleStandingWallLeanRight;
var		name	IdleStandingWallFacing;
var		name	IdleStandingWallFacingUrban;
var		name	IdleStandingBackToWall;

var		array<name>	IdleCrouchedNoCombat;
var		array<name>	IdleCrouchedRelaxed;
var		array<name>	IdleCrouchedSighted;
var		name	IdleCrouchedWallLeanPeekLeft;
var		name	IdleCrouchedWallLeanPeekRight;
var		name	IdleCrouchedWallLeanFireLeft;
var		name	IdleCrouchedWallLeanFireRight;
var		array<name>	IdleCrouchedWallLeanLeft;
var		array<name>	IdleCrouchedWallLeanRight;
var		array<name>	IdleCrouchedWallFacing;

var		name	IdleWallFacingPeek;

var		name	IdleFeedingMG42Idle;
var		name	IdleFeedingMG42Firing;
var		name	IdleSpottingMG42;

var		array<name>		IdleFlakVGunner;
var		array<name>		IdleFlakvLoaderLeft;
var		array<name>		IdleFlakvLoaderRight;

var		array<name>		IdlePak36Gunner;
var		array<name>		IdlePak36Loader;

var		name		IdlePak88Gunner;
var		name		IdlePak88Loader;
var		name		IdlePak88FuseSetter;
var		name		IdlePak88Spotter;

var		array<name>		IdleMortarGunner;
var		array<name>		IdleMortarLoaderLeft;
var		array<name>		IdleMortarLoaderRight;

var		name	ReloadFlakvLeft;
var		name	ReloadFlakvRight;

var		name	ReloadPak88FuseSetter;

var		name	ReloadPak36_;

var		name	StandingToCrouch;
var		name	StandingCoverFireToCrouchLeft;
var		name	StandingCoverFireToCrouchRight;
var		name	StandingPeekToCrouch;
var		name	StandingToCrouchFacingWall;
var		name	StandingToCrouchFacingWallUrban;

var		name	CrouchToStanding;
var		name	CrouchToStandingCoverFireLeft;
var		name	CrouchToStandingCoverFireRight;
var		name	CrouchToStandingPeek;
var		name	CrouchToStandingFacingWall;
var		name	CrouchToStandingFacingWallUrban;

var		array<name>	ReactToBulletsStanding;
var		array<name>	ReactToBulletsCrouched;
var		array<name>	ReactToBulletsLeftCornerCrouched;
var		array<name>	ReactToBulletsRightCornerCrouched;
var		array<name>	ReactToBulletsLeftCornerStanding;
var		array<name>	ReactToBulletsRightCornerStanding;

var		array<name> CombatReadyTransitions;
var		int		CurCombatReadyNdx;

// These are deprecated.
var		name	ThrowGrenadeStanding;
var		name	ThrowGrenadeCrouched;
var		name	ThrowGermanGrenadeStanding;
var		name	ThrowGermanGrenadeCrouched;

var		name	GrenadeStandingToCower;
var		name	GrenadeCrouchedToCower;
var		name	GrenadeStandingFromCower;
var		name	GrenadeCrouchedFromCower;
var		name	GrenadeCowering;

var		name	GrenadeReturnCrouched;
var		name	GrenadeReturnStanding;

var		name	WallFacingPeekIdle;

var		name	MountPeekLeftStanding;
var		name	MountPeekLeftCrouched;
var		name	MountPeekRightStanding;
var		name	MountPeekRightCrouched;
var		name	MountFireLeftCrouched;
var		name	MountFireRightCrouched;
var		name	MountFireLeftStanding;
var		name	MountFireRightStanding;

var		name	MountMG42Gunner;

var		name	DismountPeekLeftCrouched;
var		name	DismountPeekRightCrouched;
var		name	DismountPeekLeftStanding;
var		name	DismountPeekRightStanding;
var		name	DismountFireLeftCrouched;
var		name	DismountFireLeftStanding;
var		name	DismountFireRightCrouched;
var		name	DismountFireRightStanding;

var		name	DismountMG42Gunner;
var		name	DismountMG42GunnerTurn;

var		name	DismountFlakVGunner;
var		name	DismountFlakVLeftLoader;
var		name	DismountFlakVRightLoader;

var		name	DismountPak36Gunner;
var		name	DismountPak36Loader;

var		name	DismountPak88Gunner;
var		name	DismountPak88Loader;
var		name	DismountPak88FuseSetter;

var		name	DismountMortarGunner;
var		name	DismountMortarLeftLoader;
var		name	DismountMortarRightLoader;

var		name	SpottingMG42Point;

var		name	MountTankStuart30cal;
var		name	DismountTankStuart30cal;
var		name	MountTankSherman50cal;
var		name	DismountTankSherman50cal;

var		name	WallLeanCrouchedToStandingLeft;
var		name	WallLeanCrouchedToStandingRight;
var		name	WallLeanStandingToCrouchedLeft;
var		name	WallLeanStandingToCrouchedRight;
var		name	WallLeanStandingToStandingLeft;
var		name	WallLeanStandingToStandingRight;
var		name	WallLeanCrouchedToCrouchedLeft;
var		name	WallLeanCrouchedToCrouchedRight;
var		name	WallLeanCrouchedToStandingBack;
var		name	WallLeanStandingToStandingBack;

var		name	DismountWallLeanCrouchedToCrouchedLeft;
var		name	DismountWallLeanCrouchedToCrouchedRight;
var		name	DismountWallLeanCrouchedToStandingLeft;
var		name	DismountWallLeanCrouchedToStandingRight;
var		name	DismountWallLeanStandingToCrouchedLeft;
var		name	DismountWallLeanStandingToCrouchedRight;
var		name	DismountWallLeanStandingToStandingLeft;
var		name	DismountWallLeanStandingToStandingRight;

var		name	JumpInPlace;
var		name	RunningJump;

var		name	TNTMountAnim;
var		name	TNTPlantingAnim;
var		name	TNTDismountAnim;

var		array<name>	PlayerBlownDown;

var		string	WeaponAnimSet;

var		bool	m_fPlayCycleAnim;
var		bool	m_fReloadHandSwitch;

var		float	OffsetXFlakVGunnerDismount;
var		float	OffsetYFlakVGunnerDismount;
var		float	OffsetXFlakVLeftLoaderDismount;
var		float	OffsetYFlakVLeftLoaderDismount;
var		float	OffsetXFlakVRightLoaderDismount;
var		float	OffsetYFlakVRightLoaderDismount;

var		float	OffsetXPak36GunnerDismount;
var		float	OffsetYPak36GunnerDismount;
var		float	OffsetXPak36LoaderDismount;
var		float	OffsetYPak36LoaderDismount;

var		float	OffsetXMortarGunnerDismount;
var		float	OffsetYMortarGunnerDismount;
var		float	OffsetXMortarLeftLoaderDismount;
var		float	OffsetYMortarLeftLoaderDismount;
var		float	OffsetXMortarRightLoaderDismount;
var		float	OffsetYMortarRightLoaderDismount;

static function name PawnFireAnim( Pawn aPawn )
{
	local gbxPawn gbxP;

	gbxP = gbxPawn( aPawn );

	if (aPawn.bIsCrouched)
	{
		if ( gbxP.m_bCornerFiring )
		{
			if ( gbxP.m_MyLeanDirection == CDIR_Left )
				return Default.FireCornerCrouchedLeft;
			else
				return Default.FireCornerCrouchedRight;
		}

				return Default.FireCrouchedSighted;
		}
	else
	{
		if ( gbxP.m_bCornerFiring )
		{
			if (gbxP.Level.bUrbanCover)
			{
				if ( gbxP.m_MyLeanDirection == CDIR_Left )
					return Default.FireCornerStandingLeftUrban;
				else
					return Default.FireCornerStandingRightUrban;
			}
			else
			{
				if ( gbxP.m_MyLeanDirection == CDIR_Left )
					return Default.FireCornerStandingLeft;
				else
					return Default.FireCornerStandingRight;
			}
		}
		else if ( gbxP.m_bUsingCrouchedCover )
		{
			if (gbxP.Level.BaseUnitSkillLevel > SKILL_Intermediate)
			{
				if (gbxP.Level.NetMode != NM_StandAlone)
				{
					return Default.FireStandingWallFacing;
				}
				else
				{
					return Default.FireStandingWallFacingUrban;
				}
			}
			else
			{
				return Default.FireStandingWallFacing;
			}
		}

		return Default.FireStandingSighted;
	}

	return '';
}

static function bool PawnHasCycleAnim( Pawn aPawn )
{
	return Default.m_fPlayCycleAnim;
}

static function name PawnCycleAnim( Pawn aPawn )
{
	local gbxPawn gbxP;
	
	gbxP = gbxPawn( aPawn );

	if ( gbxP != None && gbxP.m_bCornerFiring && gbxP.bIsCrouched )
	{
		if ( gbxP.m_MyLeanDirection == CDIR_Left )
			return Default.CycleCrouchedCornerFiringLeft;
		else
			return Default.CycleCrouchedCornerFiringRight;
	}
	else
	if ( aPawn.bIsCrouched )
		return Default.CycleCrouched;
	else
		return Default.CycleStanding;
}

static function bool PawnReloadHandSwitch( Pawn aPawn )
{
	return Default.m_fReloadHandSwitch;
}

static function name PawnReloadAnim( Pawn aPawn )
{
	local gbxPawn gbxP;

	gbxP = gbxPawn( aPawn );

	if ( gbxP.Job == Job_Flakv_LeftLoader )
	{
		return Default.ReloadFlakvLeft;
	}
	else if ( gbxP.Job == Job_Flakv_RightLoader )
	{
		return Default.ReloadFlakvRight;
	}
	else if ( gbxP.Job == Job_Pak36_Loader )
	{
		return Default.ReloadPak36_;
	}
	else if (gbxP.Job == Job_PAK88_FuseSetter)
	{
		return Default.ReloadPak88FuseSetter;
	}
	else if ( gbxP.Job == Job_Mortar_Gunner || gbxP.Job == Job_Mortar_LeftLoader || gbxP.Job == Job_Mortar_RightLoader )
	{
		return '';	// Shouldn't call this function if on a Mortar--but hey!
	}

	if (gbxP.bIsCrouched)
	{
		if ( gbxP.m_bUsingCrouchedCover )
		{
			return Default.ReloadWallFacingCrouched;
		}
		else if ( gbxP.m_bCornerHunkered )
		{
			if ( gbxP.m_MyLeanDirection == CDIR_Left )
				return Default.ReloadWallFacingCrouchedLeft;
			else
				return Default.ReloadWallFacingCrouchedRight;
		}
		else
			return Default.ReloadCrouched;
	}
	else
	{
		if ( gbxP.m_bCornerHunkered && !gbxP.m_bStandingOverCorner )
		{
			if ( gbxP.m_bCornerFiring )
			{
				// Reloading while leaned out to fire (op-bursting).
				return Default.ReloadStanding;
			}
			else
			if ( gbxP.m_MyLeanDirection == CDIR_Left )
				return Default.ReloadWallFacingStandingLeft;
			else
				return Default.ReloadWallFacingStandingRight;
		}
		else if ((gbxP.Level.BaseUnitSkillLevel > SKILL_Intermediate) && gbxP.m_bUsingCrouchedCover)
		{
			if (gbxP.Level.NetMode != NM_StandAlone)
			{
				return Default.ReloadStanding;
			}
			else
			{
				return Default.ReloadCoverUrban;
			}
		}
		else
			return Default.ReloadStanding;
	}
}

static function name PawnDeployAnim( Pawn aPawn )
{
	local gbxPawn gbxP;

	gbxP = gbxPawn( aPawn );

	if (gbxP.bIsCrouched)
	{
		return Default.DeployCrouched;
	}
	else
	{
		return Default.DeployStanding;
	}
}

static function name PawnHolsterAnim( Pawn aPawn )
{
	local gbxPawn gbxP;

	gbxP = gbxPawn( aPawn );

	if (gbxP.bIsCrouched)
	{
		return Default.HolsterCrouched;
	}
	else
	{
		return Default.HolsterStanding;
	}
}

static function name PawnFlinchAnim( Pawn aPawn )
{
	local int nFlinch;

	// GBX:naj - no flinches while corner hunkered (yet).
	if ( gbxPawn( aPawn ).m_bCornerHunkered )
		return '';

	nFlinch = Rand( 8 ) % Default.FlinchCrouched.Length;
	if (aPawn.bIsCrouched)
		return Default.FlinchCrouched[nFlinch];
	else
		return Default.FlinchStanding[nFlinch];
}

static function name PawnIdleAnim( Pawn aPawn )
{
	local int nRandom, nIdle;
	local gbxPawn WGPawn;

	WGPawn = gbxPawn( aPawn );
	if (WGPawn == None)
		return Default.IdleStandingAlert[0];
		
	if (WGPawn.bIsLookingAtPlayer)
	{
		nRandom = Rand( 100 );
		if (nRandom <= 75)
		{
			if ((WGPawn.m_bCurIdleAnim == 0) && (WGPawn.m_bNumIdlePlays >= 5))
				nIdle = Rand( 1 );
			else
				nIdle = 0;
		}
		else if (nRandom <= 90)
		{
			if ((WGPawn.m_bCurIdleAnim == 1) && (WGPawn.m_bNumIdlePlays >= 5))
				nIdle = 0;
			else
				nIdle = 1;
		}
		else
		{
			if ((WGPawn.m_bCurIdleAnim == 2) && (WGPawn.m_bNumIdlePlays >= 5))
				nIdle = 0;
			else
				nIdle = 2;
		}
	}
	else
	{
		nRandom = Rand( 100 );
		if (nRandom <= 75)
		{
			nIdle = Rand( 100 ) % 3;
			if ((WGPawn.m_bCurIdleAnim == nIdle) && (WGPawn.m_bNumIdlePlays >= 5))
				nIdle = 0;
		}
		else if (nRandom <= 90)
		{
			if ((WGPawn.m_bCurIdleAnim == 3) && (WGPawn.m_bNumIdlePlays >= 5))
				nIdle = Rand( 2 );
			else
				nIdle = 3;
		}
		else
		{
			if ((WGPawn.m_bCurIdleAnim == 4) && (WGPawn.m_bNumIdlePlays >= 5))
				nIdle = Rand( 2 );
			else
				nIdle = 4 + Rand( 2 );
		}
	}

	if (WGPawn.m_bCurIdleAnim != nIdle)
		WGPawn.m_bNumIdlePlays = 1;
	else
		WGPawn.m_bNumIdlePlays++;
	WGPawn.m_bCurIdleAnim = nIdle;
	
	if ( WGPawn.m_bIsCowering )
	{
		return Default.GrenadeCowering;
	}
	else if ( WGPawn.m_bStandingOverCorner )
	{
		return Default.IdleStandingWallLeanFireLeft;
	}
	else if ( WGPawn.m_bStandPeeking )
	{
		return Default.IdleWallFacingPeek;
	}

	//NAC+
	//else if (aPawn.bIs88Special)
	//{
	//	if ( WGPawn.Job == Job_PAK88_Spotter )
	//	{
	//		return Default.IdlePak88Spotter;
	//	}
	//}
	//NAC-
	else if ( aPawn.bIsManningTurret )
	{		
		if ( WGPawn.Job == Job_Flakv_Gunner )
		{
			nIdle = Rand(3);
			return Default.IdleFlakvGunner[nIdle];
		}
		else
		if ( WGPawn.Job == Job_Flakv_LeftLoader )
		{
			nIdle = Rand(3);
			return Default.IdleFlakvLoaderLeft[nIdle];
		}
		else
		if ( WGPawn.Job == Job_Flakv_RightLoader )
		{
			nIdle = Rand(3);
			return Default.IdleFlakvLoaderRight[nIdle];
		}
		else
		if ( WGPawn.Job == Job_Pak36_Gunner )
		{
			return Default.IdlePak36Gunner[0];
		}
		else
		if ( WGPawn.Job == Job_Pak36_Loader )
		{
			nIdle = Rand(2);
			return Default.IdlePak36Loader[nIdle];
		}
		else
		if ( WGPawn.Job == Job_PAK88_FuseSetter )
		{
			return Default.IdlePak88FuseSetter;
		}

		else
		if ( WGPawn.Job == Job_PAK88_Gunner )
		{
			return Default.IdlePak88Gunner;
		}
		else
		if ( WGPawn.Job == Job_Mortar_Gunner )
		{			
			nIdle = Rand(3);
			return Default.IdleMortarGunner[nIdle];
		}
		else
		if ( WGPawn.Job == Job_Mortar_LeftLoader )
		{
			nIdle = Rand(3);
			return Default.IdleMortarLoaderLeft[nIdle];
		}
		else
		if ( WGPawn.Job == Job_Mortar_RightLoader )
		{
			nIdle = Rand(3);
			return Default.IdleMortarLoaderRight[nIdle];
		}		
		else
		{
			// Error.
			return '';
		}
	}
	
	if (aPawn.bIsCrouched)
	{
		if ( WGPawn.m_bCornerPeeking )
		{
			if ( WGPawn.m_MyLeanDirection == CDIR_Left )
				return Default.IdleCrouchedWallLeanPeekLeft;
			else
				return Default.IdleCrouchedWallLeanPeekRight;
		}
		else if ( WGPawn.m_bCornerFiring )
		{
			if ( WGPawn.m_MyLeanDirection == CDIR_Left )
				return Default.IdleCrouchedWallLeanFireLeft;
			else
				return Default.IdleCrouchedWallLeanFireRight;
		}
		else if ( WGPawn.m_bCornerHunkered )
		{
			nRandom = Rand(100);
			if (nRandom > 75)
			{
				if ( WGPawn.m_MyLeanDirection == CDIR_Left )
					nIdle = Rand(Default.IdleCrouchedWallLeanLeft.Length - 1);
				else
					nIdle = Rand(Default.IdleCrouchedWallLeanRight.Length - 1);
			}
			else
				nIdle = 0;

			if ( WGPawn.m_MyLeanDirection == CDIR_Left )
				return Default.IdleCrouchedWallLeanLeft[nIdle];
			else
				return Default.IdleCrouchedWallLeanRight[nIdle];
		}
		else if ( WGPawn.m_bUsingCrouchedCover )
		{
			nIdle = Rand(5);
			return Default.IdleCrouchedWallFacing[nIdle];
		}
		
		switch( aPawn.eWeaponAimedState )
		{
			case WAS_Relaxed:
				return Default.IdleCrouchedNoCombat[nIdle];
			case WAS_CombatRelaxed:
				return Default.IdleCrouchedRelaxed[nIdle];
			case WAS_AimedHip:
			case WAS_Sighted:
				return Default.IdleCrouchedSighted[nIdle];
		}
	}
	else
	{	
		if ( WGPawn.m_bCornerPeeking )
		{
			if ( WGPawn.m_MyLeanDirection == CDIR_Left )
				return Default.IdleStandingWallLeanPeekLeft;
			else
				return Default.IdleStandingWallLeanPeekRight;
		}
		else if ( WGPawn.m_bCornerFiring )
		{
			if ( WGPawn.Level.bUrbanCover )
			{
				if ( WGPawn.m_MyLeanDirection == CDIR_Left )
					return Default.IdleStandingWallLeanFireLeftUrban;
				else
					return Default.IdleStandingWallLeanFireRightUrban;
			}
			else
			{
				if ( WGPawn.m_MyLeanDirection == CDIR_Left )
					return Default.IdleStandingWallLeanFireLeft;
				else
					return Default.IdleStandingWallLeanFireRight;
			}
		}
		else if ( WGPawn.m_bCornerHunkered )
		{
			nRandom = Rand(100);
			if (nRandom > 75)
			{
				if ( WGPawn.m_MyLeanDirection == CDIR_Left )
					nIdle = Rand(Default.IdleStandingWallLeanLeft.Length - 1);
				else
					nIdle = Rand(Default.IdleStandingWallLeanRight.Length - 1);
			}
			else
				nIdle = 0;

			if ( WGPawn.m_MyLeanDirection == CDIR_Left )
				return Default.IdleStandingWallLeanLeft[nIdle];
			else
				return Default.IdleStandingWallLeanRight[nIdle];
		}
		else if ( WGPawn.m_bUsingCrouchedCover )
		{
			if (WGPawn.Level.BaseUnitSkillLevel > SKILL_Intermediate)
			{
				if (WGPawn.Level.NetMode != NM_StandAlone)
				{
					return Default.IdleStandingWallFacing;
				}
				else
				{
					return Default.IdleStandingWallFacingUrban;
				}
			}
			else
			{
				return Default.IdleStandingWallFacing;
			}
		}

		switch( aPawn.eWeaponAimedState )
		{
			case WAS_Relaxed:
				return Default.IdleStandingNoCombat[nIdle];
			case WAS_CombatRelaxed:
				return Default.IdleStandingAlert[nIdle];
			case WAS_AimedHip:
			case WAS_Sighted:
				return Default.IdleStandingSighted[nIdle];
		}
	}

	return '';
}

// GBX:naj - added 11/24/03
static function GetHunkeredTurnAnims( Pawn aPawn, out Name TurnLeftAnim, out Name TurnRightAnim )
{
	if ( gbxPawn( aPawn ).m_bCornerHunkered )
	{
		if ( aPawn.bIsCrouched )
		{
			if ( gbxPawn( aPawn ).m_MyLeanDirection == CDIR_Left )
			{
				TurnLeftAnim = Default.IdleCrouchedWallLeanLeft[0];
				TurnRightAnim = Default.IdleCrouchedWallLeanLeft[0];
			}
			else
			{
				TurnLeftAnim = Default.IdleCrouchedWallLeanRight[0];
				TurnRightAnim = Default.IdleCrouchedWallLeanRight[0];
			}
		}
		else
		{
			if ( gbxPawn( aPawn ).m_MyLeanDirection == CDIR_Left )
			{
				TurnLeftAnim = Default.IdleStandingWallLeanLeft[0];
				TurnRightAnim = Default.IdleStandingWallLeanLeft[0];
			}
			else
			{
				TurnLeftAnim = Default.IdleStandingWallLeanRight[0];
				TurnRightAnim = Default.IdleStandingWallLeanRight[0];
			}
		}
	}
}

static function name PawnCoverMountAnim( Pawn aPawn, int Direction, bool bStartCrouched, bool bEndCrouched )
{
	if ( Direction == 0 )
	{
		// Left
		if ( bStartCrouched && bEndCrouched )
			return Default.WallLeanCrouchedToCrouchedLeft;
		else
		if ( bStartCrouched && !bEndCrouched )
			return Default.WallLeanCrouchedToStandingLeft;
		else
		if ( !bStartCrouched && bEndCrouched )
			return Default.WallLeanStandingToCrouchedLeft;
		else
		{
			return Default.WallLeanStandingToStandingLeft;
		}
	}
	else
	{
		// Right
		if ( bStartCrouched && bEndCrouched )
			return Default.WallLeanCrouchedToCrouchedRight;
		else
		if ( bStartCrouched && !bEndCrouched )
			return Default.WallLeanCrouchedToStandingRight;
		else
		if ( !bStartCrouched && bEndCrouched )
			return Default.WallLeanStandingToCrouchedRight;
		else
		{
			return Default.WallLeanStandingToStandingRight;
		}
	}
}

static function name PawnCoverDismountAnim( int Direction, bool bStartCrouched, bool bEndCrouched )
{
	if ( Direction == 0 )
	{
		// Left
		if ( bStartCrouched && bEndCrouched )
			return Default.DismountWallLeanCrouchedToCrouchedLeft;
		else
		if ( bStartCrouched && !bEndCrouched )
			return Default.DismountWallLeanCrouchedToStandingLeft;
		else
		if ( !bStartCrouched && bEndCrouched )
			return Default.DismountWallLeanStandingToCrouchedLeft;
		else
		{
			return Default.DismountWallLeanStandingToStandingLeft;
		}
	}
	else
	{
		// Right
		if ( bStartCrouched && bEndCrouched )
			return Default.DismountWallLeanCrouchedToCrouchedRight;
		else
		if ( bStartCrouched && !bEndCrouched )
			return Default.DismountWallLeanCrouchedToStandingRight;
		else
		if ( !bStartCrouched && bEndCrouched )
			return Default.DismountWallLeanStandingToCrouchedRight;
		else
		{
			return Default.DismountWallLeanStandingToStandingRight;
		}
	}
}

static function name PawnPeekMountAnim( Pawn aPawn, int Direction )
{
	if ( Direction == 0 )
	{
		// Left
		if ( aPawn.bIsCrouched )
		{
			return Default.MountPeekLeftCrouched;
		}
		else
		{
			return Default.MountPeekLeftStanding;
		}
	}
	else
	{
		// Right
		if ( aPawn.bIsCrouched )
		{
			return Default.MountPeekRightCrouched;
		}
		else
		{
			return Default.MountPeekRightStanding;
		}
	}
}

static function name PawnCornerFireMountAnim( Pawn aPawn )
{
	if ( gbxPawn( aPawn ).m_MyLeanDirection == CDIR_Left )
	{
		// Left
		if ( aPawn.bIsCrouched )
		{
			return Default.MountFireLeftCrouched;
		}
		else
		{
			return Default.MountFireLeftStanding;
		}
	}
	else
	{
		// Right
		if ( aPawn.bIsCrouched )
		{
			return Default.MountFireRightCrouched;
		}
		else
		{
			return Default.MountFireRightStanding;
		}
	}
}

static function name PawnCornerFireDismountAnim( Pawn aPawn )
{
	if ( gbxPawn( aPawn ).m_MyLeanDirection == CDIR_Left )
	{
		// Left
		if ( aPawn.bIsCrouched )
		{
			return Default.DismountFireLeftCrouched;
		}
		else
		{
			return Default.DismountFireLeftStanding;
		}
	}
	else
	{
		// Right
		if ( aPawn.bIsCrouched )
		{
			return Default.DismountFireRightCrouched;
		}
		else
		{
			return Default.DismountFireRightStanding;
		}
	}
}

static function name PawnPeekDismountAnim( Pawn aPawn )
{
	if ( gbxPawn( aPawn ).m_MyLeanDirection == CDIR_Left )
	{
		if ( gbxPawn( aPawn ).bIsCrouched )
		{
			return Default.DismountPeekLeftCrouched;
		}
		else
		{
			return Default.DismountPeekLeftStanding;
		}
	}
	else
	{
		// Right
		if ( gbxPawn( aPawn ).bIsCrouched )
		{
			return Default.DismountPeekRightCrouched;
		}
		else
		{
			return Default.DismountPeekRightStanding;
		}
	}
}

static function bool SetPawnStandingSprintAnim( Pawn	aPawn )
{
	if (Default.StandingSprint == '')
		return false;

	if (gbxPawn( aPawn ) == None)
		return false;

	if (aPawn.MovementAnims[0] != Default.StandingSprint)
	{
		aPawn.bInitializeAnimation = false;
	}
	
	aPawn.MovementAnims[0] = Default.StandingSprint;
	aPawn.MovementAnims[2] = Default.StandingSprint;
	aPawn.MovementAnims[1] = Default.StandingSprint;
	aPawn.MovementAnims[3] = Default.StandingSprint;

	aPawn.TurnLeftAnim = Default.TurnLeftSighted;
	aPawn.TurnRightAnim = Default.TurnRightSighted;

	return true;
}

static function bool SetPawnRunningAnim( Pawn	aPawn )
{
	if (gbxPawn(aPawn) == None)
		return false;

	switch (aPawn.eWeaponAimedState)
	{
		case WAS_Relaxed:
			if (aPawn.MovementAnims[0] != Default.RunningForwardRelaxed)
			{
				aPawn.bInitializeAnimation = false;
			}
			aPawn.MovementAnims[0] = Default.RunningForwardRelaxed;
			aPawn.MovementAnims[2] = Default.RunningLeftRelaxed;
			aPawn.MovementAnims[1] = Default.RunningBackRelaxed;
			aPawn.MovementAnims[3] = Default.RunningRightRelaxed;
			aPawn.TurnLeftAnim = Default.TurnLeftRelaxed;
			aPawn.TurnRightAnim = Default.TurnRightRelaxed;
			break;

		case WAS_CombatRelaxed:
			if (aPawn.MovementAnims[0] != Default.RunningForwardRelaxed)
			{
				aPawn.bInitializeAnimation = false;
			}
			aPawn.MovementAnims[0] = Default.RunningForwardRelaxed;
			aPawn.MovementAnims[2] = Default.RunningLeftRelaxed;
			aPawn.MovementAnims[1] = Default.RunningBackRelaxed;
			aPawn.MovementAnims[3] = Default.RunningRightRelaxed;
			aPawn.TurnLeftAnim = Default.TurnLeftCombatRelaxed;
			aPawn.TurnRightAnim = Default.TurnRightCombatRelaxed;
			break;

		case WAS_AimedHip:
		case WAS_Sighted:
			if (aPawn.MovementAnims[0] != Default.RunningForwardSighted)
			{
				aPawn.bInitializeAnimation = false;
			}
			aPawn.MovementAnims[0] = Default.RunningForwardSighted;
			aPawn.MovementAnims[2] = Default.RunningLeftSighted;
			aPawn.MovementAnims[1] = Default.RunningBackSighted;
			aPawn.MovementAnims[3] = Default.RunningRightSighted;
			aPawn.TurnLeftAnim = Default.TurnLeftSighted;
			aPawn.TurnRightAnim = Default.TurnRightSighted;
			break;
	}

	if ( aPawn.GroundSpeed < aPawn.Default.GroundSpeed )
	{
		if (gbxPawn(aPawn).LimpState == 0)
			gbxPawn(aPawn).LimpState = (Rand( 6 ) % 3) + 1;
		if (gbxPawn(aPawn).LimpState == 1)
		{
			if (Default.RunningForwardLimpLeft == '')
				return false;
			if (aPawn.MovementAnims[0] != Default.RunningForwardLimpLeft)
			{
				aPawn.bInitializeAnimation = false;
			}
			aPawn.MovementAnims[0] = Default.RunningForwardLimpLeft;
		}
		else
		{
			if (Default.RunningForwardLimpRight == '')
				return false;
			if (aPawn.MovementAnims[0] != Default.RunningForwardLimpRight)
			{
				aPawn.bInitializeAnimation = false;
			}
			aPawn.MovementAnims[0] = Default.RunningForwardLimpRight;
		}
	}

	return true;
}

static function bool SetPawnWalkingAnim( Pawn	aPawn )
{
	if (gbxPawn( aPawn ) == None)
		return false;

	switch (aPawn.eWeaponAimedState)
	{
		case WAS_Relaxed:
			if (aPawn.MovementAnims[0] != Default.WalkingForwardRelaxed)
			{
				aPawn.bInitializeAnimation = false;
			}
			aPawn.MovementAnims[0] = Default.WalkingForwardRelaxed;
			aPawn.MovementAnims[2] = Default.WalkingLeftRelaxed;
			aPawn.MovementAnims[1] = Default.WalkingBackRelaxed;
			aPawn.MovementAnims[3] = Default.WalkingRightRelaxed;
			aPawn.TurnLeftAnim = Default.TurnLeftRelaxed;
			aPawn.TurnRightAnim = Default.TurnRightRelaxed;
			break;

		case WAS_CombatRelaxed:
			if (aPawn.MovementAnims[0] != Default.WalkingForwardRelaxed)
			{
				aPawn.bInitializeAnimation = false;
			}
			aPawn.MovementAnims[0] = Default.WalkingForwardRelaxed;
			aPawn.MovementAnims[2] = Default.WalkingLeftRelaxed;
			aPawn.MovementAnims[1] = Default.WalkingBackRelaxed;
			aPawn.MovementAnims[3] = Default.WalkingRightRelaxed;
			aPawn.TurnLeftAnim = Default.TurnLeftCombatRelaxed;
			aPawn.TurnRightAnim = Default.TurnRightCombatRelaxed;
			break;

		case WAS_AimedHip:
		case WAS_Sighted:
			if (aPawn.MovementAnims[0] != Default.WalkingForwardSighted)
			{
				aPawn.bInitializeAnimation = false;
			}
			aPawn.MovementAnims[0] = Default.WalkingForwardSighted;
			aPawn.MovementAnims[2] = Default.WalkingLeftSighted;
			aPawn.MovementAnims[1] = Default.WalkingBackSighted;
			aPawn.MovementAnims[3] = Default.WalkingRightSighted;
			aPawn.TurnLeftAnim = Default.TurnLeftSighted;
			aPawn.TurnRightAnim = Default.TurnRightSighted;
			break;
	}

	if ( aPawn.GroundSpeed < aPawn.Default.GroundSpeed )
	{
		if (gbxPawn(aPawn).LimpState == 0)
			gbxPawn(aPawn).LimpState = (Rand( 6 ) % 3) + 1;
		if (gbxPawn(aPawn).LimpState == 1)
		{
			if (Default.WalkingForwardLimpLeft == '')
				return false;
			if (aPawn.MovementAnims[0] != Default.WalkingForwardLimpLeft)
			{
				aPawn.bInitializeAnimation = false;
			}
			aPawn.MovementAnims[0] = Default.WalkingForwardLimpLeft;
		}
		else
		{
			if (Default.WalkingForwardLimpRight == '')
				return false;
			if (aPawn.MovementAnims[0] != Default.WalkingForwardLimpRight)
			{
				aPawn.bInitializeAnimation = false;
			}
			aPawn.MovementAnims[0] = Default.WalkingForwardLimpRight;
		}
	}

	if ( gbxPawn( aPawn ).m_bCornerHunkered && !gbxPawn( aPawn ).m_bStandingOverCorner )
	{
		aPawn.TurnLeftAnim = 'standing_wall_lean_idle';
		aPawn.TurnRightAnim = 'standing_wall_lean_idle';
	}

	return true;
}

static function bool SetPawnCrouchedSprintAnim( Pawn	aPawn )
{
	if (gbxPawn( aPawn ) == None)
		return false;

	if (Default.CrouchedSprint == '')
		return false;
	if (aPawn.MovementAnims[0] != Default.CrouchedSprint)
	{
		aPawn.bInitializeAnimation = false;
	}
	aPawn.MovementAnims[0] = Default.CrouchedSprint;
	aPawn.MovementAnims[2] = Default.CrouchedSprint;
	aPawn.MovementAnims[1] = Default.CrouchedSprint;
	aPawn.MovementAnims[3] = Default.CrouchedSprint;

	aPawn.TurnLeftAnim = Default.CrouchedTurnLeftSighted;
	aPawn.TurnRightAnim = Default.CrouchedTurnRightSighted;

	aPawn.bInitializeAnimation = false;
	
	return true;
}

static function bool SetPawnCrouchWalkingAnim( Pawn	aPawn )
{
	switch (aPawn.eWeaponAimedState)
	{
		case WAS_Relaxed:
		case WAS_CombatRelaxed:
			if (aPawn.MovementAnims[0] != Default.CrouchedCreepForwardRelaxed)
			{
				aPawn.bInitializeAnimation = false;
			}
			aPawn.MovementAnims[0] = Default.CrouchedCreepForwardRelaxed;
			aPawn.MovementAnims[2] = Default.CrouchedCreepLeftRelaxed;
			aPawn.MovementAnims[1] = Default.CrouchedCreepBackRelaxed;
			aPawn.MovementAnims[3] = Default.CrouchedCreepRightRelaxed;
			break;

		case WAS_AimedHip:
		case WAS_Sighted:
			if (aPawn.MovementAnims[0] != Default.CrouchedCreepForwardSighted)
			{
				aPawn.bInitializeAnimation = false;
			}
			aPawn.MovementAnims[0] = Default.CrouchedCreepForwardSighted;
			aPawn.MovementAnims[2] = Default.CrouchedCreepLeftSighted;
			aPawn.MovementAnims[1] = Default.CrouchedCreepBackSighted;
			aPawn.MovementAnims[3] = Default.CrouchedCreepRightSighted;
			break;
	}

	if ( gbxPawn( aPawn ).m_bCornerHunkered )
	{
		GetHunkeredTurnAnims( aPawn, aPawn.TurnLeftAnim, aPawn.TurnRightAnim );
	}
	else
	{
		aPawn.TurnLeftAnim = Default.CrouchedTurnLeftSighted;
		aPawn.TurnRightAnim = Default.CrouchedTurnRightSighted;
	}

	return true;
}

static function name PawnReactToBulletsAnim( Pawn	aPawn )
{
	local int nReaction;
	local gbxPawn gbxP;

	gbxP = gbxPawn( aPawn );
	if( aPawn.bIsManningTurret )
	{
		return '';
	}
	else if (aPawn.bIsCrouched)
	{		
		if ( gbxP.m_bCornerHunkered )
		{
			if ( !gbxP.m_bCornerFiring && !gbxP.m_bStandingOverCorner )
			{
				if ( gbxP.m_MyLeanDirection == CDIR_Left )
				{
					nReaction = Rand( 8 ) % Default.ReactToBulletsLeftCornerCrouched.Length;
					return Default.ReactToBulletsLeftCornerCrouched[nReaction];
				}
				else
				{
					nReaction = Rand( 8 ) % Default.ReactToBulletsRightCornerCrouched.Length;
					return Default.ReactToBulletsRightCornerCrouched[nReaction];
				}
			}
			else
			{
				return '';
			}
		}
		else
		{
			nReaction = Rand( 8 ) % Default.ReactToBulletsCrouched.Length;
			return Default.ReactToBulletsCrouched[nReaction];
		}
	}
	else
	{
		if ( gbxP.m_bCornerHunkered )
		{
			if ( !gbxP.m_bCornerFiring && !gbxP.m_bStandingOverCorner )
			{
				nReaction = Rand( 8 ) % Default.ReactToBulletsLeftCornerStanding.Length;
				if ( gbxP.m_MyLeanDirection == CDIR_Left )
				{
					nReaction = Rand( 8 ) % Default.ReactToBulletsLeftCornerStanding.Length;
					return Default.ReactToBulletsLeftCornerStanding[nReaction];
				}
				else
				{
					nReaction = Rand( 8 ) % Default.ReactToBulletsRightCornerStanding.Length;
					return Default.ReactToBulletsRightCornerStanding[nReaction];
				}
			}
			else
			{
				return '';
			}
		}
	else
	{
		nReaction = Rand( 8 ) % Default.ReactToBulletsStanding.Length;
		return Default.ReactToBulletsStanding[nReaction];
	}
}
}

/// These are deprecated
static function name PawnThrowGrenadeAnim( Pawn	aPawn )
{
	// For now, lets just use the standing animation to see how it works out.
//	if (aPawn.bIsCrouched)
//		return Default.ThrowGrenadeCrouched;
//	else
		return Default.ThrowGrenadeStanding;
}

static function name PawnThrowGermanGrenadeAnim( Pawn	aPawn )
{
	if (aPawn.bIsCrouched)
		return Default.ThrowGermanGrenadeCrouched;
	else
		return Default.ThrowGermanGrenadeStanding;
}
////

static function name PawnReturnGrenadeAnim( Pawn aPawn )
{
	if(aPawn.bIsCrouched)
		return Default.GrenadeReturnCrouched;
	else
		return Default.GrenadeReturnStanding;
}

static function name PawnGrenadeToCowerAnim( Pawn aPawn )
{
	if (aPawn.bIsCrouched)
		return Default.GrenadeCrouchedToCower;
	else
		return Default.GrenadeStandingToCower;
}

static function name PawnGrenadeFromCowerAnim( Pawn aPawn )
{
	if (aPawn.bIsCrouched)
		return Default.GrenadeCrouchedFromCower;
	else
		return Default.GrenadeStandingFromCower;
}

static function name PlayerBlownDownAnim()
{
	return Default.PlayerBlownDown[Rand(100) % Default.PlayerBlownDown.Length];
}

static function name PawnStandToCrouchAnim( Pawn aPawn, optional bool bFacingWall )
{
	if ( gbxPawn( aPawn ).m_bStandingOverCorner )
	{
		if ( gbxPawn( aPawn ).m_MyLeanDirection == CDIR_Left )
			return Default.StandingCoverFireToCrouchLeft;
		else
			return Default.StandingCoverFireToCrouchRight;
	}
	else if ( gbxPawn( aPawn ).m_bStandPeeking )
	{
		return Default.StandingPeekToCrouch;
	}
	else if ( bFacingWall || gbxPawn( aPawn ).m_bUsingCrouchedCover )
	{
		if (aPawn.Level.BaseUnitSkillLevel > SKILL_Intermediate)
		{
			if (aPawn.Level.NetMode != NM_StandAlone)
			{
				return Default.StandingToCrouchFacingWall;
			}
			else
			{
				return Default.StandingToCrouchFacingWallUrban;
			}
		}
		else
		{
			return Default.StandingToCrouchFacingWall;
		}
	}
	else
		return Default.StandingToCrouch;
}

static function name PawnCrouchToStandAnim( Pawn aPawn, optional bool bFacingWall )
{
	if ( gbxPawn( aPawn ).m_bStandingOverCorner )
	{
		if ( gbxPawn( aPawn ).m_MyLeanDirection == CDIR_Left )
			return Default.CrouchToStandingCoverFireLeft;
		else
			return Default.CrouchToStandingCoverFireRight;
	}
	else if ( gbxPawn( aPawn ).m_bStandPeeking )
	{
		return Default.CrouchToStandingPeek;
	}
	else if ( bFacingWall || gbxPawn( aPawn ).m_bUsingCrouchedCover )
	{
		if (aPawn.Level.BaseUnitSkillLevel > SKILL_Intermediate)
		{
			if (aPawn.Level.NetMode != NM_StandAlone)
			{
				return Default.CrouchToStandingFacingWall;
			}
			else
			{
				return Default.CrouchToStandingFacingWallUrban;
			}
		}
		else
		{
			return Default.CrouchToStandingFacingWall;
		}
	}
	else
		return Default.CrouchToStanding;
}

static function name PawnCrouchToStandingCoverAnim( Pawn aPawn )
{
	return Default.WallLeanCrouchedToStandingBack;
}

static function name PawnStandToStandingCoverAnim( Pawn aPawn )
{
	return Default.WallLeanStandingToStandingBack;
}

static function name MG42GunnerAnim( bool bIsMount, optional bool bNeedsTurn )
{
	if ( bIsMount )
		return Default.MountMG42Gunner;
	else if ( bNeedsTurn )
		return Default.DismountMG42GunnerTurn;
	else
		return Default.DismountMG42Gunner;
}

static function name MeleeAttackAnim( Pawn aPawn )
{
	local int RandInt;

	RandInt = Rand(Default.MeleeAttack.Length - 1);
	return Default.MeleeAttack[RandInt];
}

static function name TankStuart30calAnim( bool bIsMount )
{
	if ( bIsMount )
		return Default.MountTankStuart30cal;
	else
		return Default.DismountTankStuart30cal;
}

static function name TankSherman50calAnim( bool bIsMount )
{
	if ( bIsMount )
		return Default.MountTankSherman50cal;
	else
		return Default.DismountTankSherman50cal;
}

static function name FlakVGunnerDismountAnim( out float XOffset, out float YOffset, out Rotator RotOffset )
{
	XOffset = Default.OffsetXFlakVGunnerDismount;
	YOffset = Default.OffsetYFlakVGunnerDismount;
	RotOffset = Rot( 0, 32768, 0 );
	return Default.DismountFlakVGunner;
}

static function name FlakVLoaderDismountAnim( bool bIsLeftLoader, out float XOffset, out float YOffset, out Rotator RotOffset )
{
	if ( bIsLeftLoader )
	{
		XOffset = Default.OffsetXFlakVLeftLoaderDismount;
		YOffset = Default.OffsetYFlakVLeftLoaderDismount;
		RotOffset = Rot( 0, 32768, 0 );
		return Default.DismountFlakVLeftLoader;
	}
	else
	{
		XOffset = Default.OffsetXFlakVRightLoaderDismount;
		YOffset = Default.OffsetYFlakVRightLoaderDismount;
		RotOffset = Rot( 0, 32768, 0 );
		return Default.DismountFlakVRightLoader;
	}
}

static function name Pak88GunnerDismountAnim( out float XOffset, out float YOffset, out Rotator RotOffset )
{
	return Default.DismountPak88Gunner;
}

static function name Pak88LoaderDismountAnim(out float XOffset, out float YOffset, out Rotator RotOffset )
{

		return Default.DismountPak88Loader;

}

static function name Pak88FuseSetterDismountAnim(out float XOffset, out float YOffset, out Rotator RotOffset )
{

		return Default.DismountPak88FuseSetter;

}

static function name Pak36GunnerDismountAnim( out float XOffset, out float YOffset )
{
	XOffset = Default.OffsetXPak36GunnerDismount;
	YOffset = Default.OffsetYPak36GunnerDismount;
	return Default.DismountPak36Gunner;
}

static function name Pak36LoaderDismountAnim( out float XOffset, out float YOffset )
{
	XOffset = Default.OffsetXPak36LoaderDismount;
	YOffset = Default.OffsetYPak36LoaderDismount;
	return Default.DismountPak36Loader;
}


static function name MortarGunnerDismountAnim( out float XOffset, out float YOffset )
{
	XOffset = Default.OffsetXMortarGunnerDismount;
	YOffset = Default.OffsetYMortarGunnerDismount;
	return Default.DismountMortarGunner;
}

static function name MortarLoaderDismountAnim( bool bIsLeftLoader, out float XOffset, out float YOffset, out Rotator RotOffset )
{
	if ( bIsLeftLoader )
	{
		XOffset = Default.OffsetXMortarLeftLoaderDismount;
		YOffset = Default.OffsetYMortarLeftLoaderDismount;
		RotOffset = Rot( 0, 32768, 0 );
		return Default.DismountMortarLeftLoader;
	}
	else
	{
		XOffset = Default.OffsetXMortarRightLoaderDismount;
		YOffset = Default.OffsetYMortarRightLoaderDismount;
		RotOffset = Rot( 0, 32768, 0 );
		return Default.DismountMortarRightLoader;
	}
}

static function name PawnJumpInPlaceAnim()
{
	return Default.JumpInPlace;
}

static function name PawnRunningJumpAnim()
{
	return Default.RunningJump;
}

static function name PawnTNTMountAnim()
{
	return Default.TNTMountAnim;
}

static function name PawnTNTPlantingAnim()
{
	return Default.TNTPlantingAnim;
}

static function name PawnTNTDismountAnim()
{
	return Default.TNTDismountAnim;
}

static function name RelaxedTransitionAnim()
{
	// TBD: put this in TwoHand.uc
	return 'standing_combat_to_relaxed';
}

static function name CombatReadyTransitionAnim()
{
	// When randomly-chosen isn't good enough: seed a random index value, then increment it with each call,
	// to guarantee that three soldiers in the same unit do not play the same animation.
	local int ndx;
		
	// Seed the initial value.
	if ( Default.CurCombatReadyNdx == -1 )
	{
		Default.CurCombatReadyNdx = Rand( Default.CombatReadyTransitions.Length );
	}

	ndx = Default.CurCombatReadyNdx;
	Default.CurCombatReadyNdx = ( Default.CurCombatReadyNdx + 1 ) % Default.CombatReadyTransitions.Length;
	
	return Default.CombatReadyTransitions[ ndx ];	
}


defaultproperties
{
	CurCombatReadyNdx=-1
}

