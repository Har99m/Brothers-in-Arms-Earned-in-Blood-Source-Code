//=============================================================================
// WargamePawn:  base class of gbx pawns which use MoCap animation
//=============================================================================

class WargamePawn extends gbxPawn
	native;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx



enum EHitArea
{
	HitHead,
	HitChest,
	HitBack,
	HitLegs,
	HitArms,
	HitOther
};

enum ESpeedLevel
{
	SL_Creeping,
	SL_Walking,
	SL_Running,
	SL_Sprinting
};

const	MODE_Nothing	= 0;
const	MODE_Knife		= 1;
const	MODE_Pistol		= 2;
const	MODE_Rifle		= 3;
const	MODE_MachineGun	= 4;

const RESTINGPOSECHANNEL = 0;
const FALLINGCHANNEL = 1;
// 10 channels used by movement
const AIMCHANNEL = 12;
const TAKEHITCHANNEL = 13;
const FIRINGCHANNEL = 14;
const FIRINGBLENDBONE = 'Bip01 Spine1';
const EMOTIONCHANNEL = 15;
const EMOTIONBLENDBONE = 'Blender';

const QUEUE_DEATH_PRIORITY = 9999;
const QUEUE_MELEE_PRIORITY = 9000;
const QUEUE_CHANGEHEIGHT_PRIORITY = 2000;	// GBX:PAD: This should be at a higher priority than grenade throws since we REALLY need to make sure this guy gets down when we tell him to.
const QUEUE_COWER_PRIORITY = 1011;
const QUEUE_COWER_IDLE_PRIORITY = 1010;
const QUEUE_GRENADE_PRIORITY = 1001;		// SJP: Please keep these really high
const QUEUE_GRENADE_IDLE_PRIORITY = 1000;		// SJP: Please keep these really high
const QUEUE_TURRET_MOUNT_PRIORITY = 101;
const QUEUE_LEAN_PRIORITY = 100;
const QUEUE_JUMP_PRIORITY = 99;
const QUEUE_THROW_PRIORITY = 98;
const QUEUE_WEAPONSWITCH_PRIORITY = 97;
const QUEUE_FLINCH_PRIORITY = 96;
const QUEUE_RELOAD_PRIORITY = 95;
const QUEUE_FIRE_PRIORITY = 94;
const QUEUE_GESTURE_PRIORITY = 93;
const QUEUE_IDLE_PRIORITY = 90;

const HALFTRACK_AI_NO_BULLET_DAMAGE_RANGE = 1000;

var name EyeBone;
var name LastHitAnim;
var vector SmoothedEyeDiff;
var float DeathStart;

var Cue	LandCue;
var Cue LandCue_ST;
var Cue LandGruntCue;
var Cue LandGruntCue_ST;
var Cue LandWaterCue;
var Cue LandWaterCue_ST;
var Cue JumpCue;
var Cue JumpCue_ST;
var Cue StandCue;
var Cue StandCue_ST;
var Cue CrouchCue;
var Cue CrouchCue_ST;
var Cue HeavyTraumaCue;
var Cue	BulletImpactCue;
var Cue	StepWaterCue;
var Cue StepWaterCue_ST;
var Cue WadeWaterCue;
var Cue WadeWaterCue_ST;
var Cue	WaterImpactCue;

var(Sounds) string	LandCueName;
var(Sounds) string	LandCueName_ST;
var(Sounds)	string	LandGruntCueName;
var(Sounds)	string	LandGruntCueName_ST;
var(Sounds) string	LandWaterCueName;
var(Sounds) string	LandWaterCueName_ST;
var(Sounds)	string	JumpCueName;
var(Sounds)	string	JumpCueName_ST;
var(Sounds)	string	CrouchCueName;
var(Sounds)	string	CrouchCueName_ST;
var(Sounds)	string	StandCueName;
var(Sounds)	string	StandCueName_ST;
var(Sounds) string	HeavyTraumaCueName;
var(Sounds) string	BulletImpactCueName;
var(Sounds)	string	StepWaterCueName;
var(Sounds)	string	StepWaterCueName_ST;
var(Sounds) string	WadeWaterCueName;
var(Sounds) string	WadeWaterCueName_ST;
var(Sounds) string  WaterImpactCueName;

//var float flHeavyTraumaSoundTime;

var float KickDelay;

var int LastFootStepIndex;

var name 			ScriptedVehicleTag;
var EVehicleType 	ScriptedVehicleEnterType;

var float			PatrolPct;
var float			MaxTransitionTime;
var Flag			IsTransitioningFlag;
//var bool			bIsTransitioning;
var bool			bTransitionWithoutAnim;

var bool			bTriggerOnDeathFired;
var bool			bTurningBody;

//var bool			bPlayHeavyTraumaSound;
var bool			fCanTakeDamage;
var bool			fFireShotWhenFacing;
var bool			fUseGorePackShader;
var bool			bFriendlyExplosiveDamage; // GBX:SJP: If true, friendly grenades hurt me
var bool			bIgnoreFriendlyFire;		// GBX:naj - LDs can set this via TriggeredScript to tell the firing AI to ignore friendlies in the way.

var() name			TriggerOnDeath;

var EHitArea		m_eLastHitLoc;

var Actor			m_ViewSource;
var Actor			m_ViewTarget;

var ESpeedLevel		MaxAllowedSpeedLevel;

var float			m_flSprintTimer;
var float			m_flRefreshStaminaTime;
const STAMINA_COST_JUMP = 1.5;
const SPRINT_WEAPON_RETRACT = 25.0f;
const RUN_WEAPON_RETRACT = 20.0f;

var float			m_flDispositionHeightAdjust;

var float			LastWalkBob;				// for first person footstepping. See Tick()
var bool			bDoFirstPersonFootStep;		//

var name			m_szOldState;
var Vector			OutCornerPosition;			// GBX:naj - Used to pop the pawn out from a corner when leaning out to fire.
var Vector			LastCornerPosition;			// GBX:naj - Used to pop the pawn back to a corner location after leaning out to fire.
var Vector			CornerLocalX, CornerLocalY;	// GBX:naj - Local x,y axes for popping pawn's location

var float			MeleeDamage;
var float			SkirmishEnemyMeleeDamage;

// GBX:RSC - These values are used for the player dying sounds
var bool	bPlayPlayerDyingSounds;
var float	fLastTimeDyingSoundPlayed;
var float	fBulletPassByDelay;
var float	fBulletBodyDelay;
var float	fPainDeathDelay;

var Cue		BulletPassByCue;
var Cue		BulletBodyCue;

// GBX:naj - These values determine the maximum possible aim-error a shooter can have
var float			PawnAimError_Standing;
var float			PawnAimError_AimedHip;
var float			PawnAimError_Walking;
var float			PawnAimError_Running;
var float			PawnAimError_Sprinting;

var const float		STAMINAREFRESHDELAY;
var const float		CornerFireXOffsetLeftCrouched;
var const float		CornerFireYOffsetLeftCrouched;
var const float		CornerFireXOffsetRightCrouched;
var const float		CornerFireYOffsetRightCrouched;
var const float		CornerFireXOffsetLeftStanding;
var const float		CornerFireYOffsetLeftStanding;
var const float		CornerFireXOffsetRightStanding;
var const float		CornerFireYOffsetRightStanding;

var const float		CornerFireXOffsetLeftCrouchedUrban;
var const float		CornerFireYOffsetLeftCrouchedUrban;
var const float		CornerFireXOffsetRightCrouchedUrban;
var const float		CornerFireYOffsetRightCrouchedUrban;
var const float		CornerFireXOffsetLeftStandingUrban;
var const float		CornerFireYOffsetLeftStandingUrban;
var const float		CornerFireXOffsetRightStandingUrban;
var const float		CornerFireYOffsetRightStandingUrban;

var const float		CornerTestXOffsetLeftStandingUrban;
var const float		CornerTestYOffsetLeftStandingUrban;
var const float		CornerTestXOffsetRightStandingUrban;
var const float		CornerTestYOffsetRightStandingUrban;

var const float		CornerDismountXOffsetLeftStandingToStanding;
var const float		CornerDismountYOffsetLeftStandingToStanding;
var const float		CornerDismountXOffsetRightStandingToStanding;
var const float		CornerDismountYOffsetRightStandingToStanding;
var const float		CornerDismountXOffsetLeftCrouchedToCrouched;
var const float		CornerDismountYOffsetLeftCrouchedToCrouched;
var const float		CornerDismountXOffsetRightCrouchedToCrouched;
var const float		CornerDismountYOffsetRightCrouchedToCrouched;
var const float		CornerDismountXOffsetLeftStandingToCrouched;
var const float		CornerDismountYOffsetLeftStandingToCrouched;
var const float		CornerDismountXOffsetRightStandingToCrouched;
var const float		CornerDismountYOffsetRightStandingToCrouched;
var const float		CornerDismountXOffsetLeftCrouchedToStanding;
var const float		CornerDismountYOffsetLeftCrouchedToStanding;
var const float		CornerDismountXOffsetRightCrouchedToStanding;
var const float		CornerDismountYOffsetRightCrouchedToStanding;

var const float		CornerDismountXOffsetLeftStandingToStandingUrban;
var const float		CornerDismountYOffsetLeftStandingToStandingUrban;
var const float		CornerDismountXOffsetRightStandingToStandingUrban;
var const float		CornerDismountYOffsetRightStandingToStandingUrban;
var const float		CornerDismountXOffsetLeftCrouchedToCrouchedUrban;
var const float		CornerDismountYOffsetLeftCrouchedToCrouchedUrban;
var const float		CornerDismountXOffsetRightCrouchedToCrouchedUrban;
var const float		CornerDismountYOffsetRightCrouchedToCrouchedUrban;
var const float		CornerDismountXOffsetLeftStandingToCrouchedUrban;
var const float		CornerDismountYOffsetLeftStandingToCrouchedUrban;
var const float		CornerDismountXOffsetRightStandingToCrouchedUrban;
var const float		CornerDismountYOffsetRightStandingToCrouchedUrban;
var const float		CornerDismountXOffsetLeftCrouchedToStandingUrban;
var const float		CornerDismountYOffsetLeftCrouchedToStandingUrban;
var const float		CornerDismountXOffsetRightCrouchedToStandingUrban;
var const float		CornerDismountYOffsetRightCrouchedToStandingUrban;

var const float		IsCoveredThreshold;

// GBX:PAD: These are going to be used to stash off information for the HUD that will prevent us from having to calculate
// every frame, and can instead calculate at intervals using cached values in between.
const WGPAWN_HUD_CALC_INTERVAL = 0.06;
var float						m_flNextHudCalc;

var float		m_flUnitXPos[3];
var float		m_flUnitYPos[3];
var float		m_flUnitDirXPos[3];
var float		m_flUnitDirYPos[3];
var float		m_nUnitDirAngle[3];

var float		m_flJumpMeterTime;

var Texture		m_aModGrid;

var Color		m_aHeadHandEnable;

const WGPAWN_GROUP_TALK_DELAY = 2.0f;		// Delay before another member of the group will talk
const WGPAWN_SOLO_TALK_DELAY = 30.0f;		// Delay before this particular pawn will try to talk again
var float		m_flNextTalkTime;

const WGPAWN_LIMP_THRESHOLD = 50;
const WGPAWN_JUMP_METER_TIME = 1.0f;

const JUMP_ENDURANCE_MIN = 0.30f;
const JUMP_ENDURANCE_FACTOR = 0.15f;
const JUMP_ENDURANCE_RECOVERY = 0.05f;

const WADE_WATER_DEPTH=50.0f;

var transient Emitter WaterRippleEmitter;	// Emitter for ripples spawned when walking through water
var float WaterSurfaceZ;					// Ripples that spawn while wading through water only work on properly on flat water volumes.
var bool bInWater;

var int numTimesSpokenTo;	// GBX:RSC - keep track of the number of times the player "uses" the pawn so we can throw in a special greeting for such a case.


var Texture m_LCDUnit[3];
var Texture m_LCDCircle;

native final function DrawGBXHudC(canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass);

replication
{
	reliable if (ROLE==ROLE_Authority)
		ClientTookDamage;
		
	reliable if ( bNetDirty && (ROLE==ROLE_Authority) )
		m_flSprintTimer;

	// replicated functions sent to server by owning client
	reliable if( Role<ROLE_Authority )
		ServerChangedSecondaryWeapon;
}

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	// GBX:PAD: Reduce the walk/run threshold since we're reducing the speed of things due to the limp animation playing
	GroundSpeed = GetIdealGroundSpeed();
	BaseMovementRate = GetIdealBaseMovementRate();
}

function Reset()
{
	Super.Reset();
}

/*
function GiveJob( EJobType NewJob )
{
	Job = NewJob;
}
*/

simulated function DrawUnitTile( Canvas Canvas, gbxHUD HUD, int nXPos, int nYPos, Unit aUnit )
{
	local float fReinforcingTimeScale, fReinforcingSizeScale, fTimeRemaining;

	fReinforcingSizeScale = 1.0;

	if ( Level.NetMode == NM_LISTENSERVER || Level.NetMode == NM_CLIENT )
	{
		fTimeRemaining = aUnit.GetReinforcementsEffectTimeRemaining();
		if ( fTimeRemaining > 0.0 )
		{
			// PSV: 6/17/2004 In MP games, we want to scale the unit icons on the compass when they've just reinforced.
			fReinforcingTimeScale = aUnit.GetReinforcementsEffectTimeRemaining() / aUnit.GetReinforcementsEffectDuration();
			fReinforcingSizeScale = 1.0 + ( fReinforcingTimeScale * (m_fUnitReinforcementsIconMultiplier - 1.0) );

			// PSV: 7/19/2004 Update member variable if larger
			if ( fTimeRemaining > m_fReinforcementEffectTimeRemaining )
				m_fReinforcementEffectTimeRemaining = fTimeRemaining;
		}
	}

	Canvas.SetPos( nXPos, nYPos );
	if ( !HUD.bIsSplitScreen )
	{
		switch (aUnit.UnitType)
		{
			case EUnitType.UnitType_Assault:
				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.flMinScaleX * fReinforcingSizeScale, 17 * Hud.flMinScaleY * fReinforcingSizeScale, 35, 221, 17, 17);
				break;
			case EUnitType.UnitType_Base:
				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.flMinScaleX * fReinforcingSizeScale, 17 * Hud.flMinScaleY * fReinforcingSizeScale, 35, 204, 17, 17);
				break;
			case EUnitType.UnitType_Vehicle:
				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.flMinScaleX, 17 * Hud.flMinScaleY, 35, 238, 17, 17);
				break;
		}
	}
	else
	{
		switch (aUnit.UnitType)
		{
		case EUnitType.UnitType_Assault:
			Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.flSplitScreenScale * fReinforcingSizeScale, 17 * Hud.flSplitScreenScale * fReinforcingSizeScale, 35, 221, 17, 17);
			break;
		case EUnitType.UnitType_Base:
			Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.flSplitScreenScale * fReinforcingSizeScale, 17 * Hud.flSplitScreenScale * fReinforcingSizeScale, 35, 204, 17, 17);
			break;
		case EUnitType.UnitType_Vehicle:
			Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.flSplitScreenScale, 17 * Hud.flSplitScreenScale, 35, 238, 17, 17);
			break;
		}
	}
}

