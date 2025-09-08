class CharacterSetup extends Object
	abstract;

const CHAR_RANK_OFFICER = 34.0f;
const CHAR_RANK_PRIVATE = 34.0f;
const CHAR_RANK_PRIVATEFC = 51.0f;
const CHAR_RANK_CORPORAL = 68.0f;
const CHAR_RANK_SEARGENT = 102.0f;
const CHAR_RANK_MASTERSEARGENT = 118.0f;

// I moved these enums here from InfantryUSA/InfantryGerman/CharacterSpawner as part of a revised means of determining chracters 2004-04-09 JWS
enum EUSCharacterTypes
{
	USCharNone,
	USCharLocke,
	USCharJameson,
	USCharGarnett,
	USCharAllen,
	USCharCorrion,
	USCharLeggett,
	USCharBaker,
	USCharMuzza,
	USCharHartsockCpl,
	USCharCole,
	USCharYork,
	USCharWheaton,
	USCharHooper,
	USCharDoe,
	USCharMcCreary,
	USCharRivas,
	USCharDesola,
	USCharZanovich,
	USCharObrieski,
	USCharCourtland,
	USCharMac,
	USCharCombs,
	USCharRisner,
	USCharTankCommanderRisner,
	USCharTankCommanderA,
	USCharTankCommanderB,
	USCharLewis,
	USCharScott,
	USCharBoyd,
	USCharMarshall,
	USCharDoyle,
	USCharPaddock,
	USCharCassidy,
	USCharFriar,
	USCharCampbell,
	USCharMcConnel,
	USCharPaige,
	USCharMarsh,
	USCharJohnson,
	USCharHersh,
	USCharHartsockSgt,
	USCharTankCommanderC,
	USCharTankCommanderD,
	USCharDoyleSgt,
	USCharHartsockSgtFinger,
};

enum EDECharacterTypes
{
	DECharNone,
	DECharMikey,
	DECharPalmer,
	DECharGunter,
	DECharD,
	DECharE,
	DECharF,
	DECharTankCommander,
};

enum EMPCharacterTypes
{
	MPPlayer1US,
	MPPlayer2US,

	MPCharUSA,
	MPCharUSB,
	MPCharUSC,

	MPPlayer1DE,	// speaking German
	MPPlayer2DE,	// speaking German
	MPPlayer1EG,	// speaking English w/ German Accent
	MPPlayer2EG,	// speaking English w/ German Accent

	MPCharDEA,		// these character types speak german
	MPCharDEB,	
	MPCharDEC,

	MPCharEGA,		// these character types speak english with german accent
	MPCharEGB,	
	MPCharEGC,

	SKHartsock,		// player controlling fire team
	SKBaker,		// player controlling assault team

	SKCharUSA,
	SKCharUSB,
	SKCharUSC,
	SKCharUSD,

	SKHansDE,		// player controlling german fire team - speaking German
	SKFransDE,		// player controlling german assault team - speaking German
	SKHansEG,		// player controlling german fire team - speaking English w/ German Accent
	SKFransEG,		// player controlling german assault team - speaking English w/ German Accent

	SKCharDEA,		// these character types speak german
	SKCharDEB,	
	SKCharDEC,
	SKCharDED,

	SKCharEGA,		// these character types speak english with german accent
	SKCharEGB,	
	SKCharEGC,	
	SKCharEGD
};

simulated static function Name GetCharacterHead(int characterType);

simulated static function String GetCharacterFacialPackage(int characterType);

simulated static function string GetCharacterVoiceType(int characterType,optional bool bIsDemoBuild);

simulated static function float GetCharacterScale(int characterType);

simulated static function float GetCharacterRank(int characterType);

simulated static function string GetCharacterName(int characterType, optional bool bIsTanker);
simulated static function name GetCharacterFName(int characterType);
simulated static function string GetCharacterRankName(int characterType);
simulated static function string GetCharacterPortrait(int characterType, optional bool bIsTanker);

simulated static function string GetTankPortrait(int TankType);
simulated static function string GetTankName(int TankType);