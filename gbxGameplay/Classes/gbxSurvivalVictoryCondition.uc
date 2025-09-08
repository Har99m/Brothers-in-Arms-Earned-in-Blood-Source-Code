// usage: place this in a map to allow skirmish players to be defeated when a player, all players or any AI are killed
class gbxSurvivalVictoryCondition extends gbxSecondaryVictoryCondition
	placeable;

// properties
var() bool FailureOnAICasualty;				// If true, victory condition will trigger on any ally AI casualty
var() bool FailureOnPlayerCasualty;			// If true, victory condition will trigger when any player dies
var() bool FailureOnAllPlayersDead;			// If true, victory condition will trigger when all players are dead

// internal state
var ETeamIdentifier PlayerTeam;				// The team the player is on
var bool bAICasualty;						// If true, then a friendly AI has been killed
var bool bPlayerCasualty;					// If true, then a player has been killed

function PostNetBeginPlay()
{
	local gbxFireTeamSpawnControllerSkirmish spawner;
	//Log( " gbxSurvivalVictoryCondition::PostNetBeginPlay()", 'MP' );

	Super.PostNetBeginPlay();

	// Find out what team the players are on and stash for use later
	foreach DynamicActors( class'gbxFireTeamSpawnControllerSkirmish', spawner )
	
	if ( spawner != None )
	{
		PlayerTeam = spawner.PlayerTeam;
	}

	//Log( " gbxSurvivalVictoryCondition::PostNetBeginPlay() PlayerTeam set to: "$PlayerTeam, 'MP' );

	// Register for killed notify with game info
	if ( Level.Game.IsA('WargameSkirmish') )
	{
		//Log( " gbxSurvivalVictoryCondition::PostNetBeginPlay() Registering self with WargameSkirmish for killed notify.", 'MP' );
		WargameSkirmish(Level.Game).RegisterForKilledNotify( self );
	}
}

// In case we ever support this...
/*function Reset()
{
	bAICasualty = false;
	bPlayerCasualty = false;

	// If PostNetBeginPlay() doesn't get called again, we need to get player's team again
}*/

// Returning false since we never want this VC to be paused
function bool Pause(gbxPrimaryVictoryCondition pauser)
{
	Log( " gbxSurvivalVictoryCondition::Pause() Returning false since we never want this VC to be paused!", 'MP' );
	
	return false;
}

function NotifyAICasualty( Pawn AIPawn, Pawn Killer )
{
	//Log( " gbxSurvivalVictoryCondition::NotifyAICasualty() AIPawn: "$AIPawn, 'MP' );

	if ( AIPawn.PawnTeam == PlayerTeam )
	{
		bAICasualty = true;
	}
}

function NotifyPlayerCasualty( Pawn PlayerPawn )
{
	//Log( " gbxSurvivalVictoryCondition::NotifyPlayerCasualty() PlayerPawn: "$PlayerPawn, 'MP' );

	if ( PlayerPawn.PawnTeam == PlayerTeam )
	{
		bPlayerCasualty = true;
	}
}

function bool HasATeamWon(out ETeamIdentifier WinningTeam, out int reason)
{
	local PlayerController PC;
	local bool hasSomeoneWon;
	//Log( " gbxSurvivalVictoryCondition::HasATeamWon()", 'MP' );

	if ( bAICasualty && FailureOnAICasualty )
	{
		hasSomeoneWon = true;
	}
	else if ( bPlayerCasualty )
	{
		if (FailureOnPlayerCasualty)
		{
			hasSomeoneWon = true;
		}
		else if (Level.Game.IsA('WargameSkirmish') && (WargameSkirmish(Level.Game).GameType == SGT_TourOfDuty))
		{
			hasSomeoneWon = true;
		}
	}
	
	if ( !hasSomeoneWon && FailureOnAllPlayersDead )
	{
		for ( PC=Level.PlayerControllerList; PC!=None; PC=PC.nextPlayerController )
		{
			//Log( " gbxSurvivalVictoryCondition::HasATeamWon() gbxPlayerController(PC).IsDead(): "$gbxPlayerController(PC).IsDead(), 'MP' );

			if ( PC.PlayerReplicationInfo.bBot )
				continue;
				
			if ( PC.IsDead() || PC.IsSpectating() )
			{
				hasSomeoneWon = true;		
			}
			else
			{
				hasSomeoneWon = false;
				break;
			}
		}
	}

	//Log( " gbxSurvivalVictoryCondition::HasATeamWon() hasSomeoneWon: "$hasSomeoneWon, 'MP' );

	if ( hasSomeoneWon )
	{
		reason = GetVictoryReason();

		if ( PlayerTeam == TEAM_US )
			WinningTeam = TEAM_German;
		else if ( PlayerTeam == TEAM_German )
			WinningTeam = TEAM_US;

		//Log( " gbxSurvivalVictoryCondition::HasATeamWon() WinningTeam: "$WinningTeam$ " reason: "$reason, 'MP' );
	}

	return hasSomeoneWon;
}

defaultproperties
{
	FailureOnAICasualty = false
	FailureOnPlayerCasualty = false
	FailureOnAllPlayersDead = true

	VictoryReason=500;
	MessageSectionName="SurvivalVictoryCondition"

	bDelayedVictory = false
}