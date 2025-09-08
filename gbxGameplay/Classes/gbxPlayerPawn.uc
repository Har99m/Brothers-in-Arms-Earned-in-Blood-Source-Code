class gbxPlayerPawn extends InfantryUSA;


///// DeathCamVariables //////
var(DeathCam) float			DeathColorStartTime;
var(DeathCam) float			DeathColorEndTime;
var(DeathCam) float			DeathBlurStartTime;
var(DeathCam) float			DeathBlurEndTime;
var(DeathCam) float			DeathSlowStartTime;
var(DeathCam) float			DeathSlowEndTime;
var(DeathCam) float			DeathFadeStartTime;

var(DeathCam) float			FinalDeathSlow;
var(DeathCam) byte			FinalDeathBlur;
var(DeathCam) Color			FinalDeathColor;
var(DeathCam) Color			DeathColorStart;
var(DeathCam) float			DeathFadeRate;

var(DeathCam) float			DeathCamZOffset;

var(DeathCam) bool			bDeathFadeStarted;
var(DeathCam) float			DeathTime;
var(DeathCam) float			DeathFadePct;
var(DeathCam) Color			DeathFadeStartColor;
var(DeathCam) Color			ColorBlack;

var(TraumaCam) color        TraumaColorSrc;
var(TraumaCam) color        TraumaColorDst;
var(TraumaCam) color        TraumaColorFlash;
var(TraumaCam) float        TraumaTimeScale;
var(TraumaCam) float        TraumaFadeRate;
var(TraumaCam) float		TraumaDurationMelee;
var(TraumaCam) byte         TraumaBlur;

var float			StopMeleeTraumaTime;

var name		m_szBlownDownAnimOverride;
var TNTTrigger	LastTNTTrigger;

var bool		bDoingHeavyTrauma;			// GBX:naj - to fix bug 11782.

//// Warning shot vars
var Cue WarningShotCue;
var float NextWarningShotEffectTime;
var float WarningShotEffectInterval;
var Color WarningShotEdgeEffectColor;
var eRenderStyle WarningShotRenderStyle;

var Color TakeDamageEdgeEffectColor;
var eRenderStyle TakeDamageRenderStyle;

var Range BloodEffectParticleCount;

// Buzz view vars
var float BuzzViewTime;
var float BuzzViewMaxTime;
var int BuzzViewAngle;
var int BuzzViewMaxAngle;
var bool bBuzzViewRotationCenterSaved;
var bool bBuzzViewDirBool;
var int BuzzViewRotationCenter;


///// TNT Variables /////
var Vector TNTCameraStart;
var Vector TNTCameraMiddle;
var Vector TNTCameraEnd;
var Vector TNTTeleportOffset;
var Vector TNTDesiredCameraLoc;
var Vector TNTLastCameraLoc;
var int TNTDesiredCameraPitch;
var int TNTLastCameraPitch;
var float TNTCameraSpeed;
var float TNTCameraRotSpeed, TNTCameraRotSpeedIn, TNTCameraRotSpeedOut;
var float TNTTimestamp;

var Tank	TankGrenadeTank;
var bool	bTankGrenadeCameraNeedsToPause;
var bool	bTankGrenadeCameraIsPaused;
var float	TankGrenadeCameraPausedTime;
var float	TankGrenadeMountStartStamp;
var float	TankGrenadeCameraZoomTime;				// how long the camera takes to move from CameraSweepStartOffset to CameraSweepEndOffset
var	vector	TankGrenadeCameraSweepStartOffset;		// relative to the tank's Location
var vector	TankGrenadeCameraSweepEndOffset;		// relative to the tank's Location
var float	TankGrenadeCameraStartPitch;
var float	TankGrenadeCameraEndPitch;
var vector	TankGrenadeRootBoneDelta;
var float	TankGrenadePawnCollisionHeight;
var float	TankGrenadePawnCollisionRadius;

var name	TankGrenadePlayerAnim;					// MUST be initialized by Tank
var string	TankGrenadeMeshAnimName;				// MUST be initialized by Tank
var vector	TankGrenadeMountAnimStartOffset;		// MUST be initialized by Tank
var vector	TankGrenadeCameraStartOffset;			// MUST be initialized by Tank
var vector	TankGrenadeCameraEndOffset;				// MUST be initialized by Tank
var vector	TankGrenadeHeadZoomInOffset;			// MUST be initialized by Tank
var int		TankGrenadeYawSet;						// MUST be initialized by Tank
var vector	TankGrenadeTeleportOffset;				// MUST be initialized by Tank

var bool PreviousGodMode;
var Weapon StowedWeapon;	// Stow away this weapon while playing animation sequence.

// PSV: 6/4/2004 Multiplayer HUD stuff
const HALF_PLAYER_HEIGHT = 92.5f;

replication
{
	unreliable if (ROLE==ROLE_Authority)
		ClientDoWarningShotEffect;
}

simulated function PostNetBeginPlay()
{
	local ExtendedAttachmentInfo	anEAInfo;
	local MeshAnimation	aMeshAnim;
	local string CharFacialPkg;
	local string portraitName;
	local int		j, nHealth;

	Super.PostNetBeginPlay();

	if (GetCharacterHead() != '')
	{
		anEAInfo = new( Level.Outer ) class'ExtendedAttachmentInfo'; // GBX:naj - modified 3/11/04
		anEAInfo.m_nmSocketName = 'Head';
		anEAInfo.m_nmPartName = GetCharacterHead();

		ExtendedAttachments[0] = anEAInfo;
		if (ExtendedAttachments[0].m_AttachedPart == None)
			ExtendedAttachments[0].m_AttachedPart = Spawn( class'AttachedPart' );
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
		if (ExtendedAttachments[0].m_szGroupName != "")
			ExtendedAttachmentNamedGroup( ExtendedAttachments[0].m_AttachedPart, ExtendedAttachments[0].m_szGroupName );
		else
			ExtendedAttachment( ExtendedAttachments[0].m_AttachedPart, ExtendedAttachments[0].m_nmSocketName, ExtendedAttachments[0].m_nmPartName );
	}
		
	CharacterName = GetCharacterName();
	portraitName = GetCharacterPortrait();
	if ( portraitName != "" )
	{
		Portrait = Texture( DynamicLoadObject( portraitName, class'Texture' ));
	}

	CharFacialPkg = GetCharacterFacialPackage();
	if (CharFacialPkg != "")
	{
		aMeshAnim = MeshAnimation( DynamicLoadObject(CharFacialPkg, class'MeshAnimation') );
		if (aMeshAnim != None)
		{
			LinkSkelAnim(aMeshAnim);
		}
	}

	SetVoiceType( GetCharacterVoiceType( Level.IsDemoBuild() ) );
	if (m_flLegScale == 1.0f)
	{
		m_flLegScale = GetCharacterScale();
		if (m_flLegScale != 1.0f)
		{
			ChangeCharacterHeight();
		}
	}

	if( WarningShotCue == None )
	{
		WarningShotCue = LoadSound( "IMPACTS.BULLET_PASSBY_SUPER" );
	}
	
	// This is very slow, and has no meaning for MP anyways. So only do this stuff in SP games. 2004-12-02 JWS
	if (Level.NetMode == NM_Standalone)
	{
		nHealth = -1;
		if (Level.MissionManager.GetCheckpointPlayerHealth( nHealth ))
		{
			if (nHealth > 0)
			{
				Health = nHealth;
			}
		}
	}

	// This is used to preload the battle dialogue so QA can get a proper list for the preload files.
	//log( "gbxPlayerPawn::ConfigurePawn() - Level.bPreloadBattleDialogue=" $ Level.bPreloadBattleDialogue, 'RSC' );
	if( Voicetype != None )
	{
		Voicetype.SortSpeeches();
		if( Level.bPreloadBattleDialogue )
	{
		//log( "CharacterSpawnerGermany::ConfigurePawn() - Preloading Battle Dialogue for Voicetype " $ VoiceType, 'RSC' );
			Voicetype.Preload();
		}
	}
}

