class gbxWeapon extends Weapon
	abstract
	native;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx
#exec OBJ LOAD FILE=..\texture\T_View_model_us.utx
#exec OBJ LOAD FILE=..\texture\T_View_model_de.utx
#exec TEXTURE IMPORT FILE=Textures\crosshair_a.tga GROUP="Icons" COMPRESS=DXT1 PRECACHE
#exec TEXTURE IMPORT FILE=Textures\crosshair_b.tga GROUP="Icons" COMPRESS=DXT1 PRECACHE
#exec TEXTURE IMPORT FILE=Textures\crosshair_c.tga GROUP="Icons" COMPRESS=DXT1 PRECACHE
#exec TEXTURE IMPORT FILE=Textures\crosshair_d.tga GROUP="Icons" COMPRESS=DXT1 PRECACHE
#exec TEXTURE IMPORT FILE=Textures\crosshair_e.tga GROUP="Icons" COMPRESS=DXT1 PRECACHE
#exec TEXTURE IMPORT FILE=Textures\crosshair_f.tga GROUP="Icons" COMPRESS=DXT1 PRECACHE

//cpptext
//{
//	virtual void SetFatigue( FLOAT flFatigue );
//	void SetNoDamageThisBullet() { FireMode[0]->SetNoDamageThisBullet(); }
//}

var bool				bIsReloadingThirdPerson;		// GBX:naj - Used when the weapon's reload anim (1st person) does not match the pawn's (3rd person) in length.
var sound				HolsterSound;
var Cue					MeleeStrikeCue, MeleeSwooshCue;
var string				MeleeStrikeCueName, MeleeSwooshCueName;
var float				Desirability;
var float				AdjustStep;					// Used for aligning effects
var int					AdjustPerson;				// Used for aligning effects
var int					m_nBulletIconTextureX;
var int					m_nBulletIconTextureY;
var int					m_nClipIconTextureX;
var int					m_nClipIconTextureY;
var	float				NextPollThirdPersonReloadTime;	// GBX:naj - Used when the weapon's reload anim (1st person) does not match the pawn's (3rd person) in length.

var class<DamageType>	MyMeleeDamageType;

enum WeaponType
{
	WeaponPrimary,
	WeaponSecondary,
	WeaponTrophy,
	WeaponHidden
};

var() WeaponType		m_eWeaponType;		// What active mode is the hud in now?
var() byte				m_bWeaponBucket;

var Texture				m_TestCrosshairs[6];
var Mesh				m_NormalViewMesh;
var Mesh				m_ZoomViewMesh;
var int					m_nCharacterBodyIdx;

var int					m_nAIWeaponBurstCount;

var bool				m_fClipFront;
var bool				bPerfectAccuracy;			// GBX:jlb - added for AI AdjustAim() needing perfect aim to miss
var bool				m_fCanZoom;					// Allow us to shut off zooming in certain states (e.g. throwing a grenade)
var bool				m_fAIWeaponWaitingToFire;
var bool				m_fResetBreathe;			// We just played some other animation, so make sure the breath is reset afterward
var bool				m_fPlayingFire;				// Currently playing the fire animation
var bool				m_fPlayingMelee;			// Currently playing the melee animation
var bool				bDamagesVehicles;			// this weapon can damage vehicles (like tanks)
var bool				bFiringAtFriendly;			// The weapon was fired at a friendly soldier, so let someone know.
var bool				bThrowGrenadeLeftHanded;	// Some weapons, like the bazooka, are animated with a left hand grenade throw
var bool				bHudCoordInitialized;
var bool				bMustSwitchWhenEmpty;		// Set this to true to force a weapon to switch to the other weapon when it's empty.  Panzerfaust needs it.
var bool				m_fZoomHasHands;			// You can see the hands on the zoom model.

var float				m_flLastClipX;
var float				m_flLastClipY;

var float				flAmmoFadeTime;
var float				flLastAmmoFadeTime;
var float				flLastFireTime;
var float				ZoomFovMod;					// Amount to subtract from FOV for zoomed state
var float				ZoomDisplayFovMod;			// Amount to subtract from FOV of the weapon itself for zoomed state
var float				m_flPauseTimeExposed;		// Amount of time to pause between bursts with this weapon (usually 0.0 for non-automatic weapons).

var name				WeaponBoneName;
var name				HolsterBoneName;
var float				m_flFatigue;
var float				m_flNewFatigue;
var Name				BreathingAnim;

var float				flAmmoPosX;
var float				flAmmoPosY;
var float				flClipPosX;
var float				flClipPosY;

// Breathe profile is used by WargamePlayerController.PlayerTick()
// Factored out the old structs and stuff here into separate classes so the client could use it. 2004-09-07 JWS
var Class<gbxBreatheProfile>	BreatheProfileClass;

//var array<string>	 DEPawnPackGoreClassName;
const MAX_GERMAN_SKILL_LEVELS = 4;
var class<GorePackSetup>	DEPawnPackGoreClass[MAX_GERMAN_SKILL_LEVELS];
var class<GorePackSetup>	USPawnPackGoreClass;

const FIRE_FADE_TIME = 3.0;

const FORWARD_TEST_DISTANCE = 120.0f;
const FORWARD_TEST_TIME = 0.1f;
const FORWARD_LERP_MULTIPLIER = 1.0f;
const MAX_OFFSET_CHANGE = 10.0f;
var float				m_flLastTraceTest;
var float				m_flOldOffset;
var float				m_flNewOffset;
var float				m_flBaseOffset;

const FRIENDLY_TEST_DISTANCE = 1024.0f;
const FRIENDLY_TEST_TIME = 0.2f;
var float				m_flLastFriendlyTest;

var Actor				m_aGuideTarget; // GBX:PAD: OK.  Total freakin' hack here.  This will "guide" a projectile to absolutely hit a target.

// LCD Textures
var Texture				m_LCDAmmo;
var Texture				m_LCDClip;

const AMMO_DISPLAY_SCALE = 1.0;

var EWeaponName WeaponName;
var EAmmoName	AmmoName;
var Texture		WeaponSkinOverride;

replication
{
	reliable if( Role<ROLE_Authority )
		ServerNextWeaponFunction, ServerPrevWeaponFunction, ServerPlayZoomOut, ServerZoomInAnimEnd, ServerSwitchZoomView;

	reliable if( ROLE==ROLE_Authority)
		NextWeaponFunction, PrevWeaponFunction;

	reliable if( bNetDirty && (Role==ROLE_Authority) )
		m_fCanZoom;
}

function PostBeginPlay()
{
	Super.PostBeginPlay();

	if( MeleeStrikeCueName != "" )
	{
		MeleeStrikeCue = LoadSound( MeleeStrikeCueName );//Sound( DynamicLoadObject( MeleeStrikeSoundName, class'Sound' ) );
	}

	if( MeleeSwooshCueName != "" )
	{
		MeleeSwooshCue = LoadSound( MeleeSwooshCueName );
	}
}

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	LoadWeaponMesh();
}

simulated native function OffsetWeaponCollision( Vector StartTrace, Vector Dir, optional bool bDoRetraction, optional bool bForceTest );

