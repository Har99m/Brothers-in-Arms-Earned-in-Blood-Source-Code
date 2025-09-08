// GEARBOX 2004-05-28 JWS created
//
// usage: place this in a map to allow teams to win by killing the opponent
class gbxLastManStandingVictoryCondition extends gbxSecondaryVictoryCondition
	placeable;

// properties

var() bool AllowUSVictory;		// allows US to win via LMS
var() bool AllowGermanVictory;	// allows German to win via LMS

// internal state

function bool HasATeamWon(out ETeamIdentifier WinningTeam, out int reason)
{
	local gbxPawn gbxP;
	local bool hasSomeoneWon;
	local bool USAlive, DEAlive;

	if (gbxPawnList(Level.PawnList).GetAmerican(0, gbxP) != -1)
	{
		USAlive = true;
	}
	else
	{
		USAlive = false;
	}

	if (gbxPawnList(Level.PawnList).GetGerman(0, gbxP) != -1)
	{
		DEAlive = true;
	}
	else
	{
		DEAlive = false;
	}

	if (!DEAlive && USAlive && AllowUSVictory && (DoesTeamHaveReinforcementsLeft(TEAM_German) == false))
	{
		WinningTeam = TEAM_US;
		hasSomeoneWon = true;
		reason = GetVictoryReason();

		Log("US won by LastManStanding", 'JWS');
	}
	else if (!USAlive && DEAlive && AllowGermanVictory && (DoesTeamHaveReinforcementsLeft(TEAM_US) == false))
	{
		WinningTeam = TEAM_German;
		hasSomeoneWon = true;
		reason = GetVictoryReason();

		Log("Germans won by LastManStanding", 'JWS');
	}
	else
	{
		hasSomeoneWon = false;
	}

	return hasSomeoneWon;
}

function notinship AllowPlayerToPlayAlone(bool gameOn)
{
	if (Level.Game.NumPlayers == 1 && gameOn) // this is a hack for development; it allows us to start a MP game with only 1 player to test maps
	{
		IsGameOn = false;
	}
}

function SetGameOn(bool gameOn)
{
	IsGameOn = gameOn;

	AllowPlayerToPlayAlone(gameOn);
}

defaultproperties
{
	AllowUSVictory	   = true
	AllowGermanVictory = true

	VictoryReason=100;
	MessageSectionName="LastManStandingVictoryCondition"

	bDelayedVictory = true
}