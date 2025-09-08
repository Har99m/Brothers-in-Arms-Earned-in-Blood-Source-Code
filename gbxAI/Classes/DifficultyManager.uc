//=============================================================================
// High-level manager of game difficulty.  This actor acts as an abstraction 
// layer for all of the little variables and settings throughout the system
// that must be tuned to affect the game's difficulty level.
//
// Author: Neil Johnson, Gearbox Software.
//=============================================================================
class DifficultyManager extends IDifficultyManager
	notplaceable;


//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
var EDifficulty Difficulty;
var int DifficultyAsInt;

// Protection Timer
var float InitialProtectionHumanSP[4];
var float SecondProtectionHumanSP[4];
var float VulnerableWindowHumanSP[4];
var Range InitialProtectionHumanMP;
var Range SecondProtectionHumanMP;
var Range VulnerableWindowHumanMP;
var Range InitialProtectionUS;
var Range SecondProtectionUS;
var Range VulnerableWindowUS;
var Range InitialProtectionGerman;
var Range SecondProtectionGerman;
var Range VulnerableWindowGerman;
var float ProtectionTimerTotalDur;

// Damage modifiers
var float BulletDamageModifierPlayerSP[4];
var float BulletDamageModifierUS[4];
var float BulletDamageModifierGerman[4];

var float ExplosiveDamageModifierPlayerSP[4];
var float ExplosiveDamageModifierUS[4];
var float ExplosiveDamageModifierGerman[4];

var float DamageModifierPlayerSP[4];
var float DamageModifierUS[4];
var float DamageModifierGerman[4];

// Suppression recovery rates
var float SuppressionDecayGray_Novice[4];
var float SuppressionDecayGray_Interm[4];
var float SuppressionDecayGray_Advanced[4];
var float SuppressionDecayGray_Veteran[4];
var float SuppressionDecayRed_Novice[4];
var float SuppressionDecayRed_Interm[4];
var float SuppressionDecayRed_Advanced[4];
var float SuppressionDecayRed_Veteran[4];

// Skill-based suppression 'magnifiers'
var float SuppressionMag_Novice[4];
var float SuppressionMag_Interm[4];
var float SuppressionMag_Advanced[4];
var float SuppressionMag_Veteran[4];

// Skill-based weapon accuracy modifiers
var float WeaponAccuracySkillMultiplier_Novice[4];
var float WeaponAccuracySkillMultiplier_Interm[4];
var float WeaponAccuracySkillMultiplier_Advanced[4];
var float WeaponAccuracySkillMultiplier_Veteran[4];

// Warning-shot viewkick and fatigue jog
var float WarningShotViewKickIntensity[4];
var float WarningShotFatigueJog[4];

// Fatigue recovery rates
var Range	FatigueRecovery_Novice, FatigueRecovery_Interm, FatigueRecovery_Advanced, FatigueRecovery_Veteran;

// Range multipliers
enum EMultiplierType
{
	MULT_ASCENDING, 
	MULT_DESCENDING
};

var const int DIFF_EASY, DIFF_NORMAL, DIFF_HARD, DIFF_AUTHENTIC;

//---------------------------------------------------------
//	SetDifficulty
//---------------------------------------------------------
function SetDifficulty( EDifficulty NewDifficulty )
{
	Difficulty = NewDifficulty;
	DifficultyAsInt = GetDifficultyAsInt();

	// Make sure the LevelInfo var matches ours.
	if ( Level.DifficultyLevel != NewDifficulty )
	{
		Level.DifficultyLevel = NewDifficulty;
	}

	DifficultyChanged();
}

//---------------------------------------------------------
//	GetDifficulty
//---------------------------------------------------------
function EDifficulty GetDifficulty()
{
	return Difficulty;
}

//---------------------------------------------------------
//	DifficultyChanged - INTERNAL USE ONLY
//---------------------------------------------------------
function DifficultyChanged()
{
	local Actor AnActor;

	// Change all the default values for each class type.
	UpdateMindDefault();
	UpdateWargamePawnDefault();
	UpdateFiringControllerDefault();
	UpdateUnitControllerAIDefault();
	UpdateGbxWeaponDefault();

	// Iterate over all Minds, UnitControllerAIs, FiringControllers, and gbxWeapons.
	// Change their various values based on the difficulty level.
	foreach DynamicActors( class'Actor', AnActor )
	{
		if ( AnActor.IsA( 'Mind' ) )
		{
			UpdateMind( Mind( AnActor ) );
		}
		if ( AnActor.IsA( 'WargamePawn' ) )
		{
			UpdateWargamePawn( WargamePawn( AnActor ) );
		}
		else if ( AnActor.IsA( 'gbxWeapon' ) )
		{
			UpdateGbxWeapon( gbxWeapon( AnActor ) );
		}
		else if ( AnActor.IsA( 'FiringControllerInfantry' ) )
		{
			UpdateFiringController( FiringControllerInfantry( AnActor ) );
		}
		else if ( AnActor.IsA( 'UnitControllerAI' ) )
		{
			UpdateUnitControllerAI( UnitControllerAI( AnActor ) );			
		}
	}
}