simulated function ResetPlayerCharacter()
{
	local ExtendedAttachmentInfo	anEAInfo;
	local MeshAnimation	aMeshAnim;
	local string CharFacialPkg;
	local string portraitName;
	local int		j;

	if (Level.NetMode != NM_StandAlone)
	{
		return;
	}
	// GBX:PAD: Putting a 41 in here is a hack, but I was having trouble figuring out how to get the enumeration to work,
	// so this takes care of the problem.
//	SetCharacterType( EUSCharacterTypes.USCharHartsockSgt );
	CharacterSetupClass = class'CharacterSetupUSA';
	if (gbxPlayerStart(LastStartSpot) != None)
	{
		if (gbxPlayerStart(LastStartSpot).m_eCharacterType > 0)
		{
			SetCharacterType( gbxPlayerStart(LastStartSpot).m_eCharacterType );
		}
		else
		{
			SetCharacterType( 41 );
		}
		m_fFingerMissing = gbxPlayerStart(LastStartSpot).m_fFingerMissing || Level.bHartsockWounded;
	}
	else
	{
		SetCharacterType( 41 );
	}
	m_flRank = GetCharacterRank();

	Super.PostNetBeginPlay();

	if (GetCharacterHead() != '')
	{
		anEAInfo = new( Level.Outer ) class'ExtendedAttachmentInfo'; // GBX:naj - modified 3/11/04
		anEAInfo.m_nmSocketName = 'Head';
		anEAInfo.m_nmPartName = GetCharacterHead();

		ExtendedAttachments[0] = anEAInfo;
		if (ExtendedAttachments[0].m_AttachedPart == None)
			ExtendedAttachments[0].m_AttachedPart = Spawn( class'AttachedPart' );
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
		if (ExtendedAttachments[0].m_szGroupName != "")
			ExtendedAttachmentNamedGroup( ExtendedAttachments[0].m_AttachedPart, ExtendedAttachments[0].m_szGroupName );
		else
			ExtendedAttachment( ExtendedAttachments[0].m_AttachedPart, ExtendedAttachments[0].m_nmSocketName, ExtendedAttachments[0].m_nmPartName );
	}
		
	CharacterName = GetCharacterName();
	portraitName = GetCharacterPortrait();
	if ( portraitName != "" )
	{
		Portrait = Texture( DynamicLoadObject( portraitName, class'Texture' ));
	}

	CharFacialPkg = GetCharacterFacialPackage();
	if (CharFacialPkg != "")
	{
		aMeshAnim = MeshAnimation( DynamicLoadObject(CharFacialPkg, class'MeshAnimation') );
		if (aMeshAnim != None)
		{
			LinkSkelAnim(aMeshAnim);
		}
	}

	SetVoiceType( GetCharacterVoiceType( Level.IsDemoBuild() ) );
	if (m_flLegScale == 1.0f)
	{
		m_flLegScale = GetCharacterScale();
		if (m_flLegScale != 1.0f)
		{
			ChangeCharacterHeight();
		}
	}

	MenuName=GetCharacterRankName();
	Level.MissionManager.PlayerRankName = MenuName;
}

// Used to remove buff given to reinforced player in multiplayer
function Timer()
{
	Log( self$ " gbxPlayerPawn::Timer() Removing health bonus because bonus duration has expired!", 'PSV' );

	if ( Health > 100 )
		Health = 100;
}

simulated function vector EyePosition()
{
	bOwnerNoSee = true;
	return EyeHeight * vect(0,0,1) + WalkBob;
}

function Fire( optional float F )
{
	local gbxHUD	aMyHud;

	if ((WargamePlayerController(Controller) != None) && (gbxHUD( PlayerController(Controller).MyHUD ) != None))
	{
		aMyHud = gbxHUD( PlayerController(Controller).MyHUD );
		if (aMyHud.m_eHudMode != HudModeNormal)
		{
			aMyHud.UseKey();
			return;
		}
	}

    if( Weapon!=None )
	{
        Weapon.Fire(F);
	}
}

function FireSecondary( optional float F )
{
    if( SecondaryWeapon!=None )
    {
		if (gbxWeapon( SecondaryWeapon ) != None)
			gbxWeapon( SecondaryWeapon ).Fire(F);
		else if (gbxUsableItem( SecondaryWeapon ) != None)
			SecondaryWeapon.Use(F);
	}
}

// Just changed to pendingSecondaryWeapon
function ChangedSecondaryWeapon()
{
	if (PendingSecondaryWeapon == None)
		return;

    ServerChangedSecondaryWeapon(SecondaryWeapon, PendingSecondaryWeapon);
    if (Role < ROLE_Authority)
	{
		SecondaryWeapon = PendingSecondaryWeapon;
		PendingSecondaryWeapon = None;
	}
	SecondaryWeapon.Instigator = self;

	if ( SecondaryWeapon != None )
	{
		//log("ServerChangedWeapon: Attaching Weapon to actor bone.");
		SecondaryWeapon.AttachToPawn(self);
	}
}

function Tick( float DeltaTime )
{
	Super.Tick(DeltaTime);

	if ((Level == None) || (Level.Game == None))
		return;

	if (bPlayHeavyTraumaSound && (flHeavyTraumaSoundTime < Level.TimeSeconds))
	{
		PlayHeavyTraumaSound();
		bPlayHeavyTraumaSound = false;
	}

	if ( StopMeleeTraumaTime > 0.000001f && Level.TimeSeconds > StopMeleeTraumaTime )
	{
		StopMeleeTrauma();
	}
}

// Disabled in favor of the new enhanced showbros tech 2005-01-16 JWS
/*
// Allow each class to draw something to the hud if needed
simulated function DrawGBXHud(canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass)
{
	local PlayerController P;
	local int i, j;
	local gbxPlayerPawn remotePawn, localPawn;
	local Vector pawnPos, screenPos, lookVector, myVector, remotePawnVector, tempScreenPos;
	local String pawnName;
	local float trashWidth, trashHeight, lookTargetDot;
	local Unit subUnit;
	local gbxPawn aiPawn;
	//local EUnitType myUnitType, remoteUnitType;

	Super.DrawGBXHud( Canvas, Hud, Fonts, nPass );

	//----------------------------------------------
	// PSV: 6/4/2004 Draw multiplayer specific stuff
	//----------------------------------------------
	P = Canvas.Viewport.Actor;
	if ( (P.GameReplicationInfo != None) && (P.GameReplicationInfo.GameType == GT_SKIRMISH) )
	{
		return;
	}
	if ( Level.NetMode == NM_LISTENSERVER || Level.NetMode == NM_CLIENT )
	{
		//----------------------------------------
		// PSV: 6/4/2004 Draw friendly player name
		//----------------------------------------
		
		// TODO: Talk to Zoner about which is more efficient, draw text and icons in single
		//		 pass because of the time it takes to find all necessary actors OR
		//       split the icon/text drawing into its own pass doing the foreach for both.

		if ( nPass == 0 )
		{
			localPawn = gbxPlayerPawn(P.Pawn);
			lookVector = Vector( localPawn.Rotation );
			myVector = localPawn.Location + localPawn.EyePosition();

			Canvas.Style = ERenderStyle.STY_Normal;
			Canvas.SetDrawColor(255,255,128);
			Canvas.Font = Hud.WargameFont;

			trashWidth = 0.0;
			trashHeight = 0.0;

			// iterate over gbxplayerpawn
			// use their playerreplicationinfo
			// then traverse their MyUnit's list and draw icons over their members' heads.
			foreach DynamicActors( class'gbxPlayerPawn', remotePawn )
			{
				//log(self$ "WargameHUD::MultiplayerDrawHUD() localPawn " $localPawn$ " remotePawn " $remotePawn, 'PSV');

				if ( localPawn != None && remotePawn != None && localPawn.PawnTeam == remotePawn.PawnTeam )
				{
					// Only draw the player's name for the remote player
					if ( !remotePawn.IsDead() && localPawn != remotePawn )
					{
						//-----------------
						// Draw player name
						//-----------------
						pawnName = remotePawn.GetHumanReadableName();

						pawnPos = remotePawn.Location;
						
						tempScreenPos = Canvas.ScreenProject( pawnPos );

						pawnPos.z += (HALF_PLAYER_HEIGHT + 10.0f);

						remotePawnVector = Normal( (remotePawn.Location + remotePawn.EyePosition()) - MyVector );
						lookTargetDot = lookVector dot remotePawnVector;

						// Looks like we found somebody we want to draw, let's make sure it's actually on our screen.
						if ( lookTargetDot > 0.0 )
						{
							// Now draw the player's name
							screenPos = Canvas.ScreenProject( pawnPos );
							//Log(self$ " WargameHUD::MultiplayerDrawHUD() Drawing name at ("$screenPos.X$","$screenPos.Y$","$screenPos.Z$ ")", 'PSV');
							Canvas.DrawTextBounded( pawnName, 1, 1, screenPos.X, screenPos.Y, trashWidth, trashHeight, 0.9, 0.9, false );

							//---------------
							// Draw team icon
							//---------------
							if ( remotePawn.MyUnit != None )
							{
								// Update position to draw above player name
								screenPos.X = tempScreenPos.X - (((46.0f * 0.5f) / 2 ) * Hud.ScaleX); 
								screenPos.Y -= (46.0f * 0.5f) * Hud.ScaleY;
								
								//Log(self$ " WargameHUD::MultiplayerDrawHUD() Drawing squad icon " $remotePawn.MyUnit.UnitType$ " at ("$screenPos.X$","$screenPos.Y$","$screenPos.Z$ ") trashHeight= " $trashHeight, 'PSV');

								Canvas.SetDrawColor(228,220,197,128);
								DrawUnitTile( Canvas, Hud, screenPos.X, screenPos.Y, remotePawn.MyUnit );
							}
						}
						
						// Have to reset these because they are out parameters for DrawTextBounded function
						trashWidth = 0.0;
						trashHeight = 0.0;
					}

					// Now traverse player's subunits looking for AI pawns
					if( remotePawn.MyUnit != None )
					{
						//log(self$ "WargameHUD::MultiplayerDrawHUD() MyUnit " $remotePawn.MyUnit, 'PSV');
						for( i = 0; i < remotePawn.MyUnit.MAX_SUBUNITS; ++i )
						{
							subUnit = remotePawn.MyUnit.SubUnits[i];
							if( subUnit != None )
							{
								//log(self$ "WargameHUD::MultiplayerDrawHUD() subUnit " $subUnit$ " NumMembers " $subUnit.NumMembers, 'PSV');
								for( j = 0; j < subUnit.NumMembers; j++ )
								{
									if( subUnit.Members[j] != None && !subUnit.Members[j].IsDead() )
									{
										// Ok, we have an aiPawn that we "might" want to draw an icon over
										aiPawn = subUnit.Members[j];

										if ( !aiPawn.IsDead() && aiPawn != remotePawn )
										{
											//Log(self$ " WargameHUD::MultiplayerDrawHUD() Processing aiPawn " $aiPawn, 'PSV');
											
											// Is he visible?
											pawnPos = aiPawn.Location;
											pawnPos.z += (HALF_PLAYER_HEIGHT + 10.0f);

											remotePawnVector = Normal( (aiPawn.Location + aiPawn.EyePosition()) - MyVector );
											lookTargetDot = lookVector dot remotePawnVector;

											// Looks like we found somebody we want to draw, let's make sure it's actually on our screen.
											if ( lookTargetDot > 0.0 )
											{
												// Now draw the player's AI unit icons
												screenPos = Canvas.ScreenProject( pawnPos );
												screenPos.X -= (((46.0f * 0.5f) / 2 ) * Hud.ScaleX); 
												screenPos.Y -= (((46.0f * 0.5f) / 2 ) * Hud.ScaleY); 
												
												//Log(self$ " WargameHUD::MultiplayerDrawHUD() Drawing AI icon " $aiPawn.MyUnit.UnitType$ " at ("$screenPos.X$","$screenPos.Y$","$screenPos.Z$ ")", 'PSV');

												Canvas.SetDrawColor(228,220,197,128);
												DrawUnitTile( Canvas, Hud, screenPos.X, screenPos.Y, subUnit );
											}
										}
										else
										{
											//Log(self$ "WargameHUD::MultiplayerDrawHUD() aiPawn == remotePawn", 'PSV');
										}
									}
								}
							}
						}
					}
				}
			}
		}	// end nPass == 0
	}
}
*/

