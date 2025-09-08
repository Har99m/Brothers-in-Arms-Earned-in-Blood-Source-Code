class InfantryGermany extends Infantry;

enum EDEBodyGore
{
	DEGoreHead,
	DEGoreLeftArm,
	DEGoreRightArm,
	DEGoreLeftLeg,
	DEGoreRightLeg
};

const GORE_CONSCRIPT_K98_NONE=0;
const GORE_CONSCRIPT_K98_LEFTSIDE=1;
const GORE_CONSCRIPT_K98_LEFTSIDEMASS=2;
const GORE_CONSCRIPT_K98_RIGHTSIDE=3;
const GORE_CONSCRIPT_K98_RIGHTSIDEMASS=4;
const GORE_CONSCRIPT_K98_LEGS=5;
const GORE_CONSCRIPT_MP40_NONE=6;
const GORE_CONSCRIPT_MP40_LEFTSIDE=7;
const GORE_CONSCRIPT_MP40_LEFTSIDEMASS=8;
const GORE_CONSCRIPT_MP40_RIGHTSIDE=9;
const GORE_CONSCRIPT_MP40_RIGHTSIDEMASS=10;
const GORE_CONSCRIPT_MP40_LEGS=11;
const GORE_INFANTRY_K98_NONE=12;
const GORE_INFANTRY_K98_LEFTSIDE=13;
const GORE_INFANTRY_K98_LEFTSIDEMASS=14;
const GORE_INFANTRY_K98_RIGHTSIDE=15;
const GORE_INFANTRY_K98_RIGHTSIDEMASS=16;
const GORE_INFANTRY_K98_LEGS=17;
const GORE_INFANTRY_MP40_NONE=18;
const GORE_INFANTRY_MP40_LEFTSIDE=19;
const GORE_INFANTRY_MP40_LEFTSIDEMASS=20;
const GORE_INFANTRY_MP40_RIGHTSIDE=21;
const GORE_INFANTRY_MP40_RIGHTSIDEMASS=22;
const GORE_INFANTRY_MP40_LEGS=23;
const GORE_PANZER_K98_NONE=24;
const GORE_PANZER_K98_LEFTSIDE=25;
const GORE_PANZER_K98_LEFTSIDEMASS=26;
const GORE_PANZER_K98_RIGHTSIDE=27;
const GORE_PANZER_K98_RIGHTSIDEMASS=28;
const GORE_PANZER_K98_LEGS=29;
const GORE_PANZER_MP40_NONE=30;
const GORE_PANZER_MP40_LEFTSIDE=31;
const GORE_PANZER_MP40_LEFTSIDEMASS=32;
const GORE_PANZER_MP40_RIGHTSIDE=33;
const GORE_PANZER_MP40_RIGHTSIDEMASS=34;
const GORE_PANZER_MP40_LEGS=35;
const GORE_PANZER_STURM_NONE=36;
const GORE_PANZER_STURM_LEFTSIDE=37;
const GORE_PANZER_STURM_LEFTSIDEMASS=38;
const GORE_PANZER_STURM_RIGHTSIDE=39;
const GORE_PANZER_STURM_RIGHTSIDEMASS=40;
const GORE_PANZER_STURM_LEGS=41;
const GORE_PARA_MP40_NONE=42;
const GORE_PARA_MP40_LEFTSIDE=43;
const GORE_PARA_MP40_LEFTSIDEMASS=44;
const GORE_PARA_MP40_RIGHTSIDE=45;
const GORE_PARA_MP40_RIGHTSIDEMASS=46;
const GORE_PARA_MP40_LEGS=47;
const GORE_PARA_STURM_NONE=48;
const GORE_PARA_STURM_LEFTSIDE=49;
const GORE_PARA_STURM_LEFTSIDEMASS=50;
const GORE_PARA_STURM_RIGHTSIDE=51;
const GORE_PARA_STURM_RIGHTSIDEMASS=52;
const GORE_PARA_STURM_LEGS=53;

var	array<string>		GoreTextureNames;

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
//	Uncomment this to turn off bone calculation on the face by default.
	SetSkeletalBranchExclusion( 'Blender' );
}
/*
// Don't play foot step sounds for Germans at the moment.
simulated function FootStepping(int side)
{
	//To get this function to work properly when the time comes,
	//remove the line "IsA("InfantryGermany") from WarGamePawn.uc
}
*/
simulated function FootTurnImpact(int side)
{
}

function Died(Controller Killer, class<DamageType> damageType, vector HitLocation)
{	
	Super.Died( Killer, damageType, HitLocation );
	
	if (Killer.bIsHumanPlayer)
		Level.NumKills += 1;
	else
		Level.NumAIKills += 1;
}

simulated function EnteringTacticalView()
{
//	TeamLogoShadow.ShadowActor = Self;
	TeamLogoShadow.SetProjectorActor( self );
}

simulated function LeavingTacticalView()
{
//	TeamLogoShadow.ShadowActor = None;
	TeamLogoShadow.SetProjectorActor( None );
}