//---------------------------------------------------------
//	UpdateMindDefault - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateMindDefault()
{
	class'Mind'.Default.WeaponAccuracyModifierSP_Novice = WeaponAccuracySkillMultiplier_Novice[ DifficultyAsInt ];
	class'Mind'.Default.WeaponAccuracyModifierSP_Interm = WeaponAccuracySkillMultiplier_Interm[ DifficultyAsInt ];
	class'Mind'.Default.WeaponAccuracyModifierSP_Advanced = WeaponAccuracySkillMultiplier_Advanced[ DifficultyAsInt ];
	class'Mind'.Default.WeaponAccuracyModifierSP_Veteran = WeaponAccuracySkillMultiplier_Veteran[ DifficultyAsInt ];

	// These accuracy modifiers don't really need to apply to MG42 gunners, but here's the goods if necessary.
	//class'MindMG42Gunner'.Default.WeaponAccuracyModifierSP_Novice = WeaponAccuracySkillMultiplier_Novice[ DifficultyAsInt ];
	//class'MindMG42Gunner'.Default.WeaponAccuracyModifierSP_Interm = WeaponAccuracySkillMultiplier_Interm[ DifficultyAsInt ];
	//class'MindMG42Gunner'.Default.WeaponAccuracyModifierSP_Advanced = WeaponAccuracySkillMultiplier_Advanced[ DifficultyAsInt ];
	//class'MindMG42Gunner'.Default.WeaponAccuracyModifierSP_Veteran = WeaponAccuracySkillMultiplier_Veteran[ DifficultyAsInt ];

	// These accuracy modifiers don't really need to apply to Panzerfaust gunners, but here's the goods if necessary.
	//class'MindPanzerfaust'.Default.WeaponAccuracyModifierSP_Novice = WeaponAccuracySkillMultiplier_Novice[ DifficultyAsInt ];
	//class'MindPanzerfaust'.Default.WeaponAccuracyModifierSP_Interm = WeaponAccuracySkillMultiplier_Interm[ DifficultyAsInt ];
	//class'MindPanzerfaust'.Default.WeaponAccuracyModifierSP_Advanced = WeaponAccuracySkillMultiplier_Advanced[ DifficultyAsInt ];
	//class'MindPanzerfaust'.Default.WeaponAccuracyModifierSP_Veteran = WeaponAccuracySkillMultiplier_Veteran[ DifficultyAsInt ];
}

//---------------------------------------------------------
//	UpdateMind - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateMind( Mind aMind )
{
	aMind.WeaponAccuracyModifierSP_Novice = WeaponAccuracySkillMultiplier_Novice[ DifficultyAsInt ];
	aMind.WeaponAccuracyModifierSP_Interm = WeaponAccuracySkillMultiplier_Interm[ DifficultyAsInt ];
	aMind.WeaponAccuracyModifierSP_Advanced = WeaponAccuracySkillMultiplier_Advanced[ DifficultyAsInt ];
	aMind.WeaponAccuracyModifierSP_Veteran = WeaponAccuracySkillMultiplier_Veteran[ DifficultyAsInt ];
}