// Special calc-view for vehicles
simulated function bool SpecialCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation )
{
	local WargamePlayerController pc;
	local	Coords		aBoneCoord;
	local	Rotator		aBoneRotation;

	pc = WargamePlayerController(Controller);

	if (bInBodyDeathCam || bAttachCamToHead || bScriptedCamInHead)
	{
		aBoneCoord = GetBoneCoords( ScriptedViewBoneName );
		aBoneRotation = GetBoneRotation( ScriptedViewBoneName );
		CameraLocation = aBoneCoord.Origin + ( vect(0,0,1) * DeathCamZOffset );
//		CameraRotation = Rotator(-aBoneCoord.YAxis);
		if (pc != None)
			CameraRotation = aBoneRotation + pc.ScriptViewOffset;
		else
			CameraRotation = aBoneRotation;
		ViewActor = self;
		bOwnerNoSee = false;
		return true;
	}

	if (pc == None)
		return false;
		
	// skip if the player is not looking at us
	if(pc.ViewTarget != self)
		return false;

	if ( Turret != None && (bIsManningTurret || bHasStartedMountAnim) )
	{
		Turret.SpecialCalcView( Self, ViewActor, CameraLocation, CameraRotation );
		ViewActor=self;
		return true;
	}
	
	if (pc.bBehindView)
	{
		if (Super.SpecialCalcView( ViewActor, CameraLocation, CameraRotation ))
			return true;
	}

	if (m_ViewSource != None)
	{
		ViewActor = m_ViewSource;
		CameraRotation = rotator(m_ViewTarget.Location - ViewActor.Location);
		CameraLocation = ViewActor.Location;
		SetViewRotation( CameraRotation );
		return true;
	}

	return Super.SpecialCalcView( ViewActor, CameraLocation, CameraRotation );
//	ViewActor = self;
//	CameraRotation = rotator(pc.m_aLockedTarget.Location - Location);
//	CameraLocation = Location + EyePosition();
//	SetViewRotation( CameraRotation );

//	return true;
}

function int AdjustHitLocDamage( Pawn instigatedBy, int Damage, EHitArea aHitArea )
{
	local	int	nAdjustedDamage;

	nAdjustedDamage = Damage;

	if (PlayerController(Controller) == None)
	{
		switch (aHitArea)
		{
			case HitHead:
				nAdjustedDamage = Health;
				break;

			case HitChest:
			case HitBack:
				nAdjustedDamage = 50;
				break;

			case HitLegs:
			case HitArms:
				nAdjustedDamage = 20;
				break;

			case HitOther:
				nAdjustedDamage = 5;
				break;
		}
	}

	return nAdjustedDamage;
}

function bool IsAPlayerPawn()
{
	return true;
}

simulated event PlayDying(class<DamageType> DamageType, vector HitLoc)
{
	local Actor		aScript;
	local int		nCheckpointID;
	
	if( Level.NetMode == NM_Standalone )
	{
		InitDeathView();
		Level.m_flDoSaveGame = -1;	// GBX:PAD: Reset this so that any pending save game does not succeed since it's bad to save while the player is dying.

		// GBX:PAD When the player dies, try to kill all current triggered scripts that might be running.
		foreach AllActors(class'Actor', aScript)
		{
			if (aScript.IsA('TriggeredScript'))
			{
				aScript.GotoState( '' );
			}
		}
	}
	else if ( Level.NetMode == NM_LISTENSERVER || Level.NetMode == NM_CLIENT )
	{
		// Clear the particle effects from the screen
		if( WargamePlayerController(Controller) != None )
		{
			WargamePlayerController(Controller).ClearAllHudEffects();
		}
	}
	
	if ( (Level.NetMode != NM_StandAlone) && (Level.NetMode != NM_CLIENT) && (PlayerController(Controller).GameReplicationInfo.GameType == GT_SKIRMISH))
	{
		if (WargameSkirmish(Level.Game).GameType != SGT_TourOfDuty)
		{
			nCheckpointID = Level.MissionManager.SkirmishGetCheckpointID();
			BroadcastLocalizedMessage(class'gbxPlayerDeadMessage', nCheckpointID, PlayerController(Controller).PlayerReplicationInfo, None);
		}
		else
		{
			BroadcastLocalizedMessage(class'gbxPlayerDeadMessage', 255, PlayerController(Controller).PlayerReplicationInfo, None);
		}
	}

	Super.PlayDying(DamageType, HitLoc);
}

state Dying
{
	function Tick( float DeltaTime )
	{
		Super.Tick(DeltaTime);

		if( (Level != None) && (Level.Game != None) && Level.Game.IsA('WargameSinglePlayer') )
		{
			UpdateDeathView();
		}
	}
}

function float PlayKnockDownAnim()
{
	local	name	szAnimName;
	local	float	flAnimLength;
	
	if (m_szBlownDownAnimOverride != '')
	{
		szAnimName = m_szBlownDownAnimOverride;
	}
	else
	{
		szAnimName = PawnAnimInfoClass.Static.PlayerBlownDownAnim();
	}
	AddAnimToQueue( szAnimName, QUEUE_DEATH_PRIORITY, true, false, false, 1.0, 0.0, class'PlayerKnockDownCallback',,,,,,true);
	flAnimLength = AnimLength( szAnimName );
	
	return flAnimLength;
}

function InitDeathView()
{
	local PlayerController PC;
    local int playerindex;
    
	PC = Level.GetLocalPlayerController();
    playerindex = PC.Player.SplitIndex;
    
	Level.CameraEffectManager[playerindex].SetCameraEffect(CAM_MotionBlur);
	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.bDoClear = false;
	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.RenderColor = DeathColorStart; // Beginning color
	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.BlurAlpha = 255;	// No blur
	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.bFade = false;
	
	DeathTime = Level.UniversalTimeSeconds;
	bDeathFadeStarted = false;
	DeathFadePct = 0.0;
}

function UpdateDeathView()
{
	local float DeathColorPct;
	local float DeathBlurPct;
	local float NewDeathSlowPct;
	local PlayerController PC;
    local int playerindex;
    
	PC = Level.GetLocalPlayerController();
    playerindex = PC.Player.SplitIndex;
    
    // Fade to black at the appropriate time
    if( Level.UniversalTimeSeconds - DeathTime > DeathFadeStartTime )
    {
        if( !bDeathFadeStarted )
        {
            DeathFadeStartColor = Level.CameraEffectManager[playerindex].CamMotionBlurEffect.RenderColor;
            bDeathFadeStarted = true;
        }

        DeathFadePct = (Level.UniversalTimeSeconds - DeathTime - DeathFadeStartTime) * DeathFadeRate;

        if( DeathFadePct < 1.0f )
            Level.CameraEffectManager[playerindex].CamMotionBlurEffect.RenderColor = InterpolateColor( DeathFadePct, DeathFadeStartColor, ColorBlack );
    }
    else
    {
        // Lerp slow motion
        if( Level.UniversalTimeSeconds - DeathTime > DeathSlowStartTime )
        {
            NewDeathSlowPct = (Level.UniversalTimeSeconds - DeathTime - DeathSlowStartTime)/(DeathSlowEndTime - DeathSlowStartTime);

            if( NewDeathSlowPct < 1.0f )
                Level.Game.SetGameSpeed( Lerp( NewDeathSlowPct, 1.0f, FinalDeathSlow ) );
        }

        // Lerp color change
        if( Level.UniversalTimeSeconds - DeathTime > DeathColorStartTime )
        {
            DeathColorPct = (Level.UniversalTimeSeconds - DeathTime - DeathColorStartTime)/(DeathColorEndTime - DeathColorStartTime);

            if( DeathColorPct < 1.0f )
            {
                Level.CameraEffectManager[playerindex].CamMotionBlurEffect.RenderColor = InterpolateColor( DeathColorPct, DeathColorStart, FinalDeathColor );
                Level.CameraEffectManager[playerindex].CamMotionBlurEffect.RenderColor.A = Lerp( DeathColorPct, 0, 255 ); // saturation
            }
        }

        // Lerp motion blur
        if( Level.UniversalTimeSeconds - DeathTime > DeathBlurStartTime )
        {
            DeathBlurPct = (Level.UniversalTimeSeconds - DeathTime - DeathBlurStartTime)/(DeathBlurEndTime - DeathBlurStartTime);

            if( DeathBlurPct < 1.0f )
                Level.CameraEffectManager[playerindex].CamMotionBlurEffect.BlurAlpha = Lerp( DeathBlurPct, 255, FinalDeathBlur );
        }
    }
}