/*
simulated exec function SetMuzzleX(float NewX)
{
    FlashOffsetX=NewX;
}
simulated exec function SetMuzzleY(float NewY)
{
    FlashOffsetY=NewY;
}
simulated exec function ShowMuzzle()
{
	log("#### Muzzle X/Y: "$FlashOffsetX$"/"$FlashOffsetY);
}
simulated function SetAdjustStep(float NewStep)
{
	AdjustStep = NewStep;
	Log("#### Setting Adjustment Step to "$NewStep);
}

simulated function IncAdjustStep()
{
	AdjustStep += 0.25;
	Log("#### Setting Adjustment Step to "$AdjustStep);
}

simulated function DecAdjustStep()
{
	AdjustStep -= 0.25;
	Log("#### Setting Adjustment Step to "$AdjustStep);
}

simulated function SetAdjustPerson(int NewPerson)
{
	AdjustPerson = NewPerson;
	if (AdjustPerson==0)
		Log("#### Adjusting 3rd Person offsets");
	else
		Log("#### Adjusting 1st Person offsets");
}

simulated function AdjustX(int dir)
{

	local gbxWeaponAttachment W;
	local vector v;

	W = gbxWeaponAttachment(ThirdPersonActor);
	if (w==none)
		return;

	v.X = AdjustStep *Dir;
	W.Adjust(AdjustPerson,V);
}

simulated function AdjustY(int dir)
{

	local gbxWeaponAttachment W;
	local vector v;

	W = gbxWeaponAttachment(ThirdPersonActor);
	if (w==none)
		return;

	v.Y = AdjustStep *Dir;
	W.Adjust(AdjustPerson,V);

}

simulated function AdjustZ(int dir)
{

	local gbxWeaponAttachment W;
	local vector v;

	W = gbxWeaponAttachment(ThirdPersonActor);
	if (w==none)
		return;

	v.z = AdjustStep *Dir;
	W.Adjust(AdjustPerson,V);

}
*/

simulated function AttachToPawn(Pawn P, optional bool bDontInitAttachment)
{
	Super.AttachToPawn(P);
	if (!bDontInitAttachment)
	{
		gbxWeaponAttachment(ThirdPersonActor).SetAmmoType(FireMode[0].AmmoClass, FireMode[0].FlashEmitterClass);
		WeaponAttachment( ThirdPersonActor ).SetupInstigatorProperties();

		// Bug 1090 - Give teams proper skins for sleeves
		if (Level.NetMode != NM_Standalone)
		{
			if (P.PawnTeam == TEAM_US)
			{
				m_anExtendedActor.Skins[0] = Texture'T_View_model_us.View_weapons.hand';
				if (m_fZoomHasHands)
				{
					Skins[0] = WeaponSkinOverride;
					Skins[1] = Texture'T_View_model_us.View_weapons.hand';
				}
			}
			else if (P.PawnTeam == TEAM_German)
			{
				m_anExtendedActor.Skins[0] = Texture'T_View_model_de.View_weapons.hand';
				if (m_fZoomHasHands)
				{
					Skins[0] = WeaponSkinOverride;
					Skins[1] = Texture'T_View_model_de.View_weapons.hand';
				}
			}
		}
	}

/*	
	P.m_flEncumberance = m_flEncumberance;
	P.m_fCanSprint = m_fCanSprint;
	
	if ((gbxPawn(P) != None) && (gbxPawn(P).MyUnit != None))
	{
		gbxPawn(P).MyUnit.PropegateEncumberance();
	}
*/
}

simulated function gbxMuzzleFlash GetMuzzleFlash()
{
	return gbxMuzzleFlash(FireMode[0].GetMuzzleFlash());
}

simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	local gbxWeaponAttachment W;

	Super.DisplayDebug(Canvas, YL, YPos);

	W = gbxWeaponAttachment(ThirdPersonActor);

	Canvas.SetDrawColor(255,255,0);
	YPos += YL;
	Canvas.SetPos(4,YPos);

	if (AdjustPerson==0)
		Canvas.DrawText("Adjusting 3rd Person View with a step of "$AdjustStep, false, 0.9, 0.9);
	else
		Canvas.DrawText("Adjusting 1st Person View with a step of "$AdjustStep, false, 0.9, 0.9);
/*
	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("     3rd Person Offset: "$W.EffectLocationOffset[0]);
	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("     1st Person Offset: "$W.EffectLocationOffset[1]);
*/
}


simulated exec function SetWeapFOV(float newfov)
{
	if ( Pawn(Owner).Weapon != self)
		return;

	DisplayFOV = newFOV;
}

simulated exec function ShowWeapFOV()
{
	if ( Pawn(Owner).Weapon != self)
		return;

	log("#### DisplayFOV = "$DisplayFOV);
}

simulated exec function SetWeapScale(float ns)
{
	if ( Pawn(Owner).Weapon != self)
		return;

	SetDrawScale(ns);
}

simulated exec function ShowWeapScale()
{
	if ( Pawn(Owner).Weapon != self)
		return;

	log("#### DrawScale= "$DrawScale);
}

simulated exec function SetWeapX(float x)
{
	if ( Pawn(Owner).Weapon != self)
		return;

	PlayerViewOffset.X = x;
}

simulated exec function SetWeapY(float Y)
{
	if ( Pawn(Owner).Weapon != self)
		return;

	PlayerViewOffset.Y = Y;

}
simulated exec function SetWeapZ(float Z)
{
	if ( Pawn(Owner).Weapon != self)
		return;

	PlayerViewOffset.Z = Z;

}

simulated exec function ShowWeapXYZ()
{
	if ( Pawn(Owner).Weapon != self)
		return;

	log("#### ViewOffset: "$PlayerViewOffset);
}

// TrackPlayer - This function is linked to the hud and used to display any special
// player tracking or targetting info.  X/Y is the screen coordinates of the player.
// returns FALSE if it doesn't process the player.

simulated function bool TrackPlayer(canvas Canvas, float X, float Y, pawn P);

native final function DrawGBXHudC(canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass);

simulated function DrawHud(canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass)
{
	local int lcdAmmoIX, lcdAmmoNX, lcdClipIX, lcdClipNX, lcdY;
	local int nNumClips;
		
	if (nPass == 0)
	{
		// Draw LCD info. 
		lcdAmmoIX = 5; // Strange casting issues if not set to vars.
		lcdAmmoNX = 30;
		lcdClipIX = 55;
		lcdClipNX = 90;
		lcdY = 5;
		
		nNumClips = ((Ammo[0].AmmoAmount - ClipAmt) / AmmoClipSize);
		if (((nNumClips * AmmoClipSize) + ClipAmt) < Ammo[0].AmmoAmount)
			nNumClips++;

		Canvas.DrawLCDIcon(0, m_LCDAmmo, lcdAmmoIX, lcdY);
		Canvas.DrawLCDNumber(0, ClipAmt, lcdAmmoNX, lcdY);
		Canvas.DrawLCDIcon(0, m_LCDClip, lcdClipIX, lcdY);
		Canvas.DrawLCDNumber(0, nNumClips, lcdClipNX, lcdY);
	}

	if (gbxPlayerController(Pawn(Owner).Controller).RemoveWeaponFromHud())
		return;
	
	DrawGBXHudC( Canvas, Hud, Fonts, nPass );
}

