// GEARBOX 2004-05-06 JWS created
//
// usage: specifies a location that a McGuffin can be in the map
class gbxMcGuffinLocation extends Actor
	placeable;

// properties
var() Name BeaconTag;				// indicates which gbxMcGuffinBeacon to use for this location
var() bool Valid2P;					// indicates this location can be used in a 2 player game
var() bool Valid3PUSUnderdog;			// indicates this location can be used in a 3 player game when the Us team is the underdog 
var() bool Valid3PGermanUnderdog;		// indicates this location can be used in a 3 player game when the German team is the underdog
var() bool Valid4P;					// indicates this location can be used in a 4 player game

// internal state
var bool McGuffinSpawnedHere;
var bool TouchedUS, TouchedGerman;
var gbxMcGuffinBeacon Beacon;
var() int	nCheckpointID;

function PreBeginPlay()
{
	beacon = GetAssociatedBeacon();

	Beacon.AssignToLocation(self);

	Super.PreBeginPlay();
}

function bool IsValid()
{
	local bool valid;
	local int playercount;
	local WargameMultiplayer mpgi;
	local int nSavedCheckpointID;

	mpgi = WargameMultiplayer(Level.Game);

	if (mpgi != None)
	{
		playercount = mpgi.GetNumberOfActualPlayers();

		if ( Level.Game.IsA('WargameSkirmish') )
		{
			if (mpgi.CanUseCheckpoints( -1 ))
			{
				nSavedCheckpointID = Level.MissionManager.SkirmishGetCheckpointID();
			}
			
			if ( playercount > 0 )
			{
				if ((nSavedCheckpointID >= 0) && (nCheckpointID >= 0))
				{
					if (nSavedCheckpointID == nCheckpointID)
					{
						valid = Valid2P;
					}
					else
					{
						valid = false;
					}
				}
				else
				{
					valid = Valid2P;
				}
			}
		}
		else if ( Level.Game.IsA('WargameMultiplayer') )
		{
			if (playercount == 2)
			{
				valid = Valid2P;
			}
			else if (playercount == 3)
			{
				if (mpgi.IsPlayerUnderdog(TEAM_US))
				{
					valid = Valid3PUSUnderdog;
				}
				else
				{
					valid = Valid3PGermanUnderdog;
				}
			}
			else
			{
				valid = Valid4P;
			}
		}	
	}
	else
	{
		valid = false;
	}

	return valid;
}

function gbxMcGuffinBeacon GetAssociatedBeacon()
{
	foreach DynamicActors(class'gbxMcGuffinBeacon', Beacon, BeaconTag)
	{
		break;
	}

	Log(self $ " gbxMcGuffinLocation::GetAssociatedBeacon() found beacon " $ Beacon $ " to match BeaconTag=" $ BeaconTag, 'JWS');

	return Beacon;
}

function McGuffinSpawned(gbxMcGuffinPickup pickup)
{
	// let the associated beacon know that it has the McGuffin, since by default the Beacon follows the Location
	Beacon.AssignToPickup(pickup);
	pickup.SetFoundWhenPickedUp(true);
	McGuffinSpawnedHere = true;
}

function AllMcGuffinsFound()
{
	if (!McGuffinSpawnedHere)
	{
		Beacon.TurnOff(TEAM_None);
		// Fixes Bug 1314: Once all McGuffins are found, any locations that were never visited should not give players messages
		// about finding the McGuffin.
		TouchedUS = true;
		TouchedGerman = true;
	}
}

function MarkAsUnused()
{
	Log(self $ " gbxMcGuffinLocation::MarkAsInvalid() turning associated beacon off.", 'JWS');
	Beacon.TurnOff(TEAM_None);
}

function Touch(Actor Other)
{
	local ETeamIdentifier teamid;
	local gbxPlayerPawn p;

	Super.Touch(Other);

	p = gbxPlayerPawn(Other);

	if (p != None && !McGuffinSpawnedHere)
	{
		teamid = p.PawnTeam;

		if ((teamid == TEAM_US && !TouchedUS && Beacon.VictoryCondition.AllowUSPickup) || (teamid == TEAM_German && !TouchedGerman && Beacon.VictoryCondition.AllowGermanPickup))
		{
			Log(self $ " gbxMcGuffinLocation::Touch() McGuffin not found, turning beacon off", 'JWS');
			Beacon.TurnOff(teamid);

			// tell the player and his teammate that a McGuffin was not found
			PlayerController(p.Controller).ReceiveLocalizedMessage(class'gbxMcGuffinObjectMessage', 3, p.Controller.PlayerReplicationInfo, None, Beacon.VictoryCondition.McGuffinClass);

			if (teamid == TEAM_US)
			{
				TouchedUS = true;
			}
			else
			{
				TouchedGerman = true;
			}
		}
	}
}

defaultproperties
{
	bCollideActors = true
	CollisionRadius = 384.0f;

	Tag = McGuffinLocation
	BeaconTag = McGuffinBeacon
	bHidden = true
	Valid2P = true
	Valid3PUSUnderdog = true
	Valid3PGermanUnderdog = true
	Valid4P = true
	McGuffinSpawnedHere = false
	TouchedUS = false
	TouchedGerman = false
	nCheckpointID = -1
}