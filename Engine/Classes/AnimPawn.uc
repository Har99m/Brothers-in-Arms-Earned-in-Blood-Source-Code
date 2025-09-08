//=============================================================================
// AnimPawn.uc: Script to go with C++ for controlling Pawn animation well
// Revision history:
//		* Created by Chris Linder of Demiurge Studios 12/2/02
//=============================================================================

class AnimPawn extends Pawn
	native
	dependson(CharacterSetup);


const SCRIPTED_ANIM_QUEUE_PRIORITY = 8888;
const SCRIPTED_ANIM_QUEUE_LOOP_PRIORITY = 8887;

//Animation Channels
const FACE_CHANNEL = 10;
const VISEME_CHANNEL = 30;
const BLINK_CHANNEL = 40;
const THROW_CHANNEL = 8;

const TR_None = 0;
const TR_AnimStart = 1;
const TR_AnimStartNoRotation = 2;
const TR_AnimEnd = 3;
const TR_AnimEndNoRotation = 4;

//Debug
var bool LOG_DEBUG;

//Physics based animation
var byte ViewPitch;					// jjs - something to replicate so we can see which way remote clients are looking
var bool bIsIdle;					// true when standing still on the ground, Physics can be used for determining other states
var bool bWaitForAnim;				// true if the Pawn is playing an important non-looping animation (eg. landing/dodge) and doesn't feel like being interrupted
var bool bReadyForNewIdleAnim;		//Idle anim finished and ready to pick new random one.
var const bool bReverseRun;
var bool bDoTorsoTwist;
var bool bDoHeadTurn;
var bool RotateFeetWhileStanding;
var bool bScriptedCamInHead;			
var bool FootTurning;
var bool FootStill;
var const bool EyesLookAt;
var const bool HeadLookAt;
var const bool TorsoLookAt;
var const bool bIsAimingAtActor;
var const bool bIsLookingAtActor;
var const bool bIsAtLooking;
var() bool bFriendlyFireListen;
var() const bool bIsUSCharacter;
var bool bPlayingFace;				//Don't change this, use this to get status - call AnimateFace to set
var bool bPlayingViseme;			//Don't change this, use this to get status - call AnimateViseme to set
var bool bPlayingBlink;				//Don't change this, use this to get status - call AnimateBlink to set
var() bool bPawnBlinks;
var() bool bUsesHoldRifleAnim;
var bool bPawnInfoIconOnly;
var int IdleAnimIndex;				//The current idle animation index;
var const Vector OldVelocity;
var float IdleTime;

//Torso twisting/looking
var	bool bIsAtAiming;
var const int  FootRot;
var const int  OldFootRot;
var const int  TurnDir;
var const float EyesLookAtAlpha;
var const float HeadLookAtAlpha;
var const float TorsoLookAtAlpha;
var const Vector EyesLookAtPoint;
var const Vector HeadLookAtPoint;
var const Vector TorsoLookAtPoint;
var const Vector MeshEyePosition;		// GBX:PAD: This is used to stash off the median eye coordinate of the pawn
var const Rotator LeftEyeCurRotation;
var const Rotator RightEyeCurRotation;
var const Rotator HeadCurRotation;
var const Rotator TorsoCurRotation;
var const Rotator RootCurRotation;
var float EyesTurnRate;
var float HeadTurnRate;
var float TorsoTurnRate;
var const float LookAtAlphaFadeRate;
var const Actor LookAtTarget;
var const Actor AimAtTarget;
var Rotator LookAtDeltaRotation;	// for Pawns that have a non-standard Rotation, this delta adjusts their LookAt rotation
var bool	bFlipPitchAndRoll;		// exchange (and invert) the pitch and roll of head when looking at things in the world
var bool	bLookDirNotReset;		// this gets set to 'true' in UpdateLookDir() so that UpdateTwistLook() knows if it needs to reset bone rotations or not

var() int HeadMinPitch;
var() int HeadMaxPitch;
var() int HeadMinYaw;
var() int HeadMaxYaw;

//Face and Talking
var int NumFaceChannels;
var int NumBlinkChannels;
var float HoldFaceTime;				//Don't change this - set by PlayFaceAnim
var float HoldBlinkTime;			//Don't change this - set by PlayBlink
var float VisemeScaleTopLip;		// Scale of viseme animations (0.0 - 1.0), 0.5=less exaggerated
var float VisemeScaleJaw;			// Scale of viseme animations (0.0 - 1.0), 0.5=less exaggerated

//Eyes
var() int EyeMaxDeltaInside;		//Max eye can turn towards nose
var() int EyeMaxDeltaOutside;		//Max eye can turn towards ear
var() int EyeMaxDeltaUp;			//Max eye can look up
var() int EyeMaxDeltaDown;			//Max eye can look down
var() int LeftEyeYawOffset;			//An offset to apply to the left eye to get it to line up correctly
var() int LeftEyePitchOffset;		//An offset to apply to the eyes to get them to line up correctly
var() int RightEyeYawOffset;		//An offset to apply to the right eye to get it to line up correctly
var() int RightEyePitchOffset;		//An offset to apply to the eyes to get them to line up correctly

//Anim Names
//var name WalkAnims[4];				// 0=forward, 1=backwards, 2=left, 3=right
//var name CrouchAnims[4];
//var name SwimAnims[4];
//var name CrouchTurnRightAnim;
//var name CrouchTurnLeftAnim;
//var name IdleCrouchAnim;
//var name IdleSwimAnim;
//var name IdleAnim;
//var name IdleRestAnim[10];
var name IdleFaceAnim;
var name BlinkAnim;
//var name TakeoffStillAnim;
//var name TakeoffAnims[4];
//var name AirStillAnim;
//var name AirAnims[4];
//var name LandStillAnim;
//var name LandAnims[4];

//Bone names
var name RootBone;
var name HeadBone;
var name SpineBone1;
var name SpineBone2;
var name LeftEye;
var name RightEye;

var float PawnBlinkDelayBase;  // time delay between each eye blink
var float PawnBlinkDelayDelta;  // random offset to add to PawnBlinkDeltaBase
var float PawnBlinkTime;  // next time blick should occur
var int PawnDoubleBlinkCount;

// LipSync variables  (these should be UDOUBLE, but since UnrealScript doesn't support double, make array of 2 floats...
var int LipSyncData;				// this should really be a 'void *', but since UnrealScript doesn't support 'void *', use int
var float LipSyncOffsetTime[2];
var float LipSyncStartTime[2];		// the game time of the first lipsync viseme
var float LipSyncUpdateTime[2];		// the game time when the viseme animation needs to be updated
var float LipSyncBeginTime[2];		// game time when this viseme animation started
var float LipSyncEndTime[2];
var float LipSyncDuration[2];
var float LipSyncPausedTime[2];		// time when lipsync animations were paused (used when animation resumes)
var int LipSyncIndex;
var int LipSyncVisemeIndex;
var int LipSyncPhonemeCount;
const MAX_VISEME = 11;
var name VisemeAnimNames[MAX_VISEME];		// animations that play visemes for the lipsync phonemes

var bool m_bDisableAnimQueue;		// Shut down the animqueue for a time, so that mappers can run scripted animations with no interferance.

struct native export AnimQueueElement
{
	var name		szAnimName;
	var float		flRate;
	var float		flTween;
	var int			nChannel;
	var byte		bLoop;
	var name		szBlendBone;
	var	int			nPriority;
	var float		flBlendAlpha;
	var	float		flInTime;
	var float		flOutTime;
	var byte		bPlaying;
	var byte		bPlayFull;
	var byte		bRootMotion;
	var byte		bResetWhenComplete;
	var byte		bRestartWhenComplete;
	var byte		bTeleportRootType;
	var byte		bEndAnimCalled;
	var	class<PawnAnimExtra> PawnAnimExtraClass;
};

var array<AnimQueueElement> AnimQueue;

// GBX:PAD: This is used to define an array of extended attachments to an Actor (e.g. swapped out heads, arms, wheels, etc)
var()	export editinline	array<ExtendedAttachmentInfo>	ExtendedAttachments;	// A list of extended attachments to this mesh
var() array<Material> ExtendedSkins;				// Skins to be copied over to extended attachments

