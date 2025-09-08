// PSV: 4/7/2005 Skirmish specific version 

class DifficultyManagerSkirmish extends DifficultyManager
	notplaceable;

var int					iSkillSets[3];		// These skill set values are only up to date since the last call to DifficutlyChanged()

// ACCURACY
var float				fAccuracyMultiplierMin;
var float				fAccuracyMultiplierMax;
var float				fInitialProtectionHumanMultiplierMin;
var float				fInitialProtectionHumanMultiplierMax;
var float				fSecondProtectionHumanMultiplierMin;
var float				fSecondProtectionHumanMultiplierMax;
var float				fVulnerableWindowHumanMultiplierMin;
var float				fVulnerableWindowHumanMultiplierMax;
var float				fFatigueRecoveryMultiplierMin;
var float				fFatigueRecoveryMultiplierMax;

// SUPPRESSION
var float				fSuppressionDecayGrayMultiplierMin;
var float				fSuppressionDecayGrayMultiplierMax;
var float				fSuppressionMagMultiplierMin;
var float				fSuppressionMagMultiplierMax;

// Override SP settings as necessary
// Eventually there will be support here for the difficutly sliders that are planned for the game: Supression, Accuracy, and Tactics
// Each one of these sliders will affect one or more of the rules defined in the base Difficulty Manager.

//---------------------------------------------------------
//	DifficultyChanged - INTERNAL USE ONLY
//---------------------------------------------------------
function DifficultyChanged()
{
	local Actor AnActor;

	Log( " DifficultyManagerSkirmish::DifficultyChanged()", 'MP' );
	
	// Get the latest skill set values from WargameSkirmish
	WargameSkirmish(Level.Game).GetSkillValues(iSkillSets);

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
	local int accuracySlider;
	local float accuracy, range;

	// This is the value from WargameSkirmish (set in the lobby) or during a defend game.
	accuracySlider = iSkillSets[0];
	
	range = fAccuracyMultiplierMax - fAccuracyMultiplierMin;
	accuracy = fAccuracyMultiplierMax - ((float(accuracySlider)/9) * range);

	Log( " DifficultyManagerSkirmish::UpdateMindDefault() accuracySlider="$accuracySlider$ " accuracy="$accuracy$" range="$range, 'MP' );

	class'Mind'.Default.WeaponAccuracyModifierSP_Novice = accuracy;
	class'Mind'.Default.WeaponAccuracyModifierSP_Interm = accuracy;
	class'Mind'.Default.WeaponAccuracyModifierSP_Advanced = accuracy;
	class'Mind'.Default.WeaponAccuracyModifierSP_Veteran = accuracy;
}

//---------------------------------------------------------
//	UpdateMind - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateMind( Mind aMind )
{
	local int accuracySlider;
	local float accuracy, range;

	Log( " DifficultyManagerSkirmish::UpdateMind()", 'MP' );

	// This is the value from WargameSkirmish (set in the lobby) or during a defend game.
	accuracySlider = iSkillSets[0];
	
	range = fAccuracyMultiplierMax - fAccuracyMultiplierMin;
	accuracy = fAccuracyMultiplierMax - ((float(accuracySlider)/9) * range);

	Log( " DifficultyManagerSkirmish::UpdateMind() accuracySlider="$accuracySlider$ " accuracy="$accuracy$" range="$range, 'MP' );

	aMind.WeaponAccuracyModifierSP_Novice = accuracy;
	aMind.WeaponAccuracyModifierSP_Interm = accuracy;
	aMind.WeaponAccuracyModifierSP_Advanced = accuracy;
	aMind.WeaponAccuracyModifierSP_Veteran = accuracy;
}

