// GEARBOX 2004-05-06 JWS created
//
// usage: specify the duration of the timer, and when it is triggered, it will count down
class gbxTimerVictoryCondition extends gbxSecondaryVictoryCondition
	placeable;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx

// properties
var() float TimeInSeconds;				// duration of the timer
var() float SkirmishTimeInSecondsSolo[4];	// Skill level based skirmish timed assault times.
var() float SkirmishTimeInSecondsCoop[4];	// Skill level based skirmish timed assault times.
var() Name VictoryConditionForWinner;	// when the timer expires, asks the first victory condition found with this Tag for a winner. if none found, uses the default of WinsWhenTimerExpires
var() bool bWaitForTrigger;				// If false, Timer begins ticking immediately.Otherwise, the timer waits to be triggered.
var() bool bResetTimeOnTrigger;			// If true, time remaining on the timer will be reset back to TimeInSeconds.
var() bool bDigitalClock;
var   bool bShouldFlashClock;
var   bool bInitializedClock;
var   bool bDoTimeLowDialogue;
var   bool bAIKillFlash;
var   bool bPlayerKillFlash;

var   float NextTimeLowBattleDialogue;
var() float	flPlayerKillTimeToAdd;			// Time to add when an AI enemy is killed
var() float	flAIKillTimeToAdd;			// Time to add when an AI enemy is killed

var	  float TimeRemaining;
var	  int ReplicatedTimeRemaining;

// hud related
var	  float TimerScale;
var   int   TimerWidth;
var   int   TimerHeight;
var   int   TimerPosX;
var   int   TimerPosY;
var   int   TimerIconTimeSpacing;
var   int   SplitScreenTimerPosX;
var   int   SplitScreenTimerPosY;

var HUDClockIcon Clock;
var string MyHUDClockIconClass;

var	Color	CurrentClockColor;
var Color	FlashColor;
var Color	AIAddColor;
var Color	PlayerAddColor;
var float	FlashLerpAlpha;

// battle dialogue
var Name TimeLowGroupName;

//--------------------------------------------------------------------------
// Network replication.

replication
{
	unreliable if ( bNetDirty && Role == ROLE_Authority )
		TimeInSeconds, ReplicatedTimeRemaining, bDigitalClock, bShouldFlashClock, bAIKillFlash, bPlayerKillFlash;

	reliable if ( bNetInitial && Role == ROLE_Authority )
		FlashColor, AIAddColor, PlayerAddColor;
}

simulated function PostBeginPlay()
{
	local class<HUDClockIcon> HUDClockIconClass;
	local Vector pos;
	
	Super.PostBeginPlay();

	pos.x = 0;
	pos.y = 0;
	pos.z = 0;

	if( Clock == None )
	{
		//Log( self$ " gbxTimerVictoryCondition::PostBeginPlay() Setting up Clock: TimeInSeconds="$TimeInSeconds, 'MP');
		HUDClockIconClass = class<HUDClockIcon>( DynamicLoadObject( MyHUDClockIconClass, class'Class' ));
		Clock = Spawn( HUDClockIconClass,,, pos );
		if ( Clock == None )
			Log( self$ " gbxTimerVictoryCondition::PostBeginPlay() Could not spawn explosive clock!", 'MP');
		else
		{
			Clock.fRadius = 90;
			// Set the number of segments
			Clock.iSegments = TimeInSeconds / 10;
		}
	}
}

function PostNetBeginPlay()
{
	local	int		nSkillLevel;
	
	Super.PostNetBeginPlay();

	// Initialize time
	TimeRemaining = TimeInSeconds;
	ReplicatedTimeRemaining = TimeRemaining;

	// Register for killed notify with game info
	if ( Level.Game.IsA('WargameSkirmish') && (WargameSkirmish(Level.Game).GameType == SGT_TimeChallenge))
	{
		//Log( " gbxSurvivalVictoryCondition::PostNetBeginPlay() Registering self with WargameSkirmish for killed notify.", 'MP' );
		WargameSkirmish(Level.Game).RegisterForKilledNotify( self );
		if (bDigitalClock)
		{
			nSkillLevel = WargameSkirmish(Level.Game).GetSkillLevel();
			if ((nSkillLevel >= 0) && (nSkillLevel < 4))
			{
				if (Level.Game.NumPlayers > 1)
				{
					if (SkirmishTimeInSecondsCoop[nSkillLevel] > 0)
					{
						TimeInSeconds = SkirmishTimeInSecondsCoop[nSkillLevel];
					}
				}
				else
				{
					if (SkirmishTimeInSecondsSolo[nSkillLevel] > 0)
					{
						TimeInSeconds = SkirmishTimeInSecondsSolo[nSkillLevel];
					}
				}
			}
		}
	}
}