var()	export editinline	array<ScriptedAttachmentInfo>	ScriptedAttachments;	// A list of scripted static mesh attachments on this mesh

var()	MeshAnimation		MeshAnim;
var()	string				MeshAnimName;
var		string				CurMeshAnimName;

struct native export IdleQueueAnim
{
	var name		szAnimName;
	var byte		bAnimHasBeenPlayed;
};

var array<IdleQueueAnim> IdleQueue;
var bool		m_fRandomIdleQueue;
var bool		m_fRunNextQueueIdle;
var int			m_nNextIdleQueueAnim;

var name	m_szLookBoneName;

const CHAR_INFO_STARTFADE = 0.5f;
const CHAR_INFO_ENDFADE = 0.75f;
const FRIENDLY_NAME_FONT_SCALE = 0.9;// CEK-FONT 0.7;

var float			m_flLastDisplayPawnInfo;
var float			m_flLastDisplayPawnNoShoot;

var FriendlyListener MyFriendlyListener;

var (AnimPawn)  CharacterSetup.EUSCharacterTypes	m_eCharacterType;
var int				m_nNewCharType;
var int				m_nCharType;
var class<CharacterSetup> CharacterSetupClass; // used to configure the pawn's head and facial package

var name		ScriptedViewBoneName;
var vector		ScriptedViewOffset;

var float		m_flRank;

//DHW+ 
var bool		bhasWeaponName;	//-- This flag acts as a blocker for the weaponpickup touch function so it displays the name 
								//-- of the first weapon touched not the last.

var float		bthrowWeapon;	//-- This flag keeps track of whether the user wants to throw their weapon during the next
								//-- weapon pickup touch.  It is a float so that stale throw commands are not cared over.
//DHW-

//Replication
// GBX:PAD: I've taken out the bulk of these variables I was replicating.  We should probably just start adding them back as needed,
// if they are even needed.
replication
{
//    reliable if (bNetDirty && (Role==ROLE_Authority))
//		bDoTorsoTwist, EyesLookAt, EyesLookAtPoint, HeadLookAt, HeadLookAtPoint, TorsoLookAt, TorsoLookAtPoint, MeshAnimName;
    reliable if (bNetDirty && (Role==ROLE_Authority))
		bDoTorsoTwist, MeshAnimName, TorsoLookAt, TorsoLookAtPoint, bIsAtAiming, m_nNewCharType, CharacterSetupClass,
		bIsAimingAtActor, AimAtTarget, m_nCharType;
	reliable if (bNetInitial && (Role==ROLE_Authority))
		bPawnBlinks;
}

//Native Functions
simulated native function int Get4WayDirection( );
simulated native function int Get4WayDirectionVel( Vector InVelocity );
simulated native function SetAimAtPoint(Vector point, optional bool Torso);
simulated native function SetLookAtPoint(Vector point, optional bool Eyes, optional bool Head);
simulated native function SetAimAtTarget(Actor aTarget, optional bool Torso);
simulated native function SetLookAtTarget(Actor aTarget, optional bool Eyes, optional bool Head);
simulated native function StopLookAt(optional bool Eyes, optional bool Head, optional bool Torso);
simulated native function ResetLookAt(optional bool Eyes, optional bool Head, optional bool Torso);
simulated native function ResetLookAtImmediate(optional bool Eyes, optional bool Head, optional bool Torso);
simulated native function SetCharacterRank(float nRank);
simulated native function ResetRootRotation( );

simulated native function DrawSelfForGBXHudC(canvas Canvas, Hud Hud, FontInfo Fonts, int nPass);

simulated function PostBeginPlay()
{
	local int		i, j;

	Super.PostBeginPlay();

//	log("Loading extended attachments", 'Pawn');
	for( i = 0; i < ExtendedAttachments.Length; i++ )
	{
		if (ExtendedAttachments[i] != None)
		{
			ExtendedAttachments[i].m_AttachedPart = Spawn( class'AttachedPart', self );
			if (ExtendedSkins.Length > 0)
			{
				for (j = 0; j < ExtendedSkins.Length; j++)
				{
					if (ExtendedSkins[j] != None)
					{
						ExtendedAttachments[i].m_AttachedPart.Skins[j] = ExtendedSkins[j];
					}
				}
			}
			if (ExtendedAttachments[i].m_szGroupName != "")
				ExtendedAttachmentNamedGroup( ExtendedAttachments[i].m_AttachedPart, ExtendedAttachments[i].m_szGroupName );
			else
				ExtendedAttachment( ExtendedAttachments[i].m_AttachedPart, ExtendedAttachments[i].m_nmSocketName, ExtendedAttachments[i].m_nmPartName );
		}
	}

	VisemeAnimNames[0]='viseme_NULL';
	VisemeAnimNames[1]='viseme_A';
	VisemeAnimNames[2]='viseme_AH';
	VisemeAnimNames[3]='viseme_E';
	VisemeAnimNames[4]='viseme_F';
	VisemeAnimNames[5]='viseme_M';
	VisemeAnimNames[6]='viseme_O';
	VisemeAnimNames[7]='viseme_R';
	VisemeAnimNames[8]='viseme_S';
	VisemeAnimNames[9]='viseme_SH';
	VisemeAnimNames[10]='viseme_U';
}

simulated event PostNetBeginPlay()
{
	local MeshAnimation	aMeshAnim;
	
	Super.PostNetBeginPlay();

	//Log(self $ " AnimPawn::PostNetBeginPlay() checking to see if we need to load, MeshAnimName " $ MeshAnimName $ " CurMeshAnimName = " $ CurMeshAnimName, 'AnimPawn');

	// GBX:PAD: I feel really dirty right now, but there was a flag that SHOULD have been set in the maps to say
	// that some AnimPawns should not default to a rifle hold animation set.  It wasn't done, so now I have to check
	// to see if certain character packages can actually use the rifle hold set.
	if (Mesh != None)
	{
		if (bUsesHoldRifleAnim && (Mesh.Outer.Name != 'K_character_us') && (Mesh.Outer.Name != 'K_character_de') && (Mesh.Outer.Name != 'mp_k_character_us') && (Mesh.Outer.Name != 'mp_k_character_de'))
		{
			log(self$".PostNetBeginPlay() - Setting "$Mesh$" bUsesHoldRifleAnim to false");
			bUsesHoldRifleAnim = false;
		}
		if ((MeshAnimName != "") && (CurMeshAnimName != MeshAnimName))
		{
			aMeshAnim = MeshAnimation(DynamicLoadObject(MeshAnimName,class'MeshAnimation'));
			if (aMeshAnim != None)
			{
				if (MeshAnim != None)
					UnlinkSkelAnim(MeshAnim, false);
				if (LinkSkelAnim(aMeshAnim))
				{
					//Log(self $ " AnimPawn::PostNetBeginPlay() loaded, linking up", 'AnimPawn');

					MeshAnim = aMeshAnim;
					CurMeshAnimName = MeshAnimName;
				}
				bInitializeAnimation = false;
			}
		}
		else // re-enabling this fallback for Paris... 2004-07-21 JWS
		{
			//Log(self $ " AnimPawn::PostNetBeginPlay() don't need to load", 'AnimPawn');

			if ((MeshAnim == None) && (bUsesHoldRifleAnim))
			{
				//Log(self $ " AnimPawn::PostNetBeginPlay() fallback to a_hold_rifle", 'AnimPawn');

				if (Level.bUrbanCover)
				{
					aMeshAnim = MeshAnimation(DynamicLoadObject("a_corner_city.a_corner_city",class'MeshAnimation'));
				}
				else
				{
					aMeshAnim = MeshAnimation(DynamicLoadObject("a_corner_standard.a_hold_rifle",class'MeshAnimation'));
				}
				if (aMeshAnim != None)
				{
					LinkSkelAnim(aMeshAnim);
				}
				
				aMeshAnim = MeshAnimation(DynamicLoadObject("a_hold_rifle.a_hold_rifle",class'MeshAnimation'));
				if (aMeshAnim != None)
				{
					if (MeshAnim != None)
						UnlinkSkelAnim(MeshAnim, false);
					if (LinkSkelAnim(aMeshAnim))
					{
						MeshAnim = aMeshAnim;
						MeshAnimName = "a_hold_rifle.a_hold_rifle";
						CurMeshAnimName = "a_hold_rifle.a_hold_rifle";
					}
				}
				bInitializeAnimation = false;

				PlayWaiting();
				PlayMoving();
			}
		}
	}

	if ( bIsUSCharacter || bFriendlyFireListen )
	{
		CharacterSetupClass = class'CharacterSetupUSA';
		SetCharacterType( m_eCharacterType );
	}
	
	if ( bFriendlyFireListen && (Role == ROLE_Authority) )
	{
		CreateFriendlyListener(); // Only the server needs bullet listeners now, since the client hears about whizzes from the server
	}
}