//---------------------------------------------------------
//	UpdateWargamePawnDefault - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateWargamePawnDefault()
{
	local int accuracySlider;
	local float Initialprotection, SecondProtection, FatigueRecoveryRate, range;

	Log( " DifficultyManager::UpdateWargamePawnDefault()", 'MP' );

	// This is the value from WargameSkirmish (set in the lobby) or during a defend game.
	accuracySlider = iSkillSets[0];
	
	range = fInitialProtectionHumanMultiplierMax - fInitialProtectionHumanMultiplierMin;
	Initialprotection = fInitialProtectionHumanMultiplierMax - ((float(accuracySlider)/9) * range);

	range = fSecondProtectionHumanMultiplierMax - fSecondProtectionHumanMultiplierMin;
	SecondProtection = fSecondProtectionHumanMultiplierMax - ((float(accuracySlider)/9) * range);

	Log( " DifficultyManagerSkirmish::UpdateWargamePawnDefault() accuracySlider="$accuracySlider$ " InitialProtection="$Initialprotection$" SecondProtection="$SecondProtection$" range="$range, 'MP' );

	// Protection Timer settings
	class'gbxPlayerPawn'.Default.LongTimerDur = InitialProtection;
	// These values are the same across the board
	class'InfantryUSA'.Default.LongTimerDur = GetAdjustedFloat( InitialProtectionUS, MULT_DESCENDING );
	class'InfantryGermany'.Default.LongTimerDur = GetAdjustedFloat( InitialProtectionGerman, MULT_ASCENDING );

	class'gbxPlayerPawn'.Default.ShortTimerDur = SecondProtection;
	// These values are the same across the board
	class'InfantryUSA'.Default.ShortTimerDur = GetAdjustedFloat( SecondProtectionUS, MULT_DESCENDING );
	class'InfantryGermany'.Default.ShortTimerDur = GetAdjustedFloat( SecondProtectionGerman, MULT_ASCENDING );

	// These values are the same across the board
	class'gbxPlayerPawn'.Default.VulnerableDur = VulnerableWindowHumanSP[ DifficultyAsInt ];
	class'InfantryUSA'.Default.VulnerableDur = GetAdjustedFloat( VulnerableWindowUS, MULT_ASCENDING );
	class'InfantryGermany'.Default.VulnerableDur = GetAdjustedFloat( VulnerableWindowGerman, MULT_ASCENDING );

	// These values are the same across the board
	class'gbxPlayerPawn'.Default.TimerTotalDur = ProtectionTimerTotalDur;
	class'InfantryUSA'.Default.TimerTotalDur = ProtectionTimerTotalDur;
	class'InfantryGermany'.Default.TimerTotalDur = ProtectionTimerTotalDur;
	
	// Turn on protection for players.
	class'gbxPlayerPawn'.Default.bEnableProtectionTimers = true;
	// Turn off protection timers for USA/German AI pawns.
	class'InfantryUSA'.Default.bEnableProtectionTimers = false;
	class'InfantryGermany'.Default.bEnableProtectionTimers = false;

	range = fFatigueRecoveryMultiplierMax - fFatigueRecoveryMultiplierMin;
	FatigueRecoveryRate = fFatigueRecoveryMultiplierMin + ((float(accuracySlider)/9) * range);

	Log( " DifficultyManagerSkirmish::UpdateWargamePawnDefault() accuracySlider="$accuracySlider$ " FatigueRecoveryRate="$FatigueRecoveryRate$" range="$range, 'MP' );

	// Fatigue recovery rates.
	class'WargamePawn'.Default.FatigueRecovery_Novice		= FatigueRecoveryRate;
	class'WargamePawn'.Default.FatigueRecovery_Interm		= FatigueRecoveryRate;
	class'WargamePawn'.Default.FatigueRecovery_Advanced	= FatigueRecoveryRate;
	class'WargamePawn'.Default.FatigueRecovery_Veteran	= FatigueRecoveryRate;
}