function NotifyAICasualty( Pawn AIPawn, Pawn Killer )
{
	Super.NotifyAICasualty( AIPawn, Killer );
	if (flAIKillTimeToAdd > 0.0f)
	{
		if ( !(Level.Game.IsPawnOnSameTeamAsPlayer( AIPawn )) )
		{
			if ( (Killer != None) && Killer.IsHumanControlled() )
			{
				TimeRemaining = TimeRemaining + flPlayerKillTimeToAdd;
				bPlayerKillFlash = true;					
			}
			else
			{
				TimeRemaining = TimeRemaining + flAIKillTimeToAdd;
				bAIKillFlash = true;					
			}
			ReplicatedTimeRemaining = TimeRemaining;
		}
	}
}

auto state TimerDisabled
{
	function Trigger(Actor Other, Pawn EventInstigator)
	{
		Log(self $ " state TimerDisabled Triggered: going to enabled state", 'PSV');
		GotoState('TimerEnabled');
	}

Begin:
	// If everyone is killed, this state is entered, but the current time is not updated.
	if (Level.Game.IsA('WargameSkirmish'))
	{
		WargameSkirmish(Level.Game).TimeRemaining = TimeRemaining;
	}
}

state TimerEnabled
{
	function Trigger(Actor Other, Pawn EventInstigator)
	{
		Log(self $ " state TimerEnabled Triggered: going to disabled state", 'PSV');
		GotoState('TimerDisabled');
	}

	function Tick( float DeltaTime )
	{
		if (!gameEnded)
		{
			// Decrement time
			if ( TimeRemaining > 0.0f )
			{
				TimeRemaining -= DeltaTime;

				if (!bDoTimeLowDialogue) 
				{
					if ( (TimeRemaining / TimeInSeconds) <= 0.25f)
					{			
						StartTimeLowTimer();
						EmitTimeLowBattleDialogue();
					}
				}
				else if (Level.TimeSeconds >= NextTimeLowBattleDialogue)
				{
					StartTimeLowTimer();
					EmitTimeLowBattleDialogue();
				}
			}
			else
			{
				TimeRemaining = 0.0f;
				GotoState('TimerFinished');
			}

			if (int(TimeRemaining) != ReplicatedTimeRemaining)
			{
				ReplicatedTimeRemaining = TimeRemaining;
				if (Level.Game.IsA('WargameSkirmish'))
				{
					WargameSkirmish(Level.Game).TimeRemaining = TimeRemaining;
				}
			}
		}

		Super.Tick( DeltaTime );
	}

	function StartTimeLowTimer()
	{
		local float percentage;
		local float interval;

		percentage = (TimeRemaining / TimeInSeconds);

		// Do time low dialogue at 25%, 20%, 15%, 10%, 7.5%, 5%, 2.5%
		if (percentage > 0.10f)
		{
			interval = 0.05f * TimeInSeconds;
		}
		else
		{
			interval = 0.025f * TimeInSeconds;
		}

		NextTimeLowBattleDialogue = Level.TimeSeconds + interval;
		bDoTimeLowDialogue = true;

		Log(self $ " gbxTimerVictoryCondition::StartTimeLowTimer() current time " $ Level.TimeSeconds $ " interval " $ interval $ " next time = " $ NextTimeLowBattleDialogue, 'MPBattleDialogue');
	}

	function EmitTimeLowBattleDialogue()
	{
		local ETeamIdentifier BurdenOfVictoryTeam;

		if (WinsWhenTimerExpires == TEAM_US)
		{
			BurdenOfVictoryTeam = TEAM_German;
		}
		else if (WinsWhenTimerExpires == TEAM_German)
		{
			BurdenOfVictoryTeam = TEAM_US;
		}

		EmitBattleDialogToTeamUnits(BurdenOfVictoryTeam, TimeLowGroupName);
	}

Begin:
	// Check to see if we should reset time
	if ( bResetTimeOnTrigger )
	{
		TimeRemaining = TimeInSeconds;
	}
	ReplicatedTimeRemaining = TimeRemaining;
}

