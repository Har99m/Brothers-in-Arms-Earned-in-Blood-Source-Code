//=============================================================================
// gbxBaseFireTeamSpawnController: Controls the spawning of player fire teams.
//=============================================================================
class gbxBaseFireTeamSpawnController extends Trigger;

var() ETeamIdentifier PlayerTeam;

// Trigger event to spawn characters.
function TriggerTeamForMemoryReport();
function Name GetAppropriateFireTeamName(EUnitType UnitType);

function Trigger(Actor Other, Pawn EventInstigator)
{	
	local int maxFireteams;
	local PlayerController PC;

	PC = PlayerController(EventInstigator.Controller);

	// PSV: 6/17/2004 Added support for 1v2 games
	maxFireteams = GetMaxFireteamsForPlayer(PC);

	Log(self$ " gbxBaseFireTeamSpawnController::Trigger() maxFireteams: "$maxFireteams, 'MP');

	if ( maxFireteams == 1 )
	{		
		// Spawn a single fire team for this player.
		// Make sure we spawn the fire team that matches the player's unit type (Base/Assault)
		if ( EventInstigator.Controller.PlayerReplicationInfo.TeamID == 0 )
		{
			Log(self$ " gbxBaseFireTeamSpawnController::Trigger() Spawning a single assault fire team", 'MP');
			TriggerAssaultTeam(PC);
		}
		else
		{
			Log(self$ " gbxBaseFireTeamSpawnController::Trigger() Spawning a single base fire team", 'MP');
			TriggerBaseOfFireTeam(PC);
		}
	}
	else
	{
		//Spawn two fire teams for this player.		
		Log(self$ " gbxBaseFireTeamSpawnController::Trigger() Spawning two fire teams", 'MP');
		TriggerAssaultTeam(PC);
		TriggerBaseOfFireTeam(PC);
	}
}

function TriggerTeam(name fireTeam, PlayerController PC)
{	
	Log(self$ " gbxBaseFireTeamSpawnController::TriggerTeam() fireTeamName: "$fireTeam$ " PC: "$PC$ " PC.PlayerReplicationInfo.NumLives: "$PC.PlayerReplicationInfo.NumLives, 'MP');
	
	if (fireTeam != 'None' && PC.PlayerReplicationInfo.NumLives > 0)
	{
		TriggerEvent(fireTeam, self, None);

		// Lame hack relying on the fact that this is None until the first spawn completes (See GameInfo.uc) 2005-01-19 JWS
		if (PC.PreviousPawnClass != None)
		{
			PC.PlayerReplicationInfo.NumLives -= 1;

			if ( PC.PlayerReplicationInfo.NumLives <= 0 )
			{	
				PC.PlayerReplicationInfo.bOutofLives = true;
			}	
		}
	}
}

function TriggerAssaultTeam(PlayerController PC)
{
	local Name FireTeamName;

	Log(self$ " gbxBaseFireTeamSpawnController::TriggerAssaultTeam() PC: "$PC, 'MP');

	FireTeamName = GetAppropriateFireTeamName(UnitType_Assault);
	TriggerTeam(FireTeamName, PC);
}

function TriggerBaseOfFireTeam(PlayerController PC)
{
	local Name FireTeamName;

	Log(self$ " gbxBaseFireTeamSpawnController::TriggerBaseOfFireTeam() PC: "$PC, 'MP');

	FireTeamName = GetAppropriateFireTeamName(UnitType_Base);
	TriggerTeam(FireTeamName, PC);
}

function TriggerTeamByUnitType( int iUnitType, PlayerController PC )
{
	//Log( self$ " gbxBaseFireTeamSpawnController::TriggerTeamByUnitType()", 'PSV');

	if ( iUnitType == 0 )
	{
		TriggerAssaultTeam(PC);
	}
	else
	{
		TriggerBaseOfFireTeam(PC);
	}

	// Make sure the fireteam that just spawned in is told to fall out at their location
	//Log( self$ " gbxBaseFireTeamSpawnController::TriggerTeamByUnitType() Telling reinforcements to fallout", 'PSV');
	//PC.OrderFallOut( false, true );
}

function int GetMaxFireteamsForPlayer(PlayerController PC)
{
	local Name AssaultName, FireName;
	local int maxFireteams;

	assert(PlayerTeam == ETeamIdentifier(PC.PlayerReplicationInfo.Team.TeamIndex));

	maxFireteams = 0;

	AssaultName = GetAppropriateFireTeamName(UnitType_Assault);
	FireName = GetAppropriateFireTeamName(UnitType_Base);

	if (AssaultName != '')
	{
		maxFireteams++;
	}

	if (FireName != '')
	{
		maxFireteams++;
	}

	//Log(self $ " gbxBaseFireTeamSpawnController::GetMaxFireteamsForPlayer() PC = " $ PC $ " AssaultName = " $ AssaultName $ " FireName = " $ FireName $ " maxFireteams = " $ maxFireteams, 'JWS');

	return maxFireteams;
}

defaultproperties
{
	RemoteRole=ROLE_None
}