//---------------------------------------------------------
//	UpdateWargamePawn - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateWargamePawn( WargamePawn WGPawn )
{
	local int accuracySlider;
	local float Initialprotection, SecondProtection, FatigueRecoveryRate, range;

	Log( " DifficultyManager::UpdateWargamePawn() WGPawn="$WGPawn, 'MP' );

	// This is the value from WargameSkirmish (set in the lobby) or during a defend game.
	accuracySlider = iSkillSets[0];
	
	range = fInitialProtectionHumanMultiplierMax - fInitialProtectionHumanMultiplierMin;
	Initialprotection = fInitialProtectionHumanMultiplierMax - ((float(accuracySlider)/9) * range);

	range = fSecondProtectionHumanMultiplierMax - fSecondProtectionHumanMultiplierMin;
	SecondProtection = fSecondProtectionHumanMultiplierMax - ((float(accuracySlider)/9) * range);

	Log( " DifficultyManagerSkirmish::UpdateWargamePawn() accuracySlider="$accuracySlider$ " InitialProtection="$Initialprotection$" SecondProtection="$SecondProtection$" range="$range, 'MP' );

	// Protection Timer Settings.
	if ( WGPawn.IsA( 'gbxPlayerPawn' ) )
	{
		WGPawn.bEnableProtectionTimers = true;	// Turn on protection for players.
		WGPawn.LongTimerDur = InitialProtection;
		WGPawn.ShortTimerDur = SecondProtection;
		WGPawn.VulnerableDur = VulnerableWindowHumanSP[ DifficultyAsInt ];		// This value is the same across the board
	}
	else if ( Level.Game.IsPawnOnSameTeamAsPlayer( WGPawn ) )
	{
		WGPawn.bEnableProtectionTimers = false;	// Turn off protection for US AI pawns.
		WGPawn.LongTimerDur = GetAdjustedFloat( InitialProtectionUS, MULT_DESCENDING );
		WGPawn.ShortTimerDur = GetAdjustedFloat( SecondProtectionUS, MULT_DESCENDING );
		WGPawn.VulnerableDur = GetAdjustedFloat( VulnerableWindowUS, MULT_ASCENDING );
	}
	else if ( !Level.Game.IsPawnOnSameTeamAsPlayer( WGPawn ) )
	{
		WGPawn.bEnableProtectionTimers = false;	// Turn off protection for German AI pawns.
		WGPawn.Default.LongTimerDur = GetAdjustedFloat( InitialProtectionGerman, MULT_ASCENDING );
		WGPawn.Default.ShortTimerDur = GetAdjustedFloat( SecondProtectionGerman, MULT_ASCENDING );
		WGPawn.VulnerableDur = GetAdjustedFloat( VulnerableWindowGerman, MULT_ASCENDING );
	}
	
	WGPawn.TimerTotalDur = ProtectionTimerTotalDur;
	WGPawn.ClearProtectionTimer();

	range = fFatigueRecoveryMultiplierMax - fFatigueRecoveryMultiplierMin;
	FatigueRecoveryRate = fFatigueRecoveryMultiplierMin + ((float(accuracySlider)/9) * range);

	Log( " DifficultyManagerSkirmish::UpdateWargamePawn() accuracySlider="$accuracySlider$ " FatigueRecoveryRate="$FatigueRecoveryRate$" range="$range, 'MP' );

	// Fatigue recovery rates.
	WGPawn.FatigueRecovery_Novice	= FatigueRecoveryRate;
	WGPawn.FatigueRecovery_Interm	= FatigueRecoveryRate;
	WGPawn.FatigueRecovery_Advanced	= FatigueRecoveryRate;
	WGPawn.FatigueRecovery_Veteran	= FatigueRecoveryRate;
}

