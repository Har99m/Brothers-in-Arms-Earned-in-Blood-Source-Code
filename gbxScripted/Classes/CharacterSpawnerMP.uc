// Created 2004-04-07 JWS
// give the multiplayer guys a way to have German or USA models
class CharacterSpawnerMP extends CharacterSpawner
	placeable;


var() ETeamIdentifier team;
var CharacterSetup.EMPCharacterTypes m_eCharacterType;

var class<CharacterSetup> CharacterSetupClass;

var byte CharacterSelector;
var int iNumCharacters;

function PostBeginPlay()
{
	Super.PostBeginPlay();

	if( Level.Game.GameReplicationInfo.GameType == GT_SKIRMISH )
		iNumCharacters=4;
	else
		iNumCharacters=3;

	CharacterSelector = default.CharacterSelector % iNumCharacters;

	default.CharacterSelector++;
	if (default.CharacterSelector == iNumCharacters)
	{
		default.CharacterSelector = 0;
	}
}

function LoadDefaults()
{
	switch (team)
	{
		case TEAM_US:
//			if (Level.Game.IsA('WargameSkirmish'))
//			{
				Mesh = Mesh(DynamicLoadObject("mp_k_character_us.us_para_mp_doe", class'Mesh'));
//			}
//			else
//			{
//				Mesh = Mesh(DynamicLoadObject("mp_k_character_us.us_para_mp", class'Mesh'));
//			}
			break;

		case TEAM_German:
//			if (Level.Game.IsA('WargameSkirmish'))
//			{
				Mesh = Mesh(DynamicLoadObject("mp_k_character_de.de_infantry_mp_gunter", class'Mesh'));
//			}
//			else
//			{
//				Mesh = Mesh(DynamicLoadObject("mp_k_character_de.de_infantry_mp", class'Mesh'));
//			}
			break;
	}
}

function Unit GetActualUnitToJoin()
{
	local Unit U;

	foreach DynamicActors( class'Unit', U, UnitToJoin ) break;

	return U;
}

function SetCharacterType(gbxPlayerController PC)
{
	local PlayerController aPlayer;
	local gbxPlayerController gbxPC;

	log( "CharacterSpawnerMP::SetCharacterType() - PC=" $ PC, 'RSC' );

	gbxPC=gbxPlayerController( Level.GetLocalPlayerController() );
	if( gbxPC == None || gbxPC == PC )
		gbxPC=PC;

	//log( "CharacterSpawnerMP::SetCharacterType() - gbxPC=" $ gbxPC, 'RSC' );
	//log( "CharacterSpawnerMP::SetCharacterType() - PC.bUseGermanAccent=" $ PC.bUseGermanAccent, 'RSC' );
	switch (team)
	{
		case TEAM_US:
			aPlayer = Level.PlayerControllerList;
			if ( ((aPlayer.GameReplicationInfo != None) && (aPlayer.GameReplicationInfo.GameType == GT_SKIRMISH)) || Level.Game.IsA('WargameSkirmish') )
			{
				switch (CharacterSelector)
				{
					case 0:
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = SKCharUSA", 'RSC' );
						m_eCharacterType = SKCharUSA;
					break;

					case 1:
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = SKCharUSB", 'RSC' );
						m_eCharacterType = SKCharUSB;
					break;

					case 2:
					default:
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = SKCharUSC", 'RSC' );
						m_eCharacterType = SKCharUSC;
					break;
				}
			}
			else
			{
				switch (CharacterSelector)
				{
					case 0:
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = MPCharUSA", 'RSC' );
						m_eCharacterType = MPCharUSA;
					break;

					case 1:
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = MPCharUSB", 'RSC' );
						m_eCharacterType = MPCharUSB;
					break;

					case 2:
					default:
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = MPCharUSC", 'RSC' );
						m_eCharacterType = MPCharUSC;
					break;
				}
			}
		break;

		case TEAM_German:
			if ( ((aPlayer.GameReplicationInfo != None) && (aPlayer.GameReplicationInfo.GameType == GT_SKIRMISH)) || Level.Game.IsA('WargameSkirmish') )
			{
				switch (CharacterSelector)
				{
				case 0:
					if( gbxPC.bUseGermanAccent )
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = SKCharEGA", 'RSC' );
						m_eCharacterType = SKCharDEA;	// removing German Accents
						//m_eCharacterType = SKCharEGA;
					}
					else
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = SKCharDEA", 'RSC' );
						m_eCharacterType = SKCharDEA;
					}
				break;

				case 1:
					if( gbxPC.bUseGermanAccent )
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = SKCharEGB", 'RSC' );
						m_eCharacterType = SKCharDEB;	// remving German Accents
						//m_eCharacterType = SKCharEGB;
					}
					else
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = SKCharDEB", 'RSC' );
						m_eCharacterType = SKCharDEB;
					}
				break;

				case 2:
					if( gbxPC.bUseGermanAccent )
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = SKCharEGC", 'RSC' );
						m_eCharacterType = SKCharDEC;	// removing German Accents	
						//m_eCharacterType = SKCharEGC;
					}
					else
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = SKCharDEC", 'RSC' );
						m_eCharacterType = SKCharDEC;
					}
				break;

				case 3:
				default:
					if( gbxPC.bUseGermanAccent )
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = SKCharEGD", 'RSC' );
						m_eCharacterType = SKCharDED;	// removing German Accents	
						//m_eCharacterType = SKCharEGD;
					}
					else
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = SKCharDED", 'RSC' );
						m_eCharacterType = SKCharDED;
					}
				break;
				}
			}
			else
			{
				switch (CharacterSelector)
				{
				case 0:
					if( gbxPC.bUseGermanAccent )
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = MPCharEGA", 'RSC' );
						m_eCharacterType = MPCharDEA;	// removing German Accents
						//m_eCharacterType = MPCharEGA;
					}
					else
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = MPCharDEA", 'RSC' );
						m_eCharacterType = MPCharDEA;
					}
				break;

				case 1:
					if( gbxPC.bUseGermanAccent )
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = MPCharEGB", 'RSC' );
						m_eCharacterType = MPCharDEB;	// removing German Accents
						//m_eCharacterType = MPCharEGB;
					}
					else
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = MPCharDEB", 'RSC' );
						m_eCharacterType = MPCharDEB;
					}
				break;

				case 2:
				default:
					if( gbxPC.bUseGermanAccent )
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = MPCharEGC", 'RSC' );
						m_eCharacterType = MPCharDEC;	// removing German Accents
						//m_eCharacterType = MPCharEGC;
					}
					else
					{
						//log( "CharacterSpawnerMP::SetCharacterType() - m_eCharacterType = MPCharDEC", 'RSC' );
						m_eCharacterType = MPCharDEC;
					}
				break;
				}
			}
		break;
	}
}

