//=============================================================================
// TankM10LoaderPawn:  Pawn that loads rounds in an M10 tank
//=============================================================================
class TankM10LoaderPawn extends gbxPawn;

var int		anim_index;
var int 	LastIdleIndex;
var() float IdleRandomBase;
var() float IdleRandomDelay;
var float	IdleRandomTimer;
var bool	bIdleAnimDone;

var() name	LoaderHead;

var() string MyAnimPackage;

var() array<name> LoaderIdleAnims;
var() name	LoaderFireAnim;
var() name	LoaderReloadAnim;
var() name	LoaderDeathAnim;

const QUEUE_DEATH_PRIORITY = 9999;
const QUEUE_FIRE_RELOAD_PRIORITY = 99;
const QUEUE_IDLE_PRIORITY = 90;


function SetCharacterType( int nCharType )
{
	super.SetCharacterType( nCharType );

	if ( GetCharacterPortrait() != "" )
	{
		Portrait = Texture( DynamicLoadObject( GetCharacterPortrait(), class'Texture' ));
	}

	CharacterName = GetCharacterName();
	LoaderHead = GetCharacterHead();
}

function SetM10LoaderAnims(string anim_package, array<name> IdleAnims, name FireAnim, name ReloadAnim, name DeathAnim)
{
	local int index;
	local ExtendedAttachmentInfo anEAInfo;
	local MeshAnimation	aMeshAnim;
	local int j;

	anEAInfo = new( Level.Outer ) class'ExtendedAttachmentInfo';

	if (LoaderHead == 'risner_helmet')
		Mesh=Mesh(DynamicLoadObject("K_character_us.us_tanker_body", class'Mesh'));
	else
		Mesh=Mesh(DynamicLoadObject("K_character_us.us_tanker_body_random", class'Mesh'));

	anEAInfo.m_nmSocketName = 'Head';
	anEAInfo.m_nmPartName = LoaderHead;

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

	// set the animations for the Loader Pawn for this type of tank...
	for (index=0; index < IdleAnims.Length; index++)
	{
		LoaderIdleAnims.Length = LoaderIdleAnims.Length + 1;
		LoaderIdleAnims[index] = IdleAnims[index];
	}

	LoaderFireAnim = FireAnim;
	LoaderReloadAnim = ReloadAnim;
	LoaderDeathAnim = DeathAnim;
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

simulated event Destroyed()
{
	local	int	i;

	Log(name $ ".Destroyed()", 'Tank');

	for( i = 0; i < ExtendedAttachments.Length; i++ )
	{
		if (ExtendedAttachments[i] != None)
		{
			if (ExtendedAttachments[i].m_AttachedPart != None)
			{
				ExtendedDetachment( ExtendedAttachments[i].m_AttachedPart );
				ExtendedAttachments[i].m_AttachedPart.Destroy();
				ExtendedAttachments[i].m_AttachedPart = None;
			}
		}
	}

	Super.Destroyed();
}

function SetMovementPhysics()
{
	// override Engine.Pawn and gbxBase.gbxPawn behavior, do nothing
}

simulated function string GetCharacterName()
{
	return CharacterSetupClass.Static.GetCharacterName( m_nCharType, true );
}

simulated function string GetCharacterPortrait()
{
	return CharacterSetupClass.Static.GetCharacterPortrait( m_nCharType, true );
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
						Vector momentum, class<DamageType> damageType, optional name HitBoxName)
{
	// The M10 loader only dies when the tank is killed, since we need him to continue playing animations as long as the tank can fire
//	Log(name $ "("$MyTankPawn.name$")" $ ".TakeDamage() - instigatedBy = " $ instigatedBy.name $ "  Health = " $ Health, 'Tank');
}

function KillLoader(Pawn instigatedBy, class<DamageType> damageType)
{
	local Controller Killer;

	// tank has been killed, make sure loader is killed too...

//	Log(name $ ".KillLoader()", 'Tank');

	Health = -1;

	PlayHit(100, instigatedBy, Location, damageType, vect(0,0,0));

	// Pawn died
	if ( instigatedBy != None )
		Killer = instigatedBy.GetKillerController();

	if ( bPhysicsAnimUpdate )
		TearOffMomentum = vect(0,0,0);

	Died( Killer, damageType, Location );
}

function PlayHit(float Damage, Pawn InstigatedBy, vector HitLocation, class<DamageType> damageType, vector Momentum)
{
	local vector BloodOffset, Mo, HitNormal;
	local class<Effects> DesiredEffect;
	local class<Emitter> DesiredEmitter;
	local vector v1, v2;

	// DON'T spawn any blood decal (otherwise blood from loader pawn winds up on the ground below the tank)...

	if ( (Damage <= 0) && ((Controller == None) || !Controller.bGodMode) )
		return;

	v1 = HitLocation;
	v2 = Location;
	v2.Z = HitLocation.Z;

	HitNormal = Normal(v1 - v2);

	if (Damage > DamageType.Default.DamageThreshold) //spawn some/lots of blood
	{
		// Play any set effect
		if ( EffectIsRelevant(Location,true) )
		{
			DesiredEffect = DamageType.static.GetPawnDamageEffect(HitLocation, Damage, Momentum, self, (Level.bDropDetail || Level.DetailMode == DM_Low));

			if ( DesiredEffect != None )
			{
				BloodOffset = 0.2 * CollisionRadius * HitNormal;
				BloodOffset.Z = BloodOffset.Z * 0.5;

				Mo = Momentum;
				if ( Mo.Z > 0 )
					Mo.Z *= 0.5;
				spawn(DesiredEffect,self,,HitLocation + BloodOffset, rotator(Mo));
			}

			// Spawn any preset emitter

			if (IsHeadshot(HitLocation))
			{
				DesiredEmitter = DamageType.Static.GetPawnDamageHeadshotEmitter(HitLocation, Damage, Momentum, self, (Level.bDropDetail || Level.DetailMode == DM_Low));
				if (DesiredEmitter != None)
					spawn(DesiredEmitter,,,HitLocation+HitNormal, Rotator(HitNormal));
			}
			else
			{
				DesiredEmitter = DamageType.Static.GetPawnDamageEmitter(HitLocation, Damage, Momentum, self, (Level.bDropDetail || Level.DetailMode == DM_Low));
				if (DesiredEmitter != None)
					spawn(DesiredEmitter,,,HitLocation+HitNormal, Rotator(HitNormal));
			}
		}
	}
	else
	{
		// spawn a tiny amount of blood...
		DesiredEmitter = DamageType.Static.GetPawnDamageLittleEmitter(HitLocation, Damage, Momentum, self, (Level.bDropDetail || Level.DetailMode == DM_Low));
		if (DesiredEmitter != None)
			spawn(DesiredEmitter,,,HitLocation+HitNormal, Rotator(HitNormal));
	}
}

simulated function PlayDyingAnim(class<DamageType> DamageType, vector HitLoc)
{
	Log(name $ ".PlayDyingAnim() - " $ LoaderDeathAnim, 'Tank');

	AddAnimToQueue(LoaderDeathAnim, QUEUE_DEATH_PRIORITY, true, false, false, 1.0, 0.15);
}

simulated event PlayDying(class<DamageType> DamageType, vector HitLoc)
{
	local IGbxPawnList PawnList;

//	Log(name $ ".PlayDying()", 'Tank');

	// DON'T do Ragdoll stuff...

	AmbientSound = None;

	if ( Role == ROLE_Authority )
	{
		PawnList = Level.GetPawnList();
		gbxPawnList( PawnList ).UnregisterGbxPawn( Self );
	}

	PlayDyingAnim(DamageType,HitLoc);

//	TriggerEvent(TriggerOnDeath, Controller, self);

	GotoState('Dying');
}

simulated function PlayWaiting( optional bool bSkipTween )
{
	// override Engine.Pawn and gbxBase.gbxPawn behavior, do nothing
}


state Idle
{
	simulated event AnimEnd(int Channel)
	{
		Super.AnimEnd(Channel);

		if (Channel == 0)
		{
			bIdleAnimDone = true;
		}
	}

Begin:
	// NOTE: LoaderIdleAnims[0] is assumed to be the 'casual idle' animation (not much movement)
	//       it will loop continuously until it is time for a new idle animation to play

	Log(name $ ".state Idle - Begin:", 'Tank');

	AddAnimToQueue(LoaderIdleAnims[0], QUEUE_IDLE_PRIORITY, false, false, false, 1.0, 0.15);

	LastIdleIndex = -1;  // no non-casual index played so far
	IdleRandomTimer = Level.TimeSeconds + IdleRandomBase + IdleRandomDelay * FRand();  // time to start next idle animation

NextIdle:

	bIdleAnimDone = false;
	while (!bIdleAnimDone)
	{
		Sleep(0.1);
	}

	if (IdleRandomTimer < Level.TimeSeconds)  // time to play next non-causal idle animation?
	{
		IdleRandomTimer = Level.TimeSeconds + IdleRandomBase + IdleRandomDelay * FRand();  // time to start next idle animation

		anim_index = Rand(LoaderIdleAnims.Length - 1);  // one less than total number, because we '++' it below
		if (anim_index == LastIdleIndex)
			anim_index = (anim_index + 1) % (LoaderIdleAnims.Length - 1);

		LastIdleIndex = anim_index;  // store the non-incremented index since that's what we compare against above

		anim_index++;  // skip index 0

//		Log(name $ ".state Idle - anim_index = " $ anim_index $ "  anim = " $ LoaderIdleAnims[anim_index], 'Tank');

		AddAnimToQueue(LoaderIdleAnims[anim_index], QUEUE_IDLE_PRIORITY, false, false, false, 1.0, 0.15);
	}
	else
	{
		// play the "casual idle" animation...
		AddAnimToQueue(LoaderIdleAnims[0], QUEUE_IDLE_PRIORITY, false, false, false, 1.0, 0.15);
	}

	GotoState('Idle', 'NextIdle');
}

// this is the 'auto' state because we want the Loader pawn to start with a shell in his hands
auto state FireThenReload
{
	simulated event AnimEnd(int Channel)
	{
		Super.AnimEnd(Channel);

		if (Channel == 0)
		{
			bIdleAnimDone = true;
		}
	}

Begin:

	Log(name $ ".state FireThenReload - Begin:", 'Tank');

	AddAnimToQueue(LoaderFireAnim, QUEUE_FIRE_RELOAD_PRIORITY, false, false, false, 1.0, 0.15);

	bIdleAnimDone = false;
	while (!bIdleAnimDone)
	{
		Sleep(0.1);
	}

	AddAnimToQueue(LoaderReloadAnim, QUEUE_FIRE_RELOAD_PRIORITY, false, false, false, 1.0, 0.15);

	bIdleAnimDone = false;
	while (!bIdleAnimDone)
	{
		Sleep(0.1);
	}

	GotoState('Idle');
}

state Dying
{
ignores Trigger, Bump, HitWall, HeadVolumeChange, PhysicsVolumeChange, Falling, BreathTimer;

	event ChangeAnimation() {}
	event StopPlayFiring() {}
	function PlayFiring(float Rate, int FiringMode) {}
	function PlayWeaponSwitch(Weapon NewWeapon) {}
	function PlayTakeHit(vector HitLoc, int Damage, class<DamageType> damageType) {}
	simulated function PlayNextAnimation() {}
	function SeePawn(Pawn OtherPawn) {}

	function BeginState()
	{
		bInvulnerableBody = true;
	}

	function Died(Controller Killer, class<DamageType> damageType, vector HitLocation)
	{
	}

	function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
							Vector momentum, class<DamageType> damageType, optional name HitBoxName)
	{
	}

Begin:
	Log(name $ ".state Dying - Begin:", 'Tank');

	PlayDyingSound();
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

	VoiceTypeName="gbxCharacters.VoiceTypeDefault"

	bPawnBlinks=false
	bExcludeFromOracleCam=true
	bUsesHoldRifleAnim=false
}