//---------------------------------------------------------
//	UpdateUnitControllerAIDefault - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateUnitControllerAIDefault()
{
	local int suppressionSlider;
	local float suppression, range;

	Log( " DifficultyManagerSkirmish::UpdateUnitControllerAIDefault()", 'MP' );

	// This is the value from WargameSkirmish (set in the lobby) or during a defend game.
	suppressionSlider = iSkillSets[2];
	
	range = fSuppressionDecayGrayMultiplierMax - fSuppressionDecayGrayMultiplierMin;
	suppression = fSuppressionDecayGrayMultiplierMin + ((float(suppressionSlider)/9) * range);

	Log( " DifficultyManagerSkirmish::UpdateUnitControllerAIDefault() suppressionSlider="$suppressionSlider$ " suppressionGrey="$suppression$" range="$range, 'MP' );
	
	// Suppression recovery rates.
	class'UnitControllerAI'.Default.SuppressionDecayGray_Novice		= suppression;
	class'UnitControllerAI'.Default.SuppressionDecayGray_Interm		= suppression;
	class'UnitControllerAI'.Default.SuppressionDecayGray_Advanced	= suppression;
	class'UnitControllerAI'.Default.SuppressionDecayGray_Veteran	= suppression;

	// Suppression recovery rates.
	class'UnitControllerAIInfantry'.Default.SuppressionDecayGray_Novice		= suppression;
	class'UnitControllerAIInfantry'.Default.SuppressionDecayGray_Interm		= suppression;
	class'UnitControllerAIInfantry'.Default.SuppressionDecayGray_Advanced	= suppression;
	class'UnitControllerAIInfantry'.Default.SuppressionDecayGray_Veteran	= suppression;

	range = fSuppressionMagMultiplierMax - fSuppressionMagMultiplierMin;
	suppression = fSuppressionMagMultiplierMax - ((float(suppressionSlider)/9) * range);

	Log( " DifficultyManagerSkirmish::UpdateUnitControllerAIDefault() suppressionSlider="$suppressionSlider$ " suppressionMag="$suppression$" range="$range, 'MP' );

	// Skill-based suppression 'magnifiers'.
	class'UnitControllerAI'.Default.SuppressionMag_Novice			= suppression;
	class'UnitControllerAI'.Default.SuppressionMag_Interm			= suppression;
	class'UnitControllerAI'.Default.SuppressionMag_Advanced			= suppression;
	class'UnitControllerAI'.Default.SuppressionMag_Veteran			= suppression;
	
	// Skill-based suppression 'magnifiers'.
	class'UnitControllerAIInfantry'.Default.SuppressionMag_Novice			= suppression;
	class'UnitControllerAIInfantry'.Default.SuppressionMag_Interm			= suppression;
	class'UnitControllerAIInfantry'.Default.SuppressionMag_Advanced			= suppression;
	class'UnitControllerAIInfantry'.Default.SuppressionMag_Veteran			= suppression;

	// These values are the same across the board
	class'UnitControllerAI'.Default.SuppressionDecayRed_Novice		= SuppressionDecayRed_Novice[ DifficultyAsInt ];
	class'UnitControllerAI'.Default.SuppressionDecayRed_Interm		= SuppressionDecayRed_Interm[ DifficultyAsInt ];
	class'UnitControllerAI'.Default.SuppressionDecayRed_Advanced	= SuppressionDecayRed_Advanced[ DifficultyAsInt ];
	class'UnitControllerAI'.Default.SuppressionDecayRed_Veteran		= SuppressionDecayRed_Veteran[ DifficultyAsInt ];

	// These values are the same across the board
	class'UnitControllerAIInfantry'.Default.SuppressionDecayRed_Novice		= SuppressionDecayRed_Novice[ DifficultyAsInt ];
	class'UnitControllerAIInfantry'.Default.SuppressionDecayRed_Interm		= SuppressionDecayRed_Interm[ DifficultyAsInt ];
	class'UnitControllerAIInfantry'.Default.SuppressionDecayRed_Advanced	= SuppressionDecayRed_Advanced[ DifficultyAsInt ];
	class'UnitControllerAIInfantry'.Default.SuppressionDecayRed_Veteran		= SuppressionDecayRed_Veteran[ DifficultyAsInt ];
}


//---------------------------------------------------------
//	UpdateUnitControllerAI - INTERNAL USE ONLY
//---------------------------------------------------------
function UpdateUnitControllerAI( UnitControllerAI UnitConAI )
{
	local int suppressionSlider;
	local float suppression, range;

	Log( " DifficultyManagerSkirmish::UpdateUnitControllerAI()", 'MP' );

	// This is the value from WargameSkirmish (set in the lobby) or during a defend game.
	suppressionSlider = iSkillSets[2];
	
	range = fSuppressionDecayGrayMultiplierMax - fSuppressionDecayGrayMultiplierMin;
	suppression = fSuppressionDecayGrayMultiplierMin + ((float(suppressionSlider)/9) * range);

	Log( " DifficultyManagerSkirmish::UpdateUnitControllerAI() suppressionSlider="$suppressionSlider$ " suppressionGrey="$suppression$" range="$range, 'MP' );
	
	// Suppression recovery rates.
	UnitConAI.SuppressionDecayGray_Novice		= suppression;
	UnitConAI.SuppressionDecayGray_Interm		= suppression;
	UnitConAI.SuppressionDecayGray_Advanced		= suppression;
	UnitConAI.SuppressionDecayGray_Veteran		= suppression;

	range = fSuppressionMagMultiplierMax - fSuppressionMagMultiplierMin;
	suppression = fSuppressionMagMultiplierMax - ((float(suppressionSlider)/9) * range);

	Log( " DifficultyManagerSkirmish::UpdateUnitControllerAIDefault() suppressionSlider="$suppressionSlider$ " suppressionMag="$suppression$" range="$range, 'MP' );

	// Skill-based suppression 'magnifiers'.
	UnitConAI.SuppressionMag_Novice				= suppression;
	UnitConAI.SuppressionMag_Interm				= suppression;
	UnitConAI.SuppressionMag_Advanced			= suppression;
	UnitConAI.SuppressionMag_Veteran			= suppression;

	// These values are the same across the board
	UnitConAI.SuppressionDecayRed_Novice		= SuppressionDecayRed_Novice[ DifficultyAsInt ];
	UnitConAI.SuppressionDecayRed_Interm		= SuppressionDecayRed_Interm[ DifficultyAsInt ];
	UnitConAI.SuppressionDecayRed_Advanced		= SuppressionDecayRed_Advanced[ DifficultyAsInt ];
	UnitConAI.SuppressionDecayRed_Veteran		= SuppressionDecayRed_Veteran[ DifficultyAsInt ];
}