//---------------------------------------------------------
//	UpdateWargamePawnDefault - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateWargamePawnDefault()
{
	// Protection Timer settings
	class'gbxPlayerPawn'.Default.LongTimerDur = InitialProtectionHumanSP[ DifficultyAsInt ];
	class'InfantryUSA'.Default.LongTimerDur = GetAdjustedFloat( InitialProtectionUS, MULT_DESCENDING );
	class'InfantryGermany'.Default.LongTimerDur = GetAdjustedFloat( InitialProtectionGerman, MULT_ASCENDING );

	class'gbxPlayerPawn'.Default.ShortTimerDur = SecondProtectionHumanSP[ DifficultyAsInt ];
	class'InfantryUSA'.Default.ShortTimerDur = GetAdjustedFloat( SecondProtectionUS, MULT_DESCENDING );
	class'InfantryGermany'.Default.ShortTimerDur = GetAdjustedFloat( SecondProtectionGerman, MULT_ASCENDING );

	class'gbxPlayerPawn'.Default.VulnerableDur = VulnerableWindowHumanSP[ DifficultyAsInt ];
	class'InfantryUSA'.Default.VulnerableDur = GetAdjustedFloat( VulnerableWindowUS, MULT_ASCENDING );
	class'InfantryGermany'.Default.VulnerableDur = GetAdjustedFloat( VulnerableWindowGerman, MULT_ASCENDING );

	class'gbxPlayerPawn'.Default.TimerTotalDur = ProtectionTimerTotalDur;
	class'InfantryUSA'.Default.TimerTotalDur = ProtectionTimerTotalDur;
	class'InfantryGermany'.Default.TimerTotalDur = ProtectionTimerTotalDur;
	
	// Turn on protection for players.
	class'gbxPlayerPawn'.Default.bEnableProtectionTimers = true;
		
	// Turn off protection timers for USA/German AI pawns.	
	class'InfantryUSA'.Default.bEnableProtectionTimers = false;
	class'InfantryGermany'.Default.bEnableProtectionTimers = false;

	// Fatigue recovery rates.
	class'WargamePawn'.Default.FatigueRecovery_Novice		= GetAdjustedFloat( FatigueRecovery_Novice, MULT_ASCENDING );
	class'WargamePawn'.Default.FatigueRecovery_Interm		= GetAdjustedFloat( FatigueRecovery_Interm, MULT_ASCENDING );
	class'WargamePawn'.Default.FatigueRecovery_Advanced	= GetAdjustedFloat( FatigueRecovery_Advanced, MULT_ASCENDING );
	class'WargamePawn'.Default.FatigueRecovery_Veteran	= GetAdjustedFloat( FatigueRecovery_Veteran, MULT_ASCENDING );
}

//---------------------------------------------------------
//	UpdateWargamePawn - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateWargamePawn( WargamePawn WGPawn )
{
	// Protection Timer Settings.
	if ( WGPawn.IsA( 'gbxPlayerPawn' ) )
	{
		WGPawn.bEnableProtectionTimers = true;	// Turn on protection for players.
		WGPawn.LongTimerDur = InitialProtectionHumanSP[ DifficultyAsInt ];
		WGPawn.ShortTimerDur = SecondProtectionHumanSP[ DifficultyAsInt ];
		WGPawn.VulnerableDur = VulnerableWindowHumanSP[ DifficultyAsInt ];
	}
	else if ( WGPawn.IsA( 'InfantryUSA' ) ) 
	{
		WGPawn.bEnableProtectionTimers = false;	// Turn off protection for US AI pawns.
		WGPawn.LongTimerDur = GetAdjustedFloat( InitialProtectionUS, MULT_DESCENDING );
		WGPawn.ShortTimerDur = GetAdjustedFloat( SecondProtectionUS, MULT_DESCENDING );
		WGPawn.VulnerableDur = GetAdjustedFloat( VulnerableWindowUS, MULT_ASCENDING );
	}
	else if ( WGPawn.IsA( 'InfantryGermany' ) )
	{
		WGPawn.bEnableProtectionTimers = false;	// Turn off protection for German AI pawns.
		WGPawn.Default.LongTimerDur = GetAdjustedFloat( InitialProtectionGerman, MULT_ASCENDING );
		WGPawn.Default.ShortTimerDur = GetAdjustedFloat( SecondProtectionGerman, MULT_ASCENDING );
		WGPawn.VulnerableDur = GetAdjustedFloat( VulnerableWindowGerman, MULT_ASCENDING );
	}
	
	WGPawn.TimerTotalDur = ProtectionTimerTotalDur;
	WGPawn.ClearProtectionTimer();

	// Fatigue recovery rates.
	WGPawn.FatigueRecovery_Novice	= GetAdjustedFloat( FatigueRecovery_Novice, MULT_ASCENDING );
	WGPawn.FatigueRecovery_Interm	= GetAdjustedFloat( FatigueRecovery_Interm, MULT_ASCENDING );
	WGPawn.FatigueRecovery_Advanced	= GetAdjustedFloat( FatigueRecovery_Advanced, MULT_ASCENDING );
	WGPawn.FatigueRecovery_Veteran	= GetAdjustedFloat( FatigueRecovery_Veteran, MULT_ASCENDING );
}