simulated function DrawCompassUnit( Canvas Canvas, gbxHUD HUD, int nPass, int nCurUnitIdx )
{
	local gbxPlayerController P;
	local Unit ledUnit, tempUnit;
	local int	nUnitColorIdx, nAngle;
	local color UnitColor;
	local Vector View,x,y,z;
	local Rotator	ViewAngle, aRotation;
	local bool	fCalcAxes;
	local float cx,cy,cx2,cy2;
	local float flObjectiveDot, flRightDot, xPos, yPos, xPos2, yPos2;

	// Draw any beacons
	P = gbxPlayerController(Controller);
	if (P==None)
		return;

	ledUnit = P.GetPlayerLedUnit();
	if (ledUnit==None)
		return;

	tempUnit = ledUnit.SubUnits[ nCurUnitIdx ];
	if (tempUnit==None)
		return;

	if (tempUnit.NumMembers == 0)
		return;
		
	nUnitColorIdx = tempUnit.GetUnitEffectiveness();
	if (nUnitColorIdx == 2)
		UnitColor = class'Canvas'.Static.MakeColor( 107, 147, 28, 255 );
	else if (nUnitColorIdx == 1)
		UnitColor = class'Canvas'.Static.MakeColor( 193, 188, 44, 255 );
	else
		UnitColor = class'Canvas'.Static.MakeColor( 223, 95, 28 );
				
	if (tempUnit.IsAttachedToSuperUnit())
	{
		switch (tempUnit.bUnitID)
		{
			case 1:
				if (nCurUnitIdx == P.iAddresseeUnit)
				{
					Canvas.SetDrawColor(228,220,197,255);
					if ( !HUD.bIsSplitScreen )
					{
						Canvas.SetPos( (43 * Hud.ScaleX) + (24.5 * Hud.flMinScaleX), (346 * Hud.ScaleY) + (24.5 * Hud.flMinScaleY) );
						Canvas.DrawTile(material't_interface_mb.hud.interface_comp',21 * Hud.flMinScaleX, 21 * Hud.flMinScaleY, 57, 187, 21, 21);
					}
					else
					{
						Canvas.SetPos( (43 * Hud.ScaleX) + (24.5 * Hud.flSplitScreenScale), (300 * Hud.ScaleY) + (24.5 * Hud.flSplitScreenScale) );
						Canvas.DrawTile(material't_interface_mb.hud.interface_comp',21 * Hud.flSplitScreenScale, 21 * Hud.flSplitScreenScale, 57, 187, 21, 21);
					}
				}
				Canvas.SetDrawColor(UnitColor.R, UnitColor.G, UnitColor.B);
//				Canvas.SetPos( (43 * Hud.ScaleX) + (29.5 * Hud.flMinScaleX), (346 * Hud.ScaleY) + (29.5 * Hud.flMinScaleY) );
//				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.ScaleX, 17 * Hud.ScaleY, 159, 66, 17, 17);
				if ( !HUD.bIsSplitScreen )
					DrawUnitTile( Canvas, HUD, (43 * Hud.ScaleX) + (27 * Hud.flMinScaleX), (346 * Hud.ScaleY) + (27 * Hud.flMinScaleY), tempUnit );
				else
					DrawUnitTile( Canvas, HUD, (43 * Hud.ScaleX) + (27 * Hud.flSplitScreenScale), (300 * Hud.ScaleY) + (27 * Hud.flSplitScreenScale), tempUnit );
				break;
			case 2:
				if (nCurUnitIdx == P.iAddresseeUnit)
				{
					Canvas.SetDrawColor(228,220,197,255);
					if ( !HUD.bIsSplitScreen )
					{
						Canvas.SetPos( (43 * Hud.ScaleX) + (24.5 * Hud.flMinScaleX), (346 * Hud.ScaleY) + (46.5 * Hud.flMinScaleY) );
						Canvas.DrawTile(material't_interface_mb.hud.interface_comp',21 * Hud.flMinScaleX, 21 * Hud.flMinScaleY, 57, 187, 21, 21);
					}
					else
					{
						Canvas.SetPos( (43 * Hud.ScaleX) + (24.5 * Hud.flSplitScreenScale), (300 * Hud.ScaleY) + (46.5 * Hud.flSplitScreenScale) );
						Canvas.DrawTile(material't_interface_mb.hud.interface_comp',21 * Hud.flSplitScreenScale, 21 * Hud.flSplitScreenScale, 57, 187, 21, 21);
					}
				}
				Canvas.SetDrawColor(UnitColor.R, UnitColor.G, UnitColor.B);
//				Canvas.SetPos( (43 * Hud.ScaleX) + (29.5 * Hud.flMinScaleX), (346 * Hud.ScaleY) + (51.5 * Hud.flMinScaleY) );
//				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.ScaleX, 17 * Hud.ScaleY, 159, 100, 17, 17);
				if ( !HUD.bIsSplitScreen )
					DrawUnitTile( Canvas, HUD, (43 * Hud.ScaleX) + (27 * Hud.flMinScaleX), (346 * Hud.ScaleY) + (49 * Hud.flMinScaleY), tempUnit );
				else
					DrawUnitTile( Canvas, HUD, (43 * Hud.ScaleX) + (27 * Hud.flSplitScreenScale), (300 * Hud.ScaleY) + (49 * Hud.flSplitScreenScale), tempUnit );
				break;
		}
	}
	else
	{
		if ((m_flNextHudCalc < Level.TimeSeconds) || (tempUnit.bUnitID == 0) || !HUD.bOptimizedCompass)
		{
			if (!fCalcAxes)
			{
//				ViewAngle = GetViewRotation();
				ViewAngle.Yaw = HUD.m_nCompassYaw;
				ViewAngle.Pitch = 0;
				GetAxes(ViewAngle, X, Y, Z);
				fCalcAxes = true;
			}

			if ((gbxSVehicle(Base) != None) && (tempUnit.UnitType == EUnitType.UnitType_Vehicle))
			{
				View = X;
			}
			else
			{
				View = tempUnit.GetUnitCentroid() - Location;
				View.Z = 0;
			}
			flObjectiveDot = Normal(View) Dot X;
			flRightDot = Normal(View) Dot Y;

			cx = 40 * flRightDot;
			cy = 40 * -flObjectiveDot;

			nAngle = 65536/6.283 * atan( flObjectiveDot, flRightDot );
			nAngle = (49150 + nAngle) & 0xffff;

			xPos = 36 + cx;
			yPos = 37 + cy;

			if (tempUnit.bUnitID > 0)
			{
				m_flUnitXPos[ tempUnit.bUnitID - 1 ] = xPos;
				m_flUnitYPos[ tempUnit.bUnitID - 1 ] = yPos;
			}
		}
		else
		{
			if (tempUnit.bUnitID > 0)
			{
				xPos = m_flUnitXPos[ tempUnit.bUnitID - 1 ];
				yPos = m_flUnitYPos[ tempUnit.bUnitID - 1 ];
			}
		}

		if (tempUnit.Leader != None && !HUD.bIsSplitScreen)
		{
			xPos2 = xPos + 2.5;
			yPos2 = yPos + 2.5;
			
			if ((m_flNextHudCalc < Level.TimeSeconds) || (tempUnit.bUnitID == 0) || !HUD.bOptimizedCompass)
			{
				aRotation.Yaw = tempUnit.Leader.Rotation.Yaw;
				aRotation.Roll = 0;
				aRotation.Pitch = 0;
				flObjectiveDot = Vector(aRotation) Dot X;
				flRightDot = Vector(aRotation) Dot Y;

				if (nCurUnitIdx == P.iAddresseeUnit)
				{
					cx2 = 10.75 * flRightDot;
					cy2 = 10.75 * -flObjectiveDot;
				}
				else
				{
					cx2 = 8.5 * flRightDot;
					cy2 = 8.5 * -flObjectiveDot;
				}

				nAngle = 65536/6.283 * atan( flObjectiveDot, -flRightDot );
				nAngle = (49150 + nAngle) & 0xffff;

				xPos2 = xPos2 + cx2 + 3.4;
				yPos2 = yPos2 + cy2 + 4.4;

				if (tempUnit.bUnitID > 0)
				{
					m_flUnitDirXPos[ tempUnit.bUnitID - 1 ] = xPos2;
					m_flUnitDirYPos[ tempUnit.bUnitID - 1 ] = yPos2;
					m_nUnitDirAngle[ tempUnit.bUnitID - 1 ] = nAngle;
				}
			}
			else
			{
				if (tempUnit.bUnitID > 0)
				{
					xPos2 = m_flUnitDirXPos[ tempUnit.bUnitID - 1 ];
					yPos2 = m_flUnitDirYPos[ tempUnit.bUnitID - 1 ];
					nAngle = m_nUnitDirAngle[ tempUnit.bUnitID - 1 ];
				}
			}

			if (nCurUnitIdx == P.iAddresseeUnit)
			{
				Canvas.SetDrawColor(228,220,197,255);
			}
			else
			{
				Canvas.DrawColor = UnitColor;
			}
			aRotation.Yaw = nAngle;

			//////////////////////////////////////////////
			// Draw triangle in direction of unit on ring
			/////////////////////////////////////////////
			if ( !HUD.bIsSplitScreen )
			{
				Canvas.SetPos((43 * Hud.ScaleX) + (xPos2 * Hud.flMinScaleX), (346 * Hud.ScaleY) + (yPos2 * Hud.flMinScaleY));
				Canvas.DrawTileRotated(material't_interface_mb.hud.interface_comp',9 * Hud.flMinScaleX, 7 * Hud.flMinScaleY, 105, 178, 9, 7, (43 * Hud.ScaleX) + ((xPos2 + 4.4) * Hud.flMinScaleX), (346 * Hud.ScaleY) + ((yPos2 + 3.4) * Hud.flMinScaleY), aRotation);
			}
			else
			{
				Canvas.SetPos((43 * Hud.ScaleX) + (xPos2 * Hud.flSplitScreenScale), (300 * Hud.ScaleY) + (yPos2 * Hud.flSplitScreenScale));
				Canvas.DrawTileRotated(material't_interface_mb.hud.interface_comp',9 * Hud.flSplitScreenScale, 7 * Hud.flSplitScreenScale, 105, 178, 9, 7, (43 * Hud.ScaleX) + ((xPos2 + 4.4) * Hud.flSplitScreenScale), (346 * Hud.ScaleY) + ((yPos2 + 3.4) * Hud.flSplitScreenScale), aRotation);
			}
		}
		
		if (nCurUnitIdx == P.iAddresseeUnit)
		{
			Canvas.SetDrawColor(228,220,197,255);
			if ( !HUD.bIsSplitScreen )
			{
				Canvas.SetPos((43 * Hud.ScaleX) + (xPos * Hud.flMinScaleX), (346 * Hud.ScaleY) + (yPos * Hud.flMinScaleY));
				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',21 * Hud.flMinScaleX, 21 * Hud.flMinScaleY, 57, 187, 21, 21);
			}
			else
			{
				Canvas.SetPos((43 * Hud.ScaleX) + (xPos * Hud.flSplitScreenScale), (300 * Hud.ScaleY) + (yPos * Hud.flSplitScreenScale));
				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',21 * Hud.flSplitScreenScale, 21 * Hud.flSplitScreenScale, 57, 187, 21, 21);
			}
		}
		Canvas.DrawColor = UnitColor;
		
		xPos += 2.5;
		yPos += 2.5;

		if ( !HUD.bIsSplitScreen )
            DrawUnitTile( Canvas, HUD, (43.0f * Hud.ScaleX) + (xPos * Hud.flMinScaleX), (346.0f * Hud.ScaleY) + (yPos * Hud.flMinScaleY), tempUnit );
		else
			DrawUnitTile( Canvas, HUD, (43.0f * Hud.ScaleX) + (xPos * Hud.flSplitScreenScale), (300.0f * Hud.ScaleY) + (yPos * Hud.flSplitScreenScale), tempUnit );
/*		
		switch (tempUnit.bUnitID)
		{
			case 1:
				Canvas.SetPos(xPos * Hud.ScaleX, yPos * Hud.ScaleY);
				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.ScaleX, 17 * Hud.ScaleY, 159, 66, 17, 17);
				break;
			case 2:
				Canvas.SetPos(xPos * Hud.ScaleX, yPos * Hud.ScaleY);
				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.ScaleX, 17 * Hud.ScaleY, 159, 83, 17, 17);
				break;
			case 3:
				Canvas.SetPos(xPos * Hud.ScaleX, yPos * Hud.ScaleY);
				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.ScaleX, 17 * Hud.ScaleY, 159, 100, 17, 17);
				break;
		}
*/
	}
}

simulated function DrawGBXHud( canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass )
{
	// Draw LCD Info
	local gbxPlayerController P;
	local Unit ledUnit;

	DrawGBXHudC( Canvas, Hud, Fonts, nPass );
	
	if (nPass == 0)
	{
		P = gbxPlayerController(Controller);
		if (P==None)
			return;

		ledUnit = P.GetAddresseeUnit();
		if(ledUnit != None)
		{
			if (ledUnit.UnitType < UnitType_None)
			{
				Canvas.DrawLCDIcon(1, m_LCDUnit[ledUnit.UnitType], 4, 3);
				if (ledUnit.IsAttachedToSuperUnit())
					Canvas.DrawLCDIcon(1, m_LCDCircle, 0, 0);
			}				 
			Canvas.SetLCDFontSize(11);
			Canvas.DrawLCDText(1, ledUnit.GetUnitTypeName(), 43, 0);
			if (Level.NetMode == NM_Standalone && ledUnit.Leader != None)
			{
				Canvas.SetLCDFontSize(8);
				Canvas.DrawLCDText(1, ledUnit.Leader.CharacterName, 50, 20);
			}
						
			Canvas.ResetLCDFontSize();
		}
	}
}

simulated function DrawSelfForGBXHud( canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass )
{
	DrawSelfForGBXHudC( Canvas, Hud, Fonts, nPass );
}

/*
// Allow each class to draw something to the hud if needed
simulated function DrawGBXHud(canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass)
{
	local gbxPlayerController P;
//	local float	flStaminaPct;
	local Unit ledUnit;
	local int	nCurUnitIdx;
	local string s;
	local Font oldFont;
	local float XL, YL;
	local float reinforcePercentage;

	// Draw any beacons
	P = gbxPlayerController(Controller);
	if (P==None)
		return;

	Canvas.SetDrawColor(255,255,255);

	if (nPass == 0)
	{
		if (Health < 30)
			Canvas.SetDrawColor(185, 48, 38);
		else if (Health < 50)
			Canvas.SetDrawColor(231,144,30);
		else if (Health < 80)
			Canvas.SetDrawColor(144,231,30);
		else
			Canvas.SetDrawColor(21,217,11);
		
		if ( !HUD.bIsSplitScreen )
		{
			Canvas.SetPos((43 * Hud.flMinScaleX) + (44 * Hud.ScaleX), (346 * Hud.ScaleY) + (22 * Hud.flMinScaleY));
			if (bIsCrouched)
				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',25 * Hud.flMinScaleX,46 * Hud.flMinScaleY,167,129,25,48);
			else
				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',25 * Hud.flMinScaleX,46 * Hud.flMinScaleY,142,129,25,48);
		}
		else
		{
			Canvas.SetPos((43 * Hud.flSplitScreenScale) + (44 * Hud.ScaleX), (300 * Hud.ScaleY) + (22 * Hud.flSplitScreenScale));
			if (bIsCrouched)
				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',25 * Hud.flSplitScreenScale,46 * Hud.flSplitScreenScale,167,129,25,48);
			else
				Canvas.DrawTile(material't_interface_mb.hud.interface_comp',25 * Hud.flSplitScreenScale,46 * Hud.flSplitScreenScale,142,129,25,48);
		}
		
		Canvas.SetDrawColor(0, 0, 0, 102);

		if ( !HUD.bIsSplitScreen )
		{
			Canvas.SetPos( (43 * Hud.ScaleX) + (26.5 * Hud.flMinScaleX), (345.5 * Hud.ScaleY) + (27 * Hud.flMinScaleY) );
			Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.flMinScaleX, 17 * Hud.flMinScaleY, 35, 187, 17, 17);
			Canvas.SetPos( (43 * Hud.ScaleX) + (26.5 * Hud.flMinScaleX), (345.5 * Hud.ScaleY) + (49 * Hud.flMinScaleY) );
			Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.flMinScaleX, 17 * Hud.flMinScaleY, 35, 187, 17, 17);
		}
		else
		{
			Canvas.SetPos( (43 * Hud.ScaleX) + (26.5 * Hud.flSplitScreenScale), (299.5 * Hud.ScaleY) + (27 * Hud.flSplitScreenScale) );
			Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.flSplitScreenScale, 17 * Hud.flSplitScreenScale, 35, 187, 17, 17);
			Canvas.SetPos( (43 * Hud.ScaleX) + (26.5 * Hud.flSplitScreenScale), (299.5 * Hud.ScaleY) + (49 * Hud.flSplitScreenScale) );
			Canvas.DrawTile(material't_interface_mb.hud.interface_comp',17 * Hud.flSplitScreenScale, 17 * Hud.flSplitScreenScale, 35, 187, 17, 17);
		}

		Canvas.SetDrawColor(228,220,197);
		ledUnit = P.GetPlayerLedUnit();

		if( (ledUnit != None) && (ledUnit.NumSubUnits > 0) )
		{
			nCurUnitIdx = 0;
			do
			{
				if (nCurUnitIdx != P.iAddresseeUnit)
				{
					DrawCompassUnit( Canvas, HUD, nPass, nCurUnitIdx );
				}

				nCurUnitIdx++;
			}
			until (nCurUnitIdx >= ledUnit.NumSubUnits);

			// Do this so that the active unit is always on top of all the others.
			DrawCompassUnit( Canvas, HUD, nPass, P.iAddresseeUnit );
		}
		if (m_flNextHudCalc < Level.TimeSeconds)
		{
			m_flNextHudCalc = Level.TimeSeconds + WGPAWN_HUD_CALC_INTERVAL;
		}
	}
	else
	{
		// PSV: 7/16/2004 Experiment with drawing the MP reinforcement count next to player icon
		if ( Level.NetMode == NM_LISTENSERVER || Level.NetMode == NM_CLIENT )
		{
			if ( Hud.PlayerOwner.Pawn != None ) 
			{
				oldFont = Canvas.Font;
				Canvas.Font = Hud.WargameFontNumbers;

				if ( gbxPawn(Hud.PlayerOwner.Pawn).MyUnit != None )
					reinforcePercentage = m_fReinforcementEffectTimeRemaining / gbxPawn(Hud.PlayerOwner.Pawn).MyUnit.GetReinforcementsEffectDuration();
				else
					reinforcePercentage = 0.0;

				Canvas.SetDrawColor( 228, 220, 197, 192+(63 * reinforcePercentage) );

				s = ""$Hud.PlayerOwner.PlayerReplicationInfo.NumLives;
				Canvas.StrLen(s, XL, YL);

				if ( !HUD.bIsSplitScreen )
				{
					Canvas.SetPos( ( 180 - XL ) * Hud.ScaleX, 404* Hud.ScaleY );
					Canvas.DrawText(s,false, Hud.ScaleX, Hud.ScaleY);
				}
				else
				{
					Canvas.SetPos( ( 175 - XL ) * Hud.ScaleX, 376* Hud.ScaleY );
					Canvas.DrawText(s,false, Hud.flSplitScreenScale, Hud.flSplitScreenScale);
				}

				Canvas.Font = oldFont;

				// Background grime
				Canvas.SetDrawColor(26,20,14,51);
				if ( !HUD.bIsSplitScreen )
				{
					Canvas.SetPos( 145 * Hud.ScaleX, 411 * Hud.ScaleY );
					Canvas.DrawTile( material't_interface_mb.hud.interface_comp', 65 * Hud.flMinScaleX, 31 * Hud.flMinScaleY, 412, 205, 65, 31);
				}
				else
				{
					Canvas.SetPos( 145 * Hud.ScaleX, 387 * Hud.ScaleY );
					Canvas.DrawTile( material't_interface_mb.hud.interface_comp', 65 * Hud.flSplitScreenScale, 31 * Hud.flSplitScreenScale, 412, 205, 65, 31);
				}

				// Soldier icon
				Canvas.SetDrawColor(228, 220, 197,51+(204 * reinforcePercentage));

				if ( !HUD.bIsSplitScreen )
				{
					Canvas.SetPos( 190 * Hud.ScaleX, 415 * Hud.ScaleY );
					Canvas.DrawTile(material't_interface_mb.hud.interface_comp',0.5 * 25 * Hud.flMinScaleX,0.5 * 46 * Hud.flMinScaleY,142,129,25,48);
				}
				else
				{
					Canvas.SetPos( 185 * Hud.ScaleX, 391 * Hud.ScaleY );
					Canvas.DrawTile(material't_interface_mb.hud.interface_comp',0.5 * 25 * Hud.flSplitScreenScale,0.5 * 46 * Hud.flSplitScreenScale,142,129,25,48);
				}
			}
			else
			{
				Log( self$ " WargamePawn::DrawGbxHUD() Hud.PlayerOwner.Pawn == None!", 'PSV');
			}
		}
	}
}
*/

// DrawBeacon allows us to screen for certain becaons
simulated function DrawBeacon(gbxBeacons B, Canvas C, gbxHud H,  float X, float Y)
{
	B.DrawBeacon(Self,C,H,X,Y);
}


function Died(Controller Killer, class<DamageType> damageType, vector HitLocation)
{
	Super.Died(Killer, damageType, HitLocation);

	// We died while on a turret.  Let make sure we completely dismount it
	if (bIsManningTurret)
		CompleteTurretDismount();
}

function PlayDyingSound()
{
	// only play the sound if this is a player. the ai death sounds are handled in mind
	if( self.IsA( 'gbxPlayerPawn' ) )
	{
		if( Level.NetMode == NM_Standalone )
	{
			//log( "WargamePawn::PlayDyingSound() - " $ self $ " has died.", 'RSC' );
		bPlayPlayerDyingSounds=true;
		fLastTimeDyingSoundPlayed=Level.TimeSeconds;
		BulletPassByCue = LoadSound( "IMPACTS.BULLET_PASSBY" );
		if( BulletPassByCue != None )
		{
			Self.PlayOwnedSoundCue( BulletPassByCue, SLOT_None,,,,, );
		}
		else
		{
			log( "WargamePawn::PlayDyingSound() - Could NOT Load Sound IMPACTS.BULLET_PASSBY", 'RSC' );
		}

		BulletBodyCue = LoadSound( "IMPACTS.BULLET_BODY" );
		if( BulletBodyCue != None )
		{
			Self.PlayOwnedSoundCue( BulletBodyCue, SLOT_None,,,,, );
		}
		else
		{
			log( "WargamePawn::PlayDyingSound() - Could NOT Load Sound IMPACTS.BULLET_BODY", 'RSC' );
		}

		Level.TheAISpeechManager.PlaySpeech( 
				self, 
			None,
			'Pain',
			,
			,
			0.0, 
			MyUnit, 
			1.0, 
			0.5 
		);

		Level.TheAISpeechManager.PlaySpeech( 
				self, 
			None,
			'Death',
			,
			,
			0.5, 
			MyUnit, 
			1.0, 
			0.5 
		);
	}
	else
	{
			log( "WargamePawn::PlayDyingSound() - " $ self $ " has died.", 'RSC' );
	Level.TheAISpeechManager.PlaySpeech( 
				self, 
		None,
		'Death',
		,
		,
		0.0, 
		MyUnit, 
		1.0, 
		0.5 
	);
	}
	}
	return;
}

