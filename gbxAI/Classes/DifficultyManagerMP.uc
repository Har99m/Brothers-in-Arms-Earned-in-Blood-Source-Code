// This MP specific version has its own settings 2004-04-27 JWS

class DifficultyManagerMP extends DifficultyManager
	notplaceable;

// UnitControllerAI suppression parameters
var Range PlayerShotSuppressionScalar;
var Range AIShotSuppressionScalar;
var Range OverallSuppressionScalarPlayer;
var Range OverallSuppressionScalarAI;

// FiringController parameters
var Range PauseTime_High_Novice;
var Range PauseTime_High_Interm;
var Range PauseTime_High_Advanced;
var Range PauseTime_High_Veteran;
var Range PauseTime_Low;

// Weapon parameters
var Range AIFireRateMultiplier;

// WargamePawn parameters
var float PlayerFootSpeed;

// More damage modifiers
var float DamageModifierPlayerMP[4];

// Op-burst maximum radius
var float MaxOpBurstDist;

function UpdateUnitControllerAIDefault()
{
	Super.UpdateUnitControllerAIDefault();

	class'UnitControllerAI'.Default.OverallSuppressionScalarPlayer = GetAdjustedFloat(OverallSuppressionScalarPlayer, MULT_DESCENDING);
	class'UnitControllerAI'.Default.OverallSuppressionScalarAI	   = GetAdjustedFloat(OverallSuppressionScalarAI,	  MULT_DESCENDING);
	class'UnitControllerAI'.Default.PlayerShotSuppressionScalar	   = GetAdjustedFloat(PlayerShotSuppressionScalar,	  MULT_DESCENDING);
	class'UnitControllerAI'.Default.AIShotSuppressionScalar		   = GetAdjustedFloat(AIShotSuppressionScalar,		  MULT_DESCENDING);
}

function UpdateUnitControllerAI( UnitControllerAI UnitConAI )
{
	Super.UpdateUnitControllerAI(UnitConAI);

	UnitConAI.OverallSuppressionScalarPlayer = GetAdjustedFloat(OverallSuppressionScalarPlayer, MULT_DESCENDING);
	UnitConAI.OverallSuppressionScalarAI	 = GetAdjustedFloat(OverallSuppressionScalarAI,		MULT_DESCENDING);
	UnitConAI.PlayerShotSuppressionScalar	 = GetAdjustedFloat(PlayerShotSuppressionScalar,	MULT_DESCENDING);
	UnitConAI.AIShotSuppressionScalar		 = GetAdjustedFloat(AIShotSuppressionScalar,		MULT_DESCENDING);
}

function UpdateFiringControllerDefault()
{
	Super.UpdateFiringControllerDefault();

	class'FiringControllerInfantry'.Default.PauseTime_Low			= PauseTime_Low;
	class'FiringControllerInfantry'.Default.PauseTime_High_Novice   = PauseTime_High_Novice;
	class'FiringControllerInfantry'.Default.PauseTime_High_Interm	= PauseTime_High_Interm;
	class'FiringControllerInfantry'.Default.PauseTime_High_Advanced	= PauseTime_High_Advanced;
	class'FiringControllerInfantry'.Default.PauseTime_High_Veteran	= PauseTime_High_Veteran;
}

function UpdateFiringController( FiringControllerInfantry FC )
{
	Super.UpdateFiringController(FC);

	FC.PauseTime_Low		   = PauseTime_Low;
	FC.PauseTime_High_Novice   = PauseTime_High_Novice;
	FC.PauseTime_High_Interm   = PauseTime_High_Interm;
	FC.PauseTime_High_Advanced = PauseTime_High_Advanced;
	FC.PauseTime_High_Veteran  = PauseTime_High_Veteran;
}