//---------------------------------------------------------
//	UpdateUnitControllerAIDefault - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateUnitControllerAIDefault()
{
	// Suppression recovery rates.
	class'UnitControllerAI'.Default.SuppressionDecayGray_Novice		= SuppressionDecayGray_Novice[ DifficultyAsInt ];
	class'UnitControllerAI'.Default.SuppressionDecayGray_Interm		= SuppressionDecayGray_Interm[ DifficultyAsInt ];
	class'UnitControllerAI'.Default.SuppressionDecayGray_Advanced	= SuppressionDecayGray_Advanced[ DifficultyAsInt ];
	class'UnitControllerAI'.Default.SuppressionDecayGray_Veteran	= SuppressionDecayGray_Veteran[ DifficultyAsInt ];

	class'UnitControllerAI'.Default.SuppressionDecayRed_Novice		= SuppressionDecayRed_Novice[ DifficultyAsInt ];
	class'UnitControllerAI'.Default.SuppressionDecayRed_Interm		= SuppressionDecayRed_Interm[ DifficultyAsInt ];
	class'UnitControllerAI'.Default.SuppressionDecayRed_Advanced	= SuppressionDecayRed_Advanced[ DifficultyAsInt ];
	class'UnitControllerAI'.Default.SuppressionDecayRed_Veteran		= SuppressionDecayRed_Veteran[ DifficultyAsInt ];

	// Skill-based suppression 'magnifiers'.
	class'UnitControllerAI'.Default.SuppressionMag_Novice			= SuppressionMag_Novice[ DifficultyAsInt ];
	class'UnitControllerAI'.Default.SuppressionMag_Interm			= SuppressionMag_Interm[ DifficultyAsInt ];
	class'UnitControllerAI'.Default.SuppressionMag_Advanced			= SuppressionMag_Advanced[ DifficultyAsInt ];
	class'UnitControllerAI'.Default.SuppressionMag_Veteran			= SuppressionMag_Veteran[ DifficultyAsInt ];

	// Suppression recovery rates.
	class'UnitControllerAIInfantry'.Default.SuppressionDecayGray_Novice		= SuppressionDecayGray_Novice[ DifficultyAsInt ];
	class'UnitControllerAIInfantry'.Default.SuppressionDecayGray_Interm		= SuppressionDecayGray_Interm[ DifficultyAsInt ];
	class'UnitControllerAIInfantry'.Default.SuppressionDecayGray_Advanced	= SuppressionDecayGray_Advanced[ DifficultyAsInt ];
	class'UnitControllerAIInfantry'.Default.SuppressionDecayGray_Veteran	= SuppressionDecayGray_Veteran[ DifficultyAsInt ];

	class'UnitControllerAIInfantry'.Default.SuppressionDecayRed_Novice		= SuppressionDecayRed_Novice[ DifficultyAsInt ];
	class'UnitControllerAIInfantry'.Default.SuppressionDecayRed_Interm		= SuppressionDecayRed_Interm[ DifficultyAsInt ];
	class'UnitControllerAIInfantry'.Default.SuppressionDecayRed_Advanced	= SuppressionDecayRed_Advanced[ DifficultyAsInt ];
	class'UnitControllerAIInfantry'.Default.SuppressionDecayRed_Veteran		= SuppressionDecayRed_Veteran[ DifficultyAsInt ];

	// Skill-based suppression 'magnifiers'.
	class'UnitControllerAIInfantry'.Default.SuppressionMag_Novice			= SuppressionMag_Novice[ DifficultyAsInt ];
	class'UnitControllerAIInfantry'.Default.SuppressionMag_Interm			= SuppressionMag_Interm[ DifficultyAsInt ];
	class'UnitControllerAIInfantry'.Default.SuppressionMag_Advanced			= SuppressionMag_Advanced[ DifficultyAsInt ];
	class'UnitControllerAIInfantry'.Default.SuppressionMag_Veteran			= SuppressionMag_Veteran[ DifficultyAsInt ];
}

//---------------------------------------------------------
//	UpdateUnitControllerAI - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateUnitControllerAI( UnitControllerAI UnitConAI )
{
	// Suppression recovery rates.
	UnitConAI.SuppressionDecayGray_Novice		= SuppressionDecayGray_Novice[ DifficultyAsInt ];
	UnitConAI.SuppressionDecayGray_Interm		= SuppressionDecayGray_Interm[ DifficultyAsInt ];
	UnitConAI.SuppressionDecayGray_Advanced		= SuppressionDecayGray_Advanced[ DifficultyAsInt ];
	UnitConAI.SuppressionDecayGray_Veteran		= SuppressionDecayGray_Veteran[ DifficultyAsInt ];

	UnitConAI.SuppressionDecayRed_Novice		= SuppressionDecayRed_Novice[ DifficultyAsInt ];
	UnitConAI.SuppressionDecayRed_Interm		= SuppressionDecayRed_Interm[ DifficultyAsInt ];
	UnitConAI.SuppressionDecayRed_Advanced		= SuppressionDecayRed_Advanced[ DifficultyAsInt ];
	UnitConAI.SuppressionDecayRed_Veteran		= SuppressionDecayRed_Veteran[ DifficultyAsInt ];

	// Skill-based suppression 'magnifiers'.
	UnitConAI.SuppressionMag_Novice				= SuppressionMag_Novice[ DifficultyAsInt ];
	UnitConAI.SuppressionMag_Interm				= SuppressionMag_Interm[ DifficultyAsInt ];
	UnitConAI.SuppressionMag_Advanced			= SuppressionMag_Advanced[ DifficultyAsInt ];
	UnitConAI.SuppressionMag_Veteran			= SuppressionMag_Veteran[ DifficultyAsInt ];
}