/*
simulated function DrawHud(canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass)
{
//	local int i;
//	local float cY, sY, fY;
	local float xl,yl;
	local string s;
	local int	nNumClips;
	local byte	nAlpha;
	local Font oldFont;

	if ( Instigator == None )
		return;

	
	oldFont = Canvas.Font;
	Canvas.Font = Hud.WargameFontNumbers;

	if (nPass == 0)
	{
		if (!bHudCoordInitialized || (m_flLastClipX != Canvas.ClipX) || (m_flLastClipY != Canvas.ClipY))
		{
			if (!Hud.bIsSplitScreen)
			{
				flAmmoPosX = (Canvas.SafeOffX + Canvas.SafeSizeX) - (147 * Hud.flMinScaleX);
				flAmmoPosY = (Canvas.SafeOffY + Canvas.SafeSizeY) - (46 * Hud.flMinScaleY);
				flClipPosX = (Canvas.SafeOffX + Canvas.SafeSizeX) - (72 * Hud.flMinScaleX);
				flClipPosY = (Canvas.SafeOffY + Canvas.SafeSizeY) - (46 * Hud.flMinScaleY);
			}
			else
			{
				flAmmoPosX = (Canvas.SafeOffX + Canvas.SafeSizeX) - (147 * Hud.flSplitScreenScale);
				flAmmoPosY = (Canvas.SafeOffY + Canvas.SafeSizeY) - (46 * Hud.flSplitScreenScale);
				flClipPosX = (Canvas.SafeOffX + Canvas.SafeSizeX) - (72 * Hud.flSplitScreenScale);
				flClipPosY = (Canvas.SafeOffY + Canvas.SafeSizeY) - (46 * Hud.flSplitScreenScale);
			}
			
			bHudCoordInitialized = true;
			m_flLastClipX = Canvas.ClipX;
			m_flLastClipY = Canvas.ClipY;
		}

		if ((flLastFireTime + FIRE_FADE_TIME) < Level.TimeSeconds)
			nAlpha = 51;
		else
			nAlpha = Lerp( (Level.TimeSeconds - flLastFireTime) / FIRE_FADE_TIME, 255, 51 );

		Canvas.SetDrawColor(26,20,14,nAlpha);
		if ( !Hud.bIsSplitScreen )
		{
			Canvas.SetPos( flClipPosX, flClipPosY );
			Canvas.DrawTile( material't_interface_mb.hud.interface_comp', 65 * Hud.flMinScaleX, 31 * Hud.flMinScaleY, 412, 205, 65, 31);
		}
		else
		{
			Canvas.SetPos( flClipPosX, flClipPosY );
			Canvas.DrawTile( material't_interface_mb.hud.interface_comp', 65 * Hud.flSplitScreenScale, 31 * Hud.flSplitScreenScale, 412, 205, 65, 31);
		}

		if (ClipAmt <= 2)
		{
			Canvas.SetDrawColor(185, 48, 38, nAlpha);
		}
		else
		{
			Canvas.SetDrawColor(228, 220, 197, nAlpha);
		}

		if ( !Hud.bIsSplitScreen )
		{
			Canvas.SetPos( flClipPosX + (39 * Hud.flMinScaleX), flClipPosY + (2.5f * Hud.flMinScaleY) );
			Canvas.DrawTile( material't_interface_mb.hud.interface_comp', 26 * Hud.flMinScaleX, 26 * Hud.flMinScaleY, m_nBulletIconTextureX, m_nBulletIconTextureY, 26, 26);
		}
		else
		{
			Canvas.SetPos( flClipPosX + (39 * Hud.flSplitScreenScale), flClipPosY + (2.5f * Hud.flSplitScreenScale) );
			Canvas.DrawTile( material't_interface_mb.hud.interface_comp', 26 * Hud.flSplitScreenScale, 26 * Hud.flSplitScreenScale, m_nBulletIconTextureX, m_nBulletIconTextureY, 26, 26);
		}

		if (flAmmoFadeTime > 0.0f)
		{
			if (flAmmoFadeTime < 1.0)
				Canvas.SetDrawColor(26,20,14, 255 * flAmmoFadeTime);
			else
				Canvas.SetDrawColor(26,20,14);

			if ( !Hud.bIsSplitScreen )
			{
				Canvas.SetPos( flAmmoPosX, flAmmoPosY );
				Canvas.DrawTile( material't_interface_mb.hud.interface_comp', 65 * Hud.flMinScaleX, 31 * Hud.flMinScaleY, 412, 205, 65, 31);
			}
			else
			{
				Canvas.SetPos( flAmmoPosX, flAmmoPosY );
				Canvas.DrawTile( material't_interface_mb.hud.interface_comp', 65 * Hud.flSplitScreenScale, 31 * Hud.flSplitScreenScale, 412, 205, 65, 31);
			}

			nNumClips = ((Ammo[0].AmmoAmount - ClipAmt) / AmmoClipSize);
			if (((nNumClips * AmmoClipSize) + ClipAmt) < Ammo[0].AmmoAmount)
				nNumClips++;
			if (nNumClips <= 2)
			{
				if (flAmmoFadeTime < 1.0)
					Canvas.SetDrawColor(185, 48, 38, 255 * flAmmoFadeTime);
				else
					Canvas.SetDrawColor(185, 48, 38);
			}
			else
			{
				if (flAmmoFadeTime < 1.0)
					Canvas.SetDrawColor(228, 220, 197, 255 * flAmmoFadeTime);
				else
					Canvas.SetDrawColor(228, 220, 197);
			}

			if ( !Hud.bIsSplitScreen )
			{
				Canvas.SetPos( flAmmoPosX + (39 * Hud.flMinScaleX), flAmmoPosY + (2.5f * Hud.flMinScaleY) );
				Canvas.DrawTile( material't_interface_mb.hud.interface_comp', 26 * Hud.flMinScaleX, 26 * Hud.flMinScaleY, m_nClipIconTextureX, m_nClipIconTextureY, 26, 26);
			}
			else
			{
				Canvas.SetPos( flAmmoPosX + (39 * Hud.flSplitScreenScale), flAmmoPosY + (2.5f * Hud.flSplitScreenScale) );
				Canvas.DrawTile( material't_interface_mb.hud.interface_comp', 26 * Hud.flSplitScreenScale, 26 * Hud.flSplitScreenScale, m_nClipIconTextureX, m_nClipIconTextureY, 26, 26);
			}
		}
	}
	else if (nPass == 1)
	{
		if ((flLastFireTime + FIRE_FADE_TIME) < Level.TimeSeconds)
			nAlpha = 51;
		else
			nAlpha = Lerp( (Level.TimeSeconds - flLastFireTime) / FIRE_FADE_TIME, 255, 51 );

		s = ""$ClipAmt;
		if ( !Hud.bIsSplitScreen )
		{
			Canvas.StrLen(s,xl,yl, AMMO_DISPLAY_SCALE * Hud.flMinScaleX, AMMO_DISPLAY_SCALE * Hud.flMinScaleY);
		}
		else
		{
			Canvas.StrLen(s,xl,yl, AMMO_DISPLAY_SCALE * Hud.flSplitScreenScale, AMMO_DISPLAY_SCALE * Hud.flSplitScreenScale);
		}
		// GBX:PAD: I have these broken down into "formulas" so that the large number can be replaced with variables
		// later on.
		if (ClipAmt <= 2)
		{
			Canvas.SetDrawColor(185, 48, 38, nAlpha);
		}
		else
		{
			Canvas.SetDrawColor(228, 220, 197, nAlpha);
		}

		if ( !Hud.bIsSplitScreen )
		{
            Canvas.SetPos((flClipPosX + (35 * Hud.flMinScaleX)) - xl, flClipPosY - (7.0f * Hud.flMinScaleY));
			Canvas.DrawText(s, false, (AMMO_DISPLAY_SCALE * Hud.flMinScaleX), (AMMO_DISPLAY_SCALE * Hud.flMinScaleY));
		}
		else
		{
			Canvas.SetPos((flClipPosX + (35 * Hud.flSplitScreenScale)) - xl, flClipPosY - (7.0f * Hud.flSplitScreenScale));
			Canvas.DrawText(s, false, (AMMO_DISPLAY_SCALE * Hud.flSplitScreenScale), (AMMO_DISPLAY_SCALE * Hud.flSplitScreenScale));
		}

		if (flAmmoFadeTime > 0.0f)
		{
			if (Ammo[0].AmmoAmount > 0)
			{
				nNumClips = ((Ammo[0].AmmoAmount - ClipAmt) / AmmoClipSize);
				if (((nNumClips * AmmoClipSize) + ClipAmt) < Ammo[0].AmmoAmount)
					nNumClips++;
				if (nNumClips <= 2)
				{
					if (flAmmoFadeTime < 1.0)
						Canvas.SetDrawColor(185, 48, 38, 255 * flAmmoFadeTime);
					else
						Canvas.SetDrawColor(185, 48, 38);
				}
				else
				{
					if (flAmmoFadeTime < 1.0)
						Canvas.SetDrawColor(228, 220, 197, 255 * flAmmoFadeTime);
					else
						Canvas.SetDrawColor(228, 220, 197);
				}
			}
			else
			{
				nNumClips = 0;
				if (flAmmoFadeTime < 1.0)
					Canvas.SetDrawColor(185, 48, 38, 255 * flAmmoFadeTime);
				else
					Canvas.SetDrawColor(185, 48, 38);
			}
			s = ""$nNumClips;
			if ( !Hud.bIsSplitScreen )
			{
				Canvas.StrLen(s,xl,yl, AMMO_DISPLAY_SCALE * Hud.flMinScaleX, AMMO_DISPLAY_SCALE * Hud.flMinScaleY);
			}
			else
			{
				Canvas.StrLen(s,xl,yl, AMMO_DISPLAY_SCALE * Hud.flSplitScreenScale, AMMO_DISPLAY_SCALE * Hud.flSplitScreenScale);
			}
			// GBX:PAD: I have these broken down into "formulas" so that the large number can be replaced with variables
			// later on.
			if ( !Hud.bIsSplitScreen )
			{
				Canvas.SetPos((flAmmoPosX + (39 * Hud.flMinScaleX)) - xl, flAmmoPosY - (7.0f * Hud.flMinScaleY));
				Canvas.DrawText(s, false, (AMMO_DISPLAY_SCALE * Hud.flMinScaleX), (AMMO_DISPLAY_SCALE * Hud.flMinScaleY));
			}
			else
			{
				Canvas.SetPos((flAmmoPosX + (39 * Hud.flSplitScreenScale)) - xl, flAmmoPosY - (7.0f * Hud.flSplitScreenScale));
				Canvas.DrawText(s, false, (AMMO_DISPLAY_SCALE * Hud.flSplitScreenScale), (AMMO_DISPLAY_SCALE * Hud.flSplitScreenScale));
			}
			flAmmoFadeTime -= (Level.TimeSeconds - flLastAmmoFadeTime);
			flLastAmmoFadeTime = Level.TimeSeconds;
		}
	}

	Canvas.Font = oldFont;
}
*/

