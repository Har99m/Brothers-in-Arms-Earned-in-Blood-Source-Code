//=============================================================================
// TankM10GunnerPawn:  Pawn that just sits there in the M10 tank
//=============================================================================
class TankM10GunnerPawn extends gbxPawn;

var() name	GunnerHead;
var() string MyAnimPackage;


function SetCharacterType( int nCharType )
{
	super.SetCharacterType( nCharType );

	if ( GetCharacterPortrait() != "" )
	{
		Portrait = Texture( DynamicLoadObject( GetCharacterPortrait(), class'Texture' ));
	}

	CharacterName = GetCharacterName();
	GunnerHead = GetCharacterHead();
}

function SetM10GunnerAnim(string anim_package, name IdleAnim)
{
	local ExtendedAttachmentInfo anEAInfo;
	local MeshAnimation	aMeshAnim;
	local int j;

	anEAInfo = new( Level.Outer ) class'ExtendedAttachmentInfo';

	Mesh = Mesh(DynamicLoadObject("K_character_us.us_tanker_body_random", class'Mesh'));

	anEAInfo.m_nmSocketName = 'Head';
	anEAInfo.m_nmPartName = GunnerHead;

	MyAnimPackage = anim_package;  // needed for save/load code after checkpoints

	ExtendedAttachments.Length = ExtendedAttachments.Length + 1;
	ExtendedAttachments[0] = anEAInfo;
	ExtendedAttachments[0].m_AttachedPart = Spawn( class'AttachedPart', self );
	if (ExtendedSkins.Length > 0)
	{
		for (j = 0; j < ExtendedSkins.Length; j++)
		{
			if (ExtendedSkins[j] != None)
			{
				ExtendedAttachments[0].m_AttachedPart.Skins[j] = ExtendedSkins[j];
			}
		}
	}

	ExtendedAttachment( ExtendedAttachments[0].m_AttachedPart, ExtendedAttachments[0].m_nmSocketName, ExtendedAttachments[0].m_nmPartName );

	aMeshAnim = MeshAnimation(DynamicLoadObject("a_ev_all.a_ev_corrion", class'MeshAnimation'));
	if (aMeshAnim != None)
	{
		LinkSkelAnim(aMeshAnim);
	}

	aMeshAnim = MeshAnimation( DynamicLoadObject( anim_package, class'MeshAnimation' ) );
	if ( aMeshAnim != None )
	{
		if ( MeshAnim != None )
			UnlinkSkelAnim( MeshAnim, false );
		if (LinkSkelAnim( aMeshAnim ))
		{
			MeshAnim = aMeshAnim;
		}
		bInitializeAnimation = false;
	}

	LoopAnim(IdleAnim, 1.0);
}

function MatchStarting()
{
	local MeshAnimation	aMeshAnim;

	Super.MatchStarting();

	ExtendedAttachment( ExtendedAttachments[0].m_AttachedPart, ExtendedAttachments[0].m_nmSocketName, ExtendedAttachments[0].m_nmPartName );

	aMeshAnim = MeshAnimation(DynamicLoadObject("a_ev_all.a_ev_corrion", class'MeshAnimation'));
	if (aMeshAnim != None)
	{
		LinkSkelAnim(aMeshAnim);
	}

	aMeshAnim = MeshAnimation( DynamicLoadObject( MyAnimPackage, class'MeshAnimation' ) );
	if ( aMeshAnim != None )
	{
		if ( MeshAnim != None )
			UnlinkSkelAnim( MeshAnim, false );
		if (LinkSkelAnim( aMeshAnim ))
		{
			MeshAnim = aMeshAnim;
		}
		bInitializeAnimation = false;
	}

	RestartAnimQueue();
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
						Vector momentum, class<DamageType> damageType, optional name HitBoxName)
{
	// The M10 tank gunner never dies, since we don't want to transition to ragdoll inside a Karma vehicle and there is no custom death animation
//	Log(name $ "("$MyTankPawn.name$")" $ ".TakeDamage() - instigatedBy = " $ instigatedBy.name $ "  Health = " $ Health, 'Tank');
}

defaultproperties
{
	CollisionHeight=84.0

	bBlockActors=false
	bBlockPlayers=false
	bCollideActors=false
	bCollideSkeletalMesh=false
	bCollideWorld=false
	bCollideWhenPlacing=false

	Physics=PHYS_None
	Health=100

	bPawnBlinks=false
	bExcludeFromOracleCam=true
	bUsesHoldRifleAnim=false
}