function DisableDeathView()
{
	local PlayerController PC;
    local int playerindex;
    
	// This is now handled in gbxPlayerController::ClientPawnDied() 2004-11-09 JWS
	if (Level.NetMode == NM_Standalone)
	{
		PC = Level.GetLocalPlayerController();
		playerindex = PC.Player.SplitIndex;

		Level.CameraEffectManager[playerindex].RestoreDefaultEffect();
	}
}

function bool IsDoingHeavyTrauma() 
{
	return bDoingHeavyTrauma;
}

function DoMeleeTrauma()
{
	BeginTraumaCam();
	StartTraumaSound();
	StopMeleeTraumaTime = Level.TimeSeconds + TraumaDurationMelee;
	SetScriptedAudioEffect( "Gameplay.EFFECT_Trauma", 1.0, 0.15, 0.5 );
}

function StopMeleeTrauma()
{
	local PlayerController PC;
    local int playerindex;
    
	PC = Level.GetLocalPlayerController();
    playerindex = PC.Player.SplitIndex;
    
	Level.CameraEffectManager[playerindex].RestoreDefaultEffect();
	Level.Game.SetGameSpeed( 1.0f );
	StopMeleeTraumaTime = 0.0f;

	bDoingHeavyTrauma = false;
}

function BeginTraumaCam()
{
	local PlayerController PC;
    local int playerindex;
    
	PC = Level.GetLocalPlayerController();
    playerindex = PC.Player.SplitIndex;
   
	/// Flash the camera with white
	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.bDoClear = true;
        //NAC: If we are using old movie cheat then we need to use the colors defined for it's camera effect here...
	if (Level.CameraEffectManager[playerindex].CurrentCameraMode == CAM_OldMovie)
	{
		Level.CameraEffectManager[playerindex].CamMotionBlurEffect.RenderColor = Level.CameraEffectManager[playerindex].CamOldMovie.GlobalColor;//TraumaColorSrc;
		Level.CameraEffectManager[playerindex].CamMotionBlurEffect.TargetSrcColor = Level.CameraEffectManager[playerindex].CamOldMovie.GlobalColor;//TraumaColorSrc;
	}
	else
	{
	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.RenderColor = TraumaColorSrc;
	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.TargetSrcColor = TraumaColorSrc;
	}

	Level.CameraEffectManager[playerindex].SetCameraEffect( CAM_MotionBlur );
	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.ClearColor = TraumaColorFlash;
	
	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.TargetDstColor = TraumaColorDst;
	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.TimeScale = TraumaTimeScale;
	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.FadeRate = TraumaFadeRate;
	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.Blur = TraumaBlur;

	Level.Game.SetGameSpeed( TraumaTimeScale );

	bDoingHeavyTrauma = true;
}

function EndTraumaCam()
{
	local PlayerController PC;
    local int playerindex;
    
	PC = Level.GetLocalPlayerController();
    playerindex = PC.Player.SplitIndex;
    //NAC: If we are using old movie cheat then we need to use the colors defined for it's camera effect here...
    if (Level.CameraEffectManager[playerindex].DefaultCameraMode != Cam_OldMovie )
	{
           	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.bFade = true;
         	Level.CameraEffectManager[playerindex].CamMotionBlurEffect.FadeStartTime = Level.UniversalTimeSeconds;
	}
    else
	{
		Level.CameraEffectManager[playerindex].RestoreDefaultEffect(); //NAC+
		Level.Game.SetGameSpeed( 1.0f );
	}

	bDoingHeavyTrauma = false;
}

function StartTraumaSound()
{
	SetScriptedAudioEffect( "Gameplay.EFFECT_Trauma", 11.0, 0.15, 0.75 );
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
						Vector momentum, class<DamageType> damageType, optional name HitBoxName)
{
	local int	OrigHealth;
	local bool	bShowDamage;
	local gbxPlayerController gbxPC;
	local float DamagePct;
	local Vector KickAdjust;

	OrigHealth = Health;
	Super.TakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType );

	if ( MyUnit != None )
	{
		MyUnit.SpawnPerceptionPlayerHit( Self );
	}

	gbxPC = gbxPlayerController(Controller);

	// Kick the player's view.
	if (damageType.Name != 'DamageRunOver')
	{
		if ( ClassIsChildOf(damageType, class 'gbxDamageType') )
		{
			DamagePct = (OrigHealth - Health) / Damage;
			m_eLastHitLoc = CalcHitAdjust(DamagePct, damageType, HitLocation, KickAdjust);
			
			if ( Level.Game.GameReplicationInfo.GameType != GT_MULTIPLAYER )
			{
				ClientKickView( KickAdjust, 2.0 );
			}
			else
			{
				ClientKickView( KickAdjust, 5.0 );
			}

			if (gbxPC != None)
			{
				// if the OrderIcon sticky time hasn't been updated for at least 1.0 seconds, then update it to make it sticky
				// (we don't want to continuously make the order icon sticky when being shot because if you get shot 3 or 4 times in
				// a row by several different guys, this will prevent you from being able to move the order icon when you want to)
				if ((gbxPC.fStickyOrderIconTime + 1.0) < Level.UniversalTimeSeconds)
				{
					gbxPC.fStickyOrderIconTime = Level.UniversalTimeSeconds;
					gbxPC.fUpdateOrderIconTime = Level.UniversalTimeSeconds + 0.7;  // keep order icon "sticky" for another 0.7 seconds
				}
			}

			Damage = AdjustHitLocDamage( instigatedBy, Damage, m_eLastHitLoc ); // SJP
		}
	}

	if (Health<OrigHealth)
	{
		bShowDamage = true;
	}
	
	if (bShowDamage)
	{
		if (gbxPC != None)
		{
			gbxPC.FlashScale=vect(1.5,0,0);
			gbxPC.FlashFog=vect(255,0,0);

			ClientTookDamage( momentum, instigatedBy );

			if (IsLocallyControlled())
			{
				DoDamageShotEffect( instigatedBy );
			}
		}
	}
}

simulated function ClientTookDamage( Vector hitdir, Pawn instigatedBy )
{
	Super.ClientTookDamage(hitdir, instigatedBy);

	if (Level.NetMode == NM_Client)
	{
		DoDamageShotEffect( instigatedBy );
	}
}

function float GetIdealGroundSpeed()
{
	return Default.GroundSpeed;
}

function float GetIdealBaseMovementRate()
{
	return Default.BaseMovementRate;
}

function bool RestockWeapons( WeaponLoadoutInfo WeaponInfo, int MaxWeaponPickupsCreated )
{
	local Inventory	aWeapon;
	local Weapon myWeapon;
	local Actor curWeapon, oldestWeapon;
	local Vector TossVel;
	local int nCount, nGlobalCount;
	
	// Make sure we're not in the middle of switching weapons/reloading/etc.
	if( Weapon != None && Weapon.ClientState != WS_ReadyToFire )
	{
		Log( self$" cannot restock "$Weapon$": ClientState is "$myWeapon.ClientState$" (Not WS_ReadyToFire)", 'SJP' );
		return false;
	}

	log(self$".RestockWeapons()");

	if (WeaponInfo == None)
	{
		aWeapon = Inventory;
		while( aWeapon != None )
		{
			if (aWeapon.IsA('gbxWeapon'))
			{
				gbxWeapon(aWeapon).RestockWeapon();
			}
			aWeapon = aWeapon.Inventory;
		}
		return true;
	}
	
	nCount = 0;
	aWeapon = Inventory;
	while( aWeapon != None )
	{
		if (aWeapon.IsA('gbxWeapon'))
		{
			if (WeaponInfo != None)
			{
				if (aWeapon.Class == WeaponInfo.m_WeaponClass)
				{
					gbxWeapon(aWeapon).RestockWeapon();
					ReceiveLocalizedMessage(class'gbxWeaponRestockMessage', -1);
					WargamePlayerController(Controller).LookingAtTarget = None;
					return true;
				}
			}
			nCount++;
		}

		aWeapon = aWeapon.Inventory;
	}

	// We need to kill the oldest pickup that exists in the world, in case the user is trying to spawn infinite pickup items
	if( MaxWeaponPickupsCreated > 0 )
	{
		foreach DynamicActors( WeaponInfo.m_WeaponClass.default.PickupClass, curWeapon )
		{
			nGlobalCount++;

			if( nGlobalCount == 1 )
			{
				oldestWeapon = curWeapon;
			}

			if( nGlobalCount == MaxWeaponPickupsCreated )
			{
				if( oldestWeapon != None )
				{
					oldestWeapon.Destroy();	
				}

				break;
			}
		}
	}

	if ((nCount > 1) && CanThrowWeapon())
	{
		TossVel = Vector(Controller.GetViewRotation());
		TossVel = TossVel * ((Velocity Dot TossVel) + 500) + Vect(0,0,200);
		TossWeapon(TossVel);
	}
	CreateInventoryClass( WeaponInfo.m_WeaponClass );
	
	if (nCount == 1)
	{
		WargamePlayerController(Controller).ToggleWeapon();
	}
	
	ReceiveLocalizedMessage(class'gbxWeaponPickupMessage', -1);
	WargamePlayerController(Controller).LookingAtTarget = None;

	return true;
}

