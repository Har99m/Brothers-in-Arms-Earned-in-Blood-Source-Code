// the victory condition used when a player will win by using explosive McGuffins
class gbxMcGuffinExplosiveVictoryCondition extends gbxMcGuffinVictoryCondition
	placeable;

// constants
const MAX_EXPLOSIVES = 2;

// properties
var() Name ExplosiveTriggerNames[MAX_EXPLOSIVES];	// No longer used
var() int iNumRequiredBombsExploded;	// the number of bombs that have to explode to win
var() bool bExplosiveReusable;	// if this is true, the explosive can be used more than once. otherwise they are removed from inventory

// internal state
var int NumBombsSet;
var int iNumBombsExploded;
var gbxMcGuffinExplosiveTrigger ExplosiveTriggers[MAX_EXPLOSIVES];
var class<gbxMcGuffinTypeExplosives> ExplosivesClass;

var bool bFirstNeedToSetBattleDialogue;
var float NeedToSetBattleDialogueInterval;
var float NeedToDefuseBattleDialogueInterval;
var float NextNeedToSetBattleDialogue;
var float NextNeedToDefuseBattleDialogue;
var float ForceNeedToSetBattleDialogueWait;

var Sound BombTickingSound;
var int BombTickLoopHandle;
var int LastNumBombsSet;

replication
{
	reliable if (bNetDirty && Role == ROLE_Authority)
		NumBombsSet;
}

simulated function PostNetReceive()
{
	Super.PostNetReceive();

	if (NumBombsSet != LastNumBombsSet)
	{
		if (NumBombsSet == 0 && LastNumBombsSet > 0)
		{
			StopBombTickingSound();
		}
		else if (NumBombsSet > 0 && LastNumBombsSet == 0)
		{
			StartBombTickingSound();
		}

		LastNumBombsSet = NumBombsSet;
	}
}

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();

	if (Role == ROLE_Authority)
	{
		ExplosivesClass = class<gbxMcGuffinTypeExplosives>(McGuffinClass);

		if (ExplosivesClass == None)
		{
			Log("WARNING: McGuffin class is not an explosives class, some functionality will be lost");
		}
	}
}

function Trigger(Actor Other, Pawn EventInstigator)
{
	//Log( self $ " gbxMcGuffinExplosiveVictoryCondition::Trigger() Other: " $Other$ " EventInstigator: " $EventInstigator, 'RSC' );

	// Are we being triggered by a bomb or just another VC?
	if ( gbxMPGammonBomb(Other) != None )
	{
		++iNumBombsExploded;		
	
		if ( iNumBombsExploded >= iNumRequiredBombsExploded )
			victorTeam = gbxMPGammonBomb(Other).BombingTeam;
	}
	else if ( victorTeam == TEAM_None )
	{
		victorTeam = EventInstigator.PawnTeam;
	}
}

function bool HasATeamWon(out ETeamIdentifier WinningTeam, out int reason)
{
	local bool result;
		
	// Check to see if the required number of bombs have successfully exploded on target
	if ( victorTeam != TEAM_None && iNumBombsExploded >= iNumRequiredBombsExploded )
	{
		WinningTeam = victorTeam;
		reason = GetVictoryReason();
		result = true;

		Log(self $ " gbxMcGuffinExplosiveVictoryCondition::HasATeamWon() noticed that " $ victorTeam $ " won with reason " $ reason, 'JWS');
	}
	else
	{
		result = Super.HasATeamWon(WinningTeam, reason);
	}

	return result;
}