simulated function TweenDown()
{
	local name Anim;
	local float frame,rate;

	if ( IsAnimating() && AnimIsInGroup(0,'Select') )
	{
		GetAnimParams(0,Anim,frame,rate);
		TweenAnim( Anim, frame * 0.4 );
	}
	else
	{
		PlayAnim('Holster', 1.0, 0.05);
		PlayOwnedSound(HolsterSound);
	}
}

// Next/PrevWeaponFunctions are used to scroll though alternate functions on the weapon.

simulated function NextWeaponFunction()
{
	ServerNextWeaponFunction();
}

function ServerNextWeaponFunction();

simulated function PrevWeaponFunction()
{
	ServerPrevWeaponFunction();
}

function ServerPrevWeaponFunction();

// FakeTrace - Performs the same logic as a TraceHit, but doesn't actually pass it
// to the ammo.  It's used for spawning beam effects and such in first/person
simulated function FakeTrace()
{
	local vector HitLocation, HitNormal, StartTrace, EndTrace, X,Y,Z;
	local actor Other;

	Owner.MakeNoise(1.0);
	GetAxes(Instigator.GetViewRotation(),X,Y,Z);
	StartTrace = GetFireStart(X,Y,Z);
	EndTrace = StartTrace + TraceDist * X;
	Other = Trace(HitLocation,HitNormal,EndTrace,StartTrace,True);
	if (Other==None)
		HitLocation = EndTrace;

	if (ThirdPersonActor!=None)
	{
		gbxWeaponAttachment(ThirdPersonActor).HitLoc=HitLocation;
		gbxWeaponAttachment(ThirdPersonActor).ThirdPersonEffects();
	}
}

simulated function Weapon RecommendWeapon( out float rating, optional bool bForceIfLast )
{
	if ( (Ammo[0] != None && Ammo[0].AmmoAmount > 0) || Inventory == None )
	{
		return self;
	}
	else
	{
		// Check if the next weapon in the chain cannot be switched to when empty
		if( !bMustSwitchWhenEmpty )
		{
			if( Inventory.inventory != None && gbxWeapon(Inventory.inventory) != None )
			{
				if( gbxWeapon(Inventory.inventory).bMustSwitchWhenEmpty && !gbxWeapon(Inventory.inventory).HasAmmo() )
					return self;
			}
			else if( bForceIfLast )
			{
				return self;
			}
		}
		else if( bMustSwitchWhenEmpty )
		{
			return Inventory.RecommendWeapon( rating, true );
		}

		return Inventory.RecommendWeapon( rating );
	}
}

simulated function MeleeFire( float Value )
{
	local AnimPawn aPawn;
	local vector HitLocation, HitNormal, StartTrace, EndTrace, X,Y,Z, View;
	local bool bHitSuccess, bHitWater;
	local IImpactManager ImpactMgr;
	local Material HitMat;
	local Actor HitActor;
	//local Emitter WaterRippleEmitter;

	GetAxes(Pawn(Owner).GetViewRotation(), X, Y, Z);
	StartTrace = Owner.Location + (Pawn(Owner).EyeHeight * vect(0,0,1));	// Start the trace at the character's eye position

	foreach VisibleCollidingActors(class'AnimPawn',aPawn,Pawn(Owner).MeleeRange,Owner.Location)
	{
		if ( aPawn == Owner || aPawn.SameTeamAs( Pawn(Owner) ) )	// Skip the player's pawn
			continue;

		View = (aPawn.Location + (aPawn.EyeHeight * vect(0,0,1))) - StartTrace;

		View = Normal( View );

		if ( (View Dot X) > 0.50 )	// Determine if the thing being hit is mainly in front of the attacker's view
		{	
			EndTrace = aPawn.Location + (aPawn.EyeHeight * vect(0,0,1));   // End the trace at the eye of the character being hit

			Trace(HitLocation,HitNormal,EndTrace,StartTrace,True);					

			if (!aPawn.IsDead())
			{
			// GBX:naj - this function is called for player pawns only, so make sure it does instant-kill damage.
			aPawn.TakeDamage(1000, Pawn(Owner), HitLocation, 30000.000000*( Vector( gbxPawn(Owner).Controller.GetViewRotation() ) ), MyMeleeDamageType);
			PlayMeleeStrikeSound( Pawn( Owner ) );
			PlayerController(Pawn(Owner).Controller).ClientPlayForceFeedback( "Melee" );
			bHitSuccess=true;
				break;		//NAC: only break out if this look if we have hit an actor that is alive (now dead).
			}
			else if(gbxPawn(Owner).bIsCrouched)
			{
				//create a normal vector for the dead pawn
				View = (aPawn.Location);
				View.Z -=aPawn.CollisionHeight;
				Y.X = View.X;
				Y.Y = View.Y;
				Y.Z = aPawn.CollisionHeight;
				View = Y - View;
				View = Normal( View );
				//check the dead pawn's normal vector vs. players lookat vector
				if ((View Dot X) < -0.4)
				{
					PlayMeleeStrikeSound( Pawn( Owner ) );
					PlayerController(Pawn(Owner).Controller).ClientPlayForceFeedback( "Melee" );
					bHitSuccess = true;
				}
			}
		
		}


	}
	

	if(!bHitSuccess)
	{
		// Trace to see if we hit a wall
		StartTrace = Owner.Location + (Pawn(Owner).EyeHeight * vect(0,0,1));
		EndTrace = StartTrace + Normal(Vector(Pawn(Owner).GetViewRotation())) * Pawn(Owner).MeleeRange;

		//Debug Tool
		//WaterRippleEmitter=Spawn(class'gbxEffects.WaterRipple',,,EndTrace,rot(16384,0,0));
		//WaterRippleEmitter.Emitters[0].bSuspendSpawning=false;

		bTraceWater = true;
		HitActor = Trace( HitLocation, HitNormal, EndTrace, StartTrace, true,, HitMat );
		bTraceWater = false;

		if( HitActor!=None && HitActor.IsA('WaterVolume') ) // The pawn is in water
			bHitWater=true;

		// If we hit a wall send an impact to the impact manager at the location of the hit.
		if(HitMat != None || bHitWater)
		{
			ImpactMgr = class'ImpactManager'.static.GetInstance( Level.Outer, self );
			if (ImpactMgr != None)
			{
				ImpactMgr.HandleMeleeImpact( self, HitMat, bHitWater, HitLocation, rotator(HitNormal)  );
			}
		}

	}

	gbxWeaponAttachment(ThirdPersonActor).ThirdPersonEffects();
}