function bool RestockUsables( UsableLoadoutInfo UsableInfo )
{
	local int		i;
	local Inventory	aUsable;
	
	log(self$".RestockUsables()");
	if (UsableInfo == None)
	{
		return false;
	}
	
	for( i = 0; i < 4; i++ )
	{
		aUsable = SecondaryInventory[i];
		while( aUsable != None )
		{
			if (aUsable.IsA('gbxUsableItem'))
			{
				if (UsableInfo != None)
				{
					if (aUsable.Class == UsableInfo.m_UsableClass)
					{
						if (aUsable.IsA('gbxUsableItem'))
						{
							if (gbxUsableItem(aUsable).NumCopies < UsableInfo.m_nMaxCharQuantity)
							{
								gbxUsableItem(aUsable).NumCopies = UsableInfo.m_nMaxCharQuantity;
							}
							return true;
						}
						return false;
					}
				}
			}
			aUsable = aUsable.Inventory;
		}
	}

	aUsable = CreateInventoryClass( UsableInfo.m_UsableClass );
	if ((aUsable != None) && aUsable.IsA('gbxUsableItem'))
	{
		if (gbxUsableItem(aUsable).NumCopies < UsableInfo.m_nMaxCharQuantity)
		{
			gbxUsableItem(aUsable).NumCopies = UsableInfo.m_nMaxCharQuantity;
		}
	}
}

event IShotAtYou( gbxPawn Instigator, bool bIsWarningShot )
{
	if( bIsWarningShot && Level.TimeSeconds > NextWarningShotEffectTime )
	{
		NextWarningShotEffectTime = Level.TimeSeconds + WarningShotEffectInterval;		

		if( IsLocallyControlled() )
		{
			DoWarningShotEffect( Instigator );
		}
		else
		{
			ServerDoWarningShotEffect( Instigator );
			ClientDoWarningShotEffect( Instigator );
		}

		// Spawn a perception message to let the player's teammates know he was almost hit.
		if ( bIsWarningShot && MyUnit != None )
		{
			MyUnit.SpawnPerceptionPlayerWarningShot( Self );
		}
	}
}

function ServerDoWarningShotEffect( gbxPawn Instigator )
{
	// Fatigue
	Controller.JogFatigue( FatigueJog_PlayerWarningShot );	
}

function ClientDoWarningShotEffect( gbxPawn Instigator )
{
	DoWarningShotEffect( Instigator );
}

simulated function DoBuzzView()
{
	BuzzViewTime = BuzzViewMaxTime;
}

simulated function DoDamageShotEffect( Pawn Instigator )
{
	local float InstigatorAngle;
	local gbxHUD aMyHud;
	local WargamePlayerController MyPC;
	local Vector BloodEffectVector;
	local Vector FacingVector;

	MyPC = WargamePlayerController(Controller);

	MyPC.PlayPainSound();

	// Hud effects
	if ((MyPC != None) && (gbxHUD( MyPC.MyHUD ) != None))
	{
		FacingVector = Vector( GetViewRotation() );
		InstigatorAngle = GetFacingAngleToLocation( Instigator.Location );
		aMyHud = gbxHUD( MyPC.MyHUD );
		
		if( InstigatorAngle > (360.0 - MyPC.DesiredFOV / 2) || InstigatorAngle < (MyPC.DesiredFOV / 2) )
		{
			BloodEffectVector = FacingVector >> Rot(0,32768,0);

			aMyHud.DoEdgeEffect( Top, TakeDamageEdgeEffectColor, TakeDamageRenderStyle, true );
			OptionallyDoForceFeedback( "DamageM" );
		}
		else if( InstigatorAngle < 135.0 )
		{
			BloodEffectVector = FacingVector >> Rot(0,49162,0);

			aMyHud.DoEdgeEffect( Right, TakeDamageEdgeEffectColor, TakeDamageRenderStyle, true );
			OptionallyDoForceFeedback( "DamageR" );
		}
		else if( InstigatorAngle < 225.0 )
		{
			BloodEffectVector = FacingVector;

			aMyHud.DoEdgeEffect( Bottom, TakeDamageEdgeEffectColor, TakeDamageRenderStyle, true );
			OptionallyDoForceFeedback( "DamageM" );
		}
		else
		{
			BloodEffectVector = FacingVector >> Rot(0,16384,0);

			aMyHud.DoEdgeEffect( Left, TakeDamageEdgeEffectColor, TakeDamageRenderStyle, true );
			OptionallyDoForceFeedback( "DamageL" );
		}

		MyPC.CreateHudBloodEffect( BloodEffectVector, RandRange( BloodEffectParticleCount.Min, BloodEffectParticleCount.Max ) );
	}
}

simulated function OptionallyDoForceFeedback( string EffectName )
{
	local PlayerController P;

	if ( (Level.NetMode != NM_DedicatedServer) && IsLocallyControlled() )
	{
		P = PlayerController(Controller);
		if ( P != None && P.bEnableDamageForceFeedback )
		{
			P.ClientPlayForceFeedback( EffectName );
		}
	}
}

simulated function DoWarningShotEffect( gbxPawn Instigator )
{
	local gbxHUD aMyHud;
	local float InstigatorAngle;

	// Fatigue
	Controller.JogFatigue( FatigueJog_PlayerWarningShot );

	// Sound

	if( WarningShotCue != None )
	{
		PlaySoundCue( WarningShotCue, SLOT_None,,,,, );
	}

	// View buzz
	DoBuzzView();

	// Hud effects and rumble.
	if ((WargamePlayerController(Controller) != None) && (gbxHUD( PlayerController(Controller).MyHUD ) != None))
	{
		aMyHud = gbxHUD( WargamePlayerController(Controller).MyHUD );
		
		InstigatorAngle = GetFacingAngleToLocation( Instigator.Location );
		Log( "Warning shot received from angle "$InstigatorAngle, 'SJP' );

		if( InstigatorAngle > (360.0 - PlayerController(Controller).DesiredFOV / 2) || InstigatorAngle < (PlayerController(Controller).DesiredFOV / 2) )
		{
			aMyHud.DoEdgeEffect( Top, WarningShotEdgeEffectColor, WarningShotRenderStyle, false );
			OptionallyDoForceFeedback( "WarningShotM" );
		}
		else if( InstigatorAngle < 135.0 )
		{
			aMyHud.DoEdgeEffect( Right, WarningShotEdgeEffectColor, WarningShotRenderStyle, false );
			OptionallyDoForceFeedback( "WarningShotR" );
		}
		else if( InstigatorAngle < 225.0 )
		{
			aMyHud.DoEdgeEffect( Bottom, WarningShotEdgeEffectColor, WarningShotRenderStyle, false );
			OptionallyDoForceFeedback( "WarningShotM" );
		}
		else
		{
			aMyHud.DoEdgeEffect( Left, WarningShotEdgeEffectColor, WarningShotRenderStyle, false );
			OptionallyDoForceFeedback( "WarningShotL" );
		}
	}	
}

function TNTPlantAnimFinished() {}
function TNTMountAnimFinished() {}
function TNTDismountAnimFinished() {}

function bool CanPlaceTNT() 
{ 
	// Can't mount when in oracle cam mode.
	if( gbxPlayerController( Controller ).IsInOracleCamMode() )
		return false;	
	
	// Can't mount while reloading.
	if ( Weapon != None && Weapon.IsReloading() )
		return false;

	// Can't mount while manning a turret.
	if ( bIsManningTurret )
		return false;

	return true;
}

function PlaceTNT( Actor Target, TNTTrigger TheTNTTrigger )
{
	local Rotator NewFacingRot;	

	TNTTimestamp = 0.0;
	TNTLastCameraLoc = Location;

	LastTNTTrigger = TheTNTTrigger;

	if ( Controller != None )
	{
		PreviousGodMode = Controller.bGodMode;
		Controller.bGodMode = true;
		gbxPlayerController( Controller ).EnableHeavyTrauma( false );
		gbxPlayerController( Controller ).LimitPlayerInput( true );
	}

	// Force a rotate to face the actor target.
	if ( Target != None && Controller != None )
	{
		NewFacingRot = Rotator( Target.Location - Location );
		NewFacingRot.Pitch = 0;
		SetRotation( NewFacingRot );
		Controller.SetRotation( NewFacingRot );
	}

	GotoState( 'CrouchingToPlaceTNT' );
}