//---------------------------------------------------------
//	UpdateFiringControllerDefault - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateFiringControllerDefault()
{
	// Unit skill modifiers.
	//class'FiringControllerInfantry'.Default.UnitSkillMod_Novice   = GetAdjustedInt( UnitSkillMod_Novice, MULT_ASCENDING );
	//class'FiringControllerInfantry'.Default.UnitSkillMod_Interm   = GetAdjustedInt( UnitSkillMod_Interm, MULT_ASCENDING );
	//class'FiringControllerInfantry'.Default.UnitSkillMod_Advanced = GetAdjustedInt( UnitSkillMod_Advanced, MULT_ASCENDING );
	//class'FiringControllerInfantry'.Default.UnitSkillMod_Veteran   = GetAdjustedInt( UnitSkillMod_Veteran, MULT_ASCENDING );
}

//---------------------------------------------------------
//	UpdateFiringController - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateFiringController( FiringControllerInfantry FC )
{
	// Unit skill modifiers.
	//FC.UnitSkillMod_Novice   = GetAdjustedInt( UnitSkillMod_Novice, MULT_ASCENDING );
	//FC.UnitSkillMod_Interm   = GetAdjustedInt( UnitSkillMod_Interm, MULT_ASCENDING );
	//FC.UnitSkillMod_Advanced = GetAdjustedInt( UnitSkillMod_Advanced, MULT_ASCENDING );
	//FC.UnitSkillMod_Veteran   = GetAdjustedInt( UnitSkillMod_Veteran, MULT_ASCENDING );
}

//---------------------------------------------------------
//	UpdateGbxWeaponDefault - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateGbxWeaponDefault()
{
	local int GameType;

	if ( Level.Game.IsA('WargameMultiplayer') )
	{
		GameType = 1;
	}
	else
	{
		GameType = 0;
	}
}

//---------------------------------------------------------
//	UpdateGbxWeapon - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateGbxWeapon( gbxWeapon Weapon )
{		
	if ( Level.Game.IsA('WargameMultiplayer') )
	{
	}
	else
	{
	}
}

//---------------------------------------------------------
//	GetMultiplier - INTERNAL USE ONLY
//---------------------------------------------------------
function float GetMultiplier( EMultiplierType MType )
{
	if ( MType == MULT_Ascending )
	{
		switch( Difficulty )
		{
			case DIFF_Easy:
				return 0.0;
			case DIFF_Normal:
				return 0.33;
			case DIFF_Hard:
				return 0.66;
			case DIFF_Authentic:
				return 1.0;
		}
	}
	else
	{
		switch( Difficulty )
		{
			case DIFF_Easy:
				return 1.0;
			case DIFF_Normal:
				return 0.66;
			case DIFF_Hard:
				return 0.33;
			case DIFF_Authentic:
				return 0.0;
		}
	}
}

//---------------------------------------------------------
//	GetAdjustedInt - INTERNAL USE ONLY
//---------------------------------------------------------
function int GetAdjustedInt( Range TheRange, EMultiplierType MType )
{
	return TheRange.Min + GetMultiplier( MType ) * ( TheRange.Max - TheRange.Min );
}

//---------------------------------------------------------
//	GetMultipliedInt - INTERNAL USE ONLY
//---------------------------------------------------------
function int GetMultipliedInt( Range TheRange, float Multiplier )
{
	return TheRange.Min + Multiplier * ( TheRange.Max - TheRange.Min );
}

//---------------------------------------------------------
//	GetAdjustedFloat - INTERNAL USE ONLY
//---------------------------------------------------------
function float GetAdjustedFloat( Range TheRange, EMultiplierType MType )
{
	return TheRange.Min + GetMultiplier( MType ) * ( TheRange.Max - TheRange.Min );
}

//---------------------------------------------------------
//	GetMultipliedFloat - INTERNAL USE ONLY
//---------------------------------------------------------
function float GetMultipliedFloat( Range TheRange, float Multiplier )
{
	return TheRange.Min + Multiplier * ( TheRange.Max - TheRange.Min );
}

//---------------------------------------------------------
//	GetDifficultyAsInt - INTERNAL USE ONLY
//---------------------------------------------------------
function int GetDifficultyAsInt()
{
	switch ( Difficulty )
	{
	case Diff_Easy: 
		return DIFF_EASY;
	case Diff_Normal:
		return DIFF_NORMAL;
	case Diff_Hard:
		return DIFF_HARD;
	case DIFF_Authentic:
		return DIFF_AUTHENTIC;
	}
}