event PreRenderActor()
{
	Super.PreRenderActor();
}

simulated function int GetNumGoreTextures()
{
	return PawnPackGoreClass.Static.GetNumPackGoreTextures();
}

simulated function Texture GetGoreTexture( int nLimb )
{
	return PawnPackGoreClass.Static.GetPackGoreTexture( nLimb );
/*
	switch( MyUnit.BaseSkillLevel )
	{
		case SKILL_Novice:
			return( GoreTextureNames[GORE_CONSCRIPT_K98_NONE + nLimb] );
			break;
		case SKILL_Intermediate:
			return( GoreTextureNames[GORE_INFANTRY_K98_NONE + nLimb] );
			break;
		case SKILL_Advanced:
			return( GoreTextureNames[GORE_PANZER_K98_NONE + nLimb] );
			break;
		case SKILL_Veteran:
			return( GoreTextureNames[GORE_PARA_MP40_NONE + nLimb] );
			break;
	}
*/
}

simulated function SetWeaponAnims( class<ItemPawnAnimInfo> AnimInfoClass, bool bUnlinkOldAnims )
{
	local	Texture	aModGrid;
	
	Super.SetWeaponAnims( AnimInfoClass, bUnlinkOldAnims );
	if ((Level.NetMode == NM_Standalone) && (PawnPackGoreClass == None))
	{
		if ((Weapon != None) && Weapon.IsA('gbxWeapon'))
		{
			switch( Level.BaseUnitSkillLevel )
			{
				case SKILL_Novice:
					PawnPackGoreClass = gbxWeapon(Weapon).DEPawnPackGoreClass[0];
					break;
				case SKILL_Intermediate:
					PawnPackGoreClass = gbxWeapon(Weapon).DEPawnPackGoreClass[1];
					break;
				case SKILL_Advanced:
					PawnPackGoreClass = gbxWeapon(Weapon).DEPawnPackGoreClass[2];
					break;
				case SKILL_Veteran:
					PawnPackGoreClass = gbxWeapon(Weapon).DEPawnPackGoreClass[3];
					break;
			}
			
			if (PawnPackGoreClass != None)
			{
				aModGrid = GetGoreTexture(0);
				if (aModGrid != None)
				{
					m_aModGrid = aModGrid;
				}
			}
		}
	}
}

simulated event PlayDying(class<DamageType> DamageType, vector HitLoc)
{
	local	int	nRandLimb;
	local	Texture	aModGrid;
	
	Super.PlayDying( DamageType, HitLoc );

	if (DamageType.Default.m_bExplosiveDamage && !(Level.bNoGore))
	{
		nRandLimb = Rand( GetNumGoreTextures() );
		aModGrid = GetGoreTexture(nRandLimb);
		if (aModGrid != None)
		{
			m_aModGrid = aModGrid;
		}
		if (PawnPackGoreClass != None)
		{
			m_aHeadHandEnable = PawnPackGoreClass.Static.GetPackGoreHandState( nRandLimb );
		}
	}
	
	// In case the player is in tactical view when I die.
	LeavingTacticalView();
}

simulated event PostRespawnPlay()
{
	Super.PostRespawnPlay();
	
	Health = Default.Health;

	RequiredEquipment[0]=Default.RequiredEquipment[0];
}