function PlayTeleportEffect(bool bOut, bool bSound)
{
	// Removed for Bug #15974 
	// Causes the fov to change quickly over time when spawned in.
	//if ( IsHumanControlled() )
	//	PlayerController(Controller).SetFOVAngle(135);
}

function PrevSkill()
{
	if( gbxWeapon(Weapon)!=None )
		gbxWeapon(Weapon).PrevWeaponFunction();
}

function NextSkill()
{
	if( gbxWeapon(Weapon) != None )
		gbxWeapon(Weapon).NextWeaponFunction();
}

// Clean up the Influences

simulated event Destroyed()
{
	Super.Destroyed();	
	WaterRippleEmitter.Kill();		//Remove the water ripple emitter from memory
}

function CheckBob(float DeltaTime, vector Y)
{
//	if (bWeaponDrawn)
//	{
//		BobTime += 0.2 * DeltaTime;
//		WalkBob = 100.0 * Y * ZoomBob * sin(8 * BobTime);
//		return;
//	}

	Super.CheckBob(DeltaTime, Y);
}

simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	local int i, ndx, Priority;
	local byte bPlayingFull, bLooping;
	local name AnimName;
	local float AnimFrame, AnimRate;

	Super.DisplayDebug(Canvas, YL, YPos);

	Canvas.DrawColor.R = 255;
	Canvas.DrawColor.B = 0;
	Canvas.DrawColor.G = 0;
	
	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText("ANIMQUEUE CONTENTS:", false);	
	
	for( ndx = 0; ndx < AnimQueue.Length; ++ndx )
	{
		if ((AnimQueue[ ndx ].nChannel == 0) && (AnimQueue[ ndx ].bPlaying == 1))
		{
			Priority = AnimQueue[ ndx ].nPriority;
			bPlayingFull = AnimQueue[ ndx ].bPlayFull;
			bLooping = AnimQueue[ ndx ].bLoop;
			break;
		}
	}

	GetAnimParams( 0, AnimName, AnimFrame, AnimRate );
	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText( "ANIM QUEUE:", false);
	YPos += YL;
	Canvas.SetPos(4,YPos);
	Canvas.DrawText( "CUR: "$AnimName$" - FR "$AnimFrame$" ; PRI "$Priority$" FULL "$bPlayingFull$" ; LOOP "$bLooping, false);
	YPos += YL;
	Canvas.SetPos(4,YPos);	

	for( i = 0; i < AnimQueue.Length; ++i )
	{
		Canvas.DrawText( i$": "$AnimQueue[i].szAnimName$" - PRI "$AnimQueue[i].nPriority$" ; FULL "$AnimQueue[i].bPlayFull$" ; LOOP "$AnimQueue[i].bLoop, false);
		YPos += YL;
		Canvas.SetPos(4,YPos);
	}

	if ( IdleQueue.Length > 0 )
	{
		YPos += YL;
		Canvas.SetPos(4,YPos);
		Canvas.DrawText( "IDLE QUEUE:", false);
		YPos += YL;
		Canvas.SetPos(4,YPos);
		
		for( i = 0; i < IdleQueue.Length; ++i )
		{
			Canvas.DrawText( i$": "$IdleQueue[i].szAnimName$" - HASPLAYED "$IdleQueue[i].bAnimHasBeenPlayed, false);
			YPos += YL;
			Canvas.SetPos(4,YPos);
		}
	}
}


function int AdjustHitLocDamage( Pawn instigatedBy, int Damage, EHitArea aHitArea )
{
	local	int	nAdjustedDamage;	

	nAdjustedDamage = Damage;

	// Handle headshots.  Here's the rule:
	// Allow headshots iff:
	// 1) The victim is not human-controlled;
	// 2) The shooter IS human-controlled.
	//
	// Headshots are instant-kill.
	//
	// TODO optional hitbox location-based damage.
	if ( !IsHumanControlled() && instigatedBy.IsHumanControlled() )
	{
		switch (aHitArea)
		{
			case HitHead:
				nAdjustedDamage = Health;
				break;

			case HitChest:
				break;

			case HitBack:
				break;

			case HitLegs:
				break;

			case HitArms:
				break;

			case HitOther:
				break;
		}
	}

	return nAdjustedDamage;
}

function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation,
						Vector momentum, class<DamageType> damageType, optional name HitBoxName)
{
	local gbxPlayerController PC;
	local float dist;
	//local Vector DontCareVect;

//jlbxx	if (HitBoxName != '')
//jlbxx		Log(name $ ".TakeDamage(WargamePawn) - HitBoxName = " $ HitBoxName);

	if ((DrawType == DT_StaticMesh) && !fCanTakeDamage)
	{
		return;
	}

	if (!Level.m_fFriendlyFire)
	{
		// Player can always hurt himself
		if ( damageType.Name != 'DamageRunOver' && instigatedBy != Self )
		{
			if( SameTeamAs( instigatedBy ) )
			{
				// No friendly fire in multiplayer.  Only explosive friendly fire in single player, if the flag is set
				if( Level.NetMode != NM_Standalone || !damageType.Default.m_bExplosiveDamage || !bFriendlyExplosiveDamage )
				{
						PlayFlinch();
						PlayMoving();
						return;
				}
			}
		}
	}

	// If we're in tactical view and in MP, pull us out.
	if ( Level.NetMode == NM_LISTENSERVER )
	{
		if ( Controller != None )
		{
			PC = gbxPlayerController(Controller);
			if ( PC != None )
			{
				if ( PC.bInOracleCameraMP && !(PC.OracleCam.bActivating && !PC.OracleCam.bActivatingUp) )
				{
					Log("WargamePawn::TakeDamage Deactivating oracle camera since yo ass got shot!", 'PSV');
					PC.ActivateOracle();
				}
			}
		}
	}

	// Ignore the damage request if the target is mounted on a turret and the turret disapproves
	// of the shot (used to prevent snipers from killing MG42 gunners from a distance).
	if ( Turret != None && Turret.RejectDamageRequest(  instigatedBy, Self, damageType ) )
		return;

	if (bIsHalftrackRider)  // is this Pawn a passenger or MG42 gunner in a Halftrack?
	{
		// was it bullet type damage and was it an AI guy that instigated the damage?
		if ( damageType.default.m_bBulletDamage && !instigatedBy.IsHumanControlled() )
		{
			dist = VSize(instigatedBy.Location - Location);
			if (dist > HALFTRACK_AI_NO_BULLET_DAMAGE_RANGE)  // ignore damage unless AI is close enough
			{
				return;
			}
		}
	}

	// For AI pawns: when hit, stop firing whatever burst you might be in the middle of.
	if ( !IsHumanControlled() )
		StopFiringWeapon();
	
/*
	// Do location based damage for all gbxDamageTypes except DamageRunOver.
	if ( !ClassIsChildOf( damageType, class'DamageRunOver' ) && ClassIsChildOf(damageType, class 'gbxDamageType') )
	{
		m_eLastHitLoc = CalcHitAdjust(0, damageType, HitLocation, DontCareVect );
		Damage = AdjustHitLocDamage( instigatedBy, Damage, m_eLastHitLoc ); // SJP
	}
*/

	Super.TakeDamage(Damage, instigatedBy, hitlocation, momentum, damageType);

	RegisterDamageWithProtectionTimer();

	PlayFlinch();
	PlayMoving();

	UpdateGroundSpeed();
}

simulated function ClientTookDamage( Vector hitdir, Pawn instigatedBy )
{
	local gbxPlayerController PC;

	PC = gbxPlayerController(Controller);
	
	if (PC != None)
	{	
		// PSV: 5/26/2004 If we're in tactical view and in MP, pull us out.
		if ( Level.NetMode == NM_CLIENT )
		{
			if ( PC.bInOracleCameraMP && !(PC.OracleCam.bActivating && !PC.OracleCam.bActivatingUp) )
			{
				// Not no mo' you aint sucka!
				Log("WargamePawn::ClientTookDamage Deactivating oracle camera since yo ass got shot!", 'PSV');
				PC.ActivateOracle();
			}
		}
	}
}

// Lame attempt at locational damage.  Calculates the rotational adjustments based on where you are hit and the % of the full
// damage you receive.
function EHitArea CalcHitAdjust(int DamagePct, class<DamageType> damageType, vector HitLoc, out vector KickAdjust)
{
	local vector X,Y,Z, HitVec, HitVec2D;
	local float dotx, doty;
	local EHitArea	aHitSpot;

	GetAxes(Rotation,X,Y,Z);
	X.Z = 0;
	HitVec = Normal(HitLoc - Location);
	HitVec2D= HitVec;
	HitVec2D.Z = 0;

	dotx = HitVec2D dot X;
	doty = HitVec dot Y;

	aHitSpot = HitOther;

	// Check for an upper body shot

	if ( HitLoc.Z > ((Location.Z + CollisionHeight) - (0.40 * CollisionHeight)) )
	{
		if (dotx> 0.31) 	// Front side of body
		{
			KickAdjust.Z = (damageType.default.DamageKick.Z * DamagePct) * 2;
		}
		else if (dotx < -0.31)	// Back side of body
		{
			KickAdjust.Z = (damageType.default.DamageKick.Z * DamagePct) * -2;
		}
		else
			KickAdjust.Z = 0;
		aHitSpot = HitHead;
	}
	else if ( HitLoc.Z > (Location.Z + (0.3 * CollisionHeight)) )
	{
		if (dotx> 0.31) 	// Front side of body
		{
			KickAdjust.Z = damageType.default.DamageKick.Z * DamagePct;
			aHitSpot = HitChest;
		}
		else if (dotx < -0.31)	// Back side of body
		{
			KickAdjust.Z = (damageType.default.DamageKick.Z * DamagePct) * -1;
			aHitSpot = HitBack;
		}
		else
		{
			KickAdjust.Z = 0;
			aHitSpot = HitArms;
		}
	}
	else	// Lower shot
	{
		if (dotx> 0.31) 	// Front side of body
		{
			KickAdjust.Z = (damageType.default.DamageKick.Z * DamagePct) * -1;
		}
		else if (dotx < -0.31)
		{
			KickAdjust.Z = damageType.default.DamageKick.Z * DamagePct;
		}
		else
			KickAdjust.Z = 0;
		aHitSpot = HitLegs;
	}

	// Process Left/Right

	if (doty > 0.0)
	{
		KickAdjust.X = damageType.default.DamageKick.X;
	}
	else
	{
		KickAdjust.X = (damageType.default.DamageKick.X)*-1;
	}

	KickADjust.Y = 0;	// Never roll

	return aHitSpot;
}

//-----------------------------------------------------------------------------
// Animation Notify functions
simulated function FootStepping(int side, optional bool bAllowFirstPerson)
{
	
//	local int Index;
	local IImpactManager ImpactMgr;
	local Material FloorMat;
	local Vector HitLoc, HitNormal;

	local float WaterDepth;
	local Actor HitActor;

	//Make sure we skip this function if the pawn is dying
	// Handle first person stepping in the Tick, so we can better match the step to the weapon bob
	if(IsDead() || GetStateName()=='Dying' || ( IsFirstPerson() && !bAllowFirstPerson ) )
		return;

	// First get the floor material.
	bTraceWater = true;
	HitActor = Trace( HitLoc, HitNormal, Location - (CollisionHeight+20)*Vect(0,0,1), Location + CollisionHeight*vect(0,0,1), true,, FloorMat );
	bTraceWater = false;

	if( HitActor!=None && HitActor.IsA('WaterVolume') )
	{

		if(WaterRippleEmitter==None)
		{
			log( "Level.bIsAtNight=" $ Level.bIsAtNight, 'RSC' );
			if( Level.bIsAtNight )
				WaterRippleEmitter=Spawn(class'gbxEffects.WaterRippleNight',,,Location,rot(16384,0,0));
			else
			WaterRippleEmitter=Spawn(class'gbxEffects.WaterRipple',,,Location,rot(16384,0,0));
		}

		WaterRippleEmitter.Emitters[0].UnSuspendSpawning();
		WaterRippleEmitter.SetLocation(HitLoc);
		WaterSurfaceZ = HitLoc.z;
		bInWater = true;

		WaterDepth = VSize( (Location - CollisionHeight*vect(0,0,1)) - HitLoc );			

		if( Level.bIsAtNight )
			Spawn(class'gbxEffects.WaterSplashSmallNight',,,HitLoc,rot(16384,0,0));	
		else
		Spawn(class'gbxEffects.WaterSplashSmall',,,HitLoc,rot(16384,0,0));			

		if( WaterDepth < WADE_WATER_DEPTH )
		{				
			HandleCueLoadAndPlay( StepWaterCueName, StepWaterCue, StepWaterCueName_ST, StepWaterCue_ST );
		}
		else
		{
			HandleCueLoadAndPlay( WadeWaterCueName, WadeWaterCue, WadeWaterCueName_ST, WadeWaterCue_ST );
		}

	}
	else
	{
		if(WaterRippleEmitter != None)
			WaterRippleEmitter.Emitters[0].SuspendSpawning();
		
		bInWater = false;

		// GBX:naj - modified 5/30/03 - Let the ImpactManager handle the footstep sounds.
		if(!IsA('InfantryGerman'))
		{
			ImpactMgr = class'ImpactManager'.static.GetInstance( Level.Outer, self );
			if (ImpactMgr != None)
			{
				ImpactMgr.HandleFootStep( FloorMat, Self );
			}
		}
	}
}

//-----------------------------------------------------------------------------
// Animation Notify functions
simulated function FootTurnImpact(int side)
{
//	local int Index;
	local IImpactManager ImpactMgr;
	local Material FloorMat;
	local Vector HitLoc, HitNormal;
	local float WaterDepth;
	local Actor HitActor;

	//Make sure we skip this function if the pawn is dying
	if(IsDead() || GetStateName()=='Dying')
		return;

	// First get the floor material.
	bTraceWater = true;
	HitActor = Trace( HitLoc, HitNormal, Location - (CollisionHeight+20)*Vect(0,0,1), Location + CollisionHeight*vect(0,0,1), true,, FloorMat );
	bTraceWater = false;



	if(HitActor!=None && HitActor.IsA('WaterVolume') )
	{

		if(WaterRippleEmitter==None)
		{
			log( "Level.bIsAtNight=" $ Level.bIsAtNight, 'RSC' );
			if( Level.bIsAtNight )
				WaterRippleEmitter=Spawn(class'gbxEffects.WaterRippleNight',,,Location,rot(16384,0,0));
			else
			WaterRippleEmitter=Spawn(class'gbxEffects.WaterRipple',,,Location,rot(16384,0,0));
		}

		WaterRippleEmitter.Emitters[0].UnSuspendSpawning();
		WaterRippleEmitter.SetLocation(HitLoc);
		WaterSurfaceZ = HitLoc.z;
		bInWater = true;

		WaterDepth = VSize( (Location - CollisionHeight*vect(0,0,1)) - HitLoc );

		if( Level.bIsAtNight )
			Spawn(class'gbxEffects.WaterSplashSmallNight',,,HitLoc,rot(16384,0,0));
		else
		Spawn(class'gbxEffects.WaterSplashSmall',,,HitLoc,rot(16384,0,0));

		if( WaterDepth < WADE_WATER_DEPTH )
		{
			HandleCueLoadAndPlay( StepWaterCueName, StepWaterCue, StepWaterCueName_ST, StepWaterCue_ST );
		}
		else
		{
			HandleCueLoadAndPlay( WadeWaterCueName, WadeWaterCue, WadeWaterCueName_ST, WadeWaterCue_ST );
		}

	}
	else
	{
		if(WaterRippleEmitter != None)
			WaterRippleEmitter.Emitters[0].SuspendSpawning();

		bInWater = false;

		if(!IsA('InfantryGerman'))
		{
			// GBX:naj - modified 5/30/03 - Let the ImpactManager handle the footstep sounds.
			ImpactMgr = class'ImpactManager'.static.GetInstance( Level.Outer, self );
			if (ImpactMgr != None)
			{
				ImpactMgr.HandleFootTurn( FloorMat, Self );
			}
		}
	}
}

// Notify called when ready to land (should loop)
function CheckLanding()
{
	if ( Physics == PHYS_Falling )
	{
		// stop animating, haven't landed yet
		TweenAnim('Land', 9000.0);
	}
}

//-----------------------------------------------------------------------------
// Animation functions

simulated event AnimEnd(int Channel)
{
	Super.AnimEnd( Channel );
/*
	if ( Channel == 0 )
	{
		if (m_fDispositionAnimPlaying)
		{
			m_fDispositionAnimPlaying = false;
//			m_fStartDispositionChange = false;
			PlayMoving();
		}
		PlayWaiting();
	}
	else if ( Channel == FIRINGCHANNEL )
	{
		AnimBlendToAlpha(FIRINGCHANNEL,0,0.05);
		m_fRunningTorsoAnim = false;
	}
	else if ( Channel == TAKEHITCHANNEL )
	{
		AnimBlendToAlpha(TAKEHITCHANNEL,0,0.1);
	}
	else if ( Channel == FALLINGCHANNEL )
	{
		if ( Physics != PHYS_Falling )
		{
			AnimBlendToAlpha(FALLINGCHANNEL,0,0.1);
			PlayWaiting();
		}
		else
			PlayFalling();
	}
*/
}

simulated event ChangeAnimation()
{
	if ( (Controller != None) && Controller.bControlAnimations )
		return;
	// player animation - set up new idle and moving animations
	PlayWaiting();
	PlayMoving();
}

//-----------------------------------------------------------------------------
// Player Animation functions

simulated function PlayDyingAnim(class<DamageType> DamageType, vector HitLoc)
{
	local int index;

	if (bUseCustomDeathAnim)
	{
		if (CustomDeathAnims.Length > 0)
		{
			FlushAnimQueueChannel(0,,true);

			index = Rand(CustomDeathAnims.Length);
			AddAnimToQueue(CustomDeathAnims[index], QUEUE_DEATH_PRIORITY, true, false, false, 1.0, 0.15);

			return;
		}
	}
	
	FlushAnimQueueChannel(0,,true);
	AddAnimToQueue('standing_die', QUEUE_DEATH_PRIORITY, true, false, false, 1.0, 0.15);
}

function CheckHelmetHit(class<DamageType> DamageType, int Damage)
{
}

function KnockOffHelmet()
{
}

// spawn gibs (local, not replicated)
simulated function SpawnGibs(Rotator HitRotation, class<DamageType> D)
{
/*	local Blood b;

	// FIXME - use particle system!
//	PlaySound(GibSounds[Rand(4)], SLOT_Misc, 1);

	b = Spawn(class 'Blood',,,,rot(16384,0,0));
	b.RemoteRole = ROLE_None;
*/
}