state TNTBaseState
{
	function bool CanPlaceTNT() { return false; }
	function PlaceTNT( Actor Target, TNTTrigger TheTNTTrigger ) {}

	simulated function bool SpecialCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation )
	{
		local Vector X,Y,Z, TravelDir, NewCameraLoc;
		local float TimeDelta, DeltaLoc, DeltaRot;
		
		GetAxes( Rotation, X,Y,Z );

		if ( TNTTimestamp > 0 )
		{	
			TimeDelta = Level.TimeSeconds - TNTTimeStamp;
			DeltaLoc = TimeDelta * TNTCameraSpeed;			
			DeltaRot = TimeDelta * TNTCameraRotSpeed;

			TravelDir = TNTDesiredCameraLoc - TNTLastCameraLoc;
			NewCameraLoc = TNTLastCameraLoc + DeltaLoc*TravelDir;

			if ( DeltaLoc > VSize( TravelDir ) )
				CameraLocation = TNTDesiredCameraLoc;
			else
				CameraLocation = NewCameraLoc;
						
			if ( DeltaRot > abs( TNTDesiredCameraPitch - TNTLastCameraPitch ) )
				CameraRotation.Pitch = TNTDesiredCameraPitch;
			else
				CameraRotation.Pitch = TNTLastCameraPitch + DeltaRot * ( TNTDesiredCameraPitch - TNTLastCameraPitch );
		}
		else
		{
			CameraLocation = Location + TNTCameraStart.X*X + TNTCameraStart.Y*Y + TNTCameraStart.Z*Z;
			CameraRotation.Pitch = Rotation.Pitch;
		}

		TNTLastCameraLoc = CameraLocation;
		TNTLastCameraPitch = CameraRotation.Pitch;
		TNTTimeStamp = Level.TimeSeconds;
		return true;
	}
}

state CrouchingToPlaceTNT extends TNTBaseState
{
	function BeginState()
	{
		local Vector X,Y,Z;

		GetAxes( Rotation, X,Y,Z );

		// Make sure current weapon is not zoomed-in.
		if ( Weapon != None && Weapon.IsA( 'gbxWeapon' ) )
		{
			gbxWeapon( Weapon ).ForceUnzoom();
		}					

		StowedWeapon = Weapon;
		if (Weapon != None)
		{
			if (Weapon.ThirdPersonActor != None)
				Weapon.ThirdPersonActor.bHidden = true;  // hide the weapon quickly
		}
		Weapon.PutDown();

		bHasStartedMountAnim = true;
		StartGoingToCrouch( true );

		Velocity=Vect(0,0,0);
		FlushAnimQueueChannel( 0,, true );
		StopAnimating(true);

		gbxPlayerController( Controller ).bBehindView = true;
		bSpecialCalcView = true;

		bInterpolating = true;
		TNTDesiredCameraLoc = Location + TNTCameraMiddle.X*X + TNTCameraMiddle.Y*Y + TNTCameraMiddle.Z*Z;
		TNTDesiredCameraPitch = -8192;
		TNTCameraRotSpeed = TNTCameraRotSpeedIn;
	}

	function TNTMountAnimFinished()
	{	
		local Rotator FlattenedRot;
		local Vector X,Y,Z;

		FlattenedRot = Rotation;
		FlattenedRot.Pitch = 0;
		GetAxes( FlattenedRot, X,Y,Z );
		GotoState( 'PlantingTNT' );
	}

Begin:
	FlushAnimQueueChannel( 0 );		
	AddAnimToQueue( PawnAnimInfoClass.Static.PawnTNTMountAnim(), QUEUE_TURRET_MOUNT_PRIORITY, true, false, false, 1.0, 0.05, class'TNTMountCallback' );
}

state PlantingTNT extends TNTBaseState
{
	function BeginState()
	{
		local Vector FloorLocation, HitNorm;
		local Rotator NewRotation;
		local Actor HitActor;

		Super.BeginState();

		FloorLocation = Location + 10.0 * Vector( Rotation );
		
		// Now, trace straight down to the floor.
		HitActor = Trace( FloorLocation, HitNorm, FloorLocation + Vect(0,0,-500.0), FloorLocation,, Vect(20,20,20) );

		NewRotation = Rotation;
		NewRotation.Pitch = 0;

		FloorLocation.Z += 30;
		LastTNTTrigger.PlantTNT( FloorLocation, NewRotation, Self );		
	}

	function TNTPlantAnimFinished()
	{	
		GotoState( 'UnCrouchingTNT' );
	}

Begin:
	FlushAnimQueueChannel( 0 );		
	AddAnimToQueue( PawnAnimInfoClass.Static.PawnTNTPlantingAnim(), QUEUE_TURRET_MOUNT_PRIORITY, true, false, false, 1.0, 0.0, class'TNTPlantCallback' );
}

state UnCrouchingTNT extends TNTBaseState
{
	function BeginState()
	{
		local Vector X,Y,Z;

		GetAxes( Rotation, X,Y,Z );
		StartGoingToStand( true );
		TNTDesiredCameraLoc = Location + TNTCameraEnd.X*X + TNTCameraEnd.Y*Y + TNTCameraEnd.Z*Z;
		TNTDesiredCameraPitch = 0;
		TNTCameraRotSpeed = TNTCameraRotSpeedOut;
	}

	function EndState()
	{
		bDoTorsoTwist = true;
		bHasStartedMountAnim = false;		

		LastTNTTrigger.SetTNTVisible();

		StopLookAt(true, false, true);
		ResetLookAtImmediate(true, false, true);

		bInterpolating = false;

		PlayWaiting( true );

		if ( Controller.IsA( 'gbxPlayerController' ) )
		{
			gbxPlayerController( Controller ).bBehindView = false;			
		}
		
		bSpecialCalcView = false;
	}

	function TNTDismountAnimFinished()
	{
		if ( Controller != None )
		{
			Controller.bGodMode = PreviousGodMode;  // restore previous god mode setting when exiting trauma cam
			gbxPlayerController( Controller ).EnableHeavyTrauma( true );
			gbxPlayerController( Controller ).LimitPlayerInput( false );
		}		
		
		//SetWeapon( StowedWeapon );
		if (StowedWeapon != None)
		{
			if (StowedWeapon.ThirdPersonActor != None)
				StowedWeapon.ThirdPersonActor.bHidden = false;
		}
		GotoState( '' );
	}


Begin:
	FlushAnimQueueChannel( 0 );
	AddAnimToQueue( PawnAnimInfoClass.Static.PawnTNTDismountAnim(), QUEUE_TURRET_MOUNT_PRIORITY, true, false, false, 1.0, 0.05, class'TNTDismountCallback' );
}

function TankGrenadeAnimZoomIn()
{	
}

function bool CanGrenadeTank() 
{
	// Can't when in oracle cam mode.
	if( gbxPlayerController( Controller ).IsInOracleCamMode() )
		return false;	
	
	// Can't while reloading.
	if ( Weapon != None && Weapon.IsReloading() )
		return false;

	// Can't while manning a turret.
	if ( bIsManningTurret )
		return false;

	if (SecondaryWeapon == None)  // does the player not have any grenades?
		return false;

	if (gbxUsableItem(SecondaryWeapon).bCanHaveMultipleCopies)
	{
		if (gbxUsableItem(SecondaryWeapon).NumCopies <= 0)  // does the player not have any grenades?
			return false;
	}

	return true;
}

function GrenadeTank( gbxPawn Target )
{
	local MeshAnimation	aMeshAnim;

	if (Target == None)
		return;

	TankGrenadeTank = Tank(Target);

	if (TankGrenadeTank == None)
		return;

	if ( Controller != None )
	{
		PreviousGodMode = Controller.bGodMode;
		Controller.bGodMode = true;
		bBlockZeroExtentTraces = false;
		gbxPlayerController( Controller ).EnableHeavyTrauma( false );
		gbxPlayerController( Controller ).LimitPlayerInput( true );
	}

	TankGrenadePlayerAnim = TankGrenadeTank.TankGrenadePlayerAnim;
	TankGrenadeMeshAnimName = TankGrenadeTank.TankGrenadeMeshAnimName;
	TankGrenadeMountAnimStartOffset = TankGrenadeTank.TankGrenadeMountAnimStartOffset;
	TankGrenadeCameraStartOffset = TankGrenadeTank.TankGrenadeCameraStartOffset;
	TankGrenadeCameraEndOffset = TankGrenadeTank.TankGrenadeCameraEndOffset;
	TankGrenadeHeadZoomInOffset = TankGrenadeTank.TankGrenadeHeadZoomInOffset;
	TankGrenadeYawSet = TankGrenadeTank.TankGrenadeYawSet;
	TankGrenadeTeleportOffset = TankGrenadeTank.TankGrenadeTeleportOffset;

	aMeshAnim = MeshAnimation( DynamicLoadObject( TankGrenadeMeshAnimName,class'MeshAnimation' ) );
	if ( aMeshAnim != None )
	{
		if (LinkSkelAnim( aMeshAnim ))
		{
			MeshAnim = aMeshAnim;
			CurMeshAnimName = TankGrenadeMeshAnimName;
		}
		bInitializeAnimation = false;
	}

	if (gbxPlayerController(Controller) != None)
		gbxPlayerController(Controller).bDisableCrosshair = true;  // temporarily turn crosshair off

	GotoState( 'GrenadeTankClimbingOn' );
}

