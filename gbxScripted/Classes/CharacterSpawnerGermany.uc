class CharacterSpawnerGermany extends CharacterSpawner
	placeable;

var (CharPawn)  CharacterSetup.EDECharacterTypes	m_eCharacterType;

function Pawn GetRespawnedPawn()
{
	local	Pawn	aPawn;
	local IGbxPawnList PawnList;

	PawnList = Level.GetPawnList();
	aPawn = gbxPawnList(PawnList).GetGermanSpawn();
	return aPawn;
}

function ConfigurePawn( Pawn newPawn )
{
	local WargamePawn   WGPawn;
	local bool bIsDemoBuild;

	// GBX:naj - moving this down so that the ControllerClass can get set before spawning.
	//Super.ConfigurePawn( newPawn );
	
	WGPawn = WargamePawn(newPawn);

	WGPawn.SetCharacterType( m_eCharacterType );
	WGPawn.CharacterSetupClass = class'CharacterSetupGermany';	

	WGPawn.CreateTeamLogoShadow("t_interface_mb.shadow_de_cross");

	Super.ConfigurePawn( newPawn );

	bIsDemoBuild = Level.IsDemoBuild();
	//log( "CharacterSpawnerGermany::ConfigurePawn() - bIsDemoBuild=" $ bIsDemoBuild, 'RSC' );
	WGPawn.SetVoiceType( WGPawn.GetCharacterVoiceType( bIsDemoBuild ) );

	WGPawn.MyUnit.MyUnitController.ResetSuppressionLevelAnalog();  //NAC: reset the suppression level of this pawn's unit

	if (WGPawn.m_flLegScale == 1.0f)
	{
		WGPawn.m_flLegScale = WGPawn.GetCharacterScale();
		if (WGPawn.m_flLegScale != 1.0f)
		{
			WGPawn.ChangeCharacterHeight();
		}
	}

	// This is used to preload the battle dialogue so QA can get a proper list for the preload files.
	//log( "CharacterSpawnerGermany::ConfigurePawn() - Level.bPreloadBattleDialogue=" $ Level.bPreloadBattleDialogue, 'RSC' );
	if( WGPawn.Voicetype != None )
	{
		WGPawn.Voicetype.SortSpeeches();
		if( Level.bPreloadBattleDialogue && self.bPreloadBattleDialogue )
	{
		//log( "CharacterSpawnerGermany::ConfigurePawn() - Preloading Battle Dialogue for Voicetype " $ WGPawn.VoiceType, 'RSC' );
		WGPawn.VoiceType.Preload();
	}
}
}

function SetDefaultExtendedAttachments( WargamePawn WGPawn )
{
	local ExtendedAttachmentInfo	anEAInfo;
	local int						j;

	// GBX:PAD: If a StaticMesh is set, then this guy is a StaticPawn for now, so don't do the extended attachments just yet
	if (StaticMesh != None)
		return;

	if (WGPawn.GetCharacterHead() != '')
	{
		anEAInfo = new( Level.Outer ) class'ExtendedAttachmentInfo';
		anEAInfo.m_nmSocketName = 'Head';
		anEAInfo.m_nmPartName = WGPawn.GetCharacterHead();

		WGPawn.ExtendedAttachments[0] = anEAInfo;
		WGPawn.ExtendedAttachments[0].m_AttachedPart = Spawn( class'AttachedPart', WGPawn );
		if (ExtendedSkins.Length > 0)
		{
			for (j = 0; j < ExtendedSkins.Length; j++)
			{
				if (ExtendedSkins[j] != None)
				{
					WGPawn.ExtendedSkins[j] = ExtendedSkins[j];
					WGPawn.ExtendedAttachments[0].m_AttachedPart.Skins[j] = ExtendedSkins[j];
				}
			}
		}
		if (WGPawn.ExtendedAttachments[0].m_szGroupName != "")
			WGPawn.ExtendedAttachmentNamedGroup( WGPawn.ExtendedAttachments[0].m_AttachedPart, WGPawn.ExtendedAttachments[0].m_szGroupName );
		else
			WGPawn.ExtendedAttachment( WGPawn.ExtendedAttachments[0].m_AttachedPart, WGPawn.ExtendedAttachments[0].m_nmSocketName, WGPawn.ExtendedAttachments[0].m_nmPartName );
	}
}