simulated function vector EyePosition()
{
/*	local vector EyePos;

	if ( bPlayedDeath )
	{
		EyePos = GetBoneCoords(EyeBone).Origin;
		if ( Level.TimeSeconds - DeathStart < 0.1 )
			EyePos = EyePos + SmoothedEyeDiff * (1 - 10*(Level.TimeSeconds-DeathStart));
		return EyePos + WalkBob;
	}
	else
*/
	return EyeHeight * vect(0,0,1) + WalkBob;
}

simulated event PlayDying(class<DamageType> DamageType, vector HitLoc)
{
	// Do most of the dying stuff (tear off, ragoll etc.)
	Super.PlayDying(DamageType, HitLoc);
	
	// GBX:BB - Make sure ripples stop spawning
	if( WaterRippleEmitter != None )
		WaterRippleEmitter.Kill();

//	SmoothedEyeDiff = EyePosition() - GetBoneCoords(EyeBone).Origin;
	//bPlayedDeath = true;
	//DeathStart = Level.TimeSeconds;

	/*
	if ( bPhysicsAnimUpdate )
	{
		bTearOff = true;
		bReplicateMovement = false;
		HitDamageType = DamageType;
		TakeHitLocation = HitLoc;
		if ( (HitDamageType != None) && (HitDamageType.default.GibModifier >= 100) )
			ChunkUp(Rotation, DamageType);
	}
	*/

	/* UWRAGDOLL
	if ( (Level.NetMode != NM_DedicatedServer) && (KPhysics != '') )
	{
		bPhysicsAnimUpdate = false;
		SetPhysics(PHYS_KarmaRagDoll);
		KAddImpulse(TearOffMomentum, TakeHitLocation);
	}
	else
	*/

	/*
		Velocity += TearOffMomentum;
		SetPhysics(PHYS_Falling);
	*/

	// If we are not in ragdoll for whatever reason, turn off gameplay animations and play a dying animation
	if ( Physics != PHYS_KarmaRagDoll )
	{
		bBlockZeroExtentTraces = false;
		bBlockNonZeroExtentTraces = false;

		AnimBlendToAlpha(FIRINGCHANNEL,0,0.1);
		m_fRunningTorsoAnim = false;
		AnimBlendToAlpha(TAKEHITCHANNEL,0,0.1);
		AnimBlendToAlpha(FALLINGCHANNEL,0,0.1);
		PlayDyingAnim(DamageType,HitLoc);
	}

	TriggerEvent(TriggerOnDeath, Controller, self);
	//GotoState('Dying');
}

function PlayHit(float Damage, Pawn InstigatedBy, vector HitLocation, class<DamageType> damageType, vector Momentum)
{
	Super.PlayHit(Damage, InstigatedBy,HitLocation, damageType,Momentum);

	if ( Health > 0 )
		return;

//	StopAnimating();
}

function PlayTakeHit(vector HitLoc, int Damage, class<DamageType> damageType)
{
	HandleCueLoadAndPlay( BulletImpactCueName, BulletImpactCue );
/*
	local vector X,Y,Z,Dir;
	local name HitAnim;
	local float MyPitch;

	Super.PlayTakeHit(HitLoc,Damage,damageType);
	CheckHelmetHit(DamageType,Damage);
	GetAxes(Rotation,X,Y,Z);

	Dir = Normal(HitLoc - Location);

	AnimBlendParams(TAKEHITCHANNEL,1);
	if ( (Dir Dot X) < 0 )
		HitAnim = 'hit_back';
	else if ( ((Dir Dot X) > 0.9) || (HitLoc.Z < Location.Z) )
		HitAnim = 'hit_chest';
	else if ( (Dir Dot Y) > 0 )
		HitAnim = 'Hit_Left';
	else
		HitAnim = 'Hit_Right';
	if ( LastHitAnim == HitAnim )
	{
		if ( HitAnim == 'Hit_Chest' )
			HitAnim = 'Hit_Back';
		else
			HitAnim = 'Hit_Chest';
	}

	LastHitAnim = HitAnim;
	if ( HasAnim(HitAnim) ) // FIXME TEMP
		SetAnimAction(HitAnim);

	if ( Level.TimeSeconds - LastPainSound < 0.3 )
		return;

	if (HitSound[0] == None)
		return;
	LastPainSound = Level.TimeSeconds;
	MyPitch = FRand() * 0.15 + 0.9;
	if ( HeadVolume.bWaterVolume )
	{
		if ( ClassIsChildOf(damageType, class'Drowned') )
			PlayOwnedSound(drown, SLOT_Pain);
		else
			PlayOwnedSound(UWHit[Rand(2)], SLOT_Pain,1.0,,,MyPitch);
		return;
	}
	else
	{
		PlaySound(HitSound[rand(4)], SLOT_Pain,1.0,,,MyPitch);
	}
*/
}

simulated function FaceRotation( rotator NewRotation, float DeltaTime )
{
	local	Rotator	PawnBodyRotation;
	local	int		DeltaRotation;

	ViewPitch = NewRotation.Pitch;

	if ( Physics == PHYS_Ladder )
		SetRotation(OnLadder.Walldir);
	else
	{
		if (PlayerController(Controller).bBehindView)
		{
			if ( (Physics == PHYS_Walking) || (Physics == PHYS_RootMotion) || (Physics == PHYS_Falling) )
				NewRotation.Pitch = 0;

			if (!FootStill)
				SetRotation(NewRotation);
			else if (FootTurning)
			{
				DeltaRotation = AngleDiff( Rotation.Yaw, NewRotation.Yaw );
				PawnBodyRotation = NewRotation;
				if (DeltaRotation < 0)
					PawnBodyRotation.Yaw = Rotation.Yaw + max( DeltaRotation, (DeltaTime * -13000));
				else
					PawnBodyRotation.Yaw = Rotation.Yaw + min( DeltaRotation, (DeltaTime * 13000));
				if (PawnBodyRotation.Yaw < 0)
					PawnBodyRotation.Yaw = 65535 + PawnBodyRotation.Yaw;
				else if (PawnBodyRotation.Yaw > 65535)
					PawnBodyRotation.Yaw = PawnBodyRotation.Yaw - 65535;
				SetRotation(PawnBodyRotation);
			}
		}
		else
		{
			Super.FaceRotation( NewRotation, DeltaTime );
		}
	}
}

/*
FIXME - blend up/down
FIXME - clamp based on rotation of bone below neck
FIXME - use head rotation for movement dir, and if start moving, turn body to face movement dir
* Animation sequence run_lookup   19  Tracktime: 36.000000 rate: 60.000000
	  First raw frame  3357  total raw frames 36  group: [None]

 * Animation sequence run_lookdown   20  Tracktime: 36.000000 rate: 60.000000
	  First raw frame  3393  total raw frames 36  group: [None]
*/
/*
simulated function FaceRotation( rotator NewRotation, float DeltaTime )
{
	local int TurnRate;
	local rotator NeckRot;

	//if ( Physics == PHYS_Ladder )
	// don't turn body

	NeckRot = GetBoneRotation('Bip01 Head');
	NeckRot.Yaw = NewRotation.Yaw;
	NeckRot.Pitch = Clamp(NewRotation.Pitch & 65535, -8192, 8192);
	SetBoneDirection( 'Bip01 Head', NeckRot );
	if ( abs(NewRotation.Yaw - Rotation.Yaw) > 8192 )
		bTurningBody = true;

	if ( bTurningBody )
	{
		TurnRate = 32768 * DeltaTime;
		if ( abs(NewRotation.Yaw - Rotation.Yaw) < TurnRate )
		{
			SetRotation(NewRotation);
			bTurningBody = false;
		}
		else
		{
			if ( abs(NewRotation.Yaw - Rotation.Yaw) > 14000 )
				TurnRate = Max(TurnRate, abs(NewRotation.Yaw - Rotation.Yaw) - 14000);
			NewRotation.Yaw = Rotation.Yaw + TurnRate;
			if ( Rotation.Yaw ClockwiseFrom NewRotation.Yaw )
				NewRotation.Yaw = NewRotation.Yaw;
			else
				NewRotation.Yaw = Rotation.Yaw - TurnRate;
			SetRotation(NewRotation);
		}
	}
}
*/

simulated event PlayFalling()
{
	local name OldAnim;
	local float frame,rate;

	GetAnimParams(0,OldAnim,frame,rate);

	if ( (OldAnim=='running_jump') || (OldAnim=='jump_in_place') )
		return;

//  GBX:PAD: It's going to be unlikely we'll really have guys "fall" in the game, so lets not risk playing any animation
//  for things like this since it just looks bad.
//	PlayJump();
}

simulated event PlayJump()
{
	BaseEyeHeight =  0.7 * Default.BaseEyeHeight;
	if (PawnAnimInfoClass != None)
	{
		if ( (Acceleration.X != 0) || (Acceleration.Y != 0) )
		{
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnRunningJumpAnim(), QUEUE_JUMP_PRIORITY, true, false, true, 1.0);
		}
		else
		{
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnJumpInPlaceAnim(), QUEUE_JUMP_PRIORITY, true, false, false, 1.0);
		}
	}

	CurrentDir = DCLICK_None;
}

//SJP: Trigger jump sound
function bool DoJump( bool bUpdating )
{
	if( Super.DoJump(bUpdating) )
	{
		//Penalize sprinting if you jump
//		if (Role == ROLE_Authority)
//		{
//			m_flSprintTimer = m_flSprintTimer - STAMINA_COST_JUMP;
//		}			
//		m_flJumpMeterTime = Level.TimeSeconds + WGPAWN_JUMP_METER_TIME;

		if (IsHumanControlled())
		{
			HandleCueLoadAndPlay( JumpCueName, JumpCue, JumpCueName_ST, JumpCue_ST );
		}

		if( gbxPlayerController(Controller) != None && gbxPlayerController(Controller).IsZoomed() )
			gbxPlayerController(Controller).ChangeView(0);
		
		m_flJumpEndurance =  m_flJumpEndurance - JUMP_ENDURANCE_FACTOR;
		if (m_flJumpEndurance < JUMP_ENDURANCE_MIN)
		{
			m_flJumpEndurance = JUMP_ENDURANCE_MIN;
		}
		
		return true;
	}

    return false;
}

function PlayLanded(float impactVel)
{
	local Pawn PlayerPawn;

	impactVel = impactVel/JumpZ;
	impactVel = 0.1 * impactVel * impactVel;
	if (!bIsCrouched )
		BaseEyeHeight = Default.BaseEyeHeight;

	log( "WargamePawn::PlayLanded() - Controller=" $ gbxPlayerController(Controller), 'RSC' );

	if ( impactVel > 0.17 )
	{
		// play the grunt sound of the player
		//HandleCueLoadAndPlay( LandGruntCueName, LandGruntCue, LandGruntCueName_ST, LandGruntCue_ST );
		PlayerPawn = gbxPawn( MyUnit.GetControllingPlayerController().Pawn );
		Level.TheAISpeechManager.PlaySpeech( 
			PlayerPawn, 
			None,
			'Jumping',
			,
			,
			0.0, 
			MyUnit, 
			1.0, 
			0.5 
		);
	}

	if ( (impactVel > 0.01)  )
	{
		if (IsHumanControlled() )
		{
			if ( !TouchingWaterVolume() )
			{
				HandleCueLoadAndPlay( LandCueName, LandCue, LandCueName_ST, LandCue_ST );
			}
			else
			{
				//HandleCueLoadAndPlay( LandWaterCueName, LandWaterCue, LandWaterCueName_ST, LandWaterCue_ST );
			}
		}
	}
}

simulated event PlayLandingAnimation(float ImpactVel)
{
	if ( (impactVel > 0.06) || IsAnimating(FALLINGCHANNEL) )
	{
		PlayWaiting();
	}
//	else if ( !IsAnimating(0) )
	else
	{
		PlayWaiting();
	}
}

/*
Animation channel FIRINGCHANNEL used for firing / combat blending
*/
simulated event StopPlayFiring()
{
	if ( bSteadyFiring )
	{
		// FIXME - smooth blend out firing
		bSteadyFiring = false;
		AnimBlendToAlpha(FIRINGCHANNEL,0,0.1);
		m_fRunningTorsoAnim = false;
		PlayWaiting();
	}
}

simulated function PlayFiring(float Rate, int FiringMode)
{
	if ( bIgnorePlayFiring )
		return;

	if (PawnAnimInfoClass != None)
	{
		if (!IsMoving())
		{
			if ( m_bCornerFiring )
				AddAnimToQueue(PawnAnimInfoClass.Static.PawnFireAnim( self ), QUEUE_FIRE_PRIORITY, false, false, false, Rate, 0.0, class'PawnAnimFireCallback');
			else
				AddAnimToQueue(PawnAnimInfoClass.Static.PawnFireAnim( self ), QUEUE_FIRE_PRIORITY, false, false, false, Rate, 0.03, class'PawnAnimFireCallback');

			if (PawnAnimInfoClass.Static.PawnHasCycleAnim( self ))
			{
				AddAnimToQueue(PawnAnimInfoClass.Static.PawnCycleAnim( self ), QUEUE_FIRE_PRIORITY, false, false, false, Rate, 0.05, class'PawnAnimHandSwitchCallback');
			}
		}
	}
	else
	{
		log(self$".PlayFiring( "$Rate$", "$FiringMode$" ) - Weapon not set",'pad');
	}
}

simulated function PlayWaiting( optional bool bSkipTween )
{
//	if (MeshAnim != None)
//	{
//		LinkSkelAnim(MeshAnim);
//	}	

	if ( KVehicle(Base) != None )
	{
		AnimateRiding();
	}
	else if ( Physics == PHYS_Swimming )
	{
		AnimateTreading();
	}
	else if ( Physics == PHYS_Flying )
	{
		AnimateFlying();
	}
	else if ( Physics == PHYS_Ladder )
	{
		AnimateStoppedOnLadder();
	}
	else if ( Physics == PHYS_Falling )
	{
		if ( !IsAnimating(FALLINGCHANNEL) )
			PlayFalling();
	}
	else if ( bIsCrouched )
	{
		if (bIsStrafing)
			AnimateCrouchStrafing();
		else
			AnimateCrouching( bSkipTween );
	}
	else if ( bIsProne )
	{
		if (bIsStrafing)
			AnimateProneMoving();
		else
			AnimateProne();
	}
	else if ( bSteadyFiring )
	{
		PlayFiring(1.0, MODE_MachineGun);
	}
	else if (!m_fRunningTorsoAnim || !m_fNoInterruptTorso)
	{
		AnimateStanding( bSkipTween );
	}
}

simulated function PlayMoving()
{
//	if (MeshAnim != None)
//	{
//		LinkSkelAnim(MeshAnim);
//	}

	if ( (Physics == PHYS_None) || ((Controller != None) && Controller.bPreparingMove) )
	{
		// bot is preparing move - not really moving
		PlayWaiting();
		return;
	}

	if ( (Physics == PHYS_Swimming) || ((Physics == PHYS_Falling) && IsPlayingSwimming() && TouchingWaterVolume()) )
	{
		AnimateSwimming();
	}
	else if ( Physics == PHYS_Ladder )
	{
		AnimateClimbing();
	}
	else if ( Physics == PHYS_Flying )
	{
		AnimateFlying();
	}
	else
	{
//		LockRootMotion( 2 );

		// In order from slow to fast:
		if ( bIsProne )
		{
			AnimateProneMoving();
		}
		else if ( bIsCrouched )
		{
			if (bIsStrafing)
				AnimateCrouchStrafing();
			else
				AnimateCrouchWalking();
		}
//		else if ( bIsCreeping )
//		{
//			if (bIsStrafing)
//				AnimateCreepStrafing();
//			else
//				AnimateCreeping();
//		}
		else if ( bIsWalking )
		{
			if (bIsStrafing)
				AnimateWalkStrafing();
			else
				AnimateWalking();
		}
		else if ( bIsSprinting )
		{
			AnimateSprinting();
		}
		else
		{
			if (bIsStrafing)
				AnimateRunStrafing();
			else
				AnimateRunning();
		}
	}
}

/* LoopIfNeeded()
play looping idle animation only if not already animating
*/
/*
simulated function LoopIfNeeded(name NewAnim, float NewRate, float BlendIn, optional int channel, optional name blendbone)
{
	local name OldAnim;
	local float frame,rate;

	GetAnimParams(0,OldAnim,frame,rate);

	// FIXME - get tween time from anim
	if (channel > 0)
	{
		AnimBlendParams(channel, 1.0, 0.0, 0.5, blendbone, false);
	}
	if ( (NewAnim != OldAnim) || (NewRate != Rate) || !IsAnimating(0) )
	{
		LoopAnim(NewAnim, NewRate, BlendIn,channel);
	}
	else
	{
		LoopAnim(NewAnim, NewRate,,channel);
	}
}
*/

//************************************************************************************
// Private animation functions

// Current assumptions
//
// all swimming and treading water anims should belong to the group SWIMMING
// all running anims should belong to the group RUNNING

simulated function bool IsPlayingSwimming()
{
	return AnimIsInGroup(0,'SWIMMING');
}

/* AnimateSwimming()
Moving through water - check acceleration for direction
*/
simulated function AnimateSwimming()
{
	MovementAnims[0] = 'Swim';
	MovementAnims[1] = 'Swim';
	MovementAnims[2] = 'Swim';
	MovementAnims[3] = 'Swim';
}

/* AnimateTreading()
Still in water
*/
simulated function AnimateTreading()
{
	MovementAnims[0] = 'Swim';
	MovementAnims[1] = 'Swim';
	MovementAnims[2] = 'Swim';
	MovementAnims[3] = 'Swim';
}

/* AnimateProneMoving()
prone and moving
*/
simulated function AnimateProneMoving()
{
	TurnLeftAnim = 'prone_creeping_left';
	TurnRightAnim = 'prone_creeping_right';

	MovementAnims[0] = 'prone_creeping_forward';
	MovementAnims[2] = 'prone_creeping_left';
	MovementAnims[1] = 'prone_creeping_back';
	MovementAnims[3] = 'prone_creeping_right';
}

/* AnimateCrouchWalking()
crouching and walking
*/
simulated function AnimateCrouchWalking()
{
	if (PawnAnimInfoClass != None)
	{
		PawnAnimInfoClass.Static.SetPawnCrouchWalkingAnim( self );			
	}
}

simulated function AnimateCrouchStrafing()
{
	if (PawnAnimInfoClass != None)
	{
		PawnAnimInfoClass.Static.SetPawnCrouchWalkingAnim( self );
	}
}

simulated function AnimateWalking()
{
	if (PawnAnimInfoClass != None)
	{
		PawnAnimInfoClass.Static.SetPawnWalkingAnim( self );
	}

	WalkingPct = Default.WalkingPct;
}

simulated function AnimateWalkStrafing()
{
	if (PawnAnimInfoClass != None)
	{
		PawnAnimInfoClass.Static.SetPawnWalkingAnim( self );
	}

	WalkingPct = Default.WalkingPct;
}