defaultproperties
{

	StepWaterCueName=""
	StepWaterCueName_ST=""
	WadeWaterCueName=""
	WadeWaterCueName_ST=""

//	Mesh=Mesh'K_character_de.de_conscript_body' //SJP: Temp fix until body groups work
	Mesh=None
//	LandGrunt=MaleSounds.land10
	RequiredEquipment[0]="gbxInventory.WeapDEK98_"
	Menuname="Soldier"

	MaxKarmaSeconds=10
	MinSecsBeforeDisappear=20

	Health=100

	HeadMinPitch=-8000
	HeadMaxPitch=8000
	HeadMinYaw=-10000
	HeadMaxYaw=10000

	EyeMaxDeltaInside=2000
	EyeMaxDeltaOutside=4000
	EyeMaxDeltaUp=800
	EyeMaxDeltaDown=500
	LeftEyeYawOffset=0
	LeftEyePitchOffset=0
	RightEyeYawOffset=0
	RightEyePitchOffset=0

	MyInWorldIconClass="gbxCharacters.InWorldSoldierIconGermany"
	HitGroundGrenadeFuseMod=2.0

	G_MaxTargetRange=1536.0
	G_RangeAccuracyMod=(Min=0.75,Max=2.0)
	G_LobAccuracyMod=(Min=0,Max=200)
	//G_MaxLobHeight=1280.0	
	G_MaxLobHeight=700.0
	G_FrustrationFactor=1.0
	G_MinLobYaw=21844 // ~ 120 deg
	m_flPlayerInterestDistance=0
	fPlayerLookAtInterval=-1.0
	m_flPlayerLookAtDotProduct=0.0

	bPawnBlinks=false
	bPawnLooksAtTargets=false
	PawnTeam=TEAM_German

	myInspectorClass=class'gbxCharacters.gbxInspectorInfantryGermany'

	fUseGorePackShader=true

	MeleeDamage=40.0
	
	GoreTextureNames(0)="t_character_de.grids.conscript_k98"
	GoreTextureNames(1)="t_character_de.grids.conscript_k98_leftside"
	GoreTextureNames(2)="t_character_de.grids.conscript_k98_leftsidemass"
	GoreTextureNames(3)="t_character_de.grids.conscript_k98_rightside"
	GoreTextureNames(4)="t_character_de.grids.conscript_k98_rightsidemass"
	GoreTextureNames(5)="t_character_de.grids.conscript_k98_legs"
	GoreTextureNames(6)="t_character_de.grids.conscript_mp40"
	GoreTextureNames(7)="t_character_de.grids.conscript_mp40_leftside"
	GoreTextureNames(8)="t_character_de.grids.conscript_mp40_leftsidemass"
	GoreTextureNames(9)="t_character_de.grids.conscript_mp40_rightside"
	GoreTextureNames(10)="t_character_de.grids.conscript_mp40_rightsidemass"
	GoreTextureNames(11)="t_character_de.grids.conscript_mp40_legs"
	GoreTextureNames(12)="t_character_de.grids.infantry_k98"
	GoreTextureNames(13)="t_character_de.grids.infantry_k98_leftside"
	GoreTextureNames(14)="t_character_de.grids.infantry_k98_leftsidemass"
	GoreTextureNames(15)="t_character_de.grids.infantry_k98_rightside"
	GoreTextureNames(16)="t_character_de.grids.infantry_k98_rightsidemass"
	GoreTextureNames(17)="t_character_de.grids.infantry_k98_legs"
	GoreTextureNames(18)="t_character_de.grids.infantry_mp40"
	GoreTextureNames(19)="t_character_de.grids.infantry_mp40_leftside"
	GoreTextureNames(20)="t_character_de.grids.infantry_mp40_leftsidemass"
	GoreTextureNames(21)="t_character_de.grids.infantry_mp40_rightside"
	GoreTextureNames(22)="t_character_de.grids.infantry_mp40_rightsidemass"
	GoreTextureNames(23)="t_character_de.grids.infantry_mp40_legs"
	GoreTextureNames(24)="t_character_de.grids.panzer_k98"
	GoreTextureNames(25)="t_character_de.grids.panzer_k98_leftside"
	GoreTextureNames(26)="t_character_de.grids.panzer_k98_leftsidemass"
	GoreTextureNames(27)="t_character_de.grids.panzer_k98_rightside"
	GoreTextureNames(28)="t_character_de.grids.panzer_k98_rightsidemass"
	GoreTextureNames(29)="t_character_de.grids.panzer_k98_legs"
	GoreTextureNames(30)="t_character_de.grids.panzer_mp40"
	GoreTextureNames(31)="t_character_de.grids.panzer_mp40_leftside"
	GoreTextureNames(32)="t_character_de.grids.panzer_mp40_leftsidemass"
	GoreTextureNames(33)="t_character_de.grids.panzer_mp40_rightside"
	GoreTextureNames(34)="t_character_de.grids.panzer_mp40_rightsidemass"
	GoreTextureNames(35)="t_character_de.grids.panzer_mp40_legs"
	GoreTextureNames(36)="t_character_de.grids.panzer_sturm"
	GoreTextureNames(37)="t_character_de.grids.panzer_sturm_leftside"
	GoreTextureNames(38)="t_character_de.grids.panzer_sturm_leftsidemass"
	GoreTextureNames(39)="t_character_de.grids.panzer_sturm_rightside"
	GoreTextureNames(40)="t_character_de.grids.panzer_sturm_rightsidemass"
	GoreTextureNames(41)="t_character_de.grids.panzer_sturm_legs"
	GoreTextureNames(42)="t_character_de.grids.para_mp40"
	GoreTextureNames(43)="t_character_de.grids.para_mp40_leftside"
	GoreTextureNames(44)="t_character_de.grids.para_mp40_leftsidemass"
	GoreTextureNames(45)="t_character_de.grids.para_mp40_rightside"
	GoreTextureNames(46)="t_character_de.grids.para_mp40_rightsidemass"
	GoreTextureNames(47)="t_character_de.grids.para_mp40_legs"
	GoreTextureNames(48)="t_character_de.grids.para_sturm"
	GoreTextureNames(49)="t_character_de.grids.para_sturm_leftside"
	GoreTextureNames(50)="t_character_de.grids.para_sturm_leftsidemass"
	GoreTextureNames(51)="t_character_de.grids.para_sturm_rightside"
	GoreTextureNames(52)="t_character_de.grids.para_sturm_rightsidemass"
	GoreTextureNames(53)="t_character_de.grids.para_sturm_legs"
}