simulated event Tick(float Delta)
{
	Super.Tick( Delta );

	//DHW +
	// -- This zeros out a flag every tick so that the user will pick up the right weapon when weapons are stacked
	bhasWeaponName = false;
	
	// -- This decrements the throwflags every tick so that stale throws are not executed late
	if (bthrowWeapon > 0.0f)
	{
		bthrowWeapon -= 1.0f;
	}
	//DHW -

	if ((bPawnBlinks) && (PawnBlinkTime < Level.TimeSeconds))
	{
		// 10 percent of the time check if we can double blink...
		if ((Rand(100) < 10) && (PawnDoubleBlinkCount > 3))
		{
			// double blink times are very short...
			PawnBlinkTime = Level.TimeSeconds + 0.5 + 0.5 * FRand();
			PawnDoubleBlinkCount = 0;  // don't double blink again for at least 3 normal blinks
		}
		else
		{
			PawnBlinkTime = Level.TimeSeconds + PawnBlinkDelayBase + PawnBlinkDelayDelta * FRand();
			PawnDoubleBlinkCount++;
		}

		AnimateBlink(true);
		PlayBlink(0.0, 0.0);
	}
	
	// GBX:PAD: If the animpawn has an auto-list of animations to play, then if this flag is set it means one of the
	// animations has finished and the next should be played.
	if (m_fRunNextQueueIdle)
	{
		if (m_fRandomIdleQueue)
		{
			m_nNextIdleQueueAnim = Rand( IdleQueue.Length );
		}

		if (LOG_DEBUG)
			log(self$".Tick() - "$Tag$" - "$m_nNextIdleQueueAnim$" - "$IdleQueue[ m_nNextIdleQueueAnim ].szAnimName, 'AnimPawn');
		AddAnimToQueue(IdleQueue[ m_nNextIdleQueueAnim ].szAnimName, 7777, false, true,,,, class'PawnAnimIdleListCallback');
		
		m_nNextIdleQueueAnim += 1;
		if (m_nNextIdleQueueAnim >= IdleQueue.Length)
		{
			m_nNextIdleQueueAnim = 0;
		}
		m_fRunNextQueueIdle = false;
	}
}

simulated event PostNetReceive()
{
	local MeshAnimation	aMeshAnim;
	
	//Log(self $ " AnimPawn::PostNetReceive() is it time to change the anims? MeshAnimName = " $ MeshAnimName $ " CurMeshAnimName =" $ CurMeshAnimName, 'AnimPawn');
	
	if ((Mesh != None) && (MeshAnimName != "") && (MeshAnimName != CurMeshAnimName))
	{
		//Log(self $ " AnimPawn::PostNetReceive() time to change the anims!! MeshAnimName = " $ MeshAnimName $ " CurMeshAnimName =" $ CurMeshAnimName, 'AnimPawn');

		aMeshAnim = MeshAnimation(DynamicLoadObject(MeshAnimName,class'MeshAnimation'));
		if (aMeshAnim != None)
		{
			//Log(self $ " AnimPawn::PostNetReceive() DynamicLoadObject worked", 'AnimPawn');

			if (MeshAnim != None)
				UnlinkSkelAnim(MeshAnim, false);
			if (LinkSkelAnim(aMeshAnim))
			{
				//Log(self $ " AnimPawn::PostNetReceive() LinkSkelAnim worked", 'AnimPawn');

				CurMeshAnimName = MeshAnimName;
				MeshAnim = aMeshAnim;
				bInitializeAnimation = false;

				// Since we're changing animation sets, make sure to flush the animation queue so we don't get
				// stuck on an idle that is no longer valid.
				FlushAnimQueueChannel( 0,, true );

				PlayWaiting();
				PlayMoving();
			}
		}
	}
}

function name GetWeaponBoneFor(Inventory I)
{
	return 'rifle_hold';
}


simulated function AnimateFace(bool bAnimate)
{
	if(LOG_DEBUG)
		log("AnimateFace "$bAnimate, 'AnimPawn');

	if(bPlayingFace != bAnimate)
	{
		bPlayingFace = bAnimate;

		if(bPlayingFace)
			StartFace();
		else
			StopFace();
	}
}


simulated function AnimateBlink(bool bAnimate)
{
	if(LOG_DEBUG)
		log("AnimateBlink "$bAnimate, 'AnimPawn');

	if(bPlayingBlink != bAnimate)
	{
		bPlayingBlink = bAnimate;

		if(bPlayingBlink)
			StartBlink();
		else
			StopBlink();
	}
}


simulated function PlayFaceAnim(name Sequence, float TweenInTime, float TweenOutTime)
{
	local int i;
	
	if (DrawType == DT_StaticMesh)
	{
		return;
	}
	
	for(i = 0; i < NumFaceChannels; i++)
	{
		PlayAnim(Sequence,, TweenInTime, FACE_CHANNEL+i);
	}

	HoldFaceTime = TweenOutTime;
}


simulated function PlayBlink(float TweenInTime, float TweenOutTime)
{
	PrivatePlayBlink(BlinkAnim, TweenInTime, TweenOutTime);
}


simulated function PrivatePlayBlink(name Sequence, float TweenInTime, float TweenOutTime)
{
	local int i;

	if (DrawType == DT_StaticMesh)
	{
		return;
	}
	
	for(i = 0; i < NumBlinkChannels; i++)
	{
		PlayAnim(Sequence,, TweenInTime, BLINK_CHANNEL+i);
	}

	HoldBlinkTime = TweenOutTime;
}

event DisableAutoFacialExpression( bool bDisable );

simulated event AnimEnd( int Channel )
{
	local int		i;

	for( i = 0; i < AnimQueue.Length; ++i )
	{
		if ((AnimQueue[ i ].nChannel == Channel) && (AnimQueue[ i ].bPlaying == 1))
		{
			if ( AnimQueue[ i ].bEndAnimCalled != 1 )
			{
				AnimQueue[ i ].bEndAnimCalled = 1;		// Prevents EndAnim() from being indirectly called by itself.

				if (AnimQueue[ i ].PawnAnimExtraClass != None)
					AnimQueue[ i ].PawnAnimExtraClass.Static.EndAnim( self, false, false );

				if ( AnimQueue[ i ].bLoop == 1 )		// Looping animations: EndAnim() will need to get called again next time it cycles.
					AnimQueue[ i ].bEndAnimCalled = 0;

				if(LOG_DEBUG)
					log(self$".EndAnim( "$self$", false, false ) - "$Tag$" - "$AnimQueue[ i ].szAnimName$" - "$Level.TimeSeconds$" - "$Channel, 'AnimPawn');
			}
			if (AnimQueue[ i ].bResetWhenComplete == 1)
			{
				AnimBlendToAlpha(Channel, 0, 0.0);
				if(LOG_DEBUG)
					log(self$".AnimQueue[ "$i$" ].bResetWhenComplete = "$AnimQueue[ i ].bResetWhenComplete, 'AnimPawn');
			}
			break;
		}
	}

	// If the current animation is looping, don't bother to play it again.
	if (i < AnimQueue.Length)
	{
		if ((AnimQueue[ i ].bLoop != 1) || (AnimQueue[ i ].bRestartWhenComplete == 1))
			PlayAnimFromQueue( Channel, false, false );
		else
		{
			if (AnimQueue[ i ].PawnAnimExtraClass != None)
				AnimQueue[ i ].PawnAnimExtraClass.Static.BeginAnim( self );
			if(LOG_DEBUG)
				log(self$".BeginAnim( "$self$" ) - "$Tag$" - "$AnimQueue[ i ].szAnimName$" - "$Level.TimeSeconds$" - "$Channel, 'AnimPawn');
		}
	}

	if(Channel == FACE_CHANNEL)
	{
		PlayFaceAnim(IdleFaceAnim,HoldFaceTime, 99999);
	}
	else if(Channel == BLINK_CHANNEL)
	{
		AnimateBlink(false);
	}
}