simulated function PlayMeleeStrikeSound( Pawn Attacker )
{
	if ( Attacker != None )
	{
		Attacker.PlayOwnedSoundCue( MeleeStrikeCue, SLOT_None );
	}
}

simulated function PlayMeleeSwooshSound( Pawn Attacker )
{
	if ( Attacker != None )
	{
		Attacker.PlayOwnedSoundCue( MeleeSwooshCue, SLOT_None );
	}
}

simulated function name GetWeaponBone()
{
	return WeaponBoneName;
}

simulated function name GetHolsterBone()
{
	return HolsterBoneName;
}

function ServerSwitchZoomView( bool fZoomed )
{
	if (fZoomed)
	{
		Instigator.m_flEncumberance = m_flSiteEncumberance;

	}
	else
	{
		Instigator.m_flEncumberance = Default.m_flEncumberance;
	}
}

simulated function bool SwitchZoomView( bool fZoomed )
{
	if (m_ZoomViewMesh == None)
		return false;

	ServerSwitchZoomView(fZoomed);

	if (fZoomed)
	{
		LinkMesh( m_ZoomViewMesh );

	}
	else
	{
		LinkMesh( m_NormalViewMesh );
		if (Level.NetMode == NM_StandAlone)
		{
			if (((Instigator != None) && (Instigator.m_fFingerMissing)) || Level.bHartsockWounded)
			{
				ExtendedAttachment( m_anExtendedActor, 'hands', 'hands_bandage' );
			}
			else
			{
				ExtendedAttachment( m_anExtendedActor, 'hands', 'hands' );
			}
		}
		else
		{
			ExtendedAttachment( m_anExtendedActor, 'hands', 'hands_MP' );
		}
	}

	if ((Instigator.Controller != None) && (Instigator.Controller.bIsHumanPlayer))
		PlayerController(Instigator.Controller).ResetShakeView();
		
	if ((m_fZoomed != fZoomed) && !fZoomed)
		PlayIdle();

	m_fZoomed = fZoomed;
	if (m_fZoomed)
	{
		if (gbxPawn(Instigator) != None)
			gbxPawn(Instigator).BreathOffset = vect(0, 0, 0);

		PlayAnim('Idle', 1, 0.0);
		if (m_flFatigue > 0.0)
		{
//			if (m_fResetBreathe)
//				AnimBlendParams(1, 0.0);
//			else
//				AnimBlendParams(1, m_flFatigue);
//			LoopAnim(BreathingAnim, m_flFatigue, 0.0, 1);
//			SetAnimFrame( 0.0, 1 );		// Reset the breathing frame to 0 so we don't pop after an animation interrupted it.
		}
		else
		{
			AnimBlendToAlpha( 1, 0.0, 0.0 );
		}
	}
	else
	{
		AnimBlendToAlpha( 1, 0.0, 0.0 );
	}

	return true;
}

// GBX:naj - added 4/27/03 - Dirty hack to avoid dangling pointer that occurs with Emitters when they autodestroy.
simulated function ShellsDestroyed() {}
simulated function ClipDestroyed() {}
// GBX:naj - end added 4/27/03

// GBX:PAD: These are stubs so that we can maintain some level of being abstract.
simulated function DrawCrossHair( canvas Canvas)
{
	Super.DrawCrosshair( Canvas );
}

simulated function ForceUnzoom()
{

}


function ServerPlayZoomOut()
{
	Instigator.m_flEncumberance = Default.m_flEncumberance;
}

simulated function PlayZoomOut()
{
	Mesh = m_NormalViewMesh;
	ServerPlayZoomOut();
	Super.PlayZoomOut();
	if (Level.NetMode == NM_StandAlone)
	{
		if (((Instigator != None) && (Instigator.m_fFingerMissing)) || Level.bHartsockWounded)
		{
			ExtendedAttachment( m_anExtendedActor, 'hands', 'hands_bandage' );
		}
		else
		{
			ExtendedAttachment( m_anExtendedActor, 'hands', 'hands' );
		}
	}
	else
	{
		ExtendedAttachment( m_anExtendedActor, 'hands', 'hands_MP' );
	}
}

