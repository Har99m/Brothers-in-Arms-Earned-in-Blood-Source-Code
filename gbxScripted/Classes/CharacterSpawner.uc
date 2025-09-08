class CharacterSpawner extends gbxCharacterSpawner
	placeable;



var(CharPawn) name					UnitToJoin;
var(CharPawn) bool					bLeader;
var			  bool					bMeshPrecached;
var(CharPawn) bool					bUseSmirkFacialExpressions;
var(CharPawn) bool					bUseScowlFacialExpressions;
var(CharPawn) bool					bCanTakeDamage;
var(CharPawn) bool					bDontDropWeapon;

var(CharPawn) string				VoiceTypeName;
var(CharPawn) bool					bPreloadBattleDialogue;	// set this to FALSE to exclude this cahracter from preloading Battle Dialogue

// GBX:PAD: This is used to define an array of extended attachments to an Actor (e.g. swapped out heads, arms, wheels, etc)
var(CharPawn)	export editinline	array<ExtendedAttachmentInfo>	ExtendedAttachments;	// A list of extended attachments to this mesh
var(CharPawn)	string	RequiredEquipment[16];	// allow L.D. to modify for single player
var(CharPawn)	name	TriggerOnDeath;
var(CharPawn)	string	MeshAnimName;

var(CharPawn)	string	CharacterName;

var(CharPawn)	name	m_szUsedByTrigger;			// Fire this trigger when this guy is used by the player
var Name defaultPrecachedHeadMeshName; // created to make the UpdateDefaultPrecachedMeshes() parametric 2004-04-07 JWS

var(CharPawn)	float	m_flLegScale;

var(Display) array<Material> ExtendedSkins;				// Skins to be copied over to extended attachments

// This code was moved here since it was identical in *USA and *Germany derived classes. 2004-04-07 JWS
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
		WGPawn.ExtendedAttachments[0].m_AttachedPart = Spawn( class'AttachedPart' );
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

// This code was moved here since it was practically identical in *USA and *Germany derived classes. The only difference was the data for the head mesh
// to precache, so that was made a class property instead
simulated function UpdateDefaultPrecachedMeshes()
{
	local Mesh	aMesh;

	aMesh = GetExtendedAttachment( 'Head', defaultPrecachedHeadMeshName );
	if (aMesh != None)
	{
		Level.AddPrecacheMesh(aMesh);
	}
}

function DeadPawnJoinUnit()
{
	local Unit			U;
	
	// GBX:PAD: This is a bit of a hack, but basically deal with a previous unit member respawning as
	// "dead", but making sure the unit count remains what it should be.
	if( (UnitToJoin != 'None') && (UnitToJoin != '') )
	{
		foreach DynamicActors( class'Unit', U, UnitToJoin )
		{
			U.AddDeadMember();
		}
	}
}
				