simulated function StartFace()
{
	if(LOG_DEBUG)
		log("StartFace", 'AnimPawn');

	AnimBlendParams(FACE_CHANNEL+0, 1.0, 0.0, 0.5, 'LLBrow01');
	AnimBlendParams(FACE_CHANNEL+1, 1.0, 0.0, 0.5, 'LMBrow01');
	AnimBlendParams(FACE_CHANNEL+2, 1.0, 0.0, 0.5, 'LRBrow01');
	AnimBlendParams(FACE_CHANNEL+3, 1.0, 0.0, 0.5, 'LEye01');
	AnimBlendParams(FACE_CHANNEL+4, 1.0, 0.0, 0.5, 'LCheek01');
	AnimBlendParams(FACE_CHANNEL+5, 1.0, 0.0, 0.5, 'LLUpperLip01');
	AnimBlendParams(FACE_CHANNEL+6, 1.0, 0.0, 0.5, 'LMUpperLip01');
	AnimBlendParams(FACE_CHANNEL+7, 1.0, 0.0, 0.5, 'JawBone01');
	AnimBlendParams(FACE_CHANNEL+8, 1.0, 0.0, 0.5, 'RLBrow01');
	AnimBlendParams(FACE_CHANNEL+9, 1.0, 0.0, 0.5, 'RMBrow01');
	AnimBlendParams(FACE_CHANNEL+10, 1.0, 0.0, 0.5, 'RRBrow01');
	AnimBlendParams(FACE_CHANNEL+11, 1.0, 0.0, 0.5, 'REye01');
	AnimBlendParams(FACE_CHANNEL+12, 1.0, 0.0, 0.5, 'RCheek01');
	AnimBlendParams(FACE_CHANNEL+13, 1.0, 0.0, 0.5, 'RRUpperLip01');
	AnimBlendParams(FACE_CHANNEL+14, 1.0, 0.0, 0.5, 'RMUpperLip01');

	NumFaceChannels = 15;
}



simulated function StopFace()
{
	if(LOG_DEBUG)
		log("StopFace", 'AnimPawn');

	AnimBlendToAlpha(FACE_CHANNEL+0, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+1, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+2, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+3, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+4, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+5, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+6, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+7, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+8, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+9, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+10, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+11, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+12, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+13, 0, 0.4);
	AnimBlendToAlpha(FACE_CHANNEL+14, 0, 0.4);
}


simulated function StartBlink()
{
	if(LOG_DEBUG)
		log("StartBlink", 'AnimPawn');

	AnimBlendParams(BLINK_CHANNEL+0, 1.0, 0.0, 0.5, 'eyelids');

	NumBlinkChannels = 1;
}


simulated function StopBlink()
{
	if(LOG_DEBUG)
		log("StopBlink", 'AnimPawn');

	AnimBlendToAlpha(BLINK_CHANNEL+0, 0, 0.1);
}


simulated event UpdateNinePointBlend( float DeltaTime, Rotator NewRotation )
{
}


simulated event UpdateTorsoRotation( float DeltaTime, Rotator NewRotation )
{
}


simulated function Rotator HeadViewRotation()
{
	local	Rotator	ViewRotation;

	ViewRotation = Rotation;
	// GBX:PAD: These multiplayers take off some multipliers added on to the rotation when it's passed on to the bone.
	// In order to make this rotation correct for the world, I'm taking the modifiers back off.
	ViewRotation.Yaw -= (HeadCurRotation.Yaw * 6);
	ViewRotation.Pitch = (HeadCurRotation.Roll * 2);

	return ViewRotation;
}

simulated function Rotator TorsoViewRotation()
{
	local	Rotator	ViewRotation;

	ViewRotation = Rotation;
	// GBX:PAD: These multiplayers take off some multipliers added on to the rotation when it's passed on to the bone.
	// In order to make this rotation correct for the world, I'm taking the modifiers back off.
	ViewRotation.Yaw -= (TorsoCurRotation.Yaw * 2);
	ViewRotation.Pitch = (TorsoCurRotation.Roll * 2);

	return ViewRotation;
}

simulated event float GetAimingSourceHeight()
{
	if (Weapon != None)
	{
		return (Weapon.GetMuzzleLocationWorld().Z - Location.Z);
	}
	return (EyePosition().Z);
}

simulated function bool PlayAnimFromQueue( int	nChannel, bool fInterrupt, bool fReplayAnim )
{
	local	int		i;
	local	bool	fRootMotion;
	local	byte	bTeleportRootType;

	bTeleportRootType = TR_None;
	for( i = 0; i < AnimQueue.Length; ++i )
	{
		if ( (AnimQueue[ i ].nChannel == nChannel) && (AnimQueue[ i ].bPlaying == 1) )
		{
			if (fInterrupt)
			{
				if ( AnimQueue[ i ].bEndAnimCalled != 1 )
				{
					AnimQueue[ i ].bEndAnimCalled = 1;

					if (AnimQueue[ i ].PawnAnimExtraClass != None)
						AnimQueue[ i ].PawnAnimExtraClass.Static.EndAnim( self, false, true );

					if ( AnimQueue[ i ].bLoop == 1 )		// Looping animations: EndAnim() will need to get called again next time it cycles.
						AnimQueue[ i ].bEndAnimCalled = 0;
				}
			}
			if (AnimQueue[ i ].bRootMotion == 1)
				LockRootMotion( 2 );
			if (AnimQueue[ i ].bResetWhenComplete == 1)
			{
				AnimBlendToAlpha(nChannel, 0, 0.0);
				if(LOG_DEBUG)
					log(self$".AnimQueue[ "$i$" ].bResetWhenComplete = "$AnimQueue[ i ].bResetWhenComplete, 'AnimPawn');
			}
			if ((AnimQueue[ i ].bTeleportRootType == TR_AnimStart) || (AnimQueue[ i ].bTeleportRootType == TR_AnimStartNoRotation))
				bTeleportRootType = AnimQueue[ i ].bTeleportRootType;
			if ((AnimQueue[ i ].bLoop == 1) || fReplayAnim)
			{
				AnimQueue[ i ].bPlaying = 0;
			}
			else
			{
				AnimQueue.Remove( i, 1 );
			}
			break;
		}
	}

	for( i = 0; i < AnimQueue.Length; ++i )
	{
		if( AnimQueue[ i ].nChannel == nChannel )
		{
			if (AnimQueue[ i ].bRootMotion == 1)
				LockRootMotion( 0 );
// GBX:PAD: I'm going to comment this out for now since I don't think it's necessary any more with other fixes that have
// happened
//			if (AnimQueue[ i ].bTeleportRootType == 1)
//			{
//				m_fDispositionAnimPlaying = true;
//			}
			if ((AnimQueue[ i ].bTeleportRootType == TR_AnimEnd) || (AnimQueue[ i ].bTeleportRootType == TR_AnimEndNoRotation))
				bTeleportRootType = AnimQueue[ i ].bTeleportRootType;
			if (AnimQueue[ i ].flBlendAlpha > 0.0)
			{
				AnimBlendParams(nChannel, AnimQueue[ i ].flBlendAlpha, AnimQueue[ i ].flInTime, AnimQueue[ i ].flOutTime, AnimQueue[ i ].szBlendBone, false);
				if (AnimQueue[ i ].bLoop == 1)
				{
					LoopAnim(AnimQueue[ i ].szAnimName, AnimQueue[ i ].flRate, AnimQueue[ i ].flTween, AnimQueue[ i ].nChannel,, bTeleportRootType);
					AnimQueue[ i ].bRestartWhenComplete = 0;
				}
				else
					PlayAnim(AnimQueue[ i ].szAnimName, AnimQueue[ i ].flRate, AnimQueue[ i ].flTween, AnimQueue[ i ].nChannel,, bTeleportRootType);
			}
			else
			{
				if (AnimQueue[ i ].bRootMotion == 1)
					fRootMotion = true;
				if (AnimQueue[ i ].bLoop == 1)
				{
					LoopAnim( AnimQueue[ i ].szAnimName, AnimQueue[ i ].flRate, AnimQueue[ i ].flTween, 0, fRootMotion, bTeleportRootType );
					AnimQueue[ i ].bRestartWhenComplete = 0;
				}
				else
					PlayAnim( AnimQueue[ i ].szAnimName, AnimQueue[ i ].flRate, AnimQueue[ i ].flTween, 0, fRootMotion, bTeleportRootType );
			}
			if(LOG_DEBUG)
				log (self$".PlayAnimFromQueue( "$nChannel$", "$fInterrupt$", "$fReplayAnim$" ) - "$AnimQueue[ i ].szAnimName$" - "$AnimQueue[ i ].bLoop$" - "$Level.TimeSeconds$" - "$bTeleportRootType, 'AnimPawn');
// GBX:PAD: I'm going to comment this out for now since I don't think it's necessary any more with other fixes that have
// happened
//			if (bTeleportRootType == 1)
//				m_fDispositionAnimPlaying = false;
			AnimQueue[ i ].bPlaying = 1;
			if (AnimQueue[ i ].PawnAnimExtraClass != None)
				AnimQueue[ i ].PawnAnimExtraClass.Static.BeginAnim( self );
			return true;
		}
	}

	return false;
}