simulated function DrawCustom(canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass)
{
	//local float XL, YL;
	//local string remainingTime;
	local int i, iNumTriggersActive, iNumTriggersToDraw, iSkirmishTimerToDraw;
	local gbxMcGuffinExplosiveTrigger Trigger;
	local vector pos;
	local float fGap, fLargestTime, fCurrentTime;
	local PlayerController P;

	//Log( " gbxMcGuffinExplosiveVictoryCondition::DrawCustom()", 'MP' );

	P = Canvas.Viewport.Actor;

	fGap = 5;
	pos.z = 0;

    if ( P.GameReplicationInfo.GameType == GT_SKIRMISH )
    {
	    // Find out how many bombs are active
	    for ( i = 0; i < MAX_MCGUFFIN_TRIGGERS; i++ )
	    {
		    Trigger = gbxMcGuffinExplosiveTrigger(McGuffinTriggers[i]);

			if ( Trigger != None && Trigger.bExplosivePlanted && !Trigger.Explosive.bExploded )
			{
				fCurrentTime = float(Trigger.Explosive.iReplicatedFuseTime) / Trigger.Explosive.FuseTimeMax;

				if ( fCurrentTime > fLargestTime )
				{
					fLargestTime = fCurrentTime;
					iSkirmishTimerToDraw = i;
				}
			}
	    }

        // Reset trigger back to none
	    Trigger = None;

        //Log( " gbxMcGuffinExplosiveVictoryCondition::DrawCustom() iSkirmishTimerToDraw: "$iSkirmishTimerToDraw, 'MP' );
    }

	// Draw info about each bomb
	for ( i = 0; i < MAX_MCGUFFIN_TRIGGERS; i++ )
	{
		Trigger = gbxMcGuffinExplosiveTrigger(McGuffinTriggers[i]);
		
		//Log( self$ " DrawGBXHud() - Trigger = " $Trigger$ " Pass = " $nPass, 'MP');
		
		if ( Trigger != None && Trigger.bActive )
		{
			//Log( self$ " gbxMcGuffinExplosiveVC::DrawGBXHud() McguffinTriggers: " $Trigger$ " Trigger.bExplosivePlanted: " $Trigger.bExplosivePlanted$ " Trigger.Explosive.bExploded: " $Trigger.Explosive.bExploded, 'MP');
			if ( nPass == 0 )
			{
				if ( Trigger.bExplosivePlanted && !Trigger.Explosive.bExploded )
				{
					if ( P.GameReplicationInfo.GameType != GT_SKIRMISH )
						iNumTriggersToDraw = iNumTriggersActive;

					if ( P.GameReplicationInfo.GameType == GT_SKIRMISH && i != iSkirmishTimerToDraw )
						continue;
					
					//Log( self$ " gbxMGEVC::DrawGBXHud() Trigger.Explosive.Clock: " $Trigger.Explosive.Clock, 'MP');

					if ( !Hud.bIsSplitScreen )
					{
						pos.X = FirstObjectiveX + fGap + (fGap * iNumTriggersToDraw) + (34.0 * iNumTriggersToDraw) + 17.0;
						pos.Y = FirstObjectiveY + 20;
					}
					else
					{
						pos.X = FirstObjectiveSplitScreenX + fGap + (fGap * iNumTriggersToDraw) + (34.0 * iNumTriggersToDraw) + 17.0;
						pos.Y = FirstObjectiveSplitScreenY + 20;
						//Log( self$ " pos(" $pos.X$ "," $pos.Y$ ") FirstObjX = " $FirstObjectiveSplitScreenX$ " FirstObjY = " $FirstObjectiveSplitScreenY, 'MP');
					}

					Trigger.Explosive.Clock.ClockPercentage = float(Trigger.Explosive.iReplicatedFuseTime) / Trigger.Explosive.FuseTimeMax;
					Trigger.Explosive.Clock.SetLocation( pos );
					Trigger.Explosive.Clock.DrawGBXHud( Canvas, Hud, Fonts, nPass ); 

					iNumTriggersToDraw++;
				}
			}
				
			iNumTriggersActive++;
		}
	}
}

/* GBX:naj - TESTnaj
function McGuffinFound(Pawn p)
{
	local WargameMultiplayer mpgi;
	local WargameTeamInfo TeamInfo;

	Super.McGuffinFound(p);

	if (bFirstNeedToSetBattleDialogue)
	{
		mpgi = WargameMultiplayer(Level.Game);

		// If there is only 1 player on the team, he may never find all McGuffins in a reasonable amount of time,
		// so start the Need to Set timer when the first McGuffin is found
		if (mpgi != None)
		{
			TeamInfo = mpgi.GetTeam(p.PawnTeam);

			if (TeamInfo.Size == 1)
			{
				Log(self $ " gbxMcGuffinExplosiveVictoryCondition::McGuffinFound() TeamSize == 1, starting FIRST need to set timer", 'MPBattleDialogue');
				StartNeedToSetTimer();
			}
		}
	}
}
*/

