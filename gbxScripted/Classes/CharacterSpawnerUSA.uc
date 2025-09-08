class CharacterSpawnerUSA extends CharacterSpawner
	placeable;

var (CharPawn)	bool	m_bDisableFacialExpressions;
var (CharPawn)  CharacterSetup.EUSCharacterTypes	m_eCharacterType;
var() bool bFriendlyExplosiveDamage; // If true, friendly grenades will damage this pawn

function SetDefaultExtendedAttachments( WargamePawn WGPawn)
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

	aMesh = GetExtendedAttachment( 'Head', 'us_para_head_allen' );
	if (aMesh != None)
	{
		Level.AddPrecacheMesh(aMesh);
	}
}

function Pawn GetRespawnedPawn()
{
	local	Pawn	aPawn;
	local IGbxPawnList PawnList;

	PawnList = Level.GetPawnList();
	aPawn = gbxPawnList(PawnList).GetAmericanSpawn();
	return aPawn;
}

function Pawn SpawnPawn( bool bSpawnNow )
{
	if (PawnClass.default.Mesh == None)
	{
		PawnClass.default.Mesh = Mesh(DynamicLoadObject("K_character_us.us_para_body", class'Mesh'));
	}

	return Super.SpawnPawn(bSpawnNow);
}

function ConfigurePawn( Pawn newPawn )
{
	local WargamePawn   WGPawn;
	local bool bIsDemoBuild;

	WGPawn = WargamePawn(newPawn);
	
	WGPawn.SetCharacterType( m_eCharacterType );
	WGPawn.CharacterSetupClass = class'CharacterSetupUSA';
	
	WGPawn.CreateTeamLogoShadow("t_interface_mb.shadow_us_star");

	WGPawn.bFriendlyExplosiveDamage = bFriendlyExplosiveDamage;

	Super.ConfigurePawn( newPawn );

	if (InfantryUSA( newPawn ) != None)
	{
		InfantryUSA( newPawn ).bDisableFacialExpressions = m_bDisableFacialExpressions;
	}
	
	bIsDemoBuild = Level.IsDemoBuild();
	//log( "CharacterSpawnerUSA::ConfigurePawn() - bIsDemoBuild=" $ bIsDemoBuild, 'RSC' );
	WGPawn.SetVoiceType( WGPawn.GetCharacterVoiceType( bIsDemoBuild ) );
	if (WGPawn.m_flLegScale == 1.0f)
	{
		WGPawn.m_flLegScale = WGPawn.GetCharacterScale();
		if (WGPawn.m_flLegScale != 1.0f)
		{
			WGPawn.ChangeCharacterHeight();
		}
	}
	WGPawn.m_flRank = WGPawn.GetCharacterRank();

	// This is used to preload the battle dialogue so QA can get a proper list for the preload files.
	//log( "CharacterSpawnerUSA::ConfigurePawn() - Level.bPreloadBattleDialogue=" $ Level.bPreloadBattleDialogue, 'RSC' );
	if( WGPawn.Voicetype != None )
	{
		WGPawn.Voicetype.SortSpeeches();
		if( Level.bPreloadBattleDialogue && self.bPreloadBattleDialogue )
	{
		//log( "CharacterSpawnerUSA::ConfigurePawn() - Preloading Battle Dialogue for Voicetype " $ WGPawn.VoiceType, 'RSC' );
		WGPawn.VoiceType.Preload();
	}
}
}

defaultproperties
{
	defaultPrecachedHeadMeshName='us_paratrooper_jasko'
	//Mesh=Mesh'K_character_us.us_para_body' //SJP: Temp fix until body groups work
	Mesh=None
	PawnClass=class'gbxCharacters.InfantryUSA'
	Texture=Texture'Engine.S_CharacterSpawnerUS'
	ControllerClass=class'gbxAI.Mind'

	UnitToJoin=SquadUSADefault

	RequiredEquipment[0]="gbxInventory.WeapUSM1_"
	RequiredEquipment[1]="gbxInventory.UsableUSHandGrenade"
	
	m_eCharacterType=CharacterSetup.EUSCharacterTypes.USCharAllen;
	bFriendlyExplosiveDamage=false
}