simulated function bool AddAnimToQueue( name szAnimName, int nPriority, bool fPlayFull, optional bool fLoop,
									    optional bool fRootMotion, optional float flRate, optional float flTween,
										optional class<PawnAnimExtra> PawnAnimExtraClass, optional int nChannel,
										optional name szBlendBone, optional float flBlendAlpha,	optional float flInTime,
										optional float flOutTime, optional bool fResetWhenComplete, optional byte bTeleportRootType )
{
	local	int		i;
	local	bool	fPlaying, fReturn, fInterrupt, fUpdate;
	local	AnimQueueElement	anElement;
	local	int		nLoopSlot, nUpdateSlot;

	if ((Controller != None) && Controller.bControlAnimations)
	{
		return false;
	}

	// This means the guy is dead and has been set to not accept other input to his body.  By the time this flag is
	// set, the guy should have been put into either a death animation, or a Karma death state and should NOT play
	// ANY animations after that point.  Also, if the guy is dead and you're trying to play an animation on any
	// channel other than the main one, don't animate him.
	if ((Health <= 0) && (nChannel > 0))
	{
		return false;
	}
	
	if (m_bDisableAnimQueue)
	{
		return false;
	}

	if ((DrawType == DT_StaticMesh) || (Mesh == None))
	{
		log(self$".AddAnimToQueue - Error: Called with no mesh set");
		if (PawnAnimExtraClass != None)
		{
			PawnAnimExtraClass.Static.EndAnim( self, true, false );
		}
		return false;
	}

	if (szAnimName == '')
	{
		log(self$".AddAnimToQueue - Error: Called with no anim name");
		return false;
	}

	if (!HasAnim( szAnimName ))
	{
		log(self$".AddAnimToQueue - Error: Animation "$szAnimName$" does not exist in this set");
		if (PawnAnimExtraClass != None)
		{
			PawnAnimExtraClass.Static.EndAnim( self, true, false );
		}
		return false;
	}
	
	fPlaying = false;
	fInterrupt = false;
	nLoopSlot = -1;
	nUpdateSlot = -1;
	if(LOG_DEBUG)
		log(self$".AddAnimToQueue( "$szAnimName$", "$nPriority$", "$flRate$", "$flTween$", "$nChannel$", "$szBlendBone$", "$flBlendAlpha$", "$flInTime$", "$flOutTime$", "$PawnAnimExtraClass$", "$fLoop$", "$bTeleportRootType$" ) - "$Tag, 'AnimPawn');
	fReturn = false;
	for( i = 0; i < AnimQueue.Length; ++i )
	{
		if (AnimQueue[ i ].nChannel == nChannel)
		{
			if(LOG_DEBUG)
				log(self$".AddAnimToQueueTest() "$Tag$" - "$AnimQueue[ i ].szAnimName$", "$AnimQueue[ i ].nPriority$", "$AnimQueue[ i ].bLoop, 'AnimPawn');

			if (AnimQueue[ i ].szAnimName == szAnimName)
			{
				if (flRate == 0.0f)
				{
					AnimQueue[ i ].flRate = 1.0f;
				}
				else
				{
					AnimQueue[ i ].flRate = flRate;
				}
				AnimQueue[ i ].flTween = flTween;
				AnimQueue[ i ].nPriority = nPriority;
				if (AnimQueue[ i ].bPlaying == 0)
				{
					if (PawnAnimExtraClass != None)
					{
						PawnAnimExtraClass.Static.EndAnim( self, true, false );
					}
				}
				else if (AnimQueue[ i ].bPlayFull == 0)
				{
					PlayAnimFromQueue( nChannel, true, true );
				}
				fUpdate = true;
				fReturn = true;
				nUpdateSlot = i;
			}

			if (fLoop)
			{
				if ((AnimQueue[ i ].nPriority > nPriority) && (AnimQueue[ i ].bLoop == 1))
				{
					fReturn = true;
				}
			}
			else
			{
				if ((AnimQueue[ i ].nPriority > nPriority) && (AnimQueue[ i ].bLoop != 1))
				{
					fReturn = true;
				}
			}

			if (fReturn)
			{
				if (PawnAnimExtraClass != None)
				{
					PawnAnimExtraClass.Static.EndAnim( self, true, false );
				}

				return false;
			}

			if (AnimQueue[ i ].bPlaying == 1)
			{
				fPlaying = true;
				if (AnimQueue[ i ].bLoop != 1)
				{
					if ((AnimQueue[ i ].bPlayFull == 0) && !fLoop)
					{
						fInterrupt = true;
					}
				}
				else
				{
//					if (!fLoop && (nPriority > AnimQueue[ i ].nPriority))
					if (nPriority > AnimQueue[ i ].nPriority)
					{
						fInterrupt = true;
					}
				}
			}

			if (AnimQueue[ i ].bLoop == 1)
				nLoopSlot = i;
		}
	}

	// GBX:PAD: Even if we're just updating an existing queue entry, I want to do some other checks on it later on, but
	// all the queue entry creation logic needs to be blown off in that case.
	if (!fUpdate)
	{
		anElement.bEndAnimCalled = 0;

		if(LOG_DEBUG)
			log(self$".AddAnimToQueue( "$szAnimName$", "$nPriority$", "$flRate$", "$flTween$", "$nChannel$", "$szBlendBone$", "$flBlendAlpha$", "$flInTime$", "$flOutTime$", "$PawnAnimExtraClass$", "$fLoop$" ) - "$Tag$" - "$Level.TimeSeconds, 'AnimPawn');
		anElement.szAnimName = szAnimName;
		if (flRate == 0.0)
			anElement.flRate = 1.0;
		else
			anElement.flRate = flRate;
		anElement.flTween = flTween;
		anElement.nChannel = nChannel;
		if (fLoop)
			anElement.bLoop = 1;
		else
			anElement.bLoop = 0;
		anElement.szBlendBone = szBlendBone;
		anElement.nPriority = nPriority;
		anElement.flBlendAlpha = flBlendAlpha;
		// GBX:PAD: I'm putting this in here for now as an experiment to see if forcing a uniform blend for all
		// channel 0 animations will smooth out some of our abrupt popping.
		if (nChannel == 0)
		{
			anElement.flInTime = 0.3;
		}
		else
		{
			anElement.flInTime = flInTime;
		}
		anElement.flOutTime = flOutTime;
		anElement.PawnAnimExtraClass = PawnAnimExtraClass;
		anElement.bPlaying = 0;
		if (fPlayFull)
			anElement.bPlayFull = 1;
		else
			anElement.bPlayFull = 0;
		if (fRootMotion)
			anElement.bRootMotion = 1;
		else
			anElement.bRootMotion = 0;
		if (fResetWhenComplete)
			anElement.bResetWhenComplete = 1;
		else
			anElement.bResetWhenComplete = 0;
		anElement.bTeleportRootType = bTeleportRootType;
		if (nLoopSlot >= 0)
		{
			if (fLoop)
			{
				// GBX:PAD: Make sure this looping animation inherits the status of the animation it's replacing, otherwise it
				// causes issues with the animend checks.
				anElement.bPlaying = AnimQueue[ nLoopSlot ].bPlaying;
				if (AnimQueue[ nLoopSlot ].bPlaying == 1)
					anElement.bRestartWhenComplete = 1;
				AnimQueue.Remove( nLoopSlot, 1 );
				AnimQueue.Length = AnimQueue.Length + 1;
				AnimQueue[ AnimQueue.Length - 1 ] = anElement;
			}
			else
			{
				AnimQueue.Length = AnimQueue.Length + 1;
				AnimQueue[ AnimQueue.Length - 1 ] = AnimQueue[ nLoopSlot ];
				AnimQueue[ nLoopSlot ] = anElement;
			}
		}
		else
		{
			AnimQueue.Length = AnimQueue.Length + 1;
			AnimQueue[ AnimQueue.Length - 1 ] = anElement;
		}

		i = 0;
		do
		{
			if ((AnimQueue[ i ].nChannel == nChannel) && (AnimQueue[ i ].nPriority < nPriority) && (AnimQueue[ i ].bLoop != 1) && ((AnimQueue[ i ].bPlaying == 0) || (AnimQueue[ i ].bPlayFull == 0)))
			{
				if (AnimQueue[ i ].PawnAnimExtraClass != None && AnimQueue[ i ].bEndAnimCalled != 1 )
				{
					AnimQueue[ i ].bEndAnimCalled = 1;

					if (AnimQueue[ i ].bPlaying == 0)
					{						
						AnimQueue[ i ].PawnAnimExtraClass.Static.EndAnim( self, true, false );
					}
					else
					{
						AnimQueue[ i ].PawnAnimExtraClass.Static.EndAnim( self, false, true );
					}				
				}
				if ((AnimQueue[ i ].bPlaying == 1) && (AnimQueue[ i ].bResetWhenComplete == 1))
				{
					AnimBlendToAlpha(nChannel, 0, 0.0);
					if(LOG_DEBUG)
						log(self$".AnimQueue[ "$i$" ].bResetWhenComplete = "$AnimQueue[ i ].bResetWhenComplete, 'AnimPawn');
				}
				AnimQueue.Remove( i, 1 );
			}
			i++;
		}
		until (i >= AnimQueue.Length);
	}
	
	if (!fPlaying || fInterrupt)
	{
		if(LOG_DEBUG)
			log(self$".AddAnimToQueuePlay() "$fPlaying$", "$fInterrupt, 'AnimPawn');
		PlayAnimFromQueue( nChannel, fInterrupt, false );
	}
}

