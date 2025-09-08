// GEARBOX 2004-05-25 JWS created
//
// usage: configurable beacon for the location of the McGuffin or the McGuffin target
class gbxMcGuffinBeacon extends gbxLocalizedWaypointBeacon
	placeable
	native;

// properties
var() Name McGuffinTag;				// indicates which McGuffin type this will track

// internal state
var gbxMcGuffinBeaconOwner BeaconOwner;
var gbxMcGuffinVictoryCondition VictoryCondition;

var bool EnabledUS, EnabledGerman;	// the beacon is turned off for a given team (no longer visible under any circumstances)

var Color FriendlyHeldColor;
var Color EnemyHeldColor;
var Color FriendlyDroppedColor;
var Color EnemyDroppedColor;
var Color EmptyLocationColor;
var Color UnfoundColor;


native simulated function Actor FindClosestWaypoint( Pawn aPlayerPawn );
native simulated function bool VisibleToPlayer( PlayerController PC );
native simulated function vector GetLocationForPlayer( PlayerController PC );
native simulated function Color GetMarkerColorForPlayer( PlayerController PC );

cpptext
{
	virtual AActor* FindClosestWaypoint( APawn *aPlayerPawn );
	virtual UBOOL VisibleToPlayer( APlayerController *PC );
	virtual FVector GetLocationForPlayer( APlayerController* PC );
	virtual FColor GetMarkerColorForPlayer( APlayerController* PC );
}


replication
{
	reliable if (bNetInitial && Role == ROLE_Authority)
		McGuffinTag, BeaconOwner, VictoryCondition;

	reliable if (bNetDirty && ROLE == ROLE_Authority)
		EnabledUS, EnabledGerman;
}

function PreBeginPlay()
{
	Super.PreBeginPlay();

	if (Role == ROLE_Authority)
	{
		BeaconOwner = spawn(class'gbxMcGuffinBeaconOwner', self);

		bHardAttach = true;
		SetBase(BeaconOwner);

		foreach DynamicActors(class'gbxMcGuffinVictoryCondition', VictoryCondition)
		{
			if (VictoryCondition.McGuffinTag == McGuffinTag)
			{
				Log(self $ " gbxMcGuffinBeacon::PreBeginPlay() found vc = " $ VictoryCondition, 'JWS');
				break;
			}
			else
			{
				VictoryCondition = None;
			}
		}
	}
}

function BeginPlay()
{
	Super.BeginPlay();

	CreateMyInWorldIcon();
}

simulated function InitializeWaypointList()
{
	return;
}

// Assignment interface - determines where the beacon is so it can act accordingly for each player
function AssignToLocation(gbxMcGuffinLocation loc)
{
	BeaconOwner.SetBeaconOwner(BOT_Location, loc);
	Team = TEAM_None; // this is important as it establishes the Unfound state of the McGuffin...the beacon doesn't get a team setting until the first time it is picked up, and after that point it MUST be TEAM_US or TEAM_German
	bEnabled = true;

	Log(self $ " gbxMcGuffinBeacon assigned to location " $ loc, 'JWS');
}

function AssignToPickup(gbxMcGuffinPickup pickup)
{
	BeaconOwner.SetBeaconOwner(BOT_Pickup, pickup);

	bEnabled = true;

	Log(self $ " gbxMcGuffinBeacon assigned to pickup " $ pickup, 'JWS');
}

function AssignToPlayerPawn(gbxPlayerPawn pp)
{
	BeaconOwner.SetBeaconOwner(BOT_Player, pp);

	bEnabled = true;

	Log(self $ " gbxMcGuffinBeacon assigned to playerpawn " $ pp, 'JWS');
}

function TurnOff(ETeamIdentifier teamid)
{
	switch (teamid)
	{
		case TEAM_US:
			EnabledUS = false;
			break;

		case TEAM_German:
			EnabledGerman = false;
			break;

		case TEAM_None:
		default:
			EnabledUS = false;
			EnabledGerman = false;
			break;
	}

	Log(self $ " gbxMcGuffinBeacon::TurnOff() turned off beacon for team " $ teamid, 'JWS');

	if (!EnabledUS && !EnabledGerman)
	{
		BeaconOwner = None;
		bEnabled = false;

		Log(self $ " gbxMcGuffinBeacon::TurnOff() turned off beacon entirely since it has been turned off for both teams ", 'JWS');
	}
}

function Tick( float DeltaTime )
{
	// do nothing on Tick because we don't want the base class functionality of auto creating and destroying the icon
}

defaultproperties
{
	Tag = McGuffinBeacon
	McGuffinTag = McGuffin

	EnabledUS = true
	EnabledGerman = true
	Team = TEAM_None

	FriendlyHeldColor    = (R=212,G=093,B=014,A=255) 
	EnemyHeldColor	     = (R=212,G=093,B=014,A=255) 

	FriendlyDroppedColor = (R=212,G=093,B=014,A=255) 
	EnemyDroppedColor    = (R=212,G=093,B=014,A=255) 

	EmptyLocationColor	 = (R=146,G=141,B=126,A=255)
	UnfoundColor		 = (R=146,G=141,B=126,A=255)

	LocalizationSectionName = "McGuffinObjectMessage"
}