/* GBX:naj - TESTnaj
function AllMcGuffinsFound(Pawn LastFinder)
{
	Super.AllMcGuffinsFound(LastFinder);

	if (bFirstNeedToSetBattleDialogue)
	{
		Log(self $ " gbxMcGuffinExplosiveVictoryCondition::AllMcGuffinsFound() starting FIRST need to set timer", 'MPBattleDialogue');
		StartNeedToSetTimer();
	}
}
*/

state McGuffinsSpawned
{
	// GBX:naj - TESTnaj
	function BeginState()
	{
		//Log( self $ " McGuffinSpawned::BeginState()", 'RSC' );

		GotoState( 'TNTOnGround' );
	}
	// GBX:naj - TESTnaj

	function SetGameOn(bool gameOn)
	{
		//Log( self $ " McGuffinSpawned::SetGameOn()", 'RSC' );

		if (!gameOn)
		{
			// GBX:naj - TESTnaj
			//StopNeedToSetTimer();
			// GBX:naj - TESTnaj
			//StopNeedToDefuseTimer();

			SetTimer(0.0, false);
		}

		Super.SetGameOn(gameOn);
	}
}

/* GBX:naj - TESTnaj
function StartNeedToSetTimer()
{
	NextNeedToSetBattleDialogue = Level.TimeSeconds + NeedToSetBattleDialogueInterval;
	bFirstNeedToSetBattleDialogue = false;
}
*/

/* GBX:naj - TESTnaj
function StopNeedToSetTimer()
{
	NextNeedToSetBattleDialogue = 1000000.0f;
	bFirstNeedToSetBattleDialogue = false;
}
*/

/* GBX:naj - TESTnaj
function StartNeedToDefuseTimer()
{
	NextNeedToDefuseBattleDialogue = Level.TimeSeconds + NeedToDefuseBattleDialogueInterval;
}
*/

/* GBX:naj - TESTnaj
function StopNeedToDefuseTimer()
{
	NextNeedToDefuseBattleDialogue = 1000000.0f;
}
*/

simulated function StartBombTickingSound()
{
	BombTickLoopHandle = PlaySound(BombTickingSound);
}

simulated function StopBombTickingSound()
{
	if (BombTickLoopHandle != 0)
	{
		StopSound(BombTickLoopHandle);
		BombTickLoopHandle = 0;
	}
}

function ExplosivesSet(Pawn p)
{
	local Inventory Inv;
	local int i;
	local gbxMcGuffinExplosiveTrigger Trigger;
	local bool bEmptyBombLocationFound;

	//Log( self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesSet()", 'MP' );

	assert(NumBombsSet >= 0 && NumBombsSet <= MAX_EXPLOSIVES);
	NumBombsSet++;
	assert(NumBombsSet >= 0 && NumBombsSet <= MAX_EXPLOSIVES);

	if (NumBombsSet == 1)
	{
		StartBombTickingSound();

		PauseSecondaryVictoryConditions();

		//Log(self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesSet() stopping need to set timer", 'MPBattleDialogue');
		
		// GBX:naj - TESTnaj
		//bDoMcGuffinOnGroundDialogue = false;
		// GBX:naj - TESTnaj
		//StopNeedToSetTimer();
		//Log(self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesSet() starting need to defuse timer", 'MPBattleDialogue');
		// GBX:naj - TESTnaj
		//StartNeedToDefuseTimer();
	}

	// GBX:RSC - delete the Mcguffin from player's inventory
	if( !bExplosiveReusable )
	{
		for ( Inv=p.Inventory; Inv!=None; Inv=Inv.Inventory )
		{
			if( gbxMcGuffin(Inv) != None )
			{
				//Log( self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesSet() - DeleteInventory=" $ Inv, 'RSC' );
				p.DeleteInventory( Inv );

				//Log( "gbxMcGuffinExplosiveVictoryCondition::ExplosivesSet() - " $ p.PawnTeam, 'RSC' );
				McGuffinOwners[p.PawnTeam]--;
				iNumMcGuffins--;
				McGuffinsFound--;
				break;
			}
		}
	}

	// PSV: Bug 9087: BIA 1 legacy bug - After the last explosive is planted and the user is killed, the message regarding the loss of explosive appears.
	// Check the triggers and if they all have a bomb planted on them, disable the mcguffin dropped messages
	if ( Level.Game.GameReplicationInfo.GameType == GT_MULTIPLAYER )
	{
		//Log( self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesSet() 1", 'MP' );
		
		bEmptyBombLocationFound	= false;
	
		// Find out how many bombs are active
	    for ( i = 0; i < MAX_MCGUFFIN_TRIGGERS; i++ )
	    {
		    Trigger = gbxMcGuffinExplosiveTrigger(McGuffinTriggers[i]);

			//Log( self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesSet()"$Trigger$" bExplosivePlanted "$Trigger.bExplosivePlanted, 'MP' );

			if ( Trigger != None && !Trigger.bExplosivePlanted )
			{
				bEmptyBombLocationFound = true;
				break;
			}
	    }	

		if ( !bEmptyBombLocationFound )
		{
			//Log( self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesSet() Setting bAnnounceMcGuffinDrop to false!", 'MP' );
			bAnnounceMcGuffinDrop = false;
		}
	}

	// TODO: Battle Dialog
	EmitBattleDialogToUnits(p, ExplosivesClass.default.SetGroupName, '', ExplosivesClass.default.EnemySetGroupName);
}