function ConfigurePawn( Pawn newPawn )
{
	local int			i, j;
	local WargamePawn   WGPawn;
	local string		portraitName;
	//Log( self$" CharacterSpawner::ConfigurePawn() UnitToJoin="$UnitToJoin, 'MP' );

	Super.ConfigurePawn( newPawn );

	WGPawn = WargamePawn(newPawn);

	if (WGPawn != None)
	{
		if( (UnitToJoin != 'None') && (UnitToJoin != '') )
		{
			WGPawn.JoinUnit( UnitToJoin, bLeader );
		}

		SetCustomBodyMesh( WGPawn );
		
		for( i = 0; i < 16; i++ )
		{
			WGPawn.RequiredEquipment[i] = RequiredEquipment[i];
		}
		WGPawn.AddDefaultInventory();

		if (ExtendedSkins.Length > 0)
		{
			for (j = 0; j < ExtendedSkins.Length; j++)
			{
				if (ExtendedSkins[j] != None)
				{
					WGPawn.ExtendedSkins[j] = ExtendedSkins[j];
				}
			}
		}
						
		log("Setting extended attachments", 'pad');
		if (ExtendedAttachments.Length == 0)
		{
			SetDefaultExtendedAttachments( WGPawn );
		}
		else
		{
			// GBX:PAD: If a StaticMesh is set, then this guy is a StaticPawn for now, so don't do the extended attachments just yet
			if (DrawType != DT_StaticMesh)
			{
				for( i = 0; i < ExtendedAttachments.Length; i++ )
				{
					if (ExtendedAttachments[i] != None)
					{
						WGPawn.ExtendedAttachments[i] = ExtendedAttachments[i];
						WGPawn.ExtendedAttachments[i].m_AttachedPart = Spawn( class'AttachedPart', WGPawn );
						if (ExtendedSkins.Length > 0)
						{
							for (j = 0; j < ExtendedSkins.Length; j++)
							{
								if (ExtendedSkins[j] != None)
								{
									WGPawn.ExtendedAttachments[i].m_AttachedPart.Skins[j] = ExtendedSkins[j];
								}
							}
						}
						if (ExtendedAttachments[i].m_szGroupName != "")
							WGPawn.ExtendedAttachmentNamedGroup( ExtendedAttachments[i].m_AttachedPart, ExtendedAttachments[i].m_szGroupName );
						else
							WGPawn.ExtendedAttachment( ExtendedAttachments[i].m_AttachedPart, ExtendedAttachments[i].m_nmSocketName, ExtendedAttachments[i].m_nmPartName );
					}
				}
			}
		}

		WGPawn.bUseSmirkFacialExpressions = bUseSmirkFacialExpressions;
		WGPawn.bUseScowlFacialExpressions = bUseScowlFacialExpressions;
		
		WGPawn.TriggerOnDeath = TriggerOnDeath;
		if (MeshAnimName != "")
		{
			if (WGPawn.MeshAnim == None)
			{
				WGPawn.MeshAnimName = MeshAnimName;
				WGPawn.MeshAnim = MeshAnimation(DynamicLoadObject(WGPawn.MeshAnimName,class'MeshAnimation'));
			}

			if (WGPawn.MeshAnim != None)
			{
				WGPawn.LinkSkelAnim(WGPawn.MeshAnim);
				WGPawn.bInitializeAnimation = false;
			}
		}
	}
	
	if (Level.m_flSightRadius > 0)
		WGPawn.SightRadius = Level.m_flSightRadius;

	WGPawn.m_szUsedByTrigger = m_szUsedByTrigger;
	
	if (WGPawn.DrawType == DT_StaticMesh)
	{
		if (!bCanTakeDamage)
			WGPawn.SetCollision( false, false, false );
		WGPawn.fCanTakeDamage = bCanTakeDamage;
	}
	WGPawn.SetPhysics( PHYS_Walking );

	if (m_flLegScale != 1.0f)
	{
		WGPawn.m_flLegScale = m_flLegScale;
		WGPawn.ChangeCharacterHeight();
	}

	WGPawn.CharacterName = WGPawn.GetCharacterName();
	portraitName = WGPawn.GetCharacterPortrait();
	if ( portraitName != "" )
	{
		WGPawn.Portrait = Texture( DynamicLoadObject( portraitName, class'Texture' ));
	}
	
	// GBX:PAD: If the pawn hasn't had the animation set changed to that of a weapon they are carrying, they are
	// most likely unarmed, so change them over to the default animation set.
	if ((WGPawn.Default.PawnAnimInfoClass != None) && (WGPawn.Default.PawnAnimInfoClass == WGPawn.PawnAnimInfoClass))
	{
		WGPawn.SetWeaponAnims( WGPawn.Default.PawnAnimInfoClass, true );
	}
	
	WGPawn.bDontDropWeapon = bDontDropWeapon;

	WGPawn.bDontFrustumCull = bDontFrustumCull;
	WGPawn.bIgnoreFarPlane = bIgnoreFarPlane;
}

simulated function UpdatePrecacheMeshes()
{
	local	int		i;
	local	Mesh		aMesh;
	local	Inventory	aWeapon;
	local class<Inventory> aWeaponClass;

	if (bMeshPrecached)
		return;

	if (Mesh != None)
	{
		Level.AddPrecacheMesh(Mesh);
	}

	if (ExtendedAttachments.Length > 0)
	{
		for (i = 0; i < ExtendedAttachments.Length; i++)
		{
			aMesh = GetExtendedAttachment( ExtendedAttachments[i].m_nmSocketName, ExtendedAttachments[i].m_nmPartName );
			if (aMesh != None)
			{
				Level.AddPrecacheMesh(aMesh);
			}
		}
	}
	else
	{
		UpdateDefaultPrecachedMeshes();
	}

	for ( i=0; i<16; i++ )
	{
		if ( RequiredEquipment[i] != "" )
		{
			aWeaponClass = Level.Game.BaseMutator.GetInventoryClass(RequiredEquipment[i]);
			if( aWeaponClass!=None )
			{
				aWeapon = Spawn(aWeaponClass);
				if (aWeapon != None)
				{
					aWeapon.Destroy();
				}
			}
		}
	}

	bMeshPrecached = true;
}

defaultproperties
{
	bLeader=false
	bMeshPrecached=false
	MeshAnimName=""

	bUseSmirkFacialExpressions = true;
	bUseScowlFacialExpressions = true;

	m_flLegScale=1.0f

	bPreloadBattleDialogue=true
}