simulated function UpdateDefaultPrecachedMeshes()
{
	local Mesh	aMesh;

	aMesh = GetExtendedAttachment( 'Head', 'de_infantry_gunter' );
	if (aMesh != None)
	{
		Level.AddPrecacheMesh(aMesh);
	}
}

function SetCustomBodyMesh( Pawn newPawn )
{
	local WargamePawn   WGPawn;
	
	WGPawn = WargamePawn(newPawn);
//	if (Level.IsXbox())
//	{
		switch( Level.BaseUnitSkillLevel )
		{
			case SKILL_Novice:
				WGPawn.Mesh = Mesh(DynamicLoadObject("K_character_de.de_conscript_body", class'Mesh'));
				WGPawn.LinkMesh( WGPawn.Mesh );
				break;
			case SKILL_Intermediate:
				WGPawn.Mesh = Mesh(DynamicLoadObject("K_character_de.de_infantry_body", class'Mesh'));
				WGPawn.LinkMesh( WGPawn.Mesh );
				break;
			case SKILL_Advanced:
				WGPawn.Mesh = Mesh(DynamicLoadObject("K_character_de.de_para_body", class'Mesh'));
				WGPawn.LinkMesh( WGPawn.Mesh );
				break;
			case SKILL_Veteran:
				WGPawn.Mesh = Mesh(DynamicLoadObject("K_character_de.de_panzer_body", class'Mesh'));
				WGPawn.LinkMesh( WGPawn.Mesh );
				break;
			default:
				WGPawn.Mesh = Mesh(DynamicLoadObject("K_character_de.de_infantry_body", class'Mesh'));
				WGPawn.LinkMesh( WGPawn.Mesh );
				break;
		}
//	}
//	else
//	{
//		if (WGPawn.MyUnit != None)
//		{
//			switch( WGPawn.MyUnit.BaseSkillLevel )
//			{
//				case SKILL_Novice:
//					WGPawn.Mesh = Mesh(DynamicLoadObject("K_character_de.de_conscript_body", class'Mesh'));
//					WGPawn.LinkMesh( WGPawn.Mesh );
//					break;
//				case SKILL_Intermediate:
//					WGPawn.Mesh = Mesh(DynamicLoadObject("K_character_de.de_infantry_body", class'Mesh'));
//					WGPawn.LinkMesh( WGPawn.Mesh );
//					break;
//				case SKILL_Advanced:
//					WGPawn.Mesh = Mesh(DynamicLoadObject("K_character_de.de_para_body", class'Mesh'));
//					WGPawn.LinkMesh( WGPawn.Mesh );
//					break;
//				case SKILL_Veteran:
//					WGPawn.Mesh = Mesh(DynamicLoadObject("K_character_de.de_panzer_body", class'Mesh'));
//					WGPawn.LinkMesh( WGPawn.Mesh );
//					break;
//			}
//		}
//		else
//		{
//			WGPawn.Mesh = Mesh(DynamicLoadObject("K_character_de.de_conscript_body", class'Mesh'));
//			WGPawn.LinkMesh( WGPawn.Mesh );
//		}
//	}
}

defaultproperties
{
	defaultPrecachedHeadMeshName='de_inf_head_gunter'
//	Mesh=Mesh'K_character_de.de_conscript_body' //SJP: Temp fix until body groups work
	Mesh=None
	Texture=Texture'Engine.S_CharacterSpawnerGerman'
	PawnClass=class'gbxCharacters.InfantryGermany'
	ControllerClass=class'gbxAI.Mind'

	UnitToJoin=SquadGermanyDefault

	RequiredEquipment[0]="gbxInventory.WeapDEK98_"
	RequiredEquipment[1]="gbxInventory.UsableGermanHandGrenade"
	
	m_eCharacterType=CharacterSetup.EDECharacterTypes.DECharMikey;
}
