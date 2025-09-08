class WargamePlayerController extends gbxPlayerController
	config(user);


const MAX_FIRE_PITCH=1536;	// Maximum amount of additive pitch you can give
const HEAVY_TRAUMA_SOUND_DELAY=0.5f;
const GAMMON_BOMB_USE_DIST=400;
const GAMMON_BOMB_MESSAGE_TIME_LIMIT=1.0f;

var gbxStaticView		AimControl;
var Vector				AlternateAim;
var float				YawAdjust, FirePitchAdjust, FirePitchSpeed;
var rotator				ViewChange;
var	Actor				m_aLockedTarget;
var globalconfig bool   NoBodyView;
var float				SprintFovMod;
var float				SprintFovModRate;
var float				AccumulatedSprintFov;

// Variables for use in drawing the crosshair for turreted weapons.
var Vector				CameraLoc;
var Rotator				CameraRot;

var globalconfig float zoom_threshold_speed;  // how fast should the player be moving before zooming out?
var float average_speed;
var float average_speed_time;
var float average_speed_array[10];  // 0.1 seconds per array slot
var int average_speed_oldest;

// Sound variables
var String	ZoomInSoundName;
var String  ZoomOutSoundName;
var Sound	ZoomInSound;
var Sound	ZoomOutSound;

var float	m_flNextStrafeHit;
var float	m_flLastFireTime;

// High Dynamic Range camera config
var globalconfig	Color	HDRGlobalColor;
var globalconfig	float	HDRFilterScalePass1;
var globalconfig	float	HDRFilterScalePass2;
var globalconfig	float	HDRFilterScalePass3;
var globalconfig	bool	bFullTimeHDR;
var globalconfig	bool	bNoHeavyTrauma;
var globalconfig	bool	bDoNotSave;
var globalconfig	float	UseKeyDelay;

var globalconfig bool bCheckpointMemLog;  // how fast should the player be moving before zooming out?

/// Rain control
var bool bIsRaining;				// DON'T SET DIRECTLY! use StartRaining() and StopRaining()
var bool bSuppressRainSounds;
var float NextRainEffect;
var float NextRainExposureUpdate;
var float RainPitchFactor;
var float BaseRainFrequency;
var float RainFrequencyVariance;
var float RainExposureTraceLength;
var float RainExposure;
var float RainExposureUpdateInterval;
var float RainIntensity;
var int RainExposureTestPitch;
var int NumRainExposureTests;
var Range RainParticleCount;

// Rain sound control
const MAX_RAIN_LOOPS = 5;
var float RainLoopVolume;
var int RainLoopHandle[MAX_RAIN_LOOPS];
var Sound RainLoopSound[MAX_RAIN_LOOPS];
var String RainLoopSoundName[MAX_RAIN_LOOPS];
var transient EmitterRain InWorldRainEmitter;

enum BreatheState
{
	Inhaling,
	Exhaling,
	Holding
};

enum RelativeDirection
{
	Left,
	Right,
	Up,
	Down,
	NoDir
};

var string BreatheInhaleSoundName;
var string BreatheExhaleSoundName;
var Sound  BreatheInhaleSound;
var Sound  BreatheExhaleSound;

/////// Breathe vars
// Input variables; all are lerped from Min to Max based on fatigue
var Range BreatheLength;
var Range BreatheHoldLength;
var Range BreatheLengthConsistency;		// 0 - 1 percentage that mucks with the consistency of the breathe pitch
var Range BreatheCrouchModifier;		// Applied to some input variables when crouched in order to decrease breathe effect while crouched

var Range BreatheStandModifierMP;		// Multiplayer wants to tone down breathing when players are standing

// API variables
var float CurrentBreatheStateCounter;	// Total time spent in current breathe state
var float CurrentBreatheStateLength;	// Length of time to spend in the current breathing state
var float PitchAdjustBuffer;		// Keeps track of cumulative pitch adjustments for fine accel/decel
var float YawAdjustBuffer;		// Keeps track of cumulative pitch adjustments for fine accel/decel
var BreatheState CurrentBreatheState;	// Current breathing action
var BreatheState PreviousBreatheState;	// Previous breathing action
var Rotator LastViewRotationCenter;		// Rotator that holds the current view rotation center.
var int BreatheYawTarget;				// Current target yaw of breathing.  This is changed randomly as the view yaw approaches this value.
var RelativeDirection LastYawAdjustDir;		// Keeps track of which way we were traveling the last tick, to see if we pass our mark
var bool bBreatheYawTargetSet;
var vector DeltaBreathe;
var Rotator NewViewRotation;
var int BreatheYawDiff;
var int BreatheYawTargetDist;
var float BreathePitchAttenuation;
var float BreatheYawAttenuation;
///////////

// Bug 8009: Context use message problems for explosives in MP
var gbxGammonBomb	MPExplosive;
var bool			bMPExplosiveMessageActive;

var bool			bLatecomer;		// entered multiplayer game after game started
var bool			bUseDeathCam;
var bool			bAimAssistStickToTargetWhenZoomed;
var bool			bShakeOnDamage;
var bool			bAdjustSprintFov;
var bool			bWaitingForPlayerBreak;
var bool			m_fViewOffsetAbs;
var bool			m_fDisplayUseMessage;
var bool			m_fUseZoomShake;
var bool			bOracleCameraDisabled;

var Rotator			ScriptViewOffset;
var Rotator			ScriptViewRestriction;

var Actor			LookingAtTarget;
var Vector			LookingAtTargetLocation;
var float			m_flBombMessageTime;
var gbxGammonBomb	m_aBombTarget;

var float			m_flUseKeyTimer;

var gbxStatsManager	StatsManager;

// Force the player to look at a particular actor, with a given range of motion
var Actor			ForcedFaceActor;
var float			ForcedFaceViewDiff;
var float			ForcedFaceViewDiffInit;
var float			ForcedFaceTurnRate;
var float			ForcedFaceViewDecelThreshold;
var bool			ForcedFaceAtDest;
var vector			PlayerCamLocation;
var vector			TargetLocation;
var vector			ForcedFaceDeltaTurn;
var rotator			ForcedFaceViewRestriction;

var float			m_flStartDeathCheck;
const DEATH_CHECK_LIMIT = 3.0f;

replication
{
	reliable if ( Role==ROLE_Authority )	// Client Side functions
		ChangeAim, ClientChangeView;

	reliable if ( Role<ROLE_Authority)
		ServerAltAim, ServerSloMo, PlayStartupMessage, ClientSendStats, ClientSendWeapon;

	reliable if ( Role<ROLE_Authority)
		ServerUnStick, ServerChangeLoadout, ServerUpdateStats, ServerGetNextWeaponStats, ServerChangeView;

	// Things the server should send to the client.
	unreliable if( Role==ROLE_Authority )
		ClientPlayTakeHit;
	
	//DS-BEGIN: Notify to the client, so it can force an update to xbox live stats
	reliable if( Role==ROLE_Authority )
		ClientGameStarted;
	//DS-END
}

function ClientMatchStarting()
{
	Super.ClientMatchStarting();

	if (bFullTimeHDR && Level.NetMode != NM_Standalone && !IsSplitScreen())
	{
		MakeHDRHappen();
	}
}

simulated function MakeHDRHappen()
{
	local PlayerController PC;
    local int playerindex;
    
	PC = Level.GetLocalPlayerController();

	Playerindex = 0;
	if ((PC != None) && (PC.Player != None))
	    playerindex = PC.Player.SplitIndex;

	EnableHighDynamicRange( true );

	if( Level.CameraEffectManager[playerindex].CamHighDynamicRangeEffect != None )
	{
		Level.CameraEffectManager[playerindex].CamHighDynamicRangeEffect.LateColor = HDRGlobalColor;
		Level.CameraEffectManager[playerindex].CamHighDynamicRangeEffect.FilterScale[0] = HDRFilterScalePass1;
		Level.CameraEffectManager[playerindex].CamHighDynamicRangeEffect.FilterScale[1] = HDRFilterScalePass2;
		Level.CameraEffectManager[playerindex].CamHighDynamicRangeEffect.FilterScale[2] = HDRFilterScalePass3;
	}
}

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	
	EnableCamRendertarget( true );
	
	if( bFullTimeHDR && Level.NetMode == NM_Standalone)
	{
		MakeHDRHappen();
	}

	LastViewRotationCenter = Rotation;
}

simulated function PostNetBeginPlay()
{
	local int i;

	Super.PostNetBeginPlay();

	// Init rain sounds
	for( i = 0; i < MAX_RAIN_LOOPS; i++ )
	{
		if( RainLoopSoundName[ i ] != "" )
		{
			RainLoopSound[ i ] = Sound( DynamicLoadObject( RainLoopSoundName[ i ], class'Sound' ) );
		}
	}
}

// Local stats related functions

function ServerUpdateStats(TeamPlayerReplicationInfo PRI)
{
	ClientSendStats(PRI,PRI.GoalsScored,PRI.bFirstBlood, PRI.kills,PRI.suicides,PRI.FlagTouches,PRI.FlagReturns,PRI.FlakCount,PRI.ComboCount,PRI.HeadCount);
}

function ServerGetNextWeaponStats(TeamPlayerReplicationInfo PRI, int i)
{
	if ( i >= PRI.WeaponStatsArray.Length )
		return;

	ClientSendWeapon(PRI, PRI.WeaponStatsArray[i].WeaponClass, PRI.WeaponStatsArray[i].kills, PRI.WeaponStatsArray[i].deaths,PRI.WeaponStatsArray[i].deathsholding,i);
}

function ClientSendWeapon(TeamPlayerReplicationInfo PRI, class<Weapon> W, int kills, int deaths, int deathsholding, int i)
{
	PRI.UpdateWeaponStats(PRI,W,Kills,Deaths,DeathsHolding);
	ServerGetNextWeaponStats(PRI,i+1);
}

simulated function ClientSendStats(TeamPlayerReplicationInfo PRI, int newgoals, bool bNewFirstBlood, int newkills, int newsuicides, int newFlagTouches, int newFlagReturns, int newFlakCount, int newComboCount, int newHeadCount)
{
	PRI.GoalsScored = newGoals;
	PRI.bFirstBlood = bNewFirstBlood;
	PRI.Kills = NewKills;
	PRI.Suicides = NewSuicides;
	PRI.FlagTouches = NewFlagTouches;
	PRI.FlagReturns = NewFlagReturns;
	PRI.FlakCount = NewFlakCount;
	PRI.ComboCount = NewComboCount;
	PRI.HeadCount = NewHeadCount;
}

//////// ============= These are just for debugging
/*
simulated exec function SetAdjustStep(float NewStep)
{
	if ( (Pawn!=None) && (gbxWeapon(Pawn.Weapon)!=None) )
		gbxWeapon(Pawn.Weapon).SetAdjustStep(newstep);
}

simulated exec function IncAdjustStep()
{
	if ( (Pawn!=None) && (gbxWeapon(Pawn.Weapon)!=None) )
		gbxWeapon(Pawn.Weapon).IncAdjustStep();
}

simulated exec function DecAdjustStep()
{
	if ( (Pawn!=None) && (gbxWeapon(Pawn.Weapon)!=None) )
		gbxWeapon(Pawn.Weapon).DecAdjustStep();
}

simulated exec function SetAdjustPerson(int NewPerson)
{
	if ( (Pawn!=None) && (gbxWeapon(Pawn.Weapon)!=None) )
		gbxWeapon(Pawn.Weapon).SetAdjustPerson(newPerson);
}

simulated exec function AdjustX(int dir)
{
	if ( (Pawn!=None) && (gbxWeapon(Pawn.Weapon)!=None) )
		gbxWeapon(Pawn.Weapon).AdjustX(dir);
}

simulated exec function AdjustY(int dir)
{
	if ( (Pawn!=None) && (gbxWeapon(Pawn.Weapon)!=None) )
		gbxWeapon(Pawn.Weapon).AdjustY(dir);
}

simulated exec function AdjustZ(int dir)
{
	if ( (Pawn!=None) && (gbxWeapon(Pawn.Weapon)!=None) )
		gbxWeapon(Pawn.Weapon).AdjustZ(dir);
}
*/

/////// ======================================

exec notinship function ShowBeacons()
{
	local gbxBeacons B;

	foreach DynamicActors(class'gbxBeacons',b)
	{

		if ( ( (B.bOptional) && (!b.bEnabled) ) && (b.Team == PlayerReplicationInfo.Team.TeamIndex) )
			B.MakeVisible();
	}
}

exec notinship function UnStick()
{
	ServerUnStick();
}

function ServerUnStick()
{
	local PlayerStart P;


	foreach AllActors(class'PlayerStart',P)
	{
		if (P.TeamNumber == PlayerReplicationInfo.Team.TeamIndex)
		{
			Pawn.Setlocation(P.Location);
			Pawn.SetRotation(P.Rotation);
		}
	}
}

exec notinship function SetServerSloMo(float t)
{
	ServerSloMo(t);
}

function ServerSloMo( float T )
{
	Level.Game.SetGameSpeed(T);
	Level.Game.SaveConfig();
	Level.Game.GameReplicationInfo.SaveConfig();
	log("#### Adjusting GameSpeed to :"$T);
}


exec function lognote(string x)
{
	log(x);
}