simulated function AnimEnd(int channel)
{
    local name anim;
    local float frame, rate;
//    local int	Mode;

	if (channel > 0)
		return;

    GetAnimParams(0, anim, frame, rate);

	//Super.AnimEnd( channel );

	if (ClientState == WS_ReadyToFire)
	{
		m_fPlayingFire = false;
		if ((FireMode[0] != None) && (anim == FireMode[0].FireAnim) && HasAnim(FireMode[0].FireEndAnim)) // rocket hack
		{
			PlayAnim(FireMode[0].FireEndAnim, FireMode[0].FireEndAnimRate, 0.0);
		}
		else if ((FireMode[1] != None) && (anim==FireMode[1].FireAnim) && HasAnim(FireMode[1].FireEndAnim))
		{
			PlayAnim(FireMode[1].FireEndAnim, FireMode[1].FireEndAnimRate, 0.0);
		}
//		else if ((FireMode[0] == None || !FireMode[0].bIsFiring) && (FireMode[1] == None || !FireMode[1].bIsFiring))
		else
		{
//			if (Instigator.Controller.ReloadAfterWeaponFire() && NeedsToReload() && !bDelayReloading)
//			{
//				if( gbxPlayerController(Pawn(Owner).Controller) != None && gbxPlayerController(Pawn(Owner).Controller).IsZoomed() )
//				{
//					gbxPlayerController(Pawn(Owner).Controller).PendingDelayedAction = ReloadAfterZoomOut;
//					gbxPlayerController(Pawn(Owner).Controller).ChangeView(0);
//				}
////				else
////				{
////					FireMode[0].PlayReloading();
////				}
//			}
//			else
//			{
				PlayIdle();
//			}
		}
	}
	else if (ClientState == WS_Reloading)
	{
		m_fPlayingFire = false; // RSC: we are not playing the fire animation anymore so set this to false - BUG 10044

		if ( Instigator != None && Instigator.IsA( 'gbxPawn' ) && gbxPawn( Instigator ).IsReloadingThirdPerson() )
		{
			bIsReloadingThirdPerson = true;
			NextPollThirdPersonReloadTime = Level.TimeSeconds + 0.25;
		}
		else
		{

			if (Role == ROLE_Authority){		//NAC: only allow the server to change the clientstate from WS_Reloading to WS_ReadyToFire BUG #7023
				ClientState = WS_ReadyToFire;
			}
			PlayIdle();
			ReloadClip();

		}
	}
	else if (ClientState == WS_ZoomIn)
	{
		ServerZoomInAnimEnd();
		Mesh = m_ZoomViewMesh;
		m_fZoomed = true;
		ClientState = WS_ReadyToFire;

		if( gbxPawn(Owner) != None )
		{
			gbxPawn(Owner).SetWeaponAimedState( WAS_Sighted );
			gbxPawn(Owner).flLastAimedStateChange = Level.TimeSeconds;
		}

		if (gbxPawn(Instigator) != None)
			gbxPawn(Instigator).BreathOffset = vect(0, 0, 0);

		// Moved this out of below if statment.  This should'nt hurt anything, and fixes a few issues.
		PlayAnim('Idle', 1, 0.0);
		if (m_flFatigue > 0.0)
		{
//			if (m_fResetBreathe)
//				AnimBlendParams(1, 0.0);
//			else
//				AnimBlendParams(1, m_flFatigue);
//			LoopAnim(BreathingAnim, m_flFatigue, 0.0, 1);
//			SetAnimFrame( 0.0, 1 );		// Reset the breathing frame to 0 so we don't pop after an animation interrupted it.
		}
		else
		{
			AnimBlendToAlpha( 1, 0.0, 0.0 );
		}
	}
	else if (ClientState == WS_ZoomOut)
	{
		m_fZoomed = false;

		if (gbxPlayerController(Pawn(Owner).Controller) != None)
		{
			if (gbxPlayerController(Pawn(Owner).Controller).PendingDelayedAction == ReloadAfterZoomOut)
			{
				ClientState = WS_Reloading;
			}
			else if (gbxPlayerController(Pawn(Owner).Controller).PendingDelayedAction == MeleeAfterZoomOut)
			{
				ClientState = WS_ReadyToFire;
				gbxPlayerController(Pawn(Owner).Controller).bMeleeFire = 1;
			}
			else
			{
				ClientState = WS_ReadyToFire;
			}
		}
		else
			ClientState = WS_ReadyToFire;

		AnimBlendToAlpha( 1, 0.0, 0.0 );
		if (ClientState == WS_ReadyToFire)
		{
			PlayIdle();
		}
	}
	else if ( ClientState == WS_ThrowGrenade )
	{
		ClientState = WS_ReadyToFire;
		PlayIdle();
	}
	else if ( ClientState == WS_Melee )
	{
		// -BB
		m_flDrawOffset = 0.0f;
		m_flOldOffset = 0.0f;
		m_flNewOffset = 0.0f;
		// /BB

		ClientState = WS_ReadyToFire;
		PlayIdle();
	}
/*
    else if (ClientState == WS_BringUp)
    {
		for( Mode = 0; Mode < NUM_FIRE_MODES; Mode++ )
	       FireMode[Mode].InitEffects();
        PlayIdle();
	      WeaponAttachment( ThirdPersonActor ).SetupInstigatorProperties();
        ClientState = WS_ReadyToFire;
		m_flLastTraceTest = Level.TimeSeconds;
		flLastFireTime = Level.TimeSeconds;
		log(self$".AnimEnd( "$channel$" ) - WS_BringUp - "$Pawn(Owner).Weapon$" - "$Pawn(Owner).PendingWeapon$" - "$Level.TimeSeconds);
    }
    else if (ClientState == WS_PutDown)
    {
		ClientState = WS_Hidden;
		Instigator.ChangedWeapon();
		for( Mode = 0; Mode < NUM_FIRE_MODES; Mode++ )
			FireMode[Mode].DestroyEffects();
		log(self$".AnimEnd( "$channel$" ) - WS_PutDown - "$Pawn(Owner).Weapon$" - "$Pawn(Owner).PendingWeapon$" - "$Level.TimeSeconds);
    }
*/
	else
	{
		PlayIdle();
	}

	if (m_fResetBreathe)
	{
		if (m_fZoomed)
			SetAnimFrame( 0.0, 1 );		// Reset the breathing frame to 0 so we don't pop after an animation interrupted it.
		m_fResetBreathe = false;
	}

	if (m_fPlayingMelee)
	{
		m_fPlayingMelee = false;
		m_fCanZoom = true;
	}

	if (FireMode[0] != None)
		FireMode[0].bWaitForAnim = false;
	if (FireMode[1] != None)
		FireMode[1].bWaitForAnim = false;
	if (FireMode[2] != None)
		FireMode[2].bWaitForAnim = false;
}

simulated function NotifyThirdPersonReloadFinished()
{	
	if ( bIsReloadingThirdPerson )
	{
		ClientState = WS_ReadyToFire;
		PlayIdle();
		ReloadClip();
		bIsReloadingThirdPerson = false;
	}
}

function ServerZoomInAnimEnd()
{
	Instigator.m_flEncumberance = m_flSiteEncumberance;
}

simulated function IncrementFlashCount(int Mode)
{
	Super.IncrementFlashCount( Mode );
	if (m_nAIWeaponBurstCount > 0)
	{
		m_nAIWeaponBurstCount--;
		if (m_nAIWeaponBurstCount == 0)
		{
			FireMode[0].bIsFiring = false;
			m_nAIWeaponBurstCount = -1;
		}
	}
}

// GBX:naj - added 9/3/03
simulated function ZeroFlashCount(int Mode)
{
	Super.ZeroFlashCount( Mode );
	m_nAIWeaponBurstCount = 0;
}

function Tick( float DeltaTime )
{
    local Controller C;

	if (Instigator != None)
		C = Instigator.Controller;

	Super.Tick( DeltaTime );

	if ( bIsReloadingThirdPerson && Level.TimeSeconds > NextPollThirdPersonReloadTime )
	{		
		if ( Instigator != None && Instigator.IsA( 'gbxPawn' ) && gbxPawn( Instigator ).IsReloadingThirdPerson() )
		{
			NextPollThirdPersonReloadTime = Level.TimeSeconds + 0.25;
		}
		else
		{
			NotifyThirdPersonReloadFinished();
		}
	}

	if (IsReloading())
	{
		m_nAIWeaponBurstCount = 0;
	}

	if (m_fAIWeaponWaitingToFire)
	{
//		StartFire(0);
		StartFiringWeapon();
//		m_fAIWeaponWaitingToFire = false;
	}
}

//----------------------------------------------------------------------
// GBX:PAD: Weapon interaction functions (e.g. fire, reload, check ammo)
//----------------------------------------------------------------------

// Start the character firing their weapon
function StartFiringWeapon()
{
    local Controller C;

	if (ClipAmt <= 0)
	{
			if (AlwaysAutoReload())	//-BB 
				ReloadWeapon();

			return;
	}

	C = Instigator.Controller;
	C.bFire = 1;
	C.bAltFire = 0;
	C.bMeleeFire = 0;

	BotMode = 0;
	FireMode[0].bWaitForRelease = false;		// GBX:PAD: Since this is AI, the concept of "semi-automatic" becomes a hinderance,
												// so for now turn this off
	FireMode[0].bNowWaiting = false;
    if ( !ReadyToFire(0) || ClientState != WS_ReadyToFire || ClientState == WS_Reloading )
	{
		m_fAIWeaponWaitingToFire = true;
		return;
	}

	m_fAIWeaponWaitingToFire = false;
    StartFire(0);
}

// Stop the character's firing their weapon
function StopFiringWeapon()
{
    local Controller C;

    C = Instigator.Controller;

	if (C != None)
	{
		C.bFire = 0;
		C.bAltFire = 0;
		C.bMeleeFire = 0;
	}

	// GBX:naj - added 8/26/03
	m_fAIWeaponWaitingToFire = false;
	m_nAIWeaponBurstCount = -1;
	// GBX:naj - end

	FireMode[0].bWaitForRelease = FireMode[0].Default.bWaitForRelease;		// GBX:PAD: Since this is AI, the concept of "semi-automatic" becomes a hinderance,
																			// so for now turn this off
	StopFire(0);
}

// Start the character firing a burst from their weapon
function FireWeaponBurst( int nNumShots )
{
	m_nAIWeaponBurstCount = min( nNumShots, ClipAmt );
	FireMode[0].ShotCount = 0;
	StartFiringWeapon();
}

function bool IsWeaponFiring()
{
	return ((m_nAIWeaponBurstCount > 0) || FireMode[0].bIsFiring);
}

// GBX:naj - added 9/23/03
simulated event StopFire(int Mode)
{
	m_nAIWeaponBurstCount = -1;
	m_fAIWeaponWaitingToFire = false;
	Super.StopFire( Mode );
}