function UpdateGbxWeaponDefault()
{
	Super.UpdateGbxWeaponDefault();

	class'FireUSM1_'.Default.AIFireRateMP			*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
	class'FireUSM1Carbine'.Default.AIFireRateMP	*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
	class'FireUSBAR'.Default.AIFireRateMP			*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
	class'FireUSThompson'.Default.AIFireRateMP	*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
	class'FireUSColt1911_'.Default.AIFireRateMP	*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
	class'FireUSBazooka'.Default.AIFireRateMP		*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
	class'FireUSSpringfield'.Default.AIFireRateMP *= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);

	class'FireDEK98_'.Default.AIFireRateMP		*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
	class'FireDEK98Sniper'.Default.AIFireRateMP	*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
	class'FireDEMP40_'.Default.AIFireRateMP		*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
	class'FireDEMG42_'.Default.AIFireRateMP		*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
	class'FireDEHalftrackMG42_'.Default.AIFireRateMP		*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
	class'FireDEP38_'.Default.AIFireRateMP		*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
	class'FireDESTG44_'.Default.AIFireRateMP		*= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
}

function UpdateGbxWeapon( gbxWeapon Weapon )
{
	Super.UpdateGbxWeapon(Weapon);

	Weapon.FireMode[0].AIFireRateMP *= GetAdjustedFloat(AIFireRateMultiplier, MULT_ASCENDING);
}

function UpdateMindDefault()
{
	Super.UpdateMindDefault();

	class'Mind'.Default.CombatRadius_NoOpBurst = MaxOpBurstDist;
}

function UpdateMind( Mind aMind )
{
	aMind.CombatRadius_NoOpBurst = MaxOpBurstDist;
}

function UpdateWargamePawnDefault()
{
	Super.UpdateWargamePawnDefault();

	// GBX:naj - Overwrite settings from the Super with multiplayer-specific settings.
	class'gbxPlayerPawn'.Default.LongTimerDur = GetAdjustedFloat( InitialProtectionHumanMP, MULT_DESCENDING );
	class'gbxPlayerPawn'.Default.ShortTimerDur = GetAdjustedFloat( SecondProtectionHumanMP, MULT_DESCENDING );
	class'gbxPlayerPawn'.Default.VulnerableDur = GetAdjustedFloat( VulnerableWindowHumanMP, MULT_ASCENDING );

	class'gbxPlayerPawn'.Default.GroundSpeed = PlayerFootSpeed;

	class'gbxPlayerPawn'.Default.bEnableProtectionTimers = false;
	class'InfantryUSA'.Default.bEnableProtectionTimers = false;
	class'InfantryGermany'.Default.bEnableProtectionTimers = false;
}

function UpdateWargamePawn( WargamePawn WGPawn )
{
	Super.UpdateWargamePawn(WGPawn);

	if ( WGPawn.IsA( 'gbxPlayerPawn' ) )
	{
		WGPawn.GroundSpeed = PlayerFootSpeed;
	}

	WGPawn.bEnableProtectionTimers = false;
}

function float AdjustDamage( int Damage, Pawn DamagedPawn, class<DamageType> DamageType )
{
	// GBX:naj - assuming here that only human-controlled pawns get their damage adjusted in MP games.
	if ( DamagedPawn.IsA( 'gbxPlayerPawn' ) )
	{
		return DamageModifierPlayerMP[ DifficultyAsInt ] * Damage;
	}
	else
	{
		return Damage;
	}
}

//---------------------------------------------------------
//	CanDoOpBursts
//---------------------------------------------------------
function bool CanDoOpBursts( ESkillLevel SkillLevel )
{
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
}