simulated function UpdateDefaultPrecachedMeshes()
{
	// Don't need heads anymore in MP...
}

function ConfigurePawn( Pawn newPawn )
{
	local WargamePawn   WGPawn;
	local gbxPlayerController PC;
	local Unit U;
	local bool bIsDemoBuild;

	WGPawn = WargamePawn(newPawn);

	LoadDefaults();
	
	WGPawn.PawnTeam = team;

	// be sure that the character ends up with the proper mesh on the client
	WGPawn.bNoRepMesh = false;
	WGPawn.LinkMesh(Mesh, true);

	// The pawn's character type depends on the player controller he is commanded by
	// this allows the pawn's voice type to change languages according to the player's preference
	U = GetActualUnitToJoin();
	PC = U.GetControllingPlayerController();
	SetCharacterType(PC);

	WGPawn.SetCharacterType(m_eCharacterType);
	WGPawn.CharacterSetupClass = CharacterSetupClass;

	if ( team == TEAM_US )
		WGPawn.CreateTeamLogoShadow("t_interface_mb.shadow_us_star");
	else if ( team == TEAM_German )
		WGPawn.CreateTeamLogoShadow("t_interface_mb.shadow_de_cross");

	Super.ConfigurePawn( newPawn );

	WGPawn.bPawnBlinks = false;

	WGPawn.Controller.PlayerReplicationInfo.Unit = WGPawn.MyUnit.GetUnitReplicationInfo();
	
	bIsDemoBuild = Level.IsDemoBuild();
	//log( "CharacterSpawnerMP::ConfigurePawn() - bIsDemoBuild=" $ bIsDemoBuild, 'RSC' );
	WGPawn.SetVoiceType( WGPawn.GetCharacterVoiceType( bIsDemoBuild ) );

	if (Level.Game.IsA('WargameSkirmish'))
	{
		WGPawn.MyUnit.MyUnitController.ResetSuppressionLevelAnalog();  //NAC: reset the suppression level of this pawn's unit
	}
	
	if (nSpawnHealth > 0)
	{
		WGPawn.Health = nSpawnHealth;
	}
	
	// This is used to preload the battle dialogue so QA can get a proper list for the preload files.
	//log( "CharacterSpawnerMP::ConfigurePawn() - Level.bPreloadBattleDialogue=" $ Level.bPreloadBattleDialogue, 'RSC' );
	if( WGPawn.Voicetype != None )
	{
		WGPawn.Voicetype.SortSpeeches();
		if( Level.bPreloadBattleDialogue && self.bPreloadBattleDialogue )
	{
		//log( "CharacterSpawnerMP::ConfigurePawn() - Preloading Battle Dialogue for Voicetype " $ WGPawn.VoiceType, 'RSC' );
		WGPawn.VoiceType.Preload();
	}
	}
	
	Log(self $ " Configuring Pawn " $ WGPawn $ " on Team " $ WGPawn.PawnTeam $ " with voice " $ CharacterSelector $ " character type " $ WGPawn.m_eCharacterType, 'JWS');
}

defaultproperties
{
	PawnClass=class'gbxCharacters.InfantryUSA'
	ControllerClass=class'gbxAI.Mind'
	CharacterSetupClass=class'CharacterSetupMP'
	Mesh=None

	RemoteRole=ROLE_None

	iNumCharacters=3
}