function SetRelevantMPExplosive(gbxGammonBomb Explosive)
{
	if (MPExplosive != None && Explosive == None)
	{
		if (bMPExplosiveMessageActive)
		{
			MPExplosive.ClearContextMessage(self);
			bMPExplosiveMessageActive = false;
		}
	}

	MPExplosive = Explosive;
}

function MPExplosiveUsed()
{
	if (!MPExplosive.DisplayContextMessage(self))
	{
		MPExplosive.ClearContextMessage(self);
		bMPExplosiveMessageActive = false;
	}
}

event ServerPlayerTick( float DeltaTime )
{
	local WargamePawn P;

	Super.ServerPlayerTick(DeltaTime);

	P = WargamePawn(Pawn);

	// Need to do fatigue recovery here since the server uses fatigue for everyone
	// However locally controlled controllers will have fatigue recovered in PlayerTick()
	// SJP: Modified to only recover if there is no controller input
	if (P != None && !P.IsLocallyControlled() && ( aForward < 0.01 || aForward > -0.01 || aStrafe < 0.01 || aStrafe > -0.01 ) )
	{
		DoFatigueRecovery( P.FatigueRecovery_Player, DeltaTime );
	}

	if (MPExplosive != None && P != None)
	{
		if (MPExplosive.bBlowingUp)
		{
			SetRelevantMPExplosive(None);
		}
		else if (GameReplicationInfo.GameType != GT_SKIRMISH && !P.IsPawnLookingAtActor(MPExplosive, 0.65f))
		{
			if (bMPExplosiveMessageActive)
			{
				MPExplosive.ClearContextMessage(self);
				bMPExplosiveMessageActive = false;
			}
		}
		else if (!bMPExplosiveMessageActive)
		{
			if (MPExplosive.DisplayContextMessage(self))
			{
				bMPExplosiveMessageActive = true;
			}
		}
	}
}

event PlayerTick(float Delta)
{
	local WargamePawn P;
	local bool ChangeBreatheState, bIsNegative, bDidSubtract;
	local Rotator NewViewRotation;
	//local float BreathePitchAttenuation, BreatheYawAttenuation;
	local float SprintFovDelta;
	local int Random, i;
	local float CurrentBreatheAttenAccel, CurrentBreatheAttenDecel;
	local float ModFatigue, WorkingCrouchMod, cFloat, CalcRainIntensity;
	local RelativeDirection NewYawAdjustDir;
	local gbxWeapon myWeapon;
	local Vector X, Y, Z;

	//	local float flRunRate, flRunPct;

	//local float speed;
	//local int index;
	//local float total_speed;

	// If the Pawn is a player Pawn... Adjust the controller's Rotation

	P = WargamePawn(Pawn);

	if (P!=None)
		P.RestoreViews(Delta);

	Super.PlayerTick(Delta);

	// GBX:naj - added 4/16/03 - to get rid of 'Accessed None's during Matinee.
	if (Pawn == None)
		return;
	// GBX:naj - end added 4/16/03

	if (P != None)
	{
		if( P.bIsSprinting && bAdjustSprintFov )
		{
			if( AccumulatedSprintFov < SprintFovMod )
			{
				SprintFovDelta = Delta * SprintFovModRate;
				AccumulatedSprintFov = FMin( AccumulatedSprintFov + SprintFovDelta, SprintFovMod );
        	    DesiredFOV += SprintFovDelta;
			}
		}
		else if( AccumulatedSprintFov > 0.0 )
		{
			SprintFovDelta = Delta * SprintFovModRate * 2;
			AccumulatedSprintFov = FMax( AccumulatedSprintFov - SprintFovDelta, 0.0 );
			DesiredFOV -= SprintFovDelta;
		}
	}

	////// SJP: Handle rain
	if( bIsRaining )
	{
		//log( self$"::PlayerTick() bIsRaining is true!  Level.TimeSeconds="$Level.TimeSeconds$" NextRainExposureUpdate="$NextRainExposureUpdate );
		
		// No rain in splitscreen!
		if( IsSplitScreen() )
		{
			StopRaining();
		}
		else if( Level.TimeSeconds >= NextRainExposureUpdate )
		{
			//log( self$"::PlayerTick() Time to update rain exposure!" );
			
			NextRainExposureUpdate = Level.TimeSeconds + RainExposureUpdateInterval;
			RainExposure = CalculateRainExposure();
			CalcRainIntensity = RainExposure * RainIntensity;

			//log( self$"::PlayerTick() CalcRainIntensity="$CalcRainIntensity );

			// In world effect
			if( InWorldRainEmitter != None )
			{
				InWorldRainEmitter.SetLocation( Pawn.Location );
			}

			// Sound.  Overlap loops depending on exposure to rain.

			if( !bSuppressRainSounds )
			{
				cFloat = float( MAX_RAIN_LOOPS );

				for( i = 0; i < MAX_RAIN_LOOPS; i++ )
				{
					//log( self$"::PlayerTick() RainLoopHandle[ i ]="$RainLoopHandle[ i ]$" cFloat="$cFloat );
					
					// Too bad zero doesn't actually equal zero
					if( CalcRainIntensity > 0.001 && CalcRainIntensity > ( float( i ) / cFloat ) )
					{
						//log( self$"::PlayerTick() Might play a sound!" );
						if( RainLoopHandle[ i ] < 0 )
						{
							if( RainLoopSound[ i ] != None )
							{
								//log( self$"::PlayerTick() Playing sound "$RainLoopSound[i] );
								RainLoopHandle[ i ] = PlaySound( RainLoopSound[ i ], SLOT_NONE, RainLoopVolume,,,,false );
							}
						}
					}
					else
					{
						//log( self$"::PlayerTick() Might stop a sound!" );
						if( RainLoopHandle[ i ] > 0 )
						{
							//log( self$"::PlayerTick() Stopping sound handle "$RainLoopHandle[i] );
							StopSound( RainLoopHandle[ i ] );
							RainLoopHandle[ i ] = -1;
						}
					}
				}
			}
		}

		// HUD
		GetAxes( GetViewRotation(), X, Y, Z );
		NextRainEffect = NextRainEffect - X.Z * Delta * RainPitchFactor; // Rain frequency varies depending on the player's view pitch
    
		if( RainExposure > 0.0 && Level.TimeSeconds > NextRainEffect )
		{
			NextRainEffect = Level.TimeSeconds + RandRange( 0, RainFrequencyVariance / RainIntensity ) + BaseRainFrequency / RainIntensity;
			CreateHudRainEffect( RandRange( RainParticleCount.Min, RainParticleCount.Max ) * RainExposure );
		}
	}

	////// SJP: Handle delayed actions
	if( PendingDelayedAction != NoAction )
	{
		switch( PendingDelayedAction )
		{
			case ToggleWeaponAfterZoomOut :

				if( !IsZoomed() )
				{
					ToggleWeapon();
					PendingDelayedAction = ZoomInAfterWeaponSwitch;
				}

			break;

			case ToggleWeaponAfterZoomOutAfterFire :
			
				if (!gbxWeapon(Pawn.Weapon).m_fPlayingFire && !gbxWeapon(Pawn.Weapon).IsWeaponFiring())
				{
					ChangeView(0);
					PendingDelayedAction = ToggleWeaponAfterZoomOut;
				}
			
			break;

			case ZoomInAfterWeaponSwitch :

				if( Pawn.Weapon.ClientState == WS_ReadyToFire )
				{
					ChangeView(1);
					PendingDelayedAction = NoAction;
				}

			break;

			case ReloadAfterZoomOut :

				if( !IsZoomed() )
				{
					gbxWeapon(Pawn.Weapon).ReloadWeapon();
					PendingDelayedAction = ZoomInAfterReload;
				}

			break;

			case ZoomInAfterReload :

				if( !Pawn.Weapon.IsReloading() )
				{
					ChangeView(1);
					PendingDelayedAction = NoAction;
				}

			break;

			case PutDownWeaponAfterZoomOut :

				if( !IsZoomed() )
				{
					Pawn.Weapon.PutDown();
					PendingDelayedAction = NoAction;
				}

			break;

			case PutDownWeaponAfterReload :

				if( !Pawn.Weapon.IsReloading() )
				{
					Pawn.Weapon.PutDown();
					PendingDelayedAction = NoAction;
				}

			break;
			
			case PutDownWeaponAfterMelee :
						
				if( !gbxWeapon(Pawn.Weapon).m_fPlayingMelee )
				{
					Pawn.Weapon.PutDown();
					PendingDelayedAction = NoAction;
				}	
			
			break;
		}
	}

	if( gbxWeapon(Pawn.Weapon) != None )
		myWeapon = gbxWeapon(Pawn.Weapon);

	////// SJP: Breathing while zoomed in
	if( DesiredFOV < DefaultFOV && myWeapon != None )
	{
		// Update the current view center
		if( !(aTurn == 0.0 && aLookUp == 0.0) )
		{
			LastViewRotationCenter = Rotation;
		}

		if( CurrentBreatheStateCounter >= CurrentBreatheStateLength )
		{
			ChangeBreatheState = true;
			CurrentBreatheStateCounter = 0.0;
		}
		else
		{
			ChangeBreatheState = false;
		}

		ModFatigue = Cos( (PI / 2.0) * ( 1 - m_flFatigue ) );
		BreatheYawAttenuation = 0;
		BreathePitchAttenuation = 0;
		DeltaBreathe.X = 0;
		DeltaBreathe.z = 0;

		if( Pawn.bIsCrouched )
		{
			WorkingCrouchMod = Lerp( ModFatigue, BreatheCrouchModifier.Min, BreatheCrouchModifier.Max );
		}
		else
		{
			if (Level.NetMode == NM_Standalone)
			{
				WorkingCrouchMod = 1.0;
			}
			else
			{
				WorkingCrouchMod = Lerp( ModFatigue, BreatheStandModifierMP.Min, BreatheStandModifierMP.Max );
			}
		}

		if( CurrentBreatheState == BreatheState.Inhaling || CurrentBreatheState == BreatheState.Exhaling )
		{				
			if( ChangeBreatheState )
			{
				PreviousBreatheState = CurrentBreatheState;
				CurrentBreatheState = BreatheState.Holding;

				if( ModFatigue == 0.0 )
					CurrentBreatheStateLength = BreatheHoldLength.Max;
				else
					CurrentBreatheStateLength = BreatheHoldLength.Min;

			}
			else
			{
				NewViewRotation = Rotation;

				// Add acceleration and deceleration to the motion
				CurrentBreatheAttenAccel = Lerp( 1 - ModFatigue, myWeapon.BreatheProfileClass.default.BreatheAttenAccel.Min, myWeapon.BreatheProfileClass.default.BreatheAttenAccel.Max );
				CurrentBreatheAttenDecel = Lerp( 1 - ModFatigue, myWeapon.BreatheProfileClass.default.BreatheAttenDecel.Min, myWeapon.BreatheProfileClass.default.BreatheAttenDecel.Max );

				if( CurrentBreatheStateCounter / CurrentBreatheStateLength <= CurrentBreatheAttenAccel )
				{
					BreathePitchAttenuation = ComputeAttenuation( CurrentBreatheAttenAccel, CurrentBreatheStateCounter, CurrentBreatheStateLength, true );
				}
				else
				{
					BreathePitchAttenuation = ComputeAttenuation( CurrentBreatheAttenDecel, CurrentBreatheStateCounter, CurrentBreatheStateLength );
				}

				// Pick a random point within the yaw threshold to move the yaw toward, only if the view is still
				if( !bBreatheYawTargetSet )
				{
					Random = rand( Lerp( ModFatigue, myWeapon.BreatheProfileClass.default.BreatheYawLimit.Min, myWeapon.BreatheProfileClass.default.BreatheYawLimit.Max ) * WorkingCrouchMod );
					
					if(  rand( 100 ) > 50 )
						Random *= -1;

					BreatheYawTargetDist = Random;

					if( Abs( BreatheYawTargetDist ) > 0 )
						bBreatheYawTargetSet = true;
				}
				else
				{
					BreatheYawTarget = LastViewRotationCenter.yaw + BreatheYawTargetDist;
					BreatheYawAttenuation = FMax( 0.25, ComputeAttenuation( 1.0 - CurrentBreatheAttenDecel, BreatheYawDiff, Abs(BreatheYawTargetDist), true ) );

					// Determine if we're at the yaw threshold for this breathe
					bDidSubtract = false;
					BreatheYawDiff = NewViewRotation.yaw - BreatheYawTarget;
					if( BreatheYawDiff < 0 ) bIsNegative = true;
					BreatheYawDiff = Abs(BreatheYawDiff);

					if( BreatheYawDiff > 32768 )
					{
						BreatheYawDiff = 65536 - BreatheYawDiff;
						bDidSubtract = true;
					}

					if ( ( bDidSubtract && bIsNegative ) || ( !bDidSubtract && !bIsNegative ) )
					{
						NewYawAdjustDir = RelativeDirection.Left;
					}
					else
					{
						NewYawAdjustDir = RelativeDirection.Right;
					}

					if( LastYawAdjustDir != NewYawAdjustDir )
					{
						bBreatheYawTargetSet = false;
					}
					
					LastYawAdjustDir = NewYawAdjustDir;
				}

				DeltaBreathe.X = WorkingCrouchMod * Delta * Lerp( ModFatigue, myWeapon.BreatheProfileClass.default.BreatheYawAdjustRate.Min, myWeapon.BreatheProfileClass.default.BreatheYawAdjustRate.Max ) * BreatheYawAttenuation;
				DeltaBreathe.Z = WorkingCrouchMod * Delta * Lerp( ModFatigue, myWeapon.BreatheProfileClass.default.BreathePitchAdjustRate.Min, myWeapon.BreatheProfileClass.default.BreathePitchAdjustRate.Max ) * BreathePitchAttenuation;

				// These buffers ensure a smooth rotation as the breathe motion slows down.
				if( DeltaBreathe.X < 1.0 )
				{
					YawAdjustBuffer += DeltaBreathe.X;
					
					if( YawAdjustBuffer >= 1 )
					{
						DeltaBreathe.X = 1;
						YawAdjustBuffer = 0.0;
					}
					else
						DeltaBreathe.X = 0;
				}

				if( DeltaBreathe.Z < 1.0 )
				{
					PitchAdjustBuffer += DeltaBreathe.Z;

					if( PitchAdjustBuffer >= 1 )
					{
						DeltaBreathe.Z = 1;
						PitchAdjustBuffer = 0.0;
					}
					else
						DeltaBreathe.Z = 0;
				}

				if( NewYawAdjustDir == RelativeDirection.Left )
					NewViewRotation.yaw -= DeltaBreathe.X;
				else
					NewViewRotation.yaw += DeltaBreathe.X;

				if( CurrentBreatheState == BreatheState.Inhaling )
				{
					if( ( NewViewRotation.pitch <= 18000 && NewViewRotation.pitch + DeltaBreathe.z <= 18000 ) || 
						( NewViewRotation.pitch >= 49152 && NewViewRotation.pitch + DeltaBreathe.z >= 49152 ) )
					{
						NewViewRotation.pitch += DeltaBreathe.Z;
					}
				}
				else
				{
					if( ( NewViewRotation.pitch <= 18000 && NewViewRotation.pitch - DeltaBreathe.z <= 18000 ) || 
						( NewViewRotation.pitch >= 49152 && NewViewRotation.pitch - DeltaBreathe.z >= 49152 ) )
					{
						NewViewRotation.pitch -= DeltaBreathe.Z;
					}
				}

				SetRotation(NewViewRotation);
			}
		}
		else
		{
			if( ChangeBreatheState )
			{
				if( BreatheExhaleSound == None && BreatheInhaleSound == None && BreatheExhaleSoundName != "" && BreatheInhaleSoundName != "" )
				{
					BreatheExhaleSound = Sound( DynamicLoadObject(BreatheExhaleSoundName, class'Sound') );
					BreatheInhaleSound = Sound( DynamicLoadObject(BreatheInhaleSoundName, class'Sound') );
				}

				if( PreviousBreatheState == BreatheState.Inhaling )
				{
					CurrentBreatheStateLength = Lerp( 1 - ModFatigue, BreatheLength.Min, BreatheLength.Max ) 
						* (1 - FRand() * ( 1 - Lerp( 1 - ModFatigue, BreatheLengthConsistency.Min, BreatheLengthConsistency.Max ) ));

					CurrentBreatheState = BreatheState.Exhaling;

					if( BreatheExhaleSound != None )
						Pawn.PlaySound( BreatheExhaleSound, SLOT_Talk );
				}
				else
				{
					CurrentBreatheStateLength = Lerp( 1 - ModFatigue, BreatheLength.Min, BreatheLength.Max ) 
						* (1 - FRand() * ( 1 - Lerp( 1 - ModFatigue, BreatheLengthConsistency.Min, BreatheLengthConsistency.Max ) ));

					CurrentBreatheState = BreatheState.Inhaling;
					
					if( BreatheInhaleSound != None )
						Pawn.PlaySound( BreatheInhaleSound, SLOT_Talk );
				}

				PreviousBreatheState = BreatheState.Holding;
			}
		}

		CurrentBreatheStateCounter += Delta;
	}
	else
	{
		if( aTurn != 0 || aLookUp != 0 )
		{
			PreviousBreatheState = BreatheState.Exhaling;
			CurrentBreatheState = BreatheState.Holding;
			
			if( ModFatigue == 0.0 )
				CurrentBreatheStateLength = BreatheHoldLength.Max;
			else
				CurrentBreatheStateLength = BreatheHoldLength.Min;

			CurrentBreatheStateCounter = 0.0;
		}
	}

	if (P != None)
	{
		if ( aForward > 0.0 || aForward < 0.0 || aStrafe > 0.0 || aStrafe < 0.0 )
		{
			if (Pawn.bIsSprinting)
			{
				IncreaseFatigue( P.FatigueRate_Sprinting, Delta );
			}
			else if ( VSize( P.Velocity ) > 0.01 )
			{
				if ( P.bIsCrouched )
				{
					IncreaseFatigue( P.FatigueRate_Walking, Delta );
				}
				else
				{
					IncreaseFatigue( P.FatigueRate_Running, Delta );
				}
			}
		}
		else
		{
			DoFatigueRecovery( P.FatigueRecovery_Player, Delta );
		}
	}

// GBX:PAD: This retracts the weapon when running.  I'm taking it out for now since we might want to find a better
// looking way to do things.
/*
	if ((gbxWeapon(P.Weapon) != None) && !P.bIsSprinting)
	{
		speed = VSizeIgnoreZ(Pawn.Velocity);
		
		flRunRate = speed - (P.GroundSpeed * P.WalkingThreshold);
		if (flRunRate > 0)
		{
			flRunPct = flRunRate / (P.GroundSpeed - (P.GroundSpeed * P.WalkingThreshold));
			gbxWeapon(P.Weapon).m_flBaseOffset = flRunPct * P.RUN_WEAPON_RETRACT;
//			log(self$".PlayerTick() - "$speed$" - "$flRunRate$" - "$flRunPct$" - "$P.GroundSpeed$" - "$P.WalkingThreshold);
		}
		else
		{
			gbxWeapon(P.Weapon).m_flBaseOffset = 0.0f;
		}
	}
*/
	// GBX:PAD: We don't want the view to automatically zoom out when the player moves any more.  If we ever do put
	// this back in, note that the current code doesn't check to see if one is in a zoomed out state, so it constantly
	// tries to zoom out and messes up firing the weapon.
/*
	average_speed += speed * Delta;

	if (average_speed_time < Level.TimeSeconds)  // time to store the average velocity?
	{
		average_speed_time = Level.TimeSeconds + 0.1;
		average_speed_array[average_speed_oldest] = average_speed;
		average_speed_oldest = (average_speed_oldest + 1) % 10;
		average_speed = 0.0f;

		total_speed = 0.0f;
		for (index = 0; index < 10; index++)
			total_speed += average_speed_array[index];

		if ((total_speed > zoom_threshold_speed) && P.bWeaponDrawn)
		{
			// automatically zoom out of down-the-sight mode if moving too fast
			ChangeView(0);
		}
	}
*/
	if (!(Level.m_fIsDemo))
	{
		// GBX:naj - Activate the AI Debug Camera.
		if ( (bXButton == 1) && (bAButton == 1 ))
		{
			ConsoleCommand( "ActivateAIDebugCam" );
		}
	}

	if (LookingAtTarget != None)
	{
		if ((Level.TimeSeconds - m_flBombMessageTime) > GAMMON_BOMB_MESSAGE_TIME_LIMIT)
		{
			Pawn.ReceiveLocalizedMessage(class'gbxWeaponPickupMessage', -1);
			Pawn.ReceiveLocalizedMessage(class'gbxWeaponRestockMessage', -1);
			Pawn.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -1);  // remove the message from the HUD
			LookingAtTarget = None;
		}
	}
	
	if ((bXButton == 1) && gbxPawn(Pawn).m_fPrimaryWeaponSelect)
	{
		if ((Level.TimeSeconds - m_flUseKeyTimer) > UseKeyDelay)
		{
			UseKeyUp();
		}
	}
}