state TimerFinished
{
	function bool HasATeamWon(out ETeamIdentifier WinningTeam, out int reason)
	{
		local gbxVictoryCondition vc;

		// default winner, override with the tagged victory condition if needed
		WinningTeam = WinsWhenTimerExpires;

		foreach AllActors(class'gbxVictoryCondition', vc, VictoryConditionForWinner)
		{
			WinningTeam = vc.WhoIsAhead();
			break;
		}

		reason = GetVictoryReason();
		Log(self $ " gbxTimerVictoryCondition::HasATeamWon()[TimerFinished]: found winning team " $ WinningTeam, 'JWS');

		return true;
	}
Begin:
	assert(IsGameOn == true);
	Log(self $ " state TimerFinished state code: next call to HasATeamWon will find the winner", 'JWS');
}

function SetGameOn(bool gameOn)
{
	Log( " gbxTimerVictoryCondition::SetGameOn()", 'MP' );

	// In a skirmish game, only turn this on if we're playing a time challenge game
	if ( Level.Game.GameReplicationInfo.GameType != GT_SKIRMISH || 
		(Level.Game.GameReplicationInfo.GameType == GT_SKIRMISH && WargameSkirmish(Level.Game).GameType == SGT_TimeChallenge) )
	{
		if (gameOn && !bWaitForTrigger)
		{
			//Log( " gbxTimerVictoryCondition::SetGameOn() Timer enabled", 'MP' );
			GotoState('TimerEnabled');
		}
		else
		{
			//Log( " gbxTimerVictoryCondition::SetGameOn() Timer disabled", 'MP' );
			GotoState('TimerDisabled');
		}

		if (Level.Game.GameReplicationInfo.GameType == GT_SKIRMISH)
		{
			bDigitalClock = true;
		}
		Super.SetGameOn(gameOn);
	}
	else
	{
		// Destroy ourself
		Destroy();
	}
}

