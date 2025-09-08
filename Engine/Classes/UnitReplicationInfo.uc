// GEARBOX 2004-10-13 JWS created
class UnitReplicationInfo extends ReplicationInfo
	native;

var TeamInfo	Team;
var EUnitType	Type;
var int			TeamID;
var float		Score;

replication
{
	// Things the server should send to the client.
	reliable if ( bNetDirty && (Role == Role_Authority) )
		Team, Type, TeamID, Score;
}

simulated function bool BelongsToPlayer(PlayerReplicationInfo PRI)
{
	local bool result;
	local TeamInfo TI;

	result = false;

	TI = PRI.Team;
	if (TI != None)
	{
		if (TI.TeamIndex == Team.TeamIndex &&
			PRI.TeamID   == TeamID)
		{
			result = true;
		}
	}

	return result;
}

simulated function PostNetBeginPlay()
{
	local GameReplicationInfo GRI;

	ForEach DynamicActors(class'GameReplicationInfo',GRI)
	{
		GRI.AddURI(self);
		break;
	}

	Super.PostNetBeginPlay();
}

simulated function Destroyed()
{
	local GameReplicationInfo GRI;

	ForEach DynamicActors(class'GameReplicationInfo',GRI)
	{
		GRI.RemoveURI(self);
	}

    Super.Destroyed();
}


defaultproperties
{
	Score = 0.0f

	RemoteRole=ROLE_SimulatedProxy
	bAlwaysRelevant=True
}