simulated function FlushAnimQueueChannel( int nChannel, optional bool bLoopingOnly, optional bool bDeleteAll )
{
	local	int		i;

	i = 0;
	while( i < AnimQueue.Length )
	{
		if (AnimQueue[ i ].nChannel == nChannel)
		{
			if (!bDeleteAll)
			{
				if (bLoopingOnly)
				{
					if (AnimQueue[ i ].bLoop == 1)
					{
						if (AnimQueue[ i ].bPlaying == 1)
						{
							AnimQueue[ i ].bLoop = 0;
						}
						else
						{
							if ( AnimQueue[ i ].bEndAnimCalled != 1 )
							{
								AnimQueue[ i ].bEndAnimCalled = 1;

								if (AnimQueue[ i ].PawnAnimExtraClass != None)
									AnimQueue[ i ].PawnAnimExtraClass.Static.EndAnim( self, true, false );
							}
							AnimQueue.Remove( i, 1 );							
						}
					}
					else
					{
						i++;
						continue;
					}
				}
				if (AnimQueue[ i ].bPlaying == 1)
				{
					AnimQueue[ i ].bLoop = 0;
					i++;
				}
				else
				{
					if ( AnimQueue[ i ].bEndAnimCalled != 1 )
					{
						AnimQueue[ i ].bEndAnimCalled = 1;

						if (AnimQueue[ i ].PawnAnimExtraClass != None)
							AnimQueue[ i ].PawnAnimExtraClass.Static.EndAnim( self, true, false );
					}
					AnimQueue.Remove( i, 1 );					
				}
			}
			else
			{
				if (AnimQueue[ i ].PawnAnimExtraClass != None && AnimQueue[ i ].bEndAnimCalled != 1 )
				{
					AnimQueue[ i ].bEndAnimCalled = 1;

					if (AnimQueue[ i ].bPlaying == 1)
					{
						AnimQueue[ i ].PawnAnimExtraClass.Static.EndAnim( self, false, false );
					}
					else
					{
						AnimQueue[ i ].PawnAnimExtraClass.Static.EndAnim( self, true, false );
					}
				}
				
				
				// GBX:naj - This channel check fixes bug 11400, but it's just a hacky band-aid.
				// A better long-term solution would have been to require that EndAnim() callbacks NOT be able to 
				// call queue functions themselves, directly or indirectly.
				if (  AnimQueue[ i ].nChannel == nChannel )	
				{
					AnimQueue.Remove( i, 1 );
				}
				else
				{
					log(self$".FlushAnimQueueChannel: ERROR! Flushing channel "$nChannel$" but accidentally removing animation "$AnimQueue[ i ].szAnimName$" on channel "$AnimQueue[ i ].nChannel );
				}											
			}
		}
		else
		{
			i++;
		}
	}
	if (nChannel > 0)
		AnimBlendToAlpha(nChannel, 0, 0.0);
}

// GBX:PAD: When we're loading a saved game, this animation queue list is also saved, however any animations that
// were "playing" are not actually still playing for this pawn.  So, reset all the play flags in the queue so
// that new animations know to start playing immediately.
simulated function RestartAnimQueue()
{
	local	int		i;

	i = 0;
	while( i < AnimQueue.Length )
	{
		if (AnimQueue[ i ].bPlaying == 1)
		{
			PlayAnimFromQueue( AnimQueue[ i ].nChannel, false, true );
		}
		i++;
	}
}