function ExplosivesDefused(Pawn p)
{
	//Log( self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesDefused()", 'RSC' );

	assert(NumBombsSet >= 0 && NumBombsSet <= MAX_EXPLOSIVES);
	NumBombsSet--;
	assert(NumBombsSet >= 0 && NumBombsSet <= MAX_EXPLOSIVES);

	if (NumBombsSet == 0)
	{
		StopBombTickingSound();

		UnPauseSecondaryVictoryConditions();

		// GBX:naj - TESTnaj
		//bDoMcGuffinOnGroundDialogue = true;

		//Log(self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesDefused() starting need to set timer", 'MPBattleDialogue');
		// GBX:naj - TESTnaj
		//StartNeedToSetTimer();
		//Log(self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesDefused() stopping need to defuse timer", 'MPBattleDialogue');
		// GBX:naj - TESTnaj
		//StopNeedToDefuseTimer();
	}

	// TODO: Battle Dialog
	EmitBattleDialogToUnits(p, ExplosivesClass.default.DefuseGroupName, '', ExplosivesClass.default.EnemyDefusedGroupName);

}

// This function needs to take a PlayerController as an argument rather than a Pawn because Pawns can die before the bomb goes off
// but we still need this information. Thus the interface needs to differ a little from its brethren.
function ExplosivesExploded(PlayerController BombingPlayer)
{
	local Name YouAllyGroupName;
	local Name EnemyGroupName;
	local ETeamIdentifier YouAllyTeam;
	local ETeamIdentifier EnemyTeam;

	//Log( self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesExploded()", 'RSC' );

	assert(NumBombsSet >= 0 && NumBombsSet <= MAX_EXPLOSIVES);
	NumBombsSet--;
	assert(NumBombsSet >= 0 && NumBombsSet <= MAX_EXPLOSIVES);

	if (NumBombsSet == 0)
	{
		StopBombTickingSound();

		// Bug 6290: If we have declared a winner, don't allow a secondary victory condition to do so.
		if (VictorTeam == TEAM_None)
		{
			UnPauseSecondaryVictoryConditions();

			// GBX:naj - TESTnaj
			//bDoMcGuffinOnGroundDialogue = true;

			//Log(self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesExploded() starting need to set timer", 'MPBattleDialogue');
			// GBX:naj - TESTnaj
			//StartNeedToSetTimer();
			//Log(self $ " gbxMcGuffinExplosiveVictoryCondition::ExplosivesExploded() stopping need to defuse timer", 'MPBattleDialogue');
			// GBX:naj - TESTnaj
			//StopNeedToDefuseTimer();
		}
	}

	assert(iNumBombsExploded >= 1 && iNumBombsExploded <= iNumRequiredBombsExploded);
	
	// TODO: Battle Dialog
	if (iNumBombsExploded != iNumRequiredBombsExploded)
	{
		YouAllyGroupName = ExplosivesClass.default.ExplodedOneGroupName;
		EnemyGroupName = ExplosivesClass.default.EnemyExplodedOneGroupName;
	}
	else
	{
		YouAllyGroupName = ExplosivesClass.default.ExplodedAllGroupName;
		EnemyGroupName = ExplosivesClass.default.EnemyExplodedAllGroupName;
	}

	if (BombingPlayer.PlayerReplicationInfo.Team.TeamIndex == 1)
	{
		YouAllyTeam = TEAM_US;
		EnemyTeam = TEAM_German;
	}
	else
	{
		YouAllyTeam = TEAM_German;
		EnemyTeam = TEAM_US;
	}
	
	EmitBattleDialogToTeamUnits(YouAllyTeam, YouAllyGroupName);
	EmitBattleDialogToTeamUnits(EnemyTeam, EnemyGroupName);
}