//---------------------------------------------------------
//	AdjustDamage
//---------------------------------------------------------
// This function is called through the Pawn.TakeDamage() chain.  It adjusts the actual damage done by 
// shots based on what type of pawn the victim is.
function float AdjustDamage( int Damage, Pawn DamagedPawn, class<DamageType> DamageType )
{
	local float AdjDamage;
	Log( " DifficultyManagerSkirmish::AdjustDamage() Damage="$Damage$" DamagedPawn="$DamagedPawn$" DamageType="$DamageType, 'MP' );
	
	// 5/31/2005 MikeW wants the damage modifier always to be set to what the normal difficulty uses

	if (DamageType.Default.m_bBulletDamage)
	{
		if ( DamagedPawn.IsA( 'gbxPlayerPawn' ) )
		{
			AdjDamage = BulletDamageModifierPlayerSP[ DIFF_NORMAL ] * Damage;
		}
		else if ( Level.Game.IsPawnOnSameTeamAsPlayer( DamagedPawn ) )
		{
			AdjDamage = BulletDamageModifierUS[ DIFF_NORMAL ] * Damage;
		}
		else if ( !Level.Game.IsPawnOnSameTeamAsPlayer( DamagedPawn ) )
		{
			AdjDamage = BulletDamageModifierGerman[ DIFF_NORMAL ] * Damage;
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
			AdjDamage = ExplosiveDamageModifierPlayerSP[ DIFF_NORMAL ] * Damage;
		}
		else if ( Level.Game.IsPawnOnSameTeamAsPlayer( DamagedPawn ) )
		{
			AdjDamage = ExplosiveDamageModifierUS[ DIFF_NORMAL ] * Damage;
		}
		else if ( !Level.Game.IsPawnOnSameTeamAsPlayer( DamagedPawn ) )
		{
			AdjDamage = ExplosiveDamageModifierGerman[ DIFF_NORMAL ] * Damage;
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
			AdjDamage = DamageModifierPlayerSP[ DIFF_NORMAL ] * Damage;
		}
		else if ( Level.Game.IsPawnOnSameTeamAsPlayer( DamagedPawn ) )
		{
			AdjDamage = DamageModifierUS[ DIFF_NORMAL ] * Damage;
		}
		else if ( !Level.Game.IsPawnOnSameTeamAsPlayer( DamagedPawn ) )
		{
			AdjDamage = DamageModifierGerman[ DIFF_NORMAL ] * Damage;
		}
		else
		{
			AdjDamage = Damage;
		}
	}
	
	Log( " DifficultyManagerSkirmish::AdjustDamage() AdjDamage="$AdjDamage, 'MP' );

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
	//Log( " DifficultyManagerSkirmish::CanDoOpBursts() Difficulty="$Difficulty$" SkillLevel="$SkillLevel, 'MP' );

	// 5/31/2005 MikeW wants this to always be true.
	return true;
}

defaultproperties
{
	// ACCURACY
	fAccuracyMultiplierMin = 0.01			// veteran authentic ++
	fAccuracyMultiplierMax = 1.0			// easy novice
	fInitialProtectionHumanMultiplierMin = 1.0	// authentic
	fInitialProtectionHumanMultiplierMax = 5.0	// novice
	fSecondProtectionHumanMultiplierMin = 0.0	// authentic
	fSecondProtectionHumanMultiplierMax = 4.0	// novice
	fFatigueRecoveryMultiplierMin = 0.125		// novice
	fFatigueRecoveryMultiplierMax = 0.25		// veteran
	
	// SUPPRESSION
	fSuppressionDecayGrayMultiplierMin = 0.067	// easy novice
	fSuppressionDecayGrayMultiplierMax = 0.4	// veteran authentic 2.5 seconds
	fSuppressionMagMultiplierMin = 0.34	// veteran authentic ++
	fSuppressionMagMultiplierMax = 1.6		// easy novice
}