simulated function bool AttachScriptedAttachment( StaticMesh aMesh, name nmAttachBone )
{
	local ScriptedAttachmentInfo	anAttachment;
	local	int		i;

	// GBX:PAD: First go ahead and see if a blank attachment already exists.  I did it this way since the memory use
	// of these records is nominal, so why keep doing "new" on new records and rather just keep them around since, if
	// this guy used an attachment once, they probably will again.
	i = 0;
	while( i < ScriptedAttachments.Length )
	{
		if ( (ScriptedAttachments[ i ].m_Attachment != None) && (ScriptedAttachments[ i ].m_Attachment.StaticMesh == aMesh) && (ScriptedAttachments[ i ].m_nmAttachBone == nmAttachBone) )
		{
			log(self$".AttachScriptedAttachment( "$aMesh$", "$nmAttachBone$" ) - "$Tag$" - "$ScriptedAttachments[ i ].m_Attachment$" - Static Mesh already attached.");
			return false;
		}

		if ( ScriptedAttachments[ i ].m_Attachment == None )
		{
			break;
		}
		else
		{
			i++;
		}
	}

	if (i < ScriptedAttachments.Length)
	{
		ScriptedAttachments[ i ].m_Attachment = Spawn( class'ScriptedInventoryAttachment', self );
		if (ScriptedAttachments[ i ].m_Attachment != None)
		{
			ScriptedAttachments[ i ].m_Attachment.SetStaticMesh( aMesh );
			ScriptedAttachments[ i ].m_nmAttachBone = nmAttachBone;
			if (AttachToBone(ScriptedAttachments[ i ].m_Attachment,ScriptedAttachments[ i ].m_nmAttachBone))
				log(self$".AttachScriptedAttachment( "$aMesh$", "$nmAttachBone$" ) - "$Tag$" - "$ScriptedAttachments[ i ].m_Attachment$" - Success", 'AnimPawn');
			else
				log(self$".AttachScriptedAttachment( "$aMesh$", "$nmAttachBone$" ) - "$Tag$" - "$ScriptedAttachments[ i ].m_Attachment$" - Failed");
		}
		else
		{
			log(self$".AttachScriptedAttachment( "$aMesh$", "$nmAttachBone$" ) - "$Tag$" - Failed to Spawn for Replacement");
			return false;
		}
	}
	else
	{
		anAttachment = new( Level.Outer ) class'ScriptedAttachmentInfo';
		if (anAttachment != None)
		{
			anAttachment.m_Attachment = Spawn( class'ScriptedInventoryAttachment', self );
			if (anAttachment.m_Attachment != None)
			{
				anAttachment.m_Attachment.SetStaticMesh( aMesh );
				anAttachment.m_nmAttachBone = nmAttachBone;
				ScriptedAttachments.Length = ScriptedAttachments.Length + 1;
				ScriptedAttachments[ ScriptedAttachments.Length - 1 ] = anAttachment;
				AttachToBone(anAttachment.m_Attachment,anAttachment.m_nmAttachBone);
				log(self$".AttachScriptedAttachment( "$aMesh$", "$nmAttachBone$" ) - "$Tag$" - "$anAttachment, 'AnimPawn');
			}
			else
			{
				log(self$".AttachScriptedAttachment( "$aMesh$", "$nmAttachBone$" ) - "$Tag$" - Failed to Spawn for Addition");
				return false;
			}
		}
		else
		{
			log(self$".AttachScriptedAttachment( "$aMesh$", "$nmAttachBone$" ) - "$Tag$" - Failed to create new record");
			return false;
		}
	}

	return true;
}

simulated function bool DetachScriptedAttachment( StaticMesh aMesh, name nmAttachBone )
{
	local	int		i;

	i = 0;
	while( i < ScriptedAttachments.Length )
	{
		if ( ((ScriptedAttachments[ i ].m_Attachment.StaticMesh == aMesh) || (aMesh == None)) && (ScriptedAttachments[ i ].m_nmAttachBone == nmAttachBone) )
		{
			DetachFromBone( ScriptedAttachments[ i ].m_Attachment );
			log(self$".DetachScriptedAttachment( "$ScriptedAttachments[ i ].m_Attachment.StaticMesh$", "$nmAttachBone$" ) - "$Tag, 'AnimPawn');
			ScriptedAttachments[ i ].m_Attachment.Destroy();
			ScriptedAttachments[ i ].m_Attachment = None;
			ScriptedAttachments[ i ].m_nmAttachBone = '';
			if (aMesh == None)
			{
				i++;
			}
			else
			{
				return true;
			}
		}
		else
		{
			i++;
		}
	}

	return false;
}

simulated function bool DropScriptedAttachment( StaticMesh aMesh, name nmAttachBone )
{
	local	int		i;

	i = 0;
	while( i < ScriptedAttachments.Length )
	{
		if ( ((ScriptedAttachments[ i ].m_Attachment.StaticMesh == aMesh) || (aMesh == None)) && (ScriptedAttachments[ i ].m_nmAttachBone == nmAttachBone) )
		{
			DetachFromBone( ScriptedAttachments[ i ].m_Attachment );
			ScriptedAttachments[ i ].m_Attachment.DropFrom( ScriptedAttachments[ i ].m_Attachment.Location );
			ScriptedAttachments[ i ].m_Attachment = None;
			ScriptedAttachments[ i ].m_nmAttachBone = '';
			log(self$".DropScriptedAttachment( "$ScriptedAttachments[ i ].m_Attachment.StaticMesh$", "$nmAttachBone$" ) - "$Tag, 'AnimPawn');
			if (aMesh == None)
			{
				i++;
			}
			else
			{
				return true;
			}
		}
		else
		{
			i++;
		}
	}

	return false;
}

simulated function bool DetachWeapon( name nmAttachBone )
{
	if ((Weapon != None) && (Weapon.ThirdPersonActor != None))
	{
		log(self$".DetachWeapon( "$nmAttachBone$" ) - "$Tag);
		DetachFromBone( Weapon.ThirdPersonActor );
		if (nmAttachBone != '')
			AttachToBone( Weapon.ThirdPersonActor, nmAttachBone );
		return true;
	}

	return false;
}

simulated function bool ReattachWeapon( name nmAttachBone )
{
	if ((Weapon != None) && (Weapon.ThirdPersonActor != None))
	{
		log(self$".ReattachWeapon( "$nmAttachBone$" ) - "$Tag);
		DetachFromBone( Weapon.ThirdPersonActor );
		if (nmAttachBone == '')
		{
			AttachToBone( Weapon.ThirdPersonActor, GetWeaponBoneFor( Weapon ) );
		}
		else
		{
			AttachToBone( Weapon.ThirdPersonActor, nmAttachBone );
		}
		return true;
	}
	return false;
}

simulated event Destroyed()
{
	local	int	i;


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

	for( i = 0; i < ScriptedAttachments.Length; i++ )
	{
		if (ScriptedAttachments[i] != None)
		{
			if (ScriptedAttachments[i].m_Attachment != None)
			{
				ScriptedAttachments[i].m_Attachment.Destroy();
			}
		}
	}
	
	if (MyFriendlyListener != None)
	{
		MyFriendlyListener.Destroy();
	}
	
	Super.Destroyed();
}

function AddExtendedAttachment( name nmSocket, name nmPart )
{
	local ExtendedAttachmentInfo	anEAInfo;
	local int		i, j, nAttachIdx;

	nAttachIdx = -1;
	for( i = 0; i < ExtendedAttachments.Length; i++ )
	{
		if ((ExtendedAttachments[i] == None) || (ExtendedAttachments[i].m_AttachedPart == None))
		{
			nAttachIdx = i;
			break;
		}
	}
	
	if (nAttachIdx == -1)
	{
		nAttachIdx = ExtendedAttachments.Length;
		ExtendedAttachments.Length = ExtendedAttachments.Length + 1;
	}
		
	if (ExtendedAttachments[nAttachIdx] == None)
	{
		anEAInfo = new( Level.Outer ) class'ExtendedAttachmentInfo';
		ExtendedAttachments[nAttachIdx] = anEAInfo;
	}
	ExtendedAttachments[nAttachIdx].m_nmSocketName = nmSocket;
	ExtendedAttachments[nAttachIdx].m_nmPartName = nmPart;

	ExtendedAttachments[nAttachIdx].m_AttachedPart = Spawn( class'AttachedPart', self );
	if (ExtendedSkins.Length > 0)
	{
		for (j = 0; j < ExtendedSkins.Length; j++)
		{
			if (ExtendedSkins[j] != None)
			{
				ExtendedAttachments[nAttachIdx].m_AttachedPart.Skins[j] = ExtendedSkins[j];
			}
		}
	}
	if (ExtendedAttachments[nAttachIdx].m_szGroupName != "")
		ExtendedAttachmentNamedGroup( ExtendedAttachments[nAttachIdx].m_AttachedPart, ExtendedAttachments[nAttachIdx].m_szGroupName );
	else
		ExtendedAttachment( ExtendedAttachments[nAttachIdx].m_AttachedPart, ExtendedAttachments[nAttachIdx].m_nmSocketName, ExtendedAttachments[nAttachIdx].m_nmPartName );
}