state GrenadeTankClimbingOn
{
	function bool CanGrenadeTank() { return false; }
	function GrenadeTank( gbxPawn Target ) {}

	simulated function bool SpecialCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation )
	{
		local vector TankRotX, TankRotY, TankRotZ;
		local float T;
		local vector v1, v2;

		GetAxes( TankGrenadeTank.Rotation, TankRotX, TankRotY, TankRotZ );

		if (bTankGrenadeCameraIsPaused)
			T = FClamp( ( TankGrenadeCameraPausedTime - TankGrenadeMountStartStamp ) / TankGrenadeCameraZoomTime, 0.0, 1.0 );
		else
			T = FClamp( ( Level.TimeSeconds - TankGrenadeMountStartStamp ) / TankGrenadeCameraZoomTime, 0.0, 1.0 );

		v1 = TankGrenadeTank.Location + (TankGrenadeCameraSweepStartOffset.X * TankRotX + TankGrenadeCameraSweepStartOffset.Y * TankRotY + TankGrenadeCameraSweepStartOffset.Z * TankRotZ);
		v2 = TankGrenadeTank.Location + (TankGrenadeCameraSweepEndOffset.X * TankRotX + TankGrenadeCameraSweepEndOffset.Y * TankRotY + TankGrenadeCameraSweepEndOffset.Z * TankRotZ);
		CameraLocation = v1 + T*(v2 - v1);

		CameraRotation.Pitch = (TankGrenadeCameraStartPitch + T*(TankGrenadeCameraEndPitch - TankGrenadeCameraStartPitch)) & 65535;
		CameraRotation.Yaw = (TankGrenadeTank.Rotation.Yaw - 16384) & 65535;

		if (bTankGrenadeCameraNeedsToPause)
		{
			bTankGrenadeCameraIsPaused = true;
			bTankGrenadeCameraNeedsToPause = false;

			TankGrenadeCameraPausedTime = Level.TimeSeconds;
		}

		return true;
	}

	function InitializePlayer()
	{
		local vector RotX, RotY, RotZ;
		local vector MountPoint;
		local vector v1, v2;
		local vector TankLocation;

		// Make sure current weapon is not zoomed-in.
		if ( Weapon != None && Weapon.IsA( 'gbxWeapon' ) )
		{
			gbxWeapon( Weapon ).ForceUnzoom();
		}					

		StowedWeapon = Weapon;
		if (Weapon != None)
		{
			if (Weapon.ThirdPersonActor != None)
				Weapon.ThirdPersonActor.bHidden = true;  // hide the weapon quickly
		}
		Weapon.PutDown();

		bHasStartedMountAnim = true;

		Acceleration = vect(0,0,0);
		Velocity = vect(0,0,0);

		FlushAnimQueueChannel( 0,, true );
		StopAnimating(true);

		gbxPlayerController( Controller ).bBehindView = true;
		bSpecialCalcView = true;

		bInterpolating = true;

		GetAxes(TankGrenadeTank.Rotation, RotX, RotY, RotZ);

		SetPhysics(PHYS_None);
		SetCollision(false, false, false);  // jlb-hack for collision during pawn placement for mount animation

		// save the CollisionRadius and CollisionHeight (so we can restore it later)...
		TankGrenadePawnCollisionRadius = CollisionRadius;
		TankGrenadePawnCollisionHeight = CollisionHeight;
		SetCollisionSize(1.0, 1.0);  // tiny cylinder, just in case, so we don't collide with world

		TankLocation = TankGrenadeTank.GetBoneCoords('chassis').origin;
		MountPoint = TankLocation + (TankGrenadeMountAnimStartOffset.X * RotX + TankGrenadeMountAnimStartOffset.Y * RotY + TankGrenadeMountAnimStartOffset.Z * RotZ);

		SetLocation( MountPoint );

		SetRotation( TankGrenadeTank.Rotation );
		if (Controller != None)
			Controller.SetRotation( TankGrenadeTank.Rotation );

		// hard attach player pawn to tank so that animation plays properly if tank is moving...
		bHardAttach = true;
		SetBase(TankGrenadeTank);

		bTankGrenadeCameraIsPaused = false;
		bTankGrenadeCameraNeedsToPause = false;

		TankGrenadeMountStartStamp = Level.TimeSeconds;
		TankGrenadeCameraZoomTime = 3.0;

		TankGrenadeCameraSweepStartOffset = MountPoint +
							(TankGrenadeCameraStartOffset.X * RotX + TankGrenadeCameraStartOffset.Y * RotY + TankGrenadeCameraStartOffset.Z * RotZ) -
							TankGrenadeTank.Location;

		// convert the offset vector from world space to local space (relative to the tank's location)
		TankGrenadeCameraSweepStartOffset = TankGrenadeCameraSweepStartOffset << TankGrenadeTank.Rotation;

		v1 = TankGrenadeTank.Location;
		TankGrenadeCameraSweepEndOffset = v1 + (TankGrenadeCameraEndOffset.X * RotX + TankGrenadeCameraEndOffset.Y * RotY + TankGrenadeCameraEndOffset.Z * RotZ) - TankGrenadeTank.Location;
		TankGrenadeCameraSweepEndOffset = TankGrenadeCameraSweepEndOffset << TankGrenadeTank.Rotation;

		v1 = TankGrenadeTank.Location + (TankGrenadeCameraSweepStartOffset.X * RotX + TankGrenadeCameraSweepStartOffset.Y * RotY + TankGrenadeCameraSweepStartOffset.Z * RotZ);
		v2 = MountPoint + vect(0,0,79);  // offset by eye height
		TankGrenadeCameraStartPitch = rotator(v2 - v1).Pitch;
		TankGrenadeCameraEndPitch = -2000;
	}

	function TankGrenadeAnimZoomIn()
	{
		GotoState( 'GrenadeTankZoomingBack' );
	}

Begin:
	if (bIsCrouched)
		ForceUnCrouch();

	InitializePlayer();

	TankGrenadeTank.FlushAnimQueueChannel( 0,, true );
	TankGrenadeTank.StopAnimating(true);

	// THIS DOESN'T WORK WHEN THE PLAYER IS CROUCHING (because animation is wrong), JUST HARDCODE THIS FOR NOW...
//	TankGrenadeRootBoneDelta = GetBoneCoords(RootBone).origin - Location;
	TankGrenadeRootBoneDelta.X = 0;
	TankGrenadeRootBoneDelta.Y = 0;
	TankGrenadeRootBoneDelta.Z = 11;

	FlushAnimQueueChannel( 0 );
	AddAnimToQueue( TankGrenadePlayerAnim, QUEUE_TURRET_MOUNT_PRIORITY, true, false, false, 1.0, 0.05, class'TankGrenadeCallback' );
}