exec function RefreshHealth()
{
	if( Level.NetMode == NM_Standalone )
	{
		Pawn.Health = Pawn.default.Health;
	}
}

function ClampFatigueSpecial()
{
	if ( GameReplicationInfo.GameType != GT_MULTIPLAYER )
	{
		m_flFatigue = FClamp( m_flFatigue, 0.1, 1.0 );
	}
	else
	{
		m_flFatigue = FClamp( m_flFatigue, 0.0, 1.0 );
	}
}

simulated function StartRaining( optional float Intensity, optional bool bNoSound )
{
	//log( self$"::StartRaining("$Intensity$","$bNoSound$")" );
	
	if( bIsRaining )
	{
		//log( self$"::StartRaining("$Intensity$","$bNoSound$") Bailing since bIsRaining is already true!" );
		
		return;
	}

	if( Intensity > 0.0 )
	{
		AdjustRainIntensity( Intensity );
	}

	//log( self$"::StartRaining("$Intensity$","$bNoSound$") InWorldRainEmitter="$InWorldRainEmitter );

	if( InWorldRainEmitter == None )
	{
		//log( self$"::StartRaining("$Intensity$","$bNoSound$") Spawned rain emitter: InWorldRainEmitter="$InWorldRainEmitter );
		InWorldRainEmitter = Spawn( class'EmitterRain', self );
		InWorldRainEmitter.SetLocation( Pawn.Location );
		Log( "*****SJP: "$self$" spawned "$InWorldRainEmitter, 'SJP' );
	}

	ResetRainSounds();	
	bIsRaining = true;
	bSuppressRainSounds = bNoSound;
}

// Adjust the rain effect frequency
// 1.0 = MAX
simulated function AdjustRainIntensity( float Intensity )
{
	RainIntensity = FClamp( Intensity, 0.0, 1.0 );
	InWorldRainEmitter.AdjustRainIntensity( Intensity );
	NextRainEffect = 0.0;
}

simulated function StopRaining()
{
	ResetRainSounds();
	InWorldRainEmitter.Destroy();
	InWorldRainEmitter = None;
	bIsRaining = false;
	bSuppressRainSounds = default.bSuppressRainSounds;
}

simulated function ResetRainSounds()
{
	local int i;
	
	//log( self$"::ResetRainSounds()" );

	for( i = 0; i < MAX_RAIN_LOOPS; i++ )
	{
		if( RainLoopHandle[ i ] > 0 )
		{
			//log( self$"::ResetRainSounds() Stopping sound handle "$RainLoopHandle[i] );
			StopSound( RainLoopHandle[ i ] );
		}

		RainLoopHandle[ i ] = -1;
	}
}