/* AnimateClimbing()
climbing
*/
simulated function AnimateClimbing()
{
	local name NewAnim;
	local int i;

	if ( (OnLadder == None) || (OnLadder.ClimbingAnimation == '') )
		NewAnim = 'Ladder_Climb';
	else
		NewAnim = OnLadder.ClimbingAnimation;
	for ( i=0; i<4; i++ )
		MovementAnims[i] = NewAnim;
	TurnLeftAnim = NewAnim;
	TurnRightAnim = NewAnim;
}

simulated function AnimateStoppedOnLadder()
{
	local name NewAnim;

	if ( (OnLadder == None) || (OnLadder.ClimbingAnimation == '') )
		NewAnim = 'Ladder_Climb';
	else
		NewAnim = OnLadder.ClimbingAnimation;
	TweenAnim(NewAnim, 1.0); // FIXME TEMP - need paused on ladder animation
}

/* AnimateFlying()
flying - not used in Wargame, so don't need real animation
*/
simulated function AnimateFlying()
{
	AnimateSwimming();
}

simulated function AnimateRiding()
{
}

simulated function AnimateStanding( optional bool bSkipTween )
{
	local float TweenTime;

	TweenTime = 0.15;

	if ( (PlayerController(Controller) != None) && PlayerController(Controller).bIsTyping )
	{
		// FIXME - play chatting animation
		return;
	}
	if (m_fDispositionAnimPlaying)
	{
		// We're in the process of standing up, so don't run this for now since it can cause an animation flash
		return;
	}

	if (PawnAnimInfoClass != None )
	{
		if ( bSkipTween || ( m_bCornerHunkered && !Weapon.IsReloading() ) )
			//|| m_bStandingBackToWall )
		{
			TweenTime = 0.0;
		}

		AddAnimToQueue(PawnAnimInfoClass.Static.PawnIdleAnim( self ), QUEUE_IDLE_PRIORITY, false, true, false, 1.0, TweenTime, class'PawnAnimRandomIdleCallback');

		if ( m_bCornerHunkered && !m_bStandingOverCorner && !m_bCornerFiring )
		{
			PawnAnimInfoClass.Static.GetHunkeredTurnAnims( self, TurnLeftAnim, TurnRightAnim );
		}
		else
		{
			switch (eWeaponAimedState)
			{
				case WAS_Relaxed:
					TurnLeftAnim = PawnAnimInfoClass.Default.TurnLeftRelaxed;
					TurnRightAnim = PawnAnimInfoClass.Default.TurnRightRelaxed;
					break;
				case WAS_CombatRelaxed:
					TurnLeftAnim = PawnAnimInfoClass.Default.TurnLeftCombatRelaxed;
					TurnRightAnim = PawnAnimInfoClass.Default.TurnRightCombatRelaxed;
					break;

				case WAS_AimedHip:
				case WAS_Sighted:
					TurnLeftAnim = PawnAnimInfoClass.Default.TurnLeftSighted;
					TurnRightAnim = PawnAnimInfoClass.Default.TurnRightSighted;
					break;
			}
		}
	}
}

simulated function AnimateCrouching( optional bool bSkipTween )
{
	local float TweenTime;

	TweenTime = 0.15;

	if (PawnAnimInfoClass != None )
	{
		if ( bSkipTween || ( m_bCornerHunkered && !Weapon.IsReloading() ) )	// Use a tween time if reloading, so that the transition back to the idle is smooth.
		{
			TweenTime = 0.0;
		}

		AddAnimToQueue(PawnAnimInfoClass.Static.PawnIdleAnim( self ), QUEUE_IDLE_PRIORITY, false, true, false, 1.0, TweenTime, class'PawnAnimRandomIdleCallback');

		PawnAnimInfoClass.Static.SetPawnCrouchWalkingAnim( self );	
	}
}

simulated function AnimateProne()
{
	//LoopIfNeeded('idle_prone_combat1',1.0,0.25);
}

simulated function AnimateSprinting()
{
	if (PawnAnimInfoClass != None)
	{
		PawnAnimInfoClass.Static.SetPawnStandingSprintAnim( self );
	}

	SprintPct = Default.SprintPct;
}

simulated function AnimateRunning()
{
	if (PawnAnimInfoClass != None)
	{
		if (!PawnAnimInfoClass.Static.SetPawnRunningAnim( self ))
		{
			PawnAnimInfoClass.Static.SetPawnRunningAnim( self );
		}
	}
}

simulated function AnimateRunStrafing()
{
	if (PawnAnimInfoClass != None)
	{
		if (!PawnAnimInfoClass.Static.SetPawnRunningAnim( self ))
		{
			PawnAnimInfoClass.Static.SetPawnRunningAnim( self );
		}
	}
}

function SetMovementPhysics()
{
	// GBX:naj - for emplacement weapons: don't change the physics until I say so.
	if ( Physics == PHYS_None )
		return;

	if ( IsDead() )
		return;
		
	if (Physics == PHYS_Falling)
		return;
	if ( PhysicsVolume.bWaterVolume )
	{
		SetPhysics(PHYS_Swimming);
	}
	else
	{
		if (bUseRootMotion)
			SetPhysics(PHYS_RootMotion);
		else
			SetPhysics(PHYS_Walking);
	}
}

// Stub events called when physics actually allows crouch to begin or end
// use these for changing the animation (if script controlled)
event EndCrouch(float HeightAdjust)
{
	//local class<PawnAnimExtra> CallbackClass;

	if ( Controller != None && ( !Level.UseMPStyleFatigue() ) )
	{
		if ( IsHumanControlled() )
			Controller.JogFatigue( FatigueJog_PostureChange_Player );
		else
			Controller.JogFatigue( FatigueJog_PostureChange_AI );
	}

	if (Health > 0)
	{
		if (IsHumanControlled())
		{
			HandleCueLoadAndPlay( StandCueName, StandCue, StandCueName_ST, StandCue_ST );
		}

		Super.EndCrouch( HeightAdjust );

		if ( !bTransitionWithoutAnim )	// Skip the transition animation if requested.
		{
			if (m_bIsCowering)
			{
				AddAnimToQueue(PawnAnimInfoClass.Static.PawnGrenadeFromCowerAnim( self ), QUEUE_CHANGEHEIGHT_PRIORITY, true, false, true, 1.5, 0.1, class'PawnAnimDispositionCallback' );
			}
			else if (!IsMoving())
			{
				if (PawnAnimInfoClass != None)
				{
					AddAnimToQueue(PawnAnimInfoClass.Static.PawnCrouchToStandAnim( self ), QUEUE_CHANGEHEIGHT_PRIORITY, true, false, true, 1.5, 0.1, class'PawnAnimDispositionCallback' );
				}
				else
				{
					//bIsTransitioning = false;
					log(self$".EndCrouch() - Weapon not set",'pad');
				}
			}
			else
			{
				StopTransitioning();
			}
		}
		else
		{
			// The transition anim has been skipped.  Reset the var.
			bTransitionWithoutAnim = false;
			//bIsTransitioning = false;
		}

//		m_fDispositionAnimPlaying = true;
		MaxDesiredSpeed = 1.0;
	}
}

event StartCrouch(float HeightAdjust)
{
	//local class<PawnAnimExtra> CallbackClass;

	if ( Controller != None && ( !Level.UseMPStyleFatigue() ) )
	{
		if ( IsHumanControlled() )
			Controller.JogFatigue( FatigueJog_PostureChange_Player );
		else
			Controller.JogFatigue( FatigueJog_PostureChange_AI );
	}

	if (IsHumanControlled() && (Level.m_bFadeScreen != 3))  // don't play crouch sounds during title card screen
	{
		HandleCueLoadAndPlay( CrouchCueName, CrouchCue, CrouchCueName_ST, CrouchCue_ST );
	}

	Super.StartCrouch( HeightAdjust );
	// GBX:PAD: Override the base behavior on this since I think the eye height is a bit off compared to the physical height
//	EyeHeight -= HeightAdjust;
//	OldZ += HeightAdjust;
//	BaseEyeHeight = FMin(0.5 * CrouchHeight, CrouchHeight - 20);

	if ( !bTransitionWithoutAnim )	// Skip the transition animation if requested.
	{
		if (m_bIsCowering)
		{
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnGrenadeToCowerAnim( self ), QUEUE_CHANGEHEIGHT_PRIORITY, true, false, true, 1.5, 0.1, class'PawnAnimDispositionCallback' );
		}
		else if (!IsMoving())
		{
			if (PawnAnimInfoClass != None)
			{
				AddAnimToQueue(PawnAnimInfoClass.Static.PawnStandToCrouchAnim( self ), QUEUE_CHANGEHEIGHT_PRIORITY, true, false, true, 1.5, 0.1, class'PawnAnimDispositionCallback' );
			}
			else
			{
				//bIsTransitioning = false;
				log(self$".StartCrouch() - Weapon not set",'pad');
			}
		}
		else
		{
			StopTransitioning();
		}
	}
	else
	{
		// The transition anim has been skipped.  Reset the var.
		bTransitionWithoutAnim = false;
		//bIsTransitioning = false;
	}

	if ( m_bStandingOverCorner )
	{
		m_bStandingOverCorner = false;
	}
	else if ( m_bStandPeeking )
	{
		m_bStandPeeking = false;
	}

//	m_fDispositionAnimPlaying = true;
	MaxDesiredSpeed = CrouchedThreshold;
}

// GBX:PAD: Added to process ending or starting the prone state
// Stub events called when physics actually allows crouch to begin or end
// use these for changing the animation (if script controlled)
event EndProne(float HeightAdjust)
{
	if (Health > 0)
	{
		Super.EndProne( HeightAdjust );
		bDoTorsoTwist=Default.bDoTorsoTwist;
		PlayAnim('up_to_stand_from_prone',1.0,0.15);
		m_fDispositionAnimPlaying = true;
		GotoState('WaitForAnim');
	}
}

event StartProne(float HeightAdjust)
{
	Super.StartProne( HeightAdjust );
	AnimBlendToAlpha(FIRINGCHANNEL, 0, 0.05);
	m_fRunningTorsoAnim = false;
	bDoTorsoTwist=false;
	StopLookAt(false, false, true);
	if (bIsCrouched)
	{
		PlayAnim('down_to_prone_from_crouch',1.0,0.15);
	}
	else
	{
		PlayAnim('down_to_prone_from_stand',1.0,0.15);
	}
	m_fDispositionAnimPlaying = true;
	GotoState('WaitForAnim');
}

function bool IsTransitioning() 
{ 
	//return bIsTransitioning; 
	return IsTrue( IsTransitioningFlag );
}


/* We're in the state of changing our height, so prevent other idles and whatnot from interrupting until we're done
*/
simulated State WaitForAnim
{
	ignores PlayWaiting, PlayMoving, PlayFiring, PlayReload, PlayMelee, PlayThrow;

	event AnimEnd(int Channel)
	{
		if (channel == 0)
		{
			GotoState('');

			m_fDispositionAnimPlaying = false;
//			m_fStartDispositionChange = false;

			//if ( !m_bDontSetMovingAnims )
			//{
			PlayWaiting();
			PlayMoving();
			//}
		}
	}

	function BeginState()
	{
	}
}

simulated function PlayReload(int ReloadMode)
{
	local gbxPawn PlayerPawn;

	if ( Weapon != None && Weapon.bDelayReloading )
		return;

	if (PawnAnimInfoClass != None)
	{
		if (IsMoving())
		{
			if (PawnAnimInfoClass.Static.PawnReloadHandSwitch( self ))
				AddAnimToQueue(PawnAnimInfoClass.Static.PawnReloadAnim( self ), QUEUE_RELOAD_PRIORITY, true, false, true, GetReloadRate(), 0.15, class'PawnAnimReloadCallback', FIRINGCHANNEL, FIRINGBLENDBONE, 1.0, 0.05, 0.95, true);
			else
				AddAnimToQueue(PawnAnimInfoClass.Static.PawnReloadAnim( self ), QUEUE_RELOAD_PRIORITY, true, false, true, GetReloadRate(), 0.15, class'PawnAnimReloadCallbackNoSwitch', FIRINGCHANNEL, FIRINGBLENDBONE, 1.0, 0.05, 0.95, true);
		}
		else
		{
			if (PawnAnimInfoClass.Static.PawnReloadHandSwitch( self ))
				AddAnimToQueue(PawnAnimInfoClass.Static.PawnReloadAnim( self ), QUEUE_RELOAD_PRIORITY, true, false, true, GetReloadRate(), 0.15, class'PawnAnimReloadCallback');
			else
				AddAnimToQueue(PawnAnimInfoClass.Static.PawnReloadAnim( self ), QUEUE_RELOAD_PRIORITY, true, false, true, GetReloadRate(), 0.15, class'PawnAnimReloadCallbackNoSwitch');
		}
	}
	else
	{
		log(self$".PlayReload( "$ReloadMode$" ) - Weapon not set",'pad');
	}

	// Shout, "Reloading!" about 1/4 of the time
	if ( FRand() <= 0.25 && !IsHumanControlled() )
	{
		PlayerPawn = gbxPawn( MyUnit.GetControllingPlayerController().Pawn );
		Level.TheAISpeechManager.PlaySpeech( 
			Self, 
			PlayerPawn,
			'Reloading',
			,
			,
			0.0, 
			MyUnit, 
			1.0, 
			0.5 
		);
	}

	// GBX:naj - added 10/15/03
	PlayWaiting();
}

simulated function PlayDeploy(int ReloadMode)
{
	if (PawnAnimInfoClass != None)
	{
		if (IsMoving())
		{
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnDeployAnim( self ), QUEUE_WEAPONSWITCH_PRIORITY, true, false, true, GetReloadRate(), 0.15, class'PawnAnimDeployCallback', FIRINGCHANNEL, FIRINGBLENDBONE, 1.0, 0.05, 0.95, true);
		}
		else
		{
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnDeployAnim( self ), QUEUE_WEAPONSWITCH_PRIORITY, true, false, true, GetReloadRate(), 0.15, class'PawnAnimDeployCallback');
		}
	}
	else
	{
		log(self$".PlayDeploy( "$ReloadMode$" ) - Weapon not set",'pad');
	}

	// GBX:naj - added 10/15/03
	PlayWaiting();
}

simulated function PlayHolster(int ReloadMode)
{
	if (PawnAnimInfoClass != None)
	{
		if (IsMoving())
		{
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnHolsterAnim( self ), QUEUE_WEAPONSWITCH_PRIORITY, true, false, true, GetReloadRate(), 0.15, class'PawnAnimHolsterCallback', FIRINGCHANNEL, FIRINGBLENDBONE, 1.0, 0.05, 0.95, true);
		}
		else
		{
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnHolsterAnim( self ), QUEUE_WEAPONSWITCH_PRIORITY, true, false, true, GetReloadRate(), 0.15, class'PawnAnimHolsterCallback');
		}
	}
	else
	{
		log(self$".PlayHolster( "$ReloadMode$" ) - Weapon not set",'pad');
	}

	// GBX:naj - added 10/15/03
	PlayWaiting();
}

simulated function PlayReloadTurret()
{
	if (PawnAnimInfoClass != None)
	{
		AddAnimToQueue( PawnAnimInfoClass.Static.PawnReloadAnim( Self ), QUEUE_RELOAD_PRIORITY, true, false, true, 1.0, 0.15, class'FlakVReloadCallback', FIRINGCHANNEL, FIRINGBLENDBONE, 1.0, 0.05, 0.95, true);
	}
}

function float GetReloadRate()
{
	if ( Controller.IsA( 'gbxAIController' ) )
	{
		return gbxAIController( Controller ).GetWeaponReloadRate();
	}
	else
	{
		return 1.0;
	}
}

simulated function PlayThrow(int ReloadMode)
{
	if (PawnAnimInfoClass != None)
	{
//		if (IsMoving())
//		{
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnThrowGrenadeAnim( self ), QUEUE_GRENADE_PRIORITY, true, false, false, 1.0, 0.0, class'PawnAnimHandSwitchCallback', FIRINGCHANNEL, FIRINGBLENDBONE, 1.0, 0.15, 0.95, true);
//		}
//		else
//		{
//			AddAnimToQueue(PawnAnimInfoClass.Static.PawnThrowGrenadeAnim( self ), QUEUE_GRENADE_PRIORITY, true, false, false, 1.0, 0.0, class'PawnAnimHandSwitchCallback',,,,,, false);
//		}
	}

	PlayWaiting();
}

simulated function PlayReturnGrenadeThrow()
{
	// Use death priority here, since failure to return the grenade will result in death!

	if (PawnAnimInfoClass != None)
	{
		if (IsMoving())
		{
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnReturnGrenadeAnim( self ), QUEUE_DEATH_PRIORITY, true, false, false, 1.0, 0.15, class'PawnAnimHandSwitchCallback', FIRINGCHANNEL, FIRINGBLENDBONE, 1.0, 0.15, 0.95, true);
		}
		else
		{
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnReturnGrenadeAnim( self ), QUEUE_DEATH_PRIORITY, true, false, false, 1.0, 0.15, class'PawnAnimHandSwitchCallback',,,,,,true);
		}
	}

	PlayWaiting();
}


simulated function PlayFlinch()
{
	// If this guy is cowering it looks really bad to flinch during this, so just blow it off for now.
	if (	m_bIsCowering || IsTransitioning() || IsFlinching() || 
			bHasStartedMountAnim || bIsManningTurret || 
			( Weapon != None && Weapon.IsReloading() ) || 
			( Controller != None && Controller.IsA( 'gbxAIController' ) && !gbxAIController( Controller ).ApproveFlinchRequest() ) )	
		return;
		
	if (PawnAnimInfoClass != None)
	{
		if (IsMoving())
		{
//			PlayTorsoAnim(PawnAnimInfoClass.Static.PawnFlinchAnim( self ),1.0,0.5,true);
//			m_fRunningTorsoAnim = true;
			if (!bIsCrouched)
				AddAnimToQueue(PawnAnimInfoClass.Static.PawnFlinchAnim( self ), QUEUE_FLINCH_PRIORITY, false, false, false, 1.0, 0.15, class'PawnAnimFlinchCallback', FIRINGCHANNEL, FIRINGBLENDBONE, 1.0, 0.15, 0.95, true);
		}
		else
		{
//			PlayAnim(PawnAnimInfoClass.Static.PawnFlinchAnim( self ),1.0,0.5);
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnFlinchAnim( self ), QUEUE_FLINCH_PRIORITY, false, false, false, 1.0, 0.15, class'PawnAnimFlinchCallback');
		}
	}
	else
	{
		log(self$".PlayFlinch() - Weapon not set",'pad');
	}
}

simulated State Reloading
{
	ignores PlayWaiting, PlayFiring, PlayFlinch;

	event AnimEnd(int Channel)
	{
		if ((Channel == 0) && !m_fRunningTorsoAnim)
		{
			GotoState(m_szOldState);
			m_fWeaponRightHand = true;
			Weapon.AttachToPawn( self );
		}
        else if (Channel == FIRINGCHANNEL)
		{
			GotoState(m_szOldState);
			m_fWeaponRightHand = true;
			Weapon.AttachToPawn( self );
			AnimBlendToAlpha(FIRINGCHANNEL, 0, 0.05);
			m_fRunningTorsoAnim = false;
			m_fNoInterruptTorso = false;
		}
	}

	function BeginState()
	{
		m_fWeaponRightHand = false;
		Weapon.AttachToPawn( self );
	}
}