//---------------------------------------------------------
//	AdjustDamage
//---------------------------------------------------------
// This function is called through the Pawn.TakeDamage() chain.  It adjusts the actual damage done by 
// shots based on what type of pawn the victim is.
function float AdjustDamage( int Damage, Pawn DamagedPawn, class<DamageType> DamageType )
{
	local float AdjDamage;
	//Log( " DifficultyManager::AdjustDamage() Damage="$Damage$" DamagedPawn="$DamagedPawn$" DamageType="$DamageType, 'MP' );
	
	if (Level.NetMode == NM_StandAlone)
	{
		if (DamageType.Default.m_bBulletDamage)
		{
			if ( DamagedPawn.IsA( 'gbxPlayerPawn' ) )
			{
				AdjDamage = BulletDamageModifierPlayerSP[ DifficultyAsInt ] * Damage;
			}
			else if ( DamagedPawn.IsA( 'InfantryUSA' ) )
			{
				AdjDamage = BulletDamageModifierUS[ DifficultyAsInt ] * Damage;
			}
			else if ( DamagedPawn.IsA( 'InfantryGermany' ) )
			{
				AdjDamage = BulletDamageModifierGerman[ DifficultyAsInt ] * Damage;
			}
			else
			{
				AdjDamage = Damage;
			}
		}
		else if (DamageType.Default.m_bExplosiveDamage)
		{
			if ( DamagedPawn.IsA( 'gbxPlayerPawn' ) )
			{
				AdjDamage = ExplosiveDamageModifierPlayerSP[ DifficultyAsInt ] * Damage;
			}
			else if ( DamagedPawn.IsA( 'InfantryUSA' ) )
			{
				AdjDamage = ExplosiveDamageModifierUS[ DifficultyAsInt ] * Damage;
			}
			else if ( DamagedPawn.IsA( 'InfantryGermany' ) )
			{
				AdjDamage = ExplosiveDamageModifierGerman[ DifficultyAsInt ] * Damage;
			}
			else
			{
				AdjDamage = Damage;
			}
		}
		else
		{
			if ( DamagedPawn.IsA( 'gbxPlayerPawn' ) )
			{
				AdjDamage = DamageModifierPlayerSP[ DifficultyAsInt ] * Damage;
			}
			else if ( DamagedPawn.IsA( 'InfantryUSA' ) )
			{
				AdjDamage = DamageModifierUS[ DifficultyAsInt ] * Damage;
			}
			else if ( DamagedPawn.IsA( 'InfantryGermany' ) )
			{
				AdjDamage = DamageModifierGerman[ DifficultyAsInt ] * Damage;
			}
			else
			{
				AdjDamage = Damage;
			}
		}
	}
	else
	{
		if ( DamagedPawn.IsA( 'gbxPlayerPawn' ) )
		{
			AdjDamage = DamageModifierPlayerSP[ DifficultyAsInt ] * Damage;
		}
		else if ( DamagedPawn.IsA( 'InfantryUSA' ) )
		{
			AdjDamage = DamageModifierUS[ DifficultyAsInt ] * Damage;
		}
		else if ( DamagedPawn.IsA( 'InfantryGermany' ) )
		{
			AdjDamage = DamageModifierGerman[ DifficultyAsInt ] * Damage;
		}
		else
		{
			AdjDamage = Damage;
		}
	}
	
	//Log( " DifficultyManager::AdjustDamage() AdjDamage="$AdjDamage, 'MP' );
	
	return AdjDamage;
}

//=========================================================
//	Polled functions
//=========================================================