function RemoveExtendedAttachment( name nmSocket, name nmPart )
{
	local int		i;

	for( i = 0; i < ExtendedAttachments.Length; i++ )
	{
		if (ExtendedAttachments[i] != None)
		{
			if ((ExtendedAttachments[i].m_nmSocketName == nmSocket) && (ExtendedAttachments[i].m_nmPartName == nmPart))
			{
				ExtendedDetachment( ExtendedAttachments[i].m_AttachedPart );
				ExtendedAttachments[i].m_AttachedPart.Destroy();
				ExtendedAttachments[i].m_AttachedPart = None;
			}
		}
	}
}
/*
struct native export IdleQueueAnim
{
	var name		szAnimName;
	var byte		bTeleportRootType;
};

var array<IdleQueueAnim> IdleQueue;
*/
function ClearIdleQueue()
{
	AnimQueue.Remove( 0, AnimQueue.Length );
	IdleQueue.Remove( 0, IdleQueue.Length );
}

function AddAnimToIdleQueue( name szAnimName )
{
	local	IdleQueueAnim	anElement;

	anElement.szAnimName = szAnimName;
	anElement.bAnimHasBeenPlayed = 0;

	IdleQueue.Length = IdleQueue.Length + 1;
	IdleQueue[ IdleQueue.Length - 1 ] = anElement;
}

function PlayAnimFromIdleQueue( bool fRandom )
{
	m_fRandomIdleQueue = fRandom;
	m_nNextIdleQueueAnim = 0;

	if (m_fRandomIdleQueue)
	{
		m_nNextIdleQueueAnim = Rand( IdleQueue.Length );
	}
	AddAnimToQueue( IdleQueue[ m_nNextIdleQueueAnim ].szAnimName, 7777, false, true,,, 0.15f, class'PawnAnimIdleListCallback' );
	
	m_nNextIdleQueueAnim += 1;
	if (m_nNextIdleQueueAnim >= IdleQueue.Length)
	{
		m_nNextIdleQueueAnim = 0;
	}
	m_fRunNextQueueIdle = false;
}

simulated function CreateFriendlyListener()
{
	if (MyFriendlyListener == None)
	{	
		MyFriendlyListener = Spawn( class'FriendlyListener' );
		MyFriendlyListener.SetLocation(Location);
//		MyFriendlyListener.SetBase(self);
//		MyFriendlyListener.SetRelativeLocation(vect(0,0,0));
		AttachToBone(MyFriendlyListener, 'Bip01');
		MyFriendlyListener.NotifyPawn = self;
	}
	log(self$".CreateFriendlyFireListener() - "$Tag$" - "$MyFriendlyListener);
}

function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
{
	if (bHidden)
	{
		m_flLastDisplayPawnInfo = -1.0;
		return;
	}
		
	if (Other.IsA('gbxPlayerPawn'))
	{
		m_flLastDisplayPawnInfo = Level.TimeSeconds;
		bPawnInfoIconOnly = false;
	}
}

function SetCharacterType( int nCharType )
{
	m_nCharType = nCharType;
	m_nNewCharType = nCharType;
	m_flRank = GetCharacterRank();
	log(self$".SetCharacterType( "$nCharType$" ) - "$m_nCharType$" - "$m_flRank);
}

simulated function String GetCharacterFacialPackage()
{
	if (CharacterSetupClass != None)
		return CharacterSetupClass.Static.GetCharacterFacialPackage(m_nCharType);
}

simulated function Name GetCharacterHead()
{
//	if ((CharacterSetupClass != None) && ((Level.NetMode != NM_StandAlone) || (m_eCharacterType != USCharNone)))
	if (CharacterSetupClass != None)
		return CharacterSetupClass.Static.GetCharacterHead(m_nCharType);
	else
		return '';
}
simulated function string GetCharacterVoiceType( optional bool bIsDemoBuild )
{
	//log( "AnimPawn::GetCharacterVoiceType() - bIsDemoBuild=" $ bIsDemoBuild, 'RSC' );
	if (CharacterSetupClass != None)
		return CharacterSetupClass.Static.GetCharacterVoiceType(m_nCharType,bIsDemoBuild);
	else
		return "";
}
simulated function float GetCharacterScale()
{
	if (CharacterSetupClass != None)
	{
		return CharacterSetupClass.Static.GetCharacterScale(m_nCharType);
	}
	else
		return 1.0f;
}
simulated function float GetCharacterRank()
{
	if (CharacterSetupClass != None)
		return CharacterSetupClass.Static.GetCharacterRank(m_nCharType);
	else
		return 0.0f;
}
simulated function string GetCharacterName()
{
	if (CharacterSetupClass != None)
		return CharacterSetupClass.Static.GetCharacterName(m_nCharType);
}

simulated event string GetCharacterRankName()
{
	if (CharacterSetupClass != None)
		return CharacterSetupClass.Static.GetCharacterRankName(m_nCharType);
}

simulated function name GetCharacterFName()
{
	if ( CharacterSetupClass != None )
	{
		return CharacterSetupClass.Static.GetCharacterFName(m_nCharType);
	}
	else
	{
		return '';
	}
}

simulated function string GetCharacterPortrait()
{
	if (CharacterSetupClass != None)
		return CharacterSetupClass.Static.GetCharacterPortrait(m_nCharType);
}

simulated event bool TargetFriendly( Vector aHitLoc, Pawn SourcePawn, bool bFiring )
{
	if (!bHidden && bFriendlyFireListen && (Level.NetMode == NM_Standalone))
	{
		m_flLastDisplayPawnInfo = Level.TimeSeconds;
		bPawnInfoIconOnly = false;

		if (bFiring)
			m_flLastDisplayPawnNoShoot = Level.TimeSeconds;
		return true;
	}
	return false;
}

simulated event PostRespawnPlay()
{
	Super.PostRespawnPlay();
	
	m_flLastDisplayPawnInfo = -1.0;
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
						Vector momentum, class<DamageType> damageType, optional name HitBoxName)
{
	if (!bFriendlyFireListen)
		Super.TakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType, HitBoxName );
}

defaultproperties
{
	GroundSpeed=310.000000
	WaterSpeed=220.000000
	AirSpeed=440.000000
	WalkingPct=0.250000
	SprintPct=2.000000
	bCanCrouch=True
	JumpZ=340.000000
	RotationRate=(Pitch=3072)
	BaseEyeHeight=30.000000
	EyeHeight=30.000000
	bPhysicsAnimUpdate=True
	bActorShadows=True
	bNetNotify=True
	bReadyForNewIdleAnim=True

	bDoTorsoTwist=True
	bDoHeadTurn=True
	RotateFeetWhileStanding=False
	bPlayingFace=False
	bPlayingViseme=False
	bPlayingBlink=False
	EyesTurnRate=0.003
	HeadTurnRate=0.006
	TorsoTurnRate=0.015
	LookAtAlphaFadeRate=4.0

	IdleFaceAnim="emotion_NULL"
	BlinkAnim="emotion_blink"

	RootBone="Bip01 Spine"
	HeadBone="Bip01 Head"
	SpineBone1="Bip01 Spine1"
	SpineBone2="bip01 Spine2"
	LeftEye="l_eye"
	RightEye="r_eye"

	HeadMinPitch=-8000
	HeadMaxPitch=8000
	HeadMinYaw=-9000
	HeadMaxYaw=9000

	VisemeScaleTopLip=1.0
	VisemeScaleJaw=1.0

	EyeMaxDeltaInside=2000
	EyeMaxDeltaOutside=4000
	EyeMaxDeltaUp=1000
	EyeMaxDeltaDown=900
	LeftEyeYawOffset=-50
	LeftEyePitchOffset=0
	RightEyeYawOffset=0
	RightEyePitchOffset=0

	bPawnBlinks=false
	PawnBlinkDelayBase=4.0
	PawnBlinkDelayDelta=2.0
	PawnDoubleBlinkCount=0

	bUsesHoldRifleAnim=true

	LOG_DEBUG=false

	LookAtDeltaRotation=(Pitch=0,Yaw=0,Roll=0)
	bFlipPitchAndRoll=true

	ScriptedViewBoneName="c_eyebrow"
	ScriptedViewOffset=(X=0,Y=0,Z=32.0)
	m_flLastDisplayPawnInfo=-1.0
	m_flLastDisplayPawnNoShoot=-1.0f

	CollisionHeight=84.0
	CollisionRadius=28.0

	m_eCharacterType=CharacterSetup.EUSCharacterTypes.USCharNone
	bLookDirNotReset = false;
}