// GBX:naj - added 11/20/03 - Overrides empty function in Weapon.uc.
function InvalidateBurst()
{
	m_nAIWeaponBurstCount = -1;
	m_fAIWeaponWaitingToFire = false;
	FireMode[0].bIsFiring = false;
}

simulated function ReloadWeapon()
{
	FireMode[0].PlayReloading();
}

function bool CanFireWeapon()
{
	if (Pawn(Owner).bIsSprinting && Pawn(Owner).IsMoving())
		return false;

	if ((ClipAmt > 0) && (ClientState == WS_ReadyToFire))
		return true;
		
	return false;
}

function bool BotFire(bool bFinished, optional name FiringMode)
{
	StartFiringWeapon();
	return true;
}

simulated function bool CanZoom()
{
	if (m_ZoomViewMesh == None)
	{
		return false;
	}
	return true;
}

function Rotator GetLastAimRotator()
{
	if ( FireMode[0] != None )
	{
		return FireMode[0].GetLastAimRotator();
	}
}
function float GetSuppressionMultiplier()
{
	if ( FireMode[0] != None )
	{
		if ( Level.Game.GameReplicationInfo.GameType != GT_MULTIPLAYER )
			return FireMode[0].SuppressionMultiplierSP;
		else
			return FireMode[0].SuppressionMultiplierMP;
	}
	else
	{
		return 1.0;
	}
}

function GetBestBurstCount( ESuppressionLevel SuppressionLevel, out int MinShots, out int MaxShots )
{
	FireMode[0].GetBestBurstCount( SuppressionLevel, MinShots, MaxShots );
}

function GetOpBurstCount( out int MinShots, out int MaxShots )
{
	FireMode[0].GetOpBurstCount( MinShots, MaxShots );
}

simulated function PlayIdle()
{
	local int nRandom, nIdle;

	if (ClientState != WS_ReadyToFire)
		return;

	if (IdleAnim[0] == '')  // can't play idle animations if there are none
		return;

	if (m_fZoomed)
	{
		nIdle = 0;
		PlayAnim(IdleAnim[0], IdleAnimRate, 0.2);
	}
	else
	{
		nIdle = 0;  // assume idle animation zero until known otherwise

		nRandom = Rand( 100 );
		if (nRandom <= 60)
			nIdle = 0;
		else if ((nRandom <= 90) && (IdleAnim[1] != ''))
			nIdle = 1;
		else if (IdleAnim[2] != '')
			nIdle = 2;

		PlayAnim(IdleAnim[nIdle], IdleAnimRate, 0.2);
	}

	if (m_fZoomed)
	{
		if (m_flFatigue == 0.0)
		{
//			if (m_fResetBreathe)
//				AnimBlendParams(1, 0.0);
//			else
//				AnimBlendParams(1, m_flNewFatigue);
//			LoopAnim(BreathingAnim, m_flNewFatigue, 0.1, 1);
//			SetAnimFrame( 0.0, 1 );		// Reset the breathing frame to 0 so we don't pop after an animation interrupted it.
		}
		else
		{
			AnimBlendToAlpha( 1, m_flNewFatigue, 0.0 );
		}
		m_flFatigue = m_flNewFatigue;
	}
}

simulated function CalcOffsetWeaponCollision()
{
//jlbzz
//jlbzz - OPTIMIZE ME!!!!
//jlbzz

	local vector X,Y,Z, vecStart;

	// -BB  
	// When we are doing a melee attack we suspend the Offset calculations but
	// we want to make the system think we are checking.  This is so that when the melee attack
	// ends we don't just snap into place.
	if(ClientState == WS_Melee)
	{
		m_flLastTraceTest = Level.TimeSeconds;
		flLastFireTime = Level.TimeSeconds;
		return;
	}
	// /BB

	GetAxes(Instigator.GetViewRotation(),X,Y,Z);
//	vecStart = Location;
//	vecStart.Z = GetFireStart(X, Y, Z).Z;
	vecStart = GetFireStart(X, Y, Z);

	OffsetWeaponCollision( vecStart, X, true );
//	OffsetWeaponCollision( Instigator.Location, X );

	if (m_fZoomed && (ClientState != WS_ZoomOut) )
	{
		m_flDrawOffset = 0.0f;
	}
}

simulated event RenderOverlays( Canvas Canvas )
{
	if ( gbxPawn(Instigator) != None && gbxPawn(Instigator).bAttachCamToHead )
		return;

	CalcOffsetWeaponCollision();

	Super.RenderOverlays( Canvas );
}

function SetNoDamageThisBullet()
{
	FireMode[0].SetNoDamageThisBullet();
}

function float GetPauseTimeExposed()
{
	return m_flPauseTimeExposed;
}

function bool CanShootDuringMelee() { return true; }

// GBX:PAD: Overriding Weapon.NextWeapon since we want to be able to switch to the weapon even if there is no ammo.
simulated function Weapon NextWeapon(Weapon CurrentChoice, Weapon CurrentWeapon)
{
    if ( (CurrentChoice == None) )
    {
        if ( CurrentWeapon != self )
            CurrentChoice = self;
    }
    else if ( InventoryGroup == CurrentChoice.InventoryGroup )
    {
        if ( InventoryGroup == CurrentWeapon.InventoryGroup )
        {
            if ( (GroupOffset > CurrentWeapon.GroupOffset)
                && (GroupOffset < CurrentChoice.GroupOffset) )
                CurrentChoice = self;
        }
        else if ( GroupOffset < CurrentChoice.GroupOffset )
            CurrentChoice = self;
    }

    else if ( InventoryGroup < CurrentChoice.InventoryGroup )
    {
        if ( (InventoryGroup > CurrentWeapon.InventoryGroup)
            || (CurrentChoice.InventoryGroup < CurrentWeapon.InventoryGroup) )
            CurrentChoice = self;
    }
    else if ( (CurrentChoice.InventoryGroup < CurrentWeapon.InventoryGroup)
            && (InventoryGroup > CurrentWeapon.InventoryGroup) )
        CurrentChoice = self;
        
    if ( Inventory == None )
        return CurrentChoice;
    else
        return Inventory.NextWeapon(CurrentChoice,CurrentWeapon);
}

simulated event bool TestForUseTarget( Actor aTarget, Vector aHitLoc, Vector aHitNormal )
{
	if (gbxPlayerController(Instigator.Controller) != None)
	{
		return gbxPlayerController(Instigator.Controller).TestForUseTargetHit( aTarget, aHitLoc, aHitNormal );
	}
	
	return false;
}

simulated function Timer()
{
	local int Mode;

	if (ClientState == WS_BringUp)
	{
		for( Mode = 0; Mode < NUM_FIRE_MODES; Mode++ )
		{
			if (FireMode[Mode] != None)
				FireMode[Mode].InitEffects();
		}
		WeaponAttachment( ThirdPersonActor ).SetupInstigatorProperties();
		ClientState = WS_ReadyToFire;
		PlayIdle(); // This must be after setting the client state!
		m_flLastTraceTest = Level.TimeSeconds;
		flLastFireTime = Level.TimeSeconds;
	}
    else if (ClientState == WS_PutDown)
    {
		ClientState = WS_Hidden;
		Instigator.ChangedWeapon();
		
		//for( Mode = 0; Mode < NUM_FIRE_MODES; Mode++ )
		//	FireMode[Mode].DestroyEffects();
		if (m_fDestroyAfterSwitch)
		{
			Destroy();
		}
    }
}

simulated function PlantGammonBombOnTarget();
simulated function RestockWeapon()
{
	if (Ammo[0] != None)
	{
		Ammo[0].AmmoAmount = max(Default.DefaultAmmoCount[0], Ammo[0].AmmoAmount);
		flAmmoFadeTime = 3.0f;
	}
}

function bool IsRocketLauncher()
{
	return false;
}

function bool IsBetterWeaponThan( gbxWeapon Other )
{
	return ( Desirability > Other.Desirability );
}

function bool RequiresSpecialMind( out class<gbxAIController> RequiredFC )
{
	return false;
}