// PSV: 5/11/2004 Allow each victory condition to draw something to the hud if needed
simulated function DrawGBXHud(canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass)
{
	local float XL, YL, offY;
	local string remainingTime;
	local Vector Location;
	local float  ClockPercentage;
	//Log( " gbxTimerVictoryCondition::DrawGBXHud() TimeInSeconds="$TimeInSeconds$" ReplicatedTimeRemaining="$ReplicatedTimeRemaining, 'MP' );
	
	// GBX:PAD: This isn't positioned right, and I don't have the right time or equipment to make it work out,
	// so just get rid of the clock in spectating.
	if (Hud.bSpectatingHUD)
	{
		return;
	}
	
	if ( !bInitializedClock )
	{
		bInitializedClock = true;
		
		Clock.IconClock.ScaleX = 1.0;
		Clock.IconClock.ScaleY = 1.0;
		Clock.IconBack.ScaleX = 1.28;
		Clock.IconBack.ScaleY = 1.28;

		if ( Hud.bIsSplitScreen )
		{
			Clock.IconClock.ScaleX *= 0.75;
			Clock.IconClock.ScaleY *= 0.75;
			Clock.IconBack.ScaleX *= 0.75;
			Clock.IconBack.ScaleY *= 0.75;
		}
	}

	// Draw time
	if ( !bDigitalClock && (nPass == 0) )
	{
		if (!Hud.bSpectatingHUD)
		{
			if ( !Hud.bIsSplitScreen )
			{
				Location.X = TimerPosX;
				Location.Y = TimerPosY;
			}
			else
			{
				Location.X = SplitScreenTimerPosX;
				Location.Y = SplitScreenTimerPosY;
			}
		}
		else
		{
			Location.X = Canvas.ClipX * 0.5;
			Location.Y = Canvas.ClipY * 0.7;
  	    }
		
		Location.Z = 0;

		Clock.ClockPercentage = float(ReplicatedTimeRemaining) / TimeInSeconds;
		Clock.SetLocation( Location );
		Clock.DrawGBXHud( Canvas, Hud, Fonts, nPass ); 
	}
	if ( bDigitalClock )
	{
		if (Hud.ViewedInfo.bIsSpectator)
		{
			offY = 40 * Hud.flMinScaleY;
		}
		remainingTime = class'ScoreBoard'.Static.FormatTime(ReplicatedTimeRemaining);
		
		if (nPass == 0)
		{
			Canvas.SetDrawColor( 26, 20, 14, 192 );
			Canvas.Font = Hud.WargameFontNumbers;
			Canvas.StrLen( remainingTime, XL, YL, Hud.ScaleX, Hud.ScaleY );
			Canvas.SetPos( Canvas.SafeOffX + ((Canvas.SafeSizeX - (XL + (20 * Hud.ScaleX))) / 2), Canvas.SafeOffY + (8 * Hud.ScaleY) + offY);
			Canvas.DrawTile( Hud.matCurHudComposite, XL + (20 * Hud.ScaleX), (YL / 2) + (10 * Hud.ScaleY), 412, 205, 65, 31);
		}
		else if (nPass == 1)
		{
			ClockPercentage = float(ReplicatedTimeRemaining) / TimeInSeconds;
			if ( (ClockPercentage < 0.25) && !bShouldFlashClock )
			{
				bShouldFlashClock = true;
				CurrentClockColor = FlashColor;
				SetTimer( 1.0f, false );
			}
							
			if (bPlayerKillFlash)
			{
				CurrentClockColor = PlayerAddColor;
				bPlayerKillFlash = false;
			}
			if (bAIKillFlash)
			{
				CurrentClockColor = AIAddColor;
				bAIKillFlash = false;
			}

			// Render the clock.
			CurrentClockColor.R = Lerp( FlashLerpAlpha, CurrentClockColor.R, Hud.WhiteColor.R );
			CurrentClockColor.G = Lerp( FlashLerpAlpha, CurrentClockColor.G, Hud.WhiteColor.G );
			CurrentClockColor.B = Lerp( FlashLerpAlpha, CurrentClockColor.B, Hud.WhiteColor.B );
			CurrentClockColor.A = 255;

			Canvas.Font = Hud.WargameFontNumbers;
			Canvas.Style = ERenderStyle.STY_Alpha;
			Canvas.DrawColor = CurrentClockColor;

			Canvas.StrLen( remainingTime, XL, YL, Hud.ScaleX, Hud.ScaleY );
			Canvas.SetPos(Canvas.SafeOffX + ((Canvas.SafeSizeX - XL) / 2),Canvas.SafeOffY + offY);
			Canvas.DrawText( remainingTime, false, Hud.ScaleX, Hud.ScaleY );
		}		
	}
}

simulated function Timer()
{
	Super.Timer();
	bShouldFlashClock = false;
}

defaultproperties
{
	bWaitForTrigger=false
	TimeInSeconds = 600.0	// 10 minute default
	TimerScale = 0.5
	TimerWidth = 46
	TimerHeight = 46
	TimerPosX = 30
	TimerPosY = 30
	SplitScreenTimerPosX = 30
	SplitScreenTimerPosY = 30
	TimerIconTimeSpacing = 2
	bResetTimeOnTrigger = true
	bDoTimeLowDialogue = false
	bInitializedClock = false
	bDigitalClock = false;

	NextTimeLowBattleDialogue = 1000000.0f

	VictoryReason=200;
	MessageSectionName="TimerVictoryCondition"

	MyHUDClockIconClass="gbxBase.HUDClockIcon"

	TimeLowGroupName=TimeLow

	FlashColor=(R=255,B=16,G=16,A=255)
	AIAddColor=(R=16,B=255,G=16,A=255)
	PlayerAddColor=(R=16,B=16,G=255,A=255)
	CurrentClockColor=(R=181,G=181,B=153,A=255)
	FlashLerpAlpha=0.1
	bShouldFlashClock=false

	flPlayerKillTimeToAdd=5.0f
	flAIKillTimeToAdd=10.0f
}