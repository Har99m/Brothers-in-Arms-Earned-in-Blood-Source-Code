// GEARBOX 2004-03-17 JWS created
//
// this is the base of all victory conditions in the map

class gbxVictoryCondition extends gbxBaseVictoryCondition
	abstract placeable
	native;

const VICTORY_DELAY = 5.0f;

// properties

var() ETeamIdentifier WinsWhenTimerExpires; // which team wins automatically at the end of the mission timer if no other victory condition is satisfied.
											// this defines the burden of victory; the team NOT specified has the burden of victory

var() bool bDelayedVictory;					// If true, the game will end a short time after victory is achieved

var() bool bVictoryDisabled;				// If true, then the game will not end until this has been set back to false;

// internal variables
var bool gameEnded;
var bool IsGameOn;
var string VictoryMessageTags[3];	// victory Message tags for TEAM_None, TEAM_US, and TEAM_German. These tags correspond to entries in an int file
var string MessageSectionName;				// the name of the section in the int file which contains the messages for this VC

var const int VictoryReason; // derived classes should define a value for this, but should never reference it directly. Instead use GetVictoryReason()

// Delayed Victory Support
var float TimeToEndTheGame; // when Level.TimeSeconds >= this time, the victory condition will end the game
var ETeamIdentifier DelayedVictoryWinningTeam;
var int DelayedVictoryReason;

// returns which team is currently ahead, used to determine a winner when the mission timer expires
function ETeamIdentifier WhoIsAhead();

function bool DoesTeamHaveReinforcementsLeft(ETeamIdentifier team)
{
	local bool rslt;
	local PlayerController PC;
	
	rslt = false;

	for ( PC = Level.PlayerControllerList; PC != None; PC = PC.nextPlayerController )
	{
		if (PC.PlayerReplicationInfo.Team != None &&
			PC.PlayerReplicationInfo.Team.TeamIndex == team &&
			PC.PlayerReplicationInfo.NumLives > 0)
		{
			rslt = true;
			break;
		}
	}
	
	return rslt;
}

// returns true if a team has won, and if so, sets WinningTeam to be that winner. This function is called every tick by the GameInfo to see
// if the victory condition was won in this tick. Note that the mission timer compeletion victor is not determined here.
// base class version does nothing.
function bool HasATeamWon(out ETeamIdentifier WinningTeam, out int reason)
{
	return false;
}

function bool CheckForVictory(out ETeamIdentifier WinningTeam, out int reason)
{
	local bool result;
	local WargameMultiplayer mpgi;
	local gbxVictoryCondition vc;

	//Log( " gbxVictoryCondition::CheckForVictory()", 'MP' );

	if ( !bVictoryDisabled )		// Victory can be temporarily disabled
	{
	if (TimeToEndTheGame == 0.0f)
	{
		result = HasATeamWon(WinningTeam, reason);

		if (result)
		{
			//08/11/2005 LAS:If there is a winning team, we should stop any gbxTimerVictoryConditions so that they don't 
			//Accidentally trigger a different winning team... See BUG 19295.
			foreach DynamicActors( class'gbxVictoryCondition', vc )
			{
				if(vc.IsA('gbxTimerVictoryCondition'))
				{
					vc.GotoState('TimerDisabled');
				}
			}
			
			if (bDelayedVictory)
			{
					//Log( " gbxVictoryCondition::CheckForVictory() bDelayedVictory is TRUE!", 'MP' );
					
				TimeToEndTheGame = Level.TimeSeconds + VICTORY_DELAY;

				result = false;
				DelayedVictoryWinningTeam = WinningTeam;
				DelayedVictoryReason = reason;

				mpgi = WargameMultiplayer(Level.Game);
				mpgi.bGameEndingTime = true;
			}
			else
			{
				TimeToEndTheGame = Level.TimeSeconds;
			}
		}
	}
	else
	{
		if (Level.TimeSeconds >= TimeToEndTheGame)
		{
				//Log( " gbxVictoryCondition::CheckForVictory() Level.TimeSeconds >= TimeToEndTheGame", 'MP' );
			result = true;
			WinningTeam = DelayedVictoryWinningTeam;
			reason = DelayedVictoryReason;
		}
		else
		{
			result = false;
		}
	}
	}

	return result;
}

function Tick(float DeltaSeconds)
{
	local ETeamIdentifier WinningTeam;
	local int reason;
	//Log( self$ " gbxVictoryCondition::Tick() IsGameOn: "$IsGameOn, 'MP' );
	
	// see if a team definitively won the victory condition
	if (IsGameOn && !gameEnded && CheckForVictory(WinningTeam, reason))
	{
		EndGame(WinningTeam, reason);
	}

	Super.Tick(DeltaSeconds);
}

// make the game end, declaring the given team as the winner
function EndGame(ETeamIdentifier WinningTeam, int reason)
{
	local PlayerReplicationInfo pri;
	local int i;
	
	for (i = 0; i < Level.Game.GameReplicationInfo.PRIArray.Length; i++)
	{
		pri = Level.Game.GameReplicationInfo.PRIArray[i];

		if (pri.Team != None && pri.Team.TeamIndex == WinningTeam)
		{
			break;
		}
	}

	//Log(self $ "WargameMultiplayer::EndGame() Declaring " $ pri $ " to be the nominal winner for team " $ WinningTeam $ " reason = " $ reason, 'MP');

	Level.Game.GameReplicationInfo.WinningTeam = WinningTeam;
	Level.Game.EndGame(pri, string(reason));

	BroadcastLocalizedMessage(class'gbxMPVictoryMessage', PackVictoryReason(WinningTeam, reason));

	gameEnded = true;
}

function SetGameOn(bool gameOn)
{
	IsGameOn = gameOn;
}

simulated function String FormatTime( int Seconds )
{
    local int Minutes, Hours;
    local String Time;

    if( Seconds > 3600 )
    {
        Hours = Seconds / 3600;
        Seconds -= Hours * 3600;

        Time = Hours$":";
	}
	Minutes = Seconds / 60;
    Seconds -= Minutes * 60;

    if( Minutes >= 10 )
        Time = Time $ Minutes $ ":";
    else
        Time = Time $ "0" $ Minutes $ ":";

    if( Seconds >= 10 )
        Time = Time $ Seconds;
    else
        Time = Time $ "0" $ Seconds;

    return Time;
}

simulated function int GetVictoryReason()
{
	return VictoryReason;
}

function int PackVictoryReason(int winningTeamIndex, int reason)
{
	return reason + winningTeamIndex + 1;
}

// translates a victory reason into a localized victory message. returns true if the victory condition handled it, false if not.
simulated function bool UnpackVictoryReason(int reason, out int WinningTeamIndex, out string message)
{
	local bool result;
	local string key;
	local int OurVictoryReason;
	local int comparison;

	result = false;

	Log(self $ " UnpackVictoryReason() reason = " $ reason, 'JWS');

	OurVictoryReason = GetVictoryReason();
	WinningTeamIndex = ((reason % OurVictoryReason) - 1) % 100;
	comparison = reason - WinningTeamIndex - 1;

	if (comparison == OurVictoryReason)
	{
		key = VictoryMessageTags[Clamp(WinningTeamIndex, 0, 2)];
		message = Level.S_Localize(key, , MessageSectionName);
		
		result = true;

		Log(self $ " UnpackVictoryReason() WinningTeamIndex = " $ WinningTeamIndex $ " message = " $ message, 'JWS');
	}

	return result;
}

function EmitBattleDialogToTeamUnits(ETeamIdentifier Team, Name SpeechGroupName)
{
	local MultiplayerUnit Unit;

	if( IsGameOn && Level.Game.GameReplicationInfo.GameType != GT_SKIRMISH )
	{
		Log(self $ " EmitBattleDialogToTeamUnits(Team = " $ Team $ ", " $ SpeechGroupName $ ")", 'MPBattleDialogue');

		if (Team != TEAM_None)
		{
			foreach DynamicActors(class'MultiplayerUnit', Unit)
			{
				if (Team == Unit.Team)
				{
					Log(self $ " EmitBattleDialogToTeamUnits() speaking to Unit " $ Unit $ " Unit Team " $ Unit.Team, 'MPBattleDialogue');

					Unit.SpeakAbout(SpeechGroupName);
				}
			}
		}

		Log(self $ " EmitBattleDialogToTeamUnits() done", 'JWS');
	}
}

function EmitBattleDialogToUnits(Pawn EventInstigator, Name YouSpeechGroupName, Name AllySpeechGroupName, Name EnemySpeechGroupName)
{
	local MultiplayerUnit Unit;
	local PlayerReplicationInfo PRI;

	if( IsGameOn && Level.Game.GameReplicationInfo.GameType != GT_SKIRMISH )
	{
		PRI = EventInstigator.Controller.PlayerReplicationInfo;

		Log(self $ " EmitBattleDialogToUnits(" $ EventInstigator $ " PRI.Team = " $ PRI.Team.TeamIndex $ " PRI.TeamID = " $ PRI.TeamID $ ", " $ YouSpeechGroupName $ ", " $ AllySpeechGroupName $ ", " $ EnemySpeechGroupName $ ")", 'MPBattleDialogue');

		if (PRI.Team != None)
		{
			foreach DynamicActors(class'MultiplayerUnit', Unit)
			{
				if (PRI.Team.TeamIndex == Unit.Team)
				{
					if (PRI.TeamID == Unit.TeamMemberID)
					{
						if (YouSpeechGroupName != '')
						{
							Log(self $ " EmitBattleDialogToUnits() speaking You to Unit " $ Unit $ " Unit Team " $ Unit.Team $ " Unit TeamID " $ Unit.TeamMemberID, 'MPBattleDialogue');

							Unit.SpeakAbout(YouSpeechGroupName);
						}
					}
					else
					{
						if (AllySpeechGroupName != '')
						{
							Log(self $ " EmitBattleDialogToUnits() speaking Ally to Unit " $ Unit $ " Unit Team " $ Unit.Team $ " Unit TeamID " $ Unit.TeamMemberID, 'MPBattleDialogue');

							Unit.SpeakAbout(AllySpeechGroupName);
						}
					}
				}
				else
				{
					if (EnemySpeechGroupName != '')
					{
						Log(self $ " EmitBattleDialogToUnits() speaking Enemy to Unit " $ Unit $ " Unit Team " $ Unit.Team $ " Unit TeamID " $ Unit.TeamMemberID, 'MPBattleDialogue');

						Unit.SpeakAbout(EnemySpeechGroupName);
					}
				}
			}
		}

		Log(self $ " EmitBattleDialogToUnits() done", 'MPBattleDialogue');
	}
}

// Callback functions called from WargameMultiplayer/WargameSkirmish Killed() function if VC is registered for killed notify
function NotifyAICasualty( Pawn AIPawn, Pawn Killer );
function NotifyPlayerCasualty( Pawn PlayerPawn );

defaultproperties
{
	WinsWhenTimerExpires = TEAM_German

	VictoryMessageTags(0)="NOVICTORY"
	VictoryMessageTags(1)="USVICTORY"
	VictoryMessageTags(2)="DEVICTORY"
	MessageSectionName="VictoryCondition"

	gameEnded = false
	IsGameOn = false

	TimeToEndTheGame = 0.0f
	bDelayedVictory = false
	bVictoryDisabled = false

	bAlwaysRelevant = true
	RemoteRole = ROLE_DumbProxy
}