simulated State AttackAnim
{
	ignores PlayWaiting, PlayFiring, PlayFlinch;

	event AnimEnd(int Channel)
	{
		if (Channel == 0)
		{
			GotoState('');
			AnimBlendToAlpha(FIRINGCHANNEL, 0, 0.05);
			m_fRunningTorsoAnim = false;
			if ( bIsCrouched )
			{
				if (bIsStrafing)
					AnimateCrouchStrafing();
				else
					AnimateCrouching();
			}
			else
				AnimateStanding();
		}
	}
}

simulated State ThrowAnim
{
	ignores PlayWaiting, PlayFiring, PlayFlinch;

	event AnimEnd(int Channel)
	{
		if (Channel == FIRINGCHANNEL)
		{
			GotoState('');
			if ( bIsCrouched )
			{
				if (bIsStrafing)
					AnimateCrouchStrafing();
				else
					AnimateCrouching();
			}
			else
				AnimateStanding();
		}
	}
}

function SetMaxAllowedSpeed( ESpeedLevel speedLevel )
{
	MaxAllowedSpeedLevel = speedLevel;
	if( MaxAllowedSpeedLevel == SL_Creeping )
	{
//		SetCreeping( true );
		SetWalking( false );
		SetSprinting( false );
	}
	else if( MaxAllowedSpeedLevel == SL_Walking )
	{
//		SetCreeping( false );
		SetWalking( true );
		SetSprinting( false );
	}
	else if( MaxAllowedSpeedLevel == SL_Running )
	{
//		SetCreeping( false );
		SetWalking( false );
		SetSprinting( false );
	}
	else if ( MaxAllowedSpeedLevel == SL_Sprinting )
	{
//		SetCreeping( false );
		SetWalking( false );
		SetSprinting( true );
	}
}
/*
function SetCreeping(bool bNewIsCreeping)
{
	if (bNewIsCreeping)
//		MaxDesiredSpeed = CreepingPct * LimpingPct;
		MaxDesiredSpeed = CreepingPct;
	else
		MaxDesiredSpeed = 1.0;
}
*/
function SetWalking(bool bNewIsWalking)
{
	if (bNewIsWalking)
//		MaxDesiredSpeed = WalkingPct * LimpingPct;
		MaxDesiredSpeed = WalkingPct;
	else
		MaxDesiredSpeed = 1.0;
}
/*
simulated function AnimateCreeping()
{
	if (PawnAnimInfoClass != None)
	{
		if (!PawnAnimInfoClass.Static.SetPawnCreepingAnim( self ))
		{
			eWeaponAimedState = WAS_Sighted;
			PawnAnimInfoClass.Static.SetPawnCreepingAnim( self );
		}
	}

	CreepingPct = Default.CreepingPct;
}

simulated function AnimateCreepStrafing()
{
	if (PawnAnimInfoClass != None)
	{
		if (!PawnAnimInfoClass.Static.SetPawnCreepingAnim( self ))
		{
			eWeaponAimedState = WAS_AimedSighted;
			PawnAnimInfoClass.Static.SetPawnCreepingAnim( self );
		}
	}

	CreepingPct = Default.CreepingPct;
}
*/
simulated function PlayTorsoAnim(name anim, float Rate, float Tween, bool bNoInterrupt)
{
/*
	if (!m_fRunningTorsoAnim || !m_fNoInterruptTorso)
	{
		AnimBlendParams(FIRINGCHANNEL, 1.0, 0.0, 0.5, FIRINGBLENDBONE, false);
		PlayAnim(anim,Rate,Tween,FIRINGCHANNEL);
		m_fRunningTorsoAnim = true;
		m_fNoInterruptTorso = bNoInterrupt;
	}
*/
}

// Set the facial animation that will be blended in above the neck bone
function AnimFacialExpression( name szFacialAnim, optional float Rate, optional float Tween, optional float Blend )
{
	UnsetSkeletalBranchExclusion( 'Blender' );

	if (Rate == 0.0)  // Rate not specified?
		Rate = 1.0;

	if (Blend == 0.0)  // Blend not specified?
		Blend = 1.0;

	AddAnimToQueue(szFacialAnim, 0, true, false, false, Rate, Tween, None, EMOTIONCHANNEL, EMOTIONBLENDBONE, Blend, 0.0, 1.0);
}

// Play a gesture animation.  If bTorsoOnly is set, the gesture will only be played above the hip bone, and it can be
// played while in motion.  If bNoInterrupt is set, then the animation will have to fully play out before other animations
// such as firing or reloading can be run.
function bool PlayGestureAnim( name szGestureAnim, bool bNoInterrupt )
{
	// GBX:PAD: Don't play these when crouched since we don't have animations for it so the guy pops up to do the gesture.
	if ( bIsCrouched || m_bCornerHunkered )
		return false;

	StopFiringWeapon();

	if (IsMoving())
	{
		if (!bIsCrouched)
		{
			AddAnimToQueue(szGestureAnim, QUEUE_GESTURE_PRIORITY, bNoInterrupt, false, false, 1.0, 0.05, class'PawnAnimHandSwitchCallback', FIRINGCHANNEL, FIRINGBLENDBONE, 1.0, 0.05, 0.95, true);
			return true;
		}
	}
	else
	{
		AddAnimToQueue(szGestureAnim, QUEUE_GESTURE_PRIORITY, bNoInterrupt, false, false, 1.0, 0.05, class'PawnAnimHandSwitchCallback');
		return true;
	}

	return false;
}

function PlayReactToBulletsAnim()
{
	if ( m_bCornerFiring || m_bStandingOverCorner || bIsManningTurret )
		return;

	if (PawnAnimInfoClass != None)
	{
		if (IsMoving())
		{
			if (!bIsCrouched)
				AddAnimToQueue(PawnAnimInfoClass.Static.PawnReactToBulletsAnim( self ), QUEUE_GESTURE_PRIORITY, true, false, false, 1.0, 0.15, None, FIRINGCHANNEL, FIRINGBLENDBONE, 1.0, 0.05, 0.95, true);
		}
		else
		{
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnReactToBulletsAnim( self ), QUEUE_GESTURE_PRIORITY, true, false, false, 1.0, 0.15);
		}
	}
}

function float PlayKnockDownAnim()
{
	// See gbxPlayerPawn
	return 0.0f;
}

/*
function updateSprint(float Delta)
{
	if (Role < Role_Authority)
	{
		return;
	}
	
	if (bIsSprinting)
	{
		// GBX:PAD: Have their sprint time decrease proportionate to what the encumberance for their weapon is.
		m_flSprintTimer -= Delta + (Delta * (1.0f - m_flEncumberance));
		
		if ((m_flSprintTimer <= 0.0) || (m_flRefreshStaminaTime < Level.TimeSeconds))
		{
			if (m_flSprintTimer < 0.0)
				m_flSprintTimer = 0.0;
				
			SetSprinting( false );
		}
		else if (IsMoving())
		{
			m_flRefreshStaminaTime = Level.TimeSeconds + STAMINAREFRESHDELAY;
		}
	}
	else if (m_flSprintTimer < MAXSPRINTTIME)
	{
		if ((m_flSprintTimer <= 0.0) && (m_flRefreshStaminaTime < Level.TimeSeconds))
		{
			m_flRefreshStaminaTime = Level.TimeSeconds + STAMINAREFRESHDELAY;
			m_flSprintTimer = 0.01;
		}
		else
		{
			if (m_flRefreshStaminaTime < Level.TimeSeconds)
			{
				m_flSprintTimer += (Delta / 2);
				if (m_flSprintTimer > MAXSPRINTTIME)
					m_flSprintTimer = MAXSPRINTTIME;
			}
		}
	}
}
*/

simulated function Tick(float Delta)
{
	local vector vWaterSurface;
	local Actor HitActor;
	local Material FloorMat;
	local Vector HitLoc, HitNormal;

	Super.Tick( Delta );
	
	if (m_flJumpEndurance < 1.0f)
	{
		m_flJumpEndurance =m_flJumpEndurance + (Delta * JUMP_ENDURANCE_RECOVERY);
		if (m_flJumpEndurance > 1.0f)
		{
			m_flJumpEndurance = 1.0f;
		}
	}

	if( IsFirstPerson() )
	{
		if( WalkBob.Z < LastWalkBob && bDoFirstPersonFootStep )
		{
			FootStepping( 0, true );
			bDoFirstPersonFootStep = false;
		}
		else if( WalkBob.Z > LastWalkBob )
		{
			bDoFirstPersonFootStep = true;
		}

		LastWalkBob = WalkBob.Z;
	}

	// GBX:BB - Check to see if the pawn jumped or fell into or out of some water
	if ( Physics == PHYS_Falling )
	{	
		bTraceWater = true;
		HitActor = Trace( HitLoc, HitNormal, Location - (CollisionHeight+10)*Vect(0,0,1), Location + CollisionHeight*vect(0,0,1), true,, FloorMat );
		bTraceWater = false;

		if( HitActor!=None && HitActor.IsA('WaterVolume') ) // The pawn is in water
		{
			if( bInWater == false ) // The pawn just fell into water
			{
				if( WaterImpactCue == None )
					WaterImpactCue = LoadSound( WaterImpactCueName );

				if( WaterImpactCue != None )
					PlaySoundCue( WaterImpactCue, SLOT_None );

				Spawn(class'gbxEffects.WaterSplashLarge',,,HitLoc,rot(16384,0,0));	
				WaterRippleEmitter.Emitters[0].UnSuspendSpawning();
			}
			WaterSurfaceZ = HitLoc.z;
			bInWater = true;
		}
		else  // The pawn is not in water
		{
			if(bInWater == true) // Pawn just jumped out of the water
			{
				if( WaterImpactCue == None )
					WaterImpactCue = LoadSound( WaterImpactCueName );

				if( WaterImpactCue != None )
					PlaySoundCue( WaterImpactCue, SLOT_None );

				vWaterSurface = Location;
				vWaterSurface.z = WaterSurfaceZ;
				Spawn(class'gbxEffects.WaterSplashLarge',,,vWaterSurface,rot(16384,0,0));	
			}

			bInWater = false;
		}
	}
	
	if( WaterRippleEmitter != None && WaterRippleEmitter.Emitters[0].bSuspendSpawning == false )
	{
		vWaterSurface = Location;
		vWaterSurface.z = WaterSurfaceZ;
		WaterRippleEmitter.SetLocation( vWaterSurface );
	}
}

event SetSprinting(bool bNewIsSprinting)
{
	//SJP: uncomment this to require full sprint bar to enable sprinting
	//if ((m_flSprintTimer < MAXSPRINTTIME) && bNewIsSprinting)
	//	return;
		
	if ((Health < WGPAWN_LIMP_THRESHOLD) && !Controller.IsA('PlayerController'))
		return;
	if (bNewIsSprinting)
	{
		m_flRefreshStaminaTime = Level.TimeSeconds + STAMINAREFRESHDELAY;

		if( gbxPlayerController(Controller) != None && gbxPlayerController(Controller).IsZoomed() )
			gbxPlayerController(Controller).ChangeView(0);

		StopFiringWeapon();	// No firing while sprinting.
	}
//	if (bNewIsSprinting)
//		gbxWeapon(Weapon).m_flBaseOffset = SPRINT_WEAPON_RETRACT;
//	else
//		gbxWeapon(Weapon).m_flBaseOffset = 0.0f;
	Super.SetSprinting( bNewIsSprinting );
}


function bool ApproveShot()
{
	if ( IsFlinching() || IsTransitioning() )
	{
		return false;
	}
	else if ( Controller.bIsHumanPlayer || Controller.IsA( 'ScriptedController' ) )
	{
		return true;
	}
	else
	{
		return !IsTransitioning() && Controller.ApproveShot( TorsoViewRotation() );
	}
}

/*
simulated function rotator AdjustAimNew(Ammunition FiredAmmunition, vector projStart, int aimerror, optional out int bSkipDoTrace )
{
	local Rotator	ViewRotation;
	local int		PawnAimError;

	if ( Controller == None )
		return Rotation;

	if ( bIsManningTurret )
		ViewRotation = Turret.GetFireRotation();
	else
	if ((PlayerController(Controller) != None) && !PlayerController(Controller).bBehindView)
		ViewRotation = Controller.GetViewRotation();
	else
		ViewRotation = TorsoViewRotation();

	// Here's the rationale for Pawn aiming error:
	// PawnAimError = Posture accuracy + weapon-hold accuracy + movement accuracy
	// Posture accuracy = 0 crouch, 25 standing
	// Weapon-hold accuracy = 0 sighted, 25 shouldered, 50 aimed-hip
	// Movement accuracy = 0 stationary, 75 walking, 200 running, 300 sprinting

	if ( !bIsCrouched && !bIsProne )
		PawnAimError = PawnAimError_Standing;

	if ( eWeaponAimedState == WAS_AimedHip )
		PawnAimError += PawnAimError_AimedHip;

	if ( bIsCreeping || bIsWalking )
		PawnAimError += PawnAimError_Walking;
	else if ( bIsSprinting )
		PawnAimError += PawnAimError_Sprinting;
	else if ( Velocity != Vect(0,0,0) ) // ( Running )
		PawnAimError += PawnAimError_Running;

	return Controller.AdjustAimNew(FiredAmmunition, projStart, ViewRotation, aimerror, PawnAimError, bSkipDoTrace);
}
*/

simulated function rotator AdjustAimNew(Ammunition FiredAmmunition, vector projStart, optional out int bSkipDoTrace )
{
	local Rotator	ViewRotation;

	if ( Controller == None )
		return Rotation;

	if ( bIsManningTurret )
		ViewRotation = Turret.GetFireRotation();
	else
	if ((PlayerController(Controller) != None) && !PlayerController(Controller).bBehindView)
		ViewRotation = Controller.GetViewRotation();
	else
		ViewRotation = TorsoViewRotation();


	return Controller.AdjustAimNew(FiredAmmunition, projStart, ViewRotation, bSkipDoTrace);
}

event bool GetLastVantagePoint( out ActorLite VantagePoint )
{
	if ( Controller != None && Controller.IsA( 'gbxAIController' ) )
	{
		return gbxAIController( Controller ).GetLastVantagePoint( VantagePoint );
	}

	return false;
}

function Vector GetNavPointLocation( ActorLite NavPoint )
{
	if ( NavPoint.bIsNavigationPoint )
		return NavigationPoint( NavPoint ).Location;
	else
	if ( NavPoint.bIsNavigationPointLite )
		return NavigationPointLite( NavPoint ).Location;
}

event bool IsCoveredFrom( Vector ThreatLocation, out ActorLite CoverPoint )
{
	local int x;

	// Logic: Test the pawn's recently touched nav point.  If it provides cover, return true.
	// If it doesn't provide cover, check the pawn's claimed nav point.  If IT provides cover
	// AND it's close enough to the recently touched nav point to be considered, return true.
	//
	for ( x=0; x<2; ++x )
	{
		if ( x == 0 )
		{
			if ( MyRecentlyTouchedNavPoint == None )
				continue;
			else
				CoverPoint = MyRecentlyTouchedNavPoint;
		}
		else			
		{
			if ( MyClaimedNavPoint == None )
				return false;
			else if ( MyRecentlyTouchedNavPoint != None && VSize( GetNavPointLocation( MyRecentlyTouchedNavPoint ) - GetNavPointLocation( MyClaimedNavPoint ) ) > IsCoveredThreshold )
				return false;
			else
				CoverPoint = MyClaimedNavPoint;
		}

		if ( CoverPoint.bIsNavigationPoint )
		{
			//if ( NavigationPoint( CoverPoint ).ProvidesCoverFrom( ThreatLocation, 1 ) )
			if ( NavigationPoint( CoverPoint ).ProvidesCoverFrom( ThreatLocation, 1 ) || NavigationPoint( CoverPoint ).ProvidesCoverFrom( ThreatLocation, 0 ))
				return true;
		}
		else
		if ( CoverPoint.bIsNavigationPointLite )
		{
			//if ( NavigationPointLite( CoverPoint ).ProvidesCoverFrom( ThreatLocation, 1 ) )
			if ( NavigationPointLite( CoverPoint ).ProvidesCoverFrom( ThreatLocation, 1 ) || NavigationPointLite( CoverPoint ).ProvidesCoverFrom( ThreatLocation, 0 ) )
				return true;
		}		
	}	

	return false;
}

function BreakOutOfHunker()
{
	m_bCornerHunkered = false;
	m_bCornerFiring = false;
	m_bCornerPeeking = false;
	m_bStandingOverCorner = false;
	m_bUsingCrouchedCover = false;
	m_bStandingBackToWall = false;
	m_bStandPeeking = false;

	PlayWaiting();
}

function StartGoingToCrouch( optional bool bSkipAnim )
{
	//log( self$ " WargamePawn::StartGoingToCrouch( "$bSkipAnim$")", 'DevAnim' );
	
	if( bIsCrouched )
		return;

	m_bCornerFiring = false;
	m_bCornerPeeking = false;
	m_bStandingOverCorner = false;

	FlushAnimQueueChannel( 0,, true );

	if ( !bIsCrouched )
	{
		bTransitionWithoutAnim = bSkipAnim;
		if ( !bSkipAnim )
			StartTransitioning(0);
	}

	Super.StartGoingToCrouch();
}

function StartGoingToStand( optional bool bSkipAnim )
{
	if( !bIsCrouched && !bIsProne )
		return;

	m_bCornerFiring = false;
	m_bCornerPeeking = false;
	m_bStandingOverCorner = false;

	FlushAnimQueueChannel( 0,, true );

	if ( bIsCrouched )
	{
		bTransitionWithoutAnim = bSkipAnim;
		if ( !bSkipAnim )
			StartTransitioning(1);
	}

	Super.StartGoingToStand();
}

function StandFromCoverToPeek()
{
	m_bStandPeeking = true;
	bWantsToCrouch = false;
	StartTransitioning(2);
}

function SetUsingCrouchedCover( bool bFacingWall, optional bool bSkipPlayWaiting )
{
	if (m_bUsingCrouchedCover != bFacingWall)
	{
		m_bUsingCrouchedCover = bFacingWall;
		
		if ( !bSkipPlayWaiting )
			PlayWaiting();
	}
}

function SetBackToWall( bool bBackToWall )
{
	m_bStandingBackToWall = bBackToWall;
}

function LeanAroundCornerToPeek()
{
	if ( !m_bCornerHunkered || m_bCornerPeeking || m_bCornerFiring || m_bStandingOverCorner )
		return;

	m_bCornerPeeking = true;

	StartTransitioning(3);

	if (PawnAnimInfoClass != None)
	{
		AddAnimToQueue( PawnAnimInfoClass.Static.PawnPeekMountAnim( self, m_MyLeanDirection ), QUEUE_LEAN_PRIORITY, true, false, false, 1.0, 0.15, class'PawnAnimDispositionCallback' );
	}

	//StartTransitioning();
}

function Vector WhereWillIBeWhenCornerFiring( Rotator WallFacingDir, bool bSightTest )
{
	return WhereWouldIBeWhenCornerFiring( WallFacingDir, Location, m_MyLeanDirection, bSightTest );	
}