function SetInstaKill( bool bInstaKill )
{
	if ( FireMode[0] != None )
		FireMode[0].SetInstaKill( bInstaKill );
}

//// client & server ////
simulated function bool StartFire(int Mode)
{
	if (Owner != None)
	{
		// Don't reload if we're holding down the command trigger.  Best I could do; the actual order stuff happens after
		// StartFire, because it's within the exec Fire function, which is called after the button detection that got us here.
		if( (Pawn(Owner) != None) && Pawn(Owner).IsHumanControlled() && NeedsToReload() )
		{
			if( PlayerController(Pawn(Owner).Controller).bLButton > 0 )
				return false;
		}

		if (bAimingAtFriendly && Owner.IsA('AnimPawn'))
		{
			bFiringAtFriendly = true;
		}
	}
	
	return Super.StartFire( Mode );
}
	
simulated function HolsterOnPawn(Pawn P, name BoneName)
{
	local name NewBoneName;

	// If the ThirdPersonActor is not set and we're a client in a multiplayer game, don't try to spawn this thing.
	if ((Level.NetMode == NM_Client) && (ThirdPersonActor == None))
	{
		return;
	}
	
	if ( ThirdPersonActor == None )
	{
		ThirdPersonActor = Spawn(AttachmentClass,Owner);
		InventoryAttachment(ThirdPersonActor).InitFor(self);
	}
	if (BoneName == '')
		NewBoneName = P.GetHolsterBoneFor(self);
	else
		NewBoneName = BoneName;
	if ( NewBoneName == '' )
	{
		ThirdPersonActor.SetLocation(P.Location);
		ThirdPersonActor.SetBase(P);
	}
	else
	{
		P.AttachToBone(ThirdPersonActor,NewBoneName);
	}
}

simulated function UnHolsterOnPawn(Pawn P, name BoneName)
{
	local name NewBoneName;

	// If the ThirdPersonActor is not set and we're a client in a multiplayer game, don't try to spawn this thing.
	if ((Level.NetMode == NM_Client) && (ThirdPersonActor == None))
	{
		return;
	}
	
	if ( ThirdPersonActor == None )
	{
		ThirdPersonActor = Spawn(AttachmentClass,Owner);
		InventoryAttachment(ThirdPersonActor).InitFor(self);
	}
	if (BoneName == '')
		NewBoneName = P.GetWeaponBoneFor(self);
	else
		NewBoneName = BoneName;
	if ( NewBoneName == '' )
	{
		ThirdPersonActor.SetLocation(P.Location);
		ThirdPersonActor.SetBase(P);
	}
	else
	{
		P.AttachToBone(ThirdPersonActor,NewBoneName);
	}
}

simulated function bool DisarmWeapon( name BoneName )
{
    local int Mode;

	Super.DisarmWeapon( BoneName );
	
    if (ClientState == WS_ReadyToFire)
    {
		HolsterOnPawn( Instigator, BoneName );
        if (Instigator.IsLocallyControlled())
        {
            for (Mode = 0; Mode < NUM_FIRE_MODES; Mode++)
            {
                if (FireMode[Mode].bIsFiring)
                    ClientStopFire(Mode);
            }

        }

		if (Instigator.IsA('gbxPawn'))
		{
			gbxPawn(Instigator).SetWeaponAnims( gbxPawn(Instigator).Default.PawnAnimInfoClass, false );
		}
        ClientState = WS_Disarmed;
        return true;
    }
    return false; // return false if preventing weapon switch
}

simulated function bool RearmWeapon( name BoneName )
{
	Super.RearmWeapon( BoneName );
	
    ClientState = WS_ReadyToFire;
    UnHolsterOnPawn( Instigator, BoneName );
	if (Instigator.IsA('gbxPawn') && ThirdPersonActor.IsA('gbxWeaponAttachment'))
	{
		gbxPawn(Instigator).SetWeaponAnims( gbxWeaponAttachment(ThirdPersonActor).PawnAnimInfoClass, true );
	}
    return true; // return false if preventing weapon switch
}

//NAC: added a DoAutoSwitch function in gbxWeapon so that we can take the player out of zoom mode when he does an autoswitch
simulated function DoAutoSwitch()
{
	local PlayerController pc;

	//NAC: if we are doing an auto switch and we are zooming, we need to make sure that we come out of zooming
	pc = PlayerController(Instigator.Controller);
	if (pc.isZoomed()){
		ForceUnZoom();
	}
    Instigator.Controller.SwitchToBestWeapon();
}
//NAC

simulated function LoadWeaponMesh()
{
	if (Level.NetMode == NM_StandAlone)
	{
		if (((Instigator != None) && (Instigator.m_fFingerMissing)) || Level.bHartsockWounded)
		{
			ExtendedAttachment( m_anExtendedActor, 'hands', 'hands_bandage' );
		}
		else
		{
			ExtendedAttachment( m_anExtendedActor, 'hands', 'hands' );
		}
	}
	else
	{
		ExtendedAttachment( m_anExtendedActor, 'hands', 'hands_MP' );
	}
}

function bool AmmoMatches( Weapon aWeapon )
{
//	return (gbxWeapon(aWeapon).AmmoName == AmmoName);
	// GBX:PAD: A bit of a hack, but since only US weapons have an ammo type, then just testing for AM_None means this
	// test will succeed for all US weapons.
	return (AmmoName != AM_Nothing);
}

simulated function CalcWeaponHitTest()
{
	local vector X,Y,Z, vecStart;
	
	GetAxes(Instigator.GetViewRotation(),X,Y,Z);
	vecStart = Location;
	vecStart.Z = GetFireStart(X, Y, Z).Z;
	OffsetWeaponCollision( vecStart, X, false, true );
}

simulated function ClientWeaponThrown()
{
	local gbxPlayerController	aPlayer;
	
	Super.ClientWeaponThrown();
	
	aPlayer = gbxPlayerController(Instigator.Controller);
	if (aPlayer != None)
	{
		// GBX:PAD: We should make sure to zoom out before throwing away the weapon.
		aPlayer.EndZoomLocal();
	}
        
	if( gbxWeaponAttachment(ThirdPersonActor) != None )
		gbxWeaponAttachment(ThirdPersonActor).DestroyEffectEmitters();
}

defaultproperties
{
//	Crosshair=texture'CHair1'
	Crosshair=None
	m_TestCrosshairs(0)=texture'crosshair_a'
	m_TestCrosshairs(1)=texture'crosshair_b'
	m_TestCrosshairs(2)=texture'crosshair_c'
	m_TestCrosshairs(3)=texture'crosshair_d'
	m_TestCrosshairs(4)=texture'crosshair_e'
	m_TestCrosshairs(5)=texture'crosshair_f'
	AdjustStep=1
	AdjustPerson=1
	TraceDist=+10000.0
	m_nAIWeaponBurstCount=-1
	
	// LCD Icons
	m_LCDAmmo=texture'Engine.LCD_Ammo'
	m_LCDClip=texture'Engine.LCD_Clip'
	
	
	WeaponBoneName=rifle_hold
	HolsterBoneName=rifle_hold

	ZoomFovMod = 35.00000
	m_flPauseTimeExposed=0.0

	BreathingAnim=breathe
	BreatheProfileClass=class'gbxBreatheProfile'
	
	m_fCanZoom=true
	m_flPctOffset=0.4
	m_flMinOffset=80.0

	bDamagesVehicles=false

	Desirability=1.0
	ZoomBobDamping=0.90
	flAmmoFadeTime = 3.0;  //NAC: added to initialize this variable
	MeleeStrikeCueName="PLAYER.MELEE"

	bThrowGrenadeLeftHanded=false
	MeleeSwooshCueName="PLAYER.MELEE_SWOOSH"

	WeaponName = WN_None
	
	bRenderAttachmentsFirst=true
	bRenderExtendedFirst=false
}