state GrenadeTankZoomingBack
{
	function bool CanGrenadeTank() { return false; }
	function GrenadeTank( gbxPawn Target ) {}

	simulated function bool SpecialCalcView(out actor ViewActor, out vector CameraLocation, out rotator CameraRotation )
	{
		local vector TankRotX, TankRotY, TankRotZ;
		local float T;
		local vector v1, v2;

		GetAxes( TankGrenadeTank.Rotation, TankRotX, TankRotY, TankRotZ );

		if (bTankGrenadeCameraIsPaused)
			T = FClamp( ( TankGrenadeCameraPausedTime - TankGrenadeMountStartStamp ) / TankGrenadeCameraZoomTime, 0.0, 1.0 );
		else
			T = FClamp( ( Level.TimeSeconds - TankGrenadeMountStartStamp ) / TankGrenadeCameraZoomTime, 0.0, 1.0 );

		v1 = TankGrenadeTank.Location + (TankGrenadeCameraSweepStartOffset.X * TankRotX + TankGrenadeCameraSweepStartOffset.Y * TankRotY + TankGrenadeCameraSweepStartOffset.Z * TankRotZ);
		v2 = TankGrenadeTank.Location + (TankGrenadeCameraSweepEndOffset.X * TankRotX + TankGrenadeCameraSweepEndOffset.Y * TankRotY + TankGrenadeCameraSweepEndOffset.Z * TankRotZ);
		CameraLocation = v1 + T*(v2 - v1);

		CameraRotation.Pitch = (TankGrenadeCameraStartPitch + T*(TankGrenadeCameraEndPitch - TankGrenadeCameraStartPitch)) & 65535;
		CameraRotation.Yaw = (TankGrenadeTank.Rotation.Yaw - 16384) & 65535;

		if (bTankGrenadeCameraNeedsToPause)
		{
			bTankGrenadeCameraIsPaused = true;
			bTankGrenadeCameraNeedsToPause = false;

			TankGrenadeCameraPausedTime = Level.TimeSeconds;
		}

		if ((Level.TimeSeconds - TankGrenadeMountStartStamp) > (TankGrenadeCameraZoomTime * 0.85))
		{
			GotoState( '' );
			return true;
		}

		return true;
	}

	function BeginState()
	{
		local vector MountPoint;
		local vector RotX, RotY, RotZ;
		local vector v1;
		local vector TankLocation;

		bDontFrustumCull = true;

		GetAxes(TankGrenadeTank.Rotation, RotX, RotY, RotZ);

		TankGrenadeMountStartStamp = Level.TimeSeconds;
		TankGrenadeCameraZoomTime = 1.0;

		TankLocation = TankGrenadeTank.GetBoneCoords('chassis').origin;
		MountPoint = TankLocation + (TankGrenadeHeadZoomInOffset.X * RotX + TankGrenadeHeadZoomInOffset.Y * RotY + TankGrenadeHeadZoomInOffset.Z * RotZ);

		TankGrenadeCameraSweepEndOffset = MountPoint -	TankGrenadeTank.Location;
		// convert the offset vector from world space to local space (relative to the tank's location)
		TankGrenadeCameraSweepEndOffset = TankGrenadeCameraSweepEndOffset << TankGrenadeTank.Rotation;

		v1 = TankGrenadeTank.Location;
		TankGrenadeCameraSweepStartOffset = v1 + (TankGrenadeCameraEndOffset.X * RotX + TankGrenadeCameraEndOffset.Y * RotY + TankGrenadeCameraEndOffset.Z * RotZ) - TankGrenadeTank.Location;
		TankGrenadeCameraSweepStartOffset = TankGrenadeCameraSweepStartOffset << TankGrenadeTank.Rotation;

		TankGrenadeCameraEndPitch = 0;
		TankGrenadeCameraStartPitch = -2000;
	}

	function EndState()
	{
		local int count;
		local vector NewLoc, OffsetVec;
		local rotator NewRot;
		local bool result;
		local Vector RotX, RotY, RotZ;

		bDontFrustumCull = false;

		bHardAttach = false;
		SetBase(None);

		GetAxes(TankGrenadeTank.Rotation, RotX, RotY, RotZ);

		// restore the CollisionRadius and CollisionHeight...
		SetCollisionSize(TankGrenadePawnCollisionRadius, TankGrenadePawnCollisionHeight);

		SetCollision(true, true, true);
		SetPhysics(PHYS_Walking);

		// if the tank is not Karma simulating, wake it up (this MUST be done otherwise the SetLocation test below
		// will use the Collision Cylinder of the tank and the player will collide when placing)...
		if (TankGrenadeTank.Physics != PHYS_Karma)
		{
			TankGrenadeTank.SetPhysics(PHYS_Karma);
			TankGrenadeTank.KWake();  // wake it up

			TankGrenadeTank.KarmaSleepTime = Level.TimeSeconds + 1.0f;
		}

		count = 0;
		NewLoc= TankGrenadeTank.Location + (TankGrenadeTeleportOffset.X * RotX + TankGrenadeTeleportOffset.Y * RotY + TankGrenadeTeleportOffset.Z * RotZ);
		OffsetVec = vect(0,0,1) - RotX;  // up and back
		result = SetLocation(NewLoc);
		while ((!result) && (count < 20))
		{
			// keep pushing the player up and out slightly until they don't collide!!!
			count++;
			NewLoc = NewLoc + OffsetVec;
			result = SetLocation(NewLoc);
		}

		NewRot = TankGrenadeTank.Rotation;
		NewRot.Pitch = 0;
		NewRot.Yaw = (NewRot.Yaw - TankGrenadeYawSet) & 65535;
		NewRot.Roll = 0;
		SetRotation(NewRot);
		Controller.SetRotation( NewRot );

		if ( Controller != None )
		{
			Controller.bGodMode = PreviousGodMode;  // restore previous god mode setting when exiting trauma cam
			bBlockZeroExtentTraces = true;
			gbxPlayerController( Controller ).EnableHeavyTrauma( true );
			gbxPlayerController( Controller ).LimitPlayerInput( false );
		}
		
		if (StowedWeapon != None)
		{
			if (StowedWeapon.ThirdPersonActor != None)
				StowedWeapon.ThirdPersonActor.bHidden = false;  // un-hide the weapon quickly
		}
		SetWeapon( StowedWeapon );

		if (gbxPlayerController(Controller) != None)
			gbxPlayerController(Controller).bDisableCrosshair = false;

		PlayWaiting( true );

		bDoTorsoTwist = true;
		bHasStartedMountAnim = false;		

		StopLookAt(true, false, true);
		ResetLookAtImmediate(true, false, true);

		bInterpolating = false;

		if ( Controller.IsA( 'gbxPlayerController' ) )
		{
			gbxPlayerController( Controller ).bBehindView = false;			
		}
		
		bSpecialCalcView = false;
	}

Begin:

}

function AddDefaultInventory()
{
	// This is very slow, and has no meaning for MP anyways. So only do this stuff in SP games. 2004-12-02 JWS
	if (Level.NetMode == NM_Standalone)
	{
		// GBX:PAD: This is a hack to clear out the grenade count before adding the inventory, since this code is called
		// multiple times in character setup.
		ClearInventory();

		if (!(Level.MissionManager.EquipCheckpointPlayerInventory( self )))
		{
			Super.AddDefaultInventory();
		}
		else
		{
			if (Weapon == None)
			{
				SetWeaponAnims( PawnAnimInfoClass, false );
			}
		}
	}
	else if (Level.Game.CanUseCheckpoints(-1))
	{
		log(self$".AddDefaultInventory()");
		// GBX:PAD: This is a hack to clear out the grenade count before adding the inventory, since this code is called
		// multiple times in character setup.
		ClearInventory();

		if (!(Level.MissionManager.SkirmishEquipCheckpointPlayerInventory( self )))
		{
			Super.AddDefaultInventory();
		}
		else
		{
			if (Weapon == None)
			{
				SetWeaponAnims( PawnAnimInfoClass, false );
			}
		}
	}
	else
	{
		Super.AddDefaultInventory();
	}
}

// Override Pawn implementation
function TossWeapon(Vector TossVel)
{
	local WargamePlayerController pc;  //NAC added
	pc = WargamePlayerController(Controller); //NAC added

	//NAC: if we tossed this weapon while zoomed in we need to make sure that all 'zoomed in' variables are reset
	if ( pc.isZoomed() )
	{
		gbxWeapon( Weapon ).ForceUnZoom();
	}

	Weapon.Velocity = TossVel;
	Weapon.RotationRate.Pitch = 0;
	Weapon.RotationRate.Yaw = 16000 + (Rand(32000) - 16000);
	Weapon.RotationRate.Roll = 0;
	Weapon.DropFrom( Weapon.GetChamberLocationWorld() );
}

defaultProperties
{
	CharacterSetupClass=Engine.CharacterSetupUSA
	ControllerClass=gbxGameplay.WargamePlayerController
	// GBX:PAD: Added this in to turn on viewing the player body by default.
	bAlwaysTick=false;
	bOwnerNoSee=false;
	
	Health=100

	MinSecsBeforeDisappear=5

	bCanWalkOffLedges = true
	DecelRate=+192.000000
	AccelRate=+02048.000000

	MinCrouchToggleInterval=0.5

	FatigueRate_Walking=0.25
	FatigueRate_Running=1.0			// SJP: Increasing per Marc Blondeau's suggestion
	//FatigueRate_Running=0.1

	DeathSlowStartTime=0.0
	DeathSlowEndTime=1.0
	DeathColorStartTime=1.0
	DeathColorEndTime=2.0
	DeathBlurStartTime=0.0
	DeathBlurEndTime=1.0
	DeathFadeStartTime=3.0
	DeathFadeRate=0.25
	FinalDeathSlow=0.3
	FinalDeathBlur=25
	FinalDeathColor=(R=96,G=0,B=0,A=255)
	DeathColorStart=(R=127,G=127,B=127,A=0)
	ColorBlack=(R=0,G=0,B=0,A=255)
	
	TraumaColorSrc=(R=127,G=127,B=127,A=127)
	TraumaColorDst=(R=0,G=0,B=0,A=127)
	TraumaColorFlash=(R=255,G=255,B=255,A=255)
	TraumaFadeRate=0.25
	TraumaTimeScale=0.5
	TraumaBlur=127
	TraumaDurationMelee=1.0

	DeathCamZOffset=16.0
	

	bCanPickupInventory=True

	eWeaponAimedState=WAS_Sighted

	myInspectorClass=class'gbxGameplay.gbxInspectorPlayer'

	MenuName="Sgt. Joe Hartsock"
	MenuNameBaker="Sgt. Matt Baker"
	MenuNameHans="Theodor Luether"
	MenuNameFrans="Lukas Wilhelm"

	WarningShotEffectInterval = 1.0;

	TNTCameraStart=(X=-30.0,Y=0.0,Z=110.0)
	TNTCameraMiddle=(X=-150.0,Y=0,Z=150.0)
	TNTCameraEnd=(X=-100.0,Y=20.0,Z=90.0)
	TNTTeleportOffset=(X=23.5,Y=-8.5,Z=0)
	TNTCameraSpeed=1.0
	TNTCameraRotSpeedIn=5.0
	TNTCameraRotSpeedOut=1.0

	WarningShotEdgeEffectColor = (R=100,G=100,B=100,A=255)
	WarningShotRenderStyle = STY_Additive
	TakeDamageEdgeEffectColor = (R=60,G=20,B=20,A=255)
	TakeDamageRenderStyle = STY_Alpha

	BuzzViewMaxTime = 0.25
	BuzzViewMaxAngle = 150

	BloodEffectParticleCount = (Min=75,Max=100)
	CharacterName="Hartsock"
}