function Vector WhereWouldIBeWhenCornerFiring( Rotator WallFacingDir, Vector NodeLocation, ECornerDir CornerDir, bool bSightTest )
{
	if ( CornerDir == CDIR_Left )	// Left
	{
		if ( bIsCrouched )
		{
			return ( NodeLocation + CornerFireYOffsetLeftCrouched * CornerLocalY + CornerFireXOffsetLeftCrouched * CornerLocalX );
		}
		else
		{
			// Standing
			if (Level.bUrbanCover)
			{
				if (bSightTest)
				{
					return ( NodeLocation + CornerTestYOffsetLeftStandingUrban * CornerLocalY + CornerTestXOffsetLeftStandingUrban * CornerLocalX );
				}
				else
				{
					return ( NodeLocation + CornerFireYOffsetLeftStandingUrban * CornerLocalY + CornerFireXOffsetLeftStandingUrban * CornerLocalX );
				}
			}
			else
			{
				return ( NodeLocation + CornerFireYOffsetLeftStanding * CornerLocalY + CornerFireXOffsetLeftStanding * CornerLocalX );
			}
		}
	}
	else
	{
		// Right
		if ( bIsCrouched )
		{
			return ( NodeLocation + CornerFireYOffsetRightCrouched * CornerLocalY + CornerFireXOffsetRightCrouched * CornerLocalX );
		}
		else
		{
			// Standing
			if (Level.bUrbanCover)
			{
				if (bSightTest)
				{
					return ( NodeLocation + CornerTestYOffsetRightStandingUrban * CornerLocalY + CornerTestXOffsetRightStandingUrban * CornerLocalX );
				}
				else
				{
					return ( NodeLocation + CornerFireYOffsetRightStandingUrban * CornerLocalY + CornerFireXOffsetRightStandingUrban * CornerLocalX );
				}
			}
			else
			{
				return ( NodeLocation + CornerFireYOffsetRightStanding * CornerLocalY + CornerFireXOffsetRightStanding * CornerLocalX );
			}
		}
	}
}

function Vector WhereWillIBeWhenDismounting( bool bStartCrouched, bool bEndCrouched )
{
	local float XOffset, YOffset;
	local Vector PawnX, PawnY, PawnZ;

	GetAxes( Rotation, PawnX, PawnY, PawnZ );

	if ( bStartCrouched )
	{
		// Start crouched
		if ( bEndCrouched )
		{
			if ( m_MyLeanDirection == CDIR_Left )	// Left
			{
				if (Level.bUrbanCover)
				{
					XOffset = CornerDismountXOffsetLeftCrouchedToCrouchedUrban;
					YOffset = CornerDismountYOffsetLeftCrouchedToCrouchedUrban;
				}
				else
				{
					XOffset = CornerDismountXOffsetLeftCrouchedToCrouched;
					YOffset = CornerDismountYOffsetLeftCrouchedToCrouched;
				}
			}
			else							// Right
			{
				if (Level.bUrbanCover)
				{
					XOffset = CornerDismountXOffsetRightCrouchedToCrouchedUrban;
					YOffset = CornerDismountYOffsetRightCrouchedToCrouchedUrban;
				}
				else
				{
					XOffset = CornerDismountXOffsetRightCrouchedToCrouched;
					YOffset = CornerDismountYOffsetRightCrouchedToCrouched;
				}
			}
		}
		else
		{
			if ( m_MyLeanDirection == CDIR_Left )	// Left
			{
				if (Level.bUrbanCover)
				{
					XOffset = CornerDismountXOffsetLeftCrouchedToStandingUrban;
					YOffset = CornerDismountYOffsetLeftCrouchedToStandingUrban;
				}
				else
				{
					XOffset = CornerDismountXOffsetLeftCrouchedToStanding;
					YOffset = CornerDismountYOffsetLeftCrouchedToStanding;
				}
			}
			else							// Right
			{
				if (Level.bUrbanCover)
				{
					XOffset = CornerDismountXOffsetRightCrouchedToStandingUrban;
					YOffset = CornerDismountYOffsetRightCrouchedToStandingUrban;
				}
				else
				{
					XOffset = CornerDismountXOffsetRightCrouchedToStanding;
					YOffset = CornerDismountYOffsetRightCrouchedToStanding;
				}
			}
		}
	}
	else
	{
		// Start standing
		if ( bEndCrouched )
		{
			if ( m_MyLeanDirection == CDIR_Left )	// Left
			{
				if (Level.bUrbanCover)
				{
					XOffset = CornerDismountXOffsetLeftStandingToCrouchedUrban;
					YOffset = CornerDismountYOffsetLeftStandingToCrouchedUrban;
				}
				else
				{
					XOffset = CornerDismountXOffsetLeftStandingToCrouched;
					YOffset = CornerDismountYOffsetLeftStandingToCrouched;
				}
			}
			else							// Right
			{
				if (Level.bUrbanCover)
				{
					XOffset = CornerDismountXOffsetRightStandingToCrouchedUrban;
					YOffset = CornerDismountYOffsetRightStandingToCrouchedUrban;
				}
				else
				{
					XOffset = CornerDismountXOffsetRightStandingToCrouched;
					YOffset = CornerDismountYOffsetRightStandingToCrouched;
				}
			}
		}
		else
		{
			if ( m_MyLeanDirection == CDIR_Left )	// Left
			{
				if (Level.bUrbanCover)
				{
					XOffset = CornerDismountXOffsetLeftStandingToStandingUrban;
					YOffset = CornerDismountYOffsetLeftStandingToStandingUrban;
				}
				else
				{
					XOffset = CornerDismountXOffsetLeftStandingToStanding;
					YOffset = CornerDismountYOffsetLeftStandingToStanding;
				}
			}
			else							// Right
			{
				if (Level.bUrbanCover)
				{
					XOffset = CornerDismountXOffsetRightStandingToStandingUrban;
					YOffset = CornerDismountYOffsetRightStandingToStandingUrban;
				}
				else
				{
					XOffset = CornerDismountXOffsetRightStandingToStanding;
					YOffset = CornerDismountYOffsetRightStandingToStanding;
				}
			}
		}
	}

	// TBD: Obviously I have my x's and y's mixed up.  Fix.
	return Location - XOffset * PawnY - YOffset * PawnX;
}

function StandUpToFireOverCorner()
{
	if ( !m_bCornerHunkered || m_bCornerPeeking || m_bCornerFiring || m_bStandingOverCorner || !bIsCrouched )
		return;

	m_bStandingOverCorner = true;
	bWantsToCrouch = false;	
	StartTransitioning(5);
}

function LeanAroundCornerToFire( Rotator WallFacingDir )
{
	if ( !m_bCornerHunkered || m_bCornerPeeking || m_bCornerFiring || m_bStandingOverCorner )
		return;

	m_bCornerFiring = true;

	LastCornerPosition = Location;
	OutCornerPosition = WhereWillIBeWhenCornerFiring( WallFacingDir, false );

	SetRotation( Rotator( Vect(-1,0,0) >> WallFacingDir ) );

	bNoTurnBody = true;
	StartTransitioning(4);

	if (PawnAnimInfoClass != None)
	{
		TurnLeftAnim = '';	// GBX:naj - bug 1577 - Clear out the turn channels to avoid them blending with the mount anim, causing a locational pop.
		TurnRightAnim = '';
		AddAnimToQueue( PawnAnimInfoClass.Static.PawnCornerFireMountAnim( self ), QUEUE_LEAN_PRIORITY, true, false, false, 1.0, 0.0, class'CornerFireMountCallback' );
	}
}

function PrepareForReverseCornerMount( Vector CornerPointLoc, Vector CornerFiringLoc, Rotator WallFacingDir, ECornerDir LeanDir )
{
	LastCornerPosition = CornerPointLoc;
	SetLocation( CornerFiringLoc );
	SetRotation( WallFacingDir );
	Controller.SetRotation( WallFacingDir );
	
	CompleteCornerMount( LeanDir );
	m_bCornerFiring = true;
}

function CompleteCornerMount( ECornerDir LeanDirection, optional bool bSkipPlayWaiting )
{
	local Rotator LocalYRot;

	m_MyLeanDirection = LeanDirection;
	m_bCornerHunkered = true;

	if (MyClaimedNavPoint.bIsNavigationPoint)
		LocalYRot = NavigationPoint(MyClaimedNavPoint).Rotation;
	else if (MyClaimedNavPoint.bIsNavigationPointLite)
		LocalYRot = NavigationPointLite(MyClaimedNavPoint).Rotation;

	LocalYRot.Pitch = 0;
	LocalYRot.Roll = 0;
	CornerLocalY = Vector( LocalYRot );
	LocalYRot.Yaw = (LocalYRot.Yaw + 16384) & 65535;
	CornerLocalX = Vector( LocalYRot );

	if ( !bSkipPlayWaiting )
		PlayWaiting();
}

function CompleteCornerDismount()
{
	local EWeaponAimedStateTypes LastAimedState;
	local Rotator NewRot;

	m_bCornerHunkered = false;

	// New dismounts require a rotation pop right after the animation.
	NewRot = Rotation;
	NewRot.Yaw = ( NewRot.Yaw + 32768 ) & 65535;
	SetRotation( NewRot );
	Controller.SetRotation( NewRot );	

	// GBX:naj - Dirty hack.
	// We have to temporarily set the weapon aimed-state to "relaxed" because all of the corner-dismount anims end with the weapon in the relaxed posture.
	// Unfortunately, because the idle has to be played with a 0.0 tween time (because of the rotation change), we can't just let the blending system
	// take care of the difference.
	LastAimedState = eWeaponAimedState;
	SetWeaponAimedState( WAS_CombatRelaxed );	
	PlayWaiting( true );
	
	eWeaponAimedState = LastAimedState;
}

function bool ReturnToCorner()
{
	if ( !m_bCornerFiring && !m_bCornerPeeking && !m_bStandingOverCorner )
		return false;

	if ( m_bCornerFiring )
	{
		m_bCornerFiring = false;

		StartTransitioning(6);

		if (PawnAnimInfoClass != None)
		{
			AddAnimToQueue( PawnAnimInfoClass.Static.PawnCornerFireDismountAnim( self ), QUEUE_LEAN_PRIORITY, true, false, false, 1.0, 0.05, class'CornerFireDismountCallback' );
		}

		//StartTransitioning();
		return true;
	}
	else if ( m_bCornerPeeking )
	{
		m_bCornerPeeking = false;

		StartTransitioning(7);

		if (PawnAnimInfoClass != None)
		{
			AddAnimToQueue( PawnAnimInfoClass.Static.PawnPeekDismountAnim( self ), QUEUE_LEAN_PRIORITY, true, false, false, 1.0, 0.05, class'PawnAnimDispositionCallback' );
		}

		//StartTransitioning();
		return true;
	}
	else if ( m_bStandingOverCorner )
	{
		bWantsToCrouch = true;
		StartTransitioning(8);
		//StartGoingToCrouch();
		return true;
	}
	else
		return false;
}

function StartTransitioning( optional int code )
{
	//log("NAJ**** "$Self.Name$" StartTransitioning: "$code, 'naj');	
	SetFlagTrueTimed( IsTransitioningFlag, MaxTransitionTime );
}

function StopTransitioning()
{
	SetFlagValue( IsTransitioningFlag, false );
}

function LoadMountAnimations( EMountAction Action )
{
	local MeshAnimation	aMeshAnim;
	local string		szMeshAnimName;

	//log( "WargamePawn::LoadMountAnimations( Action: "$Action$ ")", 'DevAnim' );

	// GBX:PAD: For now lets try taking this out since we want the holster animation for the current weapon to play
	// out before the animation set is swapped.
//	return;
	
	switch( Action )
	{
	case Mount_MountMG42Gunner:
		szMeshAnimName = "a_hold_misc.mg42";
		break;
	case Mount_Mount30CalGunner:
		szMeshAnimName = "a_hold_misc.30cal";
		break;
	case Mount_MountFlakVGunner:
		szMeshAnimName = "a_hold_misc.flakv";
		break;
	case Mount_MountFlakVLoader:
		szMeshAnimName = "a_hold_misc.flakv";
		break;
	case Mount_MountPak36Gunner:
		szMeshAnimName = "a_hold_misc.pak";
		break;
	case Mount_MountPak36Loader:
		szMeshAnimName = "a_hold_misc.pak";
		break;
	case Mount_MountMortarGunner:
		szMeshAnimName = "a_hold_misc.mortar";
		break;
	case Mount_MountMortarLoader:
		szMeshAnimName = "a_hold_misc.mortar";
		break;
	case Mount_MountTankStuart30cal:
		szMeshAnimName = "a_hold_misc.stuart";
		break;
	case Mount_MountTankSherman50cal:
		szMeshAnimName = "a_hold_misc.sherman";
		break;
	case Mount_MountPak88Gunner:
		szMeshAnimName = "a_hold_misc.88";
		break;
	case Mount_MountPak88Loader:
		szMeshAnimName = "a_hold_misc.88";
		break;
	case Mount_MountPak88FuseSetter:
		szMeshAnimName = "a_hold_misc.88";
		break;
	case Mount_MountPak88Spotter:
		szMeshAnimName = "a_hold_misc.88";
		break;
	case Mount_MountTankM10_50cal:
		szMeshAnimName = "a_hold_misc.m10";
		break;
	}

	//log( "WargamePawn::LoadMountAnimations() About to load mesh animation: "$szMeshAnimName, 'DevAnim' );

	aMeshAnim = MeshAnimation( DynamicLoadObject( szMeshAnimName,class'MeshAnimation' ) );

	//log( "WargamePawn::LoadMountAnimations() aMeshAnim: " $aMeshAnim, 'DevAnim' );

	if ( aMeshAnim != None )
	{
// DON'T UNLINK THE CURRENT ANIMATIONS SINCE THIS WILL CAUSE THE REFERENCE POSE IF THE PAWN IS CURRENTLY JUMPING
// (WE ARE GOING TO LINK THESE ANIMATIONS BACK IN AGAIN ONCE THE PAWN IS OFF THE MOUNTED WEAPON, SO NO SENSE UNLINKING THEM
//		if ( MeshAnim != None )
//			UnlinkSkelAnim( MeshAnim, false );
		if (LinkSkelAnim( aMeshAnim ))
		{
			MeshAnim = aMeshAnim;
			CurMeshAnimName = szMeshAnimName;

			//log( "WargamePawn::LoadMountAnimations() LinkSkelAnim() returned true so saving meshAnim: "$MeshAnim$ " and CurMeshAnimName: "$CurMeshAnimName, 'DevAnim' );
		}
		bInitializeAnimation = false;
	}
}

// Overridden in gbxPlayerPawn.
function bool IsDoingHeavyTrauma() { return false; }

//--------------------------------------------------------
// Player-pawn only turret functions.
//
function MountTurretPlayer( TurretWeapon aTurret, bool bUseRootMotion )
{
	local int index;

	//log( "WargamePawn::MountTurretPlayer( aTurret: "$aTurret$ ", bUseRootMotion: "$bUseRootMotion$ ")", 'DevAnim' );

	// This function is intended for playerpawns only.
	// Can't mount when in oracle cam mode.
	// Can't mount if the player is interpolating.
	// Can't mount if doing heavy trauma (e.g. grenade wooziness, melee disorientation).
	if (	!Controller.IsA( 'gbxPlayerController' ) || 
			gbxPlayerController( Controller ).IsInOracleCamMode() ||
			bInterpolating ||
			IsDoingHeavyTrauma() )
		return;

	// Disable player-warning speeches from the player's teammates when he is using a turret.
		Level.TheAISpeechManager.EnablePlayerWarningSpeeches( false );
		
	if ( aTurret != None )
		Turret = aTurret;

	// Make sure current weapon is not zoomed-in.
		if ( Weapon != None && Weapon.IsA( 'gbxWeapon' ) )
		{
			gbxWeapon( Weapon ).ForceUnzoom();
		}

		Acceleration = vect(0,0,0);
		Velocity = vect(0,0,0);

	FlushAnimQueueChannel( 0 );

	for (index=1; index <= 16; index++)
		FlushAnimQueueChannel( index, false, true );

	LoadMountAnimations( aTurret.GetMountAction() );

	bHasStartedMountAnim = true;
	StartGoingToCrouch( true );

	//log( "WargamePawn::MountTurretPlayer() Calling AddAnimToQueue() TurretMountAnim: "$TurretMountAnim, 'DevAnim' );

	AddAnimToQueue( TurretMountAnim, QUEUE_TURRET_MOUNT_PRIORITY, true, false, bUseRootMotion, 1.0, 0.05, class'TurretMountCallback' );	

	//log( "WargamePawn::MountTurretPlayer() bHasStartedMountAnim: "$bHasStartedMountAnim, 'DevAnim' );

	// The AddAnimToQueue() call above may have failed and called our callback right away.
	if ( bHasStartedMountAnim )
	{
		// It didn't fail.
		LastWeapon = Weapon;
		SetWeapon( None );

		Job = Turret.GetPlayerJobName();

		StartTransitioning(9);

		Velocity=Vect(0,0,0);

		gbxPlayerController( Controller ).bBehindView = true;
		bSpecialCalcView = true;
		bInterpolating = true;
	}
}

function DismountTurretPlayer(bool bUseRootMotion)
{
	//log( self$ " WargamePawn::DismountTurretPlayer( bUseRootMotion: "$bUseRootMotion$ ")", 'DevAnim' );

	PrepareTurretDismount();

	bHasStartedMountAnim = true;
	StartGoingToStand( true );
	AddAnimToQueue( TurretDismountAnim, QUEUE_TURRET_MOUNT_PRIORITY, true, false, bUseRootMotion, 1.0, 0.05, class'TurretMountCallback' );	

	StartTransitioning(10);	

	Velocity=Vect(0,0,0);
	
	bInterpolating = true;

	// Re-enable player-warning speeches, which were disabled when the player mounted this turret.
	Level.TheAISpeechManager.EnablePlayerWarningSpeeches( true );
}

// GBX:naj - overridden from Pawn.  Prevent player from crouching/standing while on a turret.
function ShouldCrouch(bool Crouch)
{
	// This prevents the crouch button from doing anything while the player is mounting or manning a turret weapon.
	if ( !bIsManningTurret && !bHasStartedMountAnim )
	{
		Super.ShouldCrouch( Crouch );
	}
}

// GBX:naj - overridden from Pawn.  Prevent player from jumping while on a turret.
function bool CannotJumpNow()
{
	if ( bIsManningTurret || bHasStartedMountAnim )
		return true;
	else if (m_flSprintTimer < STAMINA_COST_JUMP)
	{
		return true;
	}
	if (accelRate == 0.0f)	// Player movement is locked.
	{
		return true;
	}
	else
	{
		return false;
	}
}

function SetIgnoreFriendlyFire( bool bIgnore )
{
	bIgnoreFriendlyFire = bIgnore;
}

//--------------------------------------------------------
// Turret functions (for both pawn types).
//
function PrepareTurretDismount()
{
	Turret.PreparePawnToDismount( Self );

	ResetLookAtImmediate(true, true, true);
	Velocity = vect(0,0,0);

	FlushAnimQueueChannel( 0 );
}