function Tick(float DeltaSeconds)
{
	local ETeamIdentifier Team;

	Super.Tick(DeltaSeconds);

	// Check the battle dialogue timers as long as the game is still running
	if (!gameEnded)
	{
		// This condition helps players out who find one McGuffin and then don't do anything for a while
		if (bFirstNeedToSetBattleDialogue && (McGuffinsFound == 1) && ((Level.TimeSeconds - Level.MissionStartTime) >= ForceNeedToSetBattleDialogueWait))
		{
			//Log(self $ " gbxMcGuffinExplosiveVictoryCondition::Tick() starting FIRST need to set timer", 'MPBattleDialogue');
			// GBX:naj - TESTnaj
			//StartNeedToSetTimer();
		}

		if ((NumBombsSet > 0) && (Level.TimeSeconds >= NextNeedToDefuseBattleDialogue))
		{
			if (AllowUSPickup)
			{
				Team = TEAM_German;
			}
			else
			{
				Team = TEAM_US;
			}

			// TODO: Battle Dialog
			EmitBattleDialogToTeamUnits(Team, ExplosivesClass.default.NeedDefuseGroupName);

			//Log(self $ " gbxMcGuffinExplosiveVictoryCondition::Tick() starting need to defuse timer", 'MPBattleDialogue');
			// GBX:naj - TESTnaj
			//StartNeedToDefuseTimer();
		}

		if ((NumBombsSet == 0) && (Level.TimeSeconds >= NextNeedToSetBattleDialogue))
		{
			if (AllowUSPickup)
			{
				Team = TEAM_US;
			}
			else
			{
				Team = TEAM_German;
			}

			// TODO: Battle Dialog
			EmitBattleDialogToTeamUnits(Team, ExplosivesClass.default.NeedSetGroupName);

			//Log(self $ " gbxMcGuffinExplosiveVictoryCondition::Tick() starting need to set timer", 'MPBattleDialogue');
			// GBX:naj - TESTnaj
			//StartNeedToSetTimer();
		}
	}
}

///////////////////////////////////////////////////////////////////////////////////////////////////////
// GBX:naj - Victory condition logic rewritten using Unreal states.
state TNTOnGround extends McGuffinsSpawned
{
	function BeginState()
	{
		//Log( self $ " TNTOnGround::BeginState()", 'RSC' );

		SetTimer( BattleDialogOnGroundDelay, true );
	}

	function EndState()
	{
		//Log( self $ " TNTOnGround::EndState()", 'RSC' );

		SetTimer( 0.0f, false );
	}

	function McGuffinPickedUp(Pawn p)
	{
		//Log( self $ " TNTOnGround::McGuffinPickedUp()", 'RSC' );

		Global.McGuffinPickedUp( P );
		GotoState( 'TNTInPlayersHands' );
	}
	
	function Timer()
	{
		if (AllowUsPickup)
		{
			// TODO: Battle Dialog
			EmitBattleDialogToTeamUnits(TEAM_US, McGuffinClass.default.OnGroundGroupName);
		}

		if (AllowGermanPickup)
		{
			// TODO: Battle Dialog
			EmitBattleDialogToTeamUnits(TEAM_German, McGuffinClass.default.OnGroundGroupName);
		}
	}
}

state TNTInPlayersHands extends McGuffinsSpawned
{
	function BeginState()
	{
		//Log( self $ " TNTInPlayersHands::BeginState()", 'RSC' );

		SetTimer( NeedToSetBattleDialogueInterval, true );
	}
	
	function EndState()
	{
		//Log( self $ " TNTInPlayersHands::EndState()", 'RSC' );

		SetTimer( 0.0f, false );
	}

	function McGuffinDropped(Pawn P)
	{
		//Log( self $ " TNTInPlayersHands::McGuffinDropped()", 'RSC' );

		Global.McGuffinDropped( P );

		if ( McGuffinOwners[ P.PawnTeam ] == 0 )
		{
			GotoState( 'TNTOnGround' );
		}
	}

	function ExplosivesSet(Pawn P)
	{
		//Log( self $ " TNTInPlayersHands::ExplosivesSet()", 'RSC' );

		Global.ExplosivesSet( P );
		GotoState( 'TNTPlanted' );
	}

	function Timer()
	{
		local ETeamIdentifier Team;

		if (AllowUSPickup)
		{
			Team = TEAM_US;
		}
		else
		{
			Team = TEAM_German;
		}

		EmitBattleDialogToTeamUnits(Team, ExplosivesClass.default.NeedSetGroupName);
	}
}

state TNTPlanted extends McGuffinsSpawned
{
	function BeginState()
	{
		//Log( self $ " TNTPlanted::BeginState()", 'RSC' );

		SetTimer( NeedToDefuseBattleDialogueInterval, true );
	}

	function EndState()
	{
		//Log( self $ " TNTPlanted::EndState()", 'RSC' );

		SetTimer( 0.0f, false );
	}

	function ExplosivesDefused(Pawn P)
	{
		//Log( self $ " TNTPlanted::ExplosivesDefused()", 'RSC' );

		Global.ExplosivesDefused( P );
		
		if ( NumBombsSet == 0 )
		{
			if ( McGuffinOwners[ P.PawnTeam ] == 0 )
				GotoState( 'TNTOnGround' );
			else
				GotoState( 'TNTInPlayersHands' );
		}
	}

	function ExplosivesExploded(PlayerController BombingPlayer)
	{
		local ETeamIdentifier Team;

		//Log( self $ " TNTPlanted::ExplosivesExploded()", 'RSC' );

		Global.ExplosivesExploded( BombingPlayer );
		
		if ( iNumBombsExploded == iNumRequiredBombsExploded )
		{
			GotoState( '' );
		}
		else if (NumBombsSet == 0)
		{
			if ( AllowUSPickup )
				Team = TEAM_US;
			else
				Team = TEAM_German;

			if (VictorTeam == TEAM_None)
			{
				if ( McGuffinOwners[ Team ] == 0 )
					GotoState( 'TNTOnGround' );
				else
					GotoState( 'TNTInPlayersHands' );
			}
		}
	}

	function Timer()
	{
		local ETeamIdentifier Team;

		if ( NumBombsSet > 0 )
		{
			if (AllowUSPickup)
			{
				Team = TEAM_German;
			}
			else
			{
				Team = TEAM_US;
			}

			// TODO: Battle Dialog
			EmitBattleDialogToTeamUnits(Team, ExplosivesClass.default.NeedDefuseGroupName);
		}
	}
}
////////////////////////////////////////////////////////////////////////////////////////

defaultproperties
{
	iNumRequiredBombsExploded = 1
	iNumBombsExploded = 0
	NumBombsSet = 0

	MessageSectionName="ExplosivesVictoryCondition"

	bFirstNeedToSetBattleDialogue = true
	NextNeedToSetBattleDialogue = 1000000.0f
	NextNeedToDefuseBattleDialogue = 1000000.0f
	NeedToSetBattleDialogueInterval = 90.0f
	NeedToDefuseBattleDialogueInterval = 5.25f
	ForceNeedToSetBattleDialogueWait = 120.0f

	BombTickingSound = Sound'MP_MISC.STOPWATCH_LOOP'

	bDelayedVictory = true
	VictoryReason = 400

	bNetNotify=true

	bExplosiveReusable=true
}