function UpdateRotation(float DeltaTime, float maxPitch)
{
	local rotator newRotation, ViewRotation, IdealRotation;
	local Actor ViewActor;
	local Vector CrossVector, NewTargetVector;
	local float Atten;
	local int YawDist, PitchDist;
	local int DistToUp, DistToDown;
//	local WargamePawn	P;

	if (gbxPawn(Pawn) != None)
	{
		if( gbxPawn(Pawn).bAttachCamToHead )
			return;
	}

	if ( bInterpolating || ((Pawn != None) && Pawn.bInterpolating) )
	{
		ViewShake(deltaTime);
		return;
	}

	if (m_fUseZoomShake)
	{
		return;
	}
	
	if ((gbxPawn(Pawn) != None) && gbxPawn(Pawn).bScriptedCamInHead)
	{
		ViewRotation = ScriptViewOffset;

		TurnTarget = None;
		bRotateToDesired = false;
		bSetTurnRot = false;
		ViewRotation.Yaw += DeltaTime * aTurn;
		ViewRotation.Pitch += DeltaTime * aLookUp;
		
		if (ViewRotation.Pitch > ScriptViewRestriction.Pitch)	// Roughly 30 degrees
			ViewRotation.Pitch = ScriptViewRestriction.Pitch;
		else if (ViewRotation.Pitch < -ScriptViewRestriction.Pitch)
			ViewRotation.Pitch = -ScriptViewRestriction.Pitch;

		if (ViewRotation.Yaw > ScriptViewRestriction.Yaw)	// Roughly 30 degrees
			ViewRotation.Yaw = ScriptViewRestriction.Yaw;
		else if (ViewRotation.Yaw < -ScriptViewRestriction.Yaw)
			ViewRotation.Yaw = -ScriptViewRestriction.Yaw;

		ScriptViewOffset = ViewRotation;
		if (m_MatineeScript != None)
			m_MatineeScript.ScriptViewOffset = ScriptViewOffset;
	}
	else if( ForcedFaceActor != None )
	{
		PlayerCalcView( ViewActor, PlayerCamLocation, ViewRotation );

		// SJP: Forced Facing Actor
		TurnTarget = None;
		bRotateToDesired = false;
		bSetTurnRot = false;

		TargetLocation = ForcedFaceActor.Location;

		if( ForcedFaceActor.IsA('Pawn') )
		{
			 TargetLocation += Pawn(ForcedFaceActor).EyePosition();
		}

		if( !ForcedFaceAtDest )
		{
			// Vector from target to player's aim vector; shortest distance
			CrossVector = ( PlayerCamLocation + Vector( ViewRotation ) * VSize( TargetLocation - PlayerCamLocation ) ) - TargetLocation;

			// shortest distance
			ForcedFaceViewDiff = VSize( CrossVector );

			if( ForcedFaceViewDiffInit == 0.0 )
			{
				ForcedFaceViewDiffInit = ForcedFaceViewDiff;
			}

			if( ForcedFaceViewDiff > 1.0 )
			{
				// Slow down the rotation as it approaches the target
				Atten = ComputeAttenuation( ForcedFaceViewDecelThreshold, ForcedFaceViewDiffInit - ForcedFaceViewDiff, ForcedFaceViewDiffInit );

				ForcedFaceDeltaTurn = Normal( CrossVector ) * ( ForcedFaceViewDiff - DeltaTime * ForcedFaceTurnRate * Atten );

				// New aim target is a point toward the TargetLocation along CrossVector
				NewTargetVector = TargetLocation + ForcedFaceDeltaTurn;

				// New view rotation is the line from the player's camera location to NewTargetVector
				ViewRotation = Rotator( NewTargetVector - PlayerCamLocation );
			}
			else
			{
				ForcedFaceAtDest = true;
			}
		}
		else
		{
			IdealRotation = Rotator( TargetLocation - PlayerCamLocation );

			YawDist = abs( AngleDiff( IdealRotation.yaw, ViewRotation.yaw ) );
			PitchDist = abs( AngleDiff( IdealRotation.pitch, ViewRotation.pitch ) );

			// Don't attenuate look speed if we're moving toward the ideal rotation
			if( abs( AngleDiff( IdealRotation.yaw, ViewRotation.yaw + DeltaTime * aTurn ) ) < YawDist )
				YawDist = 0;

			if( abs( AngleDiff( IdealRotation.pitch, ViewRotation.pitch + DeltaTime * aLookUp ) ) < PitchDist )
				PitchDist = 0;

			// Attenuate look speed based on how close we are to the limits
			ViewRotation.yaw += DeltaTime * aTurn * ComputeAttenuation( 0.75, YawDist, ForcedFaceViewRestriction.yaw ); 
			ViewRotation.pitch += DeltaTime * aLookUp * ComputeAttenuation( 0.75, PitchDist, ForcedFaceViewRestriction.pitch );
			
			// Normal view clamping stuff
			ViewRotation.Pitch = ViewRotation.Pitch & 65535;

			If ((ViewRotation.Pitch > 18000) && (ViewRotation.Pitch < 49152))
			{
				DistToUp = ViewRotation.Pitch - 18000;
				DistToDown = 49152 - ViewRotation.Pitch;

				if( DistToUp < DistToDown )
					ViewRotation.Pitch = 18000;
				else
					ViewRotation.Pitch = 49152;
			}
		}

		SetRotation( ViewRotation );
	}
	else
	{
		ViewRotation = Rotation;
		DesiredRotation = ViewRotation; //save old rotation

		TurnTarget = None;
		bRotateToDesired = false;
		bSetTurnRot = false;
//		if (Level.m_bFadeScreen == 0)
		// GBX:PAD: If the map is in fade start black mode, then go ahead and pre-empt mouse input so that they
		// will hopefully not be looking at their feet when the map starts.
//		if (!(Level.IsMenuMap()) && ((Level.NetMode != NM_StandAlone) || (Level.m_bFadeScreen != 3)))
		if ((Level.NetMode != NM_StandAlone) || (Level.m_bFadeScreen != 3))
		{
			ViewRotation.Yaw += DeltaTime * aTurn;
			ViewRotation.Pitch += DeltaTime * aLookUp;
		}
		
		ViewRotation.Pitch = ViewRotation.Pitch & 65535;

		if ((ViewRotation.Pitch > 18000) && (ViewRotation.Pitch < 49152))
		{
			DistToUp = ViewRotation.Pitch - 18000;
			DistToDown = 49152 - ViewRotation.Pitch;

			if( DistToUp < DistToDown )
				ViewRotation.Pitch = 18000;
			else
				ViewRotation.Pitch = 49152;
		}


		SetRotation(ViewRotation);
	}

	ViewShake(deltaTime);
	ViewFlash(deltaTime);

	if ( !bRotateToDesired && (Pawn != None) && (!bFreeCamera || !bBehindView) && !gbxPawn(Pawn).bScriptedCamInHead )
	{
		NewRotation = ViewRotation;
		NewRotation.Roll = Rotation.Roll;

		Pawn.FaceRotation(NewRotation, deltatime);
	}
}

event bool IsZoomed()
{
	local gbxPawn gbxP;

	if( gbxPawn(Pawn) != None )
	{
		gbxP = gbxPawn(Pawn);
		if ( gbxP.bIsManningTurret )
		{
			return gbxP.Turret.IsZoomed();
		}
		else
		{
			// GBX:PAD: I've changed this since the WAS_Sighted aim state is not necessarily valid for player pawns just
			// yet.  For now, lets just check the weapons aimed state.
//			return gbxP.TestWeaponAimedState( WAS_Sighted );
			if (gbxWeapon(gbxP.Weapon) != None)
			{
				//SDJ 06/26/2004: HACK! The weapon zoom system isn't at all MP friendly.  For remote clients the server doesn't have real
				//                Weapon.m_fZoomed values so it has to guess that a client is zoomed by comparing desiredFOV to defaultFOV,
				//                which are replicated correctly.  This is a quick fix to help players feel better about MP weapon accuracy.
				//                If we ever have time to redo the weapon system for MP then be sure to fix this.
				if (Pawn.IsLocallyControlled())
				{
					return gbxWeapon(gbxP.Weapon).m_fZoomed;
				}
				else
				{
					if (DesiredFov < DefaultFOV)
					{
						return true;
					}
					else
					{
						return false;
					}
				}
			}
		}
	}
	else
	{
		return Super.IsZoomed();
	}
}
function EndZoom()
{
	if( Pawn != None && Pawn.IsHumanControlled() )
		ChangeView(0);
}

event Destroyed()
{
    local gbxVehicle gbxDrivenVehicle;
	local Pawn Driver;

	// Remove the aim control when this controller is destroyed

	if (AimControl!=None)
	{
		Aimcontrol.bActive = false;
		AimControl.Controller = None;
		AimControl.PointingAt = none;
		AimControl.Master.RemoveInteraction(AimControl);
	}

    if ( Pawn != None )
    {
		// If its a vehicle, just destroy the driver, otherwise do the normal.
        gbxDrivenVehicle = gbxVehicle(Pawn);
		if( gbxDrivenVehicle != None )
		{
			Driver = gbxDrivenVehicle.Driver;
			gbxDrivenVehicle.KDriverLeave(true); // Force the driver out of the car
			if ( Driver != None )
			{
				Driver.Health = 0;
				Driver.Died( self, class'Suicided', Driver.Location );
			}
		}
		else
		{
			Pawn.Health = 0;
			Pawn.Died( self, class'Suicided', Pawn.Location );
        }
    }

	Super.Destroyed();
}

// Turns on/off the interaction for dealing with the new aiming system

function ServerAltAim(vector NewAim)
{
	AlternateAim = NewAim;
}

function ChangeAim(bool On)
{
	local Interaction Intr;

	if (AimControl==None)
	{
		intr = Player.InteractionMaster.AddInteraction("gbxBase.gbxStaticView",Player);
		AimControl = gbxStaticView(intr);
		AimControl.Controller = self;
	}

	if (!On)
	{
		log("#### Changing State to Player Walking");

		GotoState('PlayerWalking');
		AimControl.DeActivate();
		ViewChange = rotator(vect(0,0,0));
	}
	else
	{
		AimControl.Activate();
	}
}

function Deploy()
{
	GotoState('Deployed');
}

// ====================================================================
// When Deployed, the player is locked in a given location.  The Crosshair is unlocked
// and can be used to target anything on the screen.
// ====================================================================

state Deployed
{
	function Deploy();

	function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
	{
		local gbxPawn WP;

		Pawn.Acceleration = Vect(0,0,0);
		WP = gbxPawn(Pawn);
		if (WP!=None)
		{
			if (bDuck==1)
			{
				WP.ShouldUnCrouch();
			}
		}
	}

	function PlayerMove( float DeltaTime )
	{
		local vector X,Y,Z, NewAccel;
		local eDoubleClickDir DoubleClickMove;
		local rotator OldRotation;

		if (bWaitingForPlayerBreak || ((gbxHUD(MyHUD) != None) && (gbxHUD(MyHUD).m_eHudMode != 0)))
			return;
			
		GetAxes(Pawn.Rotation,X,Y,Z);

		// Update acceleration.

		NewAccel = vect(0,0,0);
		OldRotation = Rotation;

		if (AimControl!=None)
		{
			ServerAltAim(AimControl.AimTarget);
		}

 		if ( Role < ROLE_Authority ) // then save this move and replicate it
 			ReplicateMove(DeltaTime, NewAccel, DoubleClickMove, OldRotation - Rotation);
 		else
			ProcessMove(DeltaTime, NewAccel, DoubleClickMove, OldRotation - Rotation);

	}

	function BeginState()
	{
		YawAdjust = 0;
	}

	function EndState()
	{
		YawAdjust = 0;
	}

	function CalcFirstPersonView( out vector CameraLocation, out rotator CameraRotation )
	{
		Super.CalcFirstPersonView(CameraLocation, CameraRotation);
		CameraRotation += ViewChange;
	}
}

//*********************************************************
//	GetCameraLoc
//*********************************************************
function Vector GetCameraLoc() {
	return vect(0,0,0);
}

//*********************************************************
//	ResetCameraOrientation
//*********************************************************
function ResetCameraOrientation(Vector GunPosition, Rotator GunRot, bool bDirectView) {}

exec notinship function NextSkill()
{
	if (WargamePawn(Pawn) != None)
		WargamePawn(Pawn).NextSkill();
}

exec notinship function PrevSkill()
{
	if (WargamePawn(Pawn) != None)
		WargamePawn(Pawn).PrevSkill();
}

function ServerUse()
{
	local Actor A;
	local InfantryUSA	P, ClosestPawn;
	local int	nTouched;
	local float flDistance, flShortestDistance;
	local Vector			EyeLoc;
	local Vehicle DrivenVehicle, EntryVehicle, V;
	local gbxVehicle gbxDrivenVehicle, gbxEntryVehicle, gbxV;
	local bool bDrivingVehicle;

	if ( Role < ROLE_Authority )
		return;

	if ( Level.Pauser == PlayerReplicationInfo )
	{
		SetPause(false);
		return;
	}

	if (Pawn == None)
		return;

	if( OracleCam != None && OracleCam.IsActive() )
		return;

	bDrivingVehicle = false;
	if ( (gbxVehicle(Pawn) != None) || (Vehicle(Pawn) != None) )
		bDrivingVehicle = true;

	nTouched = 0;

	if (!bDrivingVehicle)  // skip use check on other items if driving a vehicle...
	{
		// Send the 'DoUse' event to each actor player is touching.
		ForEach Pawn.TouchingActors(class'Actor', A)
		{
			//Log( A $ " used by " $ Pawn.name );
			if (A.UsedBy(Pawn))
			{
				//Log( A $ " was used by " $ Pawn.name );
				nTouched++;
			}
		}

		if ((gbxWeapon(Pawn.Weapon) != None) && (Viewport(Player) == None))
		{
			gbxWeapon(Pawn.Weapon).CalcOffsetWeaponCollision();
		}
		if (LookingAtTarget != None)
		{
			if (LookingAtTarget.IsA('gbxRestockWeaponsCrate') || LookingAtTarget.IsA('gbxRestockUsableCrate') || Pawn.IsPawnFacingActor(LookingAtTarget, 0.5))
			{
				LookingAtTarget.UsedBy(Pawn);
				nTouched++;
			}
		}

/*
//CRG - Moved Reloading to own key.
		// Check for reloading before use of friendlys, but after actor uses -BB 
		if (Pawn.Weapon != None)
		{	
			if((Pawn.Weapon.ClipAmt != Pawn.Weapon.AmmoClipSize) && (Pawn.Weapon.Ammo[0].AmmoAmount!=0) && nTouched==0)
			{
				if ( (Pawn != None) && (Pawn.Weapon != None) )
				{
					Pawn.Weapon.ClientForceReload();
					return;
				}
			}
		}
*/
		//SDJ 07/03/2004: Disable context use of friendly soldiers in MP.
		if (Level.Game.IsA('WargameSinglePlayer'))
		{
			flShortestDistance = 250;
			ForEach AllActors(class'InfantryUSA', P)
			{
				EyeLoc = P.Location + P.EyePosition();
				flDistance = VSize((Pawn.Location + Pawn.EyePosition()) - EyeLoc);
				if (Pawn.IsPawnFacingActor(P, 0.5) && (flDistance <= flShortestDistance) )  // about 60 degrees from straight ahead
				{
					ClosestPawn = P;
					flShortestDistance = flDistance;
				}
			}
			if (ClosestPawn != None)
				if (ClosestPawn.UsedBy(Pawn))
					nTouched++;
		}
	}

	if (nTouched == 0)
	{
		DrivenVehicle = Vehicle(Pawn);
		if( DrivenVehicle != None )
		{
			DrivenVehicle.KDriverLeave(false);
			return;
		}

	    // Check for nearby vehicles
    	ForEach Pawn.VisibleCollidingActors(class'Vehicle', V, VehicleCheckRadius)
	    {
    	    // Found a vehicle within radius
        	EntryVehicle = V.FindEntryVehicle(Pawn);
	        if (EntryVehicle != None && EntryVehicle.TryToDrive(Pawn))
    	        return;
	    }

		gbxDrivenVehicle = gbxVehicle(Pawn);
		if( gbxDrivenVehicle != None )
		{
			gbxDrivenVehicle.KDriverLeave(false);
			return;
		}

	    // Check for nearby gbxVehicles
    	ForEach Pawn.VisibleCollidingActors(class'gbxVehicle', gbxV, VehicleCheckRadius)
	    {
    	    // Found a vehicle within radius
        	gbxEntryVehicle = gbxV.FindEntryVehicle(Pawn);
    	    if (gbxEntryVehicle != None && gbxEntryVehicle.TryToDrive(Pawn))
	            return;
	    }
	}

	if (nTouched == 0)
	{
		if (gbxPawn(Pawn).m_fTrophySelect)
			PickupItem();
			
// Reload moved to own key - CRG			
//		else if ( (Pawn != None) && (Pawn.Weapon != None) ) 
//			Pawn.Weapon.ClientForceReload();
	}

//	Jump();
}


function serverReload()
{
	// Do not need to check for ammo here, that is done in force reload.
	if((Pawn != None) && (Pawn.Weapon != None))
		Pawn.Weapon.ClientForceReload();
}


/* UseKey()
- The player has hit the use key
*/
exec function UseKey()
{
//	if ((Pawn.Health <= 0) && !MyHUD.bHideHUD)
//	{
//		ConsoleCommand( "reconnect" );
//		return;
//	}

	if (gbxHUD(MyHud) != None)
	{
		if (gbxHUD(MyHud).m_eHudMode != HudModeNormal)
			gbxHUD(MyHud).UseKey();
		else if (!bLockedMovement)
			if (gbxPawn(Pawn).m_fPrimaryWeaponSelect)
				ThrowWeapon();
			else
				ServerUse();
	}
	else
		ServerUse();
}

/* UseKeyDown()
- The player has pressed down the use key
*/
exec function UseKeyDown()
{
	if ( IsOrdering() )  // is order command ring currently shown?
	{
		CancelOrderIcon();    // user want to cancel the order
		return;
	}

	m_flUseKeyTimer = Level.TimeSeconds;
}

exec function UseKeyUp()
{
	// GBX:PAD: Prevent calling this function again if we let the timout handle the use key up event.
	if (m_flUseKeyTimer < 0.0f)
	{
		return;
	}
	
	if (((Level.TimeSeconds - m_flUseKeyTimer) > UseKeyDelay) && gbxPawn(Pawn).m_fPrimaryWeaponSelect)
	{
		ThrowWeapon();
	}
	else
	{
		if (gbxHUD(MyHud) != None)
		{
			if (gbxHUD(MyHud).m_eHudMode != HudModeNormal)	
				gbxHUD(MyHud).UseKey();
			else if (!bLockedMovement)
				ServerUse();
		}
		else
			ServerUse();		
	}
	m_flUseKeyTimer = -1.0f;
}



exec function ReloadKey()
{
	if ( IsOrdering() )  // is order command ring currently shown?
	{
		CancelOrderIcon();    // user want to cancel the order
		return;
	}
	ServerReload();
}


// The player wants to fire weapon.
exec function Fire( optional float F )
{
//	if (Pawn.Health <= 0)
//	{
//		ConsoleCommand( "reconnect" );
//		return;
//	}

	if (gbxHUD( MyHUD ) != None)
	{
		if (gbxHUD( MyHUD ).m_eHudMode != HudModeNormal)
		{
			UseKey();
			return;
		}
	}

	// This code is kinda whacky, basically in singleplayer we want to return 
	// immediatley if bLockedMovement is true.  But in multiplayer we need to
	// call PlayerController's Fire function first, then we can return.
	if ( Level.NetMode != NM_LISTENSERVER && Level.NetMode != NM_CLIENT )
	{
		if (bLockedMovement)
		{
			return;
		}
	}

	Super.Fire( F );

	if ( Level.NetMode == NM_LISTENSERVER || Level.NetMode == NM_CLIENT )
	{
		if (bLockedMovement)
		{
			return;
		}
	}

	m_flLastFireTime = Level.TimeSeconds;

	if (WargamePawn(Pawn) != None && !IsZoomed() )
	{
		WargamePawn(Pawn).SetWeaponAimedState( WAS_Sighted ); // GBX:naj - 3/24/04
		Pawn.flLastAimedStateChange = Level.TimeSeconds;
	}
}

// The player wants to fire secondary item.
exec function FireSecondary( optional float F )
{
	if (bLockedMovement)
		return;

	if ( Level.Pauser == PlayerReplicationInfo )
	{
		SetPause(false);
		return;
	}
	if (WargamePawn( Pawn ) != None)
		WargamePawn( Pawn ).FireSecondary( F );
}

// Player movement.
// Player Standing, walking, running, falling.
state PlayerWalking
{
	function PlayerMove( float DeltaTime )
	{
		if (bWaitingForPlayerBreak || ((gbxHUD(MyHUD) != None) && (gbxHUD(MyHUD).m_eHudMode != 0)))
			return;
			
		Super.PlayerMove( DeltaTime );
	}
/*
	function PlayerMove( float DeltaTime )
	{
		if (gbxHUD(MyHud) != None)
		{
			if ((gbxHUD(MyHud).m_eHudMode != HudModeNormal) && (m_flNextStrafeHit < Level.TimeSeconds))
			{
				if (aStrafe > 500)
					gbxHUD(MyHud).MoveSelectRight();
				else if (aStrafe < -500)
					gbxHUD(MyHud).MoveSelectLeft();
				if (aForward > 200)
					gbxHUD(MyHud).MoveSelectUp();
				else if (aForward < -200)
					gbxHUD(MyHud).MoveSelectDown();
				m_flNextStrafeHit = Level.TimeSeconds + 0.250000;
			}
		}

		Super.PlayerMove( DeltaTime );
	}
*/
	function BeginState()
	{
       	DoubleClickDir = DCLICK_None;
       	bPressedJump = false;
       	GroundPitch = 0;
		if ( Pawn != None )
		{
			if ( Pawn.Mesh == None )
				Pawn.SetMesh();
			Pawn.ShouldCrouch(false);
			if (Pawn.Physics != PHYS_Falling && Pawn.Physics != PHYS_Karma) // FIXME HACK!!!
			{
//				Pawn.SetPhysics(PHYS_RootMotion);
//				Pawn.LockRootMotion(1);
				Pawn.SetPhysics(PHYS_Walking);
			}
		}
	}

	function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
	{
		//// SJP - Double Run-Click Sprinting
		// Enable sprinting on double click
		// Update: 11/14/03 - boo hoo, nobody likes this
		//if( DoubleClickMove == eDoubleClickDir.DCLICK_Forward && WargamePawn(Pawn) != None )
		//	WargamePawn(Pawn).SetSprinting(true);

		// Disable sprinting when releasing run
		//if( Pawn.bIsSprinting && VSize(NewAccel) < Pawn.GroundSpeed * 0.95 && WargamePawn(Pawn) != None )
		//	WargamePawn(Pawn).SetSprinting(false);
		////

		if (bLockedMovement)
			Super.ProcessMove( DeltaTime, vect( 0, 0, 0 ), DCLICK_None, DeltaRot );
		else
			Super.ProcessMove( DeltaTime, NewAccel, DoubleClickMove, DeltaRot );
	}
}

// Player movement.
// Player Driving a Karma vehicle.
state PlayerDriving
{
ignores SeePlayer, HearNoise, Bump;

    function ProcessMove(float DeltaTime, vector NewAccel, eDoubleClickDir DoubleClickMove, rotator DeltaRot)
    {

    }

	// Set the throttle, steering etc. for the vehicle based on the input provided
	function ProcessDrive(float InForward, float InStrafe, float InUp, bool InJump)
	{
		local gbxVehicle gbxCurrentVehicle;

	    gbxCurrentVehicle = gbxVehicle(Pawn);

        if(gbxCurrentVehicle == None)
            return;

		//log("Forward:"@InForward@" Strafe:"@InStrafe@" Up:"@InUp);

		gbxCurrentVehicle.Throttle = FClamp( InForward/5000.0, -1.0, 1.0 );
		gbxCurrentVehicle.Steering = FClamp( -InStrafe/5000.0, -1.0, 1.0 );
		gbxCurrentVehicle.Rise = FClamp( InUp/5000.0, -1.0, 1.0 );
	}

    function PlayerMove( float DeltaTime )
    {
		local gbxVehicle gbxCurrentVehicle;
		local float NewPing;

		gbxCurrentVehicle = gbxVehicle(Pawn);

		// update 'looking' rotation
        UpdateRotation(DeltaTime, 2);

        // TODO: Don't send things like aForward and aStrafe for gunners who don't need it
		// Only servers can actually do the driving logic.
        if (Role < ROLE_Authority )
        {
			if ( (Level.TimeSeconds - LastPingUpdate > 4) && (PlayerReplicationInfo != None) && !bDemoOwner )
			{
				LastPingUpdate = Level.TimeSeconds;
				NewPing = float(ConsoleCommand("GETPING"));
				if ( ExactPing < 0.006 )
					ExactPing = FMin(0.1,0.001 * NewPing);
				else
					ExactPing = 0.99 * ExactPing + 0.0001 * NewPing;
				PlayerReplicationInfo.Ping = Min(250.0 * ExactPing, 255);
				PlayerReplicationInfo.bReceivedPing = true;
				OldPing = ExactPing;
				ServerUpdatePing(1000 * ExactPing);
			}
            if (!bSkippedLastUpdate &&                              // in order to skip this update we must not have skipped the last one
                (Player.CurrentNetSpeed < 10000) &&                 // and netspeed must be low
                (Level.TimeSeconds - ClientUpdateTime < 0.0222) &&  // and time since last update must be short
                bPressedJump == bLastPressedJump &&                 // and update must not contain major changes
                aUp - aLastUp < 0.01 &&                             // "
                aForward - aLastForward < 0.01 &&                   // "
                aStrafe - aLastStrafe < 0.01                        // "
               )
            {
//                log("!bSkippedLastUpdate: "$!bSkippedLastUpdate);
//                log("(Player.CurrentNetSpeed < 10000): "$(Player.CurrentNetSpeed < 10000));
//                log("(Level.TimeSeconds - ClientUpdateTime < 0.0222): "$(Level.TimeSeconds - ClientUpdateTime < 0.0222)$"  - "$Level.TimeSeconds - ClientUpdateTime);
//                log("bPressedJump == bLastPressedJump: "$bPressedJump == bLastPressedJump);
//                log("aUp - aLastUp < 0.01: "$aUp - aLastUp < 0.01);
//                log("aForward - aLastForward < 0.01: "$aForward - aLastForward < 0.01);
//                log("aStrafe - aLastStrafe < 0.01: "$aStrafe - aLastStrafe < 0.01);

                bSkippedLastUpdate = True;
                return;
            }
            else
            {
                bSkippedLastUpdate = False;
                ClientUpdateTime = Level.TimeSeconds;

                // Save Move
                bLastPressedJump = bPressedJump;
                aLastUp = aUp;
                aLastForward = aForward;
                aLastStrafe = aStrafe;

                if (gbxCurrentVehicle != None)
                {
                    gbxCurrentVehicle.Throttle = FClamp( aForward/5000.0, -1.0, 1.0 );
                    gbxCurrentVehicle.Steering = FClamp( -aStrafe/5000.0, -1.0, 1.0 );
                    gbxCurrentVehicle.Rise = FClamp( aUp/5000.0, -1.0, 1.0 );
                }

                ServerDrive(aForward, aStrafe, aUp, bPressedJump, (32767 & (Rotation.Pitch/2)) * 32768 + (32767 & (Rotation.Yaw/2)));
            }
        }
		else
			ProcessDrive(aForward, aStrafe, aUp, bPressedJump);

		// If the vehicle is being controlled here - set replicated variables.
		if (gbxCurrentVehicle != None)
		{
			if(bFire == 0 && gbxCurrentVehicle.bWeaponIsFiring)
				gbxCurrentVehicle.ClientVehicleCeaseFire(False);

			if(bAltFire == 0 && gbxCurrentVehicle.bWeaponIsAltFiring)
				gbxCurrentVehicle.ClientVehicleCeaseFire(True);
		}
    }

	function BeginState()
	{
		PlayerReplicationInfo.bReceivedPing = false;
		CleanOutSavedMoves();
	}

	function EndState()
	{
		CleanOutSavedMoves();
	}
}

function ServerChangeView( bool bFirstPerson )
{
	local int index;
	local float ZoomFOV;

	if ( bLockedMovement )
		return;

	if ((WargamePawn(Pawn) != None) && (gbxWeapon(Pawn.Weapon) != None))
	{
		if ( PendingDelayedAction != ReloadAfterZoomOut && (gbxWeapon(Pawn.Weapon).IsWeaponFiring() || gbxWeapon(Pawn.Weapon).IsReloading()) )
			return;
		if (!gbxWeapon(Pawn.Weapon).CanZoom())
			return;

		ZoomFOV = DefaultFOV - gbxWeapon(Pawn.Weapon).ZoomFovMod;
	}
	else
	{
		return;
	}

	if(Pawn.bIsSprinting && bFirstPerson)
	{
		ToggleSprinting();
	}

	// clear the auto-zoom out average speed array...
	for (index = 0; index < 10; index++)
		average_speed_array[index] = 0.0f;

	if (bBehindView)
	{
		if (bFirstPerson)
		{
			if (WargamePawn(Pawn) != None)
			{
				WargamePawn(Pawn).SetWeaponAimedState( WAS_Sighted );
				Pawn.flLastAimedStateChange = Level.TimeSeconds;
			}
		}
		else
		{
			if (WargamePawn(Pawn) != None)
			{
				WargamePawn(Pawn).SetWeaponAimedState( WAS_Sighted ); // GBX:naj - 3/24/04
				Pawn.flLastAimedStateChange = Level.TimeSeconds;
			}
		}
	}
	else
	{
		if (bFirstPerson)
		{
			DesiredFOV = ZoomFOV;
			gbxWeapon(Pawn.Weapon).DisplayFOV = gbxWeapon(Pawn.Weapon).Default.DisplayFOV - gbxWeapon(Pawn.Weapon).ZoomDisplayFovMod;
		}
		else
		{
			DesiredFOV = DefaultFOV;
			gbxWeapon(Pawn.Weapon).DisplayFOV = gbxWeapon(Pawn.Weapon).Default.DisplayFOV;
		}
	}
}

simulated function ClientChangeView( int nFirstPerson )
{
	local bool bFirstPerson;
	local int index;
	local float ZoomFOV;

	if ( bLockedMovement )
		return;

	if ( Level.Pauser == PlayerReplicationInfo ) // Dont change view while paused.
		return;
		
	if ((WargamePawn(Pawn) != None) && (gbxWeapon(Pawn.Weapon) != None))
	{
		if( gbxWeapon(Pawn.Weapon).m_fPlayingFire )	// RSC: added to prevent player from zooming to skip fire animation - BUG #1135
			return;

		if (!gbxWeapon(Pawn.Weapon).m_fCanZoom )
		{
			return;
		}
		if ( PendingDelayedAction != ReloadAfterZoomOut && (gbxWeapon(Pawn.Weapon).IsWeaponFiring() || gbxWeapon(Pawn.Weapon).IsReloading()) )
		{
			return;
		}
		if (!gbxWeapon(Pawn.Weapon).CanZoom())
		{
			return;
		}

		ZoomFOV = DefaultFOV - gbxWeapon(Pawn.Weapon).ZoomFovMod;
		gbxWeapon(Pawn.Weapon).DisplayFOV = gbxWeapon(Pawn.Weapon).Default.DisplayFOV - gbxWeapon(Pawn.Weapon).ZoomDisplayFovMod;
	}
	else
	{
//		ZoomFOV = 35.000;
		//SDJ 05/26/2004: In MP we want to ensure the player is not zoomed in when he doesn't have a weapon, like when he is dead.
		if (Level.NetMode != NM_Standalone)
		{
			DesiredFOV = DefaultFOV;
			gbxWeapon(Pawn.Weapon).DisplayFOV = gbxWeapon(Pawn.Weapon).Default.DisplayFOV;
		}
		return;
	}

	if(Pawn.bIsSprinting && nFirstPerson > 0)
	{
		ToggleSprinting();
	}

	// clear the auto-zoom out average speed array...
	for (index = 0; index < 10; index++)
		average_speed_array[index] = 0.0f;

	if (nFirstPerson == 2)
	{
		if ( DesiredFOV > ZoomFOV )
			bFirstPerson = true;
		else
			bFirstPerson = false;
	}
	else if (nFirstPerson == 0)
		bFirstPerson = false;
	else
		bFirstPerson = true;

	if ( Pawn.IsA( 'gbxPawn' ) && Pawn.bIsManningTurret )
	{
		if ( !gbxPawn( Pawn ).Turret.IsZoomed() )
			gbxPawn( Pawn ).Turret.PlayZoomIn();
		else
			gbxPawn( Pawn ).Turret.PlayZoomOut();
		
		return;
	}
	if (bBehindView)
	{
		if (bFirstPerson)
		{
			if (WargamePawn(Pawn) != None)
			{
				WargamePawn(Pawn).SetWeaponAimedState( WAS_Sighted );
				Pawn.flLastAimedStateChange = Level.TimeSeconds;
			}
		}
		else
		{
			if (WargamePawn(Pawn) != None)
			{
				WargamePawn(Pawn).SetWeaponAimedState( WAS_Sighted ); // GBX:naj - 3/24/04
				Pawn.flLastAimedStateChange = Level.TimeSeconds;
			}
		}
	}
	else
	{
		if (bFirstPerson)
		{
			//DHW + -- Added to avoid the player zooming while busy (i.e. swapping weapons) bug #1833
			if (Pawn.Weapon.ClientState != WS_ReadyToFire)
				return;
			//DHW -

			SetHand(0);

			DesiredFOV = ZoomFOV;
			gbxWeapon(Pawn.Weapon).DisplayFOV = gbxWeapon(Pawn.Weapon).Default.DisplayFOV - gbxWeapon(Pawn.Weapon).ZoomDisplayFovMod;
			LastViewRotationCenter = Rotation;

			if (WargamePawn(Pawn) != None)
			{
				//WargamePawn(Pawn).SetWeaponAimedState( WAS_Sighted );
				//Pawn.flLastAimedStateChange = Level.TimeSeconds;
				if (gbxWeapon(Pawn.Weapon) != None)
				{
//					gbxWeapon(Pawn.Weapon).SwitchZoomView( true );
//					Pawn.Weapon.GotoState('ZoomWeapon');

					/// SJP: Dynamically load and play zoom in sound
					if( ZoomInSound == None && ZoomInSoundName !="" )
					{
						ZoomInSound = Sound( DynamicLoadObject( ZoomInSoundName, class'Sound' ) );
					}

					if( ZoomInSound != None )
					{
						Pawn.PlayOwnedSound( ZoomInSound, SLOT_Interact,,false );
					}

					Pawn.Weapon.PlayZoomIn();
				}
			}
		}
		else
		{
			DesiredFOV = DefaultFOV;
			gbxWeapon(Pawn.Weapon).DisplayFOV = gbxWeapon(Pawn.Weapon).Default.DisplayFOV;

			if (WargamePawn(Pawn) != None)
			{
				WargamePawn(Pawn).SetWeaponAimedState( WAS_Sighted );
				Pawn.flLastAimedStateChange = Level.TimeSeconds;
				if (gbxWeapon(Pawn.Weapon) != None)
				{
//					gbxWeapon(Pawn.Weapon).SwitchZoomView( false );
//					Pawn.Weapon.GotoState('UnZoomWeapon');

					/// SJP: Dynamically load and play zoom out sound
					if( ZoomOutSound == None && ZoomOutSoundName !="" )
					{
						ZoomOutSound = Sound( DynamicLoadObject( ZoomOutSoundName, class'Sound' ) );
					}

					if( ZoomOutSound != None )
					{
						Pawn.PlayOwnedSound( ZoomOutSound, SLOT_Interact,,false );
					}

					Pawn.Weapon.PlayZoomOut();
				}
			}
		}
	}
	ServerChangeView( bFirstPerson );
}

simulated function ResetClientView()
{
	if( Pawn.IsHumanControlled() && IsZoomed() && (PendingDelayedAction == NoAction) )
	{
		ChangeView(0);
		PendingDelayedAction = PutDownWeaponAfterZoomOut;
	}
}

simulated exec function ChangeView( int nFirstPerson )
{
	if ( !IsInAIDebugMode() )
		ClientChangeView( nFirstPerson );
}

function PickupItem()
{
/*
	local	PickupUsableTrophy	aTrophy;

	ForEach DynamicActors(class'PickupUsableTrophy', aTrophy)
	{
		if (aTrophy.m_fTouched)
			aTrophy.PickupItem( Pawn );
	}
*/
}

simulated exec function ToggleShowHUD()
{
	gbxHUD(MyHUD).bHideHUD = !gbxHUD(MyHUD).bHideHUD;
}

exec function ForceReload()
{
	if (bLockedMovement)
		return;

	if ( (Pawn != None) && (Pawn.Weapon != None) )
		Pawn.Weapon.ClientForceReload();
}

exec function Jump( optional float F )
{
	if( OracleCam != None && OracleCam.IsActive() )
	{
		return;
	}

	if ( IsOrdering() )  // is order command ring currently shown?
	{
		CancelOrderIcon();    // user want to cancel the order
		return;
	}

	if (gbxHUD( MyHUD ) != None)
	{
		if (gbxHUD( MyHUD ).m_eHudMode != HudModeNormal)
		{
//			UseKey();
			return;
		}
	}

	if (bLockedMovement)
		return;

	if (WargamePawn(Pawn) != None)
	{
		JogFatigue( WargamePawn( Pawn ).FatigueJog_PlayerJump );
	}

	Super.Jump( F );
}

exec notinship function ShowAI()
{
	myHUD.ShowDebug();
	if ( gbxPawn(ViewTarget) != None )
		gbxPawn(ViewTarget).bSoakDebug = myHUD.bShowDebugInfo;
}

function Possess(Pawn aPawn)
{
/*	if ( gbxPawn(aPawn) != None )
	{
		if ( gbxPawn(aPawn).Default.VoiceType != "" )
			VoiceType = gbxPawn(aPawn).Default.VoiceType;
		if ( VoiceType != "" )
        {
			PlayerReplicationInfo.VoiceType = class<VoicePack>(DynamicLoadObject(VoiceType,class'Class'));
        }
	}
*/
	Super.Possess(aPawn);
}

function SoakPause(Pawn P)
{
	log("Soak pause by "$P);
	SetViewTarget(P);
	SetPause(true);
	bBehindView = true;
	myHud.bShowDebugInfo = true;
	if ( gbxPawn(P) != None )
		gbxPawn(P).bSoakDebug = true;
}

function byte GetMessageIndex(name PhraseName)
{
	if ( PlayerReplicationInfo.VoiceType == None )
		return 0;
	return PlayerReplicationInfo.Voicetype.Static.GetMessageIndex(PhraseName);
}

function PlayStartupMessage(byte StartupStage)
{
	// Removed to kill "The match has begun!" message in Brothers in Arms single player game.
	//ReceiveLocalizedMessage( class'StartupMessage', StartupStage, PlayerReplicationInfo );
}

exec notinship function CycleLoadout()
{
	if ( WargameTeamInfo(PlayerReplicationInfo.Team) != None )
		ServerChangeLoadout(string(WargameTeamInfo(PlayerReplicationInfo.Team).NextLoadOut(PawnClass)));
}

exec notinship function ChangeLoadout(string LoadoutName)
{
	ServerChangeLoadout(LoadoutName);
}

function ServerChangeLoadout(string LoadoutName)
{
	WargameMPGameInfo(Level.Game).ChangeLoadout(self, LoadoutName);
}

function CreateHudBloodEffect( Vector VecDamage, int numParticles )
{
	if( myHudEffects[ BloodEffectIndex ] != None )
	{
		HudEffectBlood( myHudEffects[ BloodEffectIndex ] ).DamageVector = -VecDamage;
		HudEffectBlood( myHudEffects[ BloodEffectIndex ] ).LookAtVector = Vector( GetViewRotation() );

		myHudEffects[ BloodEffectIndex ].CreateParticles( numParticles );
	}
}

function CreateHudDirtEffect( int numParticles )
{
	if ( myHudEffects[ DirtEffectIndex ] != None )
	{
		HudEffectDirt( myHudEffects[ DirtEffectIndex ] ).DamageVector = Vector( GetViewRotation() );
		HudEffectDirt( myHudEffects[ DirtEffectIndex ] ).LookAtVector = Vector( GetViewRotation() );

		myHudEffects[ DirtEffectIndex ].CreateParticles( numParticles );
	}
}

function CreateHudRainEffect( int numParticles )
{
	if ( myHudEffects[ RainEffectIndex ] != None )
	{
		HudEffectRain( myHudEffects[ RainEffectIndex ] ).LookAtVector = Vector( GetViewRotation() );

		myHudEffects[ RainEffectIndex ].CreateParticles( numParticles );
	}
}

simulated function ClearAllHudEffects()
{
	local int i;

	for( i = 0; i < MAX_HUD_EFFECTS; i++ )
	{
		if( myHudEffects[ i ] != None )
		{
			myHudEffects[ i ].ClearParticles();
		}
	}
}

simulated function float CalculateRainExposure()
{
	local vector TestVector, HitLocation, HitNormal, StartLocation;
	local rotator TestRot;
	local int i;
	local float Exposure;
	local Actor HitActor;

	TestRot.pitch = 16383 - RainExposureTestPitch;
	TestRot.yaw = rand( 65535 );

	TestVector = Vector( TestRot );
	StartLocation = Pawn.Location;
	StartLocation.Z = Pawn.CollisionHeight;

	Exposure = 1.0;

	for( i = 1; i <= NumRainExposureTests; i++ )
	{
		HitActor = Trace( HitLocation, HitNormal, StartLocation + TestVector * RainExposureTraceLength, StartLocation );

		if( HitActor != None )
		{
			Exposure -= 1.0 / NumRainExposureTests;
		}

		TestRot.yaw = Abs(65535 / NumRainExposureTests);
		TestRot.pitch = 0;
		TestRot.roll = 0;

		TestVector = TestVector >> TestRot;
	}

	return Exposure;
}

function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
{
	local int iDam;
//	local Vector	X, Y, Z, DamageDir;

	Super.NotifyTakeHit(InstigatedBy,HitLocation,Damage,DamageType,Momentum);

	// FIXME_MERGE if ( (Pawn != None) && (Pawn.ShieldStrength > 0) )
	// FIXME_MERGE 	ClientFlash(0.5,vect(700,700,0));
	// FIXME_MERGE else
	// GBX:PAD: Remove the screen flash for now since it and the blood don't appear to run at the same time, so it would
	// be too inconsistent.
//	if ( Damage > 1 )
//	{
//		ClientFlash(DamageType.Default.FlashScale,DamageType.Default.FlashFog);
//	}

	// GBX:PAD: This doesn't appear to do very much, and in fact causes a bad view drift with bad values into the ShakeView code.
/*
	if( bShakeOnDamage )
	{
		GetAxes(Rotation, X, Y, Z);
//		ShakeView(0.15 + 0.005 * Damage, Damage * 30, Damage * vect(0,0,0.03), 120000, vect(1,1,1), 0.2);
		DamageDir = Normal(X Cross Normal(Momentum));
		ShakeView(0.15 + 0.005 * Damage, Damage * 30, Damage * DamageDir, 120000, vect(1,1,1), 0.2);
	}
*/
	iDam = Clamp(Damage,0,250);
	if ( (Level.NetMode == NM_DedicatedServer) || (Level.NetMode == NM_ListenServer) )
		ClientPlayTakeHit(hitLocation - Pawn.Location, iDam, damageType);
}

function ClientPlayTakeHit(vector HitLoc, byte Damage, class<DamageType> damageType)
{
	HitLoc += Pawn.Location;
	Pawn.PlayTakeHit(HitLoc, Damage, damageType);
}

simulated state Dead
{
ignores SeePlayer, HearNoise, KilledBy, SwitchWeapon;

	function BeginState()
	{
		Super.BeginState();

		m_flStartDeathCheck = Level.TimeSeconds;
	}
	
	exec function Fire( optional float F )
	{
		if ( bFrozen )
		{
			if ( (TimerRate <= 0.0) || (TimerRate > 1.0) )
				bFrozen = false;
			return;
		}
		if ( PlayerReplicationInfo.bOutOfLives )
			ServerSpectate();
		else
			Super.Fire(F);
	}

Begin:
    Sleep(0.5);
	if ( (ViewTarget == None) || (ViewTarget == self) || (VSize(ViewTarget.Velocity) < 25.0) || ((m_flStartDeathCheck + DEATH_CHECK_LIMIT) < Level.TimeSeconds))
	{
		if (Level.Game.IsA('WargameSinglePlayer') && (gbxHUD(myHUD).m_eHudMode != HudModeDead))
		{
			gbxHUD(myHUD).m_eHudMode = HudModeDead;
			DisplayMissionFinished(false);
		}
	}
	else
		Goto('Begin');
}

exec function ToggleWeapon()
{
	if (bLimitedMode || Pawn.bIsManningTurret || IsInOracleCamMode() )
		return;

	if ( IsOrdering() )  // is order command ring currently shown?
	{
		CancelOrderIcon();    // user want to cancel the order
		return;
	}

	if (!Pawn.CanToggleWeapon())
		return;
		
	if (gbxPawn(Pawn) != None)
	{
		if( Pawn.IsHumanControlled() && IsZoomed())
		{
			if ((PendingDelayedAction == NoAction))
			{
				if (gbxWeapon(Pawn.Weapon).m_fPlayingFire)
				{
					PendingDelayedAction = ToggleWeaponAfterZoomOutAfterFire;
					return;			
				}
				ChangeView(0);
				PendingDelayedAction = ToggleWeaponAfterZoomOut;
				return;
			}
			return;
		}
		

		gbxPawn(Pawn).ToggleWeapon();
	}
}

function ServerThrowWeapon()
{
    local Vector TossVel;

    if (Pawn.CanThrowWeapon())
    {
		//SJP - Destroy the effect emitters on the weapon attachment
		if( gbxWeaponAttachment(Pawn.Weapon.ThirdPersonActor) != None )
			gbxWeaponAttachment(Pawn.Weapon.ThirdPersonActor).DestroyEffectEmitters();

        TossVel = Vector(GetViewRotation());
        TossVel = TossVel * ((Pawn.Velocity Dot TossVel) + 500) + Vect(0,0,200);
        Pawn.TossWeapon(TossVel);
    }
}

function Prone()
{
	Pawn.bWantsToGoProne = !Pawn.bWantsToGoProne;
}

// GBX:naj - modified 11/25/03 - No sprint while manning MG42.
function ToggleSprinting()
{
	if ( Pawn != None )
	{
		if ( Pawn.bIsManningTurret || gbxPawn( Pawn ).bHasStartedMountAnim )
		{
			if ( Pawn.bIsSprinting )
				Pawn.SetSprinting( false );
			return;
		}

		Pawn.SetSprinting( !Pawn.bIsSprinting );
	}
}

exec function AltFire( optional float F )
{
	if ( IsOrdering() )  // is order command ring currently shown?
	{
		CancelOrderIcon();    // user want to cancel the order
		return;
	}

	Super.AltFire( F );
}


simulated function LimitPlayerInput( bool bLimited )
{
	if (bLimited == bLimitedMode)
		return;

	if (bLimited)
	{
		CancelOrderIcon();
//		MyHud.bHideHud = true;
		gbxHUD(MyHud).bLimitedPlayerHUD = true;
		if (Pawn.Weapon != None)
		{
			if (gbxPawn(Pawn) != None)
				gbxPawn(Pawn).LastWeapon = Pawn.Weapon;
			if (IsZoomed())
			{
				ResetClientView();
			}
			else
			{
				if( Pawn.Weapon.IsReloading() )
				{
					PendingDelayedAction = PutDownWeaponAfterReload;
				}
				else if( gbxWeapon(Pawn.Weapon).m_fPlayingMelee )
				{
					PendingDelayedAction = PutDownWeaponAfterMelee;
				}
				else
				{
					Pawn.Weapon.PutDown();
				}
			}
		}
	}
	else
	{
//		MyHud.bHideHud = false;
		gbxHUD(MyHud).bLimitedPlayerHUD = false;
		if ((gbxPawn(Pawn) != None) && (gbxPawn(Pawn).LastWeapon != None))
		{
			if( gbxPawn( Pawn ).LastWeapon != None && !gbxPawn( Pawn ).LastWeapon.bDeleteMe )
			{
				Pawn.PendingWeapon = gbxPawn(Pawn).LastWeapon;
				Pawn.ChangedWeapon();
			}
		}
	}
	bLimitedMode = bLimited;
}

// SJP - Modifies bullet trajectories for human players
function rotator AdjustAimNew(Ammunition FiredAmmunition, vector projStart, Rotator AimRotator, optional out int bSkipDoTrace)
{
	local int ConeOfFire, FinalError;

	FinalError = CalculateHumanWeaponError( IsZoomed(), Pawn.Weapon, ConeOfFire );

	// TBD: Adjust the accuracy.
	ApplyAccuracy( AimRotator, FinalError );

	return AimRotator;
}

function bool GetAutoAimTarget( out AimAssistParameters Params )
{
	if ( IsZoomed() && bAimAssistStickToTargetWhenZoomed )
	{
		Params.AimStyle = AimAssistStyle.StickToTarget;

		// Conditions where we will not adjust aim with this method
		if( VSize( gbxPawn(Pawn).ViewKickAdjustment ) > 0 )
			return false;
	}
	else
	{
		Params.AimStyle = AimAssistStyle.LeadTarget;
	}

	if( Super.GetAutoAimTarget(Params) )
	{
		if( Pawn.SameTeamAs(Params.FoundTarget) )
		{
			Params.FoundTarget = None;
			return false;
		}

		return true;
	}

	return false;
}

function DoHeavyTrauma()
{
	local float	flAnimTime;

	if (bNoHeavyTrauma)
		return;

	if ((m_MatineeScript != None) || (Pawn == None))
	{
		return;
	}
	
	if (!Pawn.bIsManningTurret)
	{
		flAnimTime = WargamePawn(Pawn).PlayKnockDownAnim();
		WargamePawn(Pawn).bPlayHeavyTraumaSound = true;
		WargamePawn(Pawn).flHeavyTraumaSoundTime = Level.TimeSeconds + HEAVY_TRAUMA_SOUND_DELAY;
	}
}

simulated function EnableHeavyTrauma( bool bEnabled )
{
	bNoHeavyTrauma = !bEnabled;
}

exec function HideHud( bool bHide )
{
	MyHUD.bHideHud = bHide;
}

/*
function NotifyKilled(Controller Killer, Controller Killed, Pawn Other)
{
	Super.NotifyKilled( Killer, Killed, Other );

	if ((Killed == self) && (Level.Game.bRestartLevel))
	{
		if (gbxHUD(MyHUD) != None)
		{
			gbxHUD(MyHUD).m_eHudMode = HudModeDead;
		}
	}
}
*/

exec function ActivateOracle()
{
	local WargamePawn WGPawn;

	if( bLimitedMode || Pawn.Health <= 0 || bOracleCameraDisabled )
	{
		return;
	}

	WGPawn = WargamePawn( Pawn );

	// No oracle camera while in heavy trauma mode.
	if (gbxPlayerPawn(Pawn) != None && gbxPlayerPawn(Pawn).IsDoingHeavyTrauma())
	{
		return;
	}

	// Allow toggling if already active, or if not mounting a weapon or something.
	if(( OracleCam != None && OracleCam.IsActive() ) || ( WGPawn != None && !WGPawn.bAttachCamToHead && !WGPawn.bHasStartedMountAnim ))
	{
		if( !OracleCam.IsActive() )
		{
			ClearAllHudEffects();
		}

		super.ActivateOracle();
	}
}

function UpdateScriptedRotation(float DeltaTime, float maxPitch)
{
	local rotator ViewRotation;
	local float	  flYawRatio, flPitchRatio;
	local int	  nDiff;

	ViewRotation = ScriptViewOffset;

	if (m_fViewOffsetAbs)
	{
		ViewRotation.Yaw += DeltaTime * aTurn;
		ViewRotation.Pitch += DeltaTime * aLookUp;
		
		if (ViewRotation.Pitch > ScriptViewRestriction.Pitch)	// Roughly 30 degrees
			ViewRotation.Pitch = ScriptViewRestriction.Pitch;
		else if (ViewRotation.Pitch < -ScriptViewRestriction.Pitch)
			ViewRotation.Pitch = -ScriptViewRestriction.Pitch;

		if (ViewRotation.Yaw > ScriptViewRestriction.Yaw)	// Roughly 30 degrees
			ViewRotation.Yaw = ScriptViewRestriction.Yaw;
		else if (ViewRotation.Yaw < -ScriptViewRestriction.Yaw)
			ViewRotation.Yaw = -ScriptViewRestriction.Yaw;
	}
	else
	{
		flYawRatio = ScriptViewRestriction.Yaw / 49152.0f;
		flPitchRatio = ScriptViewRestriction.Pitch / 8192.0f;

		nDiff = (aTurn * flYawRatio) - ViewRotation.Yaw;
		if (nDiff > 0)
		{
			ViewRotation.Yaw += min( nDiff, 650 );
		}
		else
		{
			ViewRotation.Yaw += max( nDiff, -650 );
		}
				
		nDiff = (aLookUp * flPitchRatio) - ViewRotation.Pitch;
		if (nDiff > 0)
		{
			ViewRotation.Pitch += min( nDiff, 650 );
		}
		else
		{
			ViewRotation.Pitch += max( nDiff, -650 );
		}
	}

	ScriptViewOffset = ViewRotation;
	if (m_MatineeScript != None)
		m_MatineeScript.ScriptViewOffset = ScriptViewOffset;
}

function PlayerMove( float DeltaTime )
{
	if (m_MatineeScript != None)
	{
		UpdateScriptedRotation( DeltaTime, 1 );
	}
}

exec function ShowMenu()
{
	log("WargamePlayerController::ShowMenu");
	if (!bWaitingForPlayerBreak)
		Super.ShowMenu();
}

simulated function bool TestForUseTargetHit( Actor TestTarget, Vector TestHitLoc, Vector TestHitNormal )
{
	/*local gbxRestockWeaponsCrate gbxwCrate;
	local gbxWeapon theWeapon;
	local string weaponName;

	if (TestTarget.IsA('gbxRestockWeaponsCrate'))
	{
		//if ((LookingAtTarget == None) || !(LookingAtTarget.IsA( 'gbxRestockWeaponsCrate' )))
		//{
			// If you don't have the weapon this crate provides, display the same pickup message as if you were standing on the pickup object.
			// Otherwise, display a message indicating to press use to restock the weapon in question.  In either case, we need to get the
			// name of the weapon this crate provides.
			gbxwCrate = gbxRestockWeaponsCrate( TestTarget );
			
			if( gbxwCrate.Weapon != None && gbxwCrate.Weapon.m_WeaponClass != None )
			{
				weaponName = gbxwCrate.Weapon.m_WeaponClass.default.ItemName;
			}

			if( weaponName != "" )
			{
				// see if we already have this weapon
				theWeapon = gbxWeapon( Pawn.FindInventoryType( gbxwCrate.Weapon.m_WeaponClass ) );

				if(  theWeapon != None )
				{
					if( theWeapon.ClientState == WS_ReadyToFire )
					{
						Pawn.ReceiveLocalizedMessage(class'gbxWeaponRestockMessage', gbxwCrate.Weapon.m_WeaponClass.default.WeaponName);  // display the USE message
					}
				}
				else
				{
					Pawn.ReceiveLocalizedMessage(class'gbxWeaponPickupMessage', gbxwCrate.Weapon.m_WeaponClass.default.WeaponName);  // display the USE message
				}
			}
			else
			{
				Pawn.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', EContextUseType.RestockWeapons);  // display the USE message
			}
		//}
		LookingAtTarget = TestTarget;
		LookingAtTargetLocation = TestHitLoc;
		m_flBombMessageTime = Level.TimeSeconds;
		return true;
	}
	else*/ if (TestTarget.IsA('gbxRestockUsableCrate'))
	{
		if ((LookingAtTarget == None) || !(LookingAtTarget.IsA( 'gbxRestockUsableCrate' )))
		{
			Pawn.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', EContextUseType.RestockUsable);  // display the USE message
		}
		LookingAtTarget = TestTarget;
		LookingAtTargetLocation = TestHitLoc;
		m_flBombMessageTime = Level.TimeSeconds;
		return true;
	}
	else if ((Level.NetMode == NM_StandAlone) && TestTarget.IsA('InfantryUSA'))
	{
		if ((InfantryUSA(TestTarget).Controller.Enemy == None) && InfantryUSA(TestTarget).Controller.IsA('Mind'))
		{
			LookingAtTarget = TestTarget;
			LookingAtTargetLocation = TestHitLoc;
			m_flBombMessageTime = Level.TimeSeconds;
			
			if (Pawn.Weapon.IsAmmoFull() || !(Pawn.Weapon.AmmoMatches( InfantryUSA( LookingAtTarget ).Weapon )))
			{
				if ( !InfantryUSA(LookingAtTarget).IsDead() && !gbxPawn(LookingAtTarget).VoiceType.IsA('VoiceTypeDefault') && !gbxPawn(LookingAtTarget).SupressTalkToMessage)	// GBX:RSC added check for voicetypedefault so this message doesn't appear for those that can't speak.
				{
					// display the "Press 'Use' to speak to character message"
					Pawn.ReceiveLocalizedMessage(class'gbxTalkToSoldierMessage', InfantryUSA(LookingAtTarget).m_nCharType, PlayerReplicationInfo);
				}
			}
			else
			{
				if( !gbxPawn(LookingAtTarget).SupressTalkToMessage )
				{
				// display the "Press 'Use' to get ammo from character message"
				Pawn.ReceiveLocalizedMessage(class'gbxAmmoFromSoldierMessage', InfantryUSA(LookingAtTarget).m_nCharType, PlayerReplicationInfo);
			}
		}
	}
	}
	else if (LookingAtTarget != None)
	{
		Pawn.ReceiveLocalizedMessage(class'gbxWeaponPickupMessage', -1);
		Pawn.ReceiveLocalizedMessage(class'gbxWeaponRestockMessage', -1);
		Pawn.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -1);  // remove the message from the HUD
		LookingAtTarget = None;
	}
//	else
//		LookingAtTarget = None;

	return false;
}

function bool AttachBombToTarget(Pawn User)
{
	local bool		fReturn;
	local float		flDistance;
	//Log( " WargamePlayerController::AttachBombToTarget()", 'MP' );

	if (m_aBombTarget != None)
	{
		if ( GameReplicationInfo.GameType != GT_SKIRMISH )
		{
			flDistance = VSize((Pawn.Location + Pawn.EyePosition()) - m_aBombTarget.Location);
			if ((flDistance < (200.0f + Pawn.CollisionRadius)) && Pawn.IsPawnLookingAtActor(m_aBombTarget, 0.5))
			{
				fReturn = m_aBombTarget.ActivateBomb( User );
				m_aBombTarget = None;
				//Log( " WargamePlayerController::AttachBombToTarget() returning fReturn: "$fReturn, 'MP' );
				return fReturn;
			}
			else
			{
				//Log( " WargamePlayerController::AttachBombToTarget() returning false 1", 'MP' );
				return false;
			}
		}
		else
		{
			fReturn = m_aBombTarget.ActivateBomb( User );
			m_aBombTarget = None;
			//Log( " WargamePlayerController::AttachBombToTarget() returning fReturn: "$fReturn, 'MP' );
			return fReturn;
		}
	}
	else
	{
		//Log( " WargamePlayerController::AttachBombToTarget() returning false 2", 'MP' );
		return false;
	}
}

simulated function PlantBombOnTarget( gbxExplosive aBomb )
{
	//Log( " WargamePlayerController::PlantBombOnTarget()", 'MP' );

	m_aBombTarget = gbxGammonBomb(aBomb);
	if (gbxWeapon(Pawn.Weapon) != None)
		gbxWeapon(Pawn.Weapon).PlantGammonBombOnTarget();
}

// For MP end of game: Ask every victory condition for a message, stopping at the first one to handle it successfully 2004-06-24 JWS
simulated function int UnpackVictoryReason(int reason, out string message)
{
	local gbxVictoryCondition vc;
	local int WinningTeam;

	Log(self $ " WargamePlayerController::UnpackVictoryReason() reason = " $ reason, 'JWS');

	foreach DynamicActors(class'gbxVictoryCondition', vc)
	{
		WinningTeam = 0;

		if (vc.UnpackVictoryReason(reason, WinningTeam, message))
		{
			break;
		}
	}

	Log(self $ " WargamePlayerController::UnpackVictoryReason() found WinningTeam = " $ WinningTeam $ " message = " $ message, 'JWS');

	return WinningTeam;
}

function bool StatsIsInLiveGame()
{
	local bool rslt;

	rslt = false;

	if ( ConsoleCommand("XLIVE GETAUTHSTATE") == "ONLINE" 
        && ConsoleCommand("XLIVE INDEX_IS_GUEST"@Player.SplitIndex) == "FALSE" 
		&& Level.AuthMode == AM_Live)
	{
		rslt = true;
	}

	return rslt;
}

//DS-BEGIN: stats uploading
function ClientGameStarted()
{
	local gbxStatsManager DummyStatsManager;

	// Spectators shouldn't get docked for being in the game, see Bug 8848 2005-01-20 JWS
	if ( StatsIsInLiveGame() && !PlayerReplicationInfo.bOnlySpectator )
	{
		// find the stats manager if we have one already
		foreach allactors(class'gbxStatsManager',DummyStatsManager)
		{
			StatsManager = DummyStatsManager;
			break;
		}
		// otherwise create a new one
		if( StatsManager == None )
			StatsManager = Spawn(class'gbxStatsManager');
	}
	else
	{
		Log(Self$" did not save pregame stats to Xbox Live because we weren't online, weren't in a live game (or we are a guest)");
	}
	
}

function ClientGameEnded()
{
	// Spectators shouldn't get docked for being in the game, see Bug 8848 2005-01-20 JWS
	if ( StatsIsInLiveGame() && !PlayerReplicationInfo.bOnlySpectator )
	{
		if (StatsManager != None);
			StatsManager.GameEnd();
	}
	else
	{
		Log(Self$" did not save pregame stats to Xbox Live because we weren't online, weren't in a live game (or we are a guest)");
	}

	Super.ClientGameEnded();
}
//DS-END: stats uploading

exec notinship function DumpMissionInfo()
{
	log(self$".DumpMissionInfo() - "$(Level.TimeSeconds - Level.MissionStartTime)$" - "$(Level.TotalSquadMembersInMap - Level.SquadMembersKilled)$" - "$Level.NumShotsHit$" - "$Level.NumShotsFired$" - "$Level.NumShotsSuppression$" - "$((Level.NumShotsHit / Level.NumShotsFired) * 100.0f)$" - "$Level.NumAIShotsHit$" - "$Level.NumAIShotsFired$" - "$Level.NumAIShotsSuppression$" - "$((Level.NumAIShotsHit / Level.NumAIShotsFired) * 100.0f)$" - "$Level.NumKills$" - "$Level.NumAIKills);
}

exec notinship simulated function DumpUSInfantryTags()
{
	local InfantryUSA		aPawn;
	
	foreach AllActors( class'InfantryUSA', aPawn )
	{
		log("DumpUSInfantryTags: "$aPawn.Tag);
	}
}

exec notinship function CheckpointMemLog( bool bLog )
{
	bCheckpointMemLog=bLog;
}

exec notinship function DoHudDirtEffect( int numParticles )
{
	CreateHudDirtEffect( numParticles );
}

exec notinship function DoHudRainEffect( int numParticles )
{
	CreateHudRainEffect( numParticles );
}

exec function ClearCheckpointData()
{
	local GameProfile	gProfile;
	
	gProfile = class'GameProfile'.Static.LoadCurrentGameProfile( Level );
	if (gProfile != None)
	{
		Level.MissionManager.ClearCheckpointData( gProfile );
		class'GameProfile'.Static.UnloadProfile( Level, gProfile, true );
	}
}

// GBX:PAD: I'm putting this here so that some player operations (e.g. command ring mode) can disable the crosshair.
simulated function bool DisableCrosshair()
{
	if( OrderIcon != None )
	{
		return true;
	}

	return super.DisableCrosshair();
}

state FieldPromoting
{
	function BeginState()
    {
		// Clear off the screen
		ClearAllHudEffects();

		Super.BeginState();
	}
}

defaultproperties
{
	bHidden=true
    FovAngle=+00070.000000
	LocalMessageClass=class'LocalMessage'
	PlayerReplicationInfoClass=Class'gbxGameplay.TeamPlayerReplicationInfo'

	CheatClass=class'gbxGameplay.gbxCheatManager'

	zoom_threshold_speed=200.0f
	average_speed=0.0f
	average_speed_time=0.0f
	average_speed_oldest=0

	ZoomInSoundName="PLAYER.ZOOM_IN"
	ZoomOutSoundName="PLAYER.ZOOM_OUT"

	PawnClass=class'gbxCharacters.InfantryUSA'
	DebugManagerClassname="gbxUI.DebugManager"

	// Default values for aim assistance
	AimAssistParams=(TargetBaseClass=class'WargamePawn',SearchRadius=0.0,AimAlignmentThreshold=125.0,AimAdjustSpeed=6.0,LeadTargetRate=1.0,LeadTargetRange=6144.0,LeadTargetMaxAngle=12.0)

	//// Breathe variables
	BreatheLength =				(Min=0.5,Max=2.5)		// fatigue shortens breathe cycles (Max @ 0 fatigue)
	BreatheHoldLength =			(Min=0.0,Max=0.25)		// breathe is held at Max only with no fatigue (Max @ 0 fatigue)
	BreatheLengthConsistency =	(Min=0.8,Max=1.0)		// fatigue decreases breathe consistency (Max @ 0 fatigue)
	BreatheCrouchModifier =		(Min=0.3,Max=1.0)		// fatigue greatly reduces crouch benefit (Min @ 0 fatigue)
	BreatheStandModifierMP =    (Min=0.2,Max=1.0)
	// see gbxWeapon class for weapon specific breathe variables
	/////

	BreatheYawTarget = 0
	bBreatheYawTargetSet = false
	LastYawAdjustDir = NoDir
//	BreatheInhaleSoundName = "PLAYER.BREATHE_IN"
//	BreatheExhaleSoundName = "PLAYER.BREATHE_OUT"

	bAimAssistStickToTargetWhenZoomed=false

	bShakeOnDamage=true

	SprintFovMod=+005.000
	SprintFovModRate=15.000
	bAdjustSprintFov=false

	HDRGlobalColor=(R=192,G=192,B=128)
	HDRFilterScalePass1=1.12
	HDRFilterScalePass2=1.12
	HDRFilterScalePass3=1.12
	bFullTimeHDR=false
	bCheckpointMemLog=false
	
	ScriptViewRestriction=rot(5461,8191,0)

	m_fViewOffsetAbs=true
	bNoHeavyTrauma=false

	bIsRaining = false
	bSuppressRainSounds = false
	NextRainEffect = 0.0
	NextRainExposureUpdate = 0.0
	RainExposureUpdateInterval = 0.5
	RainPitchFactor = 1.5
	RainParticleCount = (Min=2,Max=8)
	BaseRainFrequency = 0.05
	RainFrequencyVariance = 0.1
	RainExposure = 0.0
	RainExposureTestPitch = 1820 // ~ 10 degrees
	NumRainExposureTests = 5
	RainExposureTraceLength = 3096
	RainIntensity = 0.5
	RainLoopSoundName[0] = "RAIN.INHEAD_A"
	RainLoopSoundName[1] = "RAIN.INHEAD_B"
	RainLoopSoundName[2] = "RAIN.INHEAD_D"
	RainLoopSoundName[3] = "RAIN.INHEAD_E"
	RainLoopHandle[0] = -1
	RainLoopHandle[1] = -1
	RainLoopHandle[2] = -1
	RainLoopHandle[3] = -1
	RainLoopVolume = 0.04

	ForcedFaceViewDecelThreshold = 0.65
	ForcedFaceViewRestriction = (yaw=5461,pitch=4551,roll=0)
	bOracleCameraDisabled = false
}