defaultproperties
{
	// UnitControllerAI Suppression parameters
	// Not sure how these should be affected by overall difficulty...what does that even mean for us??? 2004-06-02 JWS

	PlayerShotSuppressionScalar=(Min=1.0,Max=1.0) // Reversing the player and AI suppression bonuses as of 2004-06-02 JWS
	AIShotSuppressionScalar=(Min=1.6,Max=1.6)	

	OverallSuppressionScalarPlayer=(Min=2.6,Max=2.6) // further increases 2004-06-03 JWS
	OverallSuppressionScalarAI=(Min=3.0,Max=3.0) // further increases 2004-06-03 JWS

	// FiringController parameters
	PauseTime_Low=(Min=0.5,Max=1.0) // making these 50% of values as of 2004-06-02 JWS
	PauseTime_High_Novice=(Min=5.0,Max=7.5)
	PauseTime_High_Interm=(Min=3.0,Max=6.0)
	PauseTime_High_Advanced=(Min=2.5,Max=5.0)
	PauseTime_High_Veteran=(Min=2.0,Max=4.0)

	// Weapon parameters
	AIFireRateMultiplier=(Min=1.0,Max=1.0) // we want AI guys to fire twice as often as before 2004-06-02 JWS

	// WargamePawn parameters
	PlayerFootSpeed=450.0

	// Damage modifiers
	DamageModifierPlayerMP[0]=0.36	// Easy: ~4 shots
	DamageModifierPlayerMP[1]=0.36	// Normal: ~4 shots
	DamageModifierPlayerMP[2]=0.36	// Hard: ~4 shots
	DamageModifierPlayerMP[3]=1.0	// Authentic: 1-2 shots

	//---------------------------------------------
	// Suppression recovery rates
	//
	// G R A Y
	SuppressionDecayGray_Novice[0]=0.04
	SuppressionDecayGray_Novice[1]=0.0532
	SuppressionDecayGray_Novice[2]=0.0664
	SuppressionDecayGray_Novice[3]=0.08
	//----
	SuppressionDecayGray_Interm[0]=0.07
	SuppressionDecayGray_Interm[1]=0.0832
	SuppressionDecayGray_Interm[2]=0.0964
	SuppressionDecayGray_Interm[3]=0.11
	//----
	SuppressionDecayGray_Advanced[0]=0.09
	SuppressionDecayGray_Advanced[1]=0.1032
	SuppressionDecayGray_Advanced[2]=0.1164
	SuppressionDecayGray_Advanced[3]=0.13
	//----
	SuppressionDecayGray_Veteran[0]=0.13
	SuppressionDecayGray_Veteran[1]=0.14
	SuppressionDecayGray_Veteran[2]=0.1498
	SuppressionDecayGray_Veteran[3]=0.16
	// R E D
	SuppressionDecayRed_Novice[0]=0.07
	SuppressionDecayRed_Novice[1]=0.0799
	SuppressionDecayRed_Novice[2]=0.0898
	SuppressionDecayRed_Novice[3]=0.1
	//----
	SuppressionDecayRed_Interm[0]=0.1
	SuppressionDecayRed_Interm[1]=0.1165
	SuppressionDecayRed_Interm[2]=0.1330
	SuppressionDecayRed_Interm[3]=0.15
	//----
	SuppressionDecayRed_Advanced[0]=0.125
	SuppressionDecayRed_Advanced[1]=0.1415
	SuppressionDecayRed_Advanced[2]=0.1580
	SuppressionDecayRed_Advanced[3]=0.175
	//----
	SuppressionDecayRed_Veteran[0]=0.15
	SuppressionDecayRed_Veteran[1]=0.1665
	SuppressionDecayRed_Veteran[2]=0.1830
	SuppressionDecayRed_Veteran[3]=0.2

	//---------------------------------------------
	// Skill-based suppression scalars: the amount of suppression "damage" applied per impulse based on the recipient's skill.
	//
	SuppressionMag_Novice[0]=1.6
	SuppressionMag_Novice[1]=1.6
	SuppressionMag_Novice[2]=1.6
	SuppressionMag_Novice[3]=1.6
	//----
	SuppressionMag_Interm[0]=1.5
	SuppressionMag_Interm[1]=1.5
	SuppressionMag_Interm[2]=1.5
	SuppressionMag_Interm[3]=1.5
	//----
	SuppressionMag_Advanced[0]=1.3
	SuppressionMag_Advanced[1]=1.3
	SuppressionMag_Advanced[2]=1.3
	SuppressionMag_Advanced[3]=1.3
	//----
	SuppressionMag_Veteran[0]=1.0
	SuppressionMag_Veteran[1]=1.0
	SuppressionMag_Veteran[2]=1.0
	SuppressionMag_Veteran[3]=1.0

	MaxOpBurstDist=4500.0f
}