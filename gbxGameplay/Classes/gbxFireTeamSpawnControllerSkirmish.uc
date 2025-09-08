//======================================================================================================
// gbxFireTeamSpawnControllerSkirmish: Controls the spawning of player fire teams in skirmish matches.
//======================================================================================================
class gbxFireTeamSpawnControllerSkirmish extends gbxBaseFireTeamSpawnController;

var() Name SoloAssaultTeam;
var() Name CoopAssaultTeam;

var() Name SoloBaseOfFireTeam;
var() Name CoopBaseOfFireTeam;
var int	nTODAssaultMembers;
var int	nTODBaseMembers;

function Trigger(Actor Other, Pawn EventInstigator)
{
	local WargameSkirmish gi;
	local int teamSize;

	gi = WargameSkirmish(Level.Game);

	if (gi.GameType == SGT_TourOfDuty)
	{
		// Is this a solo or coop game?
		if ( gi.PlayerTeam == TEAM_German )
			teamSize = gi.GetTeam(TEAM_German).Size;
		else 
			teamSize = gi.GetTeam(TEAM_US).Size;

//		if (teamSize == 1)
//		{
			nTODAssaultMembers = gi.iFireTeams[0];
			nTODBaseMembers = gi.iFireTeams[1];
//		}
//		else
//		{
//			nTODBaseMembers = gi.iFireTeams[1];
//			nTODAssaultMembers = gi.iFireTeams[0];
//			if ((nTODBaseMembers == 0) && (nTODAssaultMembers >= 2))
//			{
//				nTODBaseMembers = nTODBaseMembers + 1;
//				nTODAssaultMembers = nTODAssaultMembers - 1;
//			}
//			else if ((nTODAssaultMembers == 0) && (nTODBaseMembers >= 2))
//			{
//				nTODAssaultMembers = nTODAssaultMembers + 1;
//				nTODBaseMembers = nTODBaseMembers - 1;
//			}
//		}
	}
	Super.Trigger( Other, EventInstigator );
}

function Name GetAppropriateFireTeamName(EUnitType UnitType)
{
	local Name result;
	local int teamSize;
	local WargameSkirmish gi;

	result = 'None';

	if ( Level.Game.IsA( 'WargameSkirmish' ) )
	{
		gi = WargameSkirmish(Level.Game);

		// Is this a solo or coop game?
		if ( gi.PlayerTeam == TEAM_German )
	        teamSize = gi.GetTeam(TEAM_German).Size;
		else 
			teamSize = gi.GetTeam(TEAM_US).Size;
				
		log( self$ " gbxFireTeamSpawnControllerSkirmish::GetAppropriateFireTeamName() teamSize: "$teamSize, 'MP' );

		if ( teamSize == 1 )			// solo
		{
			log( self$ " gbxFireTeamSpawnControllerSkirmish::GetAppropriateFireTeamName() teamSize == 1", 'MP' );
			if (UnitType == UnitType_Assault)
			{
				log( self$ " gbxFireTeamSpawnControllerSkirmish::GetAppropriateFireTeamName() result == HeadsUpAssaultTeam", 'MP' );
				result = SoloAssaultTeam;
			}
			else if (UnitType == UnitType_Base)
			{
				log( self$ " gbxFireTeamSpawnControllerSkirmish::GetAppropriateFireTeamName() result == HeadsUpBaseOfFireTeam", 'MP' );
				result = SoloBaseOfFireTeam;
			}
		}
		else if ( teamSize == 2 )		// co-op game
		{
			log( self$ " gbxFireTeamSpawnControllerSkirmish::GetAppropriateFireTeamName() teamSize == 2", 'MP' );
			if (UnitType == UnitType_Assault)
			{
				log( self$ " gbxFireTeamSpawnControllerSkirmish::GetAppropriateFireTeamName() result == PairedAssaultTeam", 'MP' );
				result = CoopAssaultTeam;
			}
			else if (UnitType == UnitType_Base)
			{
				log( self$ " gbxFireTeamSpawnControllerSkirmish::GetAppropriateFireTeamName() result == PairedBaseOfFireTeam", 'MP' );
				result = CoopBaseOfFireTeam;
			}
		}
	}
	else
	{
		log( self$ " gbxFireTeamSpawnControllerSkirmish::GetAppropriateFireTeamName() Level.Game is not a WargameSkirmish game!", 'MP' );
	}
	
	log( self$ " gbxFireTeamSpawnControllerSkirmish::GetAppropriateFireTeamName() Returning "$result$ " as the appropriate fire team name.", 'MP' );

	return result;
}

function TriggerTeamForMemoryReport()
{
	if (CoopAssaultTeam != 'None')
	{
		TriggerEvent(CoopAssaultTeam, self, None);
	}
	
	if (SoloAssaultTeam != 'None')
	{
		TriggerEvent(SoloAssaultTeam, self, None);
	}
}

function bool IsPlayerUnderdog(ETeamIdentifier Team)
{
	// Returning false for now.  What happens if we're playing a coop game and the client leaves?
	// Does the server keep playing at the coop difficulty?  
	return false;
}

function TriggerTeam(name fireTeam, PlayerController PC)
{	
	Log(self$ " gbxBaseFireTeamSpawnControllerSkirmish::TriggerTeam() fireTeamName: "$fireTeam$ " PC: "$PC$ " PC.PlayerReplicationInfo.NumLives: "$PC.PlayerReplicationInfo.NumLives, 'MP');
	
	if (fireTeam != 'None')
	{
		TriggerEvent(fireTeam, self, None);

		// Lame hack relying on the fact that this is None until the first spawn completes (See GameInfo.uc) 2005-01-19 JWS
		PC.PlayerReplicationInfo.bOutofLives = true;
	}
}

function TriggerAssaultTeam(PlayerController PC)
{
	local gbxCharacterSpawner	aSpawner;
	local Name FireTeamName;
	local WargameSkirmish gi;
	local int nCheckpointID, nIdx, nHealth;

	gi = WargameSkirmish(Level.Game);

	Log(self$ " gbxBaseFireTeamSpawnControllerSkirmish::TriggerAssaultTeam() PC: "$PC$" - "$gi.GameType$" - "$nTODAssaultMembers, 'MP');

	FireTeamName = GetAppropriateFireTeamName(UnitType_Assault);

	if ((gi.GameType == SGT_TourOfDuty) && (nTODAssaultMembers != -1))
	{
		foreach DynamicActors( class'gbxCharacterSpawner', aSpawner, FireTeamName )
		{
			if (nTODAssaultMembers > 0)
			{
				nTODAssaultMembers = nTODAssaultMembers - 1;
				continue;
			}
			aSpawner.bSpawnDisabled = true;
		}
	}
	else if (gi.GameType == SGT_Objective)
	{
		nCheckpointID = Level.MissionManager.SkirmishGetCheckpointID();
		if ((nCheckpointID > 0) && !(Level.MissionManager.SkirmishPawnRespawn()))
		{
			nIdx = 0;
			foreach DynamicActors( class'gbxCharacterSpawner', aSpawner, FireTeamName )
			{
				if (aSpawner.bSpawnDisabled)
				{
					continue;
				}
				// GBX:PAD: I hate enum's with a passion in this engine, so the "1" I'm passing in here is the second
				// enum for the unit types.
				if (Level.MissionManager.SkirmishGetCheckpointPawnHealth( AnimPawn(PC.Pawn), nIdx, 0, nHealth ))
				{
					aSpawner.nSpawnHealth = nHealth;
					if (nHealth <= 0)
					{
						aSpawner.bSpawnDisabled = true;
					}
				}
				else
				{
					aSpawner.bSpawnDisabled = true;
				}
				nIdx++;
			}
		}
	}
	TriggerTeam(FireTeamName, PC);
}

function TriggerBaseOfFireTeam(PlayerController PC)
{
	local gbxCharacterSpawner	aSpawner;
	local Name FireTeamName;
	local WargameSkirmish gi;
	local int nCheckpointID, nIdx, nHealth;

	gi = WargameSkirmish(Level.Game);
	
	Log(self$ " gbxBaseFireTeamSpawnControllerSkirmish::TriggerBaseOfFireTeam() PC: "$PC$" - "$gi.GameType$" - "$nTODAssaultMembers, 'MP');

	FireTeamName = GetAppropriateFireTeamName(UnitType_Base);

	if ((gi.GameType == SGT_TourOfDuty) && (nTODBaseMembers != -1))
	{
		foreach DynamicActors( class'gbxCharacterSpawner', aSpawner, FireTeamName )
		{
			if (nTODBaseMembers > 0)
			{
				nTODBaseMembers = nTODBaseMembers - 1;
				continue;
			}
			aSpawner.bSpawnDisabled = true;
		}
	}
	else if (gi.GameType == SGT_Objective)
	{
		nCheckpointID = Level.MissionManager.SkirmishGetCheckpointID();
		if ((nCheckpointID > 0) && !(Level.MissionManager.SkirmishPawnRespawn()))
		{
			nIdx = 0;
			foreach DynamicActors( class'gbxCharacterSpawner', aSpawner, FireTeamName )
			{
				if (aSpawner.bSpawnDisabled)
				{
					continue;
				}
				// GBX:PAD: I hate enum's with a passion in this engine, so the "1" I'm passing in here is the second
				// enum for the unit types.
				if (Level.MissionManager.SkirmishGetCheckpointPawnHealth( AnimPawn(PC.Pawn), nIdx, 1, nHealth ))
				{
					aSpawner.nSpawnHealth = nHealth;
					if (nHealth <= 0)
					{
						aSpawner.bSpawnDisabled = true;
					}
				}
				else
				{
					aSpawner.bSpawnDisabled = true;
				}
				nIdx++;
			}
		}
	}
	TriggerTeam(FireTeamName, PC);
}

defaultproperties
{
}
