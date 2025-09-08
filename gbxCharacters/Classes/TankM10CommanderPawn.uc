//=============================================================================
// TankM10CommanderPawn:  Pawn that appears as the commander of a tank
//=============================================================================
class TankM10CommanderPawn extends TankCommanderPawn;

var() name	CommanderStandingToSittingAnim;
var() array<name> CommanderSittingIdleAnims;
var() name	CommanderSittingToStandingAnim;

var() float SittingIdleRandomBase;
var() float SittingIdleRandomDelay;
var float	SittingIdleRandomTimer;
var int 	LastSittingIdleIndex;

var StaticMesh binocs;


function SetM10CommanderAnims(string anim_package, array<name> StandingIdleAnims, array<name> SittingIdleAnims, name HitAnim, name StandingToSittingAnim, name SittingToStandingAnim, name MoveOutAnim, name BlownupAnim)
{
	local int index;
	local ExtendedAttachmentInfo anEAInfo;
	local MeshAnimation	aMeshAnim;
	local int j;

	anEAInfo = new( Level.Outer ) class'ExtendedAttachmentInfo';

	if (CommanderHead == 'risner_helmet')
		Mesh=Mesh(DynamicLoadObject("K_character_us.us_tanker_body", class'Mesh'));
	else
		Mesh=Mesh(DynamicLoadObject("K_character_us.us_tanker_body_random", class'Mesh'));

	anEAInfo.m_nmSocketName = 'Head';
	anEAInfo.m_nmPartName = CommanderHead;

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

	// set the animations for the Commander Pawn for this type of tank...
	for (index=0; index < StandingIdleAnims.Length; index++)
	{
		CommanderIdleAnims.Length = CommanderIdleAnims.Length + 1;
		CommanderIdleAnims[index] = StandingIdleAnims[index];
	}

	for (index=0; index < SittingIdleAnims.Length; index++)
	{
		CommanderSittingIdleAnims.Length = CommanderSittingIdleAnims.Length + 1;
		CommanderSittingIdleAnims[index] = SittingIdleAnims[index];
	}

	CommanderHitAnim = HitAnim;
	CommanderStandingToSittingAnim = StandingToSittingAnim;
	CommanderSittingToStandingAnim = SittingToStandingAnim;
	CommanderMoveOutAnim = MoveOutAnim;
	CommanderTankBlownupAnim = BlownupAnim;

	binocs = StaticMesh(DynamicLoadObject("s_npc_item_us.equipment.binoculars", class'StaticMesh'));
	if (binocs != None)
		AttachScriptedAttachment(binocs, 'binocs');
}

simulated function PlayDyingAnim(class<DamageType> DamageType, vector HitLoc)
{
	if (binocs != None)
		DetachScriptedAttachment(binocs, 'binocs');

	super.PlayDyingAnim(DamageType, HitLoc);

	bHidePawn = false;  // never hide the M10 commander pawn
}


auto state StandingIdle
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
	// NOTE: CommanderIdleAnims[0] is assumed to be the 'casual idle' animation (not much movement)
	//       it will loop continuously until it is time for a new idle animation to play

	Log(name $ "("$MyTankPawn.name$")"  $ ".state StandingIdle - Begin:", 'Tank');

	EnemyLastSeenTime = 0.0f;
	bEnemyWasSeen = false;
	bPlayerMountedTank = false;

	if (HitCylinder != None)
		bAllowDamage = true;

	AddAnimToQueue(CommanderIdleAnims[0], QUEUE_IDLE_PRIORITY, false, false, false, 1.0, 0.15);

	LastIdleIndex = -1;  // no non-casual index played so far
	IdleRandomTimer = Level.TimeSeconds + IdleRandomBase + IdleRandomDelay * FRand();  // time to start next idle animation

NextIdle:

	bIdleAnimDone = false;
	while (!bIdleAnimDone)
	{
		Sleep(0.1);

		// check if player is on tank or if enemy has been spotted...
		if ( bPlayerMountedTank || bEnemyWasSeen )
		{
			if (bPlayerMountedTank)
				Log(name $ "("$MyTankPawn.name$")"  $ ".state StandingIdle - player on tank at " $ Level.TimeSeconds, 'Tank');
			else if (bEnemyWasSeen)
				Log(name $ "("$MyTankPawn.name$")"  $ ".state StandingIdle - saw enemy at " $ Level.TimeSeconds, 'Tank');

			bPlayerMountedTank = false;

			bAllowDamage = false;
			bHidePawn = false;  // hide the pawn after this animation is done...

			Log(name $ "("$MyTankPawn.name$")"  $ ".state StandingIdle - play standing to sitting anims = " $ CommanderStandingToSittingAnim, 'Tank');

			// play standing to sitting hatch animation...
			AddAnimToQueue(CommanderStandingToSittingAnim, QUEUE_IDLE_PRIORITY, false, false, false, 1.0, 0.15);

			bHatchClosing = true;
			bIdleAnimDone = false;

			if (HitCylinder != None)
				HitCylinder.bHidden = true;

			Log(name $ "("$MyTankPawn.name$")" $ ".state StandingIdle -  Going to state M10Combat...", 'Tank');

			GotoState('M10Combat');
		}
	}

	if (IdleRandomTimer < Level.TimeSeconds)  // time to play next non-causal idle animation?
	{
		IdleRandomTimer = Level.TimeSeconds + IdleRandomBase + IdleRandomDelay * FRand();  // time to start next idle animation

		anim_index = Rand(CommanderIdleAnims.Length - 1);  // one less than total number, because we '++' it below
		if (anim_index == LastIdleIndex)
			anim_index = (anim_index + 1) % (CommanderIdleAnims.Length - 1);

		LastIdleIndex = anim_index;  // store the non-incremented index since that's what we compare against above

		anim_index++;  // skip index 0

		Log(name $ "("$MyTankPawn.name$")"  $ ".state Idle - anim_index = " $ anim_index $ "  anim = " $ CommanderIdleAnims[anim_index], 'Tank');

		AddAnimToQueue(CommanderIdleAnims[anim_index], QUEUE_IDLE_PRIORITY, false, false, false, 1.0, 0.15);
	}
	else
	{
		// play the "casual idle" animation...
		AddAnimToQueue(CommanderIdleAnims[0], QUEUE_IDLE_PRIORITY, false, false, false, 1.0, 0.15);
	}

	GotoState('StandingIdle', 'NextIdle');
}


state M10Combat
{
	simulated event AnimEnd(int Channel)
	{
		Super.AnimEnd(Channel);

		if (Channel == 0)
		{
			if (bHatchClosing)
				bHatchFullyClosed = true;
			else
				bHatchFullyClosed = false;

			if (bSwitchToIdle)
			{
				if (HitCylinder != None)
					HitCylinder.bHidden = false;

				bEnemyWasSeen = false;

				GotoState('StandingIdle');
				return;
			}

			bIdleAnimDone = true;
		}
	}

	function PrepareToMount()
	{
		// player wants to mount tank to use machine gun...

		if (Health <= 0)
			return;

		Log(name $ "("$MyTankPawn.name$")"  $ ".PrepareToMount() - player wants to use tank while in M10Combat state...", 'Tank');

		// is the commander currently playing the "sitting to standing" animation OR is the commander currently standing?
		if (bSwitchToIdle || ((!bHatchClosing) && (!bHatchFullyClosed)))
		{
			bAllowDamage = false;
			bHidePawn = false;  // hide the pawn after this animation is done...

			Log(name $ "("$MyTankPawn.name$")"  $ ".state M10Combat - play standing to sitting anims = " $ CommanderStandingToSittingAnim, 'Tank');

			// play standing to sitting animation...
			AddAnimToQueue(CommanderStandingToSittingAnim, QUEUE_IDLE_PRIORITY, false, false, false, 1.0, 0.15);

			bHatchClosing = true;

			if (HitCylinder != None)
				HitCylinder.bHidden = true;
		}

		bPlayerMountComplete = false;

		Log(name $ "("$MyTankPawn.name$")" $ ".state M10Combat -  Going to state M10Combat...", 'Tank');

		GotoState('M10Combat', 'Begin');
	}

	function bool IsSafeToComeOut()
	{
		if ( IsPlayerOnTank() )  // is the player on the tank?
			return false;  // don't come out yet

		// is it not safe to come out now?
		if ((EnemyLastSeenTime + CommanderButtonUpTime) > Level.TimeSeconds)
			return false;  // don't come out yet

		return true;  // else, okay to come out now
	}

Begin:
	Log(name $ "("$MyTankPawn.name$")"  $ ".state M10Combat - Begin:", 'Tank');

	bSwitchToIdle = false;  // don't switch states after the current animation ends

	Log(name $ "("$MyTankPawn.name$")"  $ ".state M10Combat - bPlayerMountComplete = " $ bPlayerMountComplete $ "  waiting for bPlayerMountComplete == true at " $ Level.TimeSeconds, 'Tank');

	while ( !bPlayerMountComplete )  // wait until the player has completely mounted the tank
	{
		Sleep(0.1);
	}

	Log(name $ "("$MyTankPawn.name$")"  $ ".state M10Combat - bPlayerMountComplete = " $ bPlayerMountComplete $ " at " $ Level.TimeSeconds, 'Tank');

	while ( !IsSafeToComeOut() )
	{
		Sleep(0.1);

		if (bIdleAnimDone)
		{
			if (SittingIdleRandomTimer < Level.TimeSeconds)  // time to play next non-causal idle animation?
			{
				SittingIdleRandomTimer = Level.TimeSeconds + SittingIdleRandomBase + SittingIdleRandomDelay * FRand();  // time to start next idle animation

				anim_index = Rand(CommanderSittingIdleAnims.Length - 1);  // one less than total number, because we '++' it below
				if (anim_index == LastSittingIdleIndex)
					anim_index = (anim_index + 1) % (CommanderSittingIdleAnims.Length - 1);

				LastSittingIdleIndex = anim_index;  // store the non-incremented index since that's what we compare against above

				anim_index++;  // skip index 0

				Log(name $ "("$MyTankPawn.name$")"  $ ".state Idle - anim_index = " $ anim_index $ "  anim = " $ CommanderSittingIdleAnims[anim_index], 'Tank');

				AddAnimToQueue(CommanderSittingIdleAnims[anim_index], QUEUE_IDLE_PRIORITY, false, false, false, 1.0, 0.15);
			}
			else
			{
				// play the "casual idle" animation...
				AddAnimToQueue(CommanderSittingIdleAnims[0], QUEUE_IDLE_PRIORITY, false, false, false, 1.0, 0.15);
			}

			bIdleAnimDone = false;
		}
	}

	// wait a little bit before coming back out (so the commander doesn't pop out as soon as the player jumps off tank)...
	Sleep(0.5 + FRand() * 0.3);

	Log(name $ "("$MyTankPawn.name$")"  $ ".state M10Combat - Commander coming back out at " $ Level.TimeSeconds, 'Tank');

	if (HitCylinder != None)
		bAllowDamage = true;

	bSwitchToIdle = true;

	Log(name $ "("$MyTankPawn.name$")"  $ ".state M10Combat - play sitting to standing anims = " $ CommanderSittingToStandingAnim, 'Tank');

	AddAnimToQueue(CommanderSittingToStandingAnim, QUEUE_IDLE_PRIORITY, false, false, false, 1.0, 0.15);

	bHatchClosing = false;
}


state GrenadePlanted
{
Begin:
	Log(name $ "("$MyTankPawn.name$")"  $ ".state GrenadePlanted - Begin:", 'Tank');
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

	IdleRandomBase=3.0
	IdleRandomDelay=5.0

	SittingIdleRandomBase=3.0
	SittingIdleRandomDelay=3.0

	CommanderButtonUpTime=10.0

	LookAtDeltaRotation=(Pitch=0,Yaw=49152,Roll=0)
	bFlipPitchAndRoll=false

	bTankCommaderInvulnerable=false
	bScriptedHatchOpenOrClose=false
	bScriptedAnimDone=true
	bExcludeFromOracleCam=true

	bUsesHoldRifleAnim=false
}