function GoBackToOldWeapon()
{
	Weapon = None;
	SetWeapon( LastWeapon );
	Controller.SwitchToBestWeapon();
}

function CompleteTurretMount( bool bAnimQueueFailed )
{
	//log( self$ " WargamePawn::CompleteTurretMount() bAnimQueueFailed: " $bAnimQueueFailed, 'DevAnim' );
	
	bHasStartedMountAnim = false;

	if ( !bAnimQueueFailed )
	{
		//log( self$ " WargamePawn::CompleteTurretMount() bAnimQueueFailed == false so complete the mounting process!", 'DevAnim' );

		bIsManningTurret = true;	

		Turret.CompleteMount( Self );
		StopLookAt(true, false, true);
		ResetLookAtImmediate(true, false, true);

		StopTransitioning();

			Velocity = Vect(0,0,0);
			Acceleration = Vect(0,0,0);
		
		bInterpolating = false;	
	}
	else
	{		
		//log( self$ " WargamePawn::CompleteTurretMount() bAnimQueueFailed == TRUE! NOT GOOD!", 'DevAnim' );
		
		Turret.MountFailed( Self );
		Turret = None;
	}
}

function CompleteTurretDismount()
{
	log( self$ " WargamePawn::CompleteTurretDismount()", 'DevAnim' );
	
	if ( Controller.IsA( 'gbxPlayerController' ) )
	{
		gbxPlayerController( Controller ).bBehindView = false;
		bSpecialCalcView = false;
	}

	bDoTorsoTwist = true;
	bHasStartedMountAnim = false;
	bIsManningTurret = false;	

	Turret.CompleteDismount( Self );
	Turret = None;
	Job = Job_None;	

	PlayWaiting( true );

	StopLookAt(true, false, true);
	ResetLookAtImmediate(true, false, true);

	StopTransitioning();
	bInterpolating = false;
}

// GBX:naj - added 11/21/03 - This event needs to return true so that AI Pawns will refrain from corner-firing
// when another pawn is in the way.
event bool EncroachingOn( actor Other )
{
	if ( Other.IsA( 'gbxPawn' ) )
	{
		return true;
	}
	else
		return Super.EncroachingOn( Other );
}


function ServerChangedSecondaryWeapon(Inventory OldWeapon, Inventory NewWeapon)
{
    SecondaryWeapon = NewWeapon;

    PendingSecondaryWeapon = None;

    Inventory.OwnerEvent('ChangedSecondaryWeapon'); // tell inventory that weapon changed (in case any effect was being applied)
}


simulated function PlayMelee(int MeleeMode)
{
	m_fWeaponRightHand = true;
	
	m_fDispositionAnimPlaying = true;

	PawnAnimInfoClass.Static.SetPawnRunningAnim( self );
	
	if ( MeleeMode == 1 )
		AddAnimToQueue( PawnAnimInfoClass.Static.MeleeAttackAnim( self ), QUEUE_MELEE_PRIORITY, true, false, false, 1.0, 0.05, class'MeleeAttackCallback' );
	else
		AddAnimToQueue( PawnAnimInfoClass.Static.MeleeAttackAnim( self ), QUEUE_MELEE_PRIORITY, true, false, true, 1.0, 0.05, class'MeleeAttackCallback' );
	StartTransitioning(11);
}

simulated function DoMeleeLunge()
{
	if ( Controller != None && Controller.IsA( 'gbxAIController' ) )
	{
		gbxAIController( Controller ).DoMeleeLunge();
	}
}

simulated function CheckMeleeSuccess()
{
	local gbxPawn aPawn;
	local vector HitLocation, StartTrace, ToEnemy, SmackVelocity, X,Y,Z;

	if(IsHumanControlled() && level.netmode==NM_Standalone)
		return;

	GetAxes(GetViewRotation(), X, Y, Z);
	StartTrace = Location + (EyeHeight * vect(0,0,1));

	foreach VisibleCollidingActors(class'gbxPawn', aPawn, MeleeRange )
	{
		if ( aPawn == Self || aPawn.SameTeamAs( Self ) )
			continue;

		ToEnemy = aPawn.Location - Location;
		if ( ( Vector( Rotation ) dot Normal( ToEnemy ) ) < 0.7071 )
			continue;
		
		if ( !aPawn.bIsManningTurret )
		{
			SmackVelocity = ToEnemy;
			//SmackVelocity.Z += 25.0;		
			aPawn.AddVelocity( 300.0 * Normal( SmackVelocity ) );
		}
		// GBX:PAD: If we are in a Skirmish game, go ahead and rig this so that the enemies just do the weenie damage
		// that the Germans do in single player.
		if (Level.Game.IsA('WargameSkirmish') && !Level.Game.IsPawnOnSameTeamAsPlayer( self ))
		{
			aPawn.TakeDamage(SkirmishEnemyMeleeDamage, Self, HitLocation, Vect(0,0,0), gbxWeapon(Weapon).MyMeleeDamageType);
		}
		else
		{
			aPawn.TakeDamage(MeleeDamage, Self, HitLocation, Vect(0,0,0), gbxWeapon(Weapon).MyMeleeDamageType);
		}
		Weapon.PlayMeleeStrikeSound( Self );

		aPawn.ClientKickView( Vect(0,0,0), 50.0, 10.0 );
		// GBX:PAD: Even in solo mode, melee trauma causes trouble in Skirmish, so turn off melee trauma for anything
		// but a pure single player game.
		if ( Level.NetMode == NM_StandAlone )
		{
			aPawn.DoMeleeTrauma();
		}
		break;
	}	
}

function SetCowering( bool bIsCowering )
{
	if (bIsCowering && (bIsCowering == m_bIsCowering))
		return;
		
//	m_bIsCowering = bIsCowering;
	
	if (bIsCowering)
	{
		m_bIsCowering = bIsCowering;
		if (bIsCrouched)
		{
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnGrenadeToCowerAnim( self ), QUEUE_COWER_PRIORITY, true, false, false, 1.0, 0.1 );
			AddAnimToQueue(PawnAnimInfoClass.Static.PawnIdleAnim( self ), QUEUE_COWER_IDLE_PRIORITY, true, true, false, 1.0, 0.1 );
		}
		else
		{
//			AddAnimToQueue('standing_down_to_cower', QUEUE_COWER_PRIORITY, true, false, false, 1.0, 0.1 );
			StartGoingToCrouch();
		}
	}
	else
	{
		FlushAnimQueueChannel( 0 );
		StartGoingToStand();
	}
}

function float GetIdealGroundSpeed()
{
	if ((Health < WGPAWN_LIMP_THRESHOLD) && (Controller != None) && (Controller.Enemy == None))
		return Default.GroundSpeed * LimpingPct;
	else
		return Default.GroundSpeed;
}

function float GetIdealBaseMovementRate()
{
	if ((Health < WGPAWN_LIMP_THRESHOLD) && (Controller != None) && (Controller.Enemy == None))
		return Default.BaseMovementRate * LimpingPct;
	else
		return Default.BaseMovementRate;
}

function UpdateGroundSpeed()
{
	GroundSpeed = GetIdealGroundSpeed();
	BaseMovementRate = GetIdealBaseMovementRate();
}

function PlayHeavyTraumaSound()
{
	if( HeavyTraumaCue == None && HeavyTraumaCueName != "" )
	{
		HeavyTraumaCue = LoadSound( HeavyTraumaCueName );
	}

	if( HeavyTraumaCue != None )
	{
		PlayLocalSoundCue(HeavyTraumaCue, SLOT_None, false);	
	}

	SetScriptedAudioEffect( "Gameplay.EFFECT_Trauma", 11.0, 0.15, 0.75 );
}

// Helper function to load and play both local and remote sound cues
simulated function HandleCueLoadAndPlay( string MonoSoundName, out Cue MonoSoundCue, optional string StereoSoundName, optional out Cue StereoSoundCue )
{
	if( MonoSoundCue == None && MonoSoundName != "" )
	{
		MonoSoundCue = LoadSound( MonoSoundName );
	}

	if( StereoSoundCue == None && StereoSoundName != "" )
	{
		StereoSoundCue = LoadSound( StereoSoundName );
	}

	if ( IsLocallyControlled() )
	{
		if ( StereoSoundCue != None && (Controller == Level.GetLocalPlayerController()) )
		{
			PlayLocalSoundCue(StereoSoundCue, SLOT_None, false);	

			if( Level.NetMode != NM_Standalone )
			{
				PlayRemoteSoundCue(MonoSoundCue, SLOT_None, true, false);
			}
		}
		else
		{
			PlayOwnedSoundCue(MonoSoundCue, SLOT_None, TransientSoundVolume,,,,true);	
		}
	}
	else
	{
		PlayOwnedSoundCue(MonoSoundCue, SLOT_None, TransientSoundVolume,,,,true);	
	}
}
		
simulated function ChangeCharacterHeight()
{
	local vector	aLoc;
	
	aLoc.X = 1.0f;
	aLoc.Y = 1.0f;
	aLoc.Z = m_flLegScale;
//	SetBoneScale( 0, aLoc, 'Bip01 L Calf' );
//	SetBoneScale( 1, aLoc, 'Bip01 R Calf' );
//	SetBoneScale( 2, aLoc, 'Bip01 L Thigh' );
//	SetBoneScale( 3, aLoc, 'Bip01 R Thigh' );

	SetBoneScale( 0, aLoc, 'Bip01' );
//	SetDrawScale3D( aLoc );

//	SetCollisionSize( Default.CollisionRadius, Default.CollisionHeight * m_flLegScale );	
	if (m_flLegScale > 1.0f)
		SetCollisionSize( Default.CollisionRadius, Default.CollisionHeight * (1.0f + ((m_flLegScale - 1.0f) * 2)) );
	else
		SetCollisionSize( Default.CollisionRadius, Default.CollisionHeight * (m_flLegScale - ((1.0f - m_flLegScale) / 2)) );
}

simulated function FireAtTarget( Actor MyTarget )
{
	if (Weapon == None)
	{
		return;
	}
	
	fFireShotWhenFacing=true;
	if (Weapon.IsA('gbxWeapon'))
	{
		gbxWeapon(Weapon).m_aGuideTarget = MyTarget;
	}
	SetAimAtPoint( MyTarget.Location, true );
}

simulated function ClearFireAtTarget()
{
	if (Weapon == None)
	{
		return;
	}
	
	if (Weapon.IsA('gbxWeapon'))
	{
		gbxWeapon(Weapon).m_aGuideTarget = None;
	}
	ResetLookAt( true, true, true );
}

// GBX:PAD: This is a function to wrap code that was in AnimNotify_MortarFire
simulated function MortarFire()
{
	if ( Turret != None && Turret.IsA( 'WeapDEMortar' ))
	{
		WeapDEMortar( Turret ).NotifyReadyToLaunch();
	}
}

simulated event PostRespawnPlay()
{
	Super.PostRespawnPlay();
	
	GroundSpeed=Default.GroundSpeed;
	BaseMovementRate=Default.BaseMovementRate;

	bTriggerOnDeathFired=false;
	bIsCreeping=false;

	m_aHeadHandEnable.R = 1;
	m_aHeadHandEnable.G = 1;
	m_aHeadHandEnable.B = 1;

	m_flLastDisplayPawnInfo = -1.0f;
	m_flLastDisplayPawnNoShoot = -1.0f;
}

defaultproperties
{
	Job=Job_None
	ControllerClass=None
	PatrolPct=+0.2
	GroundSpeed=+00500.000000
	BaseMovementRate=+500.0
	AirSpeed=+00375.000000
	WaterSpeed=+00175.000000
	AccelRate=+1024.000000
	DecelRate=+128.000000
	JumpZ=+00540.000000
	MinJumpZ=+00200.000000
	bPhysicsAnimUpdate=true
	EyeBone=Head
	LoadOut=1

	LandCueName="GEAR.LAND"
	LandCueName_ST="GEAR.LAND_ST"
	LandGruntCueName=""
	LandGruntCueName_ST="GEAR.GRUNT"
	LandWaterCueName="GEAR.LANDWATER"
	LandWaterCueName_ST="GEAR.LANDWATER_ST"
	JumpCueName="GEAR.JUMP"
	JumpCueName_ST="GEAR.JUMP_ST"
	CrouchCueName="GEAR.CROUCH"
	CrouchCueName_ST="GEAR.CROUCH_ST"
	StandCueName="GEAR.STAND"
	StandCueName_ST="GEAR.STAND_ST"
	HeavyTraumaCueName="PLAYER.SHELL_SHOCK"
	StepWaterCueName="PLAYER.FOOTSTEPS_WATER"
	StepWaterCueName_ST="PLAYER.FOOTSTEPS_ST_WATER"
	WadeWaterCueName="PLAYER.FOOTSTEPS_WADING"
	WadeWaterCueName_ST="PLAYER.FOOTSTEPS_WADING_ST"
	WaterImpactCueName="IMPACTS.SPLASH_SMALL"

	BloodEffect=None
	LowGoreBlood=class'Blood'

	RunningStrafePct=+0.63
	RunningBackPct=+0.50
	WalkingPct=+0.27 // SJP: Changed from 0.27
	WalkingStrafePct=+0.22
	WalkingBackPct=+0.22
//	CreepingPct=+0.1
	//CrouchedPct=+0.08
	CrouchedPct=+0.25
	CrouchedStrafePct=+0.18
	CrouchedBackPct=+0.18
	LimpingPct=0.6

	CrouchedThreshold=+0.4
	WalkingThreshold=+0.55
	//WalkingThreshold=+0.5	// GBX:naj - don't set this above 0.5!
	StrafeThreshold=+0.8
	BackwardThreshold=+0.8

	ForwardStrafeBias=+0.0
	BackwardStrafeBias=+0.5
	MeleeRange=250.0
	bTriggerOnDeathFired=false
	bIsCreeping=false

	IdleFaceAnim="standing_walk_weapon_down"

	TurnLeftAnim = standing_turn_left
	TurnRightAnim = standing_turn_right
	MovementAnims[0] = standing_run
	MovementAnims[2] = standing_strafe_left_fast
	MovementAnims[1] = standing_run_back
	MovementAnims[3] = standing_strafe_right_fast

	RotateFeetWhileStanding=true

	MaxAllowedSpeedLevel=SL_Running
	m_flSprintTimer=6.0

	PawnAnimInfoClass=class'PawnAnimInfoFinalUnarmed'

	PawnAimError_Standing=75
	PawnAimError_AimedHip=150
	PawnAimError_Walking=225
	PawnAimError_Running=600
	PawnAimError_Sprinting=900

	CornerFireXOffsetLeftCrouched=-51.683
	CornerFireYOffsetLeftCrouched=27.891
	CornerFireXOffsetRightCrouched=87.306
	CornerFireYOffsetRightCrouched=45.677
	CornerFireXOffsetLeftStanding=-63.0
	CornerFireYOffsetLeftStanding=25.0
	CornerFireXOffsetRightStanding=86.754
	CornerFireYOffsetRightStanding=30.83

	CornerFireXOffsetLeftCrouchedUrban=-51.683
	CornerFireYOffsetLeftCrouchedUrban=27.891
	CornerFireXOffsetRightCrouchedUrban=87.306
	CornerFireYOffsetRightCrouchedUrban=45.677
	CornerFireXOffsetLeftStandingUrban=-2.0
	CornerFireYOffsetLeftStandingUrban=6
	CornerFireXOffsetRightStandingUrban=28.0
	CornerFireYOffsetRightStandingUrban=17.0
	
	CornerTestXOffsetLeftStandingUrban=-22.0
	CornerTestYOffsetLeftStandingUrban=12
	CornerTestXOffsetRightStandingUrban=48.0
	CornerTestYOffsetRightStandingUrban=21.0
	
	CornerDismountXOffsetLeftStandingToStanding=-9.886
	CornerDismountYOffsetLeftStandingToStanding=116.026
	CornerDismountXOffsetRightStandingToStanding=2.172
	CornerDismountYOffsetRightStandingToStanding=90.059
	CornerDismountXOffsetLeftCrouchedToCrouched=-33.457
	CornerDismountYOffsetLeftCrouchedToCrouched=106.381
	CornerDismountXOffsetRightCrouchedToCrouched=19.93
	CornerDismountYOffsetRightCrouchedToCrouched=116.859
	CornerDismountXOffsetLeftStandingToCrouched=-12.205
	CornerDismountYOffsetLeftStandingToCrouched=95.042
	CornerDismountXOffsetRightStandingToCrouched=17.716
	CornerDismountYOffsetRightStandingToCrouched=98.68
	CornerDismountXOffsetLeftCrouchedToStanding=-16.329
	CornerDismountYOffsetLeftCrouchedToStanding=56.296
	CornerDismountXOffsetRightCrouchedToStanding=13.467
	CornerDismountYOffsetRightCrouchedToStanding=101.541	

	CornerDismountXOffsetLeftStandingToStandingUrban=-9.886
	CornerDismountYOffsetLeftStandingToStandingUrban=116.026
	CornerDismountXOffsetRightStandingToStandingUrban=2.172
	CornerDismountYOffsetRightStandingToStandingUrban=90.059
	CornerDismountXOffsetLeftCrouchedToCrouchedUrban=-33.457
	CornerDismountYOffsetLeftCrouchedToCrouchedUrban=106.381
	CornerDismountXOffsetRightCrouchedToCrouchedUrban=19.93
	CornerDismountYOffsetRightCrouchedToCrouchedUrban=116.859
	CornerDismountXOffsetLeftStandingToCrouchedUrban=-12.205
	CornerDismountYOffsetLeftStandingToCrouchedUrban=95.042
	CornerDismountXOffsetRightStandingToCrouchedUrban=17.716
	CornerDismountYOffsetRightStandingToCrouchedUrban=98.68
	CornerDismountXOffsetLeftCrouchedToStandingUrban=-16.329
	CornerDismountYOffsetLeftCrouchedToStandingUrban=56.296
	CornerDismountXOffsetRightCrouchedToStandingUrban=13.467
	CornerDismountYOffsetRightCrouchedToStandingUrban=101.541	
	
	IsCoveredThreshold=540.0

	HeadTurnRate=0.003

	ScriptedViewBoneName="c_eyebrow"

	bPawnBlinks=true

	m_fUnitReinforcementsIconMultiplier = 4.0

	STAMINAREFRESHDELAY=0.1

	fUseGorePackShader=false
	m_aHeadHandEnable=(R=1,G=1,B=1)

	BulletImpactCueName="IMPACTS.BULLET_BODY"
	bFriendlyExplosiveDamage=true
	bDoFirstPersonFootStep=true

	MaxTransitionTime=7.0f
	SkirmishEnemyMeleeDamage=40.0
	
	bPlayPlayerDyingSounds=false
	fLastTimeDyingSoundPlayed=0.0f
	fBulletPassByDelay=0.0f
	fBulletBodyDelay=0.1f
	fPainDeathDelay=0.25f

	// LCD Unit textures
	m_LCDUnit[0]=texture'Engine.LCD_Assault'
	m_LCDUnit[1]=texture'Engine.LCD_Base'
	m_LCDUnit[2]=texture'Engine.LCD_Vehicle'
	m_LCDCircle=texture'Engine.LCD_Circle'	
}