//---------------------------------------------------------
//	CanDoOpBursts
//---------------------------------------------------------
function bool CanDoOpBursts( ESkillLevel SkillLevel )
{
	return true;
/*
	if ( Difficulty == DIFF_Easy )
	{
		// On EASY, only Advanced and Veteran Germans can do op-bursts.
		return ( SkillLevel > SKILL_Intermediate );
	}
	else
	{
		// On any other difficulty level, everyone except the most novice German units can do op-bursts.
		return ( SkillLevel > SKILL_Novice );
	}
*/
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	//---------------------------------------------
	// Protection Timer (all values in seconds)
	//
	InitialProtectionHumanSP[0]=8.4
	InitialProtectionHumanSP[1]=6.0
	InitialProtectionHumanSP[2]=3.6
	InitialProtectionHumanSP[3]=3.6
	//----
	SecondProtectionHumanSP[0]=7.2
	SecondProtectionHumanSP[1]=4.8
	SecondProtectionHumanSP[2]=2.4
	SecondProtectionHumanSP[3]=2.4
	//----
	VulnerableWindowHumanSP[0]=4.0
	VulnerableWindowHumanSP[1]=4.0
	VulnerableWindowHumanSP[2]=4.0
	VulnerableWindowHumanSP[3]=4.0

	InitialProtectionHumanMP=(Min=1.5,Max=4.0)
	SecondProtectionHumanMP=(Min=0.5,Max=1.5)
	VulnerableWindowHumanMP=(Min=0.0,Max=0.0)
	InitialProtectionUS=(Min=0.0,Max=0.0)
	SecondProtectionUS=(Min=0.0,Max=0.0)
	VulnerableWindowUS=(Min=0.0,Max=0.0)
	InitialProtectionGerman=(Min=0.0,Max=0.0)
	SecondProtectionGerman=(Min=0.0,Max=0.0)
	VulnerableWindowGerman=(Min=0.0,Max=0.0)
	ProtectionTimerTotalDur=40.0

	//---------------------------------------------
	// Suppression recovery rates
	//
	// G R A Y
	SuppressionDecayGray_Novice[0]=0.067	// 15 seconds
	SuppressionDecayGray_Novice[1]=0.077	// 13 seconds
	SuppressionDecayGray_Novice[2]=0.091	// 11 seconds
	SuppressionDecayGray_Novice[3]=0.091	// 11 seconds
	//----
	SuppressionDecayGray_Interm[0]=0.077	// 13 seconds
	SuppressionDecayGray_Interm[1]=0.091	// 11 seconds
	SuppressionDecayGray_Interm[2]=0.111	// 9 seconds
	SuppressionDecayGray_Interm[3]=0.111	// 9 seconds
	//----
	SuppressionDecayGray_Advanced[0]=0.091	// 11 seconds
	SuppressionDecayGray_Advanced[1]=0.111	// 9 seconds
	SuppressionDecayGray_Advanced[2]=0.143	// 7 seconds
	SuppressionDecayGray_Advanced[3]=0.143	// 7 seconds
	//----
	SuppressionDecayGray_Veteran[0]=0.111	// 9 seconds
	SuppressionDecayGray_Veteran[1]=0.143	// 7 seconds
	SuppressionDecayGray_Veteran[2]=0.200	// 5 seconds
	SuppressionDecayGray_Veteran[3]=0.200	// 5 seconds
	// R E D
	SuppressionDecayRed_Novice[0]=0.037
	SuppressionDecayRed_Novice[1]=0.037
	SuppressionDecayRed_Novice[2]=0.037
	SuppressionDecayRed_Novice[3]=0.037
	//----
	SuppressionDecayRed_Interm[0]=0.037
	SuppressionDecayRed_Interm[1]=0.037
	SuppressionDecayRed_Interm[2]=0.037
	SuppressionDecayRed_Interm[3]=0.037
	//----
	SuppressionDecayRed_Advanced[0]=0.037
	SuppressionDecayRed_Advanced[1]=0.037
	SuppressionDecayRed_Advanced[2]=0.037
	SuppressionDecayRed_Advanced[3]=0.037
	//----
	SuppressionDecayRed_Veteran[0]=0.037
	SuppressionDecayRed_Veteran[1]=0.037
	SuppressionDecayRed_Veteran[2]=0.037
	SuppressionDecayRed_Veteran[3]=0.037

	//---------------------------------------------
	// Skill-based suppression scalars: the amount of suppression "damage" applied per impulse based on the recipient's skill.
	//
	SuppressionMag_Novice[0]=1.6
	SuppressionMag_Novice[1]=0.83
	SuppressionMag_Novice[2]=0.7
	SuppressionMag_Novice[3]=0.625
	//----
	SuppressionMag_Interm[0]=0.7
	SuppressionMag_Interm[1]=0.625
	SuppressionMag_Interm[2]=0.55
	SuppressionMag_Interm[3]=0.5
	//----
	SuppressionMag_Advanced[0]=0.55
	SuppressionMag_Advanced[1]=0.5
	SuppressionMag_Advanced[2]=0.43
	SuppressionMag_Advanced[3]=0.4
	//----
	SuppressionMag_Veteran[0]=0.43
	SuppressionMag_Veteran[1]=0.4
	SuppressionMag_Veteran[2]=0.37
	SuppressionMag_Veteran[3]=0.34

	//---------------------------------------------
	// Skill-based weapon accuracy modifiers; when modifying the protection timer just isn't enough
	//
	WeaponAccuracySkillMultiplier_Novice[0]=1.4
	WeaponAccuracySkillMultiplier_Novice[1]=1.3
	WeaponAccuracySkillMultiplier_Novice[2]=1.0
	WeaponAccuracySkillMultiplier_Novice[3]=1.0
	//----
	WeaponAccuracySkillMultiplier_Interm[0]=1.3
	WeaponAccuracySkillMultiplier_Interm[1]=1.1
	WeaponAccuracySkillMultiplier_Interm[2]=0.9
	WeaponAccuracySkillMultiplier_Interm[3]=0.9
	//----
	WeaponAccuracySkillMultiplier_Advanced[0]=1.2
	WeaponAccuracySkillMultiplier_Advanced[1]=1.0
	WeaponAccuracySkillMultiplier_Advanced[2]=0.8
	WeaponAccuracySkillMultiplier_Advanced[3]=0.8
	//----
	WeaponAccuracySkillMultiplier_Veteran[0]=1.1
	WeaponAccuracySkillMultiplier_Veteran[1]=0.9
	WeaponAccuracySkillMultiplier_Veteran[2]=0.7
	WeaponAccuracySkillMultiplier_Veteran[3]=0.7

	//---------------------------------------------
	// Fatigue recovery rates
	//
//	FatigueRecovery_Novice=(Min=0.125,Max=0.125)
//	FatigueRecovery_Interm=(Min=0.154,Max=0.154)
//	FatigueRecovery_Advanced=(Min=0.182,Max=0.182)
//	FatigueRecovery_Veteran=(Min=0.25,Max=0.25)
	FatigueRecovery_Novice=(Min=0.063,Max=0.063)
	FatigueRecovery_Interm=(Min=0.077,Max=0.077)
	FatigueRecovery_Advanced=(Min=0.091,Max=0.091)
	FatigueRecovery_Veteran=(Min=0.125,Max=0.125)

	//---------------------------------------------
	// Damage modifiers
	//
	// GBX:PAD: Modifying the player damage modifier to make the easy game a little easier.
	BulletDamageModifierPlayerSP[0]=0.16	// Easy: ~4 shots
	BulletDamageModifierPlayerSP[1]=0.32	// Normal: ~4 shots
	BulletDamageModifierPlayerSP[2]=0.48	// Hard: ~4 shots
	BulletDamageModifierPlayerSP[3]=0.48	// Authentic: 1-2 shots
	BulletDamageModifierUS[0]=0.16
	BulletDamageModifierUS[1]=0.32
	BulletDamageModifierUS[2]=0.48
	BulletDamageModifierUS[3]=0.48
	BulletDamageModifierGerman[0]=1.0
	BulletDamageModifierGerman[1]=1.0
	BulletDamageModifierGerman[2]=1.0
	BulletDamageModifierGerman[3]=1.0

	ExplosiveDamageModifierPlayerSP[0]=0.36	// Easy: ~4 shots
	ExplosiveDamageModifierPlayerSP[1]=0.36	// Normal: ~4 shots
	ExplosiveDamageModifierPlayerSP[2]=0.36	// Hard: ~4 shots
	ExplosiveDamageModifierPlayerSP[3]=0.8	// Authentic: 1-2 shots
	ExplosiveDamageModifierUS[0]=0.5
	ExplosiveDamageModifierUS[1]=1.0
	ExplosiveDamageModifierUS[2]=1.0
	ExplosiveDamageModifierUS[3]=1.0
	ExplosiveDamageModifierGerman[0]=1.0
	ExplosiveDamageModifierGerman[1]=1.0
	ExplosiveDamageModifierGerman[2]=1.0
	ExplosiveDamageModifierGerman[3]=1.0

	DamageModifierPlayerSP[0]=0.36	// Easy: ~4 shots
	DamageModifierPlayerSP[1]=0.36	// Normal: ~4 shots
	DamageModifierPlayerSP[2]=0.36	// Hard: ~4 shots
	DamageModifierPlayerSP[3]=0.8	// Authentic: 1-2 shots
	DamageModifierUS[0]=1.0
	DamageModifierUS[1]=1.0
	DamageModifierUS[2]=1.0
	DamageModifierUS[3]=1.0
	DamageModifierGerman[0]=1.0
	DamageModifierGerman[1]=1.0
	DamageModifierGerman[2]=1.0
	DamageModifierGerman[3]=1.0

	//---------------------------------------------
	// Warning shot view-kick intensity and fatigue jog
	//
	WarningShotViewKickIntensity[0]=512.0
	WarningShotViewKickIntensity[1]=512.0
	WarningShotViewKickIntensity[2]=512.0
	WarningShotViewKickIntensity[3]=512.0

	WarningShotFatigueJog[0]=1.0
	WarningShotFatigueJog[1]=1.0
	WarningShotFatigueJog[2]=1.0
	WarningShotFatigueJog[3]=1.0

	DIFF_EASY=0
	DIFF_NORMAL=1
	DIFF_HARD=2
	DIFF_AUTHENTIC